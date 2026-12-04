
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40013c02 <lab_memcpy>:
    }
    return dest;
}

void *lab_memcpy(void *dest, const void *src, size_t n)
{
40013c02:	7179                	addi	sp,sp,-48
40013c04:	d606                	sw	ra,44(sp)
40013c06:	d422                	sw	s0,40(sp)
40013c08:	1800                	addi	s0,sp,48
40013c0a:	fca42e23          	sw	a0,-36(s0)
40013c0e:	fcb42c23          	sw	a1,-40(s0)
40013c12:	fcc42a23          	sw	a2,-44(s0)
    // Although in C, explicit casts from void * are optional, in C++ they are required.
    // C supports implicit conversions between void * and pointers to other object types.
    // Still I will use explicit casts
    unsigned char *d = (unsigned char *)dest;
40013c16:	fdc42783          	lw	a5,-36(s0)
40013c1a:	fef42423          	sw	a5,-24(s0)
    const unsigned char *s = (const unsigned char *)src;
40013c1e:	fd842783          	lw	a5,-40(s0)
40013c22:	fef42223          	sw	a5,-28(s0)

    for (size_t i = 0; i < n; i++)
40013c26:	fe042623          	sw	zero,-20(s0)
40013c2a:	a025                	j	40013c52 <lab_memcpy+0x50>
    {
        d[i] = s[i];
40013c2c:	fe442703          	lw	a4,-28(s0)
40013c30:	fec42783          	lw	a5,-20(s0)
40013c34:	973e                	add	a4,a4,a5
40013c36:	fe842683          	lw	a3,-24(s0)
40013c3a:	fec42783          	lw	a5,-20(s0)
40013c3e:	97b6                	add	a5,a5,a3
40013c40:	00074703          	lbu	a4,0(a4)
40013c44:	00e78023          	sb	a4,0(a5)
    for (size_t i = 0; i < n; i++)
40013c48:	fec42783          	lw	a5,-20(s0)
40013c4c:	0785                	addi	a5,a5,1
40013c4e:	fef42623          	sw	a5,-20(s0)
40013c52:	fec42703          	lw	a4,-20(s0)
40013c56:	fd442783          	lw	a5,-44(s0)
40013c5a:	fcf769e3          	bltu	a4,a5,40013c2c <lab_memcpy+0x2a>
    }

    return dest;
40013c5e:	fdc42783          	lw	a5,-36(s0)
}
40013c62:	853e                	mv	a0,a5
40013c64:	50b2                	lw	ra,44(sp)
40013c66:	5422                	lw	s0,40(sp)
40013c68:	6145                	addi	sp,sp,48
40013c6a:	8082                	ret
