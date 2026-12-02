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