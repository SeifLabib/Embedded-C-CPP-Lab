
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000845e <_ZN3lab4bits7ctz_lutImEEjT_>:
4000845e:	0ff57713          	zext.b	a4,a0
40008462:	87aa                	mv	a5,a0
40008464:	e315                	bnez	a4,40008488 <_ZN3lab4bits7ctz_lutImEEjT_+0x2a>
40008466:	00855713          	srli	a4,a0,0x8
4000846a:	0ff77693          	zext.b	a3,a4
4000846e:	ea8d                	bnez	a3,400084a0 <_ZN3lab4bits7ctz_lutImEEjT_+0x42>
40008470:	01055713          	srli	a4,a0,0x10
40008474:	0ff77693          	zext.b	a3,a4
40008478:	e69d                	bnez	a3,400084a6 <_ZN3lab4bits7ctz_lutImEEjT_+0x48>
4000847a:	01855793          	srli	a5,a0,0x18
4000847e:	46e1                	li	a3,24
40008480:	02000513          	li	a0,32
40008484:	e399                	bnez	a5,4000848a <_ZN3lab4bits7ctz_lutImEEjT_+0x2c>
40008486:	8082                	ret
40008488:	4681                	li	a3,0
4000848a:	40027737          	lui	a4,0x40027
4000848e:	e8070713          	addi	a4,a4,-384 # 40026e80 <_ZN3lab4bits9ctz_tableE>
40008492:	0ff7f793          	zext.b	a5,a5
40008496:	97ba                	add	a5,a5,a4
40008498:	0007c503          	lbu	a0,0(a5)
4000849c:	9536                	add	a0,a0,a3
4000849e:	8082                	ret
400084a0:	87ba                	mv	a5,a4
400084a2:	46a1                	li	a3,8
400084a4:	b7dd                	j	4000848a <_ZN3lab4bits7ctz_lutImEEjT_+0x2c>
400084a6:	87ba                	mv	a5,a4
400084a8:	46c1                	li	a3,16
400084aa:	b7c5                	j	4000848a <_ZN3lab4bits7ctz_lutImEEjT_+0x2c>
