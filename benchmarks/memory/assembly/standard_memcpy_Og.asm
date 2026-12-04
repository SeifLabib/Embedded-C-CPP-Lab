
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

4ff06262 <memcpy>:
4ff06262:	478d                	li	a5,3
4ff06264:	00c506b3          	add	a3,a0,a2
4ff06268:	0ac7fa63          	bgeu	a5,a2,4ff0631c <memcpy+0xba>
4ff0626c:	00357713          	andi	a4,a0,3
4ff06270:	87aa                	mv	a5,a0
4ff06272:	e351                	bnez	a4,4ff062f6 <memcpy+0x94>
4ff06274:	ffc6f713          	andi	a4,a3,-4
4ff06278:	40f70833          	sub	a6,a4,a5
4ff0627c:	02000613          	li	a2,32
4ff06280:	01064e63          	blt	a2,a6,4ff0629c <memcpy+0x3a>
4ff06284:	00e7f963          	bgeu	a5,a4,4ff06296 <memcpy+0x34>
4ff06288:	4190                	lw	a2,0(a1)
4ff0628a:	0591                	addi	a1,a1,4
4ff0628c:	0791                	addi	a5,a5,4
4ff0628e:	fec7ae23          	sw	a2,-4(a5)
4ff06292:	fee7ebe3          	bltu	a5,a4,4ff06288 <memcpy+0x26>
4ff06296:	08d7e663          	bltu	a5,a3,4ff06322 <memcpy+0xc0>
4ff0629a:	8082                	ret
4ff0629c:	0005a803          	lw	a6,0(a1)
4ff062a0:	0045a883          	lw	a7,4(a1)
4ff062a4:	0085a303          	lw	t1,8(a1)
4ff062a8:	00c5ae03          	lw	t3,12(a1)
4ff062ac:	0105ae83          	lw	t4,16(a1)
4ff062b0:	0145af03          	lw	t5,20(a1)
4ff062b4:	0185af83          	lw	t6,24(a1)
4ff062b8:	01c5a283          	lw	t0,28(a1)
4ff062bc:	0205a383          	lw	t2,32(a1)
4ff062c0:	02478793          	addi	a5,a5,36
4ff062c4:	02458593          	addi	a1,a1,36
4ff062c8:	fd07ae23          	sw	a6,-36(a5)
4ff062cc:	ff17a023          	sw	a7,-32(a5)
4ff062d0:	fe67a223          	sw	t1,-28(a5)
4ff062d4:	ffc7a423          	sw	t3,-24(a5)
4ff062d8:	ffd7a623          	sw	t4,-20(a5)
4ff062dc:	ffe7a823          	sw	t5,-16(a5)
4ff062e0:	fff7aa23          	sw	t6,-12(a5)
4ff062e4:	fe57ac23          	sw	t0,-8(a5)
4ff062e8:	fe77ae23          	sw	t2,-4(a5)
4ff062ec:	40f70833          	sub	a6,a4,a5
4ff062f0:	fb0646e3          	blt	a2,a6,4ff0629c <memcpy+0x3a>
4ff062f4:	bf41                	j	4ff06284 <memcpy+0x22>
4ff062f6:	0005c603          	lbu	a2,0(a1)
4ff062fa:	0785                	addi	a5,a5,1
4ff062fc:	0037f713          	andi	a4,a5,3
4ff06300:	fec78fa3          	sb	a2,-1(a5)
4ff06304:	0585                	addi	a1,a1,1
4ff06306:	d73d                	beqz	a4,4ff06274 <memcpy+0x12>
4ff06308:	0005c603          	lbu	a2,0(a1)
4ff0630c:	0785                	addi	a5,a5,1
4ff0630e:	0037f713          	andi	a4,a5,3
4ff06312:	fec78fa3          	sb	a2,-1(a5)
4ff06316:	0585                	addi	a1,a1,1
4ff06318:	ff79                	bnez	a4,4ff062f6 <memcpy+0x94>
4ff0631a:	bfa9                	j	4ff06274 <memcpy+0x12>
4ff0631c:	87aa                	mv	a5,a0
4ff0631e:	f6d57ee3          	bgeu	a0,a3,4ff0629a <memcpy+0x38>
4ff06322:	0005c703          	lbu	a4,0(a1)
4ff06326:	0785                	addi	a5,a5,1
4ff06328:	0585                	addi	a1,a1,1
4ff0632a:	fee78fa3          	sb	a4,-1(a5)
4ff0632e:	fef69ae3          	bne	a3,a5,4ff06322 <memcpy+0xc0>
4ff06332:	8082                	ret

Disassembly of section .flash.text:
