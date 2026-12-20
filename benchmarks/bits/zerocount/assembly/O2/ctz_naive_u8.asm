
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400085ca <_ZN3lab4bits9ctz_naiveIhEEjT_>:
400085ca:	47a1                	li	a5,8
400085cc:	c911                	beqz	a0,400085e0 <_ZN3lab4bits9ctz_naiveIhEEjT_+0x16>
400085ce:	4781                	li	a5,0
400085d0:	46a1                	li	a3,8
400085d2:	40f55733          	sra	a4,a0,a5
400085d6:	8b05                	andi	a4,a4,1
400085d8:	e701                	bnez	a4,400085e0 <_ZN3lab4bits9ctz_naiveIhEEjT_+0x16>
400085da:	0785                	addi	a5,a5,1
400085dc:	fed79be3          	bne	a5,a3,400085d2 <_ZN3lab4bits9ctz_naiveIhEEjT_+0x8>
400085e0:	853e                	mv	a0,a5
400085e2:	8082                	ret
