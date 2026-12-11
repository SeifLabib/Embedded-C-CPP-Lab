
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009f16 <_ZN3lab4bits18popcount_kernighanItEEjT_>:
40009f16:	87aa                	mv	a5,a0
40009f18:	4501                	li	a0,0
40009f1a:	c799                	beqz	a5,40009f28 <_ZN3lab4bits18popcount_kernighanItEEjT_+0x12>
40009f1c:	fff78713          	addi	a4,a5,-1
40009f20:	8ff9                	and	a5,a5,a4
40009f22:	0505                	addi	a0,a0,1
40009f24:	ffe5                	bnez	a5,40009f1c <_ZN3lab4bits18popcount_kernighanItEEjT_+0x6>
40009f26:	8082                	ret
40009f28:	8082                	ret
