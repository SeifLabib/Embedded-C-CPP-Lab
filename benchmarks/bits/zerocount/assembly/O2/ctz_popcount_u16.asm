
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400087c2 <_ZN3lab4bits12ctz_popcountItEEjT_>:
400087c2:	c539                	beqz	a0,40008810 <_ZN3lab4bits12ctz_popcountItEEjT_+0x4e>
400087c4:	40a007b3          	neg	a5,a0
400087c8:	8d7d                	and	a0,a0,a5
400087ca:	157d                	addi	a0,a0,-1
400087cc:	0542                	slli	a0,a0,0x10
400087ce:	8141                	srli	a0,a0,0x10
400087d0:	6715                	lui	a4,0x5
400087d2:	55570713          	addi	a4,a4,1365 # 5555 <CSR_UINTSTATUS+0x48a4>
400087d6:	00155793          	srli	a5,a0,0x1
400087da:	8ff9                	and	a5,a5,a4
400087dc:	8d1d                	sub	a0,a0,a5
400087de:	01051693          	slli	a3,a0,0x10
400087e2:	678d                	lui	a5,0x3
400087e4:	33378793          	addi	a5,a5,819 # 3333 <CSR_UINTSTATUS+0x2682>
400087e8:	0126d713          	srli	a4,a3,0x12
400087ec:	8f7d                	and	a4,a4,a5
400087ee:	8d7d                	and	a0,a0,a5
400087f0:	953a                	add	a0,a0,a4
400087f2:	00455713          	srli	a4,a0,0x4
400087f6:	6785                	lui	a5,0x1
400087f8:	953a                	add	a0,a0,a4
400087fa:	f0f78793          	addi	a5,a5,-241 # f0f <CSR_UINTSTATUS+0x25e>
400087fe:	8d7d                	and	a0,a0,a5
40008800:	00851793          	slli	a5,a0,0x8
40008804:	953e                	add	a0,a0,a5
40008806:	01051793          	slli	a5,a0,0x10
4000880a:	0187d513          	srli	a0,a5,0x18
4000880e:	8082                	ret
40008810:	4541                	li	a0,16
40008812:	8082                	ret
