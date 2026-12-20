
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008b9a <_ZN3lab4bits9clz_naiveImEEjT_>:
40008b9a:	02000713          	li	a4,32
40008b9e:	cd19                	beqz	a0,40008bbc <_ZN3lab4bits9clz_naiveImEEjT_+0x22>
40008ba0:	4701                	li	a4,0
40008ba2:	46fd                	li	a3,31
40008ba4:	02000613          	li	a2,32
40008ba8:	a021                	j	40008bb0 <_ZN3lab4bits9clz_naiveImEEjT_+0x16>
40008baa:	0705                	addi	a4,a4,1
40008bac:	00c70863          	beq	a4,a2,40008bbc <_ZN3lab4bits9clz_naiveImEEjT_+0x22>
40008bb0:	40e687b3          	sub	a5,a3,a4
40008bb4:	00f557b3          	srl	a5,a0,a5
40008bb8:	8b85                	andi	a5,a5,1
40008bba:	dbe5                	beqz	a5,40008baa <_ZN3lab4bits9clz_naiveImEEjT_+0x10>
40008bbc:	853a                	mv	a0,a4
40008bbe:	8082                	ret
