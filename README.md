# Embedded C/C++ Lab

A hands-on embedded systems laboratory exploring C/C++ fundamentals, low-level algorithms, processor architecture and performance optimization on the ESP32-P4.

Each exercise follows an experimental engineering workflow: implementation, correctness validation, benchmarking, assembly analysis and technical documentation, progressively building toward real-time embedded DSP and machine learning applications.

## Exercise 01 — Memory Manipulation

**Status:** Completed

An investigation of fundamental C memory and string operations, progressing from basic byte-by-byte implementations to hardware-accelerated memory copying on the ESP32-P4.

### Key results

For aligned 4096-byte memory copies at `-O2`:

- **29.30× speedup** over the original byte-by-byte implementation.
- **3.81× speedup** over the standard library's `memcpy`.
- **0.171 cycles per byte** using unrolled 128-bit SIMD.
- **2.11 GB/s** effective warm-buffer copy throughput at the configured 360 MHz CPU frequency.

### Engineering topics

- Pointer arithmetic, memory alignment and strict aliasing
- Functional, randomized, exhaustive and mutation testing
- CPU cycle benchmarking and compiler optimization
- RISC-V disassembly and handwritten PIE assembly
- Scalar and SIMD loop unrolling
- Hybrid algorithm selection
- Performance versus compiled code footprint

![Memory copy performance](benchmarks/memory/plots/O2_speedup_page1.png)

### Documentation

- [Detailed benchmark results and technical analysis](benchmarks/memory/README.md)
- [Testing and validation methodology](docs/fundamentals/memory_testing.md)
- [C implementations](components/fundamentals/memory.c)
- [SIMD assembly implementations](components/fundamentals/memory_simd.S)
- [Raw benchmark measurements](benchmarks/memory/results/)

## Exercise 02 — Bit Manipulation

### Part 1 — Population Count

**Status:** Completed benchmark investigation

An exploration of generic C++ bit-manipulation algorithms, progressing from scalar loops to compile-time lookup tables, parallel bitwise arithmetic and architecture-aware optimization on the ESP32-P4.

**Key results at `-O2`:**

- 4.06× speedup over naive population count for 8-bit inputs.
- 4.84× speedup for 16-bit inputs.
- 5.70× speedup for 32-bit inputs using SWAR.
- 14.51× speedup for 64-bit inputs using split SWAR.
- 12.72% fewer cycles than the GCC builtin for 64-bit uniform-random inputs.
- 9,824 benchmark measurements across four compiler optimization levels.

**Engineering topics:**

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

### Documentation

- [Detailed benchmark investigation](benchmarks/bits/popcount/README.md)
- [Engineering decisions and design rationale](benchmarks/bits/popcount/DECISIONS.md)
- [Raw benchmark measurements](benchmarks/bits/popcount/results/)
- [Bit-manipulation implementation](components/fundamentals/include/bit_manipulation.hpp)