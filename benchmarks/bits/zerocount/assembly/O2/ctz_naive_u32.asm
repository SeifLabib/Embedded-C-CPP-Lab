
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000843e <_ZN3lab4bits9ctz_naiveImEEjT_>:
4000843e:	02000793          	li	a5,32
40008442:	cd01                	beqz	a0,4000845a <_ZN3lab4bits9ctz_naiveImEEjT_+0x1c>
40008444:	4781                	li	a5,0
40008446:	02000693          	li	a3,32
4000844a:	a021                	j	40008452 <_ZN3lab4bits9ctz_naiveImEEjT_+0x14>
4000844c:	0785                	addi	a5,a5,1
4000844e:	00d78663          	beq	a5,a3,4000845a <_ZN3lab4bits9ctz_naiveImEEjT_+0x1c>
40008452:	00f55733          	srl	a4,a0,a5
40008456:	8b05                	andi	a4,a4,1
40008458:	db75                	beqz	a4,4000844c <_ZN3lab4bits9ctz_naiveImEEjT_+0xe>
4000845a:	853e                	mv	a0,a5
4000845c:	8082                	ret
