# Design decisions behind the zero-count benchmark

[Results and plots](README.md) · [Timing data](results/) · [Function sizes](code_sizes_O2.csv) · [Disassembly](assembly/)

## Why I kept two kinds of random input

A random 64-bit word almost always has a one close to either end. The chance of seeing at least 16 trailing zeros is just 1 in 65,536. In a batch of 256 uniform random words, the expected number of such inputs is less than one hundredth.

That matters here because 16 is exactly where the builtin first overtook the byte lookup table for nonzero 64-bit CTZ inputs in the `-O2` sweep. A perfectly good uniform sample could miss that transition altogether.

I kept the uniform test to represent unrestricted words and added a separate sweep that gives every possible zero count its own dataset. Each experiment answers a different question. The uniform sample measures a particular mix of inputs. The sweep shows what happens when the first set bit moves.

## What counts as a valid input

The functions accept unsigned 8-, 16-, 32- and 64-bit integers. Width is part of the result. For example, the integer 1 has seven leading zeros as a `uint8_t` and 31 as a `uint32_t`. A wider loop counter is useful for exhaustive testing, but the value passed to the algorithm and its reference must have the intended type. Otherwise both can agree while testing the wrong width.

I defined CLZ and CTZ of zero as the input width. That gives each operation a result for every input and leaves a distinct value for an empty bit mask. The builtin wrappers check zero before calling the runtime helpers.

### Three ways to hold the count fixed

The table shows 8-bit examples with a requested count of three. For CLZ the first one is fixed from the left. For CTZ it is fixed from the right.

| CSV distribution | CLZ example | CTZ example | What varies |
| --- | --- | --- | --- |
| `single` | `00010000` | `00001000` | Only the first one is set |
| `dense` | `00011111` | `11111000` | Every bit beyond that one is set |
| `random_exact` | `00010110` | `10101000` | The remaining positions are randomized |

I used `std::countl_zero` and `std::countr_zero` to check each controlled input before timing. A second check with `std::popcount` catches a mislabeled pattern. For example, `00010110` has the requested three leading zeros, but it cannot be a valid dense input because it contains only three ones instead of five.

At a count equal to the width, all three generators produce zero. These rows exercise the zero path under each label. The crossover analysis excludes them because they represent the same word. In the CSV, `-1` identifies the separate `uniform_random` dataset, which has no fixed count.

## Why I compared these implementations

| Variant | Question behind it |
| --- | --- |
| `naive` | How much does testing successive bit positions cost? |
| `shift` | Does checking a fixed end bit make the common early exit cheaper? |
| `binary` | Does halving the search range offset the cost of variable shifts and branches? |
| `lut` | How much work can a byte lookup remove, and when does scanning another byte become expensive? |
| `builtin` | What code does the compiler generate for the operation on this target? |
| `popcount` | How much does it cost to reuse the population-count implementation after transforming the input? |
| `debruijn` | Can one multiply and a small shared table give predictable results on 32-bit words? |

### One De Bruijn table for both directions

The shared table maps a word containing exactly one set bit to its bit position. Its 32 entries are generated at compile time from `0x077CB531U`. The constant check tracks the 32 possible indices in a bit mask and detects collisions.

For CTZ, `x & -x` isolates the lowest one. For CLZ, the intermediate word after propagation contains several ones. Using an 8-bit illustration, `00101000` becomes `00111111`. XOR with a copy shifted right by one produces `00100000`. That last step makes the input suitable for the same table. In the 32-bit implementation, CLZ returns `31 - position`.

The multiplication keeps the low 32 bits of the product. Shifting that result right by 27 leaves a five-bit index, enough to select any of the 32 entries. The optimized [CLZ](assembly/O2/clz_debruijn_u32.asm) and [CTZ](assembly/O2/ctz_debruijn_u32.asm) listings both load from `0x40026e60`, confirming that the two functions share the table.

## What a cycle measurement includes

| Setting | Value |
| --- | --- |
| Target | ESP32-P4 at 360 MHz |
| Optimization settings | `-O0`, `-Og`, `-Os`, `-O2` |
| Input generator | `std::mt19937_64`, seeded with 42 |
| Dataset | 256 values of one integer width |
| Warm-up | One untimed pass per variant |
| Timed sample | Four passes over the array, 1,024 function calls |
| Reported result | Minimum, median and maximum of seven sample averages, in cycles per call |

Within each dataset, every variant receives the same array. The [benchmark harness](../../../main/benchmark_bits.cpp) runs CLZ for all four widths before CTZ. The random engine advances between datasets, so the two directions can see different random words. The seed and traversal order define the intended sequence. The timing CSVs record the workload labels and aggregate results.

The timer reads the CPU cycle counter around the repeated loop. A volatile function pointer keeps the call indirect. The loop accumulates a checksum, and the compiler barriers keep that result live across the timing boundary. Dataset generation, reference checks, sorting, serial output and the FreeRTOS delay all happen outside the timed interval.

I used each row's median for the comparisons. In the key results table, the naive speedup and the builtin speedup use the same denominator. For example, the 32-bit CTZ winner took 21.03 cycles on uniform words. Dividing 29.33 by 21.03 gives **1.39×** against naive. Dividing 37.03 by 21.03 gives **1.76×** against the builtin.

### Why the baseline stays in the data

The baseline returns the low bit of its input through the same call interface. I measured it once per width and direction on uniform random inputs. It gives an idea of how much the loop, input access, call and checksum cost together.

For 64-bit CTZ, the shift loop took 27.92 cycles at `-Og` and 27.98 at `-O2`. The corresponding baselines were 12.05 and 13.08. Subtracting them would reverse the ordering of two almost identical results. I kept the measured cycles intact because the baseline is only an estimate of the overhead in another function.

## What changed in the generated code

### 32-bit CTZ and the cost of indexing an array

The clearest reversal was between De Bruijn and the builtin. Each build provides 192 direct comparisons on nonzero controlled inputs, covering 32 counts, three patterns and both directions.

| Build | Lower median for De Bruijn than for the builtin | Range of the 96 De Bruijn CTZ medians |
| --- | ---: | ---: |
| `-O0` | 0 of 192 | 82.38 cycles throughout |
| `-Og` | 192 of 192 | 22.05 cycles throughout |
| `-Os` | 192 of 192 | 22.10–26.96 cycles |
| `-O2` | 192 of 192 | 21.03 cycles throughout |

Both De Bruijn listings contain the multiply. The more revealing difference is how the code obtains the table entry. The [80-byte `-O0` function](assembly/O0/ctz_debruijn_u32.asm) creates a 32-byte stack frame, reloads the input and calls `std::array::operator[]` before loading the byte. The [44-byte `-O2` function](assembly/O2/ctz_debruijn_u32.asm) computes the address in registers and loads the byte directly with `lbu`. It makes no function call.

The builtin still calls `__ctzsi2` for a nonzero input in [`-O0`](assembly/O0/ctz_builtin_u32.asm) and [`-O2`](assembly/O2/ctz_builtin_u32.asm). Its stack frame shrank from 48 bytes to 16. The two variants benefited differently from optimization. On uniform words the builtin went from 64.36 to 37.03 cycles, while De Bruijn went from 82.38 to 21.03.

### 64-bit shifts on a 32-bit core

The shift loops carry bits between two registers. In the [CTZ listing](assembly/O2/ctz_shift_u64.asm), the first low-bit test can return immediately. When the loop runs, it shifts the low half right, moves a bit from the upper half into the vacated position and shifts the upper half right. The [CLZ loop](assembly/O2/clz_shift_u64.asm) goes in the other direction and tests the top bit of the upper half.

The byte lookup loop has a different cost. It extracts one byte at a time and only reads the table after finding a nonzero byte. In the [`-O2` CTZ listing](assembly/O2/ctz_lut_u64.asm), `bltz` at `0x400086ae` skips an upper-half shift while the offset is below 32. At offset 32 the path changes and the loop has also reached its fifth byte. Both changes occur together. The measured 16.14-cycle increase from 31 to 32 trailing zeros includes both effects.

### Why six binary-search steps can still cost more

A binary search for the highest one in a nonzero 64-bit word takes six steps. The shift distances are 32, 16, 8, 4, 2 and 1. The compiler has several ways to implement each step on this 32-bit core.

| 64-bit binary CLZ | Function bytes | Uniform median cycles/call | How the shift is implemented |
| --- | ---: | ---: | --- |
| [`-Os`](assembly/Os/clz_binary_u64.asm) | 88 | 250.47 | Saves the step, calls `__lshrdi3` and reloads the step on each pass |
| [`-O2`](assembly/O2/clz_binary_u64.asm) | 94 | 129.47 | Uses shifts, branches and an OR across the register pair |

The smaller body saved six bytes and took **121 more cycles** on the uniform dataset. The disassembly shows six helper calls on the nonzero `-Os` path and none on the `-O2` path. The timings cover the complete functions, so they cannot isolate the share of that difference due to the calls. The size plots below use only `-O2` symbols.

## Code size at `-O2`

### How I counted the bytes

I measured the function symbols in the linked executable. The [size CSV](code_sizes_O2.csv) keeps the same `bits,algorithm,bytes` columns as the population-count benchmark. A name such as `ctz_debruijn` records both the direction and the algorithm. The [plotting script](plot_benchmarks.py) matches it to `ctz` and `debruijn` at the same width in the [timing CSV](results/zerocount_O2_360MHz.csv).

The CSV contains 50 implementations and eight baseline functions. Each byte count agrees with the instruction bytes in its [`-O2` listing](assembly/O2/). The baselines are useful for checking the harness, so I kept them in the CSV and excluded them from the comparisons.

![CLZ and CTZ linked function bytes on a common scale for 8-, 16-, 32- and 64-bit inputs](plots/O2_code_size.png)

Each cell below gives **CLZ / CTZ function bytes**. This is the same measurement as the bars, with exact values for each pair.

| Implementation | 8-bit | 16-bit | 32-bit | 64-bit |
| --- | ---: | ---: | ---: | ---: |
| Naive | 32 / 26 | 32 / 26 | 38 / 32 | 72 / 68 |
| Shift | 38 / 30 | 36 / 30 | 28 / 30 | 40 / 44 |
| Binary search | 54 / 64 | 38 / 38 | 36 / 36 | 94 / 94 |
| Byte LUT | 22 / 22 | 44 / 44 | 66 / 78 | 82 / 74 |
| Builtin | 26 / 24 | 26 / 24 | 26 / 26 | 30 / 30 |
| Popcount-based | 58 / 52 | 94 / 82 | 104 / 82 | 212 / 176 |
| De Bruijn | — | — | 78 / 44 | — |

At 32 bits, De Bruijn shows the largest size difference between directions. CLZ needs **34 more bytes** than CTZ to prepare the highest set bit and convert the result.

At 64 bits, the largest bodies are the [CLZ](assembly/O2/clz_popcount_u64.asm) and [CTZ](assembly/O2/ctz_popcount_u64.asm) implementations built around population count. Both contain the mask-and-add stages and multiplications of the bit count itself. CLZ also has to spread the highest one down the word. For uniform 64-bit CLZ, the popcount approach used **212 bytes and 145.05 cycles**. Shift used **40 bytes and 28.19 cycles**. The compiler placed the counting instructions inside the caller, so reusing the C++ function did little to keep the code small.

### What I included in the speed comparison

![Median cycles versus symbol bytes at -O2. Each dotted line shows the extra space used by one whole table.](plots/O2_code_size_vs_cycles.png)

Each filled marker pairs a function's byte count with its median cycles per call on uniform inputs. I used one input distribution for all points so that each function has a single timing in each panel. Both axes are logarithmic. An open marker adds the full lookup table to that function. The line runs horizontally because the measured execution is identical.

There are three different storage costs to keep separate.

| Cost | What the plot counts | Example |
| --- | --- | --- |
| Function body | The linked symbol, including any instructions that call a helper | Each 32-bit builtin wrapper occupies 26 bytes |
| Lookup data | One complete table at the open marker, shared where applicable | All CTZ byte lookups use the same 256-byte table |
| External helper | The timing includes the call and the helper's work. Its body lies outside the plotted symbol | The [32-bit CTZ wrapper](assembly/O2/ctz_builtin_u32.asm) calls `__ctzsi2` |

The 32-bit CLZ wrapper calls `__clzsi2`. The 64-bit wrappers call `__clzdi2` and `__ctzdi2`. A small wrapper alone says little about the amount of work done inside the call.

For 32-bit CTZ alone, the byte LUT uses `78 + 256 = 334` bytes. De Bruijn uses `44 + 32 = 76`. The difference drops from **258 bytes to 2 bytes** if 8-bit CTZ already uses the byte table and the De Bruijn table would be new. The [8-bit](assembly/O2/ctz_lut_u8.asm) and [32-bit](assembly/O2/ctz_lut_u32.asm) loads both address `0x40026e80`. The CLZ table lives separately at `0x40026f80`.

### Choosing two 32-bit functions together

Suppose a firmware module needs both directions and starts with neither table linked. The table below adds both function bodies and counts each distinct table once. Times are the individual uniform medians for the two operations. These are estimates from the measured symbols. The actual change in firmware size also depends on alignment, linker decisions and the other code already present.

| CLZ / CTZ choice | Code | Distinct tables | Code + data | CLZ cycles | CTZ cycles |
| --- | ---: | ---: | ---: | ---: | ---: |
| Shift / Shift | 58 B | 0 B | **58 B** | 24.83 | 22.93 |
| Shift / De Bruijn | 72 B | 32 B | **104 B** | 24.83 | **21.03** |
| De Bruijn / De Bruijn | 122 B | 32 B | **154 B** | 34.07 | **21.03** |
| Byte LUT / De Bruijn | 110 B | 288 B | **398 B** | **20.14** | **21.03** |
| Byte LUT / Byte LUT | 144 B | 512 B | **656 B** | **20.14** | 22.07 |

For an event handler, the **104-byte pair** gives a useful compromise. Replacing the CTZ shift loop with De Bruijn added 46 bytes and saved 1.90 cycles on uniform CTZ inputs. The bigger benefit appeared in the controlled sweep. With 31 trailing zeros and a nonzero `random_exact` input, shift took **147.05 cycles** and De Bruijn still took **21.03**.

Sharing the De Bruijn table across both functions can look attractive. For uniform CLZ inputs, keeping the shift loop instead saved 50 bytes and 9.24 cycles per call. The result changes for long runs of leading zeros, where De Bruijn won the 24–31 range of the `random_exact` sweep. That is why I kept the [zero-count curves](plots/O2_cycles_random_exact.png) alongside the size comparison.

## How I compared the builds

There are two ways to read the results. Within a build, I compared different algorithms on the same dataset. Across builds, I held the algorithm, operation and width fixed and compared the four medians for the same workload label.

On uniform inputs, the second comparison gives 50 combinations after excluding the baselines. Of those, `-O2` had the lowest median outright in 18, `-Og` in 17 and `-Os` in 13. Two ties at the printed precision came from 8-bit and 32-bit CTZ using the LUT, both between `-Os` and `-O2`. This count gives each combination equal weight. A firmware workload dominated by one operation can favor a different build.

## How much confidence to place in a small difference

Every timing file contains 4,720 unique rows. For each row I calculated the relative spread as `100 × (max − min) / median`. The table summarizes those spreads across all rows, including the eight baselines per build.

| Build | Median spread | 95th percentile |
| --- | ---: | ---: |
| `-O0` | 0.081% | 2.462% |
| `-Og` | 0.058% | 2.356% |
| `-Os` | 0.145% | 6.153% |
| `-O2` | 0.077% | 4.531% |

One example of the spread is the 64-bit CLZ shift loop at `-O2` with zero leading zeros. The dense case ranged from 16.14 to 23.03 cycles, with a median of 23.02. The single-bit and random-exact cases had medians of 16.06 and 16.13. In all three cases the high bit was set, so the assembly takes the same early return. Loop length alone cannot explain that gap.

Identical medians can hide variation. Across the 96 nonzero controlled cases, every `-O2` De Bruijn CTZ median rounded to 21.03 cycles, yet the largest sample average reached 23.12. And each sample averages 1,024 calls. These results describe repeatability at the batch level. They give no upper bound on the latency of an individual call.
