
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008ff8 <lab_memcpy>:
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
40008ff8:	ca19                	beqz	a2,4000900e <lab_memcpy+0x16>
40008ffa:	962e                	add	a2,a2,a1
40008ffc:	87aa                	mv	a5,a0
    {
        d[i] = s[i];
40008ffe:	0005c703          	lbu	a4,0(a1)
    for (size_t i = 0; i < n; i++)
40009002:	0585                	addi	a1,a1,1
40009004:	0785                	addi	a5,a5,1
        d[i] = s[i];
40009006:	fee78fa3          	sb	a4,-1(a5)
    for (size_t i = 0; i < n; i++)
4000900a:	fec59ae3          	bne	a1,a2,40008ffe <lab_memcpy+0x6>
    }

    return dest;
}
4000900e:	8082                	ret
