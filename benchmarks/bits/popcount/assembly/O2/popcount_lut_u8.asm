
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009eb4 <_ZN3lab4bits12popcount_lutIhEEjT_>:
40009eb4:	400277b7          	lui	a5,0x40027
40009eb8:	d9078793          	addi	a5,a5,-624 # 40026d90 <_ZN3lab4bits14popcount_tableE>
40009ebc:	97aa                	add	a5,a5,a0
40009ebe:	0007c503          	lbu	a0,0(a5)
40009ec2:	8082                	ret
