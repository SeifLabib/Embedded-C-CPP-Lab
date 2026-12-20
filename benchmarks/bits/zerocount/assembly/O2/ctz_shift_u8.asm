
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008a6e <_ZN3lab4bits9ctz_shiftIhEEjT_>:
40008a6e:	87aa                	mv	a5,a0
40008a70:	c919                	beqz	a0,40008a86 <_ZN3lab4bits9ctz_shiftIhEEjT_+0x18>
40008a72:	00157713          	andi	a4,a0,1
40008a76:	4501                	li	a0,0
40008a78:	eb09                	bnez	a4,40008a8a <_ZN3lab4bits9ctz_shiftIhEEjT_+0x1c>
40008a7a:	8385                	srli	a5,a5,0x1
40008a7c:	0017f713          	andi	a4,a5,1
40008a80:	0505                	addi	a0,a0,1
40008a82:	df65                	beqz	a4,40008a7a <_ZN3lab4bits9ctz_shiftIhEEjT_+0xc>
40008a84:	8082                	ret
40008a86:	4521                	li	a0,8
40008a88:	8082                	ret
40008a8a:	8082                	ret
