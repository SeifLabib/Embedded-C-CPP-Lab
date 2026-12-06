
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009294 <lab_memcpy>:
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    for (size_t i = 0; i < n; i++)
40009294:	4781                	li	a5,0
40009296:	00c79363          	bne	a5,a2,4000929c <lab_memcpy+0x8>
    {
        d[i] = s[i];
    }

    return dest;
}
4000929a:	8082                	ret
        d[i] = s[i];
4000929c:	00f58733          	add	a4,a1,a5
400092a0:	00074683          	lbu	a3,0(a4)
400092a4:	00f50733          	add	a4,a0,a5
    for (size_t i = 0; i < n; i++)
400092a8:	0785                	addi	a5,a5,1
        d[i] = s[i];
400092aa:	00d70023          	sb	a3,0(a4)
    for (size_t i = 0; i < n; i++)
400092ae:	b7e5                	j	40009296 <lab_memcpy+0x2>
