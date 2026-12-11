
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009e8c <_ZN3lab4bits14popcount_shiftIhEEjT_>:
40009e8c:	87aa                	mv	a5,a0
40009e8e:	4501                	li	a0,0
40009e90:	c799                	beqz	a5,40009e9e <_ZN3lab4bits14popcount_shiftIhEEjT_+0x12>
40009e92:	0017f713          	andi	a4,a5,1
40009e96:	8385                	srli	a5,a5,0x1
40009e98:	953a                	add	a0,a0,a4
40009e9a:	ffe5                	bnez	a5,40009e92 <_ZN3lab4bits14popcount_shiftIhEEjT_+0x6>
40009e9c:	8082                	ret
40009e9e:	8082                	ret
