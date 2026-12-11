
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009f8c <_ZN3lab4bits14popcount_naiveImEEjT_>:
40009f8c:	4781                	li	a5,0
40009f8e:	4681                	li	a3,0
40009f90:	02000613          	li	a2,32
40009f94:	00f55733          	srl	a4,a0,a5
40009f98:	8b05                	andi	a4,a4,1
40009f9a:	0785                	addi	a5,a5,1
40009f9c:	96ba                	add	a3,a3,a4
40009f9e:	fec79be3          	bne	a5,a2,40009f94 <_ZN3lab4bits14popcount_naiveImEEjT_+0x8>
40009fa2:	8536                	mv	a0,a3
40009fa4:	8082                	ret
