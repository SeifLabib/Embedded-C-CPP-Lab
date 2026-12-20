
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008382 <_ZN3lab4bits12ctz_debruijnEm>:
40008382:	c11d                	beqz	a0,400083a8 <_ZN3lab4bits12ctz_debruijnEm+0x26>
40008384:	40a007b3          	neg	a5,a0
40008388:	077cb737          	lui	a4,0x77cb
4000838c:	8fe9                	and	a5,a5,a0
4000838e:	53170713          	addi	a4,a4,1329 # 77cb531 <CSR_UINTSTATUS+0x77ca880>
40008392:	02e787b3          	mul	a5,a5,a4
40008396:	40027737          	lui	a4,0x40027
4000839a:	e6070713          	addi	a4,a4,-416 # 40026e60 <_ZN3lab4bits14debruijn_tableE>
4000839e:	83ed                	srli	a5,a5,0x1b
400083a0:	97ba                	add	a5,a5,a4
400083a2:	0007c503          	lbu	a0,0(a5)
400083a6:	8082                	ret
400083a8:	02000513          	li	a0,32
400083ac:	8082                	ret
