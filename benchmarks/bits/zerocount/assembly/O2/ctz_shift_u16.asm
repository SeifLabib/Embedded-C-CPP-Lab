
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008acc <_ZN3lab4bits9ctz_shiftItEEjT_>:
40008acc:	87aa                	mv	a5,a0
40008ace:	c919                	beqz	a0,40008ae4 <_ZN3lab4bits9ctz_shiftItEEjT_+0x18>
40008ad0:	00157713          	andi	a4,a0,1
40008ad4:	4501                	li	a0,0
40008ad6:	eb09                	bnez	a4,40008ae8 <_ZN3lab4bits9ctz_shiftItEEjT_+0x1c>
40008ad8:	8385                	srli	a5,a5,0x1
40008ada:	0017f713          	andi	a4,a5,1
40008ade:	0505                	addi	a0,a0,1
40008ae0:	df65                	beqz	a4,40008ad8 <_ZN3lab4bits9ctz_shiftItEEjT_+0xc>
40008ae2:	8082                	ret
40008ae4:	4541                	li	a0,16
40008ae6:	8082                	ret
40008ae8:	8082                	ret
