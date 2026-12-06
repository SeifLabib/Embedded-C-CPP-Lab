
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009c0e <lab_memcpy_ptr>:
    return dest;
}

void *lab_memcpy_ptr(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
40009c0e:	87aa                	mv	a5,a0
    const unsigned char *s = (const unsigned char *)src;

    while (n--)
40009c10:	a801                	j	40009c20 <lab_memcpy_ptr+0x12>
    {
        *d++ = *s++;
40009c12:	0005c683          	lbu	a3,0(a1)
40009c16:	00d78023          	sb	a3,0(a5)
40009c1a:	0585                	addi	a1,a1,1
40009c1c:	0785                	addi	a5,a5,1
    while (n--)
40009c1e:	863a                	mv	a2,a4
40009c20:	fff60713          	addi	a4,a2,-1
40009c24:	f67d                	bnez	a2,40009c12 <lab_memcpy_ptr+0x4>
    }

    return dest;
}
40009c26:	8082                	ret
