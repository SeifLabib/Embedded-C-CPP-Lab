
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400084fe <_ZN3lab4bits7clz_lutIhEEjT_>:
400084fe:	c909                	beqz	a0,40008510 <_ZN3lab4bits7clz_lutIhEEjT_+0x12>
40008500:	400277b7          	lui	a5,0x40027
40008504:	f8078793          	addi	a5,a5,-128 # 40026f80 <_ZN3lab4bits9clz_tableE>
40008508:	97aa                	add	a5,a5,a0
4000850a:	0007c503          	lbu	a0,0(a5)
4000850e:	8082                	ret
40008510:	4521                	li	a0,8
40008512:	8082                	ret
