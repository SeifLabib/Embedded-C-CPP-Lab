#include <limits>
#include <type_traits>
#include <bitset>
#include <bit>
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
        std::bitset<std::numeric_limits<T>::digits>(value).count());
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
                expected);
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
                expected);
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
                expected);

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
                low_mask<T>(count) << offset);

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
                (T{1} << i) | (T{1} << j));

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

template <typename T>
constexpr bool check_clz(T value, unsigned int expected)
{
    bool result32 = true;
    if constexpr (std::numeric_limits<T>::digits == 32)
    {
        result32 = clz_debruijn(static_cast<uint32_t>(value)) == expected;
    }
    return clz_naive(value) == expected &&
           clz_shift(value) == expected &&
           clz_binary(value) == expected &&
           clz_lut(value) == expected &&
           clz_builtin(value) == expected &&
           clz_popcount(value) == expected &&
           result32;
}

template <typename T>
constexpr bool check_ctz(T value, unsigned int expected)
{
    bool result32 = true;
    if constexpr (std::numeric_limits<T>::digits == 32)
    {
        result32 = ctz_debruijn(static_cast<uint32_t>(value)) == expected;
    }
    return ctz_naive(value) == expected &&
           ctz_shift(value) == expected &&
           ctz_binary(value) == expected &&
           ctz_lut(value) == expected &&
           ctz_builtin(value) == expected &&
           ctz_popcount(value) == expected &&
           result32;
}

template <typename T>
unsigned int reference_clz(T value)
{
    static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

    return std::countl_zero(value);
}

template <typename T>
unsigned int reference_ctz(T value)
{
    static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

    return std::countr_zero(value);
}

template <typename T>
bool exhaustive_clz_ctz()
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    static_assert(std::numeric_limits<T>::digits <= 16, "Type too large for exhaustive testing");

    for (uint32_t i = 0; i < std::numeric_limits<T>::max(); ++i)
    {
        const T value = static_cast<T>(i);

        unsigned int expected_clz = reference_clz(value);
        unsigned int expected_ctz = reference_ctz(value);

        if (!check_clz(value, expected_clz))
        {
            std::printf(
                "[FAIL] clz: value=%llu, expected=%u\n",
                static_cast<unsigned long long>(value),
                expected_clz);
            return false;
        }

        if (!check_ctz(value, expected_ctz))
        {
            std::printf(
                "[FAIL] ctz: value=%llu, expected=%u\n",
                static_cast<unsigned long long>(value),
                expected_ctz);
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
bool validate_zero_counts(T value)
{
    const unsigned int expected_clz = reference_clz(value);
    const unsigned int expected_ctz = reference_ctz(value);

    if (!check_clz(value, expected_clz))
    {
        std::printf(
            "[FAIL] CLZ: bits=%u, value=0x%llX, expected=%u\n",
            static_cast<unsigned int>(std::numeric_limits<T>::digits),
            static_cast<unsigned long long>(value),
            expected_clz);

        return false;
    }

    if (!check_ctz(value, expected_ctz))
    {
        std::printf(
            "[FAIL] CTZ: bits=%u, value=0x%llX, expected=%u\n",
            static_cast<unsigned int>(std::numeric_limits<T>::digits),
            static_cast<unsigned long long>(value),
            expected_ctz);

        return false;
    }

    if (value != 0)
    {
        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        const unsigned int ones = std::popcount(value);

        if (expected_clz + expected_ctz + ones > bits)
        {
            return false;
        }

        if (ones == 1 &&
            expected_clz + expected_ctz != bits - 1)
        {
            return false;
        }
    }

    return true;
}

template <typename T>
bool stress_clz_ctz_adversarial()
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    constexpr T alternating_a = static_cast<T>(0xAAAA'AAAA'AAAA'AAAAULL);

    constexpr T alternating_b = static_cast<T>(0x5555'5555'5555'5555ULL);

    for (unsigned int i = 0; i < bits; ++i)
    {
        const T bit = static_cast<T>(T{1} << i);

        if (!check_clz(bit, bits - 1 - i) || !check_ctz(bit, i))
        {
            std::printf(
                "[FAIL] Power-of-two property: bits=%u, position=%u\n",
                bits,
                i
            );

            return false;
        }

        const std::array<T, 7> patterns = {
            bit,
            static_cast<T>(~bit),
            low_mask<T>(i),
            static_cast<T>(~low_mask<T>(i)),
            static_cast<T>(bit + 1),
            static_cast<T>(alternating_a >> i),
            static_cast<T>(alternating_b >> i)};

        for (T value : patterns)
        {
            if (!validate_zero_counts(value))
            {
                return false;
            }
        }
        vTaskDelay(1);
    }

    return true;
}

template <typename T>
bool stress_clz_ctz_random()
{
    for (std::size_t i = 0; i < NUM_ITERATIONS; ++i)
    {
        const T value = static_cast<T>(rng());

        if (!validate_zero_counts(value))
        {
            return false;
        }

        if (i % 1000 == 0)
        {
            vTaskDelay(1);
        }
    }

    return true;
}

template <typename T>
T generate_exact_clz(unsigned int count, std::mt19937_64 &rng)
{
    static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
    // static_assert(count <= std::numeric_limits<T>::digits, "Count must be less than or equal to the number of bits in T");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (count >= bits)
    {
        return T{0};
    }

    T value = static_cast<T>(T{1} << (bits - count - 1));
    value |= static_cast<T>(rng()) & low_mask<T>(bits - count - 1);

    return value;
}

template <typename T>
T generate_exact_ctz(unsigned int count, std::mt19937_64 &rng)
{
    static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
    // static_assert(count <= std::numeric_limits<T>::digits, "Count must be less than or equal to the number of bits in T");
    
    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    if (count >= bits)
    {
        return T{0};
    }

    T value = static_cast<T>(T{1} << count);
    value |= static_cast<T>(rng()) & ~low_mask<T>(count);

    return value;
}

template <typename T>
bool stress_clz_ctz_controlled()
{
    static_assert(is_valid_bit_type_v<T>, "Invalid integer type");

    constexpr unsigned int bits = std::numeric_limits<T>::digits;

    constexpr unsigned int samples_per_count = 100;

    for (unsigned int count = 0; count <= bits; ++count)
    {
        for (unsigned int i = 0; i < samples_per_count; ++i)
        {
            const T clz_value =
                generate_exact_clz<T>(count, rng);

            const T ctz_value =
                generate_exact_ctz<T>(count, rng);

            // Stage 1: Validate the generated inputs.
            if (reference_clz(clz_value) != count ||
                reference_ctz(ctz_value) != count)
            {
                std::printf(
                    "[FAIL] Dataset generation: bits=%u, count=%u\n",
                    bits,
                    count
                );

                return false;
            }

            // Stage 2: Validate all algorithm variants.
            if (!validate_zero_counts(clz_value) ||
                !validate_zero_counts(ctz_value))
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

    // bool exhaustive_passed = exhaustive_popcount<uint8_t>() &&
    //                          exhaustive_popcount<uint16_t>();

    // vTaskDelay(1);

    // bool stress_passed = stress_popcount<uint32_t>() &&
    //                      stress_popcount<uint64_t>();

    // vTaskDelay(1);

    // bool adversarial_passed = stress_popcount_adversarial<uint8_t>() &&
    //                           stress_popcount_adversarial<uint16_t>() &&
    //                           stress_popcount_adversarial<uint32_t>() &&
    //                           stress_popcount_adversarial<uint64_t>();

    // std::printf("\nOverall result: %s\n",
    //             (exhaustive_passed && stress_passed && adversarial_passed)
    //                 ? "PASS"
    //                 : "FAIL");
    bool exhaustive_passed = exhaustive_clz_ctz<uint8_t>() &&
                         exhaustive_clz_ctz<uint16_t>();

    vTaskDelay(1);

    bool stress_passed = stress_clz_ctz_random<uint32_t>() &&
                         stress_clz_ctz_random<uint64_t>() &&
                         stress_clz_ctz_random<uint8_t>() &&
                         stress_clz_ctz_random<uint16_t>();

    vTaskDelay(1);

    bool adversarial_passed = stress_clz_ctz_adversarial<uint8_t>() &&
                              stress_clz_ctz_adversarial<uint16_t>() &&
                              stress_clz_ctz_adversarial<uint32_t>() &&
                              stress_clz_ctz_adversarial<uint64_t>();

    vTaskDelay(1);

    bool controlled_passed = stress_clz_ctz_controlled<uint8_t>() &&
                             stress_clz_ctz_controlled<uint16_t>() &&
                             stress_clz_ctz_controlled<uint32_t>() &&
                             stress_clz_ctz_controlled<uint64_t>();
    vTaskDelay(1);
    std::printf("\nOverall result: %s\n",
                (exhaustive_passed && stress_passed && adversarial_passed && controlled_passed)
                    ? "PASS"
                    : "FAIL");
    return;
}