
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008690 <_ZN3lab4bits7ctz_lutIyEEjT_>:
40008690:	00159893          	slli	a7,a1,0x1
40008694:	4781                	li	a5,0
40008696:	487d                	li	a6,31
40008698:	04000313          	li	t1,64
4000869c:	40f806b3          	sub	a3,a6,a5
400086a0:	00f55733          	srl	a4,a0,a5
400086a4:	00d896b3          	sll	a3,a7,a3
400086a8:	fe078613          	addi	a2,a5,-32
400086ac:	9736                	add	a4,a4,a3
400086ae:	00064463          	bltz	a2,400086b6 <_ZN3lab4bits7ctz_lutIyEEjT_+0x26>
400086b2:	00c5d733          	srl	a4,a1,a2
400086b6:	0ff77713          	zext.b	a4,a4
400086ba:	e711                	bnez	a4,400086c6 <_ZN3lab4bits7ctz_lutIyEEjT_+0x36>
400086bc:	07a1                	addi	a5,a5,8
400086be:	fc679fe3          	bne	a5,t1,4000869c <_ZN3lab4bits7ctz_lutIyEEjT_+0xc>
400086c2:	853e                	mv	a0,a5
400086c4:	8082                	ret
400086c6:	400276b7          	lui	a3,0x40027
400086ca:	e8068693          	addi	a3,a3,-384 # 40026e80 <_ZN3lab4bits9ctz_tableE>
400086ce:	9736                	add	a4,a4,a3
400086d0:	00074703          	lbu	a4,0(a4)
400086d4:	97ba                	add	a5,a5,a4
400086d6:	853e                	mv	a0,a5
400086d8:	8082                	ret
