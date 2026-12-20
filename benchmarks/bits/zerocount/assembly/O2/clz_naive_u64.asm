
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008bc0 <_ZN3lab4bits9clz_naiveIyEEjT_>:
40008bc0:	00b567b3          	or	a5,a0,a1
40008bc4:	04000713          	li	a4,64
40008bc8:	cf95                	beqz	a5,40008c04 <_ZN3lab4bits9clz_naiveIyEEjT_+0x44>
40008bca:	4701                	li	a4,0
40008bcc:	03f00313          	li	t1,63
40008bd0:	00159893          	slli	a7,a1,0x1
40008bd4:	487d                	li	a6,31
40008bd6:	04000e13          	li	t3,64
40008bda:	a021                	j	40008be2 <_ZN3lab4bits9clz_naiveIyEEjT_+0x22>
40008bdc:	0705                	addi	a4,a4,1
40008bde:	03c70363          	beq	a4,t3,40008c04 <_ZN3lab4bits9clz_naiveIyEEjT_+0x44>
40008be2:	40e307b3          	sub	a5,t1,a4
40008be6:	40f806b3          	sub	a3,a6,a5
40008bea:	fe078613          	addi	a2,a5,-32
40008bee:	00d896b3          	sll	a3,a7,a3
40008bf2:	00f557b3          	srl	a5,a0,a5
40008bf6:	97b6                	add	a5,a5,a3
40008bf8:	00064463          	bltz	a2,40008c00 <_ZN3lab4bits9clz_naiveIyEEjT_+0x40>
40008bfc:	00c5d7b3          	srl	a5,a1,a2
40008c00:	8b85                	andi	a5,a5,1
40008c02:	dfe9                	beqz	a5,40008bdc <_ZN3lab4bits9clz_naiveIyEEjT_+0x1c>
40008c04:	853a                	mv	a0,a4
40008c06:	8082                	ret
