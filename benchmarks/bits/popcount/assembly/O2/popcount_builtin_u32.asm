
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a024 <_ZN3lab4bits16popcount_builtinImEEjT_>:
4000a024:	1141                	addi	sp,sp,-16
4000a026:	c606                	sw	ra,12(sp)
4000a028:	0fbf7097          	auipc	ra,0xfbf7
4000a02c:	804080e7          	jalr	-2044(ra) # 4fc0082c <__popcountsi2>
4000a030:	40b2                	lw	ra,12(sp)
4000a032:	0141                	addi	sp,sp,16
4000a034:	8082                	ret
