
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000882e <_ZN3lab4bits11clz_builtinItEEjT_>:
4000882e:	c919                	beqz	a0,40008844 <_ZN3lab4bits11clz_builtinItEEjT_+0x16>
40008830:	1141                	addi	sp,sp,-16
40008832:	c606                	sw	ra,12(sp)
40008834:	0fbf8097          	auipc	ra,0xfbf8
40008838:	f3c080e7          	jalr	-196(ra) # 4fc00770 <__clzsi2>
4000883c:	40b2                	lw	ra,12(sp)
4000883e:	1541                	addi	a0,a0,-16
40008840:	0141                	addi	sp,sp,16
40008842:	8082                	ret
40008844:	4541                	li	a0,16
40008846:	8082                	ret
