
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009ea0 <_ZN3lab4bits18popcount_kernighanIhEEjT_>:
40009ea0:	87aa                	mv	a5,a0
40009ea2:	4501                	li	a0,0
40009ea4:	c799                	beqz	a5,40009eb2 <_ZN3lab4bits18popcount_kernighanIhEEjT_+0x12>
40009ea6:	fff78713          	addi	a4,a5,-1
40009eaa:	8ff9                	and	a5,a5,a4
40009eac:	0505                	addi	a0,a0,1
40009eae:	ffe5                	bnez	a5,40009ea6 <_ZN3lab4bits18popcount_kernighanIhEEjT_+0x6>
40009eb0:	8082                	ret
40009eb2:	8082                	ret
