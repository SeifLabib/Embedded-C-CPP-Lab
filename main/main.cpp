#include "test_memory.h"
#include "stress_test_memory.h"
#include "benchmark_memory.h"
#include "stress_test_bits.h"
#include "benchmark_bits.h"

extern "C" void app_main(void)
{
    run_memory_tests();
    run_memory_stress_tests();
    run_memory_benchmarks();
    run_bits_stress_tests();
    run_bits_benchmarks();
    return;
}
