# Memory benchmark — from C to RISC-V assembly

This experiment is part of the Embedded C/C++ Lab. The goal is to understand how a simple memory-copy function behaves on a real embedded processor, why the standard library is faster, and what can be done to close the gap.

The starting point is deliberately simple: a byte-by-byte implementation of `memcpy` written in C. Rather than optimizing it immediately, I first established correctness, measured its performance, and inspected the generated RISC-V assembly. This makes it possible to connect changes in the source code to changes in the instructions executed by the processor.

## 1. Experimental setup

| Parameter | Configuration |
| --- | --- |
| Board / processor | Elecrow ESP32-P4 HMI display / ESP32-P4 (revision v1.3) |
| Framework | ESP-IDF 6.1 |
| CPU frequency | 360 MHz (configured) |
| CPU core | Core 0, main task pinned |
| Compiler optimization levels | `-O0`, `-Og`, `-Os`, `-O2` |
| Buffer sizes | 1, 4, 8, 16, 32, 64, 128, 256, 512, 1024, 2048 and 4096 bytes |
| Source and destination buffers | Separate static byte arrays, aligned to 16 bytes before applying offsets |
| Alignment cases (source, destination) | `(0, 0)`, `(1, 1)`, `(1, 3)` bytes |
| Warm-up | 10 calls per implementation and configuration |
| Measurement | 7 samples of 100 calls each |
| Timing API | `esp_cpu_get_cycle_count()` |
| Reported statistic | Median cycles per call; minimum and maximum also recorded |

The CPU frequency is kept constant across experiments to isolate software changes from clock-speed changes. The configured frequency is used for the time and throughput conversions below; the actual runtime frequency and dynamic frequency scaling have not been independently verified.

Before benchmarking, the seven memory and string functions were checked with 43 unit assertions, followed by randomized, exhaustive and adversarial tests. A manual mutation-testing exercise also detected all 11 selected intentional defects. These results establish confidence in the baseline, not a proof of correctness for every possible input.

## 2. How the benchmark works

The same benchmark runner accepts either the custom implementation or the standard `memcpy` through a function pointer. It warms up the function, measures a batch of calls, divides the elapsed cycles by the number of calls, and repeats this process seven times. Output correctness is checked outside the timed region.

The median is used because an interrupt or a scheduling event can occasionally make one sample slower than the others. The minimum and maximum are retained to show this variability. A volatile function pointer and compiler barriers help prevent the compiler from eliminating or merging the measured calls. They do not remove the cost of the benchmark loop or indirect function call, so small-buffer results include a noticeable amount of fixed overhead.

The main metrics are:

- **Cycles per call:** how many CPU cycles a complete copy takes on average within a sample.
- **Cycles per byte:** cycles per call divided by the number of bytes copied. Lower is better.
- **Throughput:** bytes copied per unit of time. Higher is better.
- **Standard-library speedup:** custom median cycles divided by standard median cycles. A value above 1 means the standard implementation is faster; a value below 1 means the custom implementation is faster.

At a constant CPU frequency of 360 MHz:

```text
Time (µs)           = cycles per call / 360
Cycles per byte     = cycles per call / bytes copied
Throughput (MB/s)   = bytes copied × 360 / cycles per call
```

Here, MB/s uses decimal megabytes, while KiB denotes 1024 bytes. The throughput counts the useful bytes copied, not the sum of bytes read and written by the memory system.

## 3. Starting point: a byte-by-byte copy

```c
void *lab_memcpy(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
    {
        d[i] = s[i];
    }
    return dest;
}
```

The function copies exactly `n` bytes and returns the original destination pointer. Using `unsigned char` allows access to an object's byte representation. As with the standard `memcpy`, the source and destination must not overlap; overlapping regions require `memmove` instead.

The algorithm has linear time complexity, O(n), and constant auxiliary space, O(1). An optimized `memcpy` has the same asymptotic complexity. The difference is how much work is done for each byte.

### What the compiler produces at `-Og`

The following excerpt comes from the actual ESP32-P4 disassembly, with addresses replaced by labels for readability:

```asm
    li      a5,0
    j       condition
loop:
    add     a4,a0,a5
    add     a3,a1,a5
    lbu     a3,0(a3)
    sb      a3,0(a4)
    addi    a5,a5,1
condition:
    bltu    a5,a2,loop
    ret
```

In the RISC-V calling convention, `a0` initially holds the destination, `a1` the source, and `a2` the byte count. Here, `a5` is used as the loop index.

| Instruction | What it does |
| --- | --- |
| `add a4,a0,a5` | Computes the destination address for this byte |
| `add a3,a1,a5` | Computes the source address for this byte |
| `lbu a3,0(a3)` | Loads one unsigned byte from the source |
| `sb a3,0(a4)` | Stores that byte in the destination |
| `addi a5,a5,1` | Increments the index |
| `bltu a5,a2,loop` | Branches back if the index is below the requested length |

Six instructions are executed per copied byte in the loop. Only two directly transfer data; the other four calculate addresses and control the loop. The destination register `a0` remains unchanged, so no extra move is required to return the original pointer.

For large buffers, the measured cost is close to six cycles per byte. This is consistent with the observed instruction count, but it does not prove that every instruction always takes one cycle. Pipelining, memory stalls and interrupts can all affect execution time.

An empirical model for the aligned `-Og` measurements is:

```text
cycles(n) ≈ 6 × n + 20
```

| Size | Predicted cycles | Measured median cycles |
| ---: | ---: | ---: |
| 16 B | 116 | 116.18 |
| 64 B | 404 | 404.32 |
| 256 B | 1556 | 1556.32 |
| 1024 B | 6164 | 6164.18 |
| 2048 B | 12308 | 12308.20 |
| 4096 B | 24596 | 24616.34 |

The approximately 20-cycle intercept includes fixed costs such as setup, calls and the benchmark loop. It is not a separately measured overhead.

## 4. What the standard implementation does differently

Inspection of the linked `memcpy` disassembly shows four strategies. These describe the implementation in this particular firmware build, not a guarantee about every standard library.

### Small copies: avoid unnecessary setup

For lengths of three bytes or fewer, the standard function goes directly to its byte-copying path. Setting up a larger word-copying loop would add overhead without transferring much data.

At four bytes it enters the more complex path, including destination alignment. This helps explain why the simple custom implementation wins for some very small, misaligned copies: the cost of choosing a faster strategy may exceed the savings from using it.

### Alignment: make word transfers more efficient

A 32-bit word contains four bytes. A four-byte-aligned address is a multiple of four. The standard implementation checks the low two bits of the destination address (`andi` with a mask of 3), then copies up to three individual bytes until the destination is aligned.

```text
address & 3 == 0  →  four-byte aligned
```

Both pointers advance together, so whether the source also becomes aligned depends on their original offsets:

| Source offset | Destination offset | Prefix bytes copied | Source offset modulo 4 afterwards |
| ---: | ---: | ---: | ---: |
| 0 | 0 | 0 | 0 |
| 1 | 1 | 3 | 0 |
| 1 | 3 | 1 | 2 |

The last case is important. Advancing both pointers by the same amount cannot make them simultaneously aligned unless their original addresses have the same remainder modulo four. The standard function still performs word loads from the source in the different-misalignment case, so its source loads remain unaligned. The measured slowdown is consistent with an unaligned-load penalty, although the exact hardware cost has not been isolated separately.

### Word copying: transfer four bytes instead of one

The standard function uses `lw` (load word) and `sw` (store word) for its scalar word-copying loop. In this loop, both pointers advance by four bytes per iteration. Five instructions transfer four bytes instead of six instructions transferring one byte.

```text
Byte loop:  6 instructions / 1 byte  = 6.00 instructions/byte
Word loop:  5 instructions / 4 bytes = 1.25 instructions/byte
```

The word loop also advances the pointers directly instead of calculating `base + index` for each byte. This reduces the amount of loop bookkeeping.

### Loop unrolling: transfer 36 bytes per iteration

For sufficiently large word-aligned destination regions, the standard function loads nine consecutive 32-bit words into nine registers, advances both pointers by 36 bytes, stores the nine words, and checks the remaining length.

```text
9 word loads + 9 word stores + 4 supporting instructions
= 22 instructions for 36 bytes
= 0.611 instructions/byte
```

Grouping transfers in this way amortizes loop control over more data and can also improve instruction scheduling. The function uses its scalar word loop for the remaining complete words, then copies the final zero to three bytes individually. This is often called tail handling.

The unrolled path is not SIMD: it consists of multiple scalar RISC-V word loads and stores. SIMD is a separate optimization to investigate later.

The theoretical ratio of the two main loop instruction counts is `6 / (22 / 36) ≈ 9.82×`. The measured aligned speedup at 4096 bytes is 9.65×. The close match is useful evidence for why the standard implementation is faster, but instruction counts alone are not a general predictor of CPU cycles.

## 5. Measured baseline results (`-Og`)

### Aligned buffers

| Buffer size | Custom cycles | Standard cycles | Standard speedup |
| ---: | ---: | ---: | ---: |
| 1 B | 26.12 | 22.09 | 1.18× |
| 4 B | 44.29 | 29.09 | 1.52× |
| 8 B | 68.13 | 36.11 | 1.89× |
| 16 B | 116.18 | 45.13 | 2.57× |
| 32 B | 212.18 | 65.11 | 3.26× |
| 64 B | 404.32 | 83.17 | 4.86× |
| 128 B | 788.32 | 121.17 | 6.51× |
| 256 B | 1556.32 | 187.25 | 8.31× |
| 512 B | 3092.21 | 350.16 | 8.83× |
| 1 KiB | 6164.18 | 666.25 | 9.25× |
| 2 KiB | 12308.20 | 1302.25 | 9.45× |
| 4 KiB | 24616.34 | 2551.25 | 9.65× |

As the buffer grows, the fixed costs become less important and the efficiency of the main copying loop dominates. This is why the speedup increases with buffer size.

### Effect of alignment on 4096-byte copies

| Offsets (src, dst) | Custom cycles | Standard cycles | Standard cycles/byte | Standard speedup |
| --- | ---: | ---: | ---: | ---: |
| `(0, 0)` | 24616.34 | 2551.25 | 0.623 | 9.65× |
| `(1, 1)` | 24616.31 | 2572.38 | 0.628 | 9.57× |
| `(1, 3)` | 24616.39 | 3590.19 | 0.877 | 6.86× |

The custom byte loop is practically insensitive to these offsets. The standard implementation takes approximately 0.83% more cycles for equal misalignment and 40.72% more cycles for different misalignment compared with its aligned result. This matches the destination-alignment strategy observed in its disassembly.

For aligned 4096-byte buffers, the custom function achieves about 59.9 MB/s, compared with 578.0 MB/s for the standard function at the configured 360 MHz. Different misalignment reduces the latter to about 410.7 MB/s. These are effective warm-buffer throughputs, not peak physical memory bandwidth.

### A case where the simple implementation wins

| Four-byte copy | Custom cycles | Standard cycles | Custom cycle reduction |
| --- | ---: | ---: | ---: |
| Same misalignment `(1, 1)` | 44.09 | 51.25 | 14.0% |
| Different misalignment `(1, 3)` | 44.09 | 49.17 | 10.3% |

For these two small-copy cases, the custom implementation has a lower measured cycle count. The standard function has an alignment/setup cost starting at four bytes; the simpler function avoids that cost. This does not make the custom function generally faster, but shows why performance should be evaluated for the intended workload rather than for only one buffer size.

## 6. Effect of compiler optimization

The C baseline was benchmarked using four optimization configurations. The following results are the measured median cycles for an aligned 4096-byte copy.

| Flag | Compiler objective | Median cycles | Cycles/byte | Latency at 360 MHz (µs) | Speedup vs. `-Og` |
| --- | --- | ---: | ---: | ---: | ---: |
| `-O0` | Disable most optimizations | 77926.55 | 19.025 | 216.46 | 0.316× |
| `-Og` | Debug-friendly optimization | 24616.34 | 6.010 | 68.38 | 1.000× |
| `-Os` | Optimize for code size | 36899.87 | 9.009 | 102.50 | 0.667× |
| `-O2` | Optimize for performance | 20522.93 | 5.010 | 57.01 | 1.199× |

No changes to the copying algorithm are required to obtain these differences. The compiler can select different register allocations, address calculations and loop structures at different optimization levels.

- `-O0` is the slowest in this experiment, taking about 3.17 times as many cycles as `-Og`.
- `-Os` takes about 50% more cycles than `-Og`. Optimizing code size does not necessarily optimize execution time.
- `-O2` is the fastest of the four measured configurations, giving about 1.20× the throughput of `-Og`, or a 16.6% reduction in cycles per call.

The exact reasons for the `-O0`, `-Os` and `-O2` results should be established by examining their disassembly. The measurements alone do not establish which specific instructions changed, whether stack spills occurred, or how much code size was saved. In particular, code size must be measured separately before claiming a size advantage for `-Os`.

The `-O2` baseline is a useful reference for subsequent algorithmic optimization: comparing a manually optimized function compiled at `-O2` with a naive function compiled at `-O0` would mix the effects of compiler and algorithm changes.

## 7. Next implementations

The original byte-copy function remains unchanged as a reference. The following variants are planned; no performance results are claimed for them yet.

| Variant | Idea | What to investigate |
| --- | --- | --- |
| `lab_memcpy_ptr` | Increment byte pointers directly | Does the compiler generate a cheaper loop, or already optimize indexing equivalently? |
| `lab_memcpy_word` | Transfer four bytes at a time | Alignment, aliasing rules, prefixes and tails |
| `lab_memcpy_unrolled` | Copy several words per iteration | Loop overhead, register pressure and code size |
| `lab_memcpy_simd` | ESP32-P4 PIE vector transfers | 128-bit loads/stores, alignment, ABI/context requirements and memory capabilities |
| `lab_memcpy_hybrid` | Choose a strategy based on size and alignment | Whether dispatch overhead is justified for the workload |

Word copying must not blindly dereference a `uint32_t *` cast from an arbitrary byte pointer. Even if the processor can execute an unaligned load, C still imposes alignment and aliasing requirements. An explicitly target-specific implementation can use GCC's `may_alias` extension with proper alignment, or carefully written assembly. A scalar byte fallback is needed when the optimized path's requirements are not met.

Each variant must pass the existing functional tests and expanded alignment/length tests before benchmarking. Particular attention should be paid to zero-length copies, small copies, all offset combinations, non-multiple-of-word/vector lengths, and unchanged bytes surrounding the destination.

For the SIMD experiment, the ESP32-P4 provides Espressif's PIE extension with 128-bit vector operations. This is not the standard RISC-V V extension. An initial implementation should use appropriately aligned, SIMD-accessible memory, verify the instruction and calling-convention requirements for the target/toolchain, and fall back safely for other inputs. SIMD is worth testing rather than assuming it is always faster.

## 8. Reproducing the experiment

With the project configured for the ESP32-P4, select an optimization level in `idf.py menuconfig` under **Compiler options → Optimization Level**. Keep the CPU frequency, core affinity, benchmark code and input configurations unchanged across runs.

```sh
idf.py build
idf.py flash monitor
```

Check that the tests pass, save the CSV header and benchmark data rows from the serial monitor, and retain the disassembly of the measured custom function. Replace `PROJECT.elf` below with the actual firmware ELF name:

```sh
riscv32-esp-elf-objdump -S --disassemble=lab_memcpy build/PROJECT.elf
riscv32-esp-elf-objdump -d --disassemble=memcpy build/PROJECT.elf
```

Verify the effective compiler flags in `build/compile_commands.json`. Recording the exact ESP-IDF/toolchain version, Git commit, build flags and relevant configuration alongside each experiment makes future comparisons more reproducible.

### Repository layout

```text
benchmarks/memory/
├── README.md
├── assembly/
│   ├── lab_memcpy_O0.asm
│   ├── lab_memcpy_Og.asm
│   ├── lab_memcpy_Os.asm
│   ├── lab_memcpy_O2.asm
│   └── standard_memcpy_Og.asm
├── results/
│   ├── memcpy_O0_360MHz.csv
│   ├── memcpy_Og_360MHz.csv
│   ├── memcpy_Os_360MHz.csv
│   └── memcpy_O2_360MHz.csv
└── plot_benchmarks.py
```

This is the suggested layout. Store one standard-library disassembly if its instruction sequence is unchanged across builds; if it changes, retain the distinct versions. Ignore address-only relocation differences when comparing. Check the library's applicable license before publishing a complete disassembly. The custom disassembly files are inspection listings, not assembly sources intended to be compiled.

## 9. Limitations and takeaways

These results describe repeated copies between the same small static buffers after warm-up. Cold-cache behavior, larger working sets, PSRAM, concurrent tasks and real-time latency constraints have not yet been characterized. The benchmark includes indirect-call and loop overhead and does not measure isolated memory instruction latency. Throughput calculations use the configured CPU frequency. The results should not be generalized to every processor, memory region or application.

The most important lesson is that two implementations of the same O(n) algorithm can have very different performance. The naive implementation spends most of its loop instructions on address calculation and control. The standard implementation moves more data per instruction, reduces loop overhead, and handles alignment and tails explicitly. Compiler optimization helps too, but the data show why understanding the generated assembly and the target hardware still matters.

The next goal is not simply to beat the standard library. It is to measure how much each optimization contributes, identify when it is useful, and understand the correctness and portability trade-offs involved.

## References

- [ESP-IDF — ESP32-P4 speed optimization guide](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-guides/performance/speed.html)
- [ESP-IDF — ESP32-P4 project configuration reference](https://docs.espressif.com/projects/esp-idf/en/latest/esp32p4/api-reference/kconfig-reference.html)
- [Espressif — ESP32-P4 PIE capabilities](https://developer.espressif.com/blog/2024/12/pie-introduction/)
- [ESP-IDF — ESP32-P4 heap memory allocation and SIMD-capable memory](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-reference/system/mem_alloc.html)
- [GCC — Common type attributes (`may_alias`)](https://gcc.gnu.org/onlinedocs/gcc/Common-Type-Attributes.html)
