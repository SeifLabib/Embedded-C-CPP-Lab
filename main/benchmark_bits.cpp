#include <algorithm>
#include <array>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <limits>
#include <random>
#include <cstdlib>
#include <bitset>
#include <bit>

#include "esp_cpu.h"
#include "freertos/FreeRTOS.h"
#include "freertos/task.h"

#include <benchmark_bits.h>
#include "bit_manipulation.hpp"

using namespace lab::bits;

constexpr std::size_t DATASET_SIZE = 256;
constexpr unsigned int REPETITIONS = 4;
constexpr unsigned int NUM_SAMPLES = 7;
static constexpr uint64_t SEED = 42;
static std::mt19937_64 rng(SEED);

struct BenchmarkResult
{
    double min;
    double median;
    double max;
};

static volatile uint32_t benchmark_sink = 0;

template <typename T>
using PopcountFn = unsigned int (*)(T);

template <typename T>
struct PopcountVariant
{
    const char *name;
    PopcountFn<T> function;
};

template <typename T>
using CLZFn = unsigned int (*)(T);

template <typename T>
struct CLZVariant
{
    const char *name;
    CLZFn<T> function;
};

template <typename T>
using CTZFn = unsigned int (*)(T);

template <typename T>
struct CTZVariant
{
    const char *name;
    CTZFn<T> function;
};


template <typename T>
inline constexpr std::array<PopcountVariant<T>, 6>
    popcount_variants = {{
        {"naive", popcount_naive<T>},
        {"shift", popcount_shift<T>},
        {"kernighan", popcount_kernighan<T>},
        {"lut", popcount_lut<T>},
        {"swar", popcount_swar<T>},
        {"builtin", popcount_builtin<T>}
    }};

template <>
inline constexpr std::array<PopcountVariant<uint64_t>, 7>
    popcount_variants<uint64_t> = {{
        {"naive",      popcount_naive<uint64_t>},
        {"shift",      popcount_shift<uint64_t>},
        {"kernighan",  popcount_kernighan<uint64_t>},
        {"lut",        popcount_lut<uint64_t>},
        {"swar",       popcount_swar<uint64_t>},
        {"builtin",    popcount_builtin<uint64_t>},
        {"swar_split", popcount_swar_split}
    }};

template <typename T>
inline constexpr std::array<CLZVariant<T>, 6>
    clz_variants = {{
        {"naive", clz_naive<T>},
        {"shift", clz_shift<T>},
        {"binary", clz_binary<T>},
        {"lut", clz_lut<T>},
        {"builtin", clz_builtin<T>},
        {"popcount", clz_popcount<T>}
    }};

template <>
inline constexpr std::array<CLZVariant<uint32_t>, 7>
    clz_variants<uint32_t> = {{
        {"naive", clz_naive<uint32_t>},
        {"shift", clz_shift<uint32_t>},
        {"binary", clz_binary<uint32_t>},
        {"lut", clz_lut<uint32_t>},
        {"builtin", clz_builtin<uint32_t>},
        {"popcount", clz_popcount<uint32_t>},
        {"debruijn", clz_debruijn}
    }};

template <typename T>
inline constexpr std::array<CTZVariant<T>, 6>
    ctz_variants = {{
        {"naive", ctz_naive<T>},
        {"shift", ctz_shift<T>},
        {"binary", ctz_binary<T>},
        {"lut", ctz_lut<T>},
        {"builtin", ctz_builtin<T>},
        {"popcount", ctz_popcount<T>}
    }};

template <>
inline constexpr std::array<CTZVariant<uint32_t>, 7>
    ctz_variants<uint32_t> = {{
        {"naive", ctz_naive<uint32_t>},
        {"shift", ctz_shift<uint32_t>},
        {"binary", ctz_binary<uint32_t>},
        {"lut", ctz_lut<uint32_t>},
        {"builtin", ctz_builtin<uint32_t>},
        {"popcount", ctz_popcount<uint32_t>},
        {"debruijn", ctz_debruijn}
    }};



// Minimal reference function for approximate reference for benchmarking overhead. NOT a valid population count implementation.
template <typename T>
unsigned int popcount_baseline(T value)
{
    return static_cast<unsigned int>(value & T{1});
}

template <typename T>
unsigned int clz_baseline(T value)
{
    return static_cast<unsigned int>(value & T{1});
}

template <typename T>
unsigned int ctz_baseline(T value)
{
    return static_cast<unsigned int>(value & T{1});
}

template <typename T>
BenchmarkResult benchmark_popcount(PopcountFn<T> fn, const std::array<T, DATASET_SIZE> &inputs)
{
    PopcountFn<T> volatile measured_fn = fn;

    std::array<double, NUM_SAMPLES> samples{};

    // Warm-up
    uint32_t warmup_checksum = 0;

    for (T value : inputs)
    {
        warmup_checksum += measured_fn(value);
    }

    benchmark_sink = warmup_checksum;

    // Timed samples
    for (unsigned int sample = 0; sample < NUM_SAMPLES; ++sample)
    {
        uint32_t checksum = 0;

        asm volatile("" ::: "memory");

        const uint32_t start = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        for (unsigned int rep = 0; rep < REPETITIONS; ++rep)
        {
            for (T value : inputs)
            {
                checksum += measured_fn(value);
            }
        }

        asm volatile("" : : "r"(checksum) : "memory");

        const uint32_t end = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        const uint32_t elapsed = end - start;

        benchmark_sink = checksum;

        samples[sample] = static_cast<double>(elapsed) / (DATASET_SIZE * REPETITIONS);
    }

    std::sort(samples.begin(), samples.end());

    return {samples.front(), samples[NUM_SAMPLES / 2], samples.back()};
}

template <typename T>
BenchmarkResult benchmark_clz(CLZFn<T> fn, const std::array<T, DATASET_SIZE> &inputs)
{
    CLZFn<T> volatile measured_fn = fn;

    std::array<double, NUM_SAMPLES> samples{};

    // Warm-up
    uint32_t warmup_checksum = 0;

    for (T value : inputs)
    {
        warmup_checksum += measured_fn(value);
    }

    benchmark_sink = warmup_checksum;

    // Timed samples
    for (unsigned int sample = 0; sample < NUM_SAMPLES; ++sample)
    {
        uint32_t checksum = 0;

        asm volatile("" ::: "memory");

        const uint32_t start = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        for (unsigned int rep = 0; rep < REPETITIONS; ++rep)
        {
            for (T value : inputs)
            {
                checksum += measured_fn(value);
            }
        }

        asm volatile("" : : "r"(checksum) : "memory");

        const uint32_t end = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        const uint32_t elapsed = end - start;

        benchmark_sink = checksum;

        samples[sample] = static_cast<double>(elapsed) / (DATASET_SIZE * REPETITIONS);
    }

    std::sort(samples.begin(), samples.end());

    return {samples.front(), samples[NUM_SAMPLES / 2], samples.back()};
}

template <typename T>
BenchmarkResult benchmark_ctz(CTZFn<T> fn, const std::array<T, DATASET_SIZE> &inputs)
{
    CTZFn<T> volatile measured_fn = fn;

    std::array<double, NUM_SAMPLES> samples{};

    // Warm-up
    uint32_t warmup_checksum = 0;

    for (T value : inputs)
    {
        warmup_checksum += measured_fn(value);
    }

    benchmark_sink = warmup_checksum;

    // Timed samples
    for (unsigned int sample = 0; sample < NUM_SAMPLES; ++sample)
    {
        uint32_t checksum = 0;

        asm volatile("" ::: "memory");

        const uint32_t start = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        for (unsigned int rep = 0; rep < REPETITIONS; ++rep)
        {
            for (T value : inputs)
            {
                checksum += measured_fn(value);
            }
        }

        asm volatile("" : : "r"(checksum) : "memory");

        const uint32_t end = esp_cpu_get_cycle_count();

        asm volatile("" ::: "memory");

        const uint32_t elapsed = end - start;

        benchmark_sink = checksum;

        samples[sample] = static_cast<double>(elapsed) / (DATASET_SIZE * REPETITIONS);
    }

    std::sort(samples.begin(), samples.end());

    return {samples.front(), samples[NUM_SAMPLES / 2], samples.back()};
}

enum class BitDistribution
{
    Low,
    High,
    RandomExact,
    UniformRandom
};

enum class ZeroBitDistribution
{
    Single,
    Dense,
    RandomExact,
    UniformRandom
};

template <typename T>
T generate_clz_value(unsigned int count, ZeroBitDistribution distribution, std::mt19937_64 &rng)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (count > bits)
    {
        std::printf("[FAIL] Invalid zero count\n");
        std::abort();
    }

    if (count == bits)
    {
        return T{0};
    }

    switch(distribution)
    {
        case ZeroBitDistribution::Single:
        {
            return static_cast<T>(T{1} << (bits - count - 1));
        }
        case ZeroBitDistribution::Dense:
        {
            return low_mask<T>(bits - count);
        }
        case ZeroBitDistribution::RandomExact:
        {
            T value = static_cast<T>(T{1} << (bits - count - 1));
            value |= static_cast<T>(rng()) & low_mask<T>(bits - count - 1);

            return value;
        }
        case ZeroBitDistribution::UniformRandom:
        {
            return static_cast<T>(rng());
        }
    }
    std::abort();
}

template <typename T>
T generate_ctz_value(unsigned int count, ZeroBitDistribution distribution, std::mt19937_64 &rng)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (count > bits)
    {
        std::printf("[FAIL] Invalid zero count\n");
        std::abort();
    }

    if (count == bits)
    {
        return T{0};
    }

    switch (distribution)
    {
        case ZeroBitDistribution::Single:
        {
            return static_cast<T>(T{1} << count);
        }
        case ZeroBitDistribution::Dense:
        {
            return ~low_mask<T>(count);
        }
        case ZeroBitDistribution::RandomExact:
        {
            T value = static_cast<T>(T{1} << count);
            value |= static_cast<T>(rng()) & ~low_mask<T>(count);

            return value;
        }
        case ZeroBitDistribution::UniformRandom:
        {
            return static_cast<T>(rng());
        }
    }
    std::abort();
}

template <typename T>
T generate_popcount_value(
    unsigned int count,
    BitDistribution distribution,
    std::mt19937_64 &rng)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (distribution != BitDistribution::UniformRandom &&
        count > bits)
    {
        std::printf("[FAIL] Invalid population count\n");
        std::abort();
    }

    switch (distribution)
    {
        case BitDistribution::Low:
        {
            return low_mask<T>(count);
        }

        case BitDistribution::High:
        {
            if (count == 0)
            {
                return T{0};
            }

            const T mask = low_mask<T>(count);

            return static_cast<T>(
                mask << (bits - count));
        }

        case BitDistribution::RandomExact:
        {
            T value = 0;

            std::uniform_int_distribution<unsigned int>
                position_dist(0, bits - 1);

            while (count > 0)
            {
                const unsigned int position =
                    position_dist(rng);

                if (!test_bit(value, position))
                {
                    value = set_bit(value, position);
                    --count;
                }
            }

            return value;
        }

        case BitDistribution::UniformRandom:
        {
            return static_cast<T>(rng());
        }
    }

    std::abort();
}

template <typename T>
void generate_popcount_dataset(std::array<T, DATASET_SIZE> &inputs, unsigned int count,
    BitDistribution distribution, std::mt19937_64 &rng)
{
    for (std::size_t i = 0; i < DATASET_SIZE; ++i)
    {
        inputs[i] = generate_popcount_value<T>(count, distribution, rng);
    }
}

template <typename T>
void generate_clz_dataset(std::array<T, DATASET_SIZE> &inputs, unsigned int count,
    ZeroBitDistribution distribution, std::mt19937_64 &rng)
{
    for (std::size_t i = 0; i < DATASET_SIZE; ++i)
    {
        inputs[i] = generate_clz_value<T>(count, distribution, rng);
    }
}

template <typename T>
void generate_ctz_dataset(std::array<T, DATASET_SIZE> &inputs, unsigned int count,
    ZeroBitDistribution distribution, std::mt19937_64 &rng)
{
    for (std::size_t i = 0; i < DATASET_SIZE; ++i)
    {
        inputs[i] = generate_ctz_value<T>(count, distribution, rng);
    }
}

template <typename T>
bool validate_popcount_dataset(
    const std::array<T, DATASET_SIZE> &inputs,
    unsigned int count,
    BitDistribution distribution)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    // Uniform random inputs have no fixed population count.
    if (distribution == BitDistribution::UniformRandom)
    {
        return true;
    }

    if (count > bits)
    {
        return false;
    }

    for (std::size_t i = 0; i < inputs.size(); ++i)
    {
        const std::bitset<bits> pattern(inputs[i]);

        // Validate the population count.
        if (pattern.count() != count)
        {
            std::printf(
                "[FAIL] Dataset: index=%zu, "
                "value=0x%llX, expected=%u, actual=%zu\n",
                i,
                static_cast<unsigned long long>(inputs[i]),
                count,
                pattern.count());

            return false;
        }

        // Validate bit positions.
        for (unsigned int position = 0; position < bits; ++position)
        {
            bool expected_bit;

            switch (distribution)
            {
            case BitDistribution::Low:
                expected_bit = position < count;
                break;

            case BitDistribution::High:
                expected_bit = position >= bits - count;
                break;

            case BitDistribution::RandomExact:
                // Any bit position is acceptable.
                continue;

            default:
                return false;
            }

            if (pattern.test(position) != expected_bit)
            {
                std::printf(
                    "[FAIL] Dataset: index=%zu, "
                    "value=0x%llX, position=%u\n",
                    i,
                    static_cast<unsigned long long>(inputs[i]),
                    position);

                return false;
            }
        }
    }

    return true;
}

template <typename T>
bool validate_clz_dataset(const std::array<T, DATASET_SIZE> &inputs,
    unsigned int count, ZeroBitDistribution distribution)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (distribution == ZeroBitDistribution::UniformRandom)
    {
        return true;
    }

    if (count > bits)
    {
        return false;
    }
    

    for (std::size_t i = 0; i < inputs.size(); ++i)
    {
        const unsigned int zero_count = std::countl_zero(inputs[i]);

        if (zero_count != count)
        {
                std::printf(
                "[FAIL] Dataset: index=%zu, "
                "value=0x%llX, expected=%u, actual=%u\n",
                i,
                static_cast<unsigned long long>(inputs[i]),
                count,
                zero_count);

            return false;
        }

        const unsigned int ones = std::popcount(inputs[i]);

        if (distribution == ZeroBitDistribution::Single &&
            ones != (count == bits ? 0U : 1U))
        {
            std::printf(
                "[FAIL] Single distribution: index=%zu, ones=%u\n",
                i, ones
            );
            return false;
        }

        if (distribution == ZeroBitDistribution::Dense &&
            ones != bits - count)
        {
            std::printf(
                "[FAIL] Dense distribution: index=%zu, ones=%u\n",
                i, ones
            );
            return false;
        }
    }
    
    return true;
}

template <typename T>
bool validate_ctz_dataset(const std::array<T, DATASET_SIZE> &inputs,
    unsigned int count, ZeroBitDistribution distribution)
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (distribution == ZeroBitDistribution::UniformRandom)
    {
        return true;
    }

    if (count > bits)
    {
        return false;
    }

    for (std::size_t i = 0; i < inputs.size(); ++i)
    {
        const unsigned int zero_count = std::countr_zero(inputs[i]);

        if (zero_count != count)
        {
                std::printf(
                "[FAIL] Dataset: index=%zu, "
                "value=0x%llX, expected=%u, actual=%u\n",
                i,
                static_cast<unsigned long long>(inputs[i]),
                count,
                zero_count);

            return false;
        }

        const unsigned int ones = std::popcount(inputs[i]);

        if (distribution == ZeroBitDistribution::Single &&
            ones != (count == bits ? 0U : 1U))
        {
            std::printf(
                "[FAIL] Single distribution: index=%zu, ones=%u\n",
                i, ones
            );
            return false;
        }

        if (distribution == ZeroBitDistribution::Dense &&
            ones != bits - count)
        {
            std::printf(
                "[FAIL] Dense distribution: index=%zu, ones=%u\n",
                i, ones
            );
            return false;
        }
    }
    
    return true;
}

template <typename T>
void benchmark_popcount_dataset(
    const std::array<T, DATASET_SIZE> &inputs,
    int reported_count,
    BitDistribution distribution)
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    for (const auto &variant : popcount_variants<T>)
    {
        const BenchmarkResult result = benchmark_popcount(variant.function, inputs);

        std::printf(
            "%u,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            reported_count,
            (distribution == BitDistribution::Low) ? "low" :
            (distribution == BitDistribution::High) ? "high" :
            (distribution == BitDistribution::RandomExact) ?
            "random_exact" : "uniform_random",
            variant.name,
            result.min,
            result.median,
            result.max
        );
    }
    if (distribution == BitDistribution::UniformRandom)
    {
        const BenchmarkResult baseline = benchmark_popcount(popcount_baseline<T>, inputs);

        std::printf(
            "%u,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            reported_count,
            "uniform_random",
            "baseline",
            baseline.min,
            baseline.median,
            baseline.max
        );
    }
}

template <typename T>
void benchmark_clz_dataset(const std::array<T, DATASET_SIZE> &inputs,
    int reported_count, ZeroBitDistribution distribution)
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    for (const auto &variant : clz_variants<T>)
    {
        const BenchmarkResult result = benchmark_clz(variant.function, inputs);

        std::printf(
            "%u,%s,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            "clz",
            reported_count,
            (distribution == ZeroBitDistribution::Single) ? "single" :
            (distribution == ZeroBitDistribution::Dense) ? "dense" :
            (distribution == ZeroBitDistribution::RandomExact) ?
            "random_exact" : "uniform_random",
            variant.name,
            result.min,
            result.median,
            result.max
        );
    }

    if (distribution == ZeroBitDistribution::UniformRandom)
    {
        const BenchmarkResult baseline = benchmark_clz(clz_baseline<T>, inputs);

        std::printf(
            "%u,%s,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            "clz",
            reported_count,
            "uniform_random",
            "baseline",
            baseline.min,
            baseline.median,
            baseline.max
        );
    }
}

template <typename T>
void benchmark_ctz_dataset(const std::array<T, DATASET_SIZE> &inputs,
    int reported_count, ZeroBitDistribution distribution)
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    for (const auto &variant : ctz_variants<T>)
    {
        const BenchmarkResult result = benchmark_ctz(variant.function, inputs);

        std::printf(
            "%u,%s,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            "ctz",
            reported_count,
            (distribution == ZeroBitDistribution::Single) ? "single" :
            (distribution == ZeroBitDistribution::Dense) ? "dense" :
            (distribution == ZeroBitDistribution::RandomExact) ?
            "random_exact" : "uniform_random",
            variant.name,
            result.min,
            result.median,
            result.max
        );
    }

    if (distribution == ZeroBitDistribution::UniformRandom)
    {
        const BenchmarkResult baseline = benchmark_ctz(ctz_baseline<T>, inputs);

        std::printf(
            "%u,%s,%d,%s,%s,%.2f,%.2f,%.2f\n",
            bits,
            "ctz",
            reported_count,
            "uniform_random",
            "baseline",
            baseline.min,
            baseline.median,
            baseline.max
        );
    }
}


template <typename T>
bool run_popcount_benchmarks()
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    static std::array<T, DATASET_SIZE> inputs{};

    constexpr std::array distributions = {
        BitDistribution::Low,
        BitDistribution::High,
        BitDistribution::RandomExact
    };

    for (unsigned int count = 0; count <= bits; ++count)
    {
        for (BitDistribution distribution : distributions)
        {
            generate_popcount_dataset(inputs, count, distribution, rng);

            if (!validate_popcount_dataset(inputs, count, distribution))
            {
                return false;
            }

            benchmark_popcount_dataset(inputs, static_cast<int>(count), distribution);

            vTaskDelay(1);
        }
    }

    // Uniform-random dataset.
    generate_popcount_dataset(inputs, 0, BitDistribution::UniformRandom, rng);

    benchmark_popcount_dataset(inputs, -1, BitDistribution::UniformRandom);

    vTaskDelay(1);

    return true;
}

template <typename T>
bool run_clz_benchmarks()
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    static std::array<T, DATASET_SIZE> inputs{};

    constexpr std::array distributions = {
        ZeroBitDistribution::Single,
        ZeroBitDistribution::Dense,
        ZeroBitDistribution::RandomExact,
    };

    for (unsigned int count = 0; count <= bits; ++count)
    {
        for (ZeroBitDistribution distribution : distributions)
        {
            generate_clz_dataset(inputs, count, distribution, rng);

            if (!validate_clz_dataset(inputs, count, distribution))
            {
                return false;
            }

            benchmark_clz_dataset(inputs, static_cast<int>(count), distribution);

            vTaskDelay(1);
        }
    }

    generate_clz_dataset(inputs, 0, ZeroBitDistribution::UniformRandom, rng);

    benchmark_clz_dataset(inputs, -1, ZeroBitDistribution::UniformRandom);

    vTaskDelay(1);

    return true;
}

template <typename T>
bool run_ctz_benchmarks()
{
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    static std::array<T, DATASET_SIZE> inputs{};

    constexpr std::array distributions = {
        ZeroBitDistribution::Single,
        ZeroBitDistribution::Dense,
        ZeroBitDistribution::RandomExact,
    };

    for (unsigned int count = 0; count <= bits; ++count)
    {
        for (ZeroBitDistribution distribution : distributions)
        {
            generate_ctz_dataset(inputs, count, distribution, rng);

            if (!validate_ctz_dataset(inputs, count, distribution))
            {
                return false;
            }

            benchmark_ctz_dataset(inputs, static_cast<int>(count), distribution);

            vTaskDelay(1);
        }
    }

    generate_ctz_dataset(inputs, 0, ZeroBitDistribution::UniformRandom, rng);

    benchmark_ctz_dataset(inputs, -1, ZeroBitDistribution::UniformRandom);

    vTaskDelay(1);

    return true;
}

void run_bits_benchmarks()
{
    // std::printf("\n==============================\n");
    // std::printf("    POPULATION COUNT BENCHMARKS\n");
    // std::printf("==============================\n");

    std::printf("CPU core: %d\n", esp_cpu_get_core_id());

    // std::printf(
    //     "bits,popcount,distribution,algorithm,min,median,max\n"
    // );
    std::printf("\n==============================\n");
    std::printf("    ZERO COUNT BENCHMARKS\n");
    std::printf("==============================\n");
    std::printf(
        "bits,operation,zero_count,distribution,algorithm,min,median,max\n"
    );

    // const bool completed =
    //     run_popcount_benchmarks<uint8_t>() &&
    //     run_popcount_benchmarks<uint16_t>() &&
    //     run_popcount_benchmarks<uint32_t>() &&
    //     run_popcount_benchmarks<uint64_t>();

    const bool clz_completed =
        run_clz_benchmarks<uint8_t>() &&
        run_clz_benchmarks<uint16_t>() &&
        run_clz_benchmarks<uint32_t>() &&
        run_clz_benchmarks<uint64_t>();



    const bool ctz_completed = run_ctz_benchmarks<uint8_t>() &&
        run_ctz_benchmarks<uint16_t>() &&
        run_ctz_benchmarks<uint32_t>() &&
        run_ctz_benchmarks<uint64_t>();

    std::printf(
        "\nCLZ Benchmark result: %s\n",
        clz_completed ? "COMPLETED" : "ABORTED"
    );
    std::printf(
        "\nCTZ Benchmark result: %s\n",
        ctz_completed ? "COMPLETED" : "ABORTED"
    );
}