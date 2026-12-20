
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008dbe <_ZN3lab4bits12clz_popcountItEEjT_>:
40008dbe:	00155793          	srli	a5,a0,0x1
40008dc2:	8d5d                	or	a0,a0,a5
40008dc4:	00255793          	srli	a5,a0,0x2
40008dc8:	8d5d                	or	a0,a0,a5
40008dca:	00455793          	srli	a5,a0,0x4
40008dce:	8d5d                	or	a0,a0,a5
40008dd0:	00855793          	srli	a5,a0,0x8
40008dd4:	8d5d                	or	a0,a0,a5
40008dd6:	6715                	lui	a4,0x5
40008dd8:	00155793          	srli	a5,a0,0x1
40008ddc:	55570713          	addi	a4,a4,1365 # 5555 <CSR_UINTSTATUS+0x48a4>
40008de0:	8ff9                	and	a5,a5,a4
40008de2:	8d1d                	sub	a0,a0,a5
40008de4:	01051693          	slli	a3,a0,0x10
40008de8:	678d                	lui	a5,0x3
40008dea:	33378793          	addi	a5,a5,819 # 3333 <CSR_UINTSTATUS+0x2682>
40008dee:	0126d713          	srli	a4,a3,0x12
40008df2:	8f7d                	and	a4,a4,a5
40008df4:	8d7d                	and	a0,a0,a5
40008df6:	953a                	add	a0,a0,a4
40008df8:	00455713          	srli	a4,a0,0x4
40008dfc:	6785                	lui	a5,0x1
40008dfe:	953a                	add	a0,a0,a4
40008e00:	f0f78793          	addi	a5,a5,-241 # f0f <CSR_UINTSTATUS+0x25e>
40008e04:	8d7d                	and	a0,a0,a5
40008e06:	00851793          	slli	a5,a0,0x8
40008e0a:	953e                	add	a0,a0,a5
40008e0c:	01051793          	slli	a5,a0,0x10
40008e10:	0187d513          	srli	a0,a5,0x18
40008e14:	47c1                	li	a5,16
40008e16:	40a78533          	sub	a0,a5,a0
40008e1a:	8082                	ret
