
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009fa6 <_ZN3lab4bits14popcount_shiftImEEjT_>:
40009fa6:	87aa                	mv	a5,a0
40009fa8:	4501                	li	a0,0
40009faa:	c799                	beqz	a5,40009fb8 <_ZN3lab4bits14popcount_shiftImEEjT_+0x12>
40009fac:	0017f713          	andi	a4,a5,1
40009fb0:	8385                	srli	a5,a5,0x1
40009fb2:	953a                	add	a0,a0,a4
40009fb4:	ffe5                	bnez	a5,40009fac <_ZN3lab4bits14popcount_shiftImEEjT_+0x6>
40009fb6:	8082                	ret
40009fb8:	8082                	ret
