
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009010 <lab_memcpy_ptr>:
void *lab_memcpy_ptr(void *dest, const void *src, size_t n)
{
    unsigned char *d = (unsigned char *)dest;
    const unsigned char *s = (const unsigned char *)src;

    while (n--)
40009010:	ca19                	beqz	a2,40009026 <lab_memcpy_ptr+0x16>
40009012:	962a                	add	a2,a2,a0
    unsigned char *d = (unsigned char *)dest;
40009014:	87aa                	mv	a5,a0
    {
        *d++ = *s++;
40009016:	0005c703          	lbu	a4,0(a1)
4000901a:	0785                	addi	a5,a5,1
4000901c:	0585                	addi	a1,a1,1
4000901e:	fee78fa3          	sb	a4,-1(a5)
    while (n--)
40009022:	fef61ae3          	bne	a2,a5,40009016 <lab_memcpy_ptr+0x6>
    }

    return dest;
}
40009026:	8082                	ret
