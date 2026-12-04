
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a312 <lab_memcpy>:
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
4000a312:	ca19                	beqz	a2,4000a328 <lab_memcpy+0x16>
4000a314:	962e                	add	a2,a2,a1
4000a316:	87aa                	mv	a5,a0
    {
        d[i] = s[i];
4000a318:	0005c703          	lbu	a4,0(a1)
    for (size_t i = 0; i < n; i++)
4000a31c:	0585                	addi	a1,a1,1
4000a31e:	0785                	addi	a5,a5,1
        d[i] = s[i];
4000a320:	fee78fa3          	sb	a4,-1(a5)
    for (size_t i = 0; i < n; i++)
4000a324:	fec59ae3          	bne	a1,a2,4000a318 <lab_memcpy+0x6>
    }

    return dest;
}
4000a328:	8082                	ret
