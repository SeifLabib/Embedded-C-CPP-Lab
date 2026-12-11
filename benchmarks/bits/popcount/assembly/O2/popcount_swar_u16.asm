
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009f48 <_ZN3lab4bits13popcount_swarItEEjT_>:
40009f48:	6715                	lui	a4,0x5
40009f4a:	00155793          	srli	a5,a0,0x1
40009f4e:	55570713          	addi	a4,a4,1365 # 5555 <CSR_UINTSTATUS+0x48a4>
40009f52:	8ff9                	and	a5,a5,a4
40009f54:	8d1d                	sub	a0,a0,a5
40009f56:	01051693          	slli	a3,a0,0x10
40009f5a:	678d                	lui	a5,0x3
40009f5c:	33378793          	addi	a5,a5,819 # 3333 <CSR_UINTSTATUS+0x2682>
40009f60:	0126d713          	srli	a4,a3,0x12
40009f64:	8f7d                	and	a4,a4,a5
40009f66:	8d7d                	and	a0,a0,a5
40009f68:	953a                	add	a0,a0,a4
40009f6a:	00455713          	srli	a4,a0,0x4
40009f6e:	6785                	lui	a5,0x1
40009f70:	953a                	add	a0,a0,a4
40009f72:	f0f78793          	addi	a5,a5,-241 # f0f <CSR_UINTSTATUS+0x25e>
40009f76:	8d7d                	and	a0,a0,a5
40009f78:	00851793          	slli	a5,a0,0x8
40009f7c:	953e                	add	a0,a0,a5
40009f7e:	01051793          	slli	a5,a0,0x10
40009f82:	0187d513          	srli	a0,a5,0x18
40009f86:	8082                	ret
