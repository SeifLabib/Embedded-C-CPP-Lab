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
        }
        else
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
        const uint32_t low = static_cast<uint32_t>(value);

        const uint32_t high = static_cast<uint32_t>(value >> 32);

        return popcount_swar(low) + popcount_swar(high);
    }

    template <typename T>
    constexpr unsigned int popcount_builtin(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if constexpr (bits <= std::numeric_limits<unsigned int>::digits)
        {
            return __builtin_popcount(static_cast<unsigned int>(value));
        }
        else if constexpr (bits <= std::numeric_limits<unsigned long>::digits)
        {
            return __builtin_popcountl(static_cast<unsigned long>(value));
        }
        else
        {
            static_assert(bits <= std::numeric_limits<unsigned long long>::digits, "Unsupported integer width");

            return __builtin_popcountll(static_cast<unsigned long long>(value));
        }
    }


    template <typename T>
    constexpr unsigned int clz_naive(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        if (value == 0)
        {
            return std::numeric_limits<T>::digits;
        }

        unsigned int count = 0;

        for (unsigned int i = std::numeric_limits<T>::digits; i > 0; --i)
        {
            if (test_bit(value, i - 1))
            {
                break;
            }
            count++;
        }

        return count;
    }

    template <typename T>
    constexpr unsigned int ctz_naive(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        if (value == 0)
        {
            return std::numeric_limits<T>::digits;
        }

        unsigned int count = 0;

        for (unsigned int i = 0; i < std::numeric_limits<T>::digits; ++i)
        {
            if (test_bit(value, i))
            {
                break;
            }
            count++;
        }

        return count;
    }

    template <typename T>
    constexpr unsigned int clz_shift(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if (value == 0)
        {
            return std::numeric_limits<T>::digits;
        }

        unsigned int count = 0;
        constexpr T msb_mask = static_cast<T>(T{1} << (bits - 1));

        while ((value & msb_mask) == 0)
        {
            value = static_cast<T>(value << 1);
            ++count;
        }

        return count;
    }

    template <typename T>
    constexpr unsigned int ctz_shift(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        if (value == 0)
        {
            return std::numeric_limits<T>::digits;
        }

        unsigned int count = 0;

        while ((value & T{1}) == 0)
        {
            value = static_cast<T>(value >> 1);
            ++count;
        }

        return count;
    }

    template <typename T>
    constexpr unsigned int clz_binary(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if (value == 0)
        {
            return bits;
        }

        unsigned int step = bits / 2;
        unsigned int count = 0;

        T shifted;

        while (step > 0)
        {
            shifted = static_cast<T>(value >> step);

            if (shifted != 0)
            {
                value = shifted;
            }
            else
            {
                count += step;
            }
            step /= 2;
        }

        return count;
    }

    template <typename T>
    constexpr unsigned int ctz_binary(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if (value == 0)
        {
            return bits;
        }

        unsigned int step = bits / 2;
        unsigned int count = 0;

        while (step > 0)
        {
            T shifted = static_cast<T>(value << step);

            if (shifted != 0)
            {
                value = shifted;
            }
            else
            {
                count += step;
            }
            step /= 2;
        }

        return count;
    }

    constexpr std::array<uint8_t, 256> generate_clz_table()
    {
        std::array<uint8_t, 256> table{};
        table[0] = 8; // For 0, all bits are leading zeros

        for (std::size_t i = 1; i < table.size(); ++i)
        {
            table[i] = static_cast<uint8_t>(table[i >> 1] - 1);
        }

        return table;
    }

    constexpr std::array<uint8_t, 256> generate_ctz_table()
    {
        std::array<uint8_t, 256> table{};
        table[0] = 8;

        for (std::size_t i = 1; i < table.size(); ++i)
        {
            if (i & 1)
            {
                table[i] = 0;
            }
            else
            {
                table[i] = static_cast<uint8_t>(table[i >> 1] + 1);
            }
        }

        return table;
    }

    inline constexpr auto clz_table = generate_clz_table();

    inline constexpr auto ctz_table = generate_ctz_table();

    template <typename T>
    constexpr unsigned int clz_lut(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        for (std::size_t i = 0; i < sizeof(T); ++i)
        {
            const uint8_t byte = static_cast<uint8_t>(value >> ((sizeof(T) - 1 - i) * 8));

            if (byte != 0)
            {
                return static_cast<unsigned int>(i * 8 + clz_table[byte]);
            }
        }

        return static_cast<unsigned int>(sizeof(T) * 8);
    }

    template <typename T>
    constexpr unsigned int ctz_lut(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        for (std::size_t i = 0; i < sizeof(T); ++i)
        {
            const uint8_t byte = static_cast<uint8_t>(value >> (i * 8));
            if (byte != 0)
            {
                return static_cast<unsigned int>(i * 8 + ctz_table[byte]);
            }
        }

        return static_cast<unsigned int>(sizeof(T) * 8);
    }

    template <typename T>
    constexpr unsigned int clz_builtin(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if (value == 0)
        {
            return bits;
        }

        if constexpr (bits <= std::numeric_limits<unsigned int>::digits)
        {
            constexpr unsigned int builtin_bits = std::numeric_limits<unsigned int>::digits;

            return __builtin_clz(static_cast<unsigned int>(value)) - (builtin_bits - bits);
        }
        else if constexpr (bits <= std::numeric_limits<unsigned long>::digits)
        {
            constexpr unsigned int builtin_bits = std::numeric_limits<unsigned long>::digits;

            return __builtin_clzl(static_cast<unsigned long>(value)) - (builtin_bits - bits);
        }
        else
        {
            static_assert(bits <= std::numeric_limits<unsigned long long>::digits,
                          "Unsupported integer width");

            constexpr unsigned int builtin_bits = std::numeric_limits<unsigned long long>::digits;

            return __builtin_clzll(static_cast<unsigned long long>(value)) - (builtin_bits - bits);
        }
    }

    template <typename T>
    constexpr unsigned int ctz_builtin(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        if (value == 0)
        {
            return bits;
        }

        if constexpr (bits <= std::numeric_limits<unsigned int>::digits)
        {
            return __builtin_ctz(static_cast<unsigned int>(value));
        }
        else if constexpr (bits <= std::numeric_limits<unsigned long>::digits)
        {
            return __builtin_ctzl(static_cast<unsigned long>(value));
        }
        else
        {
            static_assert(bits <= std::numeric_limits<unsigned long long>::digits,
                          "Unsupported integer width");

            return __builtin_ctzll(static_cast<unsigned long long>(value));
        }
    }

    template <typename T>
    constexpr unsigned int ctz_popcount(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        if (value == 0)
        {
            return std::numeric_limits<T>::digits;
        }

        const T isolated = value & static_cast<T>(T{0} - value); // Isolate the least significant set bit

        return popcount_swar<T>(isolated - 1); // Count the number of bits below the isolated bit
    }

    template <typename T>
    constexpr unsigned int clz_popcount(T value)
    {
        static_assert(is_valid_bit_type_v<T>, "T must be an unsigned integral type excluding bool");

        constexpr unsigned int bits = std::numeric_limits<T>::digits;

        for (unsigned int shift = 1; shift < bits; shift *= 2)
        {
            value |= static_cast<T>(value >> shift);
        }

        return bits - popcount_swar(value);
    }

    inline constexpr uint32_t debruijn_constant = 0x077CB531U;

    constexpr std::array<uint8_t, 32> generate_debruijn_table()
    {
        std::array<uint8_t, 32> table{};

        for (uint8_t i = 0; i < 32; ++i)
        {
            table[((static_cast<uint32_t>(1) << i) * debruijn_constant) >> 27] = i;
        }

        return table;
    }

    inline constexpr auto debruijn_table = generate_debruijn_table();

    constexpr unsigned int ctz_debruijn(uint32_t value)
    {
        if (value == 0)
        {
            return 32;
        }

        return debruijn_table[(value & -value) * debruijn_constant >> 27];
    }

    constexpr unsigned int clz_debruijn(uint32_t value)
    {
        if (value == 0)
        {
            return 32;
        }

        // Propagate the highest set bit to all lower bits
        value |= value >> 1;
        value |= value >> 2;
        value |= value >> 4;
        value |= value >> 8;
        value |= value >> 16;

        // Isolate the most significant set bit
        value ^= value >> 1;

        // Convert the bit position into a leading-zero count.
        return 31 - debruijn_table[(value * debruijn_constant) >> 27];
    }

    constexpr bool validate_debruijn_constant(uint32_t constant)
    {
        // std::array<bool, 32> seen{};
        uint32_t seen = 0; // Use a bitmask to track seen indices

        for (uint8_t i = 0; i < 32; ++i)
        {
            uint32_t index = ((static_cast<uint32_t>(1) << i) * constant) >> 27;

            if (test_bit(seen, index))
            {
                return false; // Duplicate or out-of-bounds index
            }

            set_bit(seen, index); // Mark this index as seen
        }
        return true;
    }
}
#endif