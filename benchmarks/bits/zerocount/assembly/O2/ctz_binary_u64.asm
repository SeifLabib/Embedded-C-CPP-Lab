
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008b3c <_ZN3lab4bits10ctz_binaryIyEEjT_>:
40008b3c:	00b567b3          	or	a5,a0,a1
40008b40:	882a                	mv	a6,a0
40008b42:	cba9                	beqz	a5,40008b94 <_ZN3lab4bits10ctz_binaryIyEEjT_+0x58>
40008b44:	4899                	li	a7,6
40008b46:	4501                	li	a0,0
40008b48:	02000793          	li	a5,32
40008b4c:	4e7d                	li	t3,31
40008b4e:	a031                	j	40008b5a <_ZN3lab4bits10ctz_binaryIyEEjT_+0x1e>
40008b50:	18fd                	addi	a7,a7,-1
40008b52:	953e                	add	a0,a0,a5
40008b54:	8385                	srli	a5,a5,0x1
40008b56:	02088a63          	beqz	a7,40008b8a <_ZN3lab4bits10ctz_binaryIyEEjT_+0x4e>
40008b5a:	00185713          	srli	a4,a6,0x1
40008b5e:	40fe06b3          	sub	a3,t3,a5
40008b62:	fe078313          	addi	t1,a5,-32
40008b66:	00f59633          	sll	a2,a1,a5
40008b6a:	00d75733          	srl	a4,a4,a3
40008b6e:	00034f63          	bltz	t1,40008b8c <_ZN3lab4bits10ctz_binaryIyEEjT_+0x50>
40008b72:	00681633          	sll	a2,a6,t1
40008b76:	4701                	li	a4,0
40008b78:	00c766b3          	or	a3,a4,a2
40008b7c:	daf1                	beqz	a3,40008b50 <_ZN3lab4bits10ctz_binaryIyEEjT_+0x14>
40008b7e:	18fd                	addi	a7,a7,-1
40008b80:	883a                	mv	a6,a4
40008b82:	85b2                	mv	a1,a2
40008b84:	8385                	srli	a5,a5,0x1
40008b86:	fc089ae3          	bnez	a7,40008b5a <_ZN3lab4bits10ctz_binaryIyEEjT_+0x1e>
40008b8a:	8082                	ret
40008b8c:	963a                	add	a2,a2,a4
40008b8e:	00f81733          	sll	a4,a6,a5
40008b92:	b7dd                	j	40008b78 <_ZN3lab4bits10ctz_binaryIyEEjT_+0x3c>
40008b94:	04000513          	li	a0,64
40008b98:	8082                	ret
