#ifndef LAB_MEMORY_H
#define LAB_MEMORY_H

#include <stddef.h>

// extern "C" block to allow the C-defined functions to be used in C++ code
// This is necessary because C++ uses name mangling, necessary for function overloading, which can cause linkage issues when calling C functions from C++ code.

#ifdef __cplusplus
extern "C"
{
#endif

    /**
     * @brief Sets the first n bytes of the memory area pointed to by dest to the specified value. Manual implementation of memset.
     * @param dest Pointer to the memory area to be set.
     * @param value Value to be set. The value is passed as an int, but the function fills the memory area with the unsigned char conversion of this value.
     * @param n Number of bytes to be set.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memset(void *dest, int value, size_t n);

    /**
     * @brief Copies n bytes from the memory area pointed to by src to the memory area pointed to by dest. Manual implementation of memcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be copied.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memcpy(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes from the memory area pointed to by src to the memory area pointed to by dest using pointer arithmetic. Manual implementation of memcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be copied.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memcpy_ptr(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes from the memory area pointed to by src to the memory area pointed to by dest using word-level copying. Manual implementation of memcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be copied.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memcpy_word(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes from the memory area pointed to by src to the memory area pointed to by dest using loop unrolling, byte-by-byte. Manual implementation of memcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be copied.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memcpy_unrolled_byte(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes from the memory area pointed to by src to the memory area pointed to by dest using loop unrolling, word-by-word. Manual implementation of memcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be copied.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memcpy_unrolled_word(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes using ESP32-P4 128-bit PIE SIMD instructions.
     *
     * Copies complete 16-byte blocks using SIMD instructions, with
     * scalar copying for alignment prefixes and remaining bytes.
     *
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to copy.
     * @return The original destination pointer.
     *
     * @pre Source and destination memory regions must not overlap.
     * @pre Memory accessed by SIMD instructions must be PIE-compatible.
     *
     * @note Best performance is achieved when both addresses are
     *       16-byte aligned and n is a multiple of 16.
     * @note Equally misaligned addresses are aligned before SIMD copying.
     *       Incompatible relative alignments use a scalar fallback.
     *
     * @warning Memory-region compatibility is not checked at runtime.
     * @warning Intended for use in normal task context, not ISRs.
     */
    void *lab_memcpy_simd(void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes using four-register unrolled PIE SIMD.
     *
     * Transfers 64 bytes per main loop iteration using four
     * 128-bit vector registers, reducing loop-control overhead.
     *
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to copy.
     * @return The original destination pointer.
     *
     * @pre Source and destination memory regions must not overlap.
     * @pre Memory accessed by SIMD instructions must be PIE-compatible.
     *
     * @note Best performance is expected for large, 16-byte-aligned
     *       buffers whose lengths are multiples of 64 bytes.
     * @note Alignment prefixes and remaining bytes are handled
     *       separately.
     *
     * @warning Memory-region compatibility is not checked at runtime.
     * @warning Intended for use in normal task context, not ISRs.
     */
    void *lab_memcpy_simd_unrolled(
        void *dest, const void *src, size_t n);

    /**
     * @brief Copies n bytes using an alignment-aware hybrid strategy.
     *
     * Combines ESP32-P4 PIE SIMD instructions with the standard
     * library memcpy implementation.
     *
     * Uses standard memcpy when n is smaller than 16 bytes or
     * when the addresses have incompatible relative alignment.
     * Otherwise, aligns both pointers and copies complete
     * 16-byte blocks using SIMD.
     *
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to copy.
     * @return The original destination pointer.
     *
     * @pre Source and destination memory regions must not overlap.
     * @pre Memory accessed by SIMD instructions must be PIE-compatible.
     *
     * @note Uses the single-register SIMD kernel.
     * @note The 16-byte threshold determines SIMD eligibility,
     *       not necessarily the optimal performance crossover.
     * @note Might be a good idea to replace the single-register SIMD kernel with the unrolled version for larger buffers.
     *
     * @warning Memory-region compatibility is not checked at runtime.
     * @warning Intended for use in normal task context, not ISRs.
     */
    void *lab_memcpy_hybrid(void *dest, const void *src, size_t n);

    /**
     * @brief Moves n bytes from the memory area pointed to by src to the memory area pointed to by dest. Manual implementation of memmove.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source memory area.
     * @param n Number of bytes to be moved.
     * @return A pointer to the memory area pointed to by dest.
     */
    void *lab_memmove(void *dest, const void *src, size_t n);

    /**
     * @brief Compares the first n bytes of the memory areas pointed to by ptr1 and ptr2. Manual implementation of memcmp.
     * @param ptr1 Pointer to the first memory area.
     * @param ptr2 Pointer to the second memory area.
     * @return An integer less than, equal to, or greater than zero if the first n bytes of ptr1 is found, respectively, to be less than, to match, or be greater than the first n bytes of ptr2.
     */
    int lab_memcmp(const void *ptr1, const void *ptr2, size_t n);

    /**
     * @brief Computes the length of the string str up to but not including the terminating null character. Manual implementation of strlen.
     * @param str Pointer to the null-terminated string.
     * @return The number of characters (bytes) in the string pointed to by str, excluding the terminating null character.
     */
    size_t lab_strlen(const char *str);

    /**
     * @brief Copies the string pointed to by src (including the terminating null character) to the memory area pointed to by dest. Manual implementation of strcpy.
     * @param dest Pointer to the destination memory area.
     * @param src Pointer to the source string.
     * @return A pointer to the destination string.
     */
    char *lab_strcpy(char *dest, const char *src);

    /**
     * @brief Compares the string pointed to by str1 with the string pointed to by str2. Manual implementation of strcmp.
     * @param str1 Pointer to the first string.
     * @param str2 Pointer to the second string.
     * @return An integer less than, equal to, or greater than zero if str1 is found, respectively, to be less than, to match, or be greater than str2.
     */
    int lab_strcmp(const char *str1, const char *str2);

#ifdef __cplusplus
}
#endif

#endif