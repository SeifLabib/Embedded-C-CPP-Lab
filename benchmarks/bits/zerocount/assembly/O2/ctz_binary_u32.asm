
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008946 <_ZN3lab4bits10ctz_binaryImEEjT_>:
40008946:	86aa                	mv	a3,a0
40008948:	cd11                	beqz	a0,40008964 <_ZN3lab4bits10ctz_binaryImEEjT_+0x1e>
4000894a:	4715                	li	a4,5
4000894c:	4501                	li	a0,0
4000894e:	47c1                	li	a5,16
40008950:	00f69633          	sll	a2,a3,a5
40008954:	e611                	bnez	a2,40008960 <_ZN3lab4bits10ctz_binaryImEEjT_+0x1a>
40008956:	953e                	add	a0,a0,a5
40008958:	177d                	addi	a4,a4,-1
4000895a:	8385                	srli	a5,a5,0x1
4000895c:	fb75                	bnez	a4,40008950 <_ZN3lab4bits10ctz_binaryImEEjT_+0xa>
4000895e:	8082                	ret
40008960:	86b2                	mv	a3,a2
40008962:	bfdd                	j	40008958 <_ZN3lab4bits10ctz_binaryImEEjT_+0x12>
40008964:	02000513          	li	a0,32
40008968:	8082                	ret
