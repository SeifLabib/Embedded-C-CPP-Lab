
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a000 <_ZN3lab4bits16popcount_builtinIhEEjT_>:
4000a000:	1141                	addi	sp,sp,-16
4000a002:	c606                	sw	ra,12(sp)
4000a004:	0fbf7097          	auipc	ra,0xfbf7
4000a008:	828080e7          	jalr	-2008(ra) # 4fc0082c <__popcountsi2>
4000a00c:	40b2                	lw	ra,12(sp)
4000a00e:	0141                	addi	sp,sp,16
4000a010:	8082                	ret
