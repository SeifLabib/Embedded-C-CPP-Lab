#include <stdint.h>
#include <string.h>

#include "memory.h"

const size_t ALIGNMENT = 4;
typedef uint32_t __attribute__((__may_alias__)) word_t;

void *lab_memset(void *dest, int value, size_t n)
{
    unsigned char *d = (unsigned char *)dest;

    for (size_t i = 0; i < n; i++)
    {
        d[i] = (unsigned char)value;
    }
    return dest;
}

void *lab_memcpy(void *dest, const void *src, size_t n)
{
    // Although in C, explicit casts from void * are optional, in C++ they are required.
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
    {
        d[i] = s[i];
    }

    return dest;
}

void *lab_memcpy_ptr(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    while (n--)
    {
        *d++ = *s++;
    }

    return dest;
}

void *lab_memcpy_word(void *dest, const void *src, size_t n)
// Check if the n < 4, if so, use the byte-wise copy method
// Else, check if the dest and src are aligned to 4 bytes, if not, compare their disalignment, if they are the same, copy the first few bytes to align them, then use word-wise copy method
// If their alignment is different, use the byte-wise copy method
// If they are aligned, use the word-wise copy method, then copy the remaining bytes if any
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    const uintptr_t mask = ALIGNMENT - 1;

    // Small buffers: avoid unnecessary setup.
    if (n < ALIGNMENT)
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Different relative alignment: byte fallback.
    if (((uintptr_t)d & mask) != ((uintptr_t)s & mask))
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Align both pointers.
    while (((uintptr_t)d & mask) != 0 && n > 0)
    {
        *d++ = *s++;
        n--;
    }

    word_t *d_word = (word_t *)d;
    const word_t *s_word = (const word_t *)s;

    // Copy complete words.
    while (n >= sizeof(word_t))
    {
        *d_word++ = *s_word++;
        n -= sizeof(word_t);
    }

    d = (unsigned char *)d_word;
    s = (const unsigned char *)s_word;

    // Copy remaining bytes.
    while (n > 0)
    {
        *d++ = *s++;
        n--;
    }

    return dest;
}

void *lab_memcpy_unrolled_byte(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    size_t i = 0;
    size_t unrolled_count = n / 4;
    // size_t remaining_count = n % 4;

    // Unrolled loop for copying 4 bytes at a time
    for (i = 0; i < unrolled_count * 4; i += 4)
    {
        d[i] = s[i];
        d[i + 1] = s[i + 1];
        d[i + 2] = s[i + 2];
        d[i + 3] = s[i + 3];
    }

    // Copy any remaining bytes
    for (i = unrolled_count * 4; i < n; i++)
    {
        d[i] = s[i];
    }

    return dest;
}

void *lab_memcpy_unrolled_word(
    void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    const size_t word_size = sizeof(word_t);
    const uintptr_t mask = word_size - 1;

    // Small copies or incompatible relative alignment.
    if (n < word_size ||
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Align both pointers.
    while (((uintptr_t)d & mask) != 0 && n > 0)
    {
        *d++ = *s++;
        n--;
    }

    word_t *dw = (word_t *)d;
    const word_t *sw = (const word_t *)s;

    // Copy four words per iteration.
    while (n >= 4 * word_size)
    {
        dw[0] = sw[0];
        dw[1] = sw[1];
        dw[2] = sw[2];
        dw[3] = sw[3];

        dw += 4;
        sw += 4;
        n -= 4 * word_size;
    }

    // Copy remaining words.
    while (n >= word_size)
    {
        *dw++ = *sw++;
        n -= word_size;
    }

    d = (unsigned char *)dw;
    s = (const unsigned char *)sw;

    // Copy remaining bytes.
    while (n > 0)
    {
        *d++ = *s++;
        n--;
    }

    return dest;
}

extern void lab_simd_copy_blocks(
    void *dest,
    const void *src,
    size_t blocks);

void *lab_memcpy_simd(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    const size_t alignment = 16;
    const uintptr_t mask = alignment - 1;

    // Small copies or incompatible relative alignment.
    if (n < alignment ||
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
    {
        return lab_memcpy_word(dest, src, n);
    }

    // Calculate and copy the alignment prefix.
    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;

    for (size_t i = 0; i < prefix; i++)
    {
        *d++ = *s++;
    }

    n -= prefix;

    // Calculate full blocks and remainder.
    size_t blocks = n / alignment;
    size_t remainder = n % alignment;

    if (blocks > 0)
    {
        lab_simd_copy_blocks(d, s, blocks);
    }

    // Copy remaining bytes only if necessary.
    if (remainder > 0)
    {
        size_t copied = n - remainder;

        lab_memcpy_word(
            d + copied,
            s + copied,
            remainder);
    }

    return dest;
}

extern void lab_simd_copy_blocks_unrolled(
    void *dest,
    const void *src,
    size_t blocks);

void *lab_memcpy_simd_unrolled(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    const size_t alignment = 16;
    const size_t block_size = 4 * alignment;
    const uintptr_t mask = alignment - 1;

    // Small copies or incompatible relative alignment.
    if (n < alignment ||
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
    {
        return lab_memcpy_word(dest, src, n);
    }

    // Calculate and copy the alignment prefix.
    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;

    for (size_t i = 0; i < prefix; i++)
    {
        *d++ = *s++;
    }

    n -= prefix;

    // Calculate full blocks and remainder.
    size_t blocks = n / block_size;
    size_t remainder = n % block_size;

    if (blocks > 0)
    {
        lab_simd_copy_blocks_unrolled(d, s, blocks);
    }

    // Copy remaining bytes only if necessary.
    if (remainder > 0)
    {
        size_t copied = n - remainder;

        lab_memcpy_word(
            d + copied,
            s + copied,
            remainder);
    }

    return dest;
}

void *lab_memcpy_hybrid(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    const size_t alignment = 16;
    const uintptr_t mask = alignment - 1;

    if (n < alignment ||
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
    {
        return memcpy(dest, src, n);
    }

    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;

    for (size_t i = 0; i < prefix; i++)
    {
        *d++ = *s++;
    }

    n -= prefix;

    size_t blocks = n / alignment;
    size_t remainder = n % alignment;

    if (blocks > 0)
    {
        lab_simd_copy_blocks(d, s, blocks);
    }

    if (remainder > 0)
    {
        size_t copied = n - remainder;

        memcpy(
            d + copied,
            s + copied,
            remainder);
    }

    return dest;
}

void *lab_memmove(void *dest, const void *src, size_t n)
{
    // Check if the source and destination overlap
    // I can directly compare the casted pointers to unsigned char (since I cannot compare the void pointers directly),
    // as they are the same type and can be compared directly.
    // BUT this will result in undefined behavior in the case that they sit in different buffers
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    if (d == s || n == 0)
    {
        return dest;
    }

    uintptr_t d_addr = (uintptr_t)d;
    uintptr_t s_addr = (uintptr_t)s;

    // d_addr - s_addr to avoid any potential overflow when adding n to s_addr.
    if (d_addr > s_addr && d_addr - s_addr < n)
    {
        // Overlapping regions: copy backwards
        for (size_t i = n; i > 0; i--)
        {
            d[i - 1] = s[i - 1];
        }
    }
    else
    {
        // Forward copying is safe
        for (size_t i = 0; i < n; i++)
        {
            d[i] = s[i];
        }
    }

    return dest;
}

int lab_memcmp(const void *ptr1, const void *ptr2, size_t n)
{
    const unsigned char *p1 = (const unsigned char *)ptr1;
    const unsigned char *p2 = (const unsigned char *)ptr2;

    for (size_t i = 0; i < n; i++)
    {
        if (p1[i] != p2[i])
        {
            return (p1[i] - p2[i]);
        }
    }
    return 0;
}

size_t lab_strlen(const char *str)
{
    size_t length = 0;
    while (str[length] != '\0')
    {
        length++;
    }
    return length;
}

char *lab_strcpy(char *dest, const char *src)
{
    size_t i = 0;
    while (src[i] != '\0')
    {
        dest[i] = src[i];
        i++;
    }
    dest[i] = '\0';
    return dest;
}

int lab_strcmp(const char *str1, const char *str2)
{
    size_t i = 0;
    // str2[i] != '\0' is redundant because if str1[i] != str2[i], the loop will exit anyway.
    while (str1[i] != '\0' && str1[i] == str2[i])
    {
        i++;
    }
    return ((unsigned char)str1[i] - (unsigned char)str2[i]);
}