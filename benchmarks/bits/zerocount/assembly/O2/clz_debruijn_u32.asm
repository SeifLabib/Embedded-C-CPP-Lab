
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400083ae <_ZN3lab4bits12clz_debruijnEm>:
400083ae:	c521                	beqz	a0,400083f6 <_ZN3lab4bits12clz_debruijnEm+0x48>
400083b0:	00155713          	srli	a4,a0,0x1
400083b4:	8f49                	or	a4,a4,a0
400083b6:	00275793          	srli	a5,a4,0x2
400083ba:	8fd9                	or	a5,a5,a4
400083bc:	0047d713          	srli	a4,a5,0x4
400083c0:	8f5d                	or	a4,a4,a5
400083c2:	00875793          	srli	a5,a4,0x8
400083c6:	8fd9                	or	a5,a5,a4
400083c8:	0107d713          	srli	a4,a5,0x10
400083cc:	8f5d                	or	a4,a4,a5
400083ce:	00175793          	srli	a5,a4,0x1
400083d2:	8fb9                	xor	a5,a5,a4
400083d4:	077cb737          	lui	a4,0x77cb
400083d8:	53170713          	addi	a4,a4,1329 # 77cb531 <CSR_UINTSTATUS+0x77ca880>
400083dc:	02e787b3          	mul	a5,a5,a4
400083e0:	40027737          	lui	a4,0x40027
400083e4:	e6070713          	addi	a4,a4,-416 # 40026e60 <_ZN3lab4bits14debruijn_tableE>
400083e8:	457d                	li	a0,31
400083ea:	83ed                	srli	a5,a5,0x1b
400083ec:	97ba                	add	a5,a5,a4
400083ee:	0007c783          	lbu	a5,0(a5)
400083f2:	8d1d                	sub	a0,a0,a5
400083f4:	8082                	ret
400083f6:	02000513          	li	a0,32
400083fa:	8082                	ret
