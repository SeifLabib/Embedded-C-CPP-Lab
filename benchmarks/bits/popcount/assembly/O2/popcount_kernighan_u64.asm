
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009d7c <_ZN3lab4bits18popcount_kernighanIyEEjT_>:
40009d7c:	00b56733          	or	a4,a0,a1
40009d80:	87aa                	mv	a5,a0
40009d82:	4501                	li	a0,0
40009d84:	cf11                	beqz	a4,40009da0 <_ZN3lab4bits18popcount_kernighanIyEEjT_+0x24>
40009d86:	0017b713          	seqz	a4,a5
40009d8a:	40e58733          	sub	a4,a1,a4
40009d8e:	fff78693          	addi	a3,a5,-1
40009d92:	8df9                	and	a1,a1,a4
40009d94:	8ff5                	and	a5,a5,a3
40009d96:	00b7e733          	or	a4,a5,a1
40009d9a:	0505                	addi	a0,a0,1
40009d9c:	f76d                	bnez	a4,40009d86 <_ZN3lab4bits18popcount_kernighanIyEEjT_+0xa>
40009d9e:	8082                	ret
40009da0:	8082                	ret
