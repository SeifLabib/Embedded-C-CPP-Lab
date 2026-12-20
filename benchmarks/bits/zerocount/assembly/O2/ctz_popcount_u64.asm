
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

400086da <_ZN3lab4bits12ctz_popcountIyEEjT_>:
400086da:	00b567b3          	or	a5,a0,a1
400086de:	c3dd                	beqz	a5,40008784 <_ZN3lab4bits12ctz_popcountIyEEjT_+0xaa>
400086e0:	40a007b3          	neg	a5,a0
400086e4:	00a03733          	snez	a4,a0
400086e8:	8d7d                	and	a0,a0,a5
400086ea:	40b007b3          	neg	a5,a1
400086ee:	8f99                	sub	a5,a5,a4
400086f0:	8fed                	and	a5,a5,a1
400086f2:	00153713          	seqz	a4,a0
400086f6:	8f99                	sub	a5,a5,a4
400086f8:	157d                	addi	a0,a0,-1
400086fa:	01f79693          	slli	a3,a5,0x1f
400086fe:	00155713          	srli	a4,a0,0x1
40008702:	9736                	add	a4,a4,a3
40008704:	555556b7          	lui	a3,0x55555
40008708:	55568693          	addi	a3,a3,1365 # 55555555 <LP_TSENS+0x5426555>
4000870c:	0017d613          	srli	a2,a5,0x1
40008710:	8f75                	and	a4,a4,a3
40008712:	40e50733          	sub	a4,a0,a4
40008716:	8ef1                	and	a3,a3,a2
40008718:	00e53533          	sltu	a0,a0,a4
4000871c:	8f95                	sub	a5,a5,a3
4000871e:	8f89                	sub	a5,a5,a0
40008720:	01e79613          	slli	a2,a5,0x1e
40008724:	00275693          	srli	a3,a4,0x2
40008728:	96b2                	add	a3,a3,a2
4000872a:	33333637          	lui	a2,0x33333
4000872e:	33360613          	addi	a2,a2,819 # 33333333 <_spm_data_end+0x323327f>
40008732:	8f71                	and	a4,a4,a2
40008734:	0027d593          	srli	a1,a5,0x2
40008738:	8ef1                	and	a3,a3,a2
4000873a:	96ba                	add	a3,a3,a4
4000873c:	8ff1                	and	a5,a5,a2
4000873e:	8e6d                	and	a2,a2,a1
40008740:	97b2                	add	a5,a5,a2
40008742:	00e6b733          	sltu	a4,a3,a4
40008746:	973e                	add	a4,a4,a5
40008748:	01c71613          	slli	a2,a4,0x1c
4000874c:	0046d793          	srli	a5,a3,0x4
40008750:	97b2                	add	a5,a5,a2
40008752:	96be                	add	a3,a3,a5
40008754:	00475613          	srli	a2,a4,0x4
40008758:	00f6b533          	sltu	a0,a3,a5
4000875c:	9732                	add	a4,a4,a2
4000875e:	0f0f17b7          	lui	a5,0xf0f1
40008762:	f0f78793          	addi	a5,a5,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
40008766:	953a                	add	a0,a0,a4
40008768:	8efd                	and	a3,a3,a5
4000876a:	8d7d                	and	a0,a0,a5
4000876c:	010107b7          	lui	a5,0x1010
40008770:	10178793          	addi	a5,a5,257 # 1010101 <CSR_UINTSTATUS+0x100f450>
40008774:	9536                	add	a0,a0,a3
40008776:	02f50533          	mul	a0,a0,a5
4000877a:	02f6b6b3          	mulhu	a3,a3,a5
4000877e:	9536                	add	a0,a0,a3
40008780:	8161                	srli	a0,a0,0x18
40008782:	8082                	ret
40008784:	04000513          	li	a0,64
40008788:	8082                	ret
