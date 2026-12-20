
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008c48 <_ZN3lab4bits12clz_popcountIhEEjT_>:
40008c48:	00155793          	srli	a5,a0,0x1
40008c4c:	8d5d                	or	a0,a0,a5
40008c4e:	00255793          	srli	a5,a0,0x2
40008c52:	8d5d                	or	a0,a0,a5
40008c54:	00455793          	srli	a5,a0,0x4
40008c58:	8d5d                	or	a0,a0,a5
40008c5a:	00155793          	srli	a5,a0,0x1
40008c5e:	0557f793          	andi	a5,a5,85
40008c62:	8d1d                	sub	a0,a0,a5
40008c64:	00255793          	srli	a5,a0,0x2
40008c68:	0337f793          	andi	a5,a5,51
40008c6c:	03357513          	andi	a0,a0,51
40008c70:	953e                	add	a0,a0,a5
40008c72:	00455793          	srli	a5,a0,0x4
40008c76:	953e                	add	a0,a0,a5
40008c78:	893d                	andi	a0,a0,15
40008c7a:	47a1                	li	a5,8
40008c7c:	40a78533          	sub	a0,a5,a0
40008c80:	8082                	ret
