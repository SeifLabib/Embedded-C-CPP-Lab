
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40010458 <_ZN3lab4bits12ctz_debruijnEm>:
40010458:	1101                	addi	sp,sp,-32
4001045a:	ce06                	sw	ra,28(sp)
4001045c:	cc22                	sw	s0,24(sp)
4001045e:	1000                	addi	s0,sp,32
40010460:	fea42623          	sw	a0,-20(s0)
40010464:	fec42783          	lw	a5,-20(s0)
40010468:	e781                	bnez	a5,40010470 <_ZN3lab4bits12ctz_debruijnEm+0x18>
4001046a:	02000793          	li	a5,32
4001046e:	a805                	j	4001049e <_ZN3lab4bits12ctz_debruijnEm+0x46>
40010470:	fec42783          	lw	a5,-20(s0)
40010474:	40f00733          	neg	a4,a5
40010478:	fec42783          	lw	a5,-20(s0)
4001047c:	8f7d                	and	a4,a4,a5
4001047e:	077cb7b7          	lui	a5,0x77cb
40010482:	53178793          	addi	a5,a5,1329 # 77cb531 <CSR_UINTSTATUS+0x77ca880>
40010486:	02f707b3          	mul	a5,a4,a5
4001048a:	83ed                	srli	a5,a5,0x1b
4001048c:	85be                	mv	a1,a5
4001048e:	400387b7          	lui	a5,0x40038
40010492:	96078513          	addi	a0,a5,-1696 # 40037960 <_ZN3lab4bits14debruijn_tableE>
40010496:	24d9                	jal	4001075c <_ZNKSt5arrayIhLj32EEixEj>
40010498:	87aa                	mv	a5,a0
4001049a:	0007c783          	lbu	a5,0(a5)
4001049e:	853e                	mv	a0,a5
400104a0:	40f2                	lw	ra,28(sp)
400104a2:	4462                	lw	s0,24(sp)
400104a4:	6105                	addi	sp,sp,32
400104a6:	8082                	ret
