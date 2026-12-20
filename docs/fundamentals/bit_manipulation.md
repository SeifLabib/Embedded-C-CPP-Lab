# Bit manipulation in C++

**Embedded C/C++ Lab · Exercise 02 · ESP32-P4**

A register holds the value `0x28`, or `00101000` in eight bits. If each set bit represents a pending event, three small functions answer three different questions.

| Question | Operation | Answer |
| --- | --- | --- |
| How many events are pending? | Population count | 2 |
| Which is the lowest numbered event? | Count trailing zeros (CTZ) | Bit 3 |
| Which is the highest numbered event? | Count leading zeros (CLZ) | Bit 5, since `7 - 2 = 5` |

The empty mask matters too. For an eight-bit zero, both zero counts return 8. The caller checks for an empty mask before converting a count to a bit index.

The implementations live in [bit_manipulation.hpp](../../components/fundamentals/include/bit_manipulation.hpp) under `lab::bits`. This guide covers their behavior, the C++ details that affect correctness and how the exercises build on one another. The [benchmark reports](#benchmark-reports) cover performance on the board.

## Roadmap

The basic bit operations support all ten parts. The first two parts count bits. Parts 3 and 4 rearrange them. Parts 5–9 use those operations to represent data and manage addresses. The final exercise combines them in a bitmap allocator.

| Part | Topic | Main idea | Status |
| ---: | --- | --- | --- |
| 1 | [Population count](#part-1-population-count) | Kernighan's algorithm, byte lookup and parallel arithmetic | Implemented and benchmarked |
| 2 | [Leading and trailing zeros](#part-2-leading-and-trailing-zeros) | Bit positions, compiler builtins and De Bruijn indexing | Implemented and benchmarked |
| 3 | [Bit reversal](#part-3-bit-reversal) | Mirror bit positions with masks and shifts, compare with byte swapping | Next |
| 4 | Circular rotation | Wrap bits across a word boundary and compare constant and variable rotation counts | Planned |
| 5 | Bit-field extraction and insertion | Read or replace a register field while preserving neighboring bits | Planned |
| 6 | Sign extension | Interpret a narrow two's-complement field at a wider signed width | Planned |
| 7 | Bit packing and unpacking | Serialize several fields and recover their original values | Planned |
| 8 | Saturating arithmetic | Clamp fixed-point results at the representable limits | Planned |
| 9 | Power-of-two alignment | Round sizes and addresses safely, including near the integer limit | Planned |
| 10 | Bitmap allocator | Track fixed-size blocks, find a free bit and handle a full pool | Planned |

Reversal comes first among the transformations because it reuses the masks from population count and exchanges the roles of CLZ and CTZ. Rotation then introduces a different question. What should happen when the requested distance is zero, negative or larger than the word?

The later exercises follow two practical examples. A packed sensor sample needs field extraction and sign extension before arithmetic. A bitmap allocator needs aligned storage and a way to find a free slot. With one bit per occupied slot, population count gives the number in use and CTZ can locate the lowest free bit in a mask of available slots.

## Library conventions

The bit operations use `uint8_t`, `uint16_t`, `uint32_t` and `uint64_t`. Bit 0 is the least significant bit. The shared `is_valid_bit_type_v<T>` check rejects signed types, nonintegral types and `bool`. The documented widths define the test matrix.

- `std::numeric_limits<T>::digits` gives the word width. The lookup tables assume eight-bit bytes.
- The functions return a result by value. The caller's original word stays unchanged.
- `constexpr` lets the same functions run in a constant expression or on a value read at runtime.
- The builtin variants use GCC extensions. The reference checks for CLZ and CTZ use C++20 `<bit>`.

The examples below use this setup.

```cpp
#include <cstdint>
#include "bit_manipulation.hpp"

using namespace lab::bits;
```

### Basic bit operations

| Function | Result | Boundary behavior |
| --- | --- | --- |
| `set_bit<T>(x, i)` | Set bit `i` | Returns `x` if `i` is outside the word |
| `clear_bit<T>(x, i)` | Clear bit `i` | Returns `x` if `i` is outside the word |
| `toggle_bit<T>(x, i)` | Invert bit `i` | Returns `x` if `i` is outside the word |
| `test_bit<T>(x, i)` | Check whether bit `i` is set | Returns `false` if `i` is outside the word |
| `low_mask<T>(n)` | Set the lowest `n` bits | Zero gives zero. Counts at or above the width give all ones |

```cpp
constexpr uint8_t value = 0xA5;
static_assert(set_bit(value, 1) == 0xA7);
static_assert(clear_bit(value, 7) == 0x25);
static_assert(toggle_bit(value, 0) == 0xA4);
static_assert(test_bit(value, 5));
static_assert(!test_bit(value, 8));
static_assert(low_mask<uint8_t>(4) == 0x0F);
static_assert(low_mask<uint8_t>(8) == 0xFF);
```

An unchanged result can mean the selected bit already had the requested value or the position was invalid. A caller that needs to distinguish those cases has to check the position separately.

## Part 1. Population count

Population count, also called Hamming weight, counts the ones in a word. For a word of width `W`, the result is an `unsigned int` from 0 through `W`.

| Function | How it counts |
| --- | --- |
| `popcount_naive<T>` | Tests all `W` positions |
| `popcount_shift<T>` | Counts the low bit and shifts right until the word becomes zero |
| `popcount_kernighan<T>` | Clears the lowest set bit on each pass with `x & (x - 1)` |
| `popcount_lut<T>` | Adds counts from a 256-entry byte lookup table |
| `popcount_swar<T>` | Counts small groups of bits in parallel within one integer |
| `popcount_builtin<T>` | Selects a GCC population-count builtin at compile time |
| `popcount_swar_split` | Counts the two 32-bit halves of a `uint64_t` independently and adds the results |

```cpp
static_assert(popcount_naive<uint8_t>(0xB5) == 5);
static_assert(popcount_swar<uint32_t>(0xFFFFFFFFU) == 32);
static_assert(popcount_swar_split(uint64_t{0x8000000000000001ULL}) == 2);
```

The two 8-bit words `00000001` and `10000000` both have a population count of one. Kernighan's loop runs once for each. The shift loop runs once for the first word and eight times for the second. This is why the benchmark varies both the number of set bits and their positions.

SWAR means **SIMD within a register**. Masks keep neighboring groups of bits separate while ordinary integer instructions process them in parallel. The split variant explores how much a 64-bit calculation costs on the ESP32-P4's 32-bit core.

## Part 2. Leading and trailing zeros

CLZ scans from the most significant end of the word. CTZ scans from the least significant end. Both functions return an `unsigned int` between 0 and `W`, with `W` reserved for the all-zero word.

| Input | Width | Popcount | CLZ | CTZ |
| --- | ---: | ---: | ---: | ---: |
| `0x28` | 8 | 2 | 2 | 3 |
| `0x0028` | 16 | 2 | 10 | 3 |
| `0x00000028` | 32 | 2 | 26 | 3 |
| `0x00000000` | 32 | 0 | 32 | 32 |

Widening a nonzero unsigned value adds zeros on the left. Its leading-zero count increases by the number of added bits. Its trailing-zero count and population count stay the same.

### Implementations

The two directions use the same suffixes. For example, the shift variants are `clz_shift<T>` and `ctz_shift<T>`.

| Suffix | CLZ | CTZ |
| --- | --- | --- |
| `naive` | Test positions from high to low | Test positions from low to high |
| `shift` | Shift left until the top bit is set | Shift right until the low bit is set |
| `binary` | Narrow the search to the half containing the highest one | Narrow the search to the half containing the lowest one |
| `lut` | Skip zero bytes from the high end, then look up the first nonzero byte | Do the same from the low end with a separate table |
| `builtin` | Adjust the GCC result for any extra leading bits in the argument type | Use the GCC result directly for nonzero inputs |
| `popcount` | Fill every position below the highest one, then subtract the population count from `W` | Isolate the lowest one and count the ones in the mask below it |
| `debruijn` | Isolate the highest one, look up its position and subtract it from 31 | Isolate the lowest one and look up its position |

The first six pairs support all four widths. The De Bruijn pair takes `uint32_t` and shares a 32-byte table. Multiplication by `0x077CB531U` followed by a right shift of 27 maps each isolated bit to a five-bit index. The compile-time check verifies that all 32 indices are distinct.

```cpp
static_assert(clz_shift<uint8_t>(0x28) == 2);
static_assert(ctz_binary<uint8_t>(0x28) == 3);
static_assert(clz_builtin<uint16_t>(0x0028) == 10);
static_assert(ctz_lut<uint64_t>(0) == 64);
static_assert(clz_popcount<uint32_t>(0) == 32);
static_assert(ctz_popcount<uint16_t>(0x0100) == 8);
static_assert(validate_debruijn_constant(debruijn_constant));
static_assert(clz_debruijn(0x28U) == 26);
static_assert(ctz_debruijn(0x28U) == 3);
```

### Choosing a representative input

Half of all possible words have their low bit set. A shift loop often exits early on uniform random inputs. A register with exactly one active event can put that bit anywhere in the word.

On the ESP32-P4 at 360 MHz and `-O2`, the 64-bit CTZ shift loop took **27.98 cycles per call** on uniform random inputs. With a single set bit, its median ranged from **17.04 cycles** at bit 0 to **462.04 cycles** at bit 63. The [zero-count benchmark](../../benchmarks/bits/zerocount/README.md) compares the full sweep with the uniform dataset.

## Part 3. Bit reversal

**Next exercise.** For a word of width `W`, bit `i` moves to `W - 1 - i`. The result keeps the original unsigned type. Every position participates, including the zeros above the highest set bit.

| Operation on `0x1234` as a 16-bit word | Result | What moves |
| --- | --- | --- |
| Reverse all bits | `0x2C48` | Every position is mirrored |
| Swap the bytes | `0x3412` | The two bytes trade places and keep their internal bit order |
| Rotate left by four | `0x2341` | The top four bits wrap around to the low end |

A direct implementation can copy one bit at a time. A parallel version can reuse the masks from SWAR population count to exchange adjacent bits, then pairs of bits, then larger groups. A byte lookup offers a third approach. When reversing a wider word one byte at a time, the bytes themselves also change places.

For a reversal function `R`, the direct check is that output bit `W - 1 - i` equals input bit `i`. Three useful cross-checks follow from the earlier exercises.

- Reversing twice restores the input.
- Population count is preserved.
- Leading and trailing zero counts exchange places, including on zero.

The last property connects the first three parts. In eight bits, `0x28` becomes `0x14`. The population count stays at two, CLZ changes from two to three, and CTZ changes from three to two. Known examples and direct position checks still matter because a function can preserve the counts while misplacing interior bits.

## Correctness and validation

### C++ details that affect the result

- **Integer promotion.** A narrow unsigned operand may become an `int` during an expression. A small unsigned result sometimes needs an explicit conversion back to `T` before the next step. The horizontal multiplication in `popcount_swar` is one example.
- **Shift boundaries.** A shift by a negative amount or by at least the width of the promoted left operand is invalid. A full-width mask has its own case. The logical width of `T` still matters after promotion.
- **Zero and builtins.** The GCC `__builtin_clz` and `__builtin_ctz` families used here have an undefined result for zero. The wrappers handle zero first. For an 8-bit input passed to a 32-bit CLZ builtin, the wrapper also subtracts the 24 extra leading bits.
- **Width in tests.** A wider loop counter can step past the largest value of a narrow type without wrapping. Converting that counter to `T` before calling both the implementation and its reference ensures they test the intended width.

### What the tests exercise

[Compile-time assertions](../../main/test_bits.cpp) check known values, rejected types, mask boundaries and the De Bruijn index mapping. The [application component](../../main/CMakeLists.txt) compiles this file directly. These checks run during compilation without an entry point in `app_main()`.

The [runtime suite](../../main/stress_test_bits.cpp) uses `std::mt19937_64` seeded with 42. Population count uses `std::bitset::count()` as a reference. Zero counting uses the C++20 functions `std::countl_zero` and `std::countr_zero`.

| Test | Purpose |
| --- | --- |
| Small-width sweeps | Compare values against a reference, with 256 possible inputs at 8 bits and 65,536 at 16 bits |
| Random words | Exercise combinations of set and cleared bits with a reproducible sequence |
| Adversarial patterns | Cover walking ones and zeros, alternating bits, runs and boundary positions |
| Controlled zero counts | Fix the first one at each possible distance from an end and randomize the remaining bits |

The zero-count suite generates 100 examples per requested count in each direction, including the all-zero case. It checks the generated count before checking the algorithms. For a nonzero word with one set bit, `CLZ + CTZ = W - 1`. More generally, for a nonzero word, `CLZ + CTZ + popcount ≤ W`.

The active [application](../../main/main.cpp) calls `run_bits_stress_tests()` and `run_bits_benchmarks()`. The current runtime selection exercises CLZ and CTZ. A passing run describes the suites enabled in that build.

### Independent host check

A separate C++20 check of the header at `8433cee` compared every applicable counting variant with `std::popcount`, `std::countl_zero` and `std::countr_zero`. All 256 eight-bit values and all 65,536 sixteen-bit values passed. The 32- and 64-bit checks also passed for zero, every single-bit word and 10,000 seeded random values per width.

These counts describe the host check. In the board test source at that revision, the population-count sweep passes its 32-bit loop counter directly to the templates. The CLZ and CTZ sweep converts the counter to the intended width but stops before the maximum value. The separate adversarial test includes the all-ones word.

## Benchmark reports

The reports cover the ESP32-P4 at 360 MHz across `-O0`, `-Og`, `-Os` and `-O2`. The [benchmark harness](../../main/benchmark_bits.cpp) records cycles per call. The reports keep timing results, function sizes and disassembly alongside the experiment that produced them.

| Investigation | Measured question | Results | Design choices |
| --- | --- | --- | --- |
| Population count | How do density, bit position and native register width affect cost? | [Report](../../benchmarks/bits/popcount/README.md) · [CSV files](../../benchmarks/bits/popcount/results/) | [Decisions](../../benchmarks/bits/popcount/DECISIONS.md) |
| Leading and trailing zeros | How does the first set bit change the fastest implementation? | [Report](../../benchmarks/bits/zerocount/README.md) · [CSV files](../../benchmarks/bits/zerocount/results/) | [Decisions](../../benchmarks/bits/zerocount/DECISIONS.md) |
