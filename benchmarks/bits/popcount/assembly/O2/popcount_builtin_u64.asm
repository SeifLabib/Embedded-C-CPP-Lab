
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a036 <_ZN3lab4bits16popcount_builtinIyEEjT_>:
4000a036:	1141                	addi	sp,sp,-16
4000a038:	c606                	sw	ra,12(sp)
4000a03a:	0fbf6097          	auipc	ra,0xfbf6
4000a03e:	7ee080e7          	jalr	2030(ra) # 4fc00828 <__popcountdi2>
4000a042:	40b2                	lw	ra,12(sp)
4000a044:	0141                	addi	sp,sp,16
4000a046:	8082                	ret
