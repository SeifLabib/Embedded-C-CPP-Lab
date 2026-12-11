
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009fba <_ZN3lab4bits18popcount_kernighanImEEjT_>:
40009fba:	87aa                	mv	a5,a0
40009fbc:	4501                	li	a0,0
40009fbe:	c799                	beqz	a5,40009fcc <_ZN3lab4bits18popcount_kernighanImEEjT_+0x12>
40009fc0:	fff78713          	addi	a4,a5,-1
40009fc4:	8ff9                	and	a5,a5,a4
40009fc6:	0505                	addi	a0,a0,1
40009fc8:	ffe5                	bnez	a5,40009fc0 <_ZN3lab4bits18popcount_kernighanImEEjT_+0x6>
40009fca:	8082                	ret
40009fcc:	8082                	ret
