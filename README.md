# Embedded C/C++ Lab

This is a repo that will serve as a reminder for me to remember the fundamentals of C/C++, but also the fundamentals of embedded systems. The board I am currently using is the [ESP32-P4](https://documentation.espressif.com/esp32-p4_datasheet_en.pdf), specifically, the [ESP32-P4 HMI AI Display](https://documentation.espressif.com/esp32-p4_datasheet_en.pdf) development board.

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