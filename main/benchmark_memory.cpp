#include <cstdio>
#include <cstring>
#include <cstdint>
#include <cstddef>
#include <algorithm>

#include "esp_cpu.h"

#include "memory.h"
#include "benchmark_memory.h"

static constexpr size_t MAX_BUFFER_SIZE = 4096;
static constexpr size_t BUFFER_CAPACITY = MAX_BUFFER_SIZE + 16;

static constexpr size_t ITERATIONS = 100;
static constexpr size_t SAMPLES = 7;
static constexpr size_t WARMUP_ITERATIONS = 10;

alignas(16) static unsigned char source[BUFFER_CAPACITY];
alignas(16) static unsigned char destination[BUFFER_CAPACITY];

using MemcpyFn = void *(*)(void *, const void *, size_t);

struct BenchmarkResult
{
    double min_cycles;
    double median_cycles;
    double max_cycles;
};

static BenchmarkResult benchmark_memcpy(
    MemcpyFn fn,
    void *dest,
    const void *src,
    size_t n)
{
    MemcpyFn volatile target = fn;

    double samples[SAMPLES];

    // Warm-up
    // Goal is to measure steady-state performance, not cold-cache performance.
    for (size_t i = 0; i < WARMUP_ITERATIONS; i++)
    {
        target(dest, src, n);
    }

    // Measurements
    for (size_t sample = 0; sample < SAMPLES; sample++)
    {
        asm volatile("" ::: "memory");

        uint32_t start = esp_cpu_get_cycle_count();

        for (size_t i = 0; i < ITERATIONS; i++)
        {
            target(dest, src, n);
        }

        uint32_t end = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        uint32_t elapsed = end - start;

        samples[sample] =
            static_cast<double>(elapsed) / ITERATIONS;
    }

    std::sort(samples, samples + SAMPLES);

    return {
        samples[0],
        samples[SAMPLES / 2],
        samples[SAMPLES - 1]
    };
}

void run_memory_benchmarks()
{
    constexpr size_t sizes[] = {
        1, 4, 8, 16, 32, 64, 128,
        256, 512, 1024, 2048, 4096
    };

    struct AlignmentCase
    {
        size_t src_offset;
        size_t dst_offset;
    };

    constexpr AlignmentCase alignments[] = {
        {0, 0},
        {1, 1},
        {1, 3}
    };

    for (size_t i = 0; i < BUFFER_CAPACITY; i++)
    {
        source[i] = static_cast<unsigned char>(i);
    }

    std::printf("\n==============================\n");
    std::printf("     MEMORY BENCHMARKS\n");
    std::printf("==============================\n");

    std::printf("CPU core: %d\n", esp_cpu_get_core_id());
    std::printf("Iterations: %zu\n", ITERATIONS);
    std::printf("Samples: %zu\n\n", SAMPLES);

    std::printf(
        "size,src_offset,dst_offset,"
        "custom_min,custom_median,custom_max,"
        "standard_min,standard_median,standard_max,"
        "custom_cycles_per_byte,speedup\n"
    );

    for (const auto &alignment : alignments)
    {
        for (size_t n : sizes)
        {
            auto *src = source + alignment.src_offset;
            auto *dst = destination + alignment.dst_offset;

            std::memset(destination, 0, BUFFER_CAPACITY);

            BenchmarkResult custom =
                benchmark_memcpy(lab_memcpy, dst, src, n);

            if (std::memcmp(dst, src, n) != 0)
            {
                std::printf("[FAIL] Custom memcpy\n");
                return;
            }

            std::memset(destination, 0, BUFFER_CAPACITY);

            BenchmarkResult standard =
                benchmark_memcpy(std::memcpy, dst, src, n);

            if (std::memcmp(dst, src, n) != 0)
            {
                std::printf("[FAIL] Standard memcpy\n");
                return;
            }

            double cycles_per_byte =
                custom.median_cycles / n;

            double speedup =
                custom.median_cycles / standard.median_cycles;

            std::printf(
                "%zu,%zu,%zu,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.4f,%.2f\n",
                n,
                alignment.src_offset,
                alignment.dst_offset,
                custom.min_cycles,
                custom.median_cycles,
                custom.max_cycles,
                standard.min_cycles,
                standard.median_cycles,
                standard.max_cycles,
                cycles_per_byte,
                speedup
            );
        }
    }
}