
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000896a <_ZN3lab4bits9clz_shiftIhEEjT_>:
4000896a:	87aa                	mv	a5,a0
4000896c:	cd19                	beqz	a0,4000898a <_ZN3lab4bits9clz_shiftIhEEjT_+0x20>
4000896e:	01851713          	slli	a4,a0,0x18
40008972:	8761                	srai	a4,a4,0x18
40008974:	4501                	li	a0,0
40008976:	00074c63          	bltz	a4,4000898e <_ZN3lab4bits9clz_shiftIhEEjT_+0x24>
4000897a:	0786                	slli	a5,a5,0x1
4000897c:	01879713          	slli	a4,a5,0x18
40008980:	8761                	srai	a4,a4,0x18
40008982:	0505                	addi	a0,a0,1
40008984:	fe075be3          	bgez	a4,4000897a <_ZN3lab4bits9clz_shiftIhEEjT_+0x10>
40008988:	8082                	ret
4000898a:	4521                	li	a0,8
4000898c:	8082                	ret
4000898e:	8082                	ret
