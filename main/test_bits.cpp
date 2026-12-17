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

// Zero inputs.
static_assert(check_clz<uint8_t>(0, 8));
static_assert(check_clz<uint16_t>(0, 16));
static_assert(check_clz<uint32_t>(0, 32));
static_assert(check_clz<uint64_t>(0, 64));

static_assert(check_ctz<uint8_t>(0, 8));
static_assert(check_ctz<uint16_t>(0, 16));
static_assert(check_ctz<uint32_t>(0, 32));
static_assert(check_ctz<uint64_t>(0, 64));

// Boundary bits.
static_assert(check_clz<uint8_t>(0x01, 7));
static_assert(check_clz<uint8_t>(0x80, 0));

static_assert(check_ctz<uint8_t>(0x01, 0));
static_assert(check_ctz<uint8_t>(0x80, 7));

// Mixed patterns.
static_assert(check_clz<uint8_t>(0x28, 2));
static_assert(check_ctz<uint8_t>(0x28, 3));

static_assert(check_clz<uint16_t>(0x0028, 10));
static_assert(check_ctz<uint16_t>(0x0028, 3));

// 64-bit boundary cases.
static_assert(check_clz<uint64_t>(1ULL, 63));

static_assert(check_clz<uint64_t>(0x8000000000000000ULL, 0));

static_assert(check_ctz<uint64_t>(0x8000000000000000ULL, 63));

// All bits set.
static_assert(check_clz<uint64_t>(UINT64_MAX, 0));
static_assert(check_ctz<uint64_t>(UINT64_MAX, 0));

// Detect simultaneous shifting and position changes.
static_assert(check_clz<uint8_t>(0x20, 2));
static_assert(check_ctz<uint8_t>(0x04, 2));

static_assert(check_clz<uint8_t>(0x28, 2));
static_assert(check_ctz<uint8_t>(0x28, 3));

// Byte boundaries.
static_assert(check_clz<uint16_t>(0x0080, 8));
static_assert(check_clz<uint16_t>(0x0100, 7));

static_assert(check_ctz<uint16_t>(0x0080, 7));
static_assert(check_ctz<uint16_t>(0x0100, 8));

// 32-bit register boundaries.
static_assert(check_clz<uint64_t>(0x0000000080000000ULL, 32));

static_assert(check_clz<uint64_t>(0x0000000100000000ULL, 31));

static_assert(check_ctz<uint64_t>(0x0000000080000000ULL, 31));

static_assert(check_ctz<uint64_t>(0x0000000100000000ULL, 32));

// Multiple set bits.
static_assert(check_clz<uint32_t>(0x0000FF00U, 16));
static_assert(check_ctz<uint32_t>(0x0000FF00U, 8));

static_assert(clz_table[0] == 8);
static_assert(clz_table[1] == 7);
static_assert(clz_table[128] == 0);
static_assert(clz_table[255] == 0);

static_assert(ctz_table[0] == 8);
static_assert(ctz_table[1] == 0);
static_assert(ctz_table[128] == 7);
static_assert(ctz_table[255] == 0);

static_assert(validate_debruijn_constant(debruijn_constant), "De Bruijn constant produces duplicate indices");

static_assert(!validate_debruijn_constant(0U));
static_assert(!validate_debruijn_constant(1U));
static_assert(!validate_debruijn_constant(0xFFFFFFFFU));

static_assert(check_clz<uint8_t>(0x00, 8));
static_assert(check_clz<uint8_t>(0x01, 7));
static_assert(check_clz<uint8_t>(0x80, 0));
static_assert(check_clz<uint8_t>(0xFF, 0));
static_assert(check_clz<uint8_t>(0xAA, 0));
static_assert(check_clz<uint8_t>(0x55, 1));
static_assert(check_clz<uint8_t>(0x18, 3));
static_assert(check_clz<uint8_t>(0x81, 0));
static_assert(check_clz<uint8_t>(0x10, 3));

static_assert(check_ctz<uint8_t>(0x00, 8));
static_assert(check_ctz<uint8_t>(0x01, 0));
static_assert(check_ctz<uint8_t>(0x80, 7));
static_assert(check_ctz<uint8_t>(0xFF, 0));
static_assert(check_ctz<uint8_t>(0xAA, 1));
static_assert(check_ctz<uint8_t>(0x55, 0));
static_assert(check_ctz<uint8_t>(0x18, 3));
static_assert(check_ctz<uint8_t>(0x81, 0));
static_assert(check_ctz<uint8_t>(0x10, 4));

static_assert(check_clz<uint16_t>(0x0000, 16));
static_assert(check_clz<uint16_t>(0x0001, 15));
static_assert(check_clz<uint16_t>(0x8000, 0));
static_assert(check_clz<uint16_t>(0xFFFF, 0));
static_assert(check_clz<uint16_t>(0xAAAA, 0));
static_assert(check_clz<uint16_t>(0x5555, 1));
static_assert(check_clz<uint16_t>(0x1818, 3));
static_assert(check_clz<uint16_t>(0x8001, 0));
static_assert(check_clz<uint16_t>(0x1000, 3));

static_assert(check_ctz<uint16_t>(0x0000, 16));
static_assert(check_ctz<uint16_t>(0x0001, 0));
static_assert(check_ctz<uint16_t>(0x8000, 15));
static_assert(check_ctz<uint16_t>(0xFFFF, 0));
static_assert(check_ctz<uint16_t>(0xAAAA, 1));
static_assert(check_ctz<uint16_t>(0x5555, 0));
static_assert(check_ctz<uint16_t>(0x1818, 3));
static_assert(check_ctz<uint16_t>(0x8001, 0));
static_assert(check_ctz<uint16_t>(0x1000, 12));

static_assert(check_clz<uint32_t>(0x00000000U, 32));
static_assert(check_clz<uint32_t>(0x00000001U, 31));
static_assert(check_clz<uint32_t>(0x80000000U, 0));
static_assert(check_clz<uint32_t>(0xFFFFFFFFU, 0));
static_assert(check_clz<uint32_t>(0xAAAAAAAAU, 0));
static_assert(check_clz<uint32_t>(0x55555555U, 1));
static_assert(check_clz<uint32_t>(0x18181818U, 3));
static_assert(check_clz<uint32_t>(0x80000001U, 0));
static_assert(check_clz<uint32_t>(0x10000000U, 3));

static_assert(check_ctz<uint32_t>(0x00000000U, 32));
static_assert(check_ctz<uint32_t>(0x00000001U, 0));
static_assert(check_ctz<uint32_t>(0x80000000U, 31));
static_assert(check_ctz<uint32_t>(0xFFFFFFFFU, 0));
static_assert(check_ctz<uint32_t>(0xAAAAAAAAU, 1));
static_assert(check_ctz<uint32_t>(0x55555555U, 0));
static_assert(check_ctz<uint32_t>(0x18181818U, 3));
static_assert(check_ctz<uint32_t>(0x80000001U, 0));
static_assert(check_ctz<uint32_t>(0x10000000U, 28));

static_assert(check_clz<uint64_t>(0x0000000000000000ULL, 64));
static_assert(check_clz<uint64_t>(0x0000000000000001ULL, 63));
static_assert(check_clz<uint64_t>(0x8000000000000000ULL, 0));
static_assert(check_clz<uint64_t>(0xFFFFFFFFFFFFFFFFULL, 0));
static_assert(check_clz<uint64_t>(0xAAAAAAAAAAAAAAAAULL, 0));
static_assert(check_clz<uint64_t>(0x5555555555555555ULL, 1));
static_assert(check_clz<uint64_t>(0x1818181818181818ULL, 3));
static_assert(check_clz<uint64_t>(0x8000000000000001ULL, 0));
static_assert(check_clz<uint64_t>(0x1000000000000000ULL, 3));

static_assert(check_ctz<uint64_t>(0x0000000000000000ULL, 64));
static_assert(check_ctz<uint64_t>(0x0000000000000001ULL, 0));
static_assert(check_ctz<uint64_t>(0x8000000000000000ULL, 63));
static_assert(check_ctz<uint64_t>(0xFFFFFFFFFFFFFFFFULL, 0));
static_assert(check_ctz<uint64_t>(0xAAAAAAAAAAAAAAAAULL, 1));
static_assert(check_ctz<uint64_t>(0x5555555555555555ULL, 0));
static_assert(check_ctz<uint64_t>(0x1818181818181818ULL, 3));
static_assert(check_ctz<uint64_t>(0x8000000000000001ULL, 0));
static_assert(check_ctz<uint64_t>(0x1000000000000000ULL, 60));