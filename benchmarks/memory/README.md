# Memory benchmark — from C to RISC-V assembly

This experiment is part of the Embedded C/C++ Lab. It starts with a simple byte-by-byte implementation of `memcpy` and follows it all the way to hardware-accelerated memory copying on an ESP32-P4. The objective is not to replace a mature standard library everywhere, but to understand why different implementations behave differently on a real processor.

The exercise combines C implementations, C++ test and benchmark infrastructure, compiler-generated RISC-V disassembly, handwritten Espressif PIE assembly and reproducible performance measurements. Correctness comes before optimization: the final variants pass the expanded exhaustive and stress tests (see [testing methodology](../../docs/fundamentals/memory_testing.md)).

> **Final implementation results:** the four benchmark exports contain the complete variant set and identical input grids.

## Key results

- **532,480 exhaustive test executions passed** across eight custom memory-copy implementations and four compiler optimization levels.
- **29.30× speedup** over the original byte-by-byte implementation for aligned 4096-byte copies at `-O2`.
- **3.81× speedup** over the standard library's `memcpy` for aligned 4096-byte copies at `-O2`.
- **0.171 cycles per byte** using unrolled 128-bit SIMD instructions.
- **2.11 GB/s effective copy throughput** for aligned 4096-byte warm-buffer copies at the configured 360 MHz CPU frequency.
- **100% mutation detection rate** for the 11 selected intentional defects in the original memory and string implementations.

| Implementation | Median cycles | Cycles/byte | Speedup vs. standard | Symbol bytes |
| --- | ---: | ---: | ---: | ---: |
| Indexed byte | 20520.38 | 5.0099 | 0.13× | 24 |
| Pointer byte | 20520.38 | 5.0099 | 0.13× | 24 |
| Word | 5163.05 | 1.2605 | 0.52× | 170 |
| Unrolled byte | 12316.34 | 3.0069 | 0.22× | 90 |
| Unrolled word | 2866.15 | 0.6997 | 0.93× | 232 |
| SIMD | 1083.27 | 0.2645 | 2.46× | 146 |
| Unrolled SIMD (×4) | 700.26 | 0.1710 | 3.81× | 150 |
| Hybrid | 1083.27 | 0.2645 | 2.46× | 154 |
| Standard memcpy | 2670.08 | 0.6519 | 1.00× | 210 |

Symbol bytes are the size of the named routine alone; SIMD kernels and shared helpers are accounted for separately in the code-size section.

![Speedup relative to standard memcpy at O2, alignment cases page 1](plots/O2_speedup_page1.png)

*Figure 1 — Speedup relative to the standard library. Above 1× means the custom implementation is faster. [Additional alignment cases](plots/O2_speedup_page2.png).*

- [Memory benchmark — from C to RISC-V assembly](#memory-benchmark--from-c-to-risc-v-assembly)
  - [Key results](#key-results)
  - [1. Experimental setup](#1-experimental-setup)
  - [2. Benchmark methodology](#2-benchmark-methodology)
  - [3. Starting point: a byte-by-byte copy](#3-starting-point-a-byte-by-byte-copy)
    - [What the compiler produces at `-Og`](#what-the-compiler-produces-at--og)
  - [4. What the standard implementation does differently](#4-what-the-standard-implementation-does-differently)
    - [Small copies: avoid unnecessary setup](#small-copies-avoid-unnecessary-setup)
    - [Alignment: make word transfers more efficient](#alignment-make-word-transfers-more-efficient)
    - [Word copying: transfer four bytes instead of one](#word-copying-transfer-four-bytes-instead-of-one)
    - [Loop unrolling: transfer 36 bytes per iteration](#loop-unrolling-transfer-36-bytes-per-iteration)
  - [5. The optimized implementations](#5-the-optimized-implementations)
    - [Pointer arithmetic, wider accesses and unrolling](#pointer-arithmetic-wider-accesses-and-unrolling)
  - [6. Compiler optimization results](#6-compiler-optimization-results)
  - [7. Performance across buffer sizes and alignments](#7-performance-across-buffer-sizes-and-alignments)
    - [Alignment comparison](#alignment-comparison)
    - [Small buffers and crossover behavior](#small-buffers-and-crossover-behavior)
  - [8. SIMD and the hybrid strategy](#8-simd-and-the-hybrid-strategy)
    - [The C wrapper](#the-c-wrapper)
    - [The final hybrid implementation](#the-final-hybrid-implementation)
  - [9. Compiled code size](#9-compiled-code-size)
  - [10. Correctness and validation](#10-correctness-and-validation)
    - [Data integrity](#data-integrity)
  - [11. Reproduce the experiment](#11-reproduce-the-experiment)
    - [Repository layout](#repository-layout)
    - [Generate the plots](#generate-the-plots)
  - [12. Limitations and takeaways](#12-limitations-and-takeaways)
  - [References](#references)


## 1. Experimental setup

| Parameter | Configuration |
| --- | --- |
| Board / processor | Elecrow ESP32-P4 HMI display / ESP32-P4 revision v1.3 |
| Framework | ESP-IDF 6.1 |
| CPU frequency | 360 MHz (configured) |
| CPU affinity | Main task pinned to core 0 |
| Compiler optimization levels | `-O0`, `-Og`, `-Os`, `-O2` |
| Copy lengths | 38 lengths from 1 to 4096 bytes |
| Alignment configurations | 9 source/destination offset pairs |
| Implementations | 8 custom routines plus standard `memcpy` |
| Benchmark configuration | Original harness: 10 warm-up calls, 7 samples of 100 calls |
| Timing API | `esp_cpu_get_cycle_count()` |
| Recorded statistics | Minimum, median and maximum cycles per call |

The final runner source and serial validation logs were not included with these exports. The harness settings above are the previously documented settings; confirm they are unchanged if reproducing the final build. The CPU frequency is configured rather than independently measured.

The CSVs contain the following lengths and offsets:

```text
1, 2, 3, 4, 5, 7, 8, 9, 15, 16, 17, 31, 32, 33, 35, 36, 37, 63, 64, 65, 80, 96, 112, 127, 128, 129, 192, 255, 256, 257, 384, 511, 512, 513, 768, 1024, 2048, 4096

(0,0), (1,1), (1,3), (0,4), (1,5), (2,2), (3,3), (8,8), (15,15)
```

The additional lengths around 4-, 16-, 36- and 64-byte boundaries make setup costs, alignment prefixes and tail handling visible. Each export has 342 rows (38 × 9), with nine measured implementations per row. Across four exports this is 1,368 input/build configurations, or 12,312 implementation-level records.

## 2. Benchmark methodology

The benchmark accepts a function pointer with the `memcpy` signature, warms up the function, measures a batch of repeated calls with the CPU cycle counter, and divides the elapsed cycles by the number of calls. The median of the samples is reported alongside the minimum and maximum. Correctness checks belong outside the timed region.

Repeated calls improve timing resolution; a median is less sensitive to occasional scheduling events than a mean. The volatile function pointer and compiler barriers in the original harness help prevent the compiler from removing repeated operations. The measurement still includes indirect-call and benchmark-loop overhead, particularly relevant to small buffers.

```text
Latency (µs)        = median cycles / 360
Cycles per byte     = median cycles / copy length
Throughput (MB/s)   = copy length × 360 / median cycles
Speedup vs standard = standard median cycles / custom median cycles
```

The speedup convention is consistent across the final exports: above 1× is better than the standard library; below 1× is worse. The plotting script recomputes the metrics from the median columns. Throughput counts useful bytes copied, not the sum of read and write traffic. MB/s and GB/s are decimal units.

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

An empirical model for the original aligned `-Og` development measurements is:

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
(address & 3) == 0  →  four-byte aligned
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

The unrolled path is not SIMD: it consists of multiple scalar RISC-V word loads and stores. The separate PIE SIMD experiment is discussed in Section 7.

The theoretical ratio of the two main loop instruction counts is `6 / (22 / 36) ≈ 9.82×`. In the final aligned `-Og` dataset the standard library is approximately 9.65× faster than the indexed baseline at 4096 bytes. The close match is useful evidence for why the standard implementation is faster, but instruction counts alone are not a general predictor of CPU cycles.

## 5. The optimized implementations

All routines retain the same basic `memcpy` contract: valid, non-overlapping source and destination ranges, exactly `n` bytes copied and the original destination returned. Overlapping ranges require `memmove`. The PIE variants additionally require compatible memory and an appropriate execution context.

| Implementation | Strategy | Main trade-off |
| --- | --- | --- |
| Indexed byte | Copy one byte per iteration | Simple; high loop cost |
| Pointer byte | Increment pointers directly | Compiler may already perform this transformation |
| Word | Copy 32-bit words | Alignment, aliasing, tail handling |
| Unrolled byte | Copy several bytes per iteration | Less loop control, still narrow memory accesses |
| Unrolled word | Copy four words (16 bytes) per bulk iteration | Less loop control; scalar fallback if alignment differs |
| SIMD | PIE load/store of a 16-byte block | Wrapper overhead and memory constraints |
| Unrolled SIMD | Four 128-bit transfers per bulk iteration | Extra setup and remainder handling |
| Hybrid | Single-register SIMD for compatible sizes/offsets, standard fallback otherwise | More robust misalignment performance, not a measured optimal threshold selector |
| Standard `memcpy` | Linked general-purpose implementation | Mature scalar strategy, small-copy and alignment handling |

### Pointer arithmetic, wider accesses and unrolling

Pointer notation does not guarantee faster machine code. The compiler can translate indexed loops into pointer-based loops. In the final `-Og` aligned 4096-byte run, the pointer variant is slower than the indexed baseline; at `-O2`, both have the same median cycle count.

Word copying moves four bytes per load/store instead of one. A GCC-specific `word_t` with the `may_alias` attribute can relax type-based alias analysis, but does not relax alignment. This lab uses a byte prefix to align both pointers when their relative alignment permits, then complete words and a final byte tail. If the offsets differ modulo four, the word-based variants fall back to byte copying.

Loop unrolling repeats the load/store operations inside one iteration, reducing the number of loop branches and counter updates per byte. Unrolling byte copies and word copies separately helps isolate the effect of wider accesses from the effect of fewer iterations. Unrolling can increase instruction footprint and register pressure, so more unrolling does not automatically mean better performance.

## 6. Compiler optimization results

Aligned 4096-byte median cycles, from the four final exports:

| Implementation | -O0 | -Og | -Os | -O2 | -Og / -O2 |
| --- | ---: | ---: | ---: | ---: | ---: |
| Indexed byte | 77924.97 | 24617.23 | 36898.77 | 20520.38 | 1.20× |
| Pointer byte | 61539.23 | 28713.21 | 36898.84 | 20520.38 | 1.40× |
| Word | 19555.97 | 7201.21 | 8228.76 | 5163.05 | 1.39× |
| Unrolled byte | 62578.15 | 22576.24 | 13335.46 | 12316.34 | 1.83× |
| Unrolled word | 12885.81 | 3364.24 | 3374.23 | 2866.15 | 1.17× |
| SIMD | 1125.41 | 1082.30 | 1079.29 | 1083.27 | 1.00× |
| Unrolled SIMD (×4) | 746.42 | 699.32 | 695.27 | 700.26 | 1.00× |
| Hybrid | 1126.43 | 1083.27 | 1079.29 | 1083.27 | 1.00× |
| Standard memcpy | 2671.25 | 2551.30 | 2558.31 | 2670.08 | 0.96× |

`-O0` disables most optimizations; `-Og` favors debugging; `-Os` prioritizes code size; `-O2` applies broader performance optimizations. The compiler has a much larger effect on scalar loops than on the handwritten assembly kernels. The exact instruction-level causes of differences require matching disassembly; timing alone does not prove which transformations occurred. The library timing can also vary across builds, so use the standard reference measured within each run.

![Compiler optimization comparison for 4096-byte aligned copies](plots/compiler_comparison_4096B.png)

*Figure 2 — Compiler-level comparison using the same measured size and offsets.*

## 7. Performance across buffer sizes and alignments

![Execution cycles at O2](plots/O2_cycles_page1.png)

*Figure 3 — Median cycles per call. [Remaining alignment cases](plots/O2_cycles_page2.png).*

![Cycles per byte at O2](plots/O2_efficiency_page1.png)

*Figure 4 — Copy efficiency; lower is better. [Remaining alignment cases](plots/O2_efficiency_page2.png).*

Fixed setup costs dominate tiny copies; the copying loop dominates larger ones. Non-multiple lengths can interrupt an otherwise smooth trend because the implementation must copy a prefix or tail. A 64-byte SIMD-unrolled group, for example, is much more efficient when the requested copy length is a multiple of 64 than when an additional scalar or vector remainder must be handled.

### Alignment comparison

The following table reports final `-O2` median cycles for 4096-byte copies, including all nine measured offset pairs:

| Source, destination | Word | Unrolled word | SIMD | Unrolled SIMD | Hybrid | Standard |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| (0,0) | 5163.05 | 2866.15 | 1083.27 | 700.26 | 1083.27 | 2670.08 |
| (1,1) | 5189.10 | 2904.20 | 1201.89 | 886.27 | 1202.94 | 2689.20 |
| (1,3) | 20525.27 | 20529.02 | 20533.62 | 20533.42 | 3611.12 | 3601.15 |
| (0,4) | 5163.07 | 2866.13 | 5166.12 | 5165.14 | 2681.12 | 2670.07 |
| (1,5) | 5189.06 | 2908.03 | 5192.28 | 5191.26 | 2698.30 | 2689.22 |
| (2,2) | 5183.30 | 2906.08 | 1200.20 | 898.19 | 1206.58 | 2694.09 |
| (3,3) | 5184.10 | 2903.66 | 1188.17 | 882.84 | 1190.22 | 2691.18 |
| (8,8) | 5163.03 | 2866.13 | 1164.21 | 850.05 | 1153.31 | 2667.10 |
| (15,15) | 5184.09 | 2903.73 | 1151.01 | 844.93 | 1142.21 | 2692.13 |

![Alignment comparison at O2 for 4096 bytes](plots/O2_alignment_4096B.png)

*Figure 5 — Alignment determines whether a wide-load fast path can be used.*

There are three useful classes of alignment:

- **Equal modulo 16:** `(0,0)`, `(1,1)`, `(2,2)`, `(3,3)`, `(8,8)`, `(15,15)`. Both pointers can be aligned simultaneously; a prefix may be necessary. At 4096 bytes, unrolled SIMD beats standard in every one of these cases (approximately 3.00–3.81×).
- **Equal modulo 4 but unequal modulo 16:** `(0,4)` and `(1,5)`. Both pointers can be aligned for word copying, but not for the SIMD strategy used here. The scalar SIMD fallback is slower than standard, while the hybrid delegates to standard.
- **Unequal modulo 4:** `(1,3)`. The custom word routines use byte fallbacks, while the inspected standard implementation aligns the destination and permits unaligned source word loads. The hybrid avoids the expensive custom fallback.

### Small buffers and crossover behavior

| Size (bytes) | SIMD | Unrolled SIMD | Hybrid | Standard |
| --- | ---: | ---: | ---: | ---: |
| 16 | 55.62 | 85.33 | 56.59 | 51.15 |
| 32 | 62.13 | 108.15 | 62.10 | 67.14 |
| 33 | 78.14 | 111.15 | 80.26 | 76.05 |
| 63 | 131.04 | 166.13 | 124.14 | 102.72 |
| 64 | 70.11 | 64.09 | 70.12 | 85.26 |
| 65 | 85.13 | 78.10 | 90.18 | 94.35 |
| 80 | 72.18 | 109.75 | 75.43 | 84.32 |
| 96 | 75.18 | 132.10 | 75.24 | 112.00 |
| 112 | 82.13 | 154.71 | 82.12 | 110.03 |
| 127 | 147.08 | 190.08 | 140.16 | 142.02 |
| 128 | 86.13 | 71.96 | 86.12 | 125.12 |
| 129 | 104.14 | 86.19 | 109.16 | 133.30 |
| 255 | 187.09 | 211.13 | 176.14 | 211.14 |
| 256 | 125.28 | 93.04 | 125.99 | 202.06 |
| 511 | 242.19 | 248.16 | 238.16 | 381.06 |
| 512 | 187.13 | 134.15 | 187.13 | 372.05 |
| 4096 | 1083.27 | 700.26 | 1083.27 | 2670.08 |

These are aligned `-O2` medians. The single-register SIMD first beats standard at 32 bytes in the sampled grid, but loses again at some following sizes, including 33 and 127 bytes. The unrolled SIMD wins at 64 bytes, but loses at 80, 96 and 127 bytes; it wins at every sampled aligned size from 128 bytes onward. These are observed results, not universal crossover thresholds. Small differences may be within measurement variability. The expanded grid shows why selecting a strategy purely from a few powers-of-two measurements can be misleading.

## 8. SIMD and the hybrid strategy

Espressif's PIE extension on the ESP32-P4 provides 128-bit vector registers. It is distinct from the standard RISC-V Vector extension. The single-register kernel design uses a vector load, vector store, counter update and branch for a 16-byte block:

```asm
esp.vld.128.ip q0, a1, 16
esp.vst.128.ip q0, a0, 16
addi a2, a2, -1
bnez a2, loop
```

The post-increment instructions advance the address registers automatically. The four-register unrolling design groups four loads and four stores before the loop counter update and branch. The actual final kernel listing should be retained to confirm its instruction sequence and ABI requirements.

| Kernel design | Bytes per iteration | Inner-loop instructions | Instructions/byte |
| --- | ---: | ---: | ---: |
| Single-register SIMD | 16 | 4 | 0.25000 |
| Four-register SIMD | 64 | 10 | 0.15625 |

These are theoretical inner-loop counts, excluding setup, guards and tails. The expected instruction-count reduction is 37.5%. The measured reduction in total cycles for aligned 4096-byte copies at `-O2` is 35.4% (1083.27 to 700.26). This correspondence is informative, but instructions do not always take exactly one cycle.

### The C wrapper

The wrapper checks relative alignment, copies a scalar prefix to align both pointers, invokes the assembly kernel for complete blocks and copies the remaining bytes. The prefix can be calculated once using unsigned address arithmetic rather than testing alignment after every byte:

```c
size_t prefix = (alignment - ((uintptr_t)d & mask)) & mask;
size_t blocks = n / alignment;
size_t remainder = n % alignment;
```

The division and modulo by a power of two can be implemented by the compiler as shifts and masks. An earlier development disassembly showed `xor`, `andi` and `bnez` for relative alignment, and `srli` for division by 16. Skipping zero-length tail calls and avoiding unnecessary pointer updates reduces opportunities for fixed overhead. The current hybrid source explicitly guards both its bulk and tail calls.

### The final hybrid implementation

The supplied implementation uses the following decision:

```c
if (n < 16 || (((uintptr_t)d ^ (uintptr_t)s) & 15) != 0)
    return memcpy(dest, src, n);
```

Otherwise it computes the prefix, copies the full 16-byte blocks with `lab_simd_copy_blocks`, and uses standard `memcpy` for the remaining bytes when necessary. The original destination is returned. This is a straightforward alignment-aware hybrid, with a **16-byte minimum request threshold**, not an empirically tuned break-even threshold. Equal offsets with fewer than 16 bytes left after the prefix can still take the wrapper path without executing a SIMD block.

Importantly, this hybrid invokes the **single-register** assembly kernel, not the unrolled one. Its performance is therefore close to the single-register SIMD on aligned large buffers rather than the fastest unrolled variant.

| 4096-byte offsets | Hybrid cycles | Standard cycles | Hybrid speedup |
| --- | ---: | ---: | ---: |
| (0,0) | 1083.27 | 2670.08 | 2.4648× |
| (1,1) | 1202.94 | 2689.20 | 2.2355× |
| (1,3) | 3611.12 | 3601.15 | 0.9972× |
| (0,4) | 2681.12 | 2670.07 | 0.9959× |
| (1,5) | 2698.30 | 2689.22 | 0.9966× |

At `(1,3)`, the hybrid reduces the cost from 20533.62 cycles for the ordinary SIMD wrapper to 3611.12 cycles, a 5.69× improvement over that wrapper, and is only about 0.28% slower than the direct standard call. The small difference is consistent with dispatch overhead, although it is not an isolated measurement of that overhead.

The current dispatch checks size and relative alignment only. It does **not** establish whether the memory region supports PIE accesses. Its contract must restrict SIMD-eligible calls to suitable memory and task context, or it must explicitly check memory compatibility and fall back. The benchmark does not establish that the hybrid is a drop-in replacement for standard `memcpy` on all addresses. Selecting the unrolled kernel for large enough groups and tuning the small-copy cutoff would be possible future refinements, but are not necessary to close this exercise.

## 9. Compiled code size

The supplied `code_sizes_O2.csv` records individual symbol sizes in bytes. These are instruction footprints, not RAM use, total firmware size or necessarily the incremental cost of adding a routine.

| Symbol / variant | Bytes |
| --- | ---: |
| simd_copy_blocks | 16 |
| simd_copy_blocks_unrolled | 40 |
| Indexed byte | 24 |
| Pointer byte | 24 |
| Word | 170 |
| Unrolled byte | 90 |
| Unrolled word | 232 |
| SIMD | 146 |
| Unrolled SIMD (×4) | 150 |
| Hybrid | 154 |
| Standard memcpy | 210 |

For a fairer comparison, distinguish the entry-point symbol from the complete copying path:

| Path | Entry point + directly used kernel (bytes) |
| --- | ---: |
| Single-register SIMD | 146 + 16 = 162 |
| Unrolled SIMD | 150 + 40 = 190 |
| Hybrid (single-register SIMD path) | 154 + 16 = 170 |
| Standard | 210 |

These sums exclude other shared helpers. If the unrolled wrapper also calls the single-register kernel for remainders, include those additional 16 bytes when calculating its full footprint. The hybrid also calls the standard function (210 bytes), so its nominal entry point + kernel + standard symbols total 380 bytes if none are already linked. Shared code, inlining, section padding and link-time decisions affect the actual incremental firmware size. The unrolled kernel is larger than the single-register kernel, but offers substantial measured throughput improvements.

For the optional code-size plot, use the symbol CSV as supplied and label it explicitly as entry-point symbol sizes (kernels/helpers excluded). Alternatively, create a separate aggregate-footprint CSV and describe which helpers it includes. See the plotting commands below.

![Performance versus code size](plots/O2_code_size.png)

*Compiled function footprint versus execution efficiency. Lower values on both axes are preferable.*

## 10. Correctness and validation

The initial seven memory/string routines passed 43 unit checks. All 11 selected manual mutations were detected. The final variants were subsequently subjected to expanded exhaustive and randomized stress testing, and all implemented functions passed. See [Testing and validation](../../docs/fundamentals/memory_testing.md) for the baseline mutation table and final validation scope.

A particularly useful development bug was the first unrolled-word implementation: it copied complete words only and omitted final individual bytes. It also accessed word pointers without first ensuring suitable alignment. A one-byte benchmark looked artificially fast because it performed no copying. The corrected routine checks relative alignment, copies an initial byte prefix, unrolled groups, remaining words and remaining bytes. The final `-O2` measurements at `(1,1)` are now close to the aligned measurements, unlike the earlier defective implementation.

This illustrates why correctness tests must exercise non-multiple lengths, initialize target bytes to different values from the source, check the return pointer, verify the entire destination including guards, and confirm the source is unchanged. Guard checks detect unintended writes within the checked allocation but not every possible invalid read. The final test source and logs were not supplied with the CSVs, so exact case counts, guard coverage and per-build pass counts are not asserted here. The reported successful tests are distinct from the structural checks performed on the exported performance data.

<a id="data-integrity"></a>

### Data integrity

All four supplied CSVs have the same 342 configuration keys and nine median columns. The `-O0`, `-Os`, `-Og` and `-O2` files have no duplicate keys, missing values or min/median/max ordering violations, and derived speedup and cycles/byte agree with the medians within rounding.

## 11. Reproduce the experiment

With the project configured for ESP32-P4, select the compiler optimization level using `idf.py menuconfig` under Compiler options → Optimization Level. Keep the CPU frequency, core affinity, input buffers, benchmark harness and source revision fixed across runs. Run the complete test suite before accepting timing results.

```sh
idf.py build
idf.py flash monitor
```

Save the CSV header and data from the serial monitor. Keep one canonical CSV per optimization level. Record the Git commit, SDK/toolchain version, effective compiler flags from `build/compile_commands.json` and runtime configuration. Retain selected disassembly rather than duplicate listings where instructions do not change.

From the project root in PowerShell, after building the desired optimization level:

```powershell
$elf = (Get-ChildItem build -Filter *.elf).FullName
$functions = @(
    'lab_memcpy', 'lab_memcpy_ptr', 'lab_memcpy_word',
    'lab_memcpy_unrolled_byte', 'lab_memcpy_unrolled_word',
    'lab_memcpy_simd', 'lab_simd_copy_blocks',
    'lab_memcpy_simd_unrolled', 'lab_simd_copy_blocks_unrolled',
    'lab_memcpy_hybrid'
)
$outputDir = 'benchmarks/memory/assembly/O2'
New-Item -ItemType Directory -Force $outputDir | Out-Null
foreach ($fn in $functions) {
    riscv32-esp-elf-objdump -S "--disassemble=$fn" $elf |
        Out-File -Encoding utf8 "$outputDir/$fn.asm"
}
riscv32-esp-elf-nm -S --size-sort --radix=d $elf |
    Select-String 'lab_memcpy|lab_simd_copy_blocks|\bmemcpy$'
```

The command assumes one ELF file in `build`; use the exact path if several exist. Verify the assembly symbol names against `nm` (the unrolled kernel name above follows the project naming convention). Inspect the standard function with `--disassemble=memcpy`, and retain a single reference listing if its instructions are unchanged across builds. Verify the applicable license before publishing third-party disassembly.

### Repository layout

```text
benchmarks/memory/
├── README.md
├── plot_benchmarks.py
├── assembly/                   # selected disassembly listings
├── results/
│   ├── memcpy_O0_360MHz.csv
│   ├── memcpy_Og_360MHz.csv
│   ├── memcpy_Os_360MHz.csv
│   └── memcpy_O2_360MHz.csv
├── code_sizes_O2.csv
└── plots/
```

### Generate the plots

From `benchmarks/memory/`:

```sh
python -m pip install matplotlib
python plot_benchmarks.py --note "Validated final build"
```

The script discovers `_median` columns automatically and splits the nine alignments into two pages per metric.

For the optional code-size scatter plot (individual entry-point symbols):

```sh
python plot_benchmarks.py --code-sizes O2=code_sizes_O2.csv --footprint-note "Entry-point symbol only; kernels and helpers excluded" --note "Validated final build"
```

After generating `plots/O2_code_size.png`, it can be embedded in Section 9. The current plot-generation log does not include that image, so it is not embedded yet.

Browse the complete [plots directory](plots/) for additional alignment panels and figures at `-O0`, `-Og` and `-Os` (regenerate the latter after repairing its CSV). The raw measurements are in [results/](results/).

## 12. Limitations and takeaways

The measurements describe repeatedly accessed warm buffers at sizes up to 4096 bytes. They include benchmark-call overhead, are affected by compiler choices and potentially interrupts, and do not establish worst-case latency or peak physical memory bandwidth. Cold-cache behavior, larger working sets, PSRAM, DMA and concurrent workloads are outside this experiment. Time and throughput conversions assume the configured clock rate. PIE use has platform-specific memory and context restrictions.

The main lesson is that asymptotic complexity does not tell the whole performance story. All these copying algorithms are O(n), but their per-byte work differs substantially. Compiler transformations, alignment, wider loads and stores, loop unrolling and dedicated processor instructions can change the constant factor by an order of magnitude. Specialization can beat a mature standard library on the right workload, while a fallback avoids its worst cases. The final unrolled SIMD result of 3.81× the standard library at aligned 4096 bytes illustrates this clearly; it is not a claim of universal superiority.

The implementation and validation work is reported complete. Hardware loops, unaligned SIMD reconstruction and memory-region experiments can be explored later when a practical application warrants them. The next fundamentals exercise is bit manipulation.

## References

- [ESP-IDF — ESP32-P4 speed optimization guide](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-guides/performance/speed.html)
- [ESP-IDF — ESP32-P4 project configuration reference](https://docs.espressif.com/projects/esp-idf/en/latest/esp32p4/api-reference/kconfig-reference.html)
- [Espressif — ESP32-P4 PIE capabilities](https://developer.espressif.com/blog/2024/12/pie-introduction/)
- [ESP-IDF — ESP32-P4 heap memory allocation and SIMD-capable memory](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-reference/system/mem_alloc.html)
- [ESP-IDF — FreeRTOS PIE context switching](https://docs.espressif.com/projects/esp-idf/en/stable/esp32p4/api-reference/system/freertos_idf.html)
- [GCC — Common type attributes (`may_alias`)](https://gcc.gnu.org/onlinedocs/gcc/Common-Type-Attributes.html)
