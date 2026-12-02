#include <cstdio>
#include <cstring>

#include "memory.h"
#include "test_memory.h"

static unsigned int passed = 0;
static unsigned int failed = 0;

// Define a macro that checks every single function's implementation
// The macro is better than assert() because it allows us to continue testing even if one test fails
// and it also provides a more detailed output of which test failed and on which line
#define CHECK(condition)                       \
    do                                         \
    {                                          \
        if (condition)                         \
        {                                      \
            ++passed;                          \
            printf("[PASS] %s\n", #condition); \
        }                                      \
        else                                   \
        {                                      \
            ++failed;                          \
            printf("[FAIL] %s (line %d)\n",    \
                   #condition, __LINE__);      \
        }                                      \
    } while (0)

static void test_memset()
{
    printf("\n--- Testing memset ---\n");

    unsigned char actual[16] = {};
    unsigned char expected[16] = {};

    void *result = lab_memset(actual, 0xAB, sizeof(actual));
    std::memset(expected, 0xAB, sizeof(expected));

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
    CHECK(result == actual);

    // Partial memory modification
    lab_memset(actual + 4, 0xFF, 4);
    std::memset(expected + 4, 0xFF, 4);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Zero-length operation
    lab_memset(actual, 0, 0);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Conversion from int to unsigned char
    lab_memset(actual, 0x1AB, sizeof(actual));
    std::memset(expected, 0x1AB, sizeof(expected));

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
}

static void test_memcpy()
{
    printf("\n--- Testing memcpy ---\n");

    const unsigned char source[8] = {
        0, 1, 2, 3, 128, 255, 6, 7};

    unsigned char actual[8] = {};
    unsigned char expected[8] = {};

    void *result = lab_memcpy(actual, source, sizeof(source));
    std::memcpy(expected, source, sizeof(source));

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
    CHECK(result == actual);

    // Partial copy with offsets
    lab_memcpy(actual + 1, source + 3, 4);
    std::memcpy(expected + 1, source + 3, 4);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Zero-length copy
    lab_memcpy(actual, source, 0);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
}

static void test_memmove()
{
    printf("\n--- Testing memmove ---\n");

    char actual[] = "ABCDEFGH";
    char expected[] = "ABCDEFGH";

    // Destination is after the source
    void *result = lab_memmove(actual + 2, actual, 5);
    std::memmove(expected + 2, expected, 5);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
    CHECK(result == actual + 2);

    // Destination is before the source
    lab_memmove(actual, actual + 2, 5);
    std::memmove(expected, expected + 2, 5);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Source and destination are identical
    lab_memmove(actual, actual, sizeof(actual));

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Zero-length operation
    lab_memmove(actual + 1, actual, 0);

    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
}

static void test_memcmp()
{
    printf("\n--- Testing memcmp ---\n");

    const unsigned char a[] = {1, 2, 3, 4};
    const unsigned char b[] = {1, 2, 3, 4};
    const unsigned char c[] = {1, 2, 5, 4};
    const unsigned char d[] = {1, 2, 255, 4};

    CHECK(lab_memcmp(a, b, 4) == 0);
    CHECK(lab_memcmp(a, c, 4) < 0);
    CHECK(lab_memcmp(c, a, 4) > 0);

    // Compare only the first two bytes
    CHECK(lab_memcmp(a, c, 2) == 0);

    // Zero-length comparison
    CHECK(lab_memcmp(a, c, 0) == 0);

    // Unsigned byte comparison
    CHECK(lab_memcmp(a, d, 4) < 0);
    CHECK(lab_memcmp(d, a, 4) > 0);
}

static void test_strlen()
{
    printf("\n--- Testing strlen ---\n");

    CHECK(lab_strlen("") == 0);
    CHECK(lab_strlen("A") == 1);
    CHECK(lab_strlen("Hello") == 5);
    CHECK(lab_strlen("Hello World") == 11);

    // Embedded null character
    CHECK(lab_strlen("ABC\0DEF") == 3);

    const char *str = "Embedded C/C++ Lab";

    CHECK(lab_strlen(str) == std::strlen(str));
}

static void test_strcpy()
{
    printf("\n--- Testing strcpy ---\n");

    char actual[32];
    char expected[32];

    std::memset(actual, 'X', sizeof(actual));
    std::memset(expected, 'X', sizeof(expected));

    char *result = lab_strcpy(actual, "Hello");
    std::strcpy(expected, "Hello");

    CHECK(std::strcmp(actual, expected) == 0);
    CHECK(result == actual);
    CHECK(actual[5] == '\0');

    // Ensure surrounding memory was not modified
    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);

    // Empty string
    lab_strcpy(actual, "");
    std::strcpy(expected, "");

    CHECK(actual[0] == '\0');
    CHECK(std::memcmp(actual, expected, sizeof(actual)) == 0);
}

static void test_strcmp()
{
    printf("\n--- Testing strcmp ---\n");

    CHECK(lab_strcmp("ABC", "ABC") == 0);
    CHECK(lab_strcmp("ABC", "ABD") < 0);
    CHECK(lab_strcmp("ABD", "ABC") > 0);

    // Strings of different lengths
    CHECK(lab_strcmp("ABC", "ABCD") < 0);
    CHECK(lab_strcmp("ABCD", "ABC") > 0);

    // Empty strings
    CHECK(lab_strcmp("", "") == 0);
    CHECK(lab_strcmp("", "A") < 0);
    CHECK(lab_strcmp("A", "") > 0);

    // Case sensitivity
    CHECK(lab_strcmp("A", "a") < 0);

    // Unsigned character comparison
    CHECK(lab_strcmp("\xFF", "\x01") > 0);
}

void run_memory_tests()
{
    passed = 0;
    failed = 0;

    printf("\n==============================\n");
    printf("     MEMORY UNIT TESTS\n");
    printf("==============================\n");

    test_memset();
    test_memcpy();
    test_memmove();
    test_memcmp();
    test_strlen();
    test_strcpy();
    test_strcmp();

    printf("\n==============================\n");
    printf("Total tests: %u\n", passed + failed);
    printf("Passed:      %u\n", passed);
    printf("Failed:      %u\n", failed);
    printf("==============================\n");
}
