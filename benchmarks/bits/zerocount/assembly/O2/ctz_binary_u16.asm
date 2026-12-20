
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008aea <_ZN3lab4bits10ctz_binaryItEEjT_>:
40008aea:	862a                	mv	a2,a0
40008aec:	c105                	beqz	a0,40008b0c <_ZN3lab4bits10ctz_binaryItEEjT_+0x22>
40008aee:	4691                	li	a3,4
40008af0:	4501                	li	a0,0
40008af2:	4721                	li	a4,8
40008af4:	00e617b3          	sll	a5,a2,a4
40008af8:	07c2                	slli	a5,a5,0x10
40008afa:	83c1                	srli	a5,a5,0x10
40008afc:	e791                	bnez	a5,40008b08 <_ZN3lab4bits10ctz_binaryItEEjT_+0x1e>
40008afe:	953a                	add	a0,a0,a4
40008b00:	16fd                	addi	a3,a3,-1
40008b02:	8305                	srli	a4,a4,0x1
40008b04:	fae5                	bnez	a3,40008af4 <_ZN3lab4bits10ctz_binaryItEEjT_+0xa>
40008b06:	8082                	ret
40008b08:	863e                	mv	a2,a5
40008b0a:	bfdd                	j	40008b00 <_ZN3lab4bits10ctz_binaryItEEjT_+0x16>
40008b0c:	4541                	li	a0,16
40008b0e:	8082                	ret
