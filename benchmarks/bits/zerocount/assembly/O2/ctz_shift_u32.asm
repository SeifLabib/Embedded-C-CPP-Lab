
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008928 <_ZN3lab4bits9ctz_shiftImEEjT_>:
40008928:	87aa                	mv	a5,a0
4000892a:	c909                	beqz	a0,4000893c <_ZN3lab4bits9ctz_shiftImEEjT_+0x14>
4000892c:	8905                	andi	a0,a0,1
4000892e:	e911                	bnez	a0,40008942 <_ZN3lab4bits9ctz_shiftImEEjT_+0x1a>
40008930:	8385                	srli	a5,a5,0x1
40008932:	0017f713          	andi	a4,a5,1
40008936:	0505                	addi	a0,a0,1
40008938:	df65                	beqz	a4,40008930 <_ZN3lab4bits9ctz_shiftImEEjT_+0x8>
4000893a:	8082                	ret
4000893c:	02000513          	li	a0,32
40008940:	8082                	ret
40008942:	4501                	li	a0,0
40008944:	8082                	ret
