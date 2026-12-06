#include <cstdio>
#include <cstring>
#include <cstdint>
#include <cstddef>
#include <algorithm>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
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
        samples[SAMPLES - 1]};
}

void run_memory_benchmarks()
{
    constexpr size_t sizes[] = {
        1, 2, 3, 4, 5, 7, 8, 9,
        15, 16, 17,
        31, 32, 33, 35, 36, 37,
        63, 64, 65,
        80, 96, 112,
        127, 128, 129,
        192, 255, 256, 257,
        384, 511, 512, 513,
        768, 1024, 2048, 4096};

    struct AlignmentCase
    {
        size_t src_offset;
        size_t dst_offset;
    };

    constexpr AlignmentCase alignments[] = {
        {0, 0},
        {1, 1},
        {1, 3},
        {0, 4},
        {1, 5},
        {2, 2},
        {3, 3},
        {8, 8},
        {15, 15}};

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
        "custom_ptr_min,custom_ptr_median,custom_ptr_max,"
        "custom_word_min,custom_word_median,custom_word_max,"
        "custom_unrolled_byte_min,custom_unrolled_byte_median,custom_unrolled_byte_max,"
        "custom_unrolled_word_min,custom_unrolled_word_median,custom_unrolled_word_max,"
        "custom_simd_min,custom_simd_median,custom_simd_max,"
        "custom_simd_unrolled_min,custom_simd_unrolled_median,custom_simd_unrolled_max,"
        "custom_hybrid_min,custom_hybrid_median,custom_hybrid_max,"
        "standard_min,standard_median,standard_max,"
        "custom_cycles_per_byte,speedup,"
        "custom_ptr_cycles_per_byte,speedup_ptr,"
        "custom_word_cycles_per_byte,speedup_word,"
        "custom_unrolled_byte_cycles_per_byte,speedup_unrolled_byte,"
        "custom_unrolled_word_cycles_per_byte,speedup_unrolled_word,"
        "custom_simd_cycles_per_byte,speedup_simd,"
        "custom_simd_unrolled_cycles_per_byte,speedup_simd_unrolled,"
        "custom_hybrid_cycles_per_byte,speedup_hybrid\n");

    for (const auto &alignment : alignments)
    {
        for (size_t n : sizes)
        {
            auto *src = source + alignment.src_offset;
            auto *dst = destination + alignment.dst_offset;

            std::memset(destination, 0, BUFFER_CAPACITY);

            BenchmarkResult custom =
                benchmark_memcpy(lab_memcpy, dst, src, n);

            BenchmarkResult custom_ptr =
                benchmark_memcpy(lab_memcpy_ptr, dst, src, n);

            BenchmarkResult custom_word =
                benchmark_memcpy(lab_memcpy_word, dst, src, n);

            BenchmarkResult custom_unrolled_byte =
                benchmark_memcpy(lab_memcpy_unrolled_byte, dst, src, n);

            BenchmarkResult custom_unrolled_word =
                benchmark_memcpy(lab_memcpy_unrolled_word, dst, src, n);

            BenchmarkResult custom_simd =
                benchmark_memcpy(lab_memcpy_simd, dst, src, n);

            BenchmarkResult custom_simd_unrolled =
                benchmark_memcpy(lab_memcpy_simd_unrolled, dst, src, n);

            BenchmarkResult custom_hybrid =
                benchmark_memcpy(lab_memcpy_hybrid, dst, src, n);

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

            double cycles_per_byte_ptr =
                custom_ptr.median_cycles / n;

            double cycles_per_byte_word =
                custom_word.median_cycles / n;

            double cycles_per_byte_unrolled_byte =
                custom_unrolled_byte.median_cycles / n;

            double cycles_per_byte_unrolled_word =
                custom_unrolled_word.median_cycles / n;

            double cycles_per_byte_simd =
                custom_simd.median_cycles / n;

            double cycles_per_byte_simd_unrolled =
                custom_simd_unrolled.median_cycles / n;

            double cycles_per_byte_hybrid =
                custom_hybrid.median_cycles / n;

            double speedup =
                standard.median_cycles / custom.median_cycles;

            double speedup_ptr =
                standard.median_cycles / custom_ptr.median_cycles;

            double speedup_word =
                standard.median_cycles / custom_word.median_cycles;

            double speedup_unrolled_byte =
                standard.median_cycles / custom_unrolled_byte.median_cycles;

            double speedup_unrolled_word =
                standard.median_cycles / custom_unrolled_word.median_cycles;

            double speedup_simd =
                standard.median_cycles / custom_simd.median_cycles;

            double speedup_simd_unrolled =
                standard.median_cycles / custom_simd_unrolled.median_cycles;

            double speedup_hybrid =
                standard.median_cycles / custom_hybrid.median_cycles;

            std::printf(
                "%zu,%zu,%zu,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.2f,%.2f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f,"
                "%.4f,%.2f\n",
                n,
                alignment.src_offset,
                alignment.dst_offset,

                custom.min_cycles,
                custom.median_cycles,
                custom.max_cycles,

                custom_ptr.min_cycles,
                custom_ptr.median_cycles,
                custom_ptr.max_cycles,

                custom_word.min_cycles,
                custom_word.median_cycles,
                custom_word.max_cycles,

                custom_unrolled_byte.min_cycles,
                custom_unrolled_byte.median_cycles,
                custom_unrolled_byte.max_cycles,

                custom_unrolled_word.min_cycles,
                custom_unrolled_word.median_cycles,
                custom_unrolled_word.max_cycles,

                custom_simd.min_cycles,
                custom_simd.median_cycles,
                custom_simd.max_cycles,

                custom_simd_unrolled.min_cycles,
                custom_simd_unrolled.median_cycles,
                custom_simd_unrolled.max_cycles,

                custom_hybrid.min_cycles,
                custom_hybrid.median_cycles,
                custom_hybrid.max_cycles,

                standard.min_cycles,
                standard.median_cycles,
                standard.max_cycles,

                cycles_per_byte,
                speedup,

                cycles_per_byte_ptr,
                speedup_ptr,

                cycles_per_byte_word,
                speedup_word,

                cycles_per_byte_unrolled_byte,
                speedup_unrolled_byte,

                cycles_per_byte_unrolled_word,
                speedup_unrolled_word,

                cycles_per_byte_simd,
                speedup_simd,

                cycles_per_byte_simd_unrolled,
                speedup_simd_unrolled,

                cycles_per_byte_hybrid,
                speedup_hybrid);

            vTaskDelay(1000 / portTICK_PERIOD_MS);
        }
    }
}