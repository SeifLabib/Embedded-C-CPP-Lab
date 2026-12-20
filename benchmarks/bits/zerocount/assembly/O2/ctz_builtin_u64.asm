
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400088ca <_ZN3lab4bits11ctz_builtinIyEEjT_>:
400088ca:	00b567b3          	or	a5,a0,a1
400088ce:	cb91                	beqz	a5,400088e2 <_ZN3lab4bits11ctz_builtinIyEEjT_+0x18>
400088d0:	1141                	addi	sp,sp,-16
400088d2:	c606                	sw	ra,12(sp)
400088d4:	0fbf8097          	auipc	ra,0xfbf8
400088d8:	ea4080e7          	jalr	-348(ra) # 4fc00778 <__ctzdi2>
400088dc:	40b2                	lw	ra,12(sp)
400088de:	0141                	addi	sp,sp,16
400088e0:	8082                	ret
400088e2:	04000513          	li	a0,64
400088e6:	8082                	ret
