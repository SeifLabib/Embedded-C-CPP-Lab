
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009214 <lab_memcpy_simd>:

    const size_t alignment = 16;
    const uintptr_t mask = alignment - 1;

    // Small copies or incompatible relative alignment.
    if (n < alignment ||
40009214:	47bd                	li	a5,15
40009216:	04c7f963          	bgeu	a5,a2,40009268 <lab_memcpy_simd+0x54>
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
4000921a:	00b547b3          	xor	a5,a0,a1
4000921e:	8bbd                	andi	a5,a5,15
40009220:	8e2e                	mv	t3,a1
    if (n < alignment ||
40009222:	e3b9                	bnez	a5,40009268 <lab_memcpy_simd+0x54>
        return lab_memcpy_word(dest, src, n);
    }

    // Stage 1: Calculate and copy the alignment prefix.
    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;
40009224:	40a008b3          	neg	a7,a0
{
40009228:	7179                	addi	sp,sp,-48
    size_t prefix =
4000922a:	00f8f893          	andi	a7,a7,15
    for (size_t i = 0; i < prefix; i++)
    {
        *d++ = *s++;
    }

    n -= prefix;
4000922e:	411606b3          	sub	a3,a2,a7
{
40009232:	d606                	sw	ra,44(sp)
40009234:	882a                	mv	a6,a0

    // Stage 2: Calculate full blocks and remainder.
    size_t blocks = n / alignment;
    size_t remainder = n % alignment;
40009236:	00f6f313          	andi	t1,a3,15
    size_t blocks = n / alignment;
4000923a:	0046d613          	srli	a2,a3,0x4
    for (size_t i = 0; i < prefix; i++)
4000923e:	02088763          	beqz	a7,4000926c <lab_memcpy_simd+0x58>
40009242:	9546                	add	a0,a0,a7
    unsigned char *d = (unsigned char *)dest;
40009244:	87c2                	mv	a5,a6
        *d++ = *s++;
40009246:	0005c703          	lbu	a4,0(a1)
4000924a:	0785                	addi	a5,a5,1
4000924c:	0585                	addi	a1,a1,1
4000924e:	fee78fa3          	sb	a4,-1(a5)
    for (size_t i = 0; i < prefix; i++)
40009252:	fea79ae3          	bne	a5,a0,40009246 <lab_memcpy_simd+0x32>
40009256:	011e05b3          	add	a1,t3,a7

    if (blocks > 0)
4000925a:	ea11                	bnez	a2,4000926e <lab_memcpy_simd+0x5a>
    {
        lab_simd_copy_blocks(d, s, blocks);
    }

    // Stage 3: Copy remaining bytes only if necessary.
    if (remainder > 0)
4000925c:	02031763          	bnez	t1,4000928a <lab_memcpy_simd+0x76>
            remainder
        );
    }

    return dest;
}
40009260:	50b2                	lw	ra,44(sp)
40009262:	8542                	mv	a0,a6
40009264:	6145                	addi	sp,sp,48
40009266:	8082                	ret
        return lab_memcpy_word(dest, src, n);
40009268:	dc1ff06f          	j	40009028 <lab_memcpy_word>
    unsigned char *d = (unsigned char *)dest;
4000926c:	87aa                	mv	a5,a0
        lab_simd_copy_blocks(d, s, blocks);
4000926e:	853e                	mv	a0,a5
40009270:	ce42                	sw	a6,28(sp)
40009272:	cc36                	sw	a3,24(sp)
40009274:	ca1a                	sw	t1,20(sp)
40009276:	c82e                	sw	a1,16(sp)
40009278:	c63e                	sw	a5,12(sp)
4000927a:	2ab9                	jal	400093d8 <lab_simd_copy_blocks>
4000927c:	4352                	lw	t1,20(sp)
4000927e:	4872                	lw	a6,28(sp)
40009280:	46e2                	lw	a3,24(sp)
40009282:	45c2                	lw	a1,16(sp)
40009284:	47b2                	lw	a5,12(sp)
    if (remainder > 0)
40009286:	fc030de3          	beqz	t1,40009260 <lab_memcpy_simd+0x4c>
        size_t copied = n - remainder;
4000928a:	406686b3          	sub	a3,a3,t1
        lab_memcpy_word(
4000928e:	95b6                	add	a1,a1,a3
40009290:	00d78533          	add	a0,a5,a3
40009294:	861a                	mv	a2,t1
40009296:	c642                	sw	a6,12(sp)
40009298:	d91ff0ef          	jal	40009028 <lab_memcpy_word>
4000929c:	4832                	lw	a6,12(sp)
}
4000929e:	50b2                	lw	ra,44(sp)
400092a0:	8542                	mv	a0,a6
400092a2:	6145                	addi	sp,sp,48
400092a4:	8082                	ret
