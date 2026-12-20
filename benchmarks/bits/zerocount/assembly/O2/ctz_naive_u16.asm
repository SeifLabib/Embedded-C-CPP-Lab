
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400085fe <_ZN3lab4bits9ctz_naiveItEEjT_>:
400085fe:	47c1                	li	a5,16
40008600:	c911                	beqz	a0,40008614 <_ZN3lab4bits9ctz_naiveItEEjT_+0x16>
40008602:	4781                	li	a5,0
40008604:	46c1                	li	a3,16
40008606:	40f55733          	sra	a4,a0,a5
4000860a:	8b05                	andi	a4,a4,1
4000860c:	e701                	bnez	a4,40008614 <_ZN3lab4bits9ctz_naiveItEEjT_+0x16>
4000860e:	0785                	addi	a5,a5,1
40008610:	fed79be3          	bne	a5,a3,40008606 <_ZN3lab4bits9ctz_naiveItEEjT_+0x8>
40008614:	853e                	mv	a0,a5
40008616:	8082                	ret
