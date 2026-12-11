
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009d54 <_ZN3lab4bits14popcount_shiftIyEEjT_>:
40009d54:	00b56733          	or	a4,a0,a1
40009d58:	87aa                	mv	a5,a0
40009d5a:	4501                	li	a0,0
40009d5c:	cf19                	beqz	a4,40009d7a <_ZN3lab4bits14popcount_shiftIyEEjT_+0x26>
40009d5e:	01f59613          	slli	a2,a1,0x1f
40009d62:	0017d713          	srli	a4,a5,0x1
40009d66:	0017f693          	andi	a3,a5,1
40009d6a:	8185                	srli	a1,a1,0x1
40009d6c:	00e607b3          	add	a5,a2,a4
40009d70:	00b7e733          	or	a4,a5,a1
40009d74:	9536                	add	a0,a0,a3
40009d76:	f765                	bnez	a4,40009d5e <_ZN3lab4bits14popcount_shiftIyEEjT_+0xa>
40009d78:	8082                	ret
40009d7a:	8082                	ret
