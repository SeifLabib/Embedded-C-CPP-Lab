
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008b10 <_ZN3lab4bits9ctz_shiftIyEEjT_>:
40008b10:	00b56733          	or	a4,a0,a1
40008b14:	87aa                	mv	a5,a0
40008b16:	cf19                	beqz	a4,40008b34 <_ZN3lab4bits9ctz_shiftIyEEjT_+0x24>
40008b18:	00157713          	andi	a4,a0,1
40008b1c:	4501                	li	a0,0
40008b1e:	ef11                	bnez	a4,40008b3a <_ZN3lab4bits9ctz_shiftIyEEjT_+0x2a>
40008b20:	8385                	srli	a5,a5,0x1
40008b22:	01f59693          	slli	a3,a1,0x1f
40008b26:	0017f713          	andi	a4,a5,1
40008b2a:	0505                	addi	a0,a0,1
40008b2c:	97b6                	add	a5,a5,a3
40008b2e:	8185                	srli	a1,a1,0x1
40008b30:	db65                	beqz	a4,40008b20 <_ZN3lab4bits9ctz_shiftIyEEjT_+0x10>
40008b32:	8082                	ret
40008b34:	04000513          	li	a0,64
40008b38:	8082                	ret
40008b3a:	8082                	ret
