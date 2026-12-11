# Bit Manipulation — C++ Fundamentals

**Embedded C/C++ Lab · Exercise 02**

## 1. Overview

This exercise develops a reusable collection of bit-manipulation primitives using modern C++. It introduces generic programming, compile-time computation, integer representations and safe bitwise operations, with applications to embedded systems, register manipulation, compact data structures and DSP.

The library is implemented in [`bit_manipulation.hpp`](../../components/fundamentals/include/bit_manipulation.hpp) under the `lab::bits` namespace. Individual performance investigations are documented separately under `benchmarks/bits/`.

## 2. Progress

| Topic | Scope | Status |
| --- | --- | --- |
| Basic operations | Set, clear, toggle, test and low-bit masks | Implemented |
| Population count | Six generic variants and 64-bit split SWAR | Implemented and benchmarked |
| Leading and trailing zeros | CLZ and CTZ | Planned |
| Bit transformations | Rotation, reversal and byte swapping | Planned |
| Binary arithmetic | Sign extension, powers of two and saturation | Planned |
| Bit fields | Extraction, insertion and packing | Planned |
| Embedded applications | Register fields and bitmap management | Planned |

## 3. Library conventions and supported types

The intended domain is `uint8_t`, `uint16_t`, `uint32_t` and `uint64_t`. The shared type constraint rejects signed and nonintegral types and `bool`; other types are outside the documented supported domain unless explicitly validated.

- Templates allow the same source implementation to operate on multiple integer widths.
- `constexpr` allows compile-time evaluation when the arguments are constant expressions and ordinary runtime execution otherwise.
- `std::numeric_limits<T>::digits` determines the number of value bits in a type.
- Bit positions start at zero (the least significant bit).
- The basic operations return values rather than modifying their arguments by reference.
- The implementation uses C++17-compatible language features; the GCC builtin variants depend on compiler extensions.

## 4. Basic bit operations

| Function | Behavior | Boundary behavior |
| --- | --- | --- |
| `set_bit<T>(value, position)` | Set the selected bit to one | Invalid position: return original value |
| `clear_bit<T>(value, position)` | Clear the selected bit | Invalid position: return original value |
| `toggle_bit<T>(value, position)` | Invert the selected bit | Invalid position: return original value |
| `test_bit<T>(value, position)` | Return whether the selected bit is set | Invalid position: return `false` |
| `low_mask<T>(count)` | Generate a mask of `count` consecutive low bits | Zero: return zero; count at or above width: return all ones |

Example usage:

```cpp
#include <cstdint>
#include "bit_manipulation.hpp"

using namespace lab::bits;

constexpr uint8_t value = 0xA5;
static_assert(set_bit(value, 1) == 0xA7);
static_assert(clear_bit(value, 7) == 0x25);
static_assert(toggle_bit(value, 0) == 0xA4);
static_assert(test_bit(value, 5));
static_assert(!test_bit(value, 8));
static_assert(low_mask<uint8_t>(4) == 0x0F);
static_assert(low_mask<uint8_t>(8) == 0xFF);
```

An unchanged result is not an indication that the caller supplied a valid bit position. Callers requiring explicit error reporting should validate their inputs separately.

## 5. Population count

Population count (Hamming weight) returns the number of set bits. For an unsigned integer of width `w`, its result lies between zero and `w`, inclusive. All variants return `unsigned int`.

| Function | Approach |
| --- | --- |
| `popcount_naive<T>(value)` | Inspect all bit positions |
| `popcount_shift<T>(value)` | Shift right until zero |
| `popcount_kernighan<T>(value)` | Clear the lowest set bit per iteration |
| `popcount_lut<T>(value)` | Sum byte counts from a compile-time lookup table |
| `popcount_swar<T>(value)` | Parallel arithmetic reductions in a scalar integer |
| `popcount_builtin<T>(value)` | Select a GCC builtin at compile time |
| `popcount_swar_split(value)` | Count the two 32-bit halves of a 64-bit integer independently |

```cpp
static_assert(popcount_naive<uint8_t>(0xB5) == 5);
static_assert(popcount_swar<uint32_t>(0xFFFFFFFFU) == 32);
static_assert(popcount_swar_split(uint64_t{0x8000000000000001ULL}) == 2);
```

All variants implement the same logical operation; they differ in execution cost, input dependence, storage and portability. The split variant is intended for 64-bit inputs on a 32-bit processor. It is not guaranteed to be the fastest under every compiler configuration.

For algorithm derivations, measured performance, disassembly, compiler comparisons and footprint trade-offs, see the [population-count benchmark](../../benchmarks/bits/popcount/README.md). For the rationale behind implementation and experimental choices, see [population-count engineering decisions](../../benchmarks/bits/popcount/DECISIONS.md).

## 6. Important correctness considerations

### Integer promotions

Narrow unsigned operands may be promoted to `int` before arithmetic, shifts or bitwise complement. A cast to the original type before an expression does not necessarily prevent this promotion. When an algorithm requires modulo-width arithmetic, explicitly truncate the intermediate result at the correct stage.

### Shift boundaries

Validate bit positions before shifting. A shift count equal to or greater than the width of the promoted left operand is invalid. For an API operating on a narrower type, also enforce the logical width of that type even when the promoted operand is wider.

### Bit masks

A full-width mask must be handled without evaluating a shift by the entire type width. Mask creation should preserve the documented zero-width and saturation behavior.

### Portability

Do not assume `unsigned long` is always 32 or 64 bits. Lookup-table and SWAR variants in this exercise target the documented widths and eight-bit bytes. SWAR operates on ordinary integer registers, unlike the dedicated PIE SIMD operations used in the memory exercise.

## 7. Correctness validation

The validation strategy is shared across the bit-manipulation module:

- Compile-time assertions check known outputs, supported widths and boundary behavior.
- Exhaustive tests are used for small input spaces.
- Deterministically seeded randomized tests cover larger input spaces.
- Adversarial patterns exercise corner cases that random sampling rarely produces.
- Reference calculations are kept separate from the implementation where practical; structured inputs use independently known expected results.

### Population-count coverage

| Test category | Scope |
| --- | --- |
| Exhaustive | All 256 eight-bit values and all 65,536 sixteen-bit values |
| Randomized | Designed for 10,000 values each at 32 and 64 bits |
| Adversarial | Zero, all ones, alternating bits, walking ones and zeros, consecutive runs, pairs of set and cleared bits |
| Reference | `std::bitset::count()` for arbitrary values; known expected counts for structured patterns |

The original six-variant runtime suite reported `Overall result: PASS`. Final benchmark exports include split SWAR; exact completed validation counts for the final combined build should be recorded from its test logs. The detailed designed coverage and its qualifications are maintained in the [benchmark README](../../benchmarks/bits/popcount/README.md#4-correctness-validation).

### Running tests

[`test_bits.cpp`](../../main/test_bits.cpp) contains compile-time assertions, so successful compilation checks those assertions without calling a function from `app_main()`. Ensure the source is registered in the application component's `CMakeLists.txt`.

[`stress_test_bits.cpp`](../../main/stress_test_bits.cpp) contains runtime validation. Invoke `run_bits_stress_tests()` from `app_main()` and require successful validation before collecting performance measurements. Runtime validation requires execution on the intended target; building alone does not establish runtime correctness.

## 8. Performance investigations

| Investigation | Documentation | Status |
| --- | --- | --- |
| Population count | [Benchmark report](../../benchmarks/bits/popcount/README.md) · [Engineering decisions](../../benchmarks/bits/popcount/DECISIONS.md) | Final benchmark exports available |
| Leading and trailing zeros | To be added when implemented and measured | Planned |

Performance measurements are target-, compiler- and workload-dependent. The benchmark reports are the source of truth for numerical results, methodology, plots and assembly analysis.

## 9. Future work

This document will be extended as new primitives are implemented. Each new function family will document its input domain, output contract, boundary behavior, example usage and validation approach. A separate benchmark report will be created only when there is a substantive performance question worth investigating.
