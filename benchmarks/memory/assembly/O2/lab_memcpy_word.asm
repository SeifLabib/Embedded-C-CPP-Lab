
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009028 <lab_memcpy_word>:
    const unsigned char *s = (const unsigned char *)src;

    const uintptr_t mask = ALIGNMENT - 1;

    // Small buffers: avoid unnecessary setup.
    if (n < ALIGNMENT)
40009028:	478d                	li	a5,3
4000902a:	08c7f763          	bgeu	a5,a2,400090b8 <lab_memcpy_word+0x90>
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Different relative alignment: byte fallback.
    if (((uintptr_t)d & mask) != ((uintptr_t)s & mask))
4000902e:	00a5c7b3          	xor	a5,a1,a0
40009032:	8b8d                	andi	a5,a5,3
40009034:	e38d                	bnez	a5,40009056 <lab_memcpy_word+0x2e>
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Stage 1: Align both pointers.
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009036:	00357713          	andi	a4,a0,3
    unsigned char *d = (unsigned char *)dest;
4000903a:	87aa                	mv	a5,a0
    while (((uintptr_t)d & mask) != 0 && n > 0)
4000903c:	cb1d                	beqz	a4,40009072 <lab_memcpy_word+0x4a>
    {
        *d++ = *s++;
4000903e:	0005c683          	lbu	a3,0(a1)
40009042:	0785                	addi	a5,a5,1
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009044:	0037f713          	andi	a4,a5,3
        *d++ = *s++;
40009048:	fed78fa3          	sb	a3,-1(a5)
4000904c:	0585                	addi	a1,a1,1
        n--;
4000904e:	167d                	addi	a2,a2,-1
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009050:	cf11                	beqz	a4,4000906c <lab_memcpy_word+0x44>
40009052:	f675                	bnez	a2,4000903e <lab_memcpy_word+0x16>
40009054:	8082                	ret
    while (n--)
40009056:	962e                	add	a2,a2,a1
    unsigned char *d = (unsigned char *)dest;
40009058:	87aa                	mv	a5,a0
        *d++ = *s++;
4000905a:	0005c703          	lbu	a4,0(a1)
4000905e:	0585                	addi	a1,a1,1
40009060:	0785                	addi	a5,a5,1
40009062:	fee78fa3          	sb	a4,-1(a5)
    while (n--)
40009066:	fec59ae3          	bne	a1,a2,4000905a <lab_memcpy_word+0x32>
4000906a:	8082                	ret

    word_t *d_word = (word_t *)d;
    const word_t *s_word = (const word_t *)s;

    // Stage 2: Copy complete words.
    while (n >= sizeof(word_t))
4000906c:	470d                	li	a4,3
4000906e:	02c77a63          	bgeu	a4,a2,400090a2 <lab_memcpy_word+0x7a>
40009072:	00265713          	srli	a4,a2,0x2
40009076:	00271893          	slli	a7,a4,0x2
4000907a:	fff70313          	addi	t1,a4,-1
4000907e:	98ae                	add	a7,a7,a1
    unsigned char *d = (unsigned char *)dest;
40009080:	86be                	mv	a3,a5
40009082:	872e                	mv	a4,a1
    {
        *d_word++ = *s_word++;
40009084:	00072803          	lw	a6,0(a4)
40009088:	0711                	addi	a4,a4,4
4000908a:	0691                	addi	a3,a3,4
4000908c:	ff06ae23          	sw	a6,-4(a3)
    while (n >= sizeof(word_t))
40009090:	ff171ae3          	bne	a4,a7,40009084 <lab_memcpy_word+0x5c>
40009094:	00231713          	slli	a4,t1,0x2
40009098:	0791                	addi	a5,a5,4
4000909a:	0591                	addi	a1,a1,4
4000909c:	97ba                	add	a5,a5,a4
4000909e:	95ba                	add	a1,a1,a4
400090a0:	8a0d                	andi	a2,a2,3

    d = (unsigned char *)d_word;
    s = (const unsigned char *)s_word;

    // Stage 3: Copy remaining bytes.
    while (n > 0)
400090a2:	ca11                	beqz	a2,400090b6 <lab_memcpy_word+0x8e>
400090a4:	962e                	add	a2,a2,a1
    {
        *d++ = *s++;
400090a6:	0005c703          	lbu	a4,0(a1)
400090aa:	0585                	addi	a1,a1,1
400090ac:	0785                	addi	a5,a5,1
400090ae:	fee78fa3          	sb	a4,-1(a5)
    while (n > 0)
400090b2:	fec59ae3          	bne	a1,a2,400090a6 <lab_memcpy_word+0x7e>
        n--;
    }

    return dest;
}
400090b6:	8082                	ret
    while (n--)
400090b8:	00c586b3          	add	a3,a1,a2
    unsigned char *d = (unsigned char *)dest;
400090bc:	87aa                	mv	a5,a0
    while (n--)
400090be:	de65                	beqz	a2,400090b6 <lab_memcpy_word+0x8e>
        *d++ = *s++;
400090c0:	0005c703          	lbu	a4,0(a1)
400090c4:	0585                	addi	a1,a1,1
400090c6:	0785                	addi	a5,a5,1
400090c8:	fee78fa3          	sb	a4,-1(a5)
    while (n--)
400090cc:	fed59ae3          	bne	a1,a3,400090c0 <lab_memcpy_word+0x98>
400090d0:	8082                	ret
