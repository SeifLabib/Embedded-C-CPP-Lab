
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a012 <_ZN3lab4bits16popcount_builtinItEEjT_>:
4000a012:	1141                	addi	sp,sp,-16
4000a014:	c606                	sw	ra,12(sp)
4000a016:	0fbf7097          	auipc	ra,0xfbf7
4000a01a:	816080e7          	jalr	-2026(ra) # 4fc0082c <__popcountsi2>
4000a01e:	40b2                	lw	ra,12(sp)
4000a020:	0141                	addi	sp,sp,16
4000a022:	8082                	ret
