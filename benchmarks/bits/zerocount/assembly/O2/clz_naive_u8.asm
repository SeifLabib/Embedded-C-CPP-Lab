
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008c08 <_ZN3lab4bits9clz_naiveIhEEjT_>:
40008c08:	4721                	li	a4,8
40008c0a:	cd09                	beqz	a0,40008c24 <_ZN3lab4bits9clz_naiveIhEEjT_+0x1c>
40008c0c:	4701                	li	a4,0
40008c0e:	469d                	li	a3,7
40008c10:	4621                	li	a2,8
40008c12:	40e687b3          	sub	a5,a3,a4
40008c16:	40f557b3          	sra	a5,a0,a5
40008c1a:	8b85                	andi	a5,a5,1
40008c1c:	e781                	bnez	a5,40008c24 <_ZN3lab4bits9clz_naiveIhEEjT_+0x1c>
40008c1e:	0705                	addi	a4,a4,1
40008c20:	fec719e3          	bne	a4,a2,40008c12 <_ZN3lab4bits9clz_naiveIhEEjT_+0xa>
40008c24:	853a                	mv	a0,a4
40008c26:	8082                	ret
