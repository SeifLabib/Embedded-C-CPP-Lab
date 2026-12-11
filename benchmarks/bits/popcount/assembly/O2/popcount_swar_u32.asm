
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009cdc <_ZN3lab4bits13popcount_swarImEEjT_>:
40009cdc:	55555737          	lui	a4,0x55555
40009ce0:	00155793          	srli	a5,a0,0x1
40009ce4:	55570713          	addi	a4,a4,1365 # 55555555 <LP_TSENS+0x5426555>
40009ce8:	8ff9                	and	a5,a5,a4
40009cea:	8d1d                	sub	a0,a0,a5
40009cec:	333337b7          	lui	a5,0x33333
40009cf0:	33378793          	addi	a5,a5,819 # 33333333 <_spm_data_end+0x323327f>
40009cf4:	00255713          	srli	a4,a0,0x2
40009cf8:	8f7d                	and	a4,a4,a5
40009cfa:	8d7d                	and	a0,a0,a5
40009cfc:	953a                	add	a0,a0,a4
40009cfe:	00455793          	srli	a5,a0,0x4
40009d02:	0f0f1737          	lui	a4,0xf0f1
40009d06:	97aa                	add	a5,a5,a0
40009d08:	f0f70713          	addi	a4,a4,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
40009d0c:	8ff9                	and	a5,a5,a4
40009d0e:	00879513          	slli	a0,a5,0x8
40009d12:	953e                	add	a0,a0,a5
40009d14:	01051793          	slli	a5,a0,0x10
40009d18:	953e                	add	a0,a0,a5
40009d1a:	8161                	srli	a0,a0,0x18
40009d1c:	8082                	ret
