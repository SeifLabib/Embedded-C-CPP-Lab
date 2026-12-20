
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008862 <_ZN3lab4bits11clz_builtinIyEEjT_>:
40008862:	00b567b3          	or	a5,a0,a1
40008866:	cb91                	beqz	a5,4000887a <_ZN3lab4bits11clz_builtinIyEEjT_+0x18>
40008868:	1141                	addi	sp,sp,-16
4000886a:	c606                	sw	ra,12(sp)
4000886c:	0fbf8097          	auipc	ra,0xfbf8
40008870:	f00080e7          	jalr	-256(ra) # 4fc0076c <__clzdi2>
40008874:	40b2                	lw	ra,12(sp)
40008876:	0141                	addi	sp,sp,16
40008878:	8082                	ret
4000887a:	04000513          	li	a0,64
4000887e:	8082                	ret
