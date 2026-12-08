#include "bit_manipulation.hpp"

using namespace lab::bits;

// Normal operations.
static_assert(set_bit<uint8_t>(0x00, 3) == 0x08);
static_assert(clear_bit<uint8_t>(0xFF, 7) == 0x7F);
static_assert(toggle_bit<uint8_t>(0xAA, 0) == 0xAB);
static_assert(test_bit<uint8_t>(0x80, 7));
static_assert(!test_bit<uint8_t>(0x80, 6));

// Highest valid positions.
static_assert(set_bit<uint8_t>(0, 7) == 0x80);
static_assert(set_bit<uint16_t>(0, 15) == 0x8000);
static_assert(set_bit<uint32_t>(0, 31) == 0x80000000U);
static_assert(set_bit<uint64_t>(0, 63) == 0x8000000000000000ULL);

// Invalid positions.
static_assert(set_bit<uint8_t>(0xAA, 8) == 0xAA);
static_assert(clear_bit<uint32_t>(0xFF, 32) == 0xFF);
static_assert(toggle_bit<uint64_t>(0xFF, 64) == 0xFF);
static_assert(!test_bit<uint32_t>(0xFF, 100));

// Mask boundaries.
static_assert(low_mask<uint8_t>(0) == 0);
static_assert(low_mask<uint8_t>(4) == 0x0F);
static_assert(low_mask<uint8_t>(8) == UINT8_MAX);
static_assert(low_mask<uint8_t>(100) == UINT8_MAX);
static_assert(low_mask<uint16_t>(16) == UINT16_MAX);
static_assert(low_mask<uint32_t>(32) == UINT32_MAX);
static_assert(low_mask<uint64_t>(64) == UINT64_MAX);

// Type restrictions.
static_assert(is_valid_bit_type_v<uint8_t>);
static_assert(is_valid_bit_type_v<uint64_t>);
static_assert(!is_valid_bit_type_v<int32_t>);
static_assert(!is_valid_bit_type_v<bool>);
static_assert(!is_valid_bit_type_v<float>);

template <typename T>
constexpr bool check_popcount(T value, unsigned int expected)
{
    return popcount_naive(value) == expected &&
           popcount_shift(value) == expected &&
           popcount_kernighan(value) == expected &&
           popcount_lut(value) == expected &&
           popcount_swar(value) == expected &&
           popcount_builtin(value) == expected;
}

static_assert(check_popcount<uint8_t>(0x00, 0));
static_assert(check_popcount<uint8_t>(0xFF, 8));
static_assert(check_popcount<uint8_t>(0xB5, 5));
static_assert(check_popcount<uint16_t>(0xAAAA, 8));
static_assert(check_popcount<uint32_t>(0x80000000U, 1));
static_assert(check_popcount<uint32_t>(UINT32_MAX, 32));
static_assert(check_popcount<uint64_t>(0x8000000000000000ULL, 1));
static_assert(check_popcount<uint64_t>(UINT64_MAX, 64));

// Detect the SWAR integer promotion bug.
static_assert(check_popcount<uint16_t>(0x0100, 1));
static_assert(check_popcount<uint16_t>(0xFF00, 8));
static_assert(check_popcount<uint16_t>(0x00FF, 8));
static_assert(check_popcount<uint16_t>(0xFFFF, 16));

// Detect accidental truncation of 64-bit inputs.
static_assert(check_popcount<uint64_t>(
    0xFFFFFFFF00000000ULL, 32));

static_assert(check_popcount<uint64_t>(
    0x8000000000000001ULL, 2));

// Alternating bit patterns.
static_assert(check_popcount<uint64_t>(
    0xAAAAAAAAAAAAAAAAULL, 32));

static_assert(check_popcount<uint64_t>(
    0x5555555555555555ULL, 32));