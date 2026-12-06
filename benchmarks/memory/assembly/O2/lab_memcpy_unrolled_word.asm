
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000912c <lab_memcpy_unrolled_word>:

    const size_t word_size = sizeof(word_t);
    const uintptr_t mask = word_size - 1;

    // Small copies or incompatible relative alignment.
    if (n < word_size ||
4000912c:	478d                	li	a5,3
4000912e:	02c7f663          	bgeu	a5,a2,4000915a <lab_memcpy_unrolled_word+0x2e>
        (((uintptr_t)d ^ (uintptr_t)s) & mask) != 0)
40009132:	00a5c7b3          	xor	a5,a1,a0
40009136:	8b8d                	andi	a5,a5,3
    if (n < word_size ||
40009138:	e395                	bnez	a5,4000915c <lab_memcpy_unrolled_word+0x30>
    {
        return lab_memcpy_ptr(dest, src, n);
    }

    // Stage 1: Align both pointers.
    while (((uintptr_t)d & mask) != 0 && n > 0)
4000913a:	00357713          	andi	a4,a0,3
    unsigned char *d = (unsigned char *)dest;
4000913e:	87aa                	mv	a5,a0
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009140:	c761                	beqz	a4,40009208 <lab_memcpy_unrolled_word+0xdc>
    {
        *d++ = *s++;
40009142:	0005c683          	lbu	a3,0(a1)
40009146:	0785                	addi	a5,a5,1
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009148:	0037f713          	andi	a4,a5,3
        *d++ = *s++;
4000914c:	fed78fa3          	sb	a3,-1(a5)
40009150:	0585                	addi	a1,a1,1
        n--;
40009152:	167d                	addi	a2,a2,-1
    while (((uintptr_t)d & mask) != 0 && n > 0)
40009154:	cf19                	beqz	a4,40009172 <lab_memcpy_unrolled_word+0x46>
40009156:	f675                	bnez	a2,40009142 <lab_memcpy_unrolled_word+0x16>
40009158:	8082                	ret
    while (n--)
4000915a:	c655                	beqz	a2,40009206 <lab_memcpy_unrolled_word+0xda>
4000915c:	962e                	add	a2,a2,a1
{
4000915e:	87aa                	mv	a5,a0
        *d++ = *s++;
40009160:	0005c703          	lbu	a4,0(a1)
40009164:	0585                	addi	a1,a1,1
40009166:	0785                	addi	a5,a5,1
40009168:	fee78fa3          	sb	a4,-1(a5)
    while (n--)
4000916c:	fec59ae3          	bne	a1,a2,40009160 <lab_memcpy_unrolled_word+0x34>
40009170:	8082                	ret

    word_t *dw = (word_t *)d;
    const word_t *sw = (const word_t *)s;

    // Stage 2: Copy four words per iteration.
    while (n >= 4 * word_size)
40009172:	473d                	li	a4,15
40009174:	04c77663          	bgeu	a4,a2,400091c0 <lab_memcpy_unrolled_word+0x94>
40009178:	00465713          	srli	a4,a2,0x4
4000917c:	00471893          	slli	a7,a4,0x4
40009180:	fff70313          	addi	t1,a4,-1
40009184:	98be                	add	a7,a7,a5
    unsigned char *d = (unsigned char *)dest;
40009186:	86ae                	mv	a3,a1
40009188:	873e                	mv	a4,a5
    {
        dw[0] = sw[0];
4000918a:	0006a803          	lw	a6,0(a3)
        dw[1] = sw[1];
        dw[2] = sw[2];
        dw[3] = sw[3];

        dw += 4;
4000918e:	0741                	addi	a4,a4,16
        sw += 4;
40009190:	06c1                	addi	a3,a3,16
        dw[0] = sw[0];
40009192:	ff072823          	sw	a6,-16(a4)
        dw[1] = sw[1];
40009196:	ff46a803          	lw	a6,-12(a3)
4000919a:	ff072a23          	sw	a6,-12(a4)
        dw[2] = sw[2];
4000919e:	ff86a803          	lw	a6,-8(a3)
400091a2:	ff072c23          	sw	a6,-8(a4)
        dw[3] = sw[3];
400091a6:	ffc6a803          	lw	a6,-4(a3)
400091aa:	ff072e23          	sw	a6,-4(a4)
    while (n >= 4 * word_size)
400091ae:	fce89ee3          	bne	a7,a4,4000918a <lab_memcpy_unrolled_word+0x5e>
400091b2:	00431713          	slli	a4,t1,0x4
400091b6:	05c1                	addi	a1,a1,16
400091b8:	07c1                	addi	a5,a5,16
400091ba:	95ba                	add	a1,a1,a4
400091bc:	97ba                	add	a5,a5,a4
400091be:	8a3d                	andi	a2,a2,15
        n -= 4 * word_size;
    }

    // Stage 3: Copy remaining words.
    while (n >= word_size)
400091c0:	470d                	li	a4,3
400091c2:	02c77663          	bgeu	a4,a2,400091ee <lab_memcpy_unrolled_word+0xc2>
400091c6:	8e2e                	mv	t3,a1
400091c8:	833e                	mv	t1,a5
400091ca:	006608b3          	add	a7,a2,t1
400091ce:	480d                	li	a6,3
    {
        *dw++ = *sw++;
400091d0:	4194                	lw	a3,0(a1)
400091d2:	0791                	addi	a5,a5,4
    while (n >= word_size)
400091d4:	40f88733          	sub	a4,a7,a5
        *dw++ = *sw++;
400091d8:	fed7ae23          	sw	a3,-4(a5)
400091dc:	0591                	addi	a1,a1,4
    while (n >= word_size)
400091de:	fee869e3          	bltu	a6,a4,400091d0 <lab_memcpy_unrolled_word+0xa4>
400091e2:	ffc67793          	andi	a5,a2,-4
400091e6:	00fe05b3          	add	a1,t3,a5
400091ea:	8a0d                	andi	a2,a2,3
400091ec:	979a                	add	a5,a5,t1

    d = (unsigned char *)dw;
    s = (const unsigned char *)sw;

    // Stage 4: Copy remaining bytes.
    while (n > 0)
400091ee:	ca19                	beqz	a2,40009204 <lab_memcpy_unrolled_word+0xd8>
400091f0:	963e                	add	a2,a2,a5
    {
        *d++ = *s++;
400091f2:	0005c703          	lbu	a4,0(a1)
400091f6:	0785                	addi	a5,a5,1
400091f8:	0585                	addi	a1,a1,1
400091fa:	fee78fa3          	sb	a4,-1(a5)
    while (n > 0)
400091fe:	fec79ae3          	bne	a5,a2,400091f2 <lab_memcpy_unrolled_word+0xc6>
40009202:	8082                	ret
        n--;
    }

    return dest;
}
40009204:	8082                	ret
40009206:	8082                	ret
    while (n >= 4 * word_size)
40009208:	473d                	li	a4,15
    const unsigned char *s = (const unsigned char *)src;
4000920a:	8e2e                	mv	t3,a1
    unsigned char *d = (unsigned char *)dest;
4000920c:	832a                	mv	t1,a0
    while (n >= 4 * word_size)
4000920e:	f6c765e3          	bltu	a4,a2,40009178 <lab_memcpy_unrolled_word+0x4c>
40009212:	bf65                	j	400091ca <lab_memcpy_unrolled_word+0x9e>
