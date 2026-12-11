
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009ec4 <_ZN3lab4bits13popcount_swarIhEEjT_>:
40009ec4:	00155793          	srli	a5,a0,0x1
40009ec8:	0557f793          	andi	a5,a5,85
40009ecc:	8d1d                	sub	a0,a0,a5
40009ece:	00255793          	srli	a5,a0,0x2
40009ed2:	0337f793          	andi	a5,a5,51
40009ed6:	03357513          	andi	a0,a0,51
40009eda:	953e                	add	a0,a0,a5
40009edc:	00455793          	srli	a5,a0,0x4
40009ee0:	953e                	add	a0,a0,a5
40009ee2:	893d                	andi	a0,a0,15
40009ee4:	8082                	ret
