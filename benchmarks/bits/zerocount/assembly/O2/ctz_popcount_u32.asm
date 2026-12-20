
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400084ac <_ZN3lab4bits12ctz_popcountImEEjT_>:
400084ac:	c531                	beqz	a0,400084f8 <_ZN3lab4bits12ctz_popcountImEEjT_+0x4c>
400084ae:	40a007b3          	neg	a5,a0
400084b2:	8fe9                	and	a5,a5,a0
400084b4:	17fd                	addi	a5,a5,-1
400084b6:	555556b7          	lui	a3,0x55555
400084ba:	0017d713          	srli	a4,a5,0x1
400084be:	55568693          	addi	a3,a3,1365 # 55555555 <LP_TSENS+0x5426555>
400084c2:	8f75                	and	a4,a4,a3
400084c4:	8f99                	sub	a5,a5,a4
400084c6:	33333737          	lui	a4,0x33333
400084ca:	33370713          	addi	a4,a4,819 # 33333333 <_spm_data_end+0x323327f>
400084ce:	0027d693          	srli	a3,a5,0x2
400084d2:	8ef9                	and	a3,a3,a4
400084d4:	8ff9                	and	a5,a5,a4
400084d6:	97b6                	add	a5,a5,a3
400084d8:	0047d713          	srli	a4,a5,0x4
400084dc:	97ba                	add	a5,a5,a4
400084de:	0f0f1737          	lui	a4,0xf0f1
400084e2:	f0f70713          	addi	a4,a4,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
400084e6:	8ff9                	and	a5,a5,a4
400084e8:	00879513          	slli	a0,a5,0x8
400084ec:	953e                	add	a0,a0,a5
400084ee:	01051793          	slli	a5,a0,0x10
400084f2:	953e                	add	a0,a0,a5
400084f4:	8161                	srli	a0,a0,0x18
400084f6:	8082                	ret
400084f8:	02000513          	li	a0,32
400084fc:	8082                	ret
