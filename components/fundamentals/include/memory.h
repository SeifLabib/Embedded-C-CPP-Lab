#ifndef LAB_MEMORY_H
#define LAB_MEMORY_H

#include <stddef.h>

// extern "C" block to allow the C-defined functions to be used in C++ code
// This is necessary because C++ uses name mangling, necessary for function overloading, which can cause linkage issues when calling C functions from C++ code.

#ifdef __cplusplus
extern "C"
{
#endif

    void *lab_memset(void *dest, int value, size_t n);

    void *lab_memcpy(void *dest, const void *src, size_t n);

    void *lab_memmove(void *dest, const void *src, size_t n);

    int lab_memcmp(const void *ptr1, const void *ptr2, size_t n);

    size_t lab_strlen(const char *str);

    char *lab_strcpy(char *dest, const char *src);

    int lab_strcmp(const char *str1, const char *str2);

#ifdef __cplusplus
}
#endif

#endif