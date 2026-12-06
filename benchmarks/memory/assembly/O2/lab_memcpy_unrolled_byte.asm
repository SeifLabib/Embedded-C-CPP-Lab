
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400090d2 <lab_memcpy_unrolled_byte>:
    size_t i = 0;
    size_t unrolled_count = n / 4;
    // size_t remaining_count = n % 4;

    // Unrolled loop for copying 4 bytes at a time
    for (i = 0; i < unrolled_count * 4; i += 4)
400090d2:	ffc67893          	andi	a7,a2,-4
400090d6:	872e                	mv	a4,a1
400090d8:	87aa                	mv	a5,a0
400090da:	4681                	li	a3,0
400090dc:	02088763          	beqz	a7,4000910a <lab_memcpy_unrolled_byte+0x38>
    {
        d[i] = s[i];
400090e0:	00074803          	lbu	a6,0(a4)
    for (i = 0; i < unrolled_count * 4; i += 4)
400090e4:	0691                	addi	a3,a3,4
400090e6:	0711                	addi	a4,a4,4
        d[i] = s[i];
400090e8:	01078023          	sb	a6,0(a5)
        d[i + 1] = s[i + 1];
400090ec:	ffd74803          	lbu	a6,-3(a4)
    for (i = 0; i < unrolled_count * 4; i += 4)
400090f0:	0791                	addi	a5,a5,4
        d[i + 1] = s[i + 1];
400090f2:	ff078ea3          	sb	a6,-3(a5)
        d[i + 2] = s[i + 2];
400090f6:	ffe74803          	lbu	a6,-2(a4)
400090fa:	ff078f23          	sb	a6,-2(a5)
        d[i + 3] = s[i + 3];
400090fe:	fff74803          	lbu	a6,-1(a4)
40009102:	ff078fa3          	sb	a6,-1(a5)
    for (i = 0; i < unrolled_count * 4; i += 4)
40009106:	fd16ede3          	bltu	a3,a7,400090e0 <lab_memcpy_unrolled_byte+0xe>
    }

    // Copy any remaining bytes
    for (i = unrolled_count * 4; i < n; i++)
4000910a:	011587b3          	add	a5,a1,a7
4000910e:	01150733          	add	a4,a0,a7
40009112:	95b2                	add	a1,a1,a2
40009114:	00c8fb63          	bgeu	a7,a2,4000912a <lab_memcpy_unrolled_byte+0x58>
    {
        d[i] = s[i];
40009118:	0007c683          	lbu	a3,0(a5)
    for (i = unrolled_count * 4; i < n; i++)
4000911c:	0785                	addi	a5,a5,1
4000911e:	0705                	addi	a4,a4,1
        d[i] = s[i];
40009120:	fed70fa3          	sb	a3,-1(a4)
    for (i = unrolled_count * 4; i < n; i++)
40009124:	feb79ae3          	bne	a5,a1,40009118 <lab_memcpy_unrolled_byte+0x46>
    }

    return dest;
}
40009128:	8082                	ret
4000912a:	8082                	ret
