
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009d1e <_ZN3lab4bits14popcount_naiveIyEEjT_>:
40009d1e:	8e2a                	mv	t3,a0
40009d20:	00159313          	slli	t1,a1,0x1
40009d24:	4781                	li	a5,0
40009d26:	4501                	li	a0,0
40009d28:	48fd                	li	a7,31
40009d2a:	04000813          	li	a6,64
40009d2e:	40f88733          	sub	a4,a7,a5
40009d32:	00fe56b3          	srl	a3,t3,a5
40009d36:	00e31733          	sll	a4,t1,a4
40009d3a:	fe078613          	addi	a2,a5,-32
40009d3e:	96ba                	add	a3,a3,a4
40009d40:	00064463          	bltz	a2,40009d48 <_ZN3lab4bits14popcount_naiveIyEEjT_+0x2a>
40009d44:	00c5d6b3          	srl	a3,a1,a2
40009d48:	8a85                	andi	a3,a3,1
40009d4a:	0785                	addi	a5,a5,1
40009d4c:	9536                	add	a0,a0,a3
40009d4e:	ff0790e3          	bne	a5,a6,40009d2e <_ZN3lab4bits14popcount_naiveIyEEjT_+0x10>
40009d52:	8082                	ret
