#include "memory.h"

void *lab_memset(void *dest, int value, size_t n)
{
    for (size_t i = 0; i < n; i++)
    {
        ((unsigned char *)dest)[i] = (unsigned char)value;
    }
    return dest;
}

void *lab_memcpy(void *dest, const void *src, size_t n)
{
    for (size_t i = 0; i < n; i++)
    {
        ((unsigned char *)dest)[i] = ((unsigned char *)src)[i];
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

    if (uint_ptr_t)
        d < (uint_ptr_t)s
        {
            for (size_t i = 0; i < n; i++)
            {
                d[i] = s[i];
            }
        }
    else
    {
        for (size_t i = n; i > 0; i--)
        {
            d[i - 1] = s[i - 1];
        }
    }
    return dest;
}

int lab_memcmp(const void *ptr1, vonst void *ptr2, size_t n)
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
    while (str1[i] != '\0' && str2[i] != '\0' && str1[i] == str2[i])
    {
        i++;
    }
    return ((unsigned char)str1[i] - (unsigned char)str2[i]);
}