
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000854c <_ZN3lab4bits9clz_shiftIyEEjT_>:
4000854c:	00b56733          	or	a4,a0,a1
40008550:	87aa                	mv	a5,a0
40008552:	cf09                	beqz	a4,4000856c <_ZN3lab4bits9clz_shiftIyEEjT_+0x20>
40008554:	4501                	li	a0,0
40008556:	0005ce63          	bltz	a1,40008572 <_ZN3lab4bits9clz_shiftIyEEjT_+0x26>
4000855a:	01f7d713          	srli	a4,a5,0x1f
4000855e:	0586                	slli	a1,a1,0x1
40008560:	95ba                	add	a1,a1,a4
40008562:	0505                	addi	a0,a0,1
40008564:	0786                	slli	a5,a5,0x1
40008566:	fe05dae3          	bgez	a1,4000855a <_ZN3lab4bits9clz_shiftIyEEjT_+0xe>
4000856a:	8082                	ret
4000856c:	04000513          	li	a0,64
40008570:	8082                	ret
40008572:	8082                	ret
