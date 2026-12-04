#include "test_memory.h"
#include "stress_test_memory.h"
#include "benchmark_memory.h"

extern "C" void app_main(void)
{
    run_memory_tests();
    run_memory_stress_tests();
    run_memory_benchmarks();
}
