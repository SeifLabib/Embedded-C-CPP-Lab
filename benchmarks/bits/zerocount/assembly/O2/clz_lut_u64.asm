
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008574 <_ZN3lab4bits7clz_lutIyEEjT_>:
40008574:	00159313          	slli	t1,a1,0x1
40008578:	03800693          	li	a3,56
4000857c:	4601                	li	a2,0
4000857e:	48fd                	li	a7,31
40008580:	4e21                	li	t3,8
40008582:	40d88733          	sub	a4,a7,a3
40008586:	00d557b3          	srl	a5,a0,a3
4000858a:	00e31733          	sll	a4,t1,a4
4000858e:	fe068813          	addi	a6,a3,-32
40008592:	97ba                	add	a5,a5,a4
40008594:	00084463          	bltz	a6,4000859c <_ZN3lab4bits7clz_lutIyEEjT_+0x28>
40008598:	0105d7b3          	srl	a5,a1,a6
4000859c:	0ff7f793          	zext.b	a5,a5
400085a0:	eb81                	bnez	a5,400085b0 <_ZN3lab4bits7clz_lutIyEEjT_+0x3c>
400085a2:	0605                	addi	a2,a2,1
400085a4:	16e1                	addi	a3,a3,-8
400085a6:	fdc61ee3          	bne	a2,t3,40008582 <_ZN3lab4bits7clz_lutIyEEjT_+0xe>
400085aa:	04000513          	li	a0,64
400085ae:	8082                	ret
400085b0:	40027737          	lui	a4,0x40027
400085b4:	f8070713          	addi	a4,a4,-128 # 40026f80 <_ZN3lab4bits9clz_tableE>
400085b8:	97ba                	add	a5,a5,a4
400085ba:	0007c783          	lbu	a5,0(a5)
400085be:	060e                	slli	a2,a2,0x3
400085c0:	00f60533          	add	a0,a2,a5
400085c4:	8082                	ret
