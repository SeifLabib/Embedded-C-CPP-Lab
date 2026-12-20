
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008518 <_ZN3lab4bits7clz_lutItEEjT_>:
40008518:	40855793          	srai	a5,a0,0x8
4000851c:	872a                	mv	a4,a0
4000851e:	e38d                	bnez	a5,40008540 <_ZN3lab4bits7clz_lutItEEjT_+0x28>
40008520:	0ff57793          	zext.b	a5,a0
40008524:	4541                	li	a0,16
40008526:	e391                	bnez	a5,4000852a <_ZN3lab4bits7clz_lutItEEjT_+0x12>
40008528:	8082                	ret
4000852a:	87ba                	mv	a5,a4
4000852c:	46a1                	li	a3,8
4000852e:	40027737          	lui	a4,0x40027
40008532:	f8070713          	addi	a4,a4,-128 # 40026f80 <_ZN3lab4bits9clz_tableE>
40008536:	97ba                	add	a5,a5,a4
40008538:	0007c503          	lbu	a0,0(a5)
4000853c:	9536                	add	a0,a0,a3
4000853e:	8082                	ret
40008540:	4681                	li	a3,0
40008542:	b7f5                	j	4000852e <_ZN3lab4bits7clz_lutItEEjT_+0x16>
