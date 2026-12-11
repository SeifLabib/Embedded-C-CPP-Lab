
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009e74 <_ZN3lab4bits14popcount_naiveIhEEjT_>:
40009e74:	4781                	li	a5,0
40009e76:	4681                	li	a3,0
40009e78:	4621                	li	a2,8
40009e7a:	40f55733          	sra	a4,a0,a5
40009e7e:	8b05                	andi	a4,a4,1
40009e80:	0785                	addi	a5,a5,1
40009e82:	96ba                	add	a3,a3,a4
40009e84:	fec79be3          	bne	a5,a2,40009e7a <_ZN3lab4bits14popcount_naiveIhEEjT_+0x6>
40009e88:	8536                	mv	a0,a3
40009e8a:	8082                	ret
