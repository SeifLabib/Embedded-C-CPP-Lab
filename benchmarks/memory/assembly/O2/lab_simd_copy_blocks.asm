
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400093d8 <lab_simd_copy_blocks>:
    .global lab_simd_copy_blocks
    .type lab_simd_copy_blocks, @function

lab_simd_copy_blocks:

    beqz a2, .Ldone
400093d8:	c619                	beqz	a2,400093e6 <lab_simd_copy_blocks+0xe>

.Lcopy:

    esp.vld.128.ip q0, a1, 16
400093da:	0201a23b          	esp.vld.128.ip	q0,a1,16
    esp.vst.128.ip q0, a0, 16
400093de:	8201223b          	esp.vst.128.ip	q0,a0,16

    addi a2, a2, -1
400093e2:	167d                	addi	a2,a2,-1
    bnez a2, .Lcopy
400093e4:	fa7d                	bnez	a2,400093da <lab_simd_copy_blocks+0x2>

.Ldone:

    ret
400093e6:	8082                	ret
