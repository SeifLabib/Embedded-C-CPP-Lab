
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008990 <_ZN3lab4bits10clz_binaryIhEEjT_>:
40008990:	87aa                	mv	a5,a0
40008992:	c905                	beqz	a0,400089c2 <_ZN3lab4bits10clz_binaryIhEEjT_+0x32>
40008994:	40455713          	srai	a4,a0,0x4
40008998:	4511                	li	a0,4
4000899a:	c701                	beqz	a4,400089a2 <_ZN3lab4bits10clz_binaryIhEEjT_+0x12>
4000899c:	0ff77793          	zext.b	a5,a4
400089a0:	4501                	li	a0,0
400089a2:	4027d713          	srai	a4,a5,0x2
400089a6:	e719                	bnez	a4,400089b4 <_ZN3lab4bits10clz_binaryIhEEjT_+0x24>
400089a8:	8785                	srai	a5,a5,0x1
400089aa:	0017b793          	seqz	a5,a5
400089ae:	0509                	addi	a0,a0,2
400089b0:	953e                	add	a0,a0,a5
400089b2:	8082                	ret
400089b4:	0ff77793          	zext.b	a5,a4
400089b8:	8785                	srai	a5,a5,0x1
400089ba:	0017b793          	seqz	a5,a5
400089be:	953e                	add	a0,a0,a5
400089c0:	8082                	ret
400089c2:	4521                	li	a0,8
400089c4:	8082                	ret
