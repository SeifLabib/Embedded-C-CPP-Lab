
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000864c <_ZN3lab4bits9ctz_naiveIyEEjT_>:
4000864c:	00b567b3          	or	a5,a0,a1
40008650:	cf85                	beqz	a5,40008688 <_ZN3lab4bits9ctz_naiveIyEEjT_+0x3c>
40008652:	4781                	li	a5,0
40008654:	00159893          	slli	a7,a1,0x1
40008658:	487d                	li	a6,31
4000865a:	04000313          	li	t1,64
4000865e:	a021                	j	40008666 <_ZN3lab4bits9ctz_naiveIyEEjT_+0x1a>
40008660:	0785                	addi	a5,a5,1
40008662:	02678163          	beq	a5,t1,40008684 <_ZN3lab4bits9ctz_naiveIyEEjT_+0x38>
40008666:	40f80733          	sub	a4,a6,a5
4000866a:	00f556b3          	srl	a3,a0,a5
4000866e:	00e89733          	sll	a4,a7,a4
40008672:	fe078613          	addi	a2,a5,-32
40008676:	96ba                	add	a3,a3,a4
40008678:	00064463          	bltz	a2,40008680 <_ZN3lab4bits9ctz_naiveIyEEjT_+0x34>
4000867c:	00c5d6b3          	srl	a3,a1,a2
40008680:	8a85                	andi	a3,a3,1
40008682:	def9                	beqz	a3,40008660 <_ZN3lab4bits9ctz_naiveIyEEjT_+0x14>
40008684:	853e                	mv	a0,a5
40008686:	8082                	ret
40008688:	04000793          	li	a5,64
4000868c:	853e                	mv	a0,a5
4000868e:	8082                	ret
