
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

4000a048 <_ZN3lab4bits19popcount_swar_splitEy>:
4000a048:	555557b7          	lui	a5,0x55555
4000a04c:	0015d713          	srli	a4,a1,0x1
4000a050:	00155693          	srli	a3,a0,0x1
4000a054:	55578793          	addi	a5,a5,1365 # 55555555 <LP_TSENS+0x5426555>
4000a058:	8efd                	and	a3,a3,a5
4000a05a:	8ff9                	and	a5,a5,a4
4000a05c:	8d9d                	sub	a1,a1,a5
4000a05e:	8d15                	sub	a0,a0,a3
4000a060:	333337b7          	lui	a5,0x33333
4000a064:	33378793          	addi	a5,a5,819 # 33333333 <_spm_data_end+0x323327f>
4000a068:	0025d713          	srli	a4,a1,0x2
4000a06c:	00255693          	srli	a3,a0,0x2
4000a070:	8efd                	and	a3,a3,a5
4000a072:	8d7d                	and	a0,a0,a5
4000a074:	8dfd                	and	a1,a1,a5
4000a076:	8ff9                	and	a5,a5,a4
4000a078:	9536                	add	a0,a0,a3
4000a07a:	95be                	add	a1,a1,a5
4000a07c:	00455713          	srli	a4,a0,0x4
4000a080:	0045d693          	srli	a3,a1,0x4
4000a084:	0f0f17b7          	lui	a5,0xf0f1
4000a088:	f0f78793          	addi	a5,a5,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
4000a08c:	972a                	add	a4,a4,a0
4000a08e:	96ae                	add	a3,a3,a1
4000a090:	8efd                	and	a3,a3,a5
4000a092:	8f7d                	and	a4,a4,a5
4000a094:	00869513          	slli	a0,a3,0x8
4000a098:	00871793          	slli	a5,a4,0x8
4000a09c:	9536                	add	a0,a0,a3
4000a09e:	97ba                	add	a5,a5,a4
4000a0a0:	01051693          	slli	a3,a0,0x10
4000a0a4:	01079713          	slli	a4,a5,0x10
4000a0a8:	9536                	add	a0,a0,a3
4000a0aa:	97ba                	add	a5,a5,a4
4000a0ac:	83e1                	srli	a5,a5,0x18
4000a0ae:	8161                	srli	a0,a0,0x18
4000a0b0:	953e                	add	a0,a0,a5
4000a0b2:	8082                	ret
