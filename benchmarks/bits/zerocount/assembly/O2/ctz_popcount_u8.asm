
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000878e <_ZN3lab4bits12ctz_popcountIhEEjT_>:
4000878e:	c905                	beqz	a0,400087be <_ZN3lab4bits12ctz_popcountIhEEjT_+0x30>
40008790:	40a007b3          	neg	a5,a0
40008794:	8d7d                	and	a0,a0,a5
40008796:	157d                	addi	a0,a0,-1
40008798:	0ff57513          	zext.b	a0,a0
4000879c:	00155793          	srli	a5,a0,0x1
400087a0:	0557f793          	andi	a5,a5,85
400087a4:	8d1d                	sub	a0,a0,a5
400087a6:	00255793          	srli	a5,a0,0x2
400087aa:	0337f793          	andi	a5,a5,51
400087ae:	03357513          	andi	a0,a0,51
400087b2:	953e                	add	a0,a0,a5
400087b4:	00455793          	srli	a5,a0,0x4
400087b8:	953e                	add	a0,a0,a5
400087ba:	893d                	andi	a0,a0,15
400087bc:	8082                	ret
400087be:	4521                	li	a0,8
400087c0:	8082                	ret
