#include <stdint.h>
#include "memory.h"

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
    while (str1[i] != '\0' && str2[i] != '\0' && str1[i] == str2[i])
    {
        i++;
    }
    return ((unsigned char)str1[i] - (unsigned char)str2[i]);
}