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

**Status:** Underway