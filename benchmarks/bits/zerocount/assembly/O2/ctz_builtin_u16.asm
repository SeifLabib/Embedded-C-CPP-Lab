
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008898 <_ZN3lab4bits11ctz_builtinItEEjT_>:
40008898:	c911                	beqz	a0,400088ac <_ZN3lab4bits11ctz_builtinItEEjT_+0x14>
4000889a:	1141                	addi	sp,sp,-16
4000889c:	c606                	sw	ra,12(sp)
4000889e:	0fbf8097          	auipc	ra,0xfbf8
400088a2:	ede080e7          	jalr	-290(ra) # 4fc0077c <__ctzsi2>
400088a6:	40b2                	lw	ra,12(sp)
400088a8:	0141                	addi	sp,sp,16
400088aa:	8082                	ret
400088ac:	4541                	li	a0,16
400088ae:	8082                	ret
