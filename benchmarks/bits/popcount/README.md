# Population count — from generic C++ to architecture-aware optimization

**Embedded C/C++ Lab · Exercise 02, Part 1 · ESP32-P4**

Population count (also called Hamming weight) is the number of set bits in an integer. It appears in Hamming-distance calculations, binary image descriptors, bitmap allocators, compact data structures and binary neural networks. Although the operation is simple, its implementation exposes several important aspects of embedded engineering: integer promotion, compile-time computation, data-dependent execution, code/data footprint, compiler transformations and the cost of arithmetic wider than the native register width.

This investigation compares six generic population-count implementations on four integer widths and a seventh, architecture-aware implementation for 64-bit inputs. Starting with straightforward scalar loops, it progresses to a compile-time lookup table, SWAR (SIMD Within A Register), GCC builtins and a split SWAR implementation designed for a 32-bit processor.

The purpose is not to replace the standard library in every application. It is to understand **when and why an implementation is faster**, using correctness tests, measurements and actual disassembly rather than assumptions.

> **Status:** final four benchmark exports validated structurally. All numerical performance results below use the final combined-run CSVs. Assembly and code-size evidence comes from the preceding `-O2` development builds; the final combined-build symbol listing and exact validation logs should be retained alongside the results when available. See [Design decisions](DECISIONS.md) for the rationale behind the implementation and experiment.

## Key results

For uniform-random inputs at `-O2`, the fastest measured implementations are:

| Width | Implementation | Median cycles/call | Speedup vs naive | Speedup vs GCC builtin |
| ---: | --- | ---: | ---: | ---: |
| 8 bits | LUT | 15.04 | 4.06× | 3.03× |
| 16 bits | LUT | 20.04 | 4.84× | 2.24× |
| 32 bits | SWAR | 31.05 | 5.70× | 1.44× |
| 64 bits | Split SWAR | 48.04 | 14.51× | 1.15× |

- **9,824 benchmark data rows** across four compiler optimization levels, with all expected configurations present.
- A single set bit at the most significant position of a 64-bit integer costs the shift algorithm **23.23×** as many cycles as a single bit at the least significant position; Kernighan's algorithm remains at 23.03 cycles in both cases.
- Split SWAR reduces the original 64-bit SWAR cycle count by **15.78%** at `-O2` and the builtin cycle count by **12.72%**. Earlier `-O2` symbol measurements show a reduction from 140 to 108 bytes (22.86%).
- Split SWAR is **not** universally superior: it loses to generic 64-bit SWAR at `-O0`, `-Og` and `-Os`.
- GCC's builtin calls ESP32-P4 ROM helpers in the inspected build; the 18-byte application wrapper is not the whole implementation.
- The 8-bit and 16-bit LUT implementations share one 256-byte table. Their speed advantage has a storage cost.

![Uniform-random performance at O2](plots/O2_uniform_random.png)

## Contents

1. [Experiment setup](#1-experiment-setup)
2. [Algorithms and mathematical foundations](#2-algorithms-and-mathematical-foundations)
3. [Generic C++ and correctness considerations](#3-generic-c-and-correctness-considerations)
4. [Correctness validation](#4-correctness-validation)
5. [Benchmark methodology](#5-benchmark-methodology)
6. [Final results at -O2](#6-final-results-at--o2)
7. [Density, distribution and crossover points](#7-density-distribution-and-crossover-points)
8. [Compiler optimization comparison](#8-compiler-optimization-comparison)
9. [Assembly investigation](#9-assembly-investigation)
10. [Compiled footprint and storage](#10-compiled-footprint-and-storage)
11. [Reproducing the experiment](#11-reproducing-the-experiment)
12. [Limitations and conclusions](#12-limitations-and-conclusions)

## 1. Experiment setup

| Parameter | Configuration |
| --- | --- |
| Board | Elecrow ESP32-P4 HMI display |
| Processor | ESP32-P4, 32-bit RISC-V |
| Framework | ESP-IDF 6.1 (project setup) |
| CPU frequency | 360 MHz, configured |
| CPU affinity | Core 0, main task pinned (project setup) |
| Compiler | ESP-IDF RISC-V GCC toolchain |
| Optimization levels | `-O0`, `-Og`, `-Os`, `-O2` |
| Language | C++ templates, `constexpr`, C++17-compatible constructs |
| Integer widths | `uint8_t`, `uint16_t`, `uint32_t`, `uint64_t` |
| Dataset size | 256 inputs |
| Repetitions per sample | 4 |
| Calls per sample | 1,024 |
| Samples | 7 |
| Warm-up | One traversal of the dataset per measured implementation |
| Timing | `esp_cpu_get_cycle_count()` |
| Output | Minimum, median and maximum of per-sample average cycles/call |

The settings above describe the benchmark design and established project configuration. The CSVs themselves do not contain the compiler command line, runtime clock, task affinity, seed or firmware commit; these should be recorded for exact reproducibility. Time conversions use the configured 360 MHz, not an independently measured clock. The current experiment does not use the ESP32-P4's dedicated 128-bit PIE SIMD instructions: SWAR operates in ordinary integer registers.

## 2. Algorithms and mathematical foundations

Let `w` denote the number of value bits in the integer, `k` its population count, and `h` the position of the highest set bit plus one (zero for an all-zero value). The following counts describe source-level algorithm work, not necessarily executed instructions after compiler optimization.

| Algorithm | Main work | Input-dependent iteration count? | Additional algorithm data |
| --- | --- | --- | --- |
| Naive | Inspect `w` bit positions | No | None |
| Shift | Right-shift until zero, `h` iterations | Yes: highest set bit | None |
| Kernighan | Clear lowest set bit, `k` iterations | Yes: number of set bits | None |
| LUT | `w/8` byte lookups | No | Shared 256-byte table |
| SWAR | Parallel reductions within an integer | No | Mask constants |
| Builtin | Compiler-selected implementation | Target-dependent | Target-dependent |
| Split SWAR | Two independent 32-bit reductions | No | Mask constants |

For fixed integer types all algorithms have bounded runtime. Complexity descriptions such as O(w), O(k) and O(log w) for successive parallel reduction stages are meaningful when comparing increasing widths; they are not direct predictions of cycles on a particular CPU.

### 2.1 Naive fixed-width loop

```cpp
unsigned int count = 0;
for (unsigned int i = 0; i < std::numeric_limits<T>::digits; ++i)
    count += test_bit(value, i);
return count;
```

The baseline algorithm examines every position. A `bool` converts to zero or one when added to the counter. The loop is easy to reason about, supports compile-time evaluation, and has the same number of source iterations for zero, one and all-one inputs. Reusing `test_bit()` makes the implementation readable; the optimizer may remove its bounds check when the index is provably valid. This is a source-level property, not proof of identical generated instructions under all flags.

### 2.2 Shift until zero

```cpp
unsigned int count = 0;
while (value) {
    count += value & 1;
    value >>= 1;
}
return count;
```

The algorithm inspects the least significant bit and shifts the input. It avoids iterations for leading zeros. With one set bit in an eight-bit integer, `0x01` needs one iteration but `0x80` needs eight. Both have Hamming weight one. This motivates benchmarking bit positions separately from bit density.

### 2.3 Brian Kernighan's algorithm

```cpp
unsigned int count = 0;
while (value) {
    value &= (value - 1);
    ++count;
}
return count;
```

Subtracting one clears the lowest set bit and turns the lower zero bits into ones. AND with the original value clears only that lowest set bit. For example:

```text
10110100   value
10110011   value - 1
10110000   value & (value - 1)
```

Each iteration removes one set bit, so the number of iterations equals `k`, independent of the position of those bits. It is useful for sparse inputs, but still performs many iterations for dense ones.

### 2.4 Compile-time lookup table

The population count of an eight-bit value can be precomputed for all 256 possible values. Instead of manually listing entries, a recurrence generates them:

```cpp
constexpr std::array<uint8_t, 256> generate_popcount_table()
{
    std::array<uint8_t, 256> table{};
    for (std::size_t i = 1; i < table.size(); ++i)
        table[i] = static_cast<uint8_t>(table[i >> 1] + (i & 1));
    return table;
}
inline constexpr auto popcount_table = generate_popcount_table();
```

`P(x) = P(x >> 1) + (x & 1)`, because removing the least significant bit leaves the count of the remaining bits. The array is generated at compile time, and each entry fits in a single byte (range 0–8).

For wider integers, extract bytes using shifts and masks:

```cpp
unsigned int count = 0;
for (std::size_t i = 0; i < sizeof(T); ++i)
    count += popcount_table[(value >> (i * 8)) & 0xFF];
return count;
```

The implementation assumes eight-bit bytes, valid for this target. It operates on the numeric value, not its byte representation in memory, so it does not depend on host endianness. Fixed-width iteration keeps the number of lookups independent of bit density. Memory access latency and cache state can still affect execution time.

For example, `0xB53A` becomes `P(0xB5) + P(0x3A) = 5 + 4 = 9`. The cost grows from one lookup at eight bits to eight lookups at 64 bits.

### 2.5 SWAR — SIMD Within A Register

SWAR uses masks and arithmetic to count several groups of bits simultaneously in a scalar integer. It requires no dedicated vector registers or memory table.

The implementation uses repeating masks derived at compile time from the unsigned maximum:

| Mask | Generation | 32-bit value | Purpose |
| --- | --- | --- | --- |
| `m1` | `max / 3` | `0x55555555` | Alternate individual bits |
| `m2` | `max / 5` | `0x33333333` | Alternate two-bit groups |
| `m3` | `max / 17` | `0x0F0F0F0F` | Low nibble of each byte |
| `h01` | `max / 255` | `0x01010101` | Horizontal summation multiplier |

The same expressions generate the appropriate masks for 8-, 16-, 32- and 64-bit integers. The fourth constant is **not** `0x00FF00FF`; it contains a one in the least significant bit of every byte.

```cpp
value -= (value >> 1) & m1;
value = (value & m2) + ((value >> 2) & m2);
value = (value + (value >> 4)) & m3;
const T sum = static_cast<T>(value * h01);
return static_cast<unsigned int>(sum >> (bits - 8));
```

The first stage converts each pair of bits into its population count. For a pair `ab`, the numeric value is `2a+b`; subtracting `a` leaves `a+b`. No borrow crosses a pair boundary. The second stage combines adjacent pairs into four-bit counts. The third combines two nibbles into byte counts. At each stage, the maximum possible count fits in the destination group.

For an eight-bit input `0xB5`:

```text
10110101  original
01 10 01 01  two-bit counts: 1, 2, 1, 1
0011 0010    nibble counts: 3, 2
00000101     byte count: 5
```

After the first three stages, each byte of a wider integer contains a count from 0 to 8. Multiplication by `0x01010101` for a 32-bit integer forms cumulative sums in its bytes (modulo 2^32); the highest byte contains the total. The maximum count for the supported widths is 64, so these cumulative sums fit in eight bits and do not introduce inter-byte carries. The final right shift extracts the result.

Example (most significant byte first):

```text
x                  = 03 05 02 04
x + (x << 8)       = 08 07 06 04
x + (x << 16)      = 14 11 06 04   (decimal byte counts)
extract high byte  = 14
```

Here the displayed byte values are decimal; arithmetic is truncated to 32 bits between stages. Section 9 explains why the compiler generates these shifts and adds rather than a multiply for the 32-bit version.

### 2.6 GCC builtin

GCC provides `__builtin_popcount`, `__builtin_popcountl`, and `__builtin_popcountll` for unsigned int, unsigned long, and unsigned long long respectively. The template selects an argument type with enough value bits using `if constexpr` and `std::numeric_limits`.

```cpp
if constexpr (bits <= std::numeric_limits<unsigned int>::digits)
    return __builtin_popcount(static_cast<unsigned int>(value));
else if constexpr (bits <= std::numeric_limits<unsigned long>::digits)
    return __builtin_popcountl(static_cast<unsigned long>(value));
else {
    static_assert(bits <= std::numeric_limits<unsigned long long>::digits);
    return __builtin_popcountll(static_cast<unsigned long long>(value));
}
```

The selection is compile-time, not a runtime dispatcher. A builtin is a request to the compiler, not a guarantee of a specific hardware instruction. In the inspected ESP32-P4 build it calls a ROM helper. On other targets the compiler could emit a hardware instruction, a software sequence or a different helper.

### 2.7 Split SWAR for a 32-bit target

The generic 64-bit SWAR requires multiple 32-bit registers to hold its input. Shifts, addition, subtraction and multiplication can therefore require cross-register operations. Population count is additive across disjoint groups:

`P(x) = P(low32(x)) + P(high32(x))`.

```cpp
constexpr unsigned int popcount_swar_split(uint64_t value)
{
    const uint32_t low = static_cast<uint32_t>(value);
    const uint32_t high = static_cast<uint32_t>(value >> 32);
    return popcount_swar(low) + popcount_swar(high);
}
```

The idea is to make the native-width arithmetic explicit and avoid cross-register shift and carry operations. The compiler can inline the two reductions and share mask constants. The measurements show that this succeeds at `-O2`, but not at every optimization level. The generic version is retained as the portable comparison and the split version is only benchmarked for 64-bit inputs.

## 3. Generic C++ and correctness considerations

The bit-manipulation library is header-only because template definitions must be visible at their instantiation sites. Functions are `constexpr`, so they can execute both during compilation with constant inputs and at runtime with measured inputs. A variable template defines the admissible type contract and a `static_assert` rejects invalid types. The intended domain is unsigned 8-, 16-, 32- and 64-bit integers, excluding `bool`. If the type trait accepts additional unsigned integral types, their widths must also satisfy the algorithm assumptions before claiming support.

`std::numeric_limits<T>::digits` describes the value width; `sizeof(T)` describes storage in bytes. These are used for different purposes. Casting `1` to `T` before a shift avoids accidentally shifting a 32-bit literal by a 64-bit position. Bounds checks must still precede the shift. For narrow types, integer promotion to `int` can occur even after a cast to `T`.

### A bug encountered during SWAR development

The initial final reduction cast to the return type **after** shifting:

```cpp
return static_cast<int>((value * h01) >> (bits - 8));
```

For `uint16_t` on the ESP32-P4, both operands promote to 32-bit `int`. If the original input is `0xFFFF`, the first three stages produce `0x0808`. The product with `0x0101` is `0x00081008`, and shifting that by eight produces `0x0810` (2064), not 16.

The fix is to truncate **before** extracting the high byte:

```cpp
const T sum = static_cast<T>(value * h01);
return static_cast<unsigned int>(sum >> (bits - 8));
```

For the example, the truncated result is `0x1008` and the extracted count is `0x10`. On this target the promoted 16-bit multiplication is safe: the operands after reduction cannot exceed `0x0808` and `0x0101`. Unsigned 32- and 64-bit multiplication provides modulo-width arithmetic. The eight-bit case works with a multiplier of one and zero shift, so no special runtime branch is needed.

Other fixes included declaring the compile-time table before the template that uses it, preventing overflow in the exhaustive loop counter, handling invalid dataset counts, assigning the return of `set_bit()`, and checking that a random bit position is not already set. These were correctness issues, not performance optimizations. The full decision rationale is in [DECISIONS.md](DECISIONS.md).

## 4. Correctness validation

The original six implementations were tested using compile-time assertions, exhaustive 8-/16-bit tests, deterministic randomized tests for 32-/64-bit types, and structured adversarial cases for every width. The runtime runner reported `Overall result: PASS` before the split variant was introduced. Split SWAR was subsequently integrated into the final benchmark matrix; the final per-build validation logs and complete test source are not included in the supplied evidence, so the exact completed test totals are not independently established here.

### 4.1 Compile-time assertions

A generic `check_popcount()` compares each implementation with a known expected result. `static_assert` checks zero, all ones, alternating bits, high-bit-only values and masks with upper 32 bits set. No call from `app_main()` is required for compile-time assertions; the source file must simply be compiled. The split function can be included conditionally with `if constexpr` for `uint64_t`.

### 4.2 Exhaustive and randomized runtime tests

For the small types, enumerate all 256 and 65,536 possible values using a wider loop counter to avoid wraparound. For larger types, use a reproducibly seeded `std::mt19937_64` and cast the result to the destination type. `std::bitset<w>(value).count()` is the reference for arbitrary input; it may itself use compiler builtins, so the independently known adversarial counts are important.

### 4.3 Adversarial patterns

| Pattern | Expected count | Number of executions for width w |
| --- | ---: | ---: |
| Zero and all ones | 0 / w | 2 |
| Alternating bits | w/2 | 2 |
| Walking one | 1 | w |
| Walking zero | w−1 | w |
| Consecutive set bits at every valid offset | length | w(w+1)/2 |
| Two set bits at every distinct pair of positions | 2 | w(w−1)/2 |
| Two cleared bits at every distinct pair of positions | w−2 | w(w−1)/2 |

These patterns catch truncation, off-by-one shifts, cross-byte grouping errors and failures at bit-width boundaries. Reusing `low_mask()` to generate consecutive runs makes generation concise, but requires independent tests of the mask function. The expected counts are not calculated by a population-count algorithm for these structured patterns.

For the proposed runner with 10,000 random inputs for each larger width and all the above patterns, the scope is:

| Width | Exhaustive | Randomized | Adversarial | Total input executions | Algorithms | Algorithm evaluations |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 8 | 256 | 0 | 112 | 368 | 6 | 2,208 |
| 16 | 65,536 | 0 | 412 | 65,948 | 6 | 395,688 |
| 32 | 0 | 10,000 | 1,588 | 11,588 | 6 | 69,528 |
| 64 | 0 | 10,000 | 6,244 | 16,244 | 7 | 113,708 |
| **Total** | **65,792** | **20,000** | **8,356** | **94,148** | | **581,132** |

This is the designed successful-run count, not a claim of independently observed executions. If the complete suite runs unchanged and passes under all four flags, the total is 2,324,528 algorithm evaluations (excluding compile-time tests and benchmark calls). Duplicate input patterns are counted as executions, not distinct values. A short-circuiting failure stops some later evaluations.

## 5. Benchmark methodology

### 5.1 Input distributions

Population count and highest set-bit position are independent properties of many inputs. To investigate both, the benchmark sweeps every count from zero to `w` across three controlled distributions plus one uniform-random dataset.

| Distribution | Generation | Example (8 bits, count 3) |
| --- | --- | --- |
| `low` | Lowest k consecutive bits | `00000111` |
| `high` | Highest k consecutive bits | `11100000` |
| `random_exact` | k distinct randomly selected positions | `10100100` |
| `uniform_random` | Full-width RNG output, no fixed k | Any value |

Low and high datasets repeat the same value 256 times. Random-exact datasets contain potentially different values with the same count; at counts zero and full width, all distributions necessarily contain identical values. Uniform random has a binomial distribution of population counts if input bits are uniform; it represents a mixed workload rather than a guarantee of equal representation of each density.

The generator rejects controlled counts above the type width and handles zero before shifting a high mask. The random-exact method selects an unused position and assigns `value = set_bit(value, position)` until the requested count is reached. A fixed seed and identical dataset generation order are intended to make comparisons reproducible. Random rejection sampling is outside the timed region. A partial shuffle is an alternative with bounded selection work, but is unnecessary for the current valid widths and datasets.

For controlled datasets, validation uses `std::bitset` to verify both the required count and (for low/high patterns) the actual position of every bit. Random-exact validation checks count, not the statistical quality of the random positions. Uniform random has no fixed count to verify. A single generated dataset is shared by every algorithm in the registry.

### 5.2 Timing procedure

1. Generate and validate the dataset outside the measurement.
2. Warm up the implementation by calling it on every input once.
3. Read the current core's cycle counter, execute four traversals of the dataset, and read the counter again.
4. Divide the unsigned counter difference by 1,024 calls; repeat for seven samples.
5. Sort the sample averages and record minimum, median and maximum.
6. Print CSV output and yield to FreeRTOS outside timed regions.

The volatile function pointer and compiler barriers discourage constant folding, inlining into the harness and reordering across timestamps. The normal checksum accumulator is written to a volatile sink after the timed interval, and a compiler barrier consumes the checksum before the ending timestamp. The barrier is a compiler constraint, not a hardware memory fence. This is especially important for `constexpr` functions: timing a constant expression could otherwise measure no algorithm at all.

The 32-bit cycle difference is computed using unsigned subtraction; it correctly handles a single counter wrap if the interval is shorter than the counter period (roughly 11.93 s at 360 MHz). The planned batches are much shorter than that. Keep the task on one core, because counter readings from different cores are not interchangeable.

### 5.3 Measurement baseline

```cpp
template <typename T>
unsigned int popcount_baseline(T value)
{
    return static_cast<unsigned int>(value & T{1});
}
```

This measures a minimal function through the same harness on uniform-random inputs. It is not a population-count implementation and is excluded from winner selection and speedup plots. It estimates the scale of call, input-loading, accumulation and loop overhead, but includes its own computation. It is **not automatically subtracted** from timings: instruction scheduling, memory behavior and dependency costs need not be additive.

### 5.4 Scope and CSV format

```csv
bits,popcount,distribution,algorithm,min,median,max
```

`popcount=-1` identifies a dataset with varying density, not a negative input count. `baseline` appears only for uniform-random inputs. The data are in long format, so adding an algorithm does not require adding columns.

| Width | Controlled datasets | Uniform dataset | Algorithm rows | Baseline rows | Total |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 8 | 27 | 1 | 168 | 1 | 169 |
| 16 | 51 | 1 | 312 | 1 | 313 |
| 32 | 99 | 1 | 600 | 1 | 601 |
| 64 | 195 | 1 | 1,372 | 1 | 1,373 |
| **Total** | **372** | **4** | **2,452** | **4** | **2,456** |

At 256 inputs per dataset, this is 96,256 generated input values per build. With the designed four repetitions and seven samples, the 2,452 algorithm rows correspond to 17,575,936 timed calls, plus 28,672 baseline calls (17,604,608 total). Across four builds that is 70,418,432 timed calls, conditional on the specified harness. Warm-up calls are excluded. A CSV row is a summary of seven sample averages, not one individual function latency.

### 5.5 Metrics and integrity checks

```text
cycles/call       = elapsed_cycles / calls_per_sample
latency (ns)      = cycles/call × 1000 / 360
speedup vs builtin = builtin median / variant median
relative spread (%) = 100 × (max − min) / median
```

A speedup greater than one indicates fewer cycles than the builtin on the same input dataset and build. All 9,824 final rows passed strict header, key coverage, uniqueness, finite-positive-timing and ordering checks. The plot script performs these checks before producing any figures.

| Flag | Rows | Spread ≤ 5% of median | Largest observed spread |
| --- | ---: | ---: | ---: |
| `-O0` | 2,456 | 99.84% | 7.39% |
| `-Og` | 2,456 | 98.98% | 10.61% |
| `-Os` | 2,456 | 96.99% | 11.99% |
| `-O2` | 2,456 | 97.23% | 19.48% |

![Distribution of per-row relative timing spread](plots/measurement_spread.png)

The spread is a descriptive range of seven batch means, not a confidence interval or an estimate of single-call worst-case latency. A small spread within a configuration does not guarantee identical performance between configurations. For example, in the final 32-bit all-one case at `-O2`, shift and Kernighan report 151.56 cycles for low/random-exact and 152.55 for high, even though all inputs are identical. Earlier repetition also produced identical 152.04-cycle medians across all three distributions. The differences are measurement/build-state effects, not a change in the input algorithmic workload. Exact causes were not isolated.

## 6. Final results at -O2

All timings in this and the following sections come from the final combined-run exports, not the earlier experiments with fewer variants. Median cycle counts include harness overhead.

### 6.1 Uniform-random input performance

| Algorithm | 8 bits | 16 bits | 32 bits | 64 bits |
| --- | ---: | ---: | ---: | ---: |
| Naive | 61.03 | 97.07 | 177.07 | 697.03 |
| Shift | 48.97 | 83.86 | 147.61 | 526.93 |
| Kernighan | 37.19 | 56.85 | 94.72 | 275.62 |
| LUT | 15.04 | 20.04 | 49.05 | 122.11 |
| SWAR | 21.07 | 31.04 | 31.05 | 57.04 |
| Builtin | 45.52 | 44.79 | 44.76 | 55.04 |
| Split SWAR | — | — | — | 48.04 |
| Baseline | 11.81 | 12.05 | 12.05 | 12.03 |


The baseline ranges from 11.81 to 12.05 cycles. The 8-bit LUT is only 3.23 cycles above its corresponding final baseline, so much of that measurement is likely harness cost. It would be misleading to claim the isolated table lookup takes exactly 3.23 cycles. The relative comparison is still useful under this specific indirect-call measurement design.

LUT is the best mixed-workload choice for 8 and 16 bits, but its cycle cost grows with width. SWAR takes the lead at 32 bits, with no table storage. Split SWAR takes the lead at 64 bits. At the configured clock, 48.04 cycles corresponds to approximately 133.44 ns per measured call. This is an average within the benchmark, not a guarantee of real-time latency for other contexts.

### 6.2 Native register width and scaling

![Scaling with integer width](plots/O2_width_scaling.png)

| Algorithm | 32-bit cycles | 64-bit cycles | 64/32 ratio |
| --- | ---: | ---: | ---: |
| naive | 177.07 | 697.03 | 3.94× |
| shift | 147.61 | 526.93 | 3.57× |
| kernighan | 94.72 | 275.62 | 2.91× |
| lut | 49.05 | 122.11 | 2.49× |
| swar | 31.05 | 57.04 | 1.84× |
| builtin | 44.76 | 55.04 | 1.23× |

The naive and shift implementations slow by more than three times when the width doubles. This is consistent with the cost of extra iterations and the multi-register arithmetic required on a 32-bit target. The LUT also grows substantially (more byte extractions, lookups and additions). The builtin grows by only about 23%; its internal ROM algorithm is not available from the supplied ELF, so the exact reason for its scaling remains unknown. The assembly below directly establishes the multi-register overhead of the generic SWAR function.

## 7. Density, distribution and crossover points

![All O2 controlled population-count curves](plots/O2_cycles.png)

### 7.1 Fixed versus input-dependent algorithms

The naive algorithm's loop count is fixed. Its 64-bit median stays at 697.03–697.04 cycles across controlled distributions. The shift algorithm's work is determined by the highest set bit; the Kernighan algorithm's work is determined by the count. LUT and SWAR have fixed source-level workloads, but real hardware still shows timing variability. In the final `-O2` 64-bit data, all 195 controlled datasets and the uniform-random dataset report 122.11, 57.04, 55.04 and 48.04 cycles for LUT, SWAR, builtin and split SWAR respectively (at CSV precision). This is evidence of stable measured batch latency, not a proof of constant-time execution for cryptographic or hard real-time purposes.

### 7.2 Same count, different positions

![Effect of bit distribution on shift and Kernighan](plots/O2_distribution.png)

For 64-bit inputs with exactly one set bit:

| Distribution | Shift cycles | Kernighan cycles |
| --- | ---: | ---: |
| Low | 23.03 | 23.03 |
| High | 535.03 | 23.03 |
| Random exact | 307.69 | 23.03 |

Moving one set bit to the MSB increases the shift algorithm's cycles by 23.23×. Kernighan still clears one bit in one iteration. At count zero, all distributions contain zero; at full count, they contain all ones and the shift and Kernighan loops both perform `w` iterations. For intermediate counts, the low-bit shift requires `k` iterations and the high-bit shift requires `w` iterations. Random-exact lies between these extremes. Minor differences from ideal monotonic curves are possible due to sample timing, compiler code and execution state.

### 7.3 Sparse-input performance

![Zoomed low-bit crossover points](plots/O2_sparse_crossovers.png)

For 64-bit low-bit inputs:

| Set bits | Shift | Kernighan | SWAR | Builtin | Split SWAR |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 15.03 | 15.03 | 57.04 | 55.04 | 48.04 |
| 1 | 23.03 | 23.03 | 57.04 | 55.04 | 48.04 |
| 2 | 32.03 | 31.03 | 57.04 | 55.04 | 48.04 |
| 3 | 39.03 | 40.03 | 57.04 | 55.04 | 48.04 |
| 4 | 47.03 | 48.03 | 57.04 | 55.04 | 48.04 |
| 5 | 55.03 | 56.03 | 57.04 | 55.04 | 48.04 |
| 6 | 63.03 | 64.03 | 57.04 | 55.04 | 48.04 |
| 7 | 71.03 | 72.03 | 57.04 | 55.04 | 48.04 |
| 8 | 79.03 | 80.03 | 57.04 | 55.04 | 48.04 |

Kernighan's low-count region is approximately `15 + 8k` cycles, with small departures. The split algorithm wins at k ≥ 5 for all three controlled 64-bit distributions. At k = 4, Kernighan and split SWAR are practically tied; shift is marginally faster for low bits. This is a measured crossover, not a general performance threshold for other devices or flags.

### 7.4 Lowest observed median by width

| Width | Sparse inputs | Remaining inputs |
| ---: | --- | --- |
| 8 | Zero: shift/Kernighan | LUT, k = 1–8 |
| 16 | Zero: shift/Kernighan | LUT, k = 1–16 |
| 32 | Kernighan (ties possible), k = 0–2 | SWAR, k = 3–32 |
| 64 | Kernighan/shift, k = 0–4 | Split SWAR, k = 5–64 |

These regions are based on the final controlled `-O2` datasets; near-ties are not treated as meaningful strict advantages. At 64 bits, high and random-exact sparse inputs favor Kernighan while low-bit inputs can favor the shift loop. A dispatch threshold based on population count is generally impractical because determining `k` already solves the problem. A width-based compile-time policy or a policy based on externally known input characteristics is more sensible, if a later application justifies it.

![Speedup relative to GCC builtin](plots/O2_speedup.png)

## 8. Compiler optimization comparison

The comparison includes the same set of widths, algorithms and dataset keys across all four final CSVs. These data represent four builds; exact source commit and effective flags must be preserved to make a strictly controlled compiler-only claim.

![Optimization-level comparison](plots/compiler_comparison.png)

### 8-bit uniform random

| Algorithm | -O0 | -Og | -Os | -O2 | -O0 / -O2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| naive | 378.37 | 64.05 | 54.05 | 61.03 | 6.20× |
| shift | 152.28 | 45.21 | 57.16 | 48.97 | 3.11× |
| kernighan | 122.43 | 37.62 | 37.98 | 37.19 | 3.29× |
| lut | 97.36 | 27.06 | 16.05 | 15.04 | 6.47× |
| swar | 88.38 | 22.05 | 21.05 | 21.07 | 4.19× |
| builtin | 75.38 | 44.06 | 45.06 | 45.52 | 1.66× |
| baseline | 44.38 | 11.05 | 13.05 | 11.81 | 3.76× |

### 16-bit uniform random

| Algorithm | -O0 | -Og | -Os | -O2 | -O0 / -O2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| naive | 706.37 | 116.06 | 98.07 | 97.07 | 7.28× |
| shift | 272.44 | 77.58 | 108.23 | 83.86 | 3.25× |
| kernighan | 204.28 | 53.98 | 59.89 | 56.85 | 3.59× |
| lut | 150.37 | 42.05 | 21.05 | 20.04 | 7.50× |
| swar | 120.38 | 31.04 | 32.06 | 31.04 | 3.88× |
| builtin | 75.38 | 44.05 | 44.89 | 44.79 | 1.68× |
| baseline | 44.38 | 11.04 | 12.04 | 12.05 | 3.68× |

### 32-bit uniform random

| Algorithm | -O0 | -Og | -Os | -O2 | -O0 / -O2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| naive | 1359.40 | 212.06 | 177.07 | 177.07 | 7.68× |
| shift | 511.55 | 142.11 | 172.12 | 147.61 | 3.47× |
| kernighan | 255.37 | 85.38 | 115.73 | 94.72 | 2.70× |
| lut | 252.38 | 66.05 | 51.27 | 49.05 | 5.15× |
| swar | 101.38 | 32.06 | 31.05 | 31.05 | 3.27× |
| builtin | 70.38 | 44.06 | 45.28 | 44.76 | 1.57× |
| baseline | 41.38 | 11.05 | 12.05 | 12.05 | 3.43× |

### 64-bit uniform random

| Algorithm | -O0 | -Og | -Os | -O2 | -O0 / -O2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| naive | 3643.02 | 733.08 | 1761.13 | 697.03 | 5.23× |
| shift | 1693.65 | 524.95 | 585.94 | 526.93 | 3.21× |
| kernighan | 968.08 | 306.22 | 333.79 | 275.62 | 3.51× |
| lut | 546.57 | 155.05 | 272.01 | 122.11 | 4.48× |
| swar | 193.39 | 59.05 | 57.79 | 57.04 | 3.39× |
| builtin | 85.39 | 55.05 | 55.82 | 55.04 | 1.55× |
| swar_split | 206.39 | 69.05 | 67.99 | 48.04 | 4.30× |
| baseline | 43.39 | 12.04 | 13.09 | 12.03 | 3.61× |


### 8.1 Main observations

- `-O0` has a much higher baseline (41–44 cycles versus roughly 11–13 under optimized configurations). The improvement in algorithm timings includes improvements to the harness, not just the algorithm. The builtin wins all four uniform-random widths at `-O0`.
- `-Og` produces competitive results for several algorithms: SWAR wins the 8-, 16- and 32-bit uniform workloads, and builtin wins 64-bit. The 32-bit Kernighan uniform workload is faster at `-Og` (85.38) than `-O2` (94.72). Optimization level is not a monotonic ranking of speed.
- `-Os` gives 54.05 cycles for the 8-bit naive loop, faster than its `-O2` result of 61.03, but 1,761.13 cycles for the 64-bit version versus 697.03 at `-O2`. The 64-bit LUT also more than doubles in time (272.01 vs 122.11). A size-oriented flag need not yield better runtime, and these timings alone do not establish actual code-size savings.
- The builtin is relatively stable across optimized builds, consistent with the application delegating to an existing ROM implementation in the inspected `-O2` build. The helper body has not been inspected and the other builds' disassembly is not supplied.
- Manual generic 32-bit SWAR is competitive under every optimized flag. It ties at 31.05 cycles for `-Os` and `-O2` and takes 32.06 at `-Og`.

### 8.2 The split SWAR result depends on optimization

![64-bit SWAR across compiler optimization levels](plots/compiler_swar64.png)

| Flag | Generic SWAR | Split SWAR | Builtin | Generic / split |
| --- | ---: | ---: | ---: | ---: |
| `-O0` | 193.39 | 206.39 | 85.39 | 0.94× |
| `-Og` | 59.05 | 69.05 | 55.05 | 0.86× |
| `-Os` | 57.79 | 67.99 | 55.82 | 0.85× |
| `-O2` | 57.04 | 48.04 | 55.04 | 1.19× |

The architecture-aware decomposition is only faster in the final `-O2` configuration. Relative to the generic version, it is about 6.72% slower at `-O0`, 16.93% slower at `-Og`, and 17.65% slower at `-Os`. The `-O2` disassembly confirms inlining and constant sharing; whether other flags retain function calls, duplicate constants or otherwise change scheduling requires their actual assembly. These explanations are hypotheses until inspected.

The mixed-workload winners are summarized below; baseline is excluded.

| Flag | 8-bit | 16-bit | 32-bit | 64-bit |
| --- | --- | --- | --- | --- |
| `-O0` | Builtin | Builtin | Builtin | Builtin |
| `-Og` | SWAR | SWAR | SWAR | Builtin |
| `-Os` | LUT | LUT | SWAR | Builtin |
| `-O2` | LUT | LUT | SWAR | Split SWAR |

Complete curve, speedup and distribution plots for each flag: [`-O0`](plots/O0_cycles.png) · [`-Og`](plots/Og_cycles.png) · [`-Os`](plots/Os_cycles.png) · [`-O2`](plots/O2_cycles.png). The [plots directory](plots/) contains all figures.

## 9. Assembly investigation

The following analysis uses the supplied `-O2` disassembly from the development builds immediately before the final combined benchmark exports. It explains observed code generation, not a claim that all four compiler configurations produce the same instructions. Retain the final ELF's disassembly to confirm that no relevant code changed.

### 9.1 C++ templates and symbol names

The compiler instantiates separate functions for the underlying integer types. On this particular build the `nm -C` output identifies:

| Width | Underlying C++ type | Mangled type code |
| ---: | --- | --- |
| 8 | `unsigned char` | `h` |
| 16 | `unsigned short` | `t` |
| 32 | `unsigned long` | `m` |
| 64 | `unsigned long long` | `y` |

For example, `_ZN3lab4bits13popcount_swarImEEjT_` is the 32-bit SWAR instantiation in namespace `lab::bits`. Do not assume that `uint32_t` is always an alias of `unsigned int` or that `unsigned long` is always 64 bits. The demangled listing is useful for human interpretation, but use the original mangled symbol when selecting a function with `objdump --disassemble` without `-C`.

### 9.2 The builtin is a wrapper around a ROM helper

The 32-bit builtin's actual assembly (addresses abbreviated) is:

```asm
addi    sp,sp,-16
sw      ra,12(sp)
auipc   ra,0xfbf6
jalr    416(ra)       # 0x4fc0082c <__popcountsi2>
lw      ra,12(sp)
addi    sp,sp,16
ret
```

The seven instructions occupy 18 encoded bytes because some instructions have compressed 16-bit encodings. The wrapper allocates a 16-byte stack frame, saves the return address, calls the helper, restores the return address and releases the frame. No population-count arithmetic takes place in the wrapper itself.

The 16-bit wrapper also calls `__popcountsi2`; the 64-bit wrapper calls `__popcountdi2` at `0x4FC00828`. These entry addresses correspond to the ESP32-P4 ROM symbols. The application ELF contains calls to those addresses, not the ROM helper bodies. This explains why selecting the helper symbols with `objdump` produces no instruction listing and why a size-sorted `nm -S` listing does not provide their code sizes. The 18-byte symbol size is the application's wrapper footprint, not the full implementation's size.

| Helper | Observed address | Input width |
| --- | --- | ---: |
| `__popcountsi2` | `0x4FC0082C` | 32 bits |
| `__popcountdi2` | `0x4FC00828` | 64 bits |

The extra function call and stack operations are a plausible contributor to the difference between the builtin and manual SWAR. The ROM body has not been inspected, so its internal algorithm, instruction count and isolated execution time are unknown. In particular, do not claim that its 64-bit version splits into 32-bit halves based solely on the timing results.

### 9.3 16-bit SWAR: strength reduction and correct truncation

The inspected 16-bit SWAR symbol contains 22 instructions (64 bytes). The final reduction is:

```asm
slli    a5,a0,8
add     a0,a0,a5
slli    a5,a0,16
srli    a0,a5,24
ret
```

The compiler transforms `x * 0x0101` into `(x << 8) + x` because `0x0101 = 2^8 + 1`. The last pair of shifts retains the appropriate byte of the 16-bit product. For `x = 0x0808`, the sum is `0x00081008`, the left shift produces `0x10080000` modulo 2^32, and the logical right shift by 24 produces 16. This directly implements the truncation required by the integer-promotion fix.

This transformation is called **strength reduction**: replacing an operation with an equivalent sequence that the compiler considers preferable for its target and optimization policy.

### 9.4 32-bit SWAR: multiplication without `mul`

The 32-bit SWAR symbol is 66 bytes and contains 22 instructions, including the return. Its three initial stages construct `0x55555555`, `0x33333333` and `0x0F0F0F0F` using `lui` and `addi`, then apply shifts, masks and arithmetic. The final part is:

```asm
slli    a0,a5,8
add     a0,a0,a5
slli    a5,a0,16
add     a0,a0,a5
srli    a0,a0,24
ret
```

The horizontal multiplication is replaced by two shift-and-add pairs because:

```text
0x01010101 = 2^24 + 2^16 + 2^8 + 1
           = (2^16 + 1)(2^8 + 1)
```

Unsigned modular arithmetic makes the transformation equivalent to the source expression. The compiler uses no multiply instruction and no additional function call. The entire arithmetic is performed in ordinary 32-bit registers, with no lookup table or data-dependent branch. Its final measured uniform-random median at `-O2` is 31.05 cycles compared with 44.76 for the builtin. This is a 1.44× speedup, not an isolated measurement of individual arithmetic instruction latency.

### 9.5 Generic 64-bit SWAR: where the native-width cost appears

The RISC-V calling convention used here passes the low 32 bits of the 64-bit input in `a0` and the high 32 bits in `a1`. The 64-bit SWAR symbol contains 46 instructions and occupies 140 bytes in the supplied listing. The beginning of the algorithm implements the lower half of a 64-bit right shift:

```asm
slli    a4,a1,31
srli    a5,a0,1
add     a5,a5,a4
```

The least significant bit of the upper register is moved to bit 31 of the lower result. The upper register must also be shifted separately. In addition, the generated subtraction includes unsigned comparisons to detect cross-register borrows:

```asm
sub     a5,a0,a5
# ... mask the upper shifted half ...
sltu    a0,a0,a5
sub     a1,a1,a4
sub     a1,a1,a0
```

A later `sltu` detects carry for addition. These operations are necessary for general multi-register arithmetic emitted by the compiler, even though SWAR's mathematical groups prevent some cross-group effects. The compiler is not necessarily able to infer all of those invariants from the source.

Unlike the narrower versions, this function contains multiplication instructions in its horizontal summation:

```asm
lui     a5,0x1010
addi    a5,a5,257
add     a0,a0,a4
mul     a0,a0,a5
mulhu   a4,a4,a5
add     a0,a0,a4
srli    a0,a0,24
ret
```

`mul` produces the low 32 bits of the product; `mulhu` produces the high 32 bits of an unsigned product. The sequence computes the required high portion of the 64-bit modular product without a full general-purpose multiplication helper. This confirms that the generic 64-bit algorithm has more arithmetic bookkeeping than the 32-bit one. The final measured median of 57.04 cycles is slightly slower than the ROM builtin's 55.04 cycles.

### 9.6 Split SWAR: independent reductions and shared constants

The split SWAR source calls the 32-bit SWAR function for each half and adds the partial results. The actual generated code inlines both reductions. In the first stage:

```asm
lui     a5,0x55555
srli    a4,a1,1
srli    a3,a0,1
addi    a5,a5,1365
and     a3,a3,a5
and     a5,a5,a4
sub     a1,a1,a5
sub     a0,a0,a3
```

There are no cross-register shifts. The mask is constructed once and applied to both halves. The same pattern occurs for the pair and nibble reduction masks. The final byte sums are calculated independently:

```asm
slli    a0,a3,8
slli    a5,a4,8
add     a0,a0,a3
add     a5,a5,a4
slli    a3,a0,16
slli    a4,a5,16
add     a0,a0,a3
add     a5,a5,a4
srli    a5,a5,24
srli    a0,a0,24
add     a0,a0,a5
ret
```

The split implementation has no `sltu`, `mul`, `mulhu`, nested function call or conditional branch in the supplied assembly. Its two reductions share mask construction. It has 38 instructions and occupies 108 bytes, compared with 46 instructions and 140 bytes for the generic 64-bit version. The two arithmetic chains may also provide instruction-scheduling opportunities, although that contribution was not measured separately.

| Metric | Generic 64-bit SWAR | Split SWAR | Reduction |
| --- | ---: | ---: | ---: |
| Instructions in supplied `-O2` listings | 46 | 38 | 17.39% |
| Symbol bytes in supplied `-O2` listings | 140 | 108 | 22.86% |
| Final `-O2` uniform-random cycles | 57.04 | 48.04 | 15.78% |

The first two rows compare supplied development-build listings; the last row compares the final same-configuration CSV. They support the optimization hypothesis, but the exact code-size match to the final firmware should be confirmed. Instruction count is not equivalent to cycle count, and compressed instructions affect encoded size without necessarily changing the number of executed instructions.

The result is an example of a useful architecture-aware abstraction: the C++ source explicitly exposes independent native-width operations, enabling the optimizer to avoid generic multi-register arithmetic. It does not imply that splitting is always superior; Section 8 shows why compiler flags must be considered too.

## 10. Compiled footprint and storage

The table below is transcribed from the supplied earlier `-O2` `nm -S -C --size-sort --radix=d` listing and the later split SWAR symbol measurement. It is deliberately qualified as reference evidence, not a new final-build size measurement. A fresh `nm` export is required before claiming that these sizes correspond exactly to the final benchmark ELF.

| Algorithm | 8-bit | 16-bit | 32-bit | 64-bit | Sum across supported widths |
| --- | ---: | ---: | ---: | ---: | ---: |
| Naive | 24 | 24 | 26 | 54 | 128 |
| Shift | 20 | 20 | 20 | 40 | 100 |
| Kernighan | 20 | 20 | 20 | 38 | 98 |
| LUT | 16 | 30 | 42 | 70 | 158 |
| SWAR | 34 | 64 | 66 | 140 | 304 |
| Builtin | 18 | 18 | 18 | 18 | 72 |
| Split SWAR | — | — | — | 108 | 108 |
| Baseline | 4 | 4 | 4 | 4 | 16 |

All numbers are bytes of individual function symbols. The LUT additionally occupies a single 256-byte shared table (`lab::bits::popcount_table`), giving a nominal 414 bytes for its four function symbols plus the table. If only the 8-bit LUT is required, its 16-byte function plus 256-byte table is nominally 272 bytes, not 16. If the table is already shared by other code, the incremental cost can be smaller. The original `nm` listing contains four 48-byte six-entry benchmark registries and static datasets of 256, 512, 1,024 and 2,048 bytes; these are benchmark infrastructure, not algorithm footprints. The final 64-bit registry adds another entry, but its actual emitted size should be measured rather than assumed.

![Provisional code-size and performance trade-off](plots/O2_code_size.png)

*Reference code sizes from earlier builds versus final timing data; not a matching-build footprint measurement. The open LUT marker includes its 256-byte table. Builtin symbols exclude the ROM helper body.*

The builtin is attractive for application flash footprint because it delegates to existing ROM code. SWAR avoids memory table lookups and external calls, but has a larger function body. Split SWAR improves both cycle count and symbol size relative to generic 64-bit SWAR in the observed `-O2` experiment. Kernighan is compact and can be advantageous on very sparse inputs. These are different trade-offs, and the choice depends on workload, available memory and execution constraints.

Symbol sizes exclude linker padding, shared dependencies, stack consumption, relocation effects, inlined copies elsewhere and total firmware overhead. They are not interchangeable with incremental flash usage or RAM consumption. Use the ELF map file and section-size reports to investigate those questions. No code-size measurements are supplied for `-O0`, `-Og` or `-Os`, so this document does not claim which flag minimizes actual firmware size.

## 11. Reproducing the experiment

### 11.1 Repository layout

Place these files in the existing benchmark module (paths follow the lab structure):

```text
benchmarks/bits/popcount/
├── README.md
├── DECISIONS.md
├── plot_benchmarks.py
├── code_sizes_O2_reference.csv     # qualified earlier symbol sizes
├── code_sizes_O2.txt               # retain original listing; refresh for final build
├── results/
│   ├── popcount_O0_360MHz.csv
│   ├── popcount_Og_360MHz.csv
│   ├── popcount_Os_360MHz.csv
│   └── popcount_O2_360MHz.csv
├── assembly/
│   └── O2/                        # relevant symbol listings
└── plots/
```

The uploaded final `-O2` file was named `popcount_O2_360MHz(2).csv`; store it under the canonical name `popcount_O2_360MHz.csv` (not the older six-variant file). The library lives in `components/fundamentals/include/bit_manipulation.hpp`; the compile-time tests, stress tests and benchmark runner belong in `main/` as in the preceding memory exercise. See [Design decisions](DECISIONS.md) for the reasoning behind this structure.

### 11.2 Build, test and collect the CSV

Select the desired optimization level in ESP-IDF's compiler options. Keep the source, configured CPU frequency, affinity, input generation seed, sample counts and benchmark logic the same. Inspect `build/compile_commands.json` for the effective flags rather than relying on a menu label. Record the ESP-IDF and compiler versions and the Git commit for each run.

```powershell
idf.py build
idf.py flash monitor
```

Run the validation suite before benchmarking; propagate failure to prevent collection of invalid benchmark data. Copy only the CSV header and data lines to the corresponding result file, retaining the four baseline entries. Confirm that each export has 2,456 data rows. Do not mix measurements from different builds into a final CSV. Keep intermediate experiments in Git history if needed.

### 11.3 Export code sizes and assembly

Run these commands from the project root before rebuilding at a different optimization level:

```powershell
$elf = (Get-ChildItem build -Filter *.elf).FullName
riscv32-esp-elf-nm -S -C --size-sort --radix=d $elf |
    Select-String 'popcount' |
    Out-File -Encoding utf8 benchmarks/bits/popcount/code_sizes_O2.txt
```

To confirm ROM addresses without requiring symbol sizes:

```powershell
riscv32-esp-elf-nm $elf | Select-String '__popcount(si|di)2'
```

To export the actual application functions (replace `O2` in the path if appropriate):

```powershell
$outputDir = 'benchmarks/bits/popcount/assembly/O2'
New-Item -ItemType Directory -Force $outputDir | Out-Null
$symbols = riscv32-esp-elf-nm --defined-only $elf |
    Where-Object {
        $_ -match 'popcount_(naive|shift|kernighan|lut|swar|builtin|baseline)' -and
        $_ -match '\s[WwTt]\s'
    } |
    ForEach-Object { ($_ -split '\s+')[-1] }
foreach ($symbol in $symbols) {
    riscv32-esp-elf-objdump -d "--disassemble=$symbol" $elf |
        Out-File -Encoding utf8 "$outputDir/$symbol.asm"
}
```

Do not use `-C` with `--disassemble` and a mangled symbol name; that combination may select no matching function. `nm -C` is appropriate when generating a human-readable listing. The ROM helper bodies are not in this ELF, so there is no point committing empty helper `.asm` files. Keep relevant listings, ideally with readable filenames such as `popcount_swar_u32.asm`, `popcount_swar_u64.asm` and `popcount_swar_split_u64.asm`; retain original symbol names inside the files.

### 11.4 Generate plots

The script requires Python 3.10+ and Matplotlib. It uses the standard library for CSV processing and requires no pandas or NumPy-specific user code. Matplotlib installs its own dependencies.

```powershell
cd benchmarks/bits/popcount
python -m pip install matplotlib
python plot_benchmarks.py
```

By default, it reads the four canonical files in `results/` and writes PNGs to `plots/`, relative to the script. It checks the entire expected benchmark matrix, rejecting duplicate, missing, unexpected or malformed records and invalid timing values. No missing data are interpolated or fabricated. The baseline is plotted as a reference only, and split SWAR is shown only for 64-bit inputs.

| Output | Content |
| --- | --- |
| `{flag}_cycles.png` | All widths and controlled distributions; logarithmic cycle axis |
| `{flag}_speedup.png` | Builtin median / variant median for matching controlled datasets |
| `{flag}_uniform_random.png` | Mixed-workload comparison including baseline |
| `{flag}_distribution.png` | Shift and Kernighan, all bit-position distributions |
| `compiler_comparison.png` | Uniform-random performance across four compiler flags |
| `compiler_swar64.png` | Generic SWAR, split SWAR and builtin at 64 bits |
| `O2_width_scaling.png` | Width scaling of the uniform-random workload |
| `O2_sparse_crossovers.png` | Zoom on low-density inputs; axes intentionally clipped |
| `measurement_spread.png` | Empirical cumulative distribution of relative min–max spread |
| `O2_code_size.png` | Optional code footprint versus performance |

There are 21 default figures, or 22 with code-size input. The default PNG filenames match the Markdown links. To generate the qualified reference footprint plot used in this README:

```powershell
python plot_benchmarks.py --code-sizes code_sizes_O2_reference.csv `
    --footprint-note "Earlier -O2 symbol sizes; final-build size match not verified"
```

For a final matching-build footprint plot, export `bits,algorithm,bytes` from the fresh `nm` listing into `code_sizes_O2.csv` and pass that file instead. Update the footprint table and its provenance note in this document at the same time. The CSV stores function sizes, not LUT data; the plotting script adds the known shared 256-byte table as a separate marker. Do not count the ROM body as zero total implementation bytes; it is an existing dependency excluded from application-symbol sizes.

Other options:

```powershell
python plot_benchmarks.py --format both --note "ESP32-P4, configured 360 MHz"
python plot_benchmarks.py --run 'O2=results/popcount_O2_360MHz(2).csv'
python plot_benchmarks.py --help
```

The `--run FLAG=PATH` override is useful for examining a final file before renaming. `--input-dir` and `--output` support alternate directories. The script was executed against all four supplied final CSVs to generate these figures.

## 12. Limitations and conclusions

The experiment measures repeated, warmed, indirect function calls over small datasets on one board. It includes harness cost and cannot establish isolated instruction latency, cold-cache timing, hard real-time worst-case execution time or performance when the routines are inlined into a larger DSP pipeline. The same value is repeated in low/high datasets, which may affect branch and memory behavior. Random-exact inputs are a finite seeded sample; the CSV stores timing summaries, not the inputs or individual sample values. Variation between builds may include linker placement, memory state and harness changes. No statistical claim of significance follows from differences of hundredths of a cycle.

The supplied assembly explains specific `-O2` transformations, not all other compiler flags. The ROM routines are identified by call targets, but their instructions remain unknown. Code-size evidence predates the final combined-run CSVs and must be refreshed for a definitive same-build footprint comparison. Final test logs, compiler version and firmware commit should be kept with the measurements; structural validity of the CSV does not prove correctness of every function.

The most useful conclusions are:

1. **Bit density and bit position matter independently.** A one-bit input can be cheap or expensive depending on where its bit is located; Kernighan removes that dependence on position at source level.
2. **The fastest algorithm depends on integer width.** A byte lookup excels at narrow inputs, generic SWAR at 32 bits, and split SWAR at 64 bits under `-O2` in this experiment.
3. **Generic C++ is compatible with low-level optimization.** The same source template generates width-specific masks and arithmetic, while `constexpr` supports compile-time validation and table construction.
4. **Processor architecture matters.** Expressing a 64-bit computation as two independent 32-bit reductions removes multi-register arithmetic overhead and allows mask reuse in the inspected optimized build.
5. **Compiler optimization is not monotonic.** `-O2` is not always fastest and `-Os` does not necessarily have the best runtime. Split SWAR wins only under `-O2` among the measured builds.
6. **A compiler builtin is not necessarily a hardware instruction.** The ESP32-P4 builtin wrappers use ROM calls, providing a compact application footprint and competitive performance.
7. **Measure correctness, speed and storage separately.** A fast result is not useful if it is incorrect; an 18-byte wrapper is not a complete algorithm; a fixed-workload implementation is not automatically constant-time on hardware.

The population-count investigation is now sufficient to proceed to leading and trailing zero counts (CLZ and CTZ), using the same generic testing and benchmark infrastructure rather than introducing additional population-count variants.

## References and supporting material

- [Design decisions](DECISIONS.md) — rationale, alternatives, trade-offs and consequences.
- [Raw benchmark CSVs](results/) and [generated figures](plots/).
- [ESP-IDF ESP32-P4 speed optimization guide](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-guides/performance/speed.html).
- [GCC bit operation builtins](https://gcc.gnu.org/onlinedocs/gcc/Bit-Operation-Builtins.html).
- [GNU objdump documentation](https://sourceware.org/binutils/docs/binutils/objdump.html) and [GNU nm documentation](https://sourceware.org/binutils/docs/binutils/nm.html).
- [RISC-V ELF psABI specification](https://riscv-non-isa.github.io/riscv-elf-psabi-doc/).

The numerical tables are derived from the final supplied CSVs; assembly excerpts and reference symbol sizes are taken from the supplied `-O2` listings, with the build provenance caveats above. External links are provided as technical reference material, not as the source of the measured results.
