
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008848 <_ZN3lab4bits11clz_builtinImEEjT_>:
40008848:	c911                	beqz	a0,4000885c <_ZN3lab4bits11clz_builtinImEEjT_+0x14>
4000884a:	1141                	addi	sp,sp,-16
4000884c:	c606                	sw	ra,12(sp)
4000884e:	0fbf8097          	auipc	ra,0xfbf8
40008852:	f22080e7          	jalr	-222(ra) # 4fc00770 <__clzsi2>
40008856:	40b2                	lw	ra,12(sp)
40008858:	0141                	addi	sp,sp,16
4000885a:	8082                	ret
4000885c:	02000513          	li	a0,32
40008860:	8082                	ret
