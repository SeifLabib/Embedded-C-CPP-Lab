# Engineering decisions — Population count

This record complements the [benchmark investigation](README.md). It captures the reasons behind the code, the testing and the benchmark design, including alternatives and the costs of each choice. It is written as a design rationale for the implemented approach, rather than a claim that every alternative was independently benchmarked. Decisions can be revisited when the lab moves from isolated functions to actual DSP or embedded ML workloads.

## Implementation decisions

### D01 — Use modern C++ for bit manipulation

**Decision:** Use templates, `constexpr`, `std::array`, type traits and scoped enums in a header-only library under `lab::bits`.

**Why:** The algorithm is the same for different unsigned widths. Separate handwritten C functions would duplicate implementation logic and create more opportunities for inconsistent boundary behavior. A template lets the compiler specialize the operations for each type. `constexpr` makes the same function usable in constant expressions and runtime code; it is not a promise that runtime calls are free.

**Alternatives:** C functions with width suffixes, C macros, or a single runtime-width function. C remains appropriate for ABI interoperability and low-level modules (as in the memory exercise), while macros offer weaker type checking and runtime-width logic may introduce branches. C++20 concepts and `std::popcount` are alternatives if the project explicitly targets C++20; the current exercise deliberately uses C++17-compatible constructs and implements the algorithms for study.

**Consequence:** Definitions must remain visible at template instantiation sites. Different instantiations may increase code size. Avoid `extern "C"` for templates, and inspect emitted symbols rather than assume abstractions have no cost.

### D02 — Restrict supported types and derive widths from the type

**Decision:** Restrict operations to unsigned integral types excluding `bool`, with the algorithm contract covering 8, 16, 32 and 64 value bits. Use a shared variable template and `static_assert`; use `std::numeric_limits<T>::digits` for shifts and masks.

**Why:** Unsigned arithmetic gives well-defined modular behavior. Signed shifts and overflow introduce unnecessary complexity for bit-manipulation primitives. `bool` is considered unsigned by `std::is_unsigned`, but its one-bit logical semantics do not suit these algorithms. A compile-time check catches invalid usage before deployment.

**Alternative:** Accept any arithmetic type and reinterpret its representation, or assume every operand has 32 bits. Both weaken the contract. If unusual unsigned widths are supported later, explicitly validate the SWAR and LUT assumptions (8-bit bytes and widths that are multiples of eight). Consider excluding cv-qualified `bool` with `std::remove_cv_t<T>` for the public trait if explicit qualified template arguments are accepted.

**Consequence:** No runtime type-dispatch cost. Type constraints alone do not prevent invalid shifts; position validation remains necessary.

### D03 — Choose deterministic boundary behavior for basic operations

**Decision:** Out-of-range positions leave set/clear/toggle inputs unchanged and make bit testing return false; `low_mask(0)` returns zero and counts at or above the width return the maximum value.

**Why:** This prevents a shift by the full promoted operand width and makes the small library easy to use safely. A mask count equal to the width is useful, so saturation is more convenient than treating it as an error.

**Alternatives:** Precondition-only unchecked functions, assertions, exceptions, or error-returning APIs. Unchecked versions may be appropriate for hot paths with externally established bounds. Exceptions are unnecessary for these simple operations. The safe API may hide caller mistakes if invalid inputs are unintended.

**Consequence:** Callers must understand that a returned unchanged value is not evidence that the position was valid. When loop bounds are known at compile time the optimizer may eliminate checks, but that should be verified in assembly if it matters.

### D04 — Retain simple algorithms as baselines

**Decision:** Keep the naive fixed-width loop, the shift loop and Kernighan's algorithm alongside the faster variants.

**Why:** The naive function provides a readable comparison and exposes width scaling; shift depends on the highest set bit; Kernighan depends on the number of set bits. Together, they establish different algorithmic properties under controlled workloads. Reuse `test_bit()` in the naive implementation instead of duplicating the bit-test logic.

**Alternatives:** Use only the builtin or only the fastest observed implementation. That would be simpler for a production application but would remove the educational comparison and workload-dependent evidence.

**Consequence:** More functions to test and document. Do not confuse the naive algorithm (a valid reference performance baseline) with the minimal timing baseline (which is not a valid popcount).

### D05 — Generate a compact shared lookup table during compilation

**Decision:** Use `inline constexpr std::array<uint8_t, 256>` initialized by a recurrence, and count fixed-size byte groups through lookups.

**Why:** A byte has 256 possible values and its count fits in eight bits. Compile-time generation avoids hardcoded table errors and runtime initialization. The array provides size information and value semantics. One table supports all four widths; extracting bytes by numeric shifts is independent of host endianness. The earlier `nm` listing confirms a single 256-byte symbol.

**Alternatives:** A manually populated table, a runtime-generated table, a 16-entry nibble table or a 65,536-entry 16-bit table. The nibble table could save memory but doubles lookup count; the wider table would consume much more storage. These alternatives were not benchmarked here.

**Consequence:** The fastest narrow-width implementation in the final `-O2` run uses shared storage. The number of lookups grows with width and the memory-system state can affect timing. Place the table definition before templates that use its non-dependent name. No dynamic allocation is necessary.

### D06 — Use generic SWAR masks and explicit modulo-width truncation

**Decision:** Generate repeating constants from the type's unsigned maximum and reduce pairs, nibbles and bytes using scalar arithmetic. Truncate the horizontal product to `T` before right-shifting the result.

**Why:** SWAR has a fixed number of arithmetic stages for a supported width and no table. One source implementation handles the supported types. The `uint16_t` promotion bug discovered during development demonstrates that casting the literal to `T` does not prevent promotion to `int`; the final product must be truncated to the intended width. Returning a value cast only after extraction is too late.

**Alternatives:** Hardcode four mask sets, use a generic loop over reduction stages, or implement the final summation entirely with shifts and additions. The compiler already strength-reduces the inspected 16- and 32-bit horizontal multiplication into shifts and additions.

**Consequence:** The mathematical invariants must be documented: intermediate group counts fit inside their groups, byte sums fit in eight bits, and the supported widths are no larger than 64. The algorithm is fixed-workload at source level but not guaranteed constant-time at the hardware level. The generic 64-bit version has cross-register arithmetic overhead on RV32.

### D07 — Select compiler builtins at compile time by actual type width

**Decision:** Use `if constexpr` to choose among the GCC unsigned int, unsigned long and unsigned long long builtins without narrowing the input.

**Why:** Integer widths are target-specific; `unsigned long` is 32 bits on this build but can be 64 bits on other platforms. Comparing `numeric_limits` widths avoids assuming a particular ABI. The compiler builtin is an important baseline for manual optimization, and `if constexpr` removes runtime branching for the type selection.

**Alternatives:** Always use the 64-bit builtin, hardcode size branches, use C++20 `std::popcount`, or write target-specific assembly. The first may request unnecessary wide operations for small inputs, the second is less portable, and the others change the goal or language requirement of the exercise.

**Consequence:** GCC-specific builtins reduce compiler portability. In the inspected ESP32-P4 `-O2` build, the calls resolve to existing ROM helpers rather than an inline hardware instruction. Their bodies and complete code sizes are unknown; the 18-byte application wrappers are not the full algorithm.

### D08 — Preserve the generic 64-bit SWAR and add a separate split version

**Decision:** Split a 64-bit operand into two 32-bit values, apply existing SWAR to both, and sum the results. Keep it as a distinct 64-bit-only variant.

**Why:** Population count is additive across disjoint bits. RV32 represents the input in two registers; expressing independent computations avoids general cross-register shifts and carry/borrow bookkeeping. This allows GCC to inline both halves and reuse mask constants in the observed `-O2` build.

**Evidence:** The supplied `-O2` assembly reduces 46 instructions/140 bytes to 38 instructions/108 bytes. The final combined-run medians improve from 57.04 to 48.04 cycles (15.78% fewer cycles) and beat the builtin's 55.04 cycles. However, split SWAR is slower than generic SWAR under each of `-O0`, `-Og` and `-Os`. The exact reason for the other flags requires their disassembly. The earlier code sizes need a final-build refresh before being presented as matching measurements.

**Alternatives:** Replace the generic implementation entirely, write a handwritten RV32 assembly routine, or let the compiler infer the split from a 64-bit expression. Retaining both implementations makes the architecture-specific trade-off explicit and portable.

**Consequence:** One extra variant in the 64-bit registry and correctness checks; no fabricated split rows for narrower widths. A future width-based compile-time policy may select the appropriate implementation. A dispatcher based on the number of set bits would generally be circular, because discovering the density already solves the problem. Externally known sparsity is a different case.

## Validation decisions

### D09 — Separate compile-time checks from runtime tests

**Decision:** Put `static_assert` checks in `test_bits.cpp` and do not expose an empty `test_bits.h`. Keep the runtime stress-test runner in separate source/header files and compile the assertion translation unit via CMake.

**Why:** Compile-time checks require no call from `app_main()` or board execution. They catch boundary errors before flashing and provide known expected values. Runtime tests exercise values that are not compile-time constants, including randomized inputs.

**Alternative:** Put all tests in a single runtime runner, or all tests in headers. That loses early failure or makes every including translation unit carry test definitions.

**Consequence:** Build success demonstrates the assertions compiled, not that runtime behavior and timing on hardware are correct. A deliberate incorrect assertion is a useful check that the test source is included in the build.

### D10 — Exhaust smaller types and sample larger types

**Decision:** Enumerate every possible 8-bit and 16-bit value with a wider loop counter. Use deterministic `std::mt19937_64` inputs for 32 and 64 bits, plus structured adversarial inputs for all widths.

**Why:** 256 and 65,536 inputs are tractable. Exhausting 2^32 or 2^64 inputs is not practical here. A 64-bit random engine exercises the upper half of the 64-bit domain, unlike casting a 32-bit engine output. A wider counter includes the maximum input without wrapping into an infinite loop. A fixed seed supports reproducibility.

**Alternatives:** Pure random testing misses rare sparse or boundary patterns. Exhaustive testing of every width is unnecessarily expensive. A smaller counter with an explicit break at the maximum is possible but easier to get wrong.

**Consequence:** Large-width validation is not exhaustive. Preserve the seed and actual iteration counts. The designed suite evaluates 581,132 algorithm results per successful build when all seven variants are included in the intended scopes; report that as an executed count only after verifying the final runner and logs.

### D11 — Use a reference and independently known patterns

**Decision:** Compare arbitrary inputs against `std::bitset::count()`, but use known counts for zeros, all ones, alternating patterns, walking ones/zeros, every contiguous run and all pairs of set/cleared bits.

**Why:** A standard-library reference is convenient but may use the same builtin as a tested implementation. Known counts provide a second oracle and catch accidental truncation of high bits. Contiguous runs cross nibble and byte boundaries, and pairs test position-independent counting.

**Alternative:** Validate against only one custom algorithm; that can propagate a shared defect. A fully independent scalar oracle is another useful option.

**Consequence:** The test generator also needs validation. In particular, `low_mask()` is reused for contiguous runs and must have its own independent assertions. The generated adversarial patterns overlap, so report executions rather than unique input values. Fail-fast behavior is acceptable if failures identify the pattern, value and expected result.

### D12 — Prevent benchmarking after failed validation

**Decision:** Propagate success/failure from test and dataset-validation runners; do not treat failed or aborted runs as final results. Yield to the RTOS outside the timed regions.

**Why:** An incorrect implementation can appear unusually fast (as happened during the previous memory exercise). A `bool` return communicates the outcome to `app_main()`, unlike printing `PASS` or `FAIL` alone. The original popcount runner used short-circuiting `&&`; this is an intentional fail-fast strategy. `vTaskDelay(1)` is one FreeRTOS tick, not one second.

**Alternative:** Run every test even after a failure to collect more diagnostics, or disable the watchdog. Collecting all failures is useful when debugging but not required here. Disabling the watchdog masks starvation rather than fixing it.

**Consequence:** Chunk long-running tests and benchmark datasets so the idle task can run. Keep yielding, logging, generation and validation out of timed intervals. Check final logs rather than assuming the existence of a complete CSV proves every test passed.

## Benchmark decisions

### D13 — Control density and bit position independently

**Decision:** Sweep every population count from 0 to the width using low, high and exact-random-position patterns, plus one uniform-random dataset per type.

**Why:** Uniform random input alone clusters around half the width and underrepresents rare sparse values. Low versus high positions isolate the highest-set-bit effect, while exact-random positions vary distribution without changing density. The full sweep reveals crossovers that a handful of isolated test cases could miss.

**Alternatives:** Benchmark only uniform random, only powers of two, or a few densities. All are cheaper but less informative. More complex distributions can be introduced later when motivated by an application.

**Consequence:** Zero and full-width patterns are duplicated across controlled distributions; keep them as useful consistency checks. Low/high datasets repeat one value and may not reflect real branch history. A uniform-random population count is not a fixed count and is reported as `-1` only in the CSV, not passed as an unsigned generator count.

### D14 — Generate once, validate independently, then reuse inputs

**Decision:** Generate each dataset outside the timed region and pass the same array to every algorithm. Use a deterministic seed and validate exact population count and low/high bit positions with `std::bitset`. For exact-random positions, reject duplicate selected bits and only decrement the count when a new bit is successfully set.

**Why:** Different random samples could unfairly favor data-dependent algorithms. Independent validation catches a malformed input generator before timing. During development, an inverted condition and ignoring the returned value of `set_bit()` would have caused nontermination; rejecting out-of-range counts also prevents an impossible request. `std::uniform_int_distribution` makes the random position selection explicit.

**Alternatives:** Generate input inside the measurement, use an array of shuffled positions, or regenerate separately per algorithm. The first includes generator time in the result and the third loses fairness. Partial shuffling is an attractive bounded-work alternative when generation time matters.

**Consequence:** Generation cost is not part of the algorithm benchmark. Dataset validation checks required properties, not statistical randomness. Static input arrays reduce task stack use but remain allocated per instantiation; this is acceptable for a single-threaded laboratory runner, not necessarily a reentrant library API.

### D15 — Use a registry rather than duplicate benchmark code

**Decision:** Represent variants as names plus typed function pointers in a `constexpr` array; specialize the registry for 64 bits to include split SWAR. Keep a single generic measurement and reporting path.

**Why:** The memory exercise accumulated duplicate calls and wide CSV columns as implementations were added. A registry scales better and makes it harder to omit an algorithm from one runner. Typed function pointers prevent accidental mismatches between argument widths.

**Alternative:** Write explicit calls for every algorithm or template the harness on a compile-time callable. Explicit calls are repetitive; compile-time callables allow inlining and may better reflect production use, but can make constant folding and algorithm isolation more difficult.

**Consequence:** Indirect calls introduce overhead and prevent the benchmark from measuring the best possible inlined production performance. The baseline quantifies the scale of this cost. Registry storage belongs to the benchmark infrastructure, not the algorithm footprint. An explicit variable-template specialization can use the larger array for the 64-bit type, provided it is declared before the first use that would instantiate the primary template for that type.

### D16 — Use batch cycle timing with observable results

**Decision:** Time 1,024 calls per sample, seven samples, after one warm-up traversal. Use the current core's cycle counter, a volatile function pointer, a normal checksum and compiler barriers. Store the checksum in a volatile sink outside the interval.

**Why:** Batch timing amortizes counter-read overhead; a median reduces sensitivity to unusually slow samples. Runtime inputs and observable results prevent an empty or constant-folded benchmark. Avoiding volatile writes after every call reduces artificial memory cost. The pinned task avoids mixing core-local counters.

**Alternatives:** Time one call at a time, use wall-clock microseconds, or inline all measured functions. Those approaches can be appropriate for latency distributions, coarser measurements or production-like inlining, but answer different questions.

**Consequence:** The measurement includes call, loop, input-load and checksum costs; it is not isolated algorithm latency. The barriers do not disable interrupts or enforce hardware ordering. Check the disassembly of the harness if precise control is required. Min/max are batch-mean extrema, not worst-case single-call bounds.

### D17 — Retain a minimal baseline but do not automatically subtract it

**Decision:** Measure `value & 1` through the same harness for each width, store it in the CSV under `baseline`, and exclude it from algorithm rankings.

**Why:** The fastest algorithms run close to the scale of indirect-call overhead. A minimal computation is a better comparison than a wholly empty loop whose optimizer behavior differs. Subtraction would assume the baseline and algorithm costs are additive, which has not been established.

**Consequence:** Report raw cycles. Discuss the baseline alongside the results as context. The baseline is not a population-count algorithm and cannot serve as a correctness reference.

### D18 — Compare compiler levels without claiming monotonic performance

**Decision:** Collect `-O0`, `-Og`, `-Os` and `-O2` with the same final algorithm and dataset matrix. Measure each algorithm against the builtin from the same build.

**Why:** Debugging, size and speed policies can generate different loops, inlining and helper calls. The split SWAR reversal across flags is direct evidence that a source-level optimization is not automatically advantageous. Intra-build speedups avoid comparing a debug version of one algorithm with an optimized version of another.

**Consequence:** Compiler flags also affect the harness. Code placement and runtime conditions can differ between builds. Preserve the effective command line, commit and toolchain version; disassemble other flags before attributing their timings to specific transformations. Do not claim `-Os` is smaller without code-size measurements.

### D19 — Store raw long-format CSVs and derive plots reproducibly

**Decision:** Use one canonical CSV per optimization level with width, count, distribution, algorithm and timing summaries. Keep four baseline rows and only benchmark split SWAR at 64 bits. Validate full expected keys, duplicates, finite positive timings and min/median/max ordering before plotting.

**Why:** Long-format data allow the registry to grow without adding columns and support direct comparisons by key. The final matrix has 2,456 rows per build; the earlier files with 2,256 or 2,260 rows were development snapshots. Derive ratios from raw medians so formula direction is explicit and reproducible.

**Alternatives:** Wide CSVs, screenshots of serial output, or manually maintained spreadsheets. They are less convenient to validate, extend and version. Storing every timed sample would improve statistical analysis, but the existing data retain only summaries.

**Consequence:** Never silently fill missing rows. Treat the original CSVs as evidence and keep generated figures reproducible with the companion script. The code-size plot remains qualified until the final matching-build listing is exported. Use Git history for intermediate measurements instead of mixing runs.

### D20 — Treat code size, data size and ROM dependencies separately

**Decision:** Use `nm` symbol sizes and disassembly to quantify compiled code, track the LUT as shared data, and mark builtin ROM calls as external dependencies. Keep the assembly focused on meaningful comparisons rather than committing duplicate/empty listings.

**Why:** An 18-byte wrapper is not the complete builtin algorithm; a 16-byte LUT function is not its whole storage requirement. A symbol size is not the same as incremental flash, RAM or stack consumption. The raw ELF does not contain the ROM helper instructions.

**Consequence:** Preserve the original `nm` listing and refresh it after changing the final build. Use a map file for whole-program footprint questions. Generated assembly may be marked `linguist-generated` in Git without hiding handwritten source assembly. Do not present previous symbol sizes as newly verified final-build measurements.

## Decisions for the next module

Reuse the typed registry, compile-time and runtime validation split, cycle-counter harness, long-format results and reproducible plotting pattern for CLZ and CTZ. Adapt the input matrix to each algorithm's relevant property (leading or trailing zero count) rather than mechanically reusing population count as the independent variable. Decide zero-input semantics explicitly, since compiler count-zero builtins may have a restricted zero-input contract. Preserve the portable implementation and the target-specific alternatives as separate variants, and stop adding popcount implementations unless a later application supplies a new requirement.
