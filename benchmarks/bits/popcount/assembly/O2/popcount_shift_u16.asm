
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009f02 <_ZN3lab4bits14popcount_shiftItEEjT_>:
40009f02:	87aa                	mv	a5,a0
40009f04:	4501                	li	a0,0
40009f06:	c799                	beqz	a5,40009f14 <_ZN3lab4bits14popcount_shiftItEEjT_+0x12>
40009f08:	0017f713          	andi	a4,a5,1
40009f0c:	8385                	srli	a5,a5,0x1
40009f0e:	953a                	add	a0,a0,a4
40009f10:	ffe5                	bnez	a5,40009f08 <_ZN3lab4bits14popcount_shiftItEEjT_+0x6>
40009f12:	8082                	ret
40009f14:	8082                	ret
