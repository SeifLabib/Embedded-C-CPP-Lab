
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000933c <lab_memcpy_hybrid>:
    const unsigned char *s = (const unsigned char *)src;

    const size_t alignment = 16;
    const uintptr_t mask = alignment - 1;

    if (n < alignment ||
4000933c:	47bd                	li	a5,15
4000933e:	04c7f963          	bgeu	a5,a2,40009390 <lab_memcpy_hybrid+0x54>
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
40009342:	00b547b3          	xor	a5,a0,a1
40009346:	8bbd                	andi	a5,a5,15
40009348:	8e2e                	mv	t3,a1
    if (n < alignment ||
4000934a:	e3b9                	bnez	a5,40009390 <lab_memcpy_hybrid+0x54>
    {
        return memcpy(dest, src, n);
    }

    size_t prefix =
        (alignment - ((uintptr_t)d & mask)) & mask;
4000934c:	40a008b3          	neg	a7,a0
{
40009350:	7179                	addi	sp,sp,-48
    size_t prefix =
40009352:	00f8f893          	andi	a7,a7,15
    for (size_t i = 0; i < prefix; i++)
    {
        *d++ = *s++;
    }

    n -= prefix;
40009356:	411606b3          	sub	a3,a2,a7
{
4000935a:	d606                	sw	ra,44(sp)
4000935c:	882a                	mv	a6,a0

    size_t blocks = n / alignment;
    size_t remainder = n % alignment;
4000935e:	00f6f313          	andi	t1,a3,15
    size_t blocks = n / alignment;
40009362:	0046d613          	srli	a2,a3,0x4
    for (size_t i = 0; i < prefix; i++)
40009366:	02088963          	beqz	a7,40009398 <lab_memcpy_hybrid+0x5c>
4000936a:	9546                	add	a0,a0,a7
    unsigned char *d = (unsigned char *)dest;
4000936c:	87c2                	mv	a5,a6
        *d++ = *s++;
4000936e:	0005c703          	lbu	a4,0(a1)
40009372:	0785                	addi	a5,a5,1
40009374:	0585                	addi	a1,a1,1
40009376:	fee78fa3          	sb	a4,-1(a5)
    for (size_t i = 0; i < prefix; i++)
4000937a:	fea79ae3          	bne	a5,a0,4000936e <lab_memcpy_hybrid+0x32>
4000937e:	011e05b3          	add	a1,t3,a7

    if (blocks > 0)
40009382:	ee01                	bnez	a2,4000939a <lab_memcpy_hybrid+0x5e>
    {
        lab_simd_copy_blocks(d, s, blocks);
    }

    if (remainder > 0)
40009384:	02031963          	bnez	t1,400093b6 <lab_memcpy_hybrid+0x7a>
            remainder
        );
    }

    return dest;
}
40009388:	50b2                	lw	ra,44(sp)
4000938a:	8542                	mv	a0,a6
4000938c:	6145                	addi	sp,sp,48
4000938e:	8082                	ret
        return memcpy(dest, src, n);
40009390:	0fefd317          	auipc	t1,0xfefd
40009394:	cfc30067          	jr	-772(t1) # 4ff0608c <memcpy>
    unsigned char *d = (unsigned char *)dest;
40009398:	87aa                	mv	a5,a0
        lab_simd_copy_blocks(d, s, blocks);
4000939a:	853e                	mv	a0,a5
4000939c:	ce42                	sw	a6,28(sp)
4000939e:	cc36                	sw	a3,24(sp)
400093a0:	ca1a                	sw	t1,20(sp)
400093a2:	c82e                	sw	a1,16(sp)
400093a4:	c63e                	sw	a5,12(sp)
400093a6:	280d                	jal	400093d8 <lab_simd_copy_blocks>
400093a8:	4352                	lw	t1,20(sp)
400093aa:	4872                	lw	a6,28(sp)
400093ac:	46e2                	lw	a3,24(sp)
400093ae:	45c2                	lw	a1,16(sp)
400093b0:	47b2                	lw	a5,12(sp)
    if (remainder > 0)
400093b2:	fc030be3          	beqz	t1,40009388 <lab_memcpy_hybrid+0x4c>
        size_t copied = n - remainder;
400093b6:	406686b3          	sub	a3,a3,t1
        memcpy(
400093ba:	95b6                	add	a1,a1,a3
400093bc:	00d78533          	add	a0,a5,a3
400093c0:	861a                	mv	a2,t1
400093c2:	c642                	sw	a6,12(sp)
400093c4:	0fefd097          	auipc	ra,0xfefd
400093c8:	cc8080e7          	jalr	-824(ra) # 4ff0608c <memcpy>
400093cc:	4832                	lw	a6,12(sp)
}
400093ce:	50b2                	lw	ra,44(sp)
400093d0:	8542                	mv	a0,a6
400093d2:	6145                	addi	sp,sp,48
400093d4:	8082                	ret
