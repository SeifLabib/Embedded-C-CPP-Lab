
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009fce <_ZN3lab4bits12popcount_lutImEEjT_>:
40009fce:	40027637          	lui	a2,0x40027
40009fd2:	d9060613          	addi	a2,a2,-624 # 40026d90 <_ZN3lab4bits14popcount_tableE>
40009fd6:	4701                	li	a4,0
40009fd8:	4681                	li	a3,0
40009fda:	02000593          	li	a1,32
40009fde:	00e557b3          	srl	a5,a0,a4
40009fe2:	0ff7f793          	zext.b	a5,a5
40009fe6:	97b2                	add	a5,a5,a2
40009fe8:	0007c783          	lbu	a5,0(a5)
40009fec:	0721                	addi	a4,a4,8
40009fee:	96be                	add	a3,a3,a5
40009ff0:	feb717e3          	bne	a4,a1,40009fde <_ZN3lab4bits12popcount_lutImEEjT_+0x10>
40009ff4:	8536                	mv	a0,a3
40009ff6:	8082                	ret
