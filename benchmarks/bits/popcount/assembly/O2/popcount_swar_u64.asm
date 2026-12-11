
C:\Users\Seifl\Embedded-c-cpp-lab\build\Embedded-c-cpp-lab.elf:     file format elf32-littleriscv


Disassembly of section .spm.text:

Disassembly of section .iram0.text:

Disassembly of section .flash.text:

40009de8 <_ZN3lab4bits13popcount_swarIyEEjT_>:
40009de8:	01f59713          	slli	a4,a1,0x1f
40009dec:	00155793          	srli	a5,a0,0x1
40009df0:	97ba                	add	a5,a5,a4
40009df2:	55555737          	lui	a4,0x55555
40009df6:	55570713          	addi	a4,a4,1365 # 55555555 <LP_TSENS+0x5426555>
40009dfa:	0015d693          	srli	a3,a1,0x1
40009dfe:	8ff9                	and	a5,a5,a4
40009e00:	40f507b3          	sub	a5,a0,a5
40009e04:	8f75                	and	a4,a4,a3
40009e06:	00f53533          	sltu	a0,a0,a5
40009e0a:	8d99                	sub	a1,a1,a4
40009e0c:	8d89                	sub	a1,a1,a0
40009e0e:	01e59693          	slli	a3,a1,0x1e
40009e12:	0027d713          	srli	a4,a5,0x2
40009e16:	9736                	add	a4,a4,a3
40009e18:	333336b7          	lui	a3,0x33333
40009e1c:	33368693          	addi	a3,a3,819 # 33333333 <_spm_data_end+0x323327f>
40009e20:	8ff5                	and	a5,a5,a3
40009e22:	0025d613          	srli	a2,a1,0x2
40009e26:	8f75                	and	a4,a4,a3
40009e28:	973e                	add	a4,a4,a5
40009e2a:	8df5                	and	a1,a1,a3
40009e2c:	8ef1                	and	a3,a3,a2
40009e2e:	95b6                	add	a1,a1,a3
40009e30:	00f737b3          	sltu	a5,a4,a5
40009e34:	97ae                	add	a5,a5,a1
40009e36:	01c79613          	slli	a2,a5,0x1c
40009e3a:	00475693          	srli	a3,a4,0x4
40009e3e:	96b2                	add	a3,a3,a2
40009e40:	9736                	add	a4,a4,a3
40009e42:	0047d613          	srli	a2,a5,0x4
40009e46:	00d73533          	sltu	a0,a4,a3
40009e4a:	00f606b3          	add	a3,a2,a5
40009e4e:	0f0f17b7          	lui	a5,0xf0f1
40009e52:	f0f78793          	addi	a5,a5,-241 # f0f0f0f <CSR_UINTSTATUS+0xf0f025e>
40009e56:	9536                	add	a0,a0,a3
40009e58:	8f7d                	and	a4,a4,a5
40009e5a:	8d7d                	and	a0,a0,a5
40009e5c:	010107b7          	lui	a5,0x1010
40009e60:	10178793          	addi	a5,a5,257 # 1010101 <CSR_UINTSTATUS+0x100f450>
40009e64:	953a                	add	a0,a0,a4
40009e66:	02f50533          	mul	a0,a0,a5
40009e6a:	02f73733          	mulhu	a4,a4,a5
40009e6e:	953a                	add	a0,a0,a4
40009e70:	8161                	srli	a0,a0,0x18
40009e72:	8082                	ret
