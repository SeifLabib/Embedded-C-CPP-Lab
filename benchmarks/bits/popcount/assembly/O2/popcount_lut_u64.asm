
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009da2 <_ZN3lab4bits12popcount_lutIyEEjT_>:
40009da2:	40027837          	lui	a6,0x40027
40009da6:	8eaa                	mv	t4,a0
40009da8:	00159e13          	slli	t3,a1,0x1
40009dac:	d9080813          	addi	a6,a6,-624 # 40026d90 <_ZN3lab4bits14popcount_tableE>
40009db0:	4701                	li	a4,0
40009db2:	4501                	li	a0,0
40009db4:	437d                	li	t1,31
40009db6:	04000893          	li	a7,64
40009dba:	40e306b3          	sub	a3,t1,a4
40009dbe:	00eed7b3          	srl	a5,t4,a4
40009dc2:	00de16b3          	sll	a3,t3,a3
40009dc6:	fe070613          	addi	a2,a4,-32
40009dca:	97b6                	add	a5,a5,a3
40009dcc:	00064463          	bltz	a2,40009dd4 <_ZN3lab4bits12popcount_lutIyEEjT_+0x32>
40009dd0:	00c5d7b3          	srl	a5,a1,a2
40009dd4:	0ff7f793          	zext.b	a5,a5
40009dd8:	97c2                	add	a5,a5,a6
40009dda:	0007c783          	lbu	a5,0(a5)
40009dde:	0721                	addi	a4,a4,8
40009de0:	953e                	add	a0,a0,a5
40009de2:	fd171ce3          	bne	a4,a7,40009dba <_ZN3lab4bits12popcount_lutIyEEjT_+0x18>
40009de6:	8082                	ret
