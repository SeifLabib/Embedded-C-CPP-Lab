
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008c28 <_ZN3lab4bits9clz_naiveItEEjT_>:
40008c28:	4741                	li	a4,16
40008c2a:	cd09                	beqz	a0,40008c44 <_ZN3lab4bits9clz_naiveItEEjT_+0x1c>
40008c2c:	4701                	li	a4,0
40008c2e:	46bd                	li	a3,15
40008c30:	4641                	li	a2,16
40008c32:	40e687b3          	sub	a5,a3,a4
40008c36:	40f557b3          	sra	a5,a0,a5
40008c3a:	8b85                	andi	a5,a5,1
40008c3c:	e781                	bnez	a5,40008c44 <_ZN3lab4bits9clz_naiveItEEjT_+0x1c>
40008c3e:	0705                	addi	a4,a4,1
40008c40:	fec719e3          	bne	a4,a2,40008c32 <_ZN3lab4bits9clz_naiveItEEjT_+0xa>
40008c44:	853a                	mv	a0,a4
40008c46:	8082                	ret
