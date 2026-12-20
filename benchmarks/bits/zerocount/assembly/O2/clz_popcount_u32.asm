
C:\Users\Seifl\Embedded-c-cpp-lab\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40008d56 <_ZN3lab4bits12clz_popcountImEEjT_>:
40008d56:	00155793          	srli	a5,a0,0x1
40008d5a:	8fc9                	or	a5,a5,a0
40008d5c:	0027d513          	srli	a0,a5,0x2
40008d60:	8d5d                	or	a0,a0,a5
40008d62:	00455793          	srli	a5,a0,0x4
40008d66:	8fc9                	or	a5,a5,a0
40008d68:	0087d713          	srli	a4,a5,0x8
40008d6c:	8f5d                	or	a4,a4,a5
40008d6e:	01075793          	srli	a5,a4,0x10
40008d72:	8fd9                	or	a5,a5,a4
40008d74:	555556b7          	lui	a3,0x55555
40008d78:	0017d713          	srli	a4,a5,0x1
40008d7c:	55568693          	addi	a3,a3,1365 # 55555555 <LP_TSENS+0x5426555>
40008d80:	8f75                	and	a4,a4,a3
40008d82:	8f99                	sub	a5,a5,a4
40008d84:	33333737          	lui	a4,0x33333
40008d88:	33370713          	addi	a4,a4,819 # 33333333 <_spm_data_end+0x323327f>
40008d8c:	0027d693          	srli	a3,a5,0x2
40008d90:	8ef9                	and	a3,a3,a4
40008d92:	8ff9                	and	a5,a5,a4
40008d94:	97b6                	add	a5,a5,a3
40008d96:	0047d713          	srli	a4,a5,0x4
40008d9a:	97ba                	add	a5,a5,a4
40008d9c:	0f0f1737          	lui	a4,0xf0f1
40008da0:	f0f70713          	addi	a4,a4,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
40008da4:	8ff9                	and	a5,a5,a4
40008da6:	00879513          	slli	a0,a5,0x8
40008daa:	953e                	add	a0,a0,a5
40008dac:	01051793          	slli	a5,a0,0x10
40008db0:	953e                	add	a0,a0,a5
40008db2:	8161                	srli	a0,a0,0x18
40008db4:	02000793          	li	a5,32
40008db8:	40a78533          	sub	a0,a5,a0
40008dbc:	8082                	ret
