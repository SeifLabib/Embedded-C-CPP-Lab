# Embedded C/C++ Lab

A hands-on embedded systems laboratory exploring C/C++ fundamentals, low-level algorithms, processor architecture and performance optimization on the ESP32-P4.

Each exercise follows an experimental engineering workflow: implementation, correctness validation, benchmarking, assembly analysis and technical documentation, progressively building toward real-time embedded DSP and machine learning applications.

## Exercise 01 — Memory Manipulation

**Status:** Completed

An investigation of fundamental C memory and string operations, progressing from basic byte-by-byte implementations to hardware-accelerated memory copying on the ESP32-P4.

#### Key results

For aligned 4096-byte memory copies at `-O2`:

- **29.30× speedup** over the original byte-by-byte implementation.
- **3.81× speedup** over the standard library's `memcpy`.
- **0.171 cycles per byte** using unrolled 128-bit SIMD.
- **2.11 GB/s** effective warm-buffer copy throughput at the configured 360 MHz CPU frequency.

#### Engineering topics

- Pointer arithmetic, memory alignment and strict aliasing
- Functional, randomized, exhaustive and mutation testing
- CPU cycle benchmarking and compiler optimization
- RISC-V disassembly and handwritten PIE assembly
- Scalar and SIMD loop unrolling
- Hybrid algorithm selection
- Performance versus compiled code footprint

![Memory copy performance](benchmarks/memory/plots/O2_speedup_page1.png)

#### Documentation

- [Detailed benchmark results and technical analysis](benchmarks/memory/README.md)
- [Testing and validation methodology](docs/fundamentals/memory_testing.md)
- [C implementations](components/fundamentals/memory.c)
- [SIMD assembly implementations](components/fundamentals/memory_simd.S)
- [Raw benchmark measurements](benchmarks/memory/results/)

## Exercise 02 — Bit Manipulation

### Part 1 — Population Count

**Status:** Completed benchmark investigation

An exploration of generic C++ bit-manipulation algorithms, progressing from scalar loops to compile-time lookup tables, parallel bitwise arithmetic and architecture-aware optimization on the ESP32-P4.

#### Key results at `-O2`:

- 4.06× speedup over naive population count for 8-bit inputs.
- 4.84× speedup for 16-bit inputs.
- 5.70× speedup for 32-bit inputs using SWAR.
- 14.51× speedup for 64-bit inputs using split SWAR.
- 12.72% fewer cycles than the GCC builtin for 64-bit uniform-random inputs.
- 9,824 benchmark measurements across four compiler optimization levels.

#### Engineering topics:

- Modern C++ templates, `constexpr` and compile-time type validation
- Integer promotion and unsigned modular arithmetic
- Compile-time lookup-table generation
- SWAR — SIMD Within A Register
- Input-dependent algorithmic complexity
- RISC-V assembly and compiler strength reduction
- Native register-width optimization
- ROM dependencies and compiled code footprint
- Exhaustive, randomized and adversarial validation

![Population count performance](benchmarks/bits/popcount/plots/O2_uniform_random.png)

#### Documentation

- [Detailed benchmark investigation](benchmarks/bits/popcount/README.md)
- [Engineering decisions and design rationale](benchmarks/bits/popcount/DECISIONS.md)
- [Raw benchmark measurements](benchmarks/bits/popcount/results/)
- [Bit-manipulation implementation](components/fundamentals/include/bit_manipulation.hpp)

### Part 2 — Counting Leading and Trailing Zeros

**Completed benchmark investigation · ESP32-P4 at 360 MHz**

Population count tells us how many events are pending in a bit mask. Counting leading zeros (CLZ) or trailing zeros (CTZ) tells us where to find the first one from either end. This experiment compares six C++ implementations across four unsigned widths, plus a 32-bit De Bruijn implementation.

#### Key results at `-O2`:

- Byte lookup tables won **five of eight** width and direction comparisons on uniform random inputs. Simple shift loops won both 64-bit comparisons.
- For **32-bit CTZ**, De Bruijn delivered a **1.76× speedup over the GCC builtin** on uniform inputs. Its median stayed at **21.03 cycles** across all 96 nonzero controlled cases at the reported precision.
- For **64-bit CTZ**, moving a single event from bit 0 to bit 63 increased the shift loop's cost from **17.04 to 462.04 cycles**. Averaging the 64 position medians gave **46.03 cycles** for the builtin and **241.00** for shift.
- Counting the lookup data changed the size comparison. For 32-bit CTZ alone, De Bruijn used **76 bytes** of code and data against **334 bytes** for the byte lookup implementation.

#### Engineering topics

- Controlled input generation and validation with C++20 bit operations
- De Bruijn multiplication, shared lookup tables and compile-time collision checks
- RISC-V runtime helpers, code size and the cost of operating on 64-bit values
- Input-dependent execution time across 18,880 benchmark rows and four optimization levels

![Fastest CLZ and CTZ implementations as the first set bit moves, across four compiler settings](benchmarks/bits/zerocount/plots/crossovers_random_exact.png)

#### Documentation

- [Results and speedups](benchmarks/bits/zerocount/README.md)
- [Design decisions and code-size analysis](benchmarks/bits/zerocount/DECISIONS.md)
- [Raw timings](benchmarks/bits/zerocount/results/) · [Function sizes](benchmarks/bits/zerocount/code_sizes_O2.csv) · [Disassembly](benchmarks/bits/zerocount/assembly/)
- [C++ implementations](components/fundamentals/include/bit_manipulation.hpp) · [Benchmark harness](main/benchmark_bits.cpp)


## What changes the fastest implementation?

In each of these ESP32-P4 measurements at `-O2`, the input size stayed fixed. The address or bit pattern changed.

| Experiment | What changed | What happened |
| --- | --- | --- |
| [Memory copy](benchmarks/memory/README.md) | Kept the source aligned and moved the destination by four bytes for a 4,096-byte copy | The unrolled SIMD implementation went from **3.81×** the speed of standard `memcpy` to **0.52×** when it took its fallback path. |
| [Population count](benchmarks/bits/popcount/README.md) | Moved the only set bit in a 64-bit word from bit 0 to bit 63 | The shift loop took **23.23×** as many cycles. Kernighan's algorithm stayed at **23.03 cycles** at both ends. |
| [Zero count](benchmarks/bits/zerocount/README.md) | Increased the trailing zero count from 15 to 16 in 64-bit `random_exact` inputs | The byte lookup had to inspect a third byte. Its cost rose from **42.03 to 52.03 cycles**, putting the **44.03-cycle** builtin ahead. |

For a real application, I would measure the buffer offsets and bit positions the firmware actually sees. Those frequencies tell me how much weight to give each benchmark result.