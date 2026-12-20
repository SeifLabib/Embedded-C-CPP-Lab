
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008a10 <_ZN3lab4bits10clz_binaryIyEEjT_>:
40008a10:	00b567b3          	or	a5,a0,a1
40008a14:	832a                	mv	t1,a0
40008a16:	cba9                	beqz	a5,40008a68 <_ZN3lab4bits10clz_binaryIyEEjT_+0x58>
40008a18:	4819                	li	a6,6
40008a1a:	4501                	li	a0,0
40008a1c:	02000793          	li	a5,32
40008a20:	4e7d                	li	t3,31
40008a22:	a031                	j	40008a2e <_ZN3lab4bits10clz_binaryIyEEjT_+0x1e>
40008a24:	187d                	addi	a6,a6,-1
40008a26:	953e                	add	a0,a0,a5
40008a28:	8385                	srli	a5,a5,0x1
40008a2a:	02080a63          	beqz	a6,40008a5e <_ZN3lab4bits10clz_binaryIyEEjT_+0x4e>
40008a2e:	00159713          	slli	a4,a1,0x1
40008a32:	40fe06b3          	sub	a3,t3,a5
40008a36:	fe078893          	addi	a7,a5,-32
40008a3a:	00f35633          	srl	a2,t1,a5
40008a3e:	00d71733          	sll	a4,a4,a3
40008a42:	0008cf63          	bltz	a7,40008a60 <_ZN3lab4bits10clz_binaryIyEEjT_+0x50>
40008a46:	0115d633          	srl	a2,a1,a7
40008a4a:	4701                	li	a4,0
40008a4c:	00e666b3          	or	a3,a2,a4
40008a50:	daf1                	beqz	a3,40008a24 <_ZN3lab4bits10clz_binaryIyEEjT_+0x14>
40008a52:	187d                	addi	a6,a6,-1
40008a54:	8332                	mv	t1,a2
40008a56:	85ba                	mv	a1,a4
40008a58:	8385                	srli	a5,a5,0x1
40008a5a:	fc081ae3          	bnez	a6,40008a2e <_ZN3lab4bits10clz_binaryIyEEjT_+0x1e>
40008a5e:	8082                	ret
40008a60:	963a                	add	a2,a2,a4
40008a62:	00f5d733          	srl	a4,a1,a5
40008a66:	b7dd                	j	40008a4c <_ZN3lab4bits10clz_binaryIyEEjT_+0x3c>
40008a68:	04000513          	li	a0,64
40008a6c:	8082                	ret
