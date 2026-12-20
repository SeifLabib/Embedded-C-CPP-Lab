
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400085e4 <_ZN3lab4bits7ctz_lutIhEEjT_>:
400085e4:	c909                	beqz	a0,400085f6 <_ZN3lab4bits7ctz_lutIhEEjT_+0x12>
400085e6:	400277b7          	lui	a5,0x40027
400085ea:	e8078793          	addi	a5,a5,-384 # 40026e80 <_ZN3lab4bits9ctz_tableE>
400085ee:	97aa                	add	a5,a5,a0
400085f0:	0007c503          	lbu	a0,0(a5)
400085f4:	8082                	ret
400085f6:	4521                	li	a0,8
400085f8:	8082                	ret
