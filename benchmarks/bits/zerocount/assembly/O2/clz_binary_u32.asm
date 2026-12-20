
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008904 <_ZN3lab4bits10clz_binaryImEEjT_>:
40008904:	86aa                	mv	a3,a0
40008906:	cd11                	beqz	a0,40008922 <_ZN3lab4bits10clz_binaryImEEjT_+0x1e>
40008908:	4715                	li	a4,5
4000890a:	4501                	li	a0,0
4000890c:	47c1                	li	a5,16
4000890e:	00f6d633          	srl	a2,a3,a5
40008912:	e611                	bnez	a2,4000891e <_ZN3lab4bits10clz_binaryImEEjT_+0x1a>
40008914:	953e                	add	a0,a0,a5
40008916:	177d                	addi	a4,a4,-1
40008918:	8385                	srli	a5,a5,0x1
4000891a:	fb75                	bnez	a4,4000890e <_ZN3lab4bits10clz_binaryImEEjT_+0xa>
4000891c:	8082                	ret
4000891e:	86b2                	mv	a3,a2
40008920:	bfdd                	j	40008916 <_ZN3lab4bits10clz_binaryImEEjT_+0x12>
40008922:	02000513          	li	a0,32
40008926:	8082                	ret
