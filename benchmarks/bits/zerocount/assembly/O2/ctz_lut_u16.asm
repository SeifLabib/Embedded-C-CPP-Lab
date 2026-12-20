
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008618 <_ZN3lab4bits7ctz_lutItEEjT_>:
40008618:	0ff57793          	zext.b	a5,a0
4000861c:	e385                	bnez	a5,4000863c <_ZN3lab4bits7ctz_lutItEEjT_+0x24>
4000861e:	40855793          	srai	a5,a0,0x8
40008622:	4541                	li	a0,16
40008624:	e391                	bnez	a5,40008628 <_ZN3lab4bits7ctz_lutItEEjT_+0x10>
40008626:	8082                	ret
40008628:	46a1                	li	a3,8
4000862a:	40027737          	lui	a4,0x40027
4000862e:	e8070713          	addi	a4,a4,-384 # 40026e80 <_ZN3lab4bits9ctz_tableE>
40008632:	97ba                	add	a5,a5,a4
40008634:	0007c503          	lbu	a0,0(a5)
40008638:	9536                	add	a0,a0,a3
4000863a:	8082                	ret
4000863c:	0ff57793          	zext.b	a5,a0
40008640:	4681                	li	a3,0
40008642:	b7e5                	j	4000862a <_ZN3lab4bits7ctz_lutItEEjT_+0x12>
