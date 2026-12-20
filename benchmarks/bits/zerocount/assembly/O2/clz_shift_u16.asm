
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400089c6 <_ZN3lab4bits9clz_shiftItEEjT_>:
400089c6:	87aa                	mv	a5,a0
400089c8:	cd11                	beqz	a0,400089e4 <_ZN3lab4bits9clz_shiftItEEjT_+0x1e>
400089ca:	01051713          	slli	a4,a0,0x10
400089ce:	8741                	srai	a4,a4,0x10
400089d0:	4501                	li	a0,0
400089d2:	00074b63          	bltz	a4,400089e8 <_ZN3lab4bits9clz_shiftItEEjT_+0x22>
400089d6:	0786                	slli	a5,a5,0x1
400089d8:	01079713          	slli	a4,a5,0x10
400089dc:	0505                	addi	a0,a0,1
400089de:	fe075ce3          	bgez	a4,400089d6 <_ZN3lab4bits9clz_shiftItEEjT_+0x10>
400089e2:	8082                	ret
400089e4:	4541                	li	a0,16
400089e6:	8082                	ret
400089e8:	8082                	ret
