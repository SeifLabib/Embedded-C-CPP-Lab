#include <cstdio>
#include <cstring>
#include <cstdint>
#include <cstddef>
#include <random>
#include <algorithm>
#include <climits>

#include "memory.h"
#include "stress_test_memory.h"

static constexpr size_t MAX_BUFFER_SIZE = 4096;
static constexpr size_t BUFFER_CAPACITY = MAX_BUFFER_SIZE + 64;
static constexpr size_t NUM_ITERATIONS = 256;
static constexpr uint32_t SEED = 42;

// Pseudo-random function generator returning a 32-bit number, seed for reproducibility
static std::mt19937 rng(SEED);

using MemcpyFn = void *(*)(void *, const void *, size_t);

static void fill_random(unsigned char *buffer, size_t n)
{
    for (size_t i = 0; i < n; i++)
    {
        // static cast explicitly converts the random number to unsigned char
        buffer[i] = static_cast<unsigned char>(rng());
    }
}

static bool stress_memcpy(MemcpyFn memcpy_fn)
{
    alignas(16) static unsigned char source[BUFFER_CAPACITY];
    alignas(16) static unsigned char actual[BUFFER_CAPACITY];
    alignas(16) static unsigned char expected[BUFFER_CAPACITY];
    static unsigned char source_before[BUFFER_CAPACITY];

    constexpr size_t boundary_sizes[] = {
        0, 1, 2, 3, 4, 7, 8, 15, 16,
        31, 32, 63, 64, 255, 256,
        1023, 1024, 4095, 4096};

    constexpr size_t num_boundary_sizes =
        sizeof(boundary_sizes) / sizeof(boundary_sizes[0]);

    for (size_t i = 0; i < NUM_ITERATIONS; i++)
    {
        size_t n = (i < num_boundary_sizes)
                       ? boundary_sizes[i]
                       : rng() % (MAX_BUFFER_SIZE + 1);

        size_t src_offset = 16 + rng() % 16;
        size_t dst_offset = 16 + rng() % 16;

        fill_random(source, BUFFER_CAPACITY);
        fill_random(actual, BUFFER_CAPACITY);

        std::memcpy(source_before, source, BUFFER_CAPACITY);
        std::memcpy(expected, actual, BUFFER_CAPACITY);

        void *result = memcpy_fn(
            actual + dst_offset,
            source + src_offset,
            n);

        std::memcpy(
            expected + dst_offset,
            source + src_offset,
            n);

        if (
            std::memcmp(actual, expected, BUFFER_CAPACITY) != 0 ||
            std::memcmp(source, source_before, BUFFER_CAPACITY) != 0 ||
            result != actual + dst_offset)
        {
            std::printf(
                "[FAIL] memcpy: iteration=%zu, n=%zu, "
                "src_offset=%zu, dst_offset=%zu\n",
                i, n, src_offset, dst_offset);

            return false;
        }
    }

    std::printf(
        "[PASS] memcpy: %zu iterations\n",
        NUM_ITERATIONS);

    return true;
}

static bool stress_memcpy_exhaustive(MemcpyFn memcpy_fn)
{
    for (size_t src_offset = 0; src_offset < 16; src_offset++)
    {
        for (size_t dst_offset = 0; dst_offset < 16; dst_offset++)
        {
            for (size_t n = 0; n <= 64; n++)
            {
                alignas(16) unsigned char source[96];
                alignas(16) unsigned char actual[96];
                alignas(16) unsigned char expected[96];

                fill_random(source, sizeof(source));
                fill_random(actual, sizeof(actual));

                for (size_t i = 0; i < n; i++)
                {
                    actual[dst_offset + i] = source[src_offset + i] ^ 0xFF;
                }

                std::memcpy(expected, actual, sizeof(actual));

                void *result = memcpy_fn(
                    actual + dst_offset,
                    source + src_offset,
                    n);

                std::memcpy(
                    expected + dst_offset,
                    source + src_offset,
                    n);

                if (
                    std::memcmp(actual, expected, sizeof(actual)) != 0 ||
                    result != actual + dst_offset)
                {
                    std::printf(
                        "[FAIL] %s: src_offset=%zu, "
                        "dst_offset=%zu, n=%zu\n",
                        __FUNCTION__, src_offset, dst_offset, n);

                    return false;
                }
            }
        }
    }

    return true;
}

static bool stress_memmove()
{
    constexpr size_t SIZE = 32;

    unsigned char original[SIZE];
    unsigned char actual[SIZE];
    unsigned char expected[SIZE];

    size_t test_count = 0;

    fill_random(original, SIZE);

    for (size_t src = 0; src < SIZE; src++)
    {
        for (size_t dst = 0; dst < SIZE; dst++)
        {
            size_t max_length = std::min(
                SIZE - src,
                SIZE - dst);

            for (size_t n = 0; n <= max_length; n++)
            {
                std::memcpy(actual, original, SIZE);
                std::memcpy(expected, original, SIZE);

                void *result = lab_memmove(
                    actual + dst,
                    actual + src,
                    n);

                std::memmove(
                    expected + dst,
                    expected + src,
                    n);

                test_count++;

                if (
                    std::memcmp(actual, expected, SIZE) != 0 ||
                    result != actual + dst)
                {
                    std::printf(
                        "[FAIL] memmove: src=%zu, "
                        "dst=%zu, n=%zu\n",
                        src, dst, n);

                    return false;
                }
            }
        }
    }

    std::printf(
        "[PASS] memmove: %zu combinations\n",
        test_count);

    return true;
}

static bool stress_memset()
{
    constexpr size_t SIZE = 64;
    constexpr size_t MAX_LENGTH = 32;
    constexpr size_t ALIGNMENT = 16;

    constexpr int values[] = {
        0, 1, 127, 128, 255,
        256, 257, -1, -128,
        INT_MIN, INT_MAX};

    alignas(ALIGNMENT) unsigned char actual[SIZE];
    alignas(ALIGNMENT) unsigned char expected[SIZE];

    size_t count = 0;

    for (size_t offset = 0; offset < ALIGNMENT; offset++)
    {
        for (size_t n = 0; n <= MAX_LENGTH; n++)
        {
            for (int value : values)
            {
                unsigned char byte =
                    static_cast<unsigned char>(value);

                // Guarantee that every targeted byte must change.
                std::memset(actual, byte ^ 0xFF, SIZE);
                std::memcpy(expected, actual, SIZE);

                size_t start = 16 + offset;

                void *result = lab_memset(
                    actual + start, value, n);

                std::memset(expected + start, value, n);

                if (
                    std::memcmp(actual, expected, SIZE) != 0 ||
                    result != actual + start)
                {
                    std::printf(
                        "[FAIL] memset: offset=%zu, "
                        "n=%zu, value=%d\n",
                        offset, n, value);

                    return false;
                }

                count++;
            }
        }
    }

    std::printf(
        "[PASS] memset: %zu cases\n",
        count);

    return true;
}

static int sign(int value)
{
    return (value > 0) - (value < 0);
}

static bool stress_memcmp()
{
    constexpr size_t SIZE = 32;

    unsigned char buffer1[SIZE + 16];
    unsigned char buffer2[SIZE + 16];

    for (size_t n = 0; n <= SIZE; n++)
    {
        fill_random(buffer1, sizeof(buffer1));
        std::memcpy(buffer2, buffer1, sizeof(buffer1));

        // Guarantee that the bytes after n are different.
        for (size_t j = n; j < sizeof(buffer1); j++)
        {
            buffer2[j] = buffer1[j] ^ 0xFF;
        }

        int result = lab_memcmp(buffer1, buffer2, n);

        if (result != 0)
        {
            std::printf("[FAIL] memcmp boundary: n=%zu\n", n);
            return false;
        }
    }
    return true;
}

static bool stress_memcmp_exhaustive()
{
    size_t count = 0;

    for (int a = 0; a <= 255; a++)
    {
        for (int b = 0; b <= 255; b++)
        {
            unsigned char byte1 = static_cast<unsigned char>(a);
            unsigned char byte2 = static_cast<unsigned char>(b);

            int result = lab_memcmp(&byte1, &byte2, 1);
            int expected = a - b;

            if (sign(result) != sign(expected))
            {
                std::printf(
                    "[FAIL] memcmp: a=%d, b=%d, result=%d\n",
                    a, b, result);

                return false;
            }

            count++;
        }
    }

    std::printf(
        "[PASS] memcmp exhaustive: %zu cases\n",
        count);

    return true;
}

static bool stress_memcmp_adversarial()
{
    constexpr size_t SIZE = 32;

    unsigned char a[SIZE];
    unsigned char b[SIZE];

    size_t count = 0;

    for (size_t pos = 0; pos < SIZE; pos++)
    {
        fill_random(a, SIZE);
        std::memcpy(b, a, SIZE);

        // First mismatch: A > B
        a[pos] = 0x80;
        b[pos] = 0x7F;

        // All subsequent mismatches: A < B
        for (size_t j = pos + 1; j < SIZE; j++)
        {
            a[j] = 0x00;
            b[j] = 0xFF;
        }

        for (size_t n = 0; n <= SIZE; n++)
        {
            int expected = (n <= pos) ? 0 : 1;

            int result_ab = sign(lab_memcmp(a, b, n));
            int result_ba = sign(lab_memcmp(b, a, n));

            if (result_ab != expected ||
                result_ba != -expected)
            {
                std::printf(
                    "[FAIL] memcmp: pos=%zu, n=%zu\n",
                    pos, n);

                return false;
            }

            count += 2;
        }
    }

    std::printf(
        "[PASS] memcmp adversarial: %zu cases\n",
        count);

    return true;
}

void run_memory_stress_tests()
{
    rng.seed(SEED);

    std::printf("\n==============================\n");
    std::printf("     MEMORY STRESS TESTS\n");
    std::printf("==============================\n");

    bool memcpy_passed = stress_memcpy(lab_memcpy);
    bool memcpy_ptr_passed = stress_memcpy(lab_memcpy_ptr);
    bool memcpy_word_passed = stress_memcpy(lab_memcpy_word);
    bool memcpy_unrolled_byte_passed = stress_memcpy(lab_memcpy_unrolled_byte);
    bool memcpy_unrolled_word_passed = stress_memcpy(lab_memcpy_unrolled_word);
    bool memcpy_simd_passed = stress_memcpy(lab_memcpy_simd);
    bool memcpy_simd_unrolled_passed = stress_memcpy(lab_memcpy_simd_unrolled);
    bool memcpy_hybrid_passed = stress_memcpy(lab_memcpy_hybrid);
    bool memmove_passed = stress_memmove();
    bool memcmp_exhaustive_passed = stress_memcmp_exhaustive();
    bool memcmp_passed = stress_memcmp();
    bool memcmp_adversarial_passed = stress_memcmp_adversarial();
    bool memset_passed = stress_memset();

    std::printf("\nOverall result: %s\n",
                (memcpy_passed && memmove_passed && memcmp_exhaustive_passed && memcpy_ptr_passed && memcpy_word_passed && memcpy_unrolled_byte_passed && memcpy_unrolled_word_passed && memcpy_simd_passed && memcmp_exhaustive_passed && memcmp_passed && memcmp_adversarial_passed && memset_passed)
                    ? "PASS"
                    : "FAIL");

    memcpy_passed = stress_memcpy_exhaustive(lab_memcpy);
    memcpy_ptr_passed = stress_memcpy_exhaustive(lab_memcpy_ptr);
    memcpy_word_passed = stress_memcpy_exhaustive(lab_memcpy_word);
    memcpy_unrolled_byte_passed = stress_memcpy_exhaustive(lab_memcpy_unrolled_byte);
    memcpy_unrolled_word_passed = stress_memcpy_exhaustive(lab_memcpy_unrolled_word);
    memcpy_simd_passed = stress_memcpy_exhaustive(lab_memcpy_simd);
    memcpy_simd_unrolled_passed = stress_memcpy_exhaustive(lab_memcpy_simd_unrolled);
    memcpy_hybrid_passed = stress_memcpy_exhaustive(lab_memcpy_hybrid);

    std::printf("\nOverall result for memcpy exhaustive tests: %s\n",
                (memcpy_passed && memcpy_ptr_passed && memcpy_word_passed && memcpy_unrolled_byte_passed && memcpy_unrolled_word_passed && memcpy_simd_passed && memcpy_simd_unrolled_passed && memcpy_hybrid_passed)
                    ? "PASS"
                    : "FAIL");

    std::printf("==============================\n");
}