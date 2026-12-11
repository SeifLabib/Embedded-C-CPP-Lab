#ifndef LAB_BIT_MANIPULATION_HPP
#define LAB_BIT_MANIPULATION_HPP

#include <cstdint>
#include <limits>
#include <type_traits>
#include <array>
#include <cstddef>

namespace lab::bits
{
    template <typename T>
    inline constexpr bool is_valid_bit_type_v =
    std::is_integral_v<T> &&
    std::is_unsigned_v<T> &&
    !std::is_same_v<T, bool>;


    template <typename T>
    constexpr T set_bit(T value, unsigned int position)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        if (position >= std::numeric_limits<T>::digits)
        {
            return value; // No change if position is out of bounds
        }
        return value | (static_cast<T>(1) << position);
    }

    template <typename T>
    constexpr T clear_bit(T value, unsigned int position)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        if (position >= std::numeric_limits<T>::digits)
        {
            return value; // No change if position is out of bounds
        }
        return value & ~(static_cast<T>(1) << position);
    }

    template <typename T>
    constexpr T toggle_bit(T value, unsigned int position)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        if (position >= std::numeric_limits<T>::digits)
        {
            return value; // No change if position is out of bounds
        }
        return value ^ (static_cast<T>(1) << position);
    }

    template <typename T>
    constexpr bool test_bit(T value, unsigned int position)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        if (position >= std::numeric_limits<T>::digits)
        {
            return false; // Return false if position is out of bounds
        }
        return (value & (static_cast<T>(1) << position)) != 0;
    }

    template <typename T>
    constexpr T low_mask(unsigned int count)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        if (count >= std::numeric_limits<T>::digits)
        {
            return std::numeric_limits<T>::max();
        }
        return (static_cast<T>(1) << count) - 1;
    }

    template <typename T>
    constexpr unsigned int popcount_naive(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        unsigned int count = 0;
        for (unsigned int i = 0; i < std::numeric_limits<T>::digits; i++)
        {
            count += test_bit(value, i);
        }
        return count;
    }

    template <typename T>
    constexpr unsigned int popcount_shift(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        unsigned int count = 0;
        while (value)
        {
            count += value & 1;
            value >>= 1;
        }
        return count;
    }

    template <typename T>
    constexpr unsigned int popcount_kernighan(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        unsigned int count = 0;
        while (value)
        {
            value &= (value - 1); // Clear the least significant bit set
            count++;
        }
        return count;
    }

    constexpr std::array<uint8_t, 256> generate_popcount_table()
    {
        std::array<uint8_t, 256> table{};
        table[0] = 0;
        for (std::size_t i = 1; i < table.size(); ++i)
        {
            table[i] = static_cast<uint8_t>(table[i >> 1] + (i & 1));
        }
        return table;
    }

    inline constexpr auto popcount_table = generate_popcount_table();

    template <typename T>
    constexpr unsigned int popcount_lut(T value)
    {   
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        unsigned int count = 0;
        for (std::size_t i = 0; i < sizeof(T); ++i)
        {
            count += popcount_table[(value >> (i * 8)) & 0xFF];
        }
        return count;
    }

    template <typename T>
    constexpr unsigned int popcount_swar(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");
        constexpr unsigned int bits = std::numeric_limits<T>::digits;
        constexpr unsigned int horiz_mult_shift = bits - 8;

        constexpr T m1 = std::numeric_limits<T>::max() / 3; // 0x55555555...
        constexpr T m2 = std::numeric_limits<T>::max() / 5; // 0x33333333...
        constexpr T m3 = std::numeric_limits<T>::max() / 17; // 0x0F0F0F0F...

        value -= (value >> 1) & m1;
        value = (value & m2) + ((value >> 2) & m2);
        value = (value + (value >> 4)) & m3;
        
        if constexpr (bits == 8)
        {
            return static_cast<unsigned int>(value);
        }else
        {
            // Horizontal multiplier
            constexpr T m4 = std::numeric_limits<T>::max() / 255; // 0x01010101...
            // Sum byte counts and truncate to the original width
            value = static_cast<T>(value * m4);
            return static_cast<unsigned int>(value >> horiz_mult_shift);
        }
    }

    constexpr unsigned int popcount_swar_split(uint64_t value)
    {
        const uint32_t low =
            static_cast<uint32_t>(value);

        const uint32_t high =
            static_cast<uint32_t>(value >> 32);

        return popcount_swar(low) +
            popcount_swar(high);
    }

    template <typename T>
    constexpr unsigned int popcount_builtin(T value)
    {
        static_assert(is_valid_bit_type_v<T>,
                    "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits =
            std::numeric_limits<T>::digits;

        if constexpr (bits <= std::numeric_limits<unsigned int>::digits)
        {
            return __builtin_popcount(
                static_cast<unsigned int>(value));
        }
        else if constexpr (bits <= std::numeric_limits<unsigned long>::digits)
        {
            return __builtin_popcountl(
                static_cast<unsigned long>(value));
        }
        else
        {
            static_assert(
                bits <= std::numeric_limits<unsigned long long>::digits,
                "Unsupported integer width");

            return __builtin_popcountll(
                static_cast<unsigned long long>(value));
        }
    }
}

#endif