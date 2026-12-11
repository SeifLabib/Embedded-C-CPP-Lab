
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009f2a <_ZN3lab4bits12popcount_lutItEEjT_>:
40009f2a:	400277b7          	lui	a5,0x40027
40009f2e:	0ff57713          	zext.b	a4,a0
40009f32:	d9078793          	addi	a5,a5,-624 # 40026d90 <_ZN3lab4bits14popcount_tableE>
40009f36:	8121                	srli	a0,a0,0x8
40009f38:	973e                	add	a4,a4,a5
40009f3a:	97aa                	add	a5,a5,a0
40009f3c:	0007c783          	lbu	a5,0(a5)
40009f40:	00074503          	lbu	a0,0(a4)
40009f44:	953e                	add	a0,a0,a5
40009f46:	8082                	ret
