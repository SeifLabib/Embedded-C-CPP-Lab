
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000794c <_ZN3lab4bits10clz_binaryIyEEjT_>:
4000794c:	7179                	addi	sp,sp,-48
4000794e:	d04a                	sw	s2,32(sp)
40007950:	d606                	sw	ra,44(sp)
40007952:	d422                	sw	s0,40(sp)
40007954:	d226                	sw	s1,36(sp)
40007956:	ce4e                	sw	s3,28(sp)
40007958:	00b567b3          	or	a5,a0,a1
4000795c:	04000913          	li	s2,64
40007960:	c79d                	beqz	a5,4000798e <_ZN3lab4bits10clz_binaryIyEEjT_+0x42>
40007962:	842a                	mv	s0,a0
40007964:	84ae                	mv	s1,a1
40007966:	4999                	li	s3,6
40007968:	4901                	li	s2,0
4000796a:	02000613          	li	a2,32
4000796e:	8522                	mv	a0,s0
40007970:	85a6                	mv	a1,s1
40007972:	c632                	sw	a2,12(sp)
40007974:	0fbf9097          	auipc	ra,0xfbf9
40007978:	e70080e7          	jalr	-400(ra) # 4fc007e4 <__lshrdi3>
4000797c:	00a5e7b3          	or	a5,a1,a0
40007980:	4632                	lw	a2,12(sp)
40007982:	ef91                	bnez	a5,4000799e <_ZN3lab4bits10clz_binaryIyEEjT_+0x52>
40007984:	9932                	add	s2,s2,a2
40007986:	19fd                	addi	s3,s3,-1
40007988:	8205                	srli	a2,a2,0x1
4000798a:	fe0992e3          	bnez	s3,4000796e <_ZN3lab4bits10clz_binaryIyEEjT_+0x22>
4000798e:	50b2                	lw	ra,44(sp)
40007990:	5422                	lw	s0,40(sp)
40007992:	5492                	lw	s1,36(sp)
40007994:	49f2                	lw	s3,28(sp)
40007996:	854a                	mv	a0,s2
40007998:	5902                	lw	s2,32(sp)
4000799a:	6145                	addi	sp,sp,48
4000799c:	8082                	ret
4000799e:	842a                	mv	s0,a0
400079a0:	84ae                	mv	s1,a1
400079a2:	b7d5                	j	40007986 <_ZN3lab4bits10clz_binaryIyEEjT_+0x3a>
