
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400089ea <_ZN3lab4bits10clz_binaryItEEjT_>:
400089ea:	86aa                	mv	a3,a0
400089ec:	c105                	beqz	a0,40008a0c <_ZN3lab4bits10clz_binaryItEEjT_+0x22>
400089ee:	4711                	li	a4,4
400089f0:	4501                	li	a0,0
400089f2:	47a1                	li	a5,8
400089f4:	40f6d633          	sra	a2,a3,a5
400089f8:	e611                	bnez	a2,40008a04 <_ZN3lab4bits10clz_binaryItEEjT_+0x1a>
400089fa:	953e                	add	a0,a0,a5
400089fc:	177d                	addi	a4,a4,-1
400089fe:	8385                	srli	a5,a5,0x1
40008a00:	fb75                	bnez	a4,400089f4 <_ZN3lab4bits10clz_binaryItEEjT_+0xa>
40008a02:	8082                	ret
40008a04:	01061693          	slli	a3,a2,0x10
40008a08:	82c1                	srli	a3,a3,0x10
40008a0a:	bfcd                	j	400089fc <_ZN3lab4bits10clz_binaryItEEjT_+0x12>
40008a0c:	4541                	li	a0,16
40008a0e:	8082                	ret
