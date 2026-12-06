
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000b47a <lab_memcpy>:
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
4000b47a:	4781                	li	a5,0
4000b47c:	a811                	j	4000b490 <lab_memcpy+0x16>
    {
        d[i] = s[i];
4000b47e:	00f50733          	add	a4,a0,a5
4000b482:	00f586b3          	add	a3,a1,a5
4000b486:	0006c683          	lbu	a3,0(a3)
4000b48a:	00d70023          	sb	a3,0(a4)
    for (size_t i = 0; i < n; i++)
4000b48e:	0785                	addi	a5,a5,1
4000b490:	fec7e7e3          	bltu	a5,a2,4000b47e <lab_memcpy+0x4>
    }

    return dest;
}
4000b494:	8082                	ret
