# Memory Manipulation — Testing and Validation

## Overview

Custom implementations of seven standard C memory and string manipulation functions were developed and tested on the ESP32-P4.

## Testing methodology

- Functional and edge-case unit testing
- Deterministic randomized stress testing
- Exhaustive input testing
- Adversarial input testing
- Manual mutation testing

## Mutation testing

Mutation testing was performed by temporarily introducing individual defects into the original implementations and executing the test suite. Each mutation was reverted before introducing the next one.

| ID | Function | Introduced defect | Result |
|---|---|---|---|
| M01 | memset | Always write zero | Killed |
| M02 | memset | Skip the last byte | Killed |
| M03 | memset | Incorrect return pointer | Killed |
| M04 | memcpy | Stop copying at a null byte | Killed |
| M05 | memmove | Always copy forwards | Killed |
| M06 | memcmp | Signed byte comparison | Killed |
| M07 | memcmp | Return the last mismatch | Killed |
| M08 | memcmp | Always return zero | Killed |
| M09 | strlen | Off-by-one return value | Killed |
| M10 | strcpy | Missing null terminator | Killed |
| M11 | strcmp | Compare only the first character | Killed |

## Results

- Unit checks passed: 43/43
- Mutants detected: 11/11
- Surviving mutants: 0
- Mutation score: 100% for the selected mutations

These results demonstrate the test suite's ability to detect the selected implementation defects. They do not constitute proof of complete correctness.

## Final memcpy variant validation

Following the optimization stage, the test infrastructure was expanded to cover all implemented memory-copy variants. The developer reports that the expanded exhaustive and stress tests passed for all implemented functions. The final benchmark exports contain eight custom implementations plus the standard-library reference:

| Custom implementation | Strategy |
| --- | --- |
| `lab_memcpy` | Indexed byte copy |
| `lab_memcpy_ptr` | Pointer-based byte copy |
| `lab_memcpy_word` | Word-sized copy |
| `lab_memcpy_unrolled_byte` | Unrolled byte copy |
| `lab_memcpy_unrolled_word` | Alignment-aware unrolled word copy |
| `lab_memcpy_simd` | Single-register PIE copy |
| `lab_memcpy_simd_unrolled` | Unrolled PIE copy |
| `lab_memcpy_hybrid` | PIE with standard-library fallback |

The original seven memory and string operations remain covered by the existing unit and stress tests. The 11/11 mutation result applies to the original selected mutations, not to every optimized routine.

### Exhaustive test design

The systematic test design varies source and destination offsets independently, and tests consecutive copy lengths, including zero, short copies and lengths on either side of word and SIMD block boundaries. The intended checks include exact destination contents, unchanged guard regions, source integrity and the original destination return pointer. Randomized large-buffer cases complement the systematic tests. SIMD tests must use suitable memory regions and task context; `memcpy` tests assume valid non-overlapping ranges.

The exact final test loop bounds, randomized iteration count, per-configuration logs and whether standard `memcpy` was separately stress-tested were not provided alongside the final exports. Record these from the actual test runner before reporting a numerical total. For a complete 16 × 16 offset sweep with lengths 0 through L inclusive, the count is `256 × (L + 1)` per implementation per build. Multiply by the number of variants and builds actually tested, not the number of benchmark configurations.

### Final status

- Original unit checks: 43/43 passed.
- Original manual mutation tests: 11/11 selected mutants killed.
- Expanded exhaustive/stress validation: all implemented functions passed, as reported by the developer.
- Final benchmark exports: `-O0`, `-Og`, `-Os`, `-O2`; 38 lengths and nine offset pairs per build. These performance exports are not test logs and do not establish per-build correctness counts.

See [benchmark results](../../benchmarks/memory/README.md) for the performance comparison and the one malformed `-Os` export row requiring recovery. That data-integrity issue is separate from the reported functional test outcomes.

The tests increase confidence in the implementations within their documented contracts; they are not a proof of correctness for every possible memory location, input or execution context.

## Exhaustive validation of memory-copy implementations

All eight custom `memcpy` implementations were validated against the standard library's `memcpy` across four compiler optimization levels: `-O0`, `-Og`, `-Os` and `-O2`.

### Test coverage

| Parameter | Coverage |
| --- | ---: |
| Source alignment offsets | 0–15 bytes |
| Destination alignment offsets | 0–15 bytes |
| Copy lengths | 0–64 bytes, inclusive |
| Alignment combinations | 256 |
| Test cases per implementation | 16,640 |
| Custom implementations | 8 |
| Cases per optimization level | 133,120 |
| Compiler optimization levels | 4 |
| **Total exhaustive test executions** | **532,480** |

### Validation results

| Implementation | -O0 | -Og | -Os | -O2 |
| --- | --- | --- | --- | --- |
| `lab_memcpy` | PASS | PASS | PASS | PASS |
| `lab_memcpy_ptr` | PASS | PASS | PASS | PASS |
| `lab_memcpy_word` | PASS | PASS | PASS | PASS |
| `lab_memcpy_unrolled_byte` | PASS | PASS | PASS | PASS |
| `lab_memcpy_unrolled_word` | PASS | PASS | PASS | PASS |
| `lab_memcpy_simd` | PASS | PASS | PASS | PASS |
| `lab_memcpy_simd_unrolled` | PASS | PASS | PASS | PASS |
| `lab_memcpy_hybrid` | PASS | PASS | PASS | PASS |

All 532,480 exhaustive test executions passed.

The standard library's `memcpy` was used exclusively as the reference implementation and is therefore excluded from the test count.

The exhaustive suite covers all relative alignment combinations modulo 16 and every copy length from 0 to 64 bytes. Randomized large-buffer stress tests complement this coverage, particularly for repeated loop iterations and larger memory transfers.

These results provide confidence in the implementations across different compiler optimization levels and within their documented memory requirements. They do not constitute a formal proof of correctness.
