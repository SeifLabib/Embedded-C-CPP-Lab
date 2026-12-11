idf_component_register(SRCS
                        "main.cpp"
                        "test_memory.cpp"
                        "stress_test_memory.cpp"
                        "benchmark_memory.cpp"
                        "test_bits.cpp"
                        "stress_test_bits.cpp"
                        "benchmark_bits.cpp"
                    INCLUDE_DIRS "."
                    REQUIRES fundamentals
                    PRIV_REQUIRES esp_hw_support)
