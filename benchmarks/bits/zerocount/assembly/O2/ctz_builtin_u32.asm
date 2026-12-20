
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400088b0 <_ZN3lab4bits11ctz_builtinImEEjT_>:
400088b0:	c911                	beqz	a0,400088c4 <_ZN3lab4bits11ctz_builtinImEEjT_+0x14>
400088b2:	1141                	addi	sp,sp,-16
400088b4:	c606                	sw	ra,12(sp)
400088b6:	0fbf8097          	auipc	ra,0xfbf8
400088ba:	ec6080e7          	jalr	-314(ra) # 4fc0077c <__ctzsi2>
400088be:	40b2                	lw	ra,12(sp)
400088c0:	0141                	addi	sp,sp,16
400088c2:	8082                	ret
400088c4:	02000513          	li	a0,32
400088c8:	8082                	ret
