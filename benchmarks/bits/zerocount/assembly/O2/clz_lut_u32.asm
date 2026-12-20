
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400083fc <_ZN3lab4bits7clz_lutImEEjT_>:
400083fc:	01855793          	srli	a5,a0,0x18
40008400:	872a                	mv	a4,a0
40008402:	ef89                	bnez	a5,4000841c <_ZN3lab4bits7clz_lutImEEjT_+0x20>
40008404:	01055793          	srli	a5,a0,0x10
40008408:	e785                	bnez	a5,40008430 <_ZN3lab4bits7clz_lutImEEjT_+0x34>
4000840a:	00855793          	srli	a5,a0,0x8
4000840e:	e795                	bnez	a5,4000843a <_ZN3lab4bits7clz_lutImEEjT_+0x3e>
40008410:	0ff57793          	zext.b	a5,a0
40008414:	02000513          	li	a0,32
40008418:	ef91                	bnez	a5,40008434 <_ZN3lab4bits7clz_lutImEEjT_+0x38>
4000841a:	8082                	ret
4000841c:	4681                	li	a3,0
4000841e:	40027737          	lui	a4,0x40027
40008422:	f8070713          	addi	a4,a4,-128 # 40026f80 <_ZN3lab4bits9clz_tableE>
40008426:	97ba                	add	a5,a5,a4
40008428:	0007c503          	lbu	a0,0(a5)
4000842c:	9536                	add	a0,a0,a3
4000842e:	8082                	ret
40008430:	46a1                	li	a3,8
40008432:	b7f5                	j	4000841e <_ZN3lab4bits7clz_lutImEEjT_+0x22>
40008434:	87ba                	mv	a5,a4
40008436:	46e1                	li	a3,24
40008438:	b7dd                	j	4000841e <_ZN3lab4bits7clz_lutImEEjT_+0x22>
4000843a:	46c1                	li	a3,16
4000843c:	b7cd                	j	4000841e <_ZN3lab4bits7clz_lutImEEjT_+0x22>
