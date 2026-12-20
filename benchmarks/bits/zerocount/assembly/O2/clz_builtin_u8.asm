
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008814 <_ZN3lab4bits11clz_builtinIhEEjT_>:
40008814:	c919                	beqz	a0,4000882a <_ZN3lab4bits11clz_builtinIhEEjT_+0x16>
40008816:	1141                	addi	sp,sp,-16
40008818:	c606                	sw	ra,12(sp)
4000881a:	0fbf8097          	auipc	ra,0xfbf8
4000881e:	f56080e7          	jalr	-170(ra) # 4fc00770 <__clzsi2>
40008822:	40b2                	lw	ra,12(sp)
40008824:	1521                	addi	a0,a0,-24
40008826:	0141                	addi	sp,sp,16
40008828:	8082                	ret
4000882a:	4521                	li	a0,8
4000882c:	8082                	ret
