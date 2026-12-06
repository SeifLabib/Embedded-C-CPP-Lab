
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400092a6 <lab_memcpy_simd_unrolled>:
    const size_t alignment = 16;
    const size_t block_size = 4 * alignment;
    const uintptr_t mask = alignment - 1;

    // Small copies or incompatible relative alignment.
    if (n < alignment ||
400092a6:	47bd                	li	a5,15
400092a8:	04c7fa63          	bgeu	a5,a2,400092fc <lab_memcpy_simd_unrolled+0x56>
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
400092ac:	00b547b3          	xor	a5,a0,a1
400092b0:	8bbd                	andi	a5,a5,15
400092b2:	88ae                	mv	a7,a1
    if (n < alignment ||
400092b4:	e7a1                	bnez	a5,400092fc <lab_memcpy_simd_unrolled+0x56>
{
400092b6:	7179                	addi	sp,sp,-48
        return lab_memcpy_word(dest, src, n);
    }

    // Stage 1: Calculate and copy the alignment prefix.
    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;
400092b8:	40a00833          	neg	a6,a0
{
400092bc:	d606                	sw	ra,44(sp)
    size_t prefix =
400092be:	00f87813          	andi	a6,a6,15

    for (size_t i = 0; i < prefix; i++)
400092c2:	06080b63          	beqz	a6,40009338 <lab_memcpy_simd_unrolled+0x92>
400092c6:	010506b3          	add	a3,a0,a6
    unsigned char *d = (unsigned char *)dest;
400092ca:	87aa                	mv	a5,a0
    {
        *d++ = *s++;
400092cc:	0005c703          	lbu	a4,0(a1)
400092d0:	0785                	addi	a5,a5,1
400092d2:	0585                	addi	a1,a1,1
400092d4:	fee78fa3          	sb	a4,-1(a5)
    for (size_t i = 0; i < prefix; i++)
400092d8:	fed79ae3          	bne	a5,a3,400092cc <lab_memcpy_simd_unrolled+0x26>
400092dc:	010885b3          	add	a1,a7,a6
    }

    n -= prefix;
400092e0:	41060733          	sub	a4,a2,a6

    // Stage 2: Calculate full blocks and remainder.
    size_t blocks = n / block_size;
400092e4:	00675613          	srli	a2,a4,0x6
400092e8:	86aa                	mv	a3,a0
    size_t remainder = n % block_size;
400092ea:	03f77813          	andi	a6,a4,63

    if (blocks > 0)
400092ee:	ea09                	bnez	a2,40009300 <lab_memcpy_simd_unrolled+0x5a>
    {
        lab_simd_copy_blocks_unrolled(d, s, blocks);
    }

    // Stage 3: Copy remaining bytes only if necessary.
    if (remainder > 0)
400092f0:	02081663          	bnez	a6,4000931c <lab_memcpy_simd_unrolled+0x76>
            remainder
        );
    }

    return dest;
}
400092f4:	50b2                	lw	ra,44(sp)
400092f6:	8536                	mv	a0,a3
400092f8:	6145                	addi	sp,sp,48
400092fa:	8082                	ret
        return lab_memcpy_word(dest, src, n);
400092fc:	d2dff06f          	j	40009028 <lab_memcpy_word>
40009300:	ce2a                	sw	a0,28(sp)
        lab_simd_copy_blocks_unrolled(d, s, blocks);
40009302:	853e                	mv	a0,a5
40009304:	cc42                	sw	a6,24(sp)
40009306:	ca3a                	sw	a4,20(sp)
40009308:	c82e                	sw	a1,16(sp)
4000930a:	c63e                	sw	a5,12(sp)
4000930c:	28f1                	jal	400093e8 <lab_simd_copy_blocks_unrolled>
4000930e:	4862                	lw	a6,24(sp)
40009310:	46f2                	lw	a3,28(sp)
40009312:	4752                	lw	a4,20(sp)
40009314:	45c2                	lw	a1,16(sp)
40009316:	47b2                	lw	a5,12(sp)
    if (remainder > 0)
40009318:	fc080ee3          	beqz	a6,400092f4 <lab_memcpy_simd_unrolled+0x4e>
        size_t copied = n - remainder;
4000931c:	41070733          	sub	a4,a4,a6
        lab_memcpy_word(
40009320:	95ba                	add	a1,a1,a4
40009322:	00e78533          	add	a0,a5,a4
40009326:	8642                	mv	a2,a6
40009328:	c636                	sw	a3,12(sp)
4000932a:	cffff0ef          	jal	40009028 <lab_memcpy_word>
4000932e:	46b2                	lw	a3,12(sp)
}
40009330:	50b2                	lw	ra,44(sp)
40009332:	8536                	mv	a0,a3
40009334:	6145                	addi	sp,sp,48
40009336:	8082                	ret
    unsigned char *d = (unsigned char *)dest;
40009338:	87aa                	mv	a5,a0
4000933a:	b75d                	j	400092e0 <lab_memcpy_simd_unrolled+0x3a>
