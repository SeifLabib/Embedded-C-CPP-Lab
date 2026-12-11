
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009eea <_ZN3lab4bits14popcount_naiveItEEjT_>:
40009eea:	4781                	li	a5,0
40009eec:	4681                	li	a3,0
40009eee:	4641                	li	a2,16
40009ef0:	40f55733          	sra	a4,a0,a5
40009ef4:	8b05                	andi	a4,a4,1
40009ef6:	0785                	addi	a5,a5,1
40009ef8:	96ba                	add	a3,a3,a4
40009efa:	fec79be3          	bne	a5,a2,40009ef0 <_ZN3lab4bits14popcount_naiveItEEjT_+0x6>
40009efe:	8536                	mv	a0,a3
40009f00:	8082                	ret
