
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008c82 <_ZN3lab4bits12clz_popcountIyEEjT_>:
40008c82:	4819                	li	a6,6
40008c84:	4785                	li	a5,1
40008c86:	437d                	li	t1,31
40008c88:	a811                	j	40008c9c <_ZN3lab4bits12clz_popcountIyEEjT_+0x1a>
40008c8a:	0115d633          	srl	a2,a1,a7
40008c8e:	4701                	li	a4,0
40008c90:	187d                	addi	a6,a6,-1
40008c92:	8d51                	or	a0,a0,a2
40008c94:	8dd9                	or	a1,a1,a4
40008c96:	0786                	slli	a5,a5,0x1
40008c98:	02080763          	beqz	a6,40008cc6 <_ZN3lab4bits12clz_popcountIyEEjT_+0x44>
40008c9c:	00159713          	slli	a4,a1,0x1
40008ca0:	40f306b3          	sub	a3,t1,a5
40008ca4:	fe078893          	addi	a7,a5,-32
40008ca8:	00f55633          	srl	a2,a0,a5
40008cac:	00d71733          	sll	a4,a4,a3
40008cb0:	fc08dde3          	bgez	a7,40008c8a <_ZN3lab4bits12clz_popcountIyEEjT_+0x8>
40008cb4:	963a                	add	a2,a2,a4
40008cb6:	187d                	addi	a6,a6,-1
40008cb8:	00f5d733          	srl	a4,a1,a5
40008cbc:	8d51                	or	a0,a0,a2
40008cbe:	8dd9                	or	a1,a1,a4
40008cc0:	0786                	slli	a5,a5,0x1
40008cc2:	fc081de3          	bnez	a6,40008c9c <_ZN3lab4bits12clz_popcountIyEEjT_+0x1a>
40008cc6:	01f59793          	slli	a5,a1,0x1f
40008cca:	00155713          	srli	a4,a0,0x1
40008cce:	973e                	add	a4,a4,a5
40008cd0:	555557b7          	lui	a5,0x55555
40008cd4:	55578793          	addi	a5,a5,1365 # 55555555 <LP_TSENS+0x5426555>
40008cd8:	0015d693          	srli	a3,a1,0x1
40008cdc:	8f7d                	and	a4,a4,a5
40008cde:	40e50733          	sub	a4,a0,a4
40008ce2:	8ff5                	and	a5,a5,a3
40008ce4:	00e53533          	sltu	a0,a0,a4
40008ce8:	8d9d                	sub	a1,a1,a5
40008cea:	8d89                	sub	a1,a1,a0
40008cec:	01e59793          	slli	a5,a1,0x1e
40008cf0:	00275693          	srli	a3,a4,0x2
40008cf4:	96be                	add	a3,a3,a5
40008cf6:	333337b7          	lui	a5,0x33333
40008cfa:	33378793          	addi	a5,a5,819 # 33333333 <_spm_data_end+0x323327f>
40008cfe:	8f7d                	and	a4,a4,a5
40008d00:	0025d613          	srli	a2,a1,0x2
40008d04:	8efd                	and	a3,a3,a5
40008d06:	96ba                	add	a3,a3,a4
40008d08:	8dfd                	and	a1,a1,a5
40008d0a:	8ff1                	and	a5,a5,a2
40008d0c:	95be                	add	a1,a1,a5
40008d0e:	00e6b733          	sltu	a4,a3,a4
40008d12:	972e                	add	a4,a4,a1
40008d14:	01c71613          	slli	a2,a4,0x1c
40008d18:	0046d793          	srli	a5,a3,0x4
40008d1c:	97b2                	add	a5,a5,a2
40008d1e:	96be                	add	a3,a3,a5
40008d20:	00475613          	srli	a2,a4,0x4
40008d24:	963a                	add	a2,a2,a4
40008d26:	00f6b7b3          	sltu	a5,a3,a5
40008d2a:	0f0f1737          	lui	a4,0xf0f1
40008d2e:	f0f70713          	addi	a4,a4,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
40008d32:	97b2                	add	a5,a5,a2
40008d34:	8ef9                	and	a3,a3,a4
40008d36:	8ff9                	and	a5,a5,a4
40008d38:	01010737          	lui	a4,0x1010
40008d3c:	10170713          	addi	a4,a4,257 # 1010101 <CSR_UINTSTATUS+0x100f450>
40008d40:	97b6                	add	a5,a5,a3
40008d42:	02e787b3          	mul	a5,a5,a4
40008d46:	04000513          	li	a0,64
40008d4a:	02e6b6b3          	mulhu	a3,a3,a4
40008d4e:	97b6                	add	a5,a5,a3
40008d50:	83e1                	srli	a5,a5,0x18
40008d52:	8d1d                	sub	a0,a0,a5
40008d54:	8082                	ret
