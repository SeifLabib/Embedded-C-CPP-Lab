# Counting leading and trailing zeros on the ESP32-P4

**Embedded C/C++ Lab · Exercise 02, Part 2 · ESP32-P4 at 360 MHz**

A 64-bit event mask has one bit set. How much does it cost to find it?

At `-O2`, a loop that shifted the mask right until it found a one took **17.04 cycles** for bit 0 and **462.04 cycles** for bit 63. Moving the event across the word made the search **27.12×** as expensive. Yet that same loop won the 64-bit benchmark on uniformly random words.

[Design decisions](DECISIONS.md) · [Timing data](results/) · [Function sizes](code_sizes_O2.csv) · [Disassembly](assembly/) · [Plotting script](plot_benchmarks.py)

## Key results

**CLZ** counts zeros from the most significant end of the word. **CTZ** counts from the least significant end. The table shows the fastest implementation for each width and direction on **uniformly random inputs at `-O2`**.

| Width | Operation | Fastest implementation | Median cycles/call | Speedup vs naive | Speedup vs GCC builtin |
| ---: | :--- | :--- | ---: | ---: | ---: |
| 8 bits | CLZ | Byte LUT | 17.03 | 1.98× | 2.24× |
| 8 bits | CTZ | Byte LUT | 16.04 | 1.67× | 2.35× |
| 16 bits | CLZ | Byte LUT | 21.03 | 1.60× | 1.81× |
| 16 bits | CTZ | Byte LUT | 23.08 | 1.33× | 1.74× |
| 32 bits | CLZ | Byte LUT | 20.14 | 1.79× | 2.27× |
| 32 bits | CTZ | De Bruijn | 21.03 | 1.39× | 1.76× |
| 64 bits | CLZ | Shift | 28.19 | 1.70× | 1.88× |
| 64 bits | CTZ | Shift | 27.98 | 1.49× | 1.57× |

Speedup is the reference median divided by the winning median on the same dataset. The timings include the benchmark loop and indirect call. A larger speedup is better.

- **Byte lookup tables (LUTs) won five of the eight comparisons.** For 8-bit inputs, the function body was only 22 bytes in either direction. Each direction also needed a 256-byte table.
- **32-bit CTZ stood out for consistency.** The De Bruijn median was 21.03 cycles at the reported precision in all 96 nonzero cases across 32 bit positions and three input patterns. Its 44-byte function and 32-byte table together occupied less space than the 78-byte LUT function alone.
- **The best 64-bit choice depended on where the first one appeared.** Shift won on uniform words. Giving all 64 single-bit positions equal weight put the CTZ builtin ahead at 46.03 cycles against 241.00 for shift.
- **Optimization changed the ranking.** De Bruijn beat the 32-bit builtin in all 192 nonzero controlled comparisons at each of `-Og`, `-Os` and `-O2`. It lost all 192 at `-O0`.

![Fastest implementation and median cycles per call for each width, direction and compiler setting on uniform inputs](plots/uniform_random.png)

## How to read a zero count

The value 40 is `00101000` as an 8-bit unsigned integer. Reading from the left gives two leading zeros. Reading from the right gives three trailing zeros. Widening it to 32 bits adds 24 zeros on the left, so CLZ becomes **26** and CTZ stays **3**.

For an all-zero input both functions return the word width. A CTZ result of 64 on the event mask means there is no pending event.

I compared six implementations for each unsigned width and added De Bruijn multiplication for 32-bit inputs. The [algorithm choices](DECISIONS.md#why-i-compared-these-implementations) explain what each variant tests.

## Why the input distribution changes the answer

With uniformly random bits, half of all words have bit 0 set. Seven out of eight have a set bit somewhere in the lowest three positions. A loop that stops at the first one usually finishes quickly.

An event mask with exactly one pending event behaves differently. If every event position is equally likely, the first three positions account for only 3 of the 64 possibilities.

| 64-bit CTZ at `-O2` | Uniform random words | One set bit, positions weighted equally |
| --- | ---: | ---: |
| Shift loop | **27.98** | 241.00 |
| Byte lookup table | 32.10 | 70.57 |
| Compiler builtin | 44.03 | **46.03** |

The uniform column comes from one measured dataset. The last column is the arithmetic mean of the 64 separate `single` medians, one per bit position. It estimates the cost of giving each position equal weight. A mixed stream of events could behave differently.

**For equally likely event positions, the builtin is the stronger choice.** Its medians ranged from 44.03 to 49.04 cycles. If events usually arrive on the lowest bits, the shift loop can finish before the builtin does.

## Code size and speed at `-O2`

### How much space does a function use?

![Function bytes for CLZ and CTZ at all four widths. The 8-bit LUT bodies are 22 bytes each and the 64-bit popcount-based CLZ body is 212 bytes.](plots/O2_code_size.png)

The bars count the instructions inside each linked function. The two 8-bit LUT functions make a useful example. Both are 22 bytes long, but CLZ and CTZ look up different answers for the same byte. If both are the first users of their tables, the pair accounts for **44 bytes of code and 512 bytes of data**. The 16-, 32- and 64-bit variants can reuse those tables.

The 64-bit shift loops need no table. On uniform words they were both smaller and faster than the corresponding byte lookups. For CTZ, shift took **44 bytes and 27.98 cycles**. The LUT took **74 bytes and 32.10 cycles** before counting its table. A few more trailing zeros are enough to reverse the timing result.

### What does a faster lookup cost?

![Function size against median cycles on uniform inputs. Open markers add lookup data. The 32-bit De Bruijn CTZ point stays left of the byte LUT even after adding its table.](plots/O2_code_size_vs_cycles.png)

Each panel compares implementations of one operation at one width. Lower means faster, and farther left means smaller. A dotted line connects a function's size to its size with the whole lookup table included. The two markers describe the same timing measurement. Runtime helpers sit outside the function sizes.

For **32-bit CTZ**, De Bruijn took **21.03 cycles** against **22.07** for the byte LUT. That **1.04-cycle** advantage came with a storage saving. If each implementation needs its own table linked, De Bruijn accounts for **76 bytes** and the byte LUT for **334 bytes**. If another width already uses the CTZ byte table, the LUT needs just 78 additional bytes of code.

For **32-bit CLZ**, the byte LUT won at **20.14 cycles**. The shift loop took **24.83 cycles** with only 28 bytes of code. With no table already present, choosing shift saves **294 bytes** for a cost of **4.69 cycles per call** on this workload. The [paired comparison](DECISIONS.md#choosing-two-32-bit-functions-together) shows how that choice changes when both operations are needed.

## Results across compiler settings

| Uniform random inputs | `-O0` | `-Og` | `-Os` | `-O2` |
| --- | ---: | ---: | ---: | ---: |
| 32-bit CLZ, LUT | 94.37 | 27.07 | 22.08 | **20.14** |
| 32-bit CLZ, De Bruijn | 134.38 | **34.05** | 38.99 | 34.07 |
| 32-bit CTZ, De Bruijn | 82.38 | 22.05 | 24.68 | **21.03** |
| 32-bit CTZ, builtin | 64.36 | 37.05 | 40.08 | **37.03** |
| 64-bit CLZ, binary search | 312.92 | **121.64** | 250.47 | 129.47 |
| 64-bit CTZ, shift | 88.94 | **27.92** | 30.08 | 27.98 |

Some differences are too small to drive a design decision. The 64-bit CTZ shift loop differed by just 0.06 cycles between `-Og` and `-O2`. The result for binary-search CLZ was more substantial. At 64 bits, the `-Os` build took 1.93 times as many cycles as `-O2` while saving just six bytes of function code. The [two listings](DECISIONS.md#why-six-binary-search-steps-can-still-cost-more) show how the compiler implemented each shift.

## Where the fastest algorithm changes

Each position in the chart represents a dataset with an exact number of leading or trailing zeros. The first one is fixed, and the remaining bits are random. Each color identifies the lowest measured median for that count.

![Fastest CLZ and CTZ algorithms by exact zero count for 32-bit and 64-bit inputs](plots/crossovers_random_exact.png)

| Operation at `-O2` | Fastest implementation by zero count on nonzero `random_exact` inputs |
| --- | --- |
| 32-bit CLZ | Shift at 0, LUT at 1–23, De Bruijn at 24–31 |
| 32-bit CTZ | Shift at 0–1, De Bruijn at 2–31 |
| 64-bit CLZ | Shift at 0–2, LUT at 3–7, builtin at 8, LUT at 9–12, builtin at 13–63 |
| 64-bit CTZ | Shift at 0–2, LUT at 3–15, builtin at 16–63 |

The CTZ ranges held for all three controlled distributions at both widths. For 32-bit CLZ, changing the other bits changed the winner at counts 0 and 1. These ranges describe which workloads suit each algorithm. The count itself is the answer the function is trying to compute.

### Why 16 trailing zeros matter

The 64-bit CTZ lookup examines one byte at a time. With 15 trailing zeros, the first one is in the second byte. With 16, the loop has to examine a third.

| Trailing zeros | Bytes examined | LUT | Builtin |
| ---: | ---: | ---: | ---: |
| 15 | 2 | **42.03** | 44.03 |
| 16 | 3 | 52.03 | **44.03** |
| 31 | 4 | 62.04 | **46.03** |
| 32 | 5 | 78.18 | **47.03** |

These are `-O2` measurements on `random_exact` inputs. The ten-cycle step at 16 changes the winner. At 32 the scan also crosses into the upper half of the word. The [RISC-V listing](assembly/O2/ctz_lut_u64.asm) shows a branch that changes how the byte is extracted at that boundary.

![Median cycles versus zero count at -O2, with a logarithmic vertical axis](plots/O2_cycles_random_exact.png)

The all-zero word sits outside these curves. For 64-bit CTZ, the shift loop detects zero immediately and returns 64 in **15.03 cycles**. The LUT examines all eight bytes and takes **105.17 cycles**. Neither cost is well represented by extrapolating the curve from 63.

Cycle profiles for the other builds appear in [`-O0`](plots/O0_cycles_random_exact.png), [`-Og`](plots/Og_cycles_random_exact.png) and [`-Os`](plots/Os_cycles_random_exact.png).

## What the assembly explains

### A short builtin can still make a call

The [32-bit CTZ builtin](assembly/O2/ctz_builtin_u32.asm) occupies **26 bytes** at `-O2`. On a nonzero input it saves the return address, calls `__ctzsi2`, restores the return address and returns. The [44-byte De Bruijn function](assembly/O2/ctz_debruijn_u32.asm) isolates the lowest one, multiplies by a constant, takes the top five bits of the product and reads one byte from a table.

The builtin took 37.03 cycles on uniform inputs against 21.03 for De Bruijn. The timer includes the work inside the helper. The 26-byte bar covers only the wrapper.

### Why De Bruijn works better for CTZ here

CTZ isolates the least significant set bit with a negation and an AND. [CLZ](assembly/O2/clz_debruijn_u32.asm) first spreads the highest one down through the word with five shift-and-OR stages, then isolates it with XOR. Both functions read the same 32-byte table. CLZ also converts the bit position to a leading-zero count. Those extra operations help explain the difference between **34.07 cycles for CLZ** and **21.03 for CTZ** on uniform inputs.

## Benchmark records

The four builds produced **18,880 rows**. Each file contains 2,360 CLZ rows and 2,360 CTZ rows, including eight baselines in total. All expected combinations were present exactly once per build. The [measurement notes](DECISIONS.md) cover validation, timing variability and all 50 function sizes.

[Raw timings at `-O0`](results/zerocount_O0_360MHz.csv) · [`-Og`](results/zerocount_Og_360MHz.csv) · [`-Os`](results/zerocount_Os_360MHz.csv) · [`-O2`](results/zerocount_O2_360MHz.csv)
