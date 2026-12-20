
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40010dee <_ZN3lab4bits11ctz_builtinImEEjT_>:
40010dee:	7179                	addi	sp,sp,-48
40010df0:	d606                	sw	ra,44(sp)
40010df2:	d422                	sw	s0,40(sp)
40010df4:	1800                	addi	s0,sp,48
40010df6:	fca42e23          	sw	a0,-36(s0)
40010dfa:	02000793          	li	a5,32
40010dfe:	fef42623          	sw	a5,-20(s0)
40010e02:	fdc42783          	lw	a5,-36(s0)
40010e06:	e781                	bnez	a5,40010e0e <_ZN3lab4bits11ctz_builtinImEEjT_+0x20>
40010e08:	02000793          	li	a5,32
40010e0c:	a801                	j	40010e1c <_ZN3lab4bits11ctz_builtinImEEjT_+0x2e>
40010e0e:	fdc42503          	lw	a0,-36(s0)
40010e12:	0fbf0097          	auipc	ra,0xfbf0
40010e16:	96a080e7          	jalr	-1686(ra) # 4fc0077c <__ctzsi2>
40010e1a:	87aa                	mv	a5,a0
40010e1c:	853e                	mv	a0,a5
40010e1e:	50b2                	lw	ra,44(sp)
40010e20:	5422                	lw	s0,40(sp)
40010e22:	6145                	addi	sp,sp,48
40010e24:	8082                	ret
