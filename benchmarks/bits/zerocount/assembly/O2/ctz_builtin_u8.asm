
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008880 <_ZN3lab4bits11ctz_builtinIhEEjT_>:
40008880:	c911                	beqz	a0,40008894 <_ZN3lab4bits11ctz_builtinIhEEjT_+0x14>
40008882:	1141                	addi	sp,sp,-16
40008884:	c606                	sw	ra,12(sp)
40008886:	0fbf8097          	auipc	ra,0xfbf8
4000888a:	ef6080e7          	jalr	-266(ra) # 4fc0077c <__ctzsi2>
4000888e:	40b2                	lw	ra,12(sp)
40008890:	0141                	addi	sp,sp,16
40008892:	8082                	ret
40008894:	4521                	li	a0,8
40008896:	8082                	ret
