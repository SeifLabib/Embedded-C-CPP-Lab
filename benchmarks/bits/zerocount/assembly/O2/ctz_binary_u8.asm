
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008a8c <_ZN3lab4bits10ctz_binaryIhEEjT_>:
40008a8c:	4721                	li	a4,8
40008a8e:	c115                	beqz	a0,40008ab2 <_ZN3lab4bits10ctz_binaryIhEEjT_+0x26>
40008a90:	00451693          	slli	a3,a0,0x4
40008a94:	0ff6f693          	zext.b	a3,a3
40008a98:	4701                	li	a4,0
40008a9a:	c28d                	beqz	a3,40008abc <_ZN3lab4bits10ctz_binaryIhEEjT_+0x30>
40008a9c:	00269793          	slli	a5,a3,0x2
40008aa0:	0ff7f793          	zext.b	a5,a5
40008aa4:	cb89                	beqz	a5,40008ab6 <_ZN3lab4bits10ctz_binaryIhEEjT_+0x2a>
40008aa6:	0786                	slli	a5,a5,0x1
40008aa8:	0ff7f793          	zext.b	a5,a5
40008aac:	0017b793          	seqz	a5,a5
40008ab0:	973e                	add	a4,a4,a5
40008ab2:	853a                	mv	a0,a4
40008ab4:	8082                	ret
40008ab6:	0709                	addi	a4,a4,2
40008ab8:	87b6                	mv	a5,a3
40008aba:	b7f5                	j	40008aa6 <_ZN3lab4bits10ctz_binaryIhEEjT_+0x1a>
40008abc:	86aa                	mv	a3,a0
40008abe:	00269793          	slli	a5,a3,0x2
40008ac2:	0ff7f793          	zext.b	a5,a5
40008ac6:	4711                	li	a4,4
40008ac8:	fff9                	bnez	a5,40008aa6 <_ZN3lab4bits10ctz_binaryIhEEjT_+0x1a>
40008aca:	b7f5                	j	40008ab6 <_ZN3lab4bits10ctz_binaryIhEEjT_+0x2a>
