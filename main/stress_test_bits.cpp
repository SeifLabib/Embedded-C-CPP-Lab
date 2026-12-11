#include <limits>
#include <type_traits>
#include <bitset>
#include <cstdint>
#include <cstddef>
#include <random>
#include <algorithm>

#include "freertos/FreeRTOS.h"
#include "freertos/task.h"
#include "esp_cpu.h"

#include "stress_test_bits.h"
#include "bit_manipulation.hpp"

static constexpr size_t NUM_ITERATIONS = 10000;
static constexpr uint64_t SEED = 42;

// Pseudo-random function generator returning a 64-bit number, seed for reproducibility
static std::mt19937_64 rng(SEED);

using namespace lab::bits;


template <typename T>
constexpr bool check_popcount(T value, unsigned int expected)
{   
    if constexpr (std::is_same_v<T, uint64_t>)
    {
        if (popcount_swar_split(value) != expected)
        {
            return false;
        }
    }
    return popcount_naive(value) == expected &&
           popcount_shift(value) == expected &&
           popcount_kernighan(value) == expected &&
           popcount_lut(value) == expected &&
           popcount_swar(value) == expected &&
           popcount_builtin(value) == expected;
}

template <typename T>
unsigned int reference_popcount(T value)
{
    static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
    return static_cast<unsigned int>(
        std::bitset<std::numeric_limits<T>::digits>(value).count()
    );
}

template <typename T>
bool exhaustive_popcount()
{
    static_assert(is_valid_bit_type_v<T>,
                  "Invalid integer type");

    static_assert(std::numeric_limits<T>::digits <= 16,
                  "Type too large for exhaustive testing");

    for (uint32_t value = 0; value <= std::numeric_limits<T>::max(); ++value)
    {
        unsigned int expected = reference_popcount(value);
        if (!check_popcount(value, expected))
        {
            std::printf(
                "[FAIL] popcount: value=%llu, expected=%u\n",
                static_cast<unsigned long long>(value),
                expected
            );
            return false;
        }
        if (value % 5000 == 0)
        {
            vTaskDelay(1);
        }
    }
    return true;
}

template <typename T>
bool stress_popcount()
{
    static_assert(is_valid_bit_type_v<T>,
                  "Invalid integer type");

    for (size_t i = 0; i < NUM_ITERATIONS; ++i)
    {
        T value = static_cast<T>(rng());
        unsigned int expected = reference_popcount(value);
        if (!check_popcount(value, expected))
        {
            std::printf(
                "[FAIL] popcount: value=%llu, expected=%u\n",
                static_cast<unsigned long long>(value),
                expected
            );
            return false;
        }
        if (i % 5000 == 0)
        {
            vTaskDelay(1);
        }
    }
    return true;
}

template <typename T>
bool stress_popcount_adversarial()
{
    static_assert(is_valid_bit_type_v<T>,
                  "Invalid integer type");

    constexpr unsigned int bits =
        std::numeric_limits<T>::digits;

    constexpr T max_value =
        std::numeric_limits<T>::max();

    auto check = [](T value,
                    unsigned int expected,
                    const char *pattern) -> bool
    {
        if (!check_popcount(value, expected))
        {
            std::printf(
                "[FAIL] popcount adversarial: "
                "pattern=%s, value=0x%llX, expected=%u\n",
                pattern,
                static_cast<unsigned long long>(value),
                expected
            );

            return false;
        }

        return true;
    };

    // 1. Boundary values.
    if (!check(T{0}, 0, "all zeros") ||
        !check(max_value, bits, "all ones"))
    {
        return false;
    }

    // 2. Alternating patterns.
    constexpr T alternating =
        static_cast<T>(max_value / 3);

    if (!check(alternating, bits / 2, "alternating 01") ||
        !check(static_cast<T>(~alternating),
               bits / 2, "alternating 10"))
    {
        return false;
    }

    // 3. Walking one and walking zero.
    for (unsigned int i = 0; i < bits; ++i)
    {
        T value = static_cast<T>(T{1} << i);

        if (!check(value, 1, "walking one") ||
            !check(static_cast<T>(~value),
                   bits - 1, "walking zero"))
        {
            return false;
        }
    }
    
    // 4. Consecutive set bits at every valid position.
    for (unsigned int count = 1; count <= bits; ++count)
    {
        for (unsigned int offset = 0;
             offset <= bits - count;
             ++offset)
        {
            T value = static_cast<T>(
                low_mask<T>(count) << offset
            );

            if (!check(value, count, "consecutive bits"))
            {
                return false;
            }
        }
    }

    // 5. Every combination of two set or cleared bits.
    for (unsigned int i = 0; i < bits; ++i)
    {
        for (unsigned int j = i + 1; j < bits; ++j)
        {
            T value = static_cast<T>(
                (T{1} << i) | (T{1} << j)
            );

            if (!check(value, 2, "two set bits") ||
                !check(static_cast<T>(~value),
                       bits - 2, "two cleared bits"))
            {
                return false;
            }
        }
        vTaskDelay(1);
    }

    return true;
}

void run_bits_stress_tests()
{
    std::printf("\n==============================\n");
    std::printf("     BIT MANIPULATION TESTS\n");
    std::printf("==============================\n");

    bool exhaustive_passed = exhaustive_popcount<uint8_t>() &&
                             exhaustive_popcount<uint16_t>();

    vTaskDelay(1);

    bool stress_passed = stress_popcount<uint32_t>() &&
                         stress_popcount<uint64_t>();
    
    vTaskDelay(1);

    bool adversarial_passed = stress_popcount_adversarial<uint8_t>() &&
                              stress_popcount_adversarial<uint16_t>() &&
                              stress_popcount_adversarial<uint32_t>() &&
                              stress_popcount_adversarial<uint64_t>();

    std::printf("\nOverall result: %s\n",
                (exhaustive_passed && stress_passed && adversarial_passed)
                    ? "PASS"
                    : "FAIL");
    return;
}