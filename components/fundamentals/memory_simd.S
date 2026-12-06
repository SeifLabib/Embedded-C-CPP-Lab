    .text
    .balign 4

    .global lab_simd_copy_blocks
    .type lab_simd_copy_blocks, @function

lab_simd_copy_blocks:

    beqz a2, .Ldone

.Lcopy:

    esp.vld.128.ip q0, a1, 16
    esp.vst.128.ip q0, a0, 16

    addi a2, a2, -1
    bnez a2, .Lcopy

.Ldone:

    ret

    .size lab_simd_copy_blocks, .-lab_simd_copy_blocks




    .balign 4

    .global lab_simd_copy_blocks_unrolled
    .type lab_simd_copy_blocks_unrolled, @function

lab_simd_copy_blocks_unrolled:
    
    beqz a2, .Ldone_unrolled

.Lcopy_unrolled: 

    esp.vld.128.ip q0, a1, 16
    esp.vld.128.ip q1, a1, 16
    esp.vld.128.ip q2, a1, 16
    esp.vld.128.ip q3, a1, 16
    
    esp.vst.128.ip q0, a0, 16
    esp.vst.128.ip q1, a0, 16
    esp.vst.128.ip q2, a0, 16
    esp.vst.128.ip q3, a0, 16

    addi a2, a2, -1
    bnez a2, .Lcopy_unrolled

.Ldone_unrolled:

    ret

    .size lab_simd_copy_blocks_unrolled, .-lab_simd_copy_blocks_unrolled
    