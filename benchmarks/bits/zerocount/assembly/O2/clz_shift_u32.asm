
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400088e8 <_ZN3lab4bits9clz_shiftImEEjT_>:
400088e8:	87aa                	mv	a5,a0
400088ea:	c909                	beqz	a0,400088fc <_ZN3lab4bits9clz_shiftImEEjT_+0x14>
400088ec:	4501                	li	a0,0
400088ee:	0007ca63          	bltz	a5,40008902 <_ZN3lab4bits9clz_shiftImEEjT_+0x1a>
400088f2:	0786                	slli	a5,a5,0x1
400088f4:	0505                	addi	a0,a0,1
400088f6:	fe07dee3          	bgez	a5,400088f2 <_ZN3lab4bits9clz_shiftImEEjT_+0xa>
400088fa:	8082                	ret
400088fc:	02000513          	li	a0,32
40008900:	8082                	ret
40008902:	8082                	ret
