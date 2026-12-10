	.amdgcn_target "amdgcn-amd-amdhsa-unknown-gfx950"
	.amdhsa_code_object_version 6
	.text
	.globl	pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4
	.p2align	8
	.type	pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4,@function
pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4:
	s_load_dword s20, s[0:1], 0x50
	s_waitcnt lgkmcnt(0)
	s_cmp_ge_i32 s2, s20
	s_cbranch_scc1 .LBB0_58
	s_load_dwordx8 s[56:63], s[0:1], 0x0
	s_load_dwordx8 s[64:71], s[0:1], 0x20
	s_load_dwordx4 s[24:27], s[0:1], 0x38
	v_bfe_u32 v2, v0, 5, 1
	v_lshlrev_b32_e32 v1, 2, v2
	v_and_b32_e32 v4, 31, v0
	v_and_b32_e32 v5, 8, v0
	v_bfe_u32 v6, v0, 1, 2
	v_lshrrev_b32_e32 v3, 1, v0
	v_or3_b32 v158, v5, v6, v1
	v_mul_u32_u24_e32 v5, 0xc0, v4
	v_lshlrev_b32_e32 v7, 1, v2
	v_and_b32_e32 v8, 4, v3
	v_bitop3_b32 v3, v7, v3, 3 bitop3:0x78
	v_or_b32_e32 v5, 0x8000, v5
	v_and_b32_e32 v11, 7, v0
	v_and_b32_e32 v159, 15, v0
	v_and_b32_e32 v160, 63, v0
	v_bitop3_b32 v13, v2, v11, 2 bitop3:0x36
	v_bitop3_b32 v14, v2, v11, 4 bitop3:0x36
	v_bitop3_b32 v15, v2, v11, 6 bitop3:0x36
	v_lshl_or_b32 v162, v3, 4, v5
	v_bitop3_b32 v3, v2, v0, 7 bitop3:0x78
	v_and_b32_e32 v2, 32, v0
	s_load_dwordx4 s[28:31], s[0:1], 0x80
	s_load_dword s21, s[0:1], 0x78
	s_load_dwordx8 s[72:79], s[0:1], 0x58
	s_load_dwordx2 s[22:23], s[0:1], 0x48
	v_bitop3_b32 v6, v7, v6, 1 bitop3:0x36
	v_bfe_u32 v7, v160, 4, 1
	s_waitcnt lgkmcnt(0)
	v_mad_u64_u32 v[156:157], s[0:1], s26, v159, v[2:3]
	v_cmp_eq_u32_e64 s[0:1], 0, v7
	v_lshrrev_b32_e32 v9, 2, v0
	v_bitop3_b32 v8, v158, v8, 7 bitop3:0x6c
	v_writelane_b32 v230, s0, 0
	v_and_b32_e32 v9, 8, v9
	v_lshlrev_b32_e32 v161, 7, v159
	v_writelane_b32 v230, s1, 1
	v_writelane_b32 v230, s20, 2
	v_writelane_b32 v230, s28, 3
	v_bfe_u32 v10, v0, 4, 2
	v_and_b32_e32 v12, 16, v0
	v_writelane_b32 v230, s29, 4
	v_writelane_b32 v230, s30, 5
	v_writelane_b32 v230, s31, 6
	v_writelane_b32 v230, s21, 7
	v_writelane_b32 v230, s22, 8
	v_or3_b32 v9, v9, v12, v161
	v_xor_b32_e32 v12, v8, v7
	v_bitop3_b32 v11, v10, v11, 4 bitop3:0x36
	v_lshl_or_b32 v163, v6, 4, v5
	v_bitop3_b32 v5, v10, v0, 7 bitop3:0x78
	v_or_b32_e32 v6, 2, v10
	v_or_b32_e32 v10, 6, v10
	v_or_b32_e32 v16, 4, v7
	s_mov_b32 s90, -1
	s_mov_b32 s39, 0x27000
	v_lshlrev_b32_e32 v17, 3, v0
	v_cmp_eq_u32_e64 s[44:45], 0, v0
	v_writelane_b32 v230, s23, 9
	v_xor_b32_e32 v157, v8, v10
	v_xor_b32_e32 v164, v8, v16
	v_xor_b32_e32 v165, v8, v6
	v_lshlrev_b32_e32 v166, 7, v4
	v_and_b32_e32 v167, 8, v17
	s_mov_b32 s71, s39
	s_mov_b32 s70, s90
	v_lshlrev_b32_e32 v168, 4, v11
	v_lshlrev_b32_e32 v169, 4, v5
	v_lshlrev_b32_e32 v170, 4, v15
	v_lshlrev_b32_e32 v171, 4, v14
	v_lshlrev_b32_e32 v172, 4, v13
	v_lshlrev_b32_e32 v173, 4, v3
	v_lshlrev_b32_e32 v174, 1, v9
	v_add_u32_e32 v175, 0x6000, v163
	v_or_b32_e32 v176, 0x6000, v162
	v_lshlrev_b32_e32 v177, 4, v12
	s_and_b32 s69, s69, 0xffff
	s_and_b32 s89, s63, 0xffff
	v_mov_b32_e32 v178, 0xff800000
	v_mov_b32_e32 v179, 0x60
	v_mov_b32_e32 v180, 0x7f
	v_mov_b32_e32 v181, 0xfe
	v_mov_b32_e32 v182, 0x3dd53b95
	v_mov_b32_e32 v183, 0x43e00000
	v_mov_b32_e32 v184, 0xc3e00000
	v_mov_b32_e32 v114, 0x38383838
	v_mov_b32_e32 v185, 0x13ffc
	s_mov_b32 s94, 0x20000
	s_movk_i32 s46, 0x400
	s_mov_b32 s63, 0x41800000
	s_mov_b32 s0, 0x7e800000
	s_mov_b32 s1, 0xff800000
	v_mov_b32_e32 v186, 0x7f7f7f7f
	s_mov_b32 s4, 0xc3e00000
	s_mov_b32 s5, 0x43e00000
	s_mov_b32 s26, 0x2aaaaaab
	s_mov_b32 s27, 0x15555556
	v_mov_b32_e32 v187, 0
	v_and_b32_e32 v188, 48, v0
	s_movk_i32 s34, 0xc0
	v_bfe_u32 v189, v0, 4, 1
	s_mov_b32 s41, 0
	v_writelane_b32 v230, s44, 10
	s_nop 1
	v_writelane_b32 v230, s45, 11
	s_branch .LBB0_4
.LBB0_2:
	s_or_b64 exec, exec, s[6:7]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s6, v3
	s_nop 1
	v_add_u32_e32 v2, s6, v2
	ds_write_b32 v185, v2
.LBB0_3:
	s_or_b64 exec, exec, s[2:3]
	s_waitcnt lgkmcnt(0)
	s_barrier
	ds_read_b32 v2, v185
	s_waitcnt lgkmcnt(0)
	s_barrier
	v_readfirstlane_b32 s2, v2
	s_add_i32 s2, s2, s21
	s_cmp_lt_i32 s2, s20
	s_cbranch_scc0 .LBB0_58
.LBB0_4:
	s_lshl_b32 s6, s2, 2
	s_ashr_i32 s7, s6, 31
	s_lshl_b64 s[6:7], s[6:7], 2
	s_add_u32 s6, s22, s6
	s_addc_u32 s7, s23, s7
	global_load_dwordx4 v[2:5], v187, s[6:7]
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s6, v4
	v_readfirstlane_b32 s87, v3
	s_cmp_ge_i32 s87, s6
	v_readfirstlane_b32 s98, v5
	v_readfirstlane_b32 s99, v2
	s_cbranch_scc1 .LBB0_46
	s_lshl_b32 s8, s99, 2
	v_readfirstlane_b32 s10, v0
	s_lshr_b32 s93, s10, 6
	s_ashr_i32 s9, s8, 31
	s_lshl_b64 s[8:9], s[8:9], 2
	s_lshr_b32 s3, s10, 8
	s_lshl_b32 s80, s93, 1
	s_add_u32 s8, s72, s8
	s_addc_u32 s9, s73, s9
	global_load_dwordx4 v[2:5], v187, s[8:9]
	s_add_i32 s7, s98, 63
	s_ashr_i32 s7, s7, 6
	s_lshl_b32 s6, s6, 2
	s_min_i32 s83, s6, s7
	s_lshl_b32 s86, s87, 2
	s_mov_b32 s88, s62
	s_mov_b32 s91, s39
	global_load_dword v112, v187, s[28:29]
	global_load_dword v113, v187, s[30:31]
	s_mov_b32 s19, s39
	s_waitcnt vmcnt(2)
	v_readfirstlane_b32 s97, v4
	s_add_i32 s85, s97, -1
	s_cmpk_lt_u32 s10, 0x300
	s_cselect_b32 s11, s93, 0
	s_lshl_b32 s6, s11, 6
	v_or_b32_e32 v32, s6, v160
	v_mul_hi_u32 v28, v32, s27
	v_or_b32_e32 v4, s80, v189
	s_cmp_lt_i32 s6, 0
	v_mul_lo_u32 v33, v28, 12
	v_cmp_gt_i32_e32 vcc, s97, v4
	v_mov_b32_e32 v5, s85
	v_cmp_ne_u32_e64 s[6:7], v32, v33
	s_cselect_b64 s[8:9], -1, 0
	v_cndmask_b32_e32 v4, v5, v4, vcc
	v_readfirstlane_b32 s82, v2
	s_and_b64 vcc, s[8:9], s[6:7]
	s_or_b32 s6, s93, 8
	v_add_u32_e32 v2, s82, v4
	s_cmpk_lt_u32 s10, 0x100
	v_mul_lo_u32 v2, v2, s25
	s_cselect_b32 s12, s6, 0
	v_add_lshl_u32 v2, v156, v2, 1
	s_lshl_b32 s6, s12, 6
	buffer_load_dwordx4 v[4:7], v2, s[88:91], 0 offen
	v_or_b32_e32 v34, s6, v160
	v_mul_hi_i32 v8, v34, s26
	s_cmp_lt_i32 s6, 0
	v_ashrrev_i32_e32 v9, 1, v8
	v_lshrrev_b32_e32 v8, 31, v8
	s_cselect_b64 s[8:9], -1, 0
	v_add_u32_e32 v35, v9, v8
	s_lshl_b32 s84, s87, 8
	buffer_load_dwordx4 v[8:11], v2, s[88:91], 0 offen offset:16
	v_mul_lo_u32 v36, v35, 12
	s_sub_i32 s13, s98, s84
	v_cmp_ne_u32_e64 s[6:7], v34, v36
	s_lshl_b32 s14, s11, 10
	s_lshl_b32 s15, s12, 10
	s_lshl_b32 s11, s83, 6
	s_lshr_b32 s12, s10, 4
	s_min_i32 s16, s13, 64
	s_min_i32 s35, s98, s11
	s_and_b64 s[6:7], s[8:9], s[6:7]
	s_or_b32 s81, s15, 0x8000
	s_or_b32 s33, s14, 0x8000
	s_add_i32 s92, s83, -1
	s_lshl_b32 s95, s93, 10
	s_and_b32 s11, s12, 4
	s_and_b32 s17, s10, 0x1c0
	s_lshl_b32 s10, s16, 7
	s_cmp_lt_i32 s86, s83
	buffer_load_dwordx4 v[12:15], v2, s[88:91], 0 offen offset:32
	buffer_load_dwordx4 v[16:19], v2, s[88:91], 0 offen offset:48
	s_cselect_b64 s[12:13], -1, 0
	s_and_b64 s[8:9], s[12:13], exec
	s_mulk_i32 s16, 0xc0
	v_readfirstlane_b32 s96, v3
	s_cselect_b32 s8, s86, s92
	s_cselect_b32 s10, s10, 0
	s_cselect_b32 s38, s16, 0
	s_mul_i32 s96, s96, s24
	s_lshr_b32 s8, s8, 1
	s_add_i32 s8, s96, s8
	s_lshl_b32 s8, s8, 2
	s_buffer_load_dword s40, s[68:71], s8 offset:0x0
	buffer_load_dwordx4 v[20:23], v2, s[88:91], 0 offen offset:128
	buffer_load_dwordx4 v[24:27], v2, s[88:91], 0 offen offset:144
	v_subbrev_co_u32_e32 v3, vcc, 0, v28, vcc
	s_waitcnt lgkmcnt(0)
	s_mul_i32 s8, s40, 0x6000
	s_mul_hi_u32 s9, s40, 0x6000
	s_add_u32 s36, s8, s64
	s_addc_u32 s8, s9, s65
	s_and_b32 s37, s8, 0xffff
	s_lshl_b64 s[8:9], s[40:41], 14
	s_add_u32 s8, s8, s66
	buffer_load_dwordx4 v[28:31], v2, s[88:91], 0 offen offset:160
	buffer_load_dwordx4 v[64:67], v2, s[88:91], 0 offen offset:176
	s_addc_u32 s9, s9, s67
	v_sub_u32_e32 v32, v32, v33
	v_lshrrev_b32_e32 v33, 1, v3
	s_or_b32 s16, s86, 1
	v_bitop3_b32 v32, v33, v32, 3 bitop3:0x6c
	v_subbrev_co_u32_e64 v33, vcc, 0, v35, s[6:7]
	s_lshl_b32 s6, s16, 6
	s_sub_i32 s6, s98, s6
	v_mul_lo_u32 v3, v3, s34
	s_min_i32 s6, s6, 64
	v_lshl_add_u32 v190, v32, 4, v3
	v_lshrrev_b32_e32 v3, 1, v33
	v_sub_u32_e32 v32, v34, v36
	s_and_b32 s9, s9, 0xffff
	s_lshl_b32 s7, s6, 7
	s_mov_b32 m0, s33
	v_bitop3_b32 v3, v3, v32, 3 bitop3:0x6c
	v_mul_lo_u32 v32, v33, s34
	s_cmp_lt_i32 s16, s83
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	v_lshl_add_u32 v191, v3, 4, v32
	s_mov_b32 m0, s81
	s_mulk_i32 s6, 0xc0
	s_cselect_b32 s16, s86, s92
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_cselect_b32 s18, s7, 0
	s_cselect_b32 s38, s6, 0
	s_lshr_b32 s6, s16, 1
	buffer_load_dwordx4 v[100:103], v2, s[88:91], 0 offen offset:256
	buffer_load_dwordx4 v[104:107], v2, s[88:91], 0 offen offset:272
	s_add_i32 s6, s96, s6
	s_lshl_b32 s6, s6, 2
	s_buffer_load_dword s40, s[68:71], s6 offset:0x0
	buffer_load_dwordx4 v[108:111], v2, s[88:91], 0 offen offset:288
	buffer_load_dwordx4 v[116:119], v2, s[88:91], 0 offen offset:304
	v_or_b32_e32 v3, s17, v160
	v_bitop3_b32 v32, v3, s11, 7 bitop3:0x6c
	s_waitcnt lgkmcnt(0)
	s_mul_i32 s6, s40, 0x6000
	s_mul_hi_u32 s7, s40, 0x6000
	s_add_u32 s6, s6, s64
	s_addc_u32 s7, s7, s65
	s_add_u32 s36, s6, 0x3000
	s_addc_u32 s6, s7, 0
	s_and_b32 s37, s6, 0xffff
	s_lshl_b64 s[6:7], s[40:41], 14
	v_lshrrev_b32_e32 v33, 3, v3
	v_bfe_u32 v3, v3, 3, 3
	s_add_u32 s6, s6, s66
	v_xor_b32_e32 v3, v32, v3
	v_lshlrev_b32_e32 v32, 7, v33
	s_addc_u32 s7, s7, s67
	s_mov_b32 s11, s39
	v_lshl_or_b32 v192, v3, 4, v32
	s_mov_b32 m0, s95
	s_add_u32 s16, s6, 0x2000
	buffer_load_dwordx4 v192, s[8:11], 0 offen lds
	s_addc_u32 s6, s7, 0
	s_add_i32 m0, s14, 0xb000
	s_and_b32 s17, s6, 0xffff
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_add_i32 m0, s15, 0xb000
	s_waitcnt vmcnt(15)
	v_and_b32_e32 v84, 0xffff0000, v4
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_or_b32 m0, s95, 0x2000
	v_lshlrev_b32_e32 v85, 16, v4
	buffer_load_dwordx4 v192, s[16:19], 0 offen lds
	v_max3_f32 v2, |v85|, 0, |v84|
	v_and_b32_e32 v68, 0xffff0000, v5
	v_lshlrev_b32_e32 v69, 16, v5
	v_max3_f32 v2, v2, |v69|, |v68|
	v_and_b32_e32 v86, 0xffff0000, v6
	v_lshlrev_b32_e32 v87, 16, v6
	v_max3_f32 v2, v2, |v87|, |v86|
	v_and_b32_e32 v70, 0xffff0000, v7
	v_lshlrev_b32_e32 v71, 16, v7
	v_max3_f32 v2, v2, |v71|, |v70|
	s_waitcnt vmcnt(16)
	v_lshlrev_b32_e32 v88, 16, v8
	v_and_b32_e32 v89, 0xffff0000, v8
	v_max3_f32 v2, v2, |v88|, |v89|
	v_and_b32_e32 v72, 0xffff0000, v9
	v_lshlrev_b32_e32 v73, 16, v9
	v_max3_f32 v2, v2, |v73|, |v72|
	v_and_b32_e32 v90, 0xffff0000, v10
	v_lshlrev_b32_e32 v91, 16, v10
	v_and_b32_e32 v74, 0xffff0000, v11
	v_lshlrev_b32_e32 v75, 16, v11
	v_max3_f32 v2, v2, |v91|, |v90|
	s_waitcnt vmcnt(15)
	v_lshlrev_b32_e32 v92, 16, v12
	v_and_b32_e32 v93, 0xffff0000, v12
	v_max3_f32 v2, v2, |v75|, |v74|
	v_and_b32_e32 v76, 0xffff0000, v13
	v_lshlrev_b32_e32 v77, 16, v13
	v_max3_f32 v2, v2, |v92|, |v93|
	v_and_b32_e32 v94, 0xffff0000, v14
	v_lshlrev_b32_e32 v95, 16, v14
	v_max3_f32 v2, v2, |v77|, |v76|
	v_and_b32_e32 v78, 0xffff0000, v15
	v_lshlrev_b32_e32 v79, 16, v15
	v_max3_f32 v2, v2, |v95|, |v94|
	s_waitcnt vmcnt(14)
	v_lshlrev_b32_e32 v96, 16, v16
	v_and_b32_e32 v97, 0xffff0000, v16
	v_max3_f32 v2, v2, |v79|, |v78|
	v_and_b32_e32 v80, 0xffff0000, v17
	v_lshlrev_b32_e32 v81, 16, v17
	v_max3_f32 v2, v2, |v96|, |v97|
	v_and_b32_e32 v98, 0xffff0000, v18
	v_lshlrev_b32_e32 v99, 16, v18
	v_max3_f32 v2, v2, |v81|, |v80|
	v_and_b32_e32 v82, 0xffff0000, v19
	v_lshlrev_b32_e32 v83, 16, v19
	v_max3_f32 v2, v2, |v99|, |v98|
	s_waitcnt vmcnt(13)
	v_lshlrev_b32_e32 v51, 16, v20
	v_and_b32_e32 v52, 0xffff0000, v20
	v_max3_f32 v2, v2, |v83|, |v82|
	v_and_b32_e32 v35, 0xffff0000, v21
	v_lshlrev_b32_e32 v36, 16, v21
	v_max3_f32 v2, v2, |v51|, |v52|
	v_and_b32_e32 v53, 0xffff0000, v22
	v_lshlrev_b32_e32 v54, 16, v22
	v_max3_f32 v2, v2, |v36|, |v35|
	v_and_b32_e32 v37, 0xffff0000, v23
	v_lshlrev_b32_e32 v38, 16, v23
	v_max3_f32 v2, v2, |v54|, |v53|
	s_waitcnt vmcnt(12)
	v_lshlrev_b32_e32 v55, 16, v24
	v_and_b32_e32 v56, 0xffff0000, v24
	v_max3_f32 v2, v2, |v38|, |v37|
	v_and_b32_e32 v39, 0xffff0000, v25
	v_lshlrev_b32_e32 v40, 16, v25
	v_max3_f32 v2, v2, |v55|, |v56|
	v_and_b32_e32 v57, 0xffff0000, v26
	v_lshlrev_b32_e32 v58, 16, v26
	v_max3_f32 v2, v2, |v40|, |v39|
	v_and_b32_e32 v41, 0xffff0000, v27
	v_lshlrev_b32_e32 v42, 16, v27
	v_max3_f32 v2, v2, |v58|, |v57|
	s_waitcnt vmcnt(11)
	v_lshlrev_b32_e32 v59, 16, v28
	v_and_b32_e32 v60, 0xffff0000, v28
	v_max3_f32 v2, v2, |v42|, |v41|
	v_and_b32_e32 v43, 0xffff0000, v29
	v_lshlrev_b32_e32 v44, 16, v29
	v_max3_f32 v2, v2, |v59|, |v60|
	v_and_b32_e32 v61, 0xffff0000, v30
	v_lshlrev_b32_e32 v62, 16, v30
	v_max3_f32 v2, v2, |v44|, |v43|
	v_and_b32_e32 v45, 0xffff0000, v31
	v_lshlrev_b32_e32 v46, 16, v31
	v_max3_f32 v2, v2, |v62|, |v61|
	s_waitcnt vmcnt(10)
	v_lshlrev_b32_e32 v63, 16, v64
	v_and_b32_e32 v64, 0xffff0000, v64
	v_max3_f32 v2, v2, |v46|, |v45|
	v_and_b32_e32 v47, 0xffff0000, v65
	v_lshlrev_b32_e32 v48, 16, v65
	v_max3_f32 v2, v2, |v63|, |v64|
	v_and_b32_e32 v65, 0xffff0000, v66
	v_lshlrev_b32_e32 v66, 16, v66
	v_max3_f32 v2, v2, |v48|, |v47|
	v_and_b32_e32 v49, 0xffff0000, v67
	v_lshlrev_b32_e32 v50, 16, v67
	v_max3_f32 v2, v2, |v66|, |v65|
	s_waitcnt vmcnt(7)
	v_lshlrev_b32_e32 v19, 16, v100
	v_and_b32_e32 v20, 0xffff0000, v100
	v_max3_f32 v4, v2, |v50|, |v49|
	v_and_b32_e32 v2, 0xffff0000, v101
	v_lshlrev_b32_e32 v3, 16, v101
	v_max3_f32 v4, v4, |v19|, |v20|
	v_and_b32_e32 v21, 0xffff0000, v102
	v_lshlrev_b32_e32 v22, 16, v102
	v_max3_f32 v6, v4, |v3|, |v2|
	v_and_b32_e32 v4, 0xffff0000, v103
	v_lshlrev_b32_e32 v5, 16, v103
	v_max3_f32 v6, v6, |v22|, |v21|
	s_waitcnt vmcnt(6)
	v_lshlrev_b32_e32 v23, 16, v104
	v_and_b32_e32 v24, 0xffff0000, v104
	v_max3_f32 v8, v6, |v5|, |v4|
	v_and_b32_e32 v6, 0xffff0000, v105
	v_lshlrev_b32_e32 v7, 16, v105
	v_max3_f32 v8, v8, |v23|, |v24|
	v_and_b32_e32 v25, 0xffff0000, v106
	v_lshlrev_b32_e32 v26, 16, v106
	v_max3_f32 v10, v8, |v7|, |v6|
	v_and_b32_e32 v8, 0xffff0000, v107
	v_lshlrev_b32_e32 v9, 16, v107
	v_max3_f32 v10, v10, |v26|, |v25|
	s_waitcnt vmcnt(5)
	v_lshlrev_b32_e32 v27, 16, v108
	v_and_b32_e32 v28, 0xffff0000, v108
	v_max3_f32 v12, v10, |v9|, |v8|
	v_and_b32_e32 v10, 0xffff0000, v109
	v_lshlrev_b32_e32 v11, 16, v109
	v_max3_f32 v12, v12, |v27|, |v28|
	v_and_b32_e32 v29, 0xffff0000, v110
	v_lshlrev_b32_e32 v30, 16, v110
	v_max3_f32 v14, v12, |v11|, |v10|
	v_and_b32_e32 v12, 0xffff0000, v111
	v_lshlrev_b32_e32 v13, 16, v111
	v_max3_f32 v14, v14, |v30|, |v29|
	s_waitcnt vmcnt(4)
	v_lshlrev_b32_e32 v31, 16, v116
	v_and_b32_e32 v32, 0xffff0000, v116
	v_max3_f32 v16, v14, |v13|, |v12|
	v_and_b32_e32 v14, 0xffff0000, v117
	v_lshlrev_b32_e32 v15, 16, v117
	v_max3_f32 v16, v16, |v31|, |v32|
	v_and_b32_e32 v33, 0xffff0000, v118
	v_lshlrev_b32_e32 v34, 16, v118
	v_max3_f32 v18, v16, |v15|, |v14|
	v_and_b32_e32 v16, 0xffff0000, v119
	v_lshlrev_b32_e32 v17, 16, v119
	v_max3_f32 v18, v18, |v34|, |v33|
	v_max3_f32 v18, v18, |v17|, |v16|
	s_cmp_eq_u32 s3, 1
	v_mov_b32_e32 v67, v18
	s_cselect_b64 s[42:43], -1, 0
	s_cmp_lg_u32 s3, 1
	v_readfirstlane_b32 s16, v113
	v_readfirstlane_b32 s91, v112
	v_permlane32_swap_b32_e32 v18, v67
	s_cbranch_scc1 .LBB0_7
	s_or_b32 s6, s86, 2
	s_lshl_b32 s7, s6, 6
	s_sub_i32 s7, s98, s7
	s_min_i32 s7, s7, 64
	s_lshl_b32 s8, s7, 7
	s_cmp_lt_i32 s6, s83
	s_mulk_i32 s7, 0xc0
	s_cselect_b32 s6, s6, s92
	s_cselect_b32 s10, s8, 0
	s_cselect_b32 s38, s7, 0
	s_lshr_b32 s6, s6, 1
	s_add_i32 s6, s96, s6
	s_lshl_b32 s6, s6, 2
	s_buffer_load_dword s40, s[68:71], s6 offset:0x0
	s_mov_b32 s11, s39
	s_waitcnt lgkmcnt(0)
	s_mul_i32 s6, s40, 0x6000
	s_mul_hi_u32 s7, s40, 0x6000
	s_add_u32 s36, s6, s64
	s_addc_u32 s6, s7, s65
	s_and_b32 s37, s6, 0xffff
	s_lshl_b64 s[6:7], s[40:41], 14
	s_add_u32 s8, s6, s66
	s_addc_u32 s6, s7, s67
	s_or_b32 m0, s14, 0xe000
	s_and_b32 s9, s6, 0xffff
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_add_i32 m0, s15, 0xe000
	s_nop 0
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_or_b32 m0, s95, 0x4000
	s_nop 0
	buffer_load_dwordx4 v192, s[8:11], 0 offen lds
.LBB0_7:
	s_cmp_eq_u32 s3, 0
	v_mov_b32_e32 v121, v114
	v_mov_b32_e32 v120, v114
	v_mov_b32_e32 v119, v114
	v_mov_b32_e32 v118, v114
	v_mov_b32_e32 v117, v114
	v_mov_b32_e32 v116, v114
	v_mov_b32_e32 v115, v114
	s_cselect_b64 s[18:19], -1, 0
	v_mov_b64_e32 v[122:123], v[120:121]
	v_mov_b64_e32 v[120:121], v[118:119]
	v_mov_b64_e32 v[118:119], v[116:117]
	v_mov_b64_e32 v[116:117], v[114:115]
	v_mov_b32_e32 v148, v176
	v_mov_b32_e32 v149, v175
	v_mov_b32_e32 v100, v162
	v_mov_b32_e32 v101, v163
	s_cmp_ge_i32 s80, s97
	;;#ASMSTART
	;;#ASMEND
	;;#ASMSTART
	;;#ASMEND
	;;#ASMSTART
	;;#ASMEND
	;;#ASMSTART
	;;#ASMEND
	;;#ASMSTART
	;;#ASMEND
	s_cbranch_scc1 .LBB0_10
	s_and_b64 s[6:7], s[18:19], exec
	s_cbranch_scc1 .LBB0_12
	s_waitcnt vmcnt(6)
	s_branch .LBB0_13
.LBB0_10:
	s_and_b64 s[6:7], s[18:19], exec
	s_cbranch_scc1 .LBB0_49
	s_waitcnt vmcnt(6)
	s_branch .LBB0_50
.LBB0_12:
	s_waitcnt vmcnt(3)
.LBB0_13:
	v_writelane_b32 v230, s16, 12
	v_writelane_b32 v230, s18, 13
	s_mov_b32 s88, s35
	s_mov_b32 s38, s46
	v_writelane_b32 v230, s19, 14
	v_writelane_b32 v230, s24, 15
	s_and_b64 s[6:7], s[42:43], exec
	s_nop 0
	v_writelane_b32 v230, s25, 16
	v_writelane_b32 v230, s26, 17
	v_writelane_b32 v230, s27, 18
	s_barrier
	s_cbranch_scc0 .LBB0_15
	s_barrier
.LBB0_15:
	s_mov_b32 s6, 0x2b8cbccc
	v_max3_f32 v18, v18, v67, s6
	v_div_scale_f32 v67, s[6:7], v18, v18, s5
	v_rcp_f32_e32 v102, v67
	v_and_b32_e32 v196, -16, v101
	v_and_b32_e32 v115, -16, v100
	v_mov_b32_e32 v131, 0
	v_fma_f32 v103, -v67, v102, 1.0
	v_fmac_f32_e32 v102, v103, v102
	v_div_scale_f32 v103, vcc, s5, v18, s5
	v_mul_f32_e32 v104, v103, v102
	v_fma_f32 v105, -v67, v104, v103
	v_fmac_f32_e32 v104, v105, v102
	v_fma_f32 v67, -v67, v104, v103
	v_div_fmas_f32 v67, v67, v102, v104
	v_div_fixup_f32 v67, v67, v18, s5
	v_mul_f32_e32 v85, v85, v67
	v_mul_f32_e32 v84, v84, v67
	v_mul_f32_e32 v87, v87, v67
	v_mul_f32_e32 v86, v86, v67
	v_mul_f32_e32 v88, v88, v67
	v_mul_f32_e32 v89, v89, v67
	v_mul_f32_e32 v91, v91, v67
	v_mul_f32_e32 v90, v90, v67
	v_mul_f32_e32 v92, v92, v67
	v_mul_f32_e32 v93, v93, v67
	v_mul_f32_e32 v95, v95, v67
	v_mul_f32_e32 v94, v94, v67
	v_mul_f32_e32 v96, v96, v67
	v_mul_f32_e32 v97, v97, v67
	v_mul_f32_e32 v99, v99, v67
	v_mul_f32_e32 v98, v98, v67
	v_cmp_ngt_f32_e32 vcc, s4, v98
	v_cmp_ngt_f32_e64 s[6:7], s4, v99
	v_cmp_ngt_f32_e64 s[8:9], s4, v97
	v_cmp_ngt_f32_e64 s[10:11], s4, v96
	v_cmp_ngt_f32_e64 s[12:13], s4, v94
	v_cmp_ngt_f32_e64 s[14:15], s4, v95
	v_cmp_ngt_f32_e64 s[16:17], s4, v93
	v_cmp_ngt_f32_e64 s[18:19], s4, v92
	v_cmp_ngt_f32_e64 s[20:21], s4, v90
	v_cmp_ngt_f32_e64 s[22:23], s4, v91
	v_cmp_ngt_f32_e64 s[24:25], s4, v89
	v_cmp_ngt_f32_e64 s[26:27], s4, v88
	v_cmp_ngt_f32_e64 s[28:29], s4, v86
	v_cmp_ngt_f32_e64 s[30:31], s4, v87
	v_cmp_ngt_f32_e64 s[34:35], s4, v84
	v_cmp_ngt_f32_e64 s[36:37], s4, v85
	v_cndmask_b32_e64 v102, v184, v87, s[30:31]
	v_cndmask_b32_e64 v101, v184, v84, s[34:35]
	v_cndmask_b32_e64 v100, v184, v85, s[36:37]
	v_cndmask_b32_e64 v103, v184, v86, s[28:29]
	v_cndmask_b32_e64 v104, v184, v88, s[26:27]
	v_cndmask_b32_e64 v105, v184, v89, s[24:25]
	v_cndmask_b32_e64 v106, v184, v91, s[22:23]
	v_cndmask_b32_e64 v107, v184, v90, s[20:21]
	v_cndmask_b32_e64 v108, v184, v92, s[18:19]
	v_cndmask_b32_e64 v109, v184, v93, s[16:17]
	v_cndmask_b32_e64 v110, v184, v95, s[14:15]
	v_cndmask_b32_e64 v111, v184, v94, s[12:13]
	v_cndmask_b32_e64 v112, v184, v96, s[10:11]
	v_cndmask_b32_e64 v113, v184, v97, s[8:9]
	v_cndmask_b32_e64 v132, v184, v99, s[6:7]
	v_cndmask_b32_e32 v133, v184, v98, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v85
	v_cmp_nlt_f32_e64 s[6:7], s5, v84
	v_cmp_nlt_f32_e64 s[8:9], s5, v87
	v_cmp_nlt_f32_e64 s[10:11], s5, v86
	v_cmp_nlt_f32_e64 s[12:13], s5, v88
	v_cmp_nlt_f32_e64 s[14:15], s5, v89
	v_cmp_nlt_f32_e64 s[16:17], s5, v91
	v_cmp_nlt_f32_e64 s[18:19], s5, v90
	v_cmp_nlt_f32_e64 s[20:21], s5, v92
	v_cmp_nlt_f32_e64 s[22:23], s5, v93
	v_cmp_nlt_f32_e64 s[24:25], s5, v95
	v_cmp_nlt_f32_e64 s[26:27], s5, v94
	v_cmp_nlt_f32_e64 s[28:29], s5, v96
	v_cmp_nlt_f32_e64 s[30:31], s5, v97
	v_cmp_nlt_f32_e64 s[34:35], s5, v99
	v_cmp_nlt_f32_e64 s[36:37], s5, v98
	v_mov_b32_e32 v130, 0
	v_mov_b32_e32 v129, 0
	v_mov_b32_e32 v128, 0
	v_mov_b32_e32 v127, 0
	v_mov_b32_e32 v126, 0
	v_mov_b32_e32 v125, 0
	v_mov_b32_e32 v124, 0
	v_cndmask_b32_e64 v84, v183, v133, s[36:37]
	v_cndmask_b32_e64 v85, v183, v132, s[34:35]
	v_cndmask_b32_e64 v86, v183, v113, s[30:31]
	v_cndmask_b32_e64 v87, v183, v112, s[28:29]
	v_cndmask_b32_e64 v88, v183, v111, s[26:27]
	v_cndmask_b32_e64 v89, v183, v110, s[24:25]
	v_cndmask_b32_e64 v90, v183, v109, s[22:23]
	v_cndmask_b32_e64 v91, v183, v108, s[20:21]
	v_cndmask_b32_e64 v92, v183, v107, s[18:19]
	v_cndmask_b32_e64 v93, v183, v106, s[16:17]
	v_cndmask_b32_e64 v94, v183, v105, s[14:15]
	v_cndmask_b32_e64 v95, v183, v104, s[12:13]
	v_cndmask_b32_e64 v96, v183, v103, s[10:11]
	v_cndmask_b32_e64 v97, v183, v102, s[8:9]
	v_cndmask_b32_e64 v98, v183, v101, s[6:7]
	v_cndmask_b32_e32 v99, v183, v100, vcc
	v_cvt_pk_fp8_f32 v124, v99, v98
	v_cvt_pk_fp8_f32 v125, v97, v96
	v_cvt_pk_fp8_f32 v126, v95, v94
	v_cvt_pk_fp8_f32 v127, v93, v92
	v_cvt_pk_fp8_f32 v128, v91, v90
	v_cvt_pk_fp8_f32 v129, v89, v88
	v_cvt_pk_fp8_f32 v130, v87, v86
	v_cvt_pk_fp8_f32 v131, v85, v84
	v_mul_f32_e32 v83, v83, v67
	v_mul_f32_e32 v82, v82, v67
	v_mul_f32_e32 v81, v81, v67
	v_mul_f32_e32 v80, v80, v67
	v_mul_f32_e32 v79, v79, v67
	v_mul_f32_e32 v78, v78, v67
	v_mul_f32_e32 v77, v77, v67
	v_mul_f32_e32 v76, v76, v67
	v_mul_f32_e32 v75, v75, v67
	v_mul_f32_e32 v74, v74, v67
	v_mul_f32_e32 v73, v73, v67
	v_mul_f32_e32 v72, v72, v67
	v_mul_f32_e32 v71, v71, v67
	v_mul_f32_e32 v70, v70, v67
	v_mul_f32_e32 v69, v69, v67
	v_mul_f32_e32 v68, v68, v67
	v_cmp_ngt_f32_e32 vcc, s4, v68
	v_cmp_ngt_f32_e64 s[6:7], s4, v69
	v_cmp_ngt_f32_e64 s[8:9], s4, v70
	v_cmp_ngt_f32_e64 s[10:11], s4, v71
	v_cmp_ngt_f32_e64 s[12:13], s4, v72
	v_cmp_ngt_f32_e64 s[14:15], s4, v73
	v_cmp_ngt_f32_e64 s[16:17], s4, v74
	v_cmp_ngt_f32_e64 s[18:19], s4, v75
	v_cmp_ngt_f32_e64 s[20:21], s4, v76
	v_cmp_ngt_f32_e64 s[22:23], s4, v77
	v_cmp_ngt_f32_e64 s[24:25], s4, v78
	v_cmp_ngt_f32_e64 s[26:27], s4, v79
	v_cmp_ngt_f32_e64 s[28:29], s4, v80
	v_cmp_ngt_f32_e64 s[30:31], s4, v81
	v_cmp_ngt_f32_e64 s[34:35], s4, v82
	v_cmp_ngt_f32_e64 s[36:37], s4, v83
	v_cndmask_b32_e64 v86, v184, v81, s[30:31]
	v_cndmask_b32_e64 v85, v184, v82, s[34:35]
	v_cndmask_b32_e64 v84, v184, v83, s[36:37]
	v_cndmask_b32_e64 v87, v184, v80, s[28:29]
	v_cndmask_b32_e64 v88, v184, v79, s[26:27]
	v_cndmask_b32_e64 v89, v184, v78, s[24:25]
	v_cndmask_b32_e64 v90, v184, v77, s[22:23]
	v_cndmask_b32_e64 v91, v184, v76, s[20:21]
	v_cndmask_b32_e64 v92, v184, v75, s[18:19]
	v_cndmask_b32_e64 v93, v184, v74, s[16:17]
	v_cndmask_b32_e64 v94, v184, v73, s[14:15]
	v_cndmask_b32_e64 v95, v184, v72, s[12:13]
	v_cndmask_b32_e64 v96, v184, v71, s[10:11]
	v_cndmask_b32_e64 v97, v184, v70, s[8:9]
	v_cndmask_b32_e64 v98, v184, v69, s[6:7]
	v_cndmask_b32_e32 v99, v184, v68, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v83
	v_cmp_nlt_f32_e64 s[6:7], s5, v82
	v_cmp_nlt_f32_e64 s[8:9], s5, v81
	v_cmp_nlt_f32_e64 s[10:11], s5, v80
	v_cmp_nlt_f32_e64 s[12:13], s5, v79
	v_cmp_nlt_f32_e64 s[14:15], s5, v78
	v_cmp_nlt_f32_e64 s[16:17], s5, v77
	v_cmp_nlt_f32_e64 s[18:19], s5, v76
	v_cmp_nlt_f32_e64 s[20:21], s5, v75
	v_cmp_nlt_f32_e64 s[22:23], s5, v74
	v_cmp_nlt_f32_e64 s[24:25], s5, v73
	v_cmp_nlt_f32_e64 s[26:27], s5, v72
	v_cmp_nlt_f32_e64 s[28:29], s5, v71
	v_cmp_nlt_f32_e64 s[30:31], s5, v70
	v_cmp_nlt_f32_e64 s[34:35], s5, v69
	v_cmp_nlt_f32_e64 s[36:37], s5, v68
	ds_read_b128 v[134:137], v115
	ds_read_b128 v[138:141], v196
	ds_read_b128 v[198:201], v115 offset:6144
	ds_read_b128 v[202:205], v196 offset:6144
	v_cndmask_b32_e64 v68, v183, v99, s[36:37]
	v_cndmask_b32_e64 v69, v183, v98, s[34:35]
	v_cndmask_b32_e64 v70, v183, v97, s[30:31]
	v_cndmask_b32_e64 v71, v183, v96, s[28:29]
	v_cndmask_b32_e64 v72, v183, v95, s[26:27]
	v_cndmask_b32_e64 v73, v183, v94, s[24:25]
	v_cndmask_b32_e64 v74, v183, v93, s[22:23]
	v_cndmask_b32_e64 v75, v183, v92, s[20:21]
	v_cndmask_b32_e64 v76, v183, v91, s[18:19]
	v_cndmask_b32_e64 v77, v183, v90, s[16:17]
	v_cndmask_b32_e64 v78, v183, v89, s[14:15]
	v_cndmask_b32_e64 v79, v183, v88, s[12:13]
	v_cndmask_b32_e64 v80, v183, v87, s[10:11]
	v_cndmask_b32_e64 v81, v183, v86, s[8:9]
	v_cndmask_b32_e64 v82, v183, v85, s[6:7]
	v_cndmask_b32_e32 v83, v183, v84, vcc
	v_cvt_pk_fp8_f32 v131, v83, v82 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v130, v81, v80 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v129, v79, v78 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v128, v77, v76 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v127, v75, v74 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v126, v73, v72 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v125, v71, v70 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v124, v69, v68 op_sel:[0,0,1]
	v_mul_f32_e32 v51, v51, v67
	v_mul_f32_e32 v52, v52, v67
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[198:205], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	v_mul_f32_e32 v54, v54, v67
	v_mul_f32_e32 v53, v53, v67
	v_mul_f32_e32 v55, v55, v67
	v_mul_f32_e32 v56, v56, v67
	v_mul_f32_e32 v58, v58, v67
	v_mul_f32_e32 v57, v57, v67
	v_mul_f32_e32 v59, v59, v67
	v_mul_f32_e32 v60, v60, v67
	v_mul_f32_e32 v62, v62, v67
	v_mul_f32_e32 v61, v61, v67
	v_mul_f32_e32 v63, v63, v67
	v_mul_f32_e32 v64, v64, v67
	v_mul_f32_e32 v66, v66, v67
	v_mul_f32_e32 v65, v65, v67
	v_cmp_ngt_f32_e32 vcc, s4, v65
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[134:141], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	v_cmp_ngt_f32_e64 s[6:7], s4, v66
	v_cmp_ngt_f32_e64 s[8:9], s4, v64
	v_cmp_ngt_f32_e64 s[10:11], s4, v63
	v_cmp_ngt_f32_e64 s[12:13], s4, v61
	v_cmp_ngt_f32_e64 s[14:15], s4, v62
	v_cmp_ngt_f32_e64 s[16:17], s4, v60
	v_cmp_ngt_f32_e64 s[18:19], s4, v59
	v_cmp_ngt_f32_e64 s[20:21], s4, v57
	v_cmp_ngt_f32_e64 s[22:23], s4, v58
	v_cmp_ngt_f32_e64 s[24:25], s4, v56
	v_cmp_ngt_f32_e64 s[26:27], s4, v55
	v_cmp_ngt_f32_e64 s[28:29], s4, v53
	v_cmp_ngt_f32_e64 s[30:31], s4, v54
	v_cmp_ngt_f32_e64 s[34:35], s4, v52
	v_cmp_ngt_f32_e64 s[36:37], s4, v51
	v_cndmask_b32_e64 v70, v184, v54, s[30:31]
	v_cndmask_b32_e64 v69, v184, v52, s[34:35]
	v_cndmask_b32_e64 v68, v184, v51, s[36:37]
	v_cndmask_b32_e64 v71, v184, v53, s[28:29]
	v_cndmask_b32_e64 v72, v184, v55, s[26:27]
	v_cndmask_b32_e64 v73, v184, v56, s[24:25]
	v_cndmask_b32_e64 v74, v184, v58, s[22:23]
	v_cndmask_b32_e64 v75, v184, v57, s[20:21]
	v_cndmask_b32_e64 v76, v184, v59, s[18:19]
	v_cndmask_b32_e64 v77, v184, v60, s[16:17]
	v_cndmask_b32_e64 v78, v184, v62, s[14:15]
	v_cndmask_b32_e64 v79, v184, v61, s[12:13]
	v_cndmask_b32_e64 v80, v184, v63, s[10:11]
	v_cndmask_b32_e64 v81, v184, v64, s[8:9]
	v_cndmask_b32_e64 v140, v184, v66, s[6:7]
	v_cndmask_b32_e32 v141, v184, v65, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v51
	v_cmp_nlt_f32_e64 s[6:7], s5, v52
	v_cmp_nlt_f32_e64 s[8:9], s5, v54
	v_cmp_nlt_f32_e64 s[10:11], s5, v53
	v_cmp_nlt_f32_e64 s[12:13], s5, v55
	v_cmp_nlt_f32_e64 s[14:15], s5, v56
	v_cmp_nlt_f32_e64 s[16:17], s5, v58
	v_cmp_nlt_f32_e64 s[18:19], s5, v57
	v_cmp_nlt_f32_e64 s[20:21], s5, v59
	v_cmp_nlt_f32_e64 s[22:23], s5, v60
	v_cmp_nlt_f32_e64 s[24:25], s5, v62
	v_cmp_nlt_f32_e64 s[26:27], s5, v61
	v_cmp_nlt_f32_e64 s[28:29], s5, v63
	v_cmp_nlt_f32_e64 s[30:31], s5, v64
	v_cmp_nlt_f32_e64 s[34:35], s5, v66
	v_cmp_nlt_f32_e64 s[36:37], s5, v65
	v_mov_b32_e32 v139, 0
	v_mov_b32_e32 v138, 0
	v_mov_b32_e32 v137, 0
	v_mov_b32_e32 v136, 0
	v_mov_b32_e32 v135, 0
	v_mov_b32_e32 v134, 0
	v_mov_b32_e32 v133, 0
	v_mov_b32_e32 v132, 0
	v_cndmask_b32_e64 v51, v183, v141, s[36:37]
	v_cndmask_b32_e64 v52, v183, v140, s[34:35]
	v_cndmask_b32_e64 v53, v183, v81, s[30:31]
	v_cndmask_b32_e64 v54, v183, v80, s[28:29]
	v_cndmask_b32_e64 v55, v183, v79, s[26:27]
	v_cndmask_b32_e64 v56, v183, v78, s[24:25]
	v_cndmask_b32_e64 v57, v183, v77, s[22:23]
	v_cndmask_b32_e64 v58, v183, v76, s[20:21]
	v_cndmask_b32_e64 v59, v183, v75, s[18:19]
	v_cndmask_b32_e64 v60, v183, v74, s[16:17]
	v_cndmask_b32_e64 v61, v183, v73, s[14:15]
	v_cndmask_b32_e64 v62, v183, v72, s[12:13]
	v_cndmask_b32_e64 v63, v183, v71, s[10:11]
	v_cndmask_b32_e64 v64, v183, v70, s[8:9]
	v_cndmask_b32_e64 v65, v183, v69, s[6:7]
	v_cndmask_b32_e32 v66, v183, v68, vcc
	v_cvt_pk_fp8_f32 v132, v66, v65
	v_cvt_pk_fp8_f32 v133, v64, v63
	v_cvt_pk_fp8_f32 v134, v62, v61
	v_cvt_pk_fp8_f32 v135, v60, v59
	v_cvt_pk_fp8_f32 v136, v58, v57
	v_cvt_pk_fp8_f32 v137, v56, v55
	v_cvt_pk_fp8_f32 v138, v54, v53
	v_cvt_pk_fp8_f32 v139, v52, v51
	v_mul_f32_e32 v50, v50, v67
	v_mul_f32_e32 v49, v49, v67
	v_mul_f32_e32 v48, v48, v67
	v_mul_f32_e32 v47, v47, v67
	v_mul_f32_e32 v46, v46, v67
	v_mul_f32_e32 v45, v45, v67
	v_mul_f32_e32 v44, v44, v67
	v_mul_f32_e32 v43, v43, v67
	v_mul_f32_e32 v42, v42, v67
	v_mul_f32_e32 v41, v41, v67
	v_mul_f32_e32 v40, v40, v67
	v_mul_f32_e32 v39, v39, v67
	v_mul_f32_e32 v38, v38, v67
	v_mul_f32_e32 v37, v37, v67
	v_mul_f32_e32 v36, v36, v67
	v_mul_f32_e32 v35, v35, v67
	v_cmp_ngt_f32_e32 vcc, s4, v35
	v_cmp_ngt_f32_e64 s[6:7], s4, v36
	v_cmp_ngt_f32_e64 s[8:9], s4, v37
	v_cmp_ngt_f32_e64 s[10:11], s4, v38
	v_cmp_ngt_f32_e64 s[12:13], s4, v39
	v_cmp_ngt_f32_e64 s[14:15], s4, v40
	v_cmp_ngt_f32_e64 s[16:17], s4, v41
	v_cmp_ngt_f32_e64 s[18:19], s4, v42
	v_cmp_ngt_f32_e64 s[20:21], s4, v43
	v_cmp_ngt_f32_e64 s[22:23], s4, v44
	v_cmp_ngt_f32_e64 s[24:25], s4, v45
	v_cmp_ngt_f32_e64 s[26:27], s4, v46
	v_cmp_ngt_f32_e64 s[28:29], s4, v47
	v_cmp_ngt_f32_e64 s[30:31], s4, v48
	v_cmp_ngt_f32_e64 s[34:35], s4, v49
	v_cmp_ngt_f32_e64 s[36:37], s4, v50
	v_cndmask_b32_e64 v53, v184, v48, s[30:31]
	v_cndmask_b32_e64 v52, v184, v49, s[34:35]
	v_cndmask_b32_e64 v51, v184, v50, s[36:37]
	v_cndmask_b32_e64 v54, v184, v47, s[28:29]
	v_cndmask_b32_e64 v55, v184, v46, s[26:27]
	v_cndmask_b32_e64 v56, v184, v45, s[24:25]
	v_cndmask_b32_e64 v57, v184, v44, s[22:23]
	v_cndmask_b32_e64 v58, v184, v43, s[20:21]
	v_cndmask_b32_e64 v59, v184, v42, s[18:19]
	v_cndmask_b32_e64 v60, v184, v41, s[16:17]
	v_cndmask_b32_e64 v61, v184, v40, s[14:15]
	v_cndmask_b32_e64 v62, v184, v39, s[12:13]
	v_cndmask_b32_e64 v63, v184, v38, s[10:11]
	v_cndmask_b32_e64 v64, v184, v37, s[8:9]
	v_cndmask_b32_e64 v65, v184, v36, s[6:7]
	v_cndmask_b32_e32 v66, v184, v35, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v50
	v_cmp_nlt_f32_e64 s[6:7], s5, v49
	v_cmp_nlt_f32_e64 s[8:9], s5, v48
	v_cmp_nlt_f32_e64 s[10:11], s5, v47
	v_cmp_nlt_f32_e64 s[12:13], s5, v46
	v_cmp_nlt_f32_e64 s[14:15], s5, v45
	v_cmp_nlt_f32_e64 s[16:17], s5, v44
	v_cmp_nlt_f32_e64 s[18:19], s5, v43
	v_cmp_nlt_f32_e64 s[20:21], s5, v42
	v_cmp_nlt_f32_e64 s[22:23], s5, v41
	v_cmp_nlt_f32_e64 s[24:25], s5, v40
	v_cmp_nlt_f32_e64 s[26:27], s5, v39
	v_cmp_nlt_f32_e64 s[28:29], s5, v38
	v_cmp_nlt_f32_e64 s[30:31], s5, v37
	v_cmp_nlt_f32_e64 s[34:35], s5, v36
	v_cmp_nlt_f32_e64 s[36:37], s5, v35
	ds_read_b128 v[202:205], v196 offset:6208
	ds_read_b128 v[198:201], v115 offset:6208
	ds_read_b128 v[210:213], v196 offset:64
	ds_read_b128 v[206:209], v115 offset:64
	v_cndmask_b32_e64 v35, v183, v66, s[36:37]
	v_cndmask_b32_e64 v36, v183, v65, s[34:35]
	v_cndmask_b32_e64 v37, v183, v64, s[30:31]
	v_cndmask_b32_e64 v38, v183, v63, s[28:29]
	v_cndmask_b32_e64 v39, v183, v62, s[26:27]
	v_cndmask_b32_e64 v40, v183, v61, s[24:25]
	v_cndmask_b32_e64 v41, v183, v60, s[22:23]
	v_cndmask_b32_e64 v42, v183, v59, s[20:21]
	v_cndmask_b32_e64 v43, v183, v58, s[18:19]
	v_cndmask_b32_e64 v44, v183, v57, s[16:17]
	v_cndmask_b32_e64 v45, v183, v56, s[14:15]
	v_cndmask_b32_e64 v46, v183, v55, s[12:13]
	v_cndmask_b32_e64 v47, v183, v54, s[10:11]
	v_cndmask_b32_e64 v48, v183, v53, s[8:9]
	v_cndmask_b32_e64 v49, v183, v52, s[6:7]
	v_cndmask_b32_e32 v50, v183, v51, vcc
	v_cvt_pk_fp8_f32 v139, v50, v49 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v138, v48, v47 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v137, v46, v45 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v136, v44, v43 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v135, v42, v41 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v134, v40, v39 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v133, v38, v37 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v132, v36, v35 op_sel:[0,0,1]
	v_mul_f32_e32 v19, v19, v67
	v_mul_f32_e32 v20, v20, v67
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[206:213], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	v_mul_f32_e32 v22, v22, v67
	v_mul_f32_e32 v21, v21, v67
	v_mul_f32_e32 v23, v23, v67
	v_mul_f32_e32 v24, v24, v67
	v_mul_f32_e32 v26, v26, v67
	v_mul_f32_e32 v25, v25, v67
	v_mul_f32_e32 v27, v27, v67
	v_mul_f32_e32 v28, v28, v67
	v_mul_f32_e32 v30, v30, v67
	v_mul_f32_e32 v29, v29, v67
	v_mul_f32_e32 v31, v31, v67
	v_mul_f32_e32 v32, v32, v67
	v_mul_f32_e32 v34, v34, v67
	v_mul_f32_e32 v33, v33, v67
	v_cmp_ngt_f32_e32 vcc, s4, v33
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[198:205], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_cmp_ngt_f32_e64 s[6:7], s4, v34
	v_cmp_ngt_f32_e64 s[8:9], s4, v32
	v_cmp_ngt_f32_e64 s[10:11], s4, v31
	v_cmp_ngt_f32_e64 s[12:13], s4, v29
	v_cmp_ngt_f32_e64 s[14:15], s4, v30
	v_cmp_ngt_f32_e64 s[16:17], s4, v28
	v_cmp_ngt_f32_e64 s[18:19], s4, v27
	v_cmp_ngt_f32_e64 s[20:21], s4, v25
	v_cmp_ngt_f32_e64 s[22:23], s4, v26
	v_cmp_ngt_f32_e64 s[24:25], s4, v24
	v_cmp_ngt_f32_e64 s[26:27], s4, v23
	v_cmp_ngt_f32_e64 s[28:29], s4, v21
	v_cmp_ngt_f32_e64 s[30:31], s4, v22
	v_cmp_ngt_f32_e64 s[34:35], s4, v20
	v_cmp_ngt_f32_e64 s[36:37], s4, v19
	v_cndmask_b32_e64 v37, v184, v22, s[30:31]
	v_cndmask_b32_e64 v36, v184, v20, s[34:35]
	v_cndmask_b32_e64 v35, v184, v19, s[36:37]
	v_cndmask_b32_e64 v38, v184, v21, s[28:29]
	v_cndmask_b32_e64 v39, v184, v23, s[26:27]
	v_cndmask_b32_e64 v40, v184, v24, s[24:25]
	v_cndmask_b32_e64 v41, v184, v26, s[22:23]
	v_cndmask_b32_e64 v42, v184, v25, s[20:21]
	v_cndmask_b32_e64 v43, v184, v27, s[18:19]
	v_cndmask_b32_e64 v44, v184, v28, s[16:17]
	v_cndmask_b32_e64 v45, v184, v30, s[14:15]
	v_cndmask_b32_e64 v46, v184, v29, s[12:13]
	v_cndmask_b32_e64 v47, v184, v31, s[10:11]
	v_cndmask_b32_e64 v48, v184, v32, s[8:9]
	v_cndmask_b32_e64 v49, v184, v34, s[6:7]
	v_cndmask_b32_e32 v50, v184, v33, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v19
	v_cmp_nlt_f32_e64 s[6:7], s5, v20
	v_cmp_nlt_f32_e64 s[8:9], s5, v22
	v_cmp_nlt_f32_e64 s[10:11], s5, v21
	v_cmp_nlt_f32_e64 s[12:13], s5, v23
	v_cmp_nlt_f32_e64 s[14:15], s5, v24
	v_cmp_nlt_f32_e64 s[16:17], s5, v26
	v_cmp_nlt_f32_e64 s[18:19], s5, v25
	v_cmp_nlt_f32_e64 s[20:21], s5, v27
	v_cmp_nlt_f32_e64 s[22:23], s5, v28
	v_cmp_nlt_f32_e64 s[24:25], s5, v30
	v_cmp_nlt_f32_e64 s[26:27], s5, v29
	v_cmp_nlt_f32_e64 s[28:29], s5, v31
	v_cmp_nlt_f32_e64 s[30:31], s5, v32
	v_cmp_nlt_f32_e64 s[34:35], s5, v34
	v_cmp_nlt_f32_e64 s[36:37], s5, v33
	v_mov_b32_e32 v147, 0
	v_mov_b32_e32 v146, 0
	v_mov_b32_e32 v145, 0
	v_mov_b32_e32 v144, 0
	v_mov_b32_e32 v143, 0
	v_mov_b32_e32 v142, 0
	v_mov_b32_e32 v141, 0
	v_mov_b32_e32 v140, 0
	v_cndmask_b32_e64 v19, v183, v50, s[36:37]
	v_cndmask_b32_e64 v20, v183, v49, s[34:35]
	v_cndmask_b32_e64 v21, v183, v48, s[30:31]
	v_cndmask_b32_e64 v22, v183, v47, s[28:29]
	v_cndmask_b32_e64 v23, v183, v46, s[26:27]
	v_cndmask_b32_e64 v24, v183, v45, s[24:25]
	v_cndmask_b32_e64 v25, v183, v44, s[22:23]
	v_cndmask_b32_e64 v26, v183, v43, s[20:21]
	v_cndmask_b32_e64 v27, v183, v42, s[18:19]
	v_cndmask_b32_e64 v28, v183, v41, s[16:17]
	v_cndmask_b32_e64 v29, v183, v40, s[14:15]
	v_cndmask_b32_e64 v30, v183, v39, s[12:13]
	v_cndmask_b32_e64 v31, v183, v38, s[10:11]
	v_cndmask_b32_e64 v32, v183, v37, s[8:9]
	v_cndmask_b32_e64 v33, v183, v36, s[6:7]
	v_cndmask_b32_e32 v34, v183, v35, vcc
	v_cvt_pk_fp8_f32 v140, v34, v33
	v_cvt_pk_fp8_f32 v141, v32, v31
	v_cvt_pk_fp8_f32 v142, v30, v29
	v_cvt_pk_fp8_f32 v143, v28, v27
	v_cvt_pk_fp8_f32 v144, v26, v25
	v_cvt_pk_fp8_f32 v145, v24, v23
	v_cvt_pk_fp8_f32 v146, v22, v21
	v_cvt_pk_fp8_f32 v147, v20, v19
	v_mul_f32_e32 v17, v17, v67
	v_mul_f32_e32 v16, v16, v67
	v_mul_f32_e32 v15, v15, v67
	v_mul_f32_e32 v14, v14, v67
	v_mul_f32_e32 v13, v13, v67
	v_mul_f32_e32 v12, v12, v67
	v_mul_f32_e32 v11, v11, v67
	v_mul_f32_e32 v10, v10, v67
	v_mul_f32_e32 v9, v9, v67
	v_mul_f32_e32 v8, v8, v67
	v_mul_f32_e32 v7, v7, v67
	v_mul_f32_e32 v6, v6, v67
	v_mul_f32_e32 v5, v5, v67
	v_mul_f32_e32 v4, v4, v67
	v_mul_f32_e32 v3, v3, v67
	v_mul_f32_e32 v2, v2, v67
	v_cmp_ngt_f32_e32 vcc, s4, v2
	v_cmp_ngt_f32_e64 s[6:7], s4, v3
	v_cmp_ngt_f32_e64 s[8:9], s4, v4
	v_cmp_ngt_f32_e64 s[10:11], s4, v5
	v_cmp_ngt_f32_e64 s[12:13], s4, v6
	v_cmp_ngt_f32_e64 s[14:15], s4, v7
	v_cmp_ngt_f32_e64 s[16:17], s4, v8
	v_cmp_ngt_f32_e64 s[18:19], s4, v9
	v_cmp_ngt_f32_e64 s[20:21], s4, v10
	v_cmp_ngt_f32_e64 s[22:23], s4, v11
	v_cmp_ngt_f32_e64 s[24:25], s4, v12
	v_cmp_ngt_f32_e64 s[26:27], s4, v13
	v_cmp_ngt_f32_e64 s[28:29], s4, v14
	v_cmp_ngt_f32_e64 s[30:31], s4, v15
	v_cmp_ngt_f32_e64 s[34:35], s4, v16
	v_cmp_ngt_f32_e64 s[36:37], s4, v17
	v_cndmask_b32_e64 v21, v184, v15, s[30:31]
	v_cndmask_b32_e64 v20, v184, v16, s[34:35]
	v_cndmask_b32_e64 v19, v184, v17, s[36:37]
	v_cndmask_b32_e64 v22, v184, v14, s[28:29]
	v_cndmask_b32_e64 v23, v184, v13, s[26:27]
	v_cndmask_b32_e64 v24, v184, v12, s[24:25]
	v_cndmask_b32_e64 v25, v184, v11, s[22:23]
	v_cndmask_b32_e64 v26, v184, v10, s[20:21]
	v_cndmask_b32_e64 v27, v184, v9, s[18:19]
	v_cndmask_b32_e64 v28, v184, v8, s[16:17]
	v_cndmask_b32_e64 v29, v184, v7, s[14:15]
	v_cndmask_b32_e64 v30, v184, v6, s[12:13]
	v_cndmask_b32_e64 v31, v184, v5, s[10:11]
	v_cndmask_b32_e64 v32, v184, v4, s[8:9]
	v_cndmask_b32_e64 v33, v184, v3, s[6:7]
	v_cndmask_b32_e32 v34, v184, v2, vcc
	v_cmp_nlt_f32_e32 vcc, s5, v17
	v_cmp_nlt_f32_e64 s[6:7], s5, v16
	v_cmp_nlt_f32_e64 s[8:9], s5, v15
	v_cmp_nlt_f32_e64 s[10:11], s5, v14
	v_cmp_nlt_f32_e64 s[12:13], s5, v13
	v_cmp_nlt_f32_e64 s[14:15], s5, v12
	v_cmp_nlt_f32_e64 s[16:17], s5, v11
	v_cmp_nlt_f32_e64 s[18:19], s5, v10
	v_cmp_nlt_f32_e64 s[20:21], s5, v9
	v_cmp_nlt_f32_e64 s[22:23], s5, v8
	v_cmp_nlt_f32_e64 s[24:25], s5, v7
	v_cmp_nlt_f32_e64 s[26:27], s5, v6
	v_cmp_nlt_f32_e64 s[28:29], s5, v5
	v_cmp_nlt_f32_e64 s[30:31], s5, v4
	v_cmp_nlt_f32_e64 s[34:35], s5, v3
	v_cmp_nlt_f32_e64 s[36:37], s5, v2
	ds_read_b128 v[56:59], v196 offset:128
	ds_read_b128 v[52:55], v115 offset:128
	ds_read_b128 v[72:75], v196 offset:6272
	ds_read_b128 v[68:71], v115 offset:6272
	v_cndmask_b32_e64 v2, v183, v34, s[36:37]
	v_cndmask_b32_e64 v3, v183, v33, s[34:35]
	v_cndmask_b32_e64 v4, v183, v32, s[30:31]
	v_cndmask_b32_e64 v5, v183, v31, s[28:29]
	v_cndmask_b32_e64 v6, v183, v30, s[26:27]
	v_cndmask_b32_e64 v7, v183, v29, s[24:25]
	v_cndmask_b32_e64 v8, v183, v28, s[22:23]
	v_cndmask_b32_e64 v9, v183, v27, s[20:21]
	v_cndmask_b32_e64 v10, v183, v26, s[18:19]
	v_cndmask_b32_e64 v11, v183, v25, s[16:17]
	v_cndmask_b32_e64 v12, v183, v24, s[14:15]
	v_cndmask_b32_e64 v13, v183, v23, s[12:13]
	v_cndmask_b32_e64 v14, v183, v22, s[10:11]
	v_cndmask_b32_e64 v15, v183, v21, s[8:9]
	v_cndmask_b32_e64 v16, v183, v20, s[6:7]
	v_cndmask_b32_e32 v17, v183, v19, vcc
	v_cvt_pk_fp8_f32 v147, v17, v16 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v146, v15, v14 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v145, v13, v12 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v144, v11, v10 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v143, v9, v8 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v142, v7, v6 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v141, v5, v4 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v140, v3, v2 op_sel:[0,0,1]
	s_and_b64 s[6:7], s[42:43], exec
	s_mov_b32 s55, s41
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[68:75], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	s_mov_b32 s54, s41
	s_mov_b32 s53, s41
	s_mov_b32 s52, s41
	s_mov_b32 s51, s41
	s_mov_b32 s50, s41
	s_mov_b32 s49, s41
	s_mov_b32 s48, s41
	s_mov_b32 s47, s41
	s_mov_b32 s46, s41
	s_mov_b32 s45, s41
	s_mov_b32 s44, s41
	s_mov_b32 s43, s41
	s_mov_b32 s42, s41
	s_mov_b32 s40, s41
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[52:59], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_cbranch_scc0 .LBB0_17
	s_waitcnt vmcnt(3)
.LBB0_17:
	s_sub_i32 s6, s98, s85
	s_max_i32 s8, s6, 0
	v_div_scale_f32 v2, s[6:7], s5, s5, v18
	v_rcp_f32_e32 v3, v2
	s_lshr_b32 s6, s8, 6
	s_min_i32 s6, s6, s83
	s_add_i32 s7, s3, s86
	s_max_i32 s10, s6, s86
	s_add_i32 s7, s7, 2
	s_cmp_lt_i32 s7, s83
	v_fma_f32 v4, -v2, v3, 1.0
	s_cselect_b32 s6, s7, s92
	v_fmac_f32_e32 v3, v4, v3
	v_div_scale_f32 v4, vcc, v18, s5, v18
	s_lshr_b32 s6, s6, 1
	v_mul_f32_e32 v5, v4, v3
	s_add_i32 s6, s96, s6
	v_fma_f32 v6, -v2, v5, v4
	s_lshl_b32 s6, s6, 2
	s_buffer_load_dword s8, s[68:71], s6 offset:0x0
	v_fmac_f32_e32 v5, v6, v3
	s_sub_i32 s16, s10, s86
	v_fma_f32 v2, -v2, v5, v4
	s_and_b32 s6, s16, -4
	v_div_fmas_f32 v2, v2, v3, v5
	s_add_i32 s11, s6, s86
	v_mul_f32_e32 v19, s91, v182
	v_lshlrev_b32_e32 v34, 7, v158
	v_div_fixup_f32 v18, v2, s5, v18
	s_cmp_ge_i32 s86, s11
	v_or3_b32 v194, v177, v34, v167
	v_mov_b32_e32 v193, 0x7e800000
	v_mul_f32_e32 v195, v19, v18
	s_waitcnt lgkmcnt(0)
	s_barrier
	s_cbranch_scc1 .LBB0_28
	s_add_i32 s6, s3, -1
	s_lshl_b32 s7, s3, 6
	s_sub_i32 s7, s88, s7
	s_and_b32 s9, s6, 3
	s_add_i32 s12, s3, 1
	s_or_b32 s13, s3, 2
	s_mov_b32 s55, s41
	s_mov_b32 s54, s41
	s_mov_b32 s53, s41
	s_mov_b32 s52, s41
	s_mov_b32 s51, s41
	s_mov_b32 s50, s41
	s_mov_b32 s49, s41
	s_mov_b32 s48, s41
	s_mov_b32 s47, s41
	s_mov_b32 s46, s41
	s_mov_b32 s45, s41
	s_mov_b32 s44, s41
	s_mov_b32 s43, s41
	s_mov_b32 s42, s41
	s_mov_b32 s40, s41
	v_mov_b64_e32 v[18:19], s[40:41]
	v_mov_b64_e32 v[20:21], s[42:43]
	v_mov_b64_e32 v[22:23], s[44:45]
	v_mov_b64_e32 v[24:25], s[46:47]
	v_mov_b64_e32 v[26:27], s[48:49]
	v_mov_b64_e32 v[28:29], s[50:51]
	v_mov_b64_e32 v[30:31], s[52:53]
	v_mov_b64_e32 v[32:33], s[54:55]
	s_mul_i32 s14, s13, 0x3000
	s_lshl_b32 s13, s13, 13
	s_mul_i32 s15, s12, 0x3000
	s_lshl_b32 s12, s12, 13
	s_mul_i32 s30, s9, 0x3000
	s_lshl_b32 s9, s9, 13
	s_sub_i32 s7, s7, s84
	s_mul_i32 s20, s3, 0x3000
	s_lshl_b32 s18, s3, 13
	v_lshl_add_u32 v2, v165, 4, v34
	v_lshl_add_u32 v3, v164, 4, v34
	v_lshl_add_u32 v4, v157, 4, v34
	v_add_u32_e32 v197, v4, v167
	v_add_u32_e32 v198, v3, v167
	v_add_u32_e32 v199, v2, v167
	s_and_b32 s17, s6, 1
	s_or_b32 s18, s95, s18
	s_add_i32 s19, s20, s81
	s_add_i32 s20, s20, s33
	v_mov_b64_e32 v[2:3], v[18:19]
	v_mov_b64_e32 v[4:5], v[20:21]
	v_mov_b64_e32 v[6:7], v[22:23]
	v_mov_b64_e32 v[8:9], v[24:25]
	v_mov_b64_e32 v[10:11], v[26:27]
	v_mov_b64_e32 v[12:13], v[28:29]
	v_mov_b64_e32 v[14:15], v[30:31]
	v_mov_b64_e32 v[16:17], v[32:33]
	v_mov_b64_e32 v[80:81], v[32:33]
	v_mov_b64_e32 v[78:79], v[30:31]
	v_mov_b64_e32 v[76:77], v[28:29]
	v_mov_b64_e32 v[74:75], v[26:27]
	v_mov_b64_e32 v[72:73], v[24:25]
	v_mov_b64_e32 v[70:71], v[22:23]
	v_mov_b64_e32 v[68:69], v[20:21]
	v_mov_b64_e32 v[66:67], v[18:19]
	v_mov_b64_e32 v[64:65], v[32:33]
	v_mov_b64_e32 v[62:63], v[30:31]
	v_mov_b64_e32 v[60:61], v[28:29]
	v_mov_b64_e32 v[58:59], v[26:27]
	v_mov_b64_e32 v[56:57], v[24:25]
	v_mov_b64_e32 v[54:55], v[22:23]
	v_mov_b64_e32 v[52:53], v[20:21]
	v_mov_b64_e32 v[50:51], v[18:19]
	v_mov_b64_e32 v[48:49], v[32:33]
	v_mov_b64_e32 v[46:47], v[30:31]
	v_mov_b64_e32 v[44:45], v[28:29]
	v_mov_b64_e32 v[42:43], v[26:27]
	v_mov_b64_e32 v[40:41], v[24:25]
	v_mov_b64_e32 v[38:39], v[22:23]
	v_mov_b64_e32 v[36:37], v[20:21]
	v_mov_b64_e32 v[34:35], v[18:19]
	s_or_b32 s21, s95, s12
	s_add_i32 s22, s15, s81
	s_add_i32 s23, s15, s33
	s_or_b32 s24, s95, s13
	s_add_i32 s25, s14, s81
	s_add_i32 s26, s14, s33
	s_add_i32 s27, s7, 0xffffff80
	s_or_b32 s28, s95, s9
	s_add_i32 s29, s30, s81
	s_add_i32 s30, s30, s33
	v_mov_b32_e32 v193, 0x7e800000
	v_and_b32_e32 v200, -16, v149
	v_and_b32_e32 v201, -16, v148
	s_mov_b32 s46, s38
	s_branch .LBB0_20
.LBB0_19:
	s_mov_b32 m0, s23
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_mov_b32 m0, s22
	v_cndmask_b32_e64 v148, 0, v148, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_mov_b32 m0, s21
	v_cvt_i32_f32_e32 v149, v148
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v150, v148
	v_cmp_lt_f32_e32 vcc, v148, v150
	s_add_i32 s31, s31, 6
	s_cmp_lt_i32 s31, s83
	v_subbrev_co_u32_e32 v148, vcc, 0, v149, vcc
	v_add_u32_e32 v148, 0x78, v148
	v_med3_i32 v148, v148, 1, v181
	v_cndmask_b32_e64 v202, v180, v148, s[6:7]
	v_sub_u32_e32 v148, 0x7f, v202
	v_cvt_f32_i32_e32 v148, v148
	s_cselect_b32 s6, s31, s92
	s_lshr_b32 s6, s6, 1
	s_add_i32 s6, s6, s96
	v_add_f32_e32 v203, v193, v148
	v_fma_f32 v82, v82, v195, v203
	v_fma_f32 v83, v83, v195, v203
	v_fma_f32 v86, v86, v195, v203
	v_fma_f32 v87, v87, v195, v203
	v_fma_f32 v90, v90, v195, v203
	v_fma_f32 v91, v91, v195, v203
	v_fma_f32 v94, v94, v195, v203
	v_fma_f32 v95, v95, v195, v203
	v_fma_f32 v98, v98, v195, v203
	v_fma_f32 v99, v99, v195, v203
	v_fma_f32 v102, v102, v195, v203
	v_fma_f32 v103, v103, v195, v203
	v_fma_f32 v106, v106, v195, v203
	v_fma_f32 v107, v107, v195, v203
	v_fma_f32 v110, v110, v195, v203
	v_fma_f32 v111, v111, v195, v203
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v98, v98
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	v_fma_f32 v112, v112, v195, v203
	v_fma_f32 v109, v109, v195, v203
	v_fma_f32 v108, v108, v195, v203
	v_fma_f32 v105, v105, v195, v203
	v_fma_f32 v104, v104, v195, v203
	v_fma_f32 v101, v101, v195, v203
	v_fma_f32 v100, v100, v195, v203
	v_fma_f32 v97, v97, v195, v203
	v_fma_f32 v96, v96, v195, v203
	v_fma_f32 v93, v93, v195, v203
	v_fma_f32 v92, v92, v195, v203
	v_fma_f32 v89, v89, v195, v203
	v_fma_f32 v88, v88, v195, v203
	v_fma_f32 v85, v85, v195, v203
	v_fma_f32 v84, v84, v195, v203
	v_fmac_f32_e32 v203, v113, v195
	s_lshl_b32 s6, s6, 2
	v_cvt_pk_fp8_f32 v148, v82, v83
	v_cvt_pk_fp8_f32 v149, v86, v87
	v_cvt_pk_fp8_f32 v150, v90, v91
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v98, v99
	v_cvt_pk_fp8_f32 v153, v102, v103
	v_cvt_pk_fp8_f32 v154, v106, v107
	v_cvt_pk_fp8_f32 v155, v110, v111
	v_exp_f32_e32 v82, v85
	v_exp_f32_e32 v83, v84
	v_exp_f32_e32 v84, v89
	v_exp_f32_e32 v85, v88
	v_exp_f32_e32 v86, v93
	v_exp_f32_e32 v87, v92
	v_exp_f32_e32 v88, v97
	v_exp_f32_e32 v89, v96
	v_exp_f32_e32 v90, v101
	v_exp_f32_e32 v91, v100
	v_exp_f32_e32 v92, v105
	v_exp_f32_e32 v93, v104
	v_exp_f32_e32 v94, v109
	v_exp_f32_e32 v95, v108
	v_exp_f32_e32 v96, v203
	v_exp_f32_e32 v97, v112
	s_buffer_load_dword s8, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v93, v92 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v91, v90 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v89, v88 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v87, v86 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v85, v84 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v83, v82 op_sel:[0,0,1]
	s_add_i32 s86, s86, 4
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	ds_read_b128 v[86:89], v196
	ds_read_b128 v[82:85], v115
	ds_read_b128 v[98:101], v115 offset:128
	ds_read_b128 v[102:105], v196 offset:128
	ds_read_b128 v[106:109], v115 offset:64
	ds_read_b128 v[110:113], v196 offset:64
	ds_read_b128 v[204:207], v115 offset:6144
	ds_read_b128 v[208:211], v196 offset:6144
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[212:215], v115 offset:6208
	ds_read_b128 v[216:219], v196 offset:6208
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[106:113], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[220:223], v115 offset:6272
	ds_read_b128 v[224:227], v196 offset:6272
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[98:105], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[204:211], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[204:205], v194 offset:24576
	ds_read_b64_tr_b8 v[206:207], v194 offset:26624
	ds_read_b64_tr_b8 v[208:209], v194 offset:28672
	ds_read_b64_tr_b8 v[210:211], v194 offset:30720
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[204:211], v[148:155], v[66:81], v186, v202 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[208:209], v197 offset:28672
	ds_read_b64_tr_b8 v[210:211], v197 offset:30720
	ds_read_b64_tr_b8 v[204:205], v197 offset:24576
	ds_read_b64_tr_b8 v[206:207], v197 offset:26624
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[212:219], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[220:227], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[212:213], v199 offset:24576
	ds_read_b64_tr_b8 v[214:215], v199 offset:26624
	ds_read_b64_tr_b8 v[216:217], v199 offset:28672
	ds_read_b64_tr_b8 v[218:219], v199 offset:30720
	ds_read_b64_tr_b8 v[220:221], v198 offset:24576
	ds_read_b64_tr_b8 v[222:223], v198 offset:26624
	ds_read_b64_tr_b8 v[224:225], v198 offset:28672
	ds_read_b64_tr_b8 v[226:227], v198 offset:30720
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[212:219], v[148:155], v[50:65], v186, v202 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[220:227], v[148:155], v[34:49], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[204:211], v[148:155], v[18:33], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v202 op_sel_hi:[0,0,0]
	s_setprio 0
	s_waitcnt vmcnt(3)
	s_barrier
	s_addk_i32 s27, 0xff00
	s_cmp_lt_i32 s86, s11
	s_cbranch_scc0 .LBB0_29
.LBB0_20:
	v_max_f32_e32 v148, v82, v82
	v_max_f32_e32 v149, v83, v83
	v_max_f32_e32 v148, v148, v149
	v_max3_f32 v148, v148, v84, v85
	v_max3_f32 v148, v148, v86, v87
	v_max3_f32 v148, v148, v88, v89
	v_max3_f32 v148, v148, v90, v91
	v_max3_f32 v148, v148, v92, v93
	v_max3_f32 v148, v148, v94, v95
	v_max3_f32 v148, v148, v96, v97
	v_max3_f32 v148, v148, v98, v99
	v_max3_f32 v148, v148, v100, v101
	v_max3_f32 v148, v148, v102, v103
	v_max3_f32 v148, v148, v104, v105
	v_max3_f32 v148, v148, v106, v107
	v_max3_f32 v148, v148, v108, v109
	s_min_i32 s6, s27, 64
	s_lshl_b32 s7, s8, 1
	v_max3_f32 v148, v148, v110, v111
	s_or_b32 s40, s7, s3
	s_mul_i32 s7, s6, 0xc0
	v_max3_f32 v148, v148, v112, v113
	s_max_i32 s38, s7, 0
	s_mul_i32 s7, s40, 0x3000
	v_mov_b32_e32 v149, v148
	s_mul_hi_u32 s8, s40, 0x3000
	s_add_u32 s36, s7, s64
	v_permlane32_swap_b32_e32 v148, v149
	s_addc_u32 s37, s8, s65
	s_lshl_b32 s6, s6, 7
	v_max_f32_e32 v148, v148, v148
	v_max_f32_e32 v149, v149, v149
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v149, v148, v149
	s_add_u32 s12, s6, s66
	v_fma_f32 v148, v149, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v149
	v_cmp_lt_f32_e32 vcc, s63, v148
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[34:35], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[34:35]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_22
	v_max_f32_e32 v148, v193, v193
	v_mul_f32_e64 v150, v195, -v149
	v_min_f32_e32 v148, v148, v150
	v_sub_f32_e32 v150, v148, v193
	v_exp_f32_e32 v150, v150
	v_mov_b32_e32 v193, v148
	v_fma_f32 v148, v149, v195, v148
	v_mul_f32_e32 v18, v18, v150
	v_mul_f32_e32 v19, v19, v150
	v_mul_f32_e32 v20, v20, v150
	v_mul_f32_e32 v21, v21, v150
	v_mul_f32_e32 v22, v22, v150
	v_mul_f32_e32 v23, v23, v150
	v_mul_f32_e32 v24, v24, v150
	v_mul_f32_e32 v25, v25, v150
	v_mul_f32_e32 v26, v26, v150
	v_mul_f32_e32 v27, v27, v150
	v_mul_f32_e32 v28, v28, v150
	v_mul_f32_e32 v29, v29, v150
	v_mul_f32_e32 v30, v30, v150
	v_mul_f32_e32 v31, v31, v150
	v_mul_f32_e32 v32, v32, v150
	v_mul_f32_e32 v33, v33, v150
	v_mul_f32_e32 v34, v34, v150
	v_mul_f32_e32 v35, v35, v150
	v_mul_f32_e32 v36, v36, v150
	v_mul_f32_e32 v37, v37, v150
	v_mul_f32_e32 v38, v38, v150
	v_mul_f32_e32 v39, v39, v150
	v_mul_f32_e32 v40, v40, v150
	v_mul_f32_e32 v41, v41, v150
	v_mul_f32_e32 v42, v42, v150
	v_mul_f32_e32 v43, v43, v150
	v_mul_f32_e32 v44, v44, v150
	v_mul_f32_e32 v45, v45, v150
	v_mul_f32_e32 v46, v46, v150
	v_mul_f32_e32 v47, v47, v150
	v_mul_f32_e32 v48, v48, v150
	v_mul_f32_e32 v49, v49, v150
	v_mul_f32_e32 v50, v50, v150
	v_mul_f32_e32 v51, v51, v150
	v_mul_f32_e32 v52, v52, v150
	v_mul_f32_e32 v53, v53, v150
	v_mul_f32_e32 v54, v54, v150
	v_mul_f32_e32 v55, v55, v150
	v_mul_f32_e32 v56, v56, v150
	v_mul_f32_e32 v57, v57, v150
	v_mul_f32_e32 v58, v58, v150
	v_mul_f32_e32 v59, v59, v150
	v_mul_f32_e32 v60, v60, v150
	v_mul_f32_e32 v61, v61, v150
	v_mul_f32_e32 v62, v62, v150
	v_mul_f32_e32 v63, v63, v150
	v_mul_f32_e32 v64, v64, v150
	v_mul_f32_e32 v65, v65, v150
	v_mul_f32_e32 v66, v66, v150
	v_mul_f32_e32 v67, v67, v150
	v_mul_f32_e32 v68, v68, v150
	v_mul_f32_e32 v69, v69, v150
	v_mul_f32_e32 v70, v70, v150
	v_mul_f32_e32 v71, v71, v150
	v_mul_f32_e32 v72, v72, v150
	v_mul_f32_e32 v73, v73, v150
	v_mul_f32_e32 v74, v74, v150
	v_mul_f32_e32 v75, v75, v150
	v_mul_f32_e32 v76, v76, v150
	v_mul_f32_e32 v77, v77, v150
	v_mul_f32_e32 v78, v78, v150
	v_mul_f32_e32 v79, v79, v150
	v_mul_f32_e32 v80, v80, v150
	v_mul_f32_e32 v81, v81, v150
	v_mul_f32_e32 v2, v2, v150
	v_mul_f32_e32 v3, v3, v150
	v_mul_f32_e32 v4, v4, v150
	v_mul_f32_e32 v5, v5, v150
	v_mul_f32_e32 v6, v6, v150
	v_mul_f32_e32 v7, v7, v150
	v_mul_f32_e32 v8, v8, v150
	v_mul_f32_e32 v9, v9, v150
	v_mul_f32_e32 v10, v10, v150
	v_mul_f32_e32 v11, v11, v150
	v_mul_f32_e32 v12, v12, v150
	v_mul_f32_e32 v13, v13, v150
	v_mul_f32_e32 v14, v14, v150
	v_mul_f32_e32 v15, v15, v150
	v_mul_f32_e32 v16, v16, v150
	v_mul_f32_e32 v17, v17, v150
.LBB0_22:
	s_mov_b32 m0, s26
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_mov_b32 m0, s25
	v_cndmask_b32_e64 v148, 0, v148, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_mov_b32 m0, s24
	v_cvt_i32_f32_e32 v149, v148
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v150, v148
	v_cmp_lt_f32_e32 vcc, v148, v150
	s_add_i32 s31, s3, s86
	s_nop 0
	v_subbrev_co_u32_e32 v148, vcc, 0, v149, vcc
	v_add_u32_e32 v148, 0x78, v148
	v_med3_i32 v148, v148, 1, v181
	v_cndmask_b32_e64 v202, v180, v148, s[6:7]
	v_sub_u32_e32 v148, 0x7f, v202
	v_cvt_f32_i32_e32 v148, v148
	s_add_i32 s6, s31, 3
	s_cmp_lt_i32 s6, s83
	s_cselect_b32 s6, s6, s92
	v_add_f32_e32 v203, v193, v148
	v_fma_f32 v82, v82, v195, v203
	v_fma_f32 v83, v83, v195, v203
	v_fma_f32 v86, v86, v195, v203
	v_fma_f32 v87, v87, v195, v203
	v_fma_f32 v90, v90, v195, v203
	v_fma_f32 v91, v91, v195, v203
	v_fma_f32 v94, v94, v195, v203
	v_fma_f32 v95, v95, v195, v203
	v_fma_f32 v98, v98, v195, v203
	v_fma_f32 v99, v99, v195, v203
	v_fma_f32 v102, v102, v195, v203
	v_fma_f32 v103, v103, v195, v203
	v_fma_f32 v106, v106, v195, v203
	v_fma_f32 v107, v107, v195, v203
	v_fma_f32 v110, v110, v195, v203
	v_fma_f32 v111, v111, v195, v203
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v98, v98
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	s_lshr_b32 s6, s6, 1
	s_add_i32 s6, s6, s96
	v_fma_f32 v112, v112, v195, v203
	v_fma_f32 v109, v109, v195, v203
	v_fma_f32 v108, v108, v195, v203
	v_fma_f32 v105, v105, v195, v203
	v_fma_f32 v104, v104, v195, v203
	v_fma_f32 v101, v101, v195, v203
	v_fma_f32 v100, v100, v195, v203
	v_fma_f32 v97, v97, v195, v203
	v_fma_f32 v96, v96, v195, v203
	v_fma_f32 v93, v93, v195, v203
	v_fma_f32 v92, v92, v195, v203
	v_fma_f32 v89, v89, v195, v203
	v_fma_f32 v88, v88, v195, v203
	v_fma_f32 v85, v85, v195, v203
	v_fma_f32 v84, v84, v195, v203
	v_fmac_f32_e32 v203, v113, v195
	s_lshl_b32 s6, s6, 2
	v_cvt_pk_fp8_f32 v148, v82, v83
	v_cvt_pk_fp8_f32 v149, v86, v87
	v_cvt_pk_fp8_f32 v150, v90, v91
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v98, v99
	v_cvt_pk_fp8_f32 v153, v102, v103
	v_cvt_pk_fp8_f32 v154, v106, v107
	v_cvt_pk_fp8_f32 v155, v110, v111
	v_exp_f32_e32 v82, v85
	v_exp_f32_e32 v83, v84
	v_exp_f32_e32 v84, v89
	v_exp_f32_e32 v85, v88
	v_exp_f32_e32 v86, v93
	v_exp_f32_e32 v87, v92
	v_exp_f32_e32 v88, v97
	v_exp_f32_e32 v89, v96
	v_exp_f32_e32 v90, v101
	v_exp_f32_e32 v91, v100
	v_exp_f32_e32 v92, v105
	v_exp_f32_e32 v93, v104
	v_exp_f32_e32 v94, v109
	v_exp_f32_e32 v95, v108
	v_exp_f32_e32 v96, v203
	v_exp_f32_e32 v97, v112
	s_buffer_load_dword s6, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v93, v92 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v91, v90 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v89, v88 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v87, v86 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v85, v84 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v83, v82 op_sel:[0,0,1]
	s_nop 0
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	ds_read_b128 v[86:89], v196 offset:12288
	ds_read_b128 v[82:85], v115 offset:12288
	ds_read_b128 v[98:101], v115 offset:12416
	ds_read_b128 v[102:105], v196 offset:12416
	ds_read_b128 v[106:109], v115 offset:12352
	ds_read_b128 v[110:113], v196 offset:12352
	ds_read_b128 v[204:207], v115 offset:18432
	ds_read_b128 v[208:211], v196 offset:18432
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[212:215], v115 offset:18496
	ds_read_b128 v[216:219], v196 offset:18496
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[106:113], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[220:223], v115 offset:18560
	ds_read_b128 v[224:227], v196 offset:18560
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[98:105], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[204:211], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[204:205], v194
	ds_read_b64_tr_b8 v[206:207], v194 offset:2048
	ds_read_b64_tr_b8 v[208:209], v194 offset:4096
	ds_read_b64_tr_b8 v[210:211], v194 offset:6144
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[204:211], v[148:155], v[66:81], v186, v202 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[208:209], v197 offset:4096
	ds_read_b64_tr_b8 v[210:211], v197 offset:6144
	ds_read_b64_tr_b8 v[204:205], v197
	ds_read_b64_tr_b8 v[206:207], v197 offset:2048
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[212:219], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[220:227], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[212:213], v199
	ds_read_b64_tr_b8 v[214:215], v199 offset:2048
	ds_read_b64_tr_b8 v[216:217], v199 offset:4096
	ds_read_b64_tr_b8 v[218:219], v199 offset:6144
	ds_read_b64_tr_b8 v[220:221], v198
	ds_read_b64_tr_b8 v[222:223], v198 offset:2048
	ds_read_b64_tr_b8 v[224:225], v198 offset:4096
	ds_read_b64_tr_b8 v[226:227], v198 offset:6144
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[212:219], v[148:155], v[50:65], v186, v202 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[220:227], v[148:155], v[34:49], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[204:211], v[148:155], v[18:33], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v202 op_sel_hi:[0,0,0]
	s_setprio 0
	s_waitcnt vmcnt(3)
	s_barrier
	v_max_f32_e32 v148, v82, v82
	v_max_f32_e32 v149, v83, v83
	v_max_f32_e32 v148, v148, v149
	v_max3_f32 v148, v148, v84, v85
	v_max3_f32 v148, v148, v86, v87
	v_max3_f32 v148, v148, v88, v89
	v_max3_f32 v148, v148, v90, v91
	v_max3_f32 v148, v148, v92, v93
	v_max3_f32 v148, v148, v94, v95
	v_max3_f32 v148, v148, v96, v97
	v_max3_f32 v148, v148, v98, v99
	v_max3_f32 v148, v148, v100, v101
	v_max3_f32 v148, v148, v102, v103
	v_max3_f32 v148, v148, v104, v105
	v_max3_f32 v148, v148, v106, v107
	s_lshl_b32 s6, s6, 1
	s_sub_i32 s7, s27, 64
	v_max3_f32 v148, v148, v108, v109
	s_min_i32 s7, s7, 64
	s_or_b32 s6, s3, s6
	v_max3_f32 v148, v148, v110, v111
	s_xor_b32 s40, s6, 1
	s_mul_i32 s6, s7, 0xc0
	v_max3_f32 v148, v148, v112, v113
	s_max_i32 s38, s6, 0
	s_mul_i32 s6, s40, 0x3000
	v_mov_b32_e32 v149, v148
	s_mul_hi_u32 s8, s40, 0x3000
	s_add_u32 s36, s6, s64
	v_permlane32_swap_b32_e32 v148, v149
	s_addc_u32 s37, s8, s65
	s_lshl_b32 s6, s7, 7
	v_max_f32_e32 v148, v148, v148
	v_max_f32_e32 v149, v149, v149
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v149, v148, v149
	s_add_u32 s12, s6, s66
	v_fma_f32 v148, v149, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v149
	v_cmp_lt_f32_e32 vcc, s63, v148
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[34:35], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[34:35]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_24
	v_max_f32_e32 v148, v193, v193
	v_mul_f32_e64 v150, v195, -v149
	v_min_f32_e32 v148, v148, v150
	v_sub_f32_e32 v150, v148, v193
	v_exp_f32_e32 v150, v150
	v_mov_b32_e32 v193, v148
	v_fma_f32 v148, v149, v195, v148
	v_mul_f32_e32 v18, v18, v150
	v_mul_f32_e32 v19, v19, v150
	v_mul_f32_e32 v20, v20, v150
	v_mul_f32_e32 v21, v21, v150
	v_mul_f32_e32 v22, v22, v150
	v_mul_f32_e32 v23, v23, v150
	v_mul_f32_e32 v24, v24, v150
	v_mul_f32_e32 v25, v25, v150
	v_mul_f32_e32 v26, v26, v150
	v_mul_f32_e32 v27, v27, v150
	v_mul_f32_e32 v28, v28, v150
	v_mul_f32_e32 v29, v29, v150
	v_mul_f32_e32 v30, v30, v150
	v_mul_f32_e32 v31, v31, v150
	v_mul_f32_e32 v32, v32, v150
	v_mul_f32_e32 v33, v33, v150
	v_mul_f32_e32 v34, v34, v150
	v_mul_f32_e32 v35, v35, v150
	v_mul_f32_e32 v36, v36, v150
	v_mul_f32_e32 v37, v37, v150
	v_mul_f32_e32 v38, v38, v150
	v_mul_f32_e32 v39, v39, v150
	v_mul_f32_e32 v40, v40, v150
	v_mul_f32_e32 v41, v41, v150
	v_mul_f32_e32 v42, v42, v150
	v_mul_f32_e32 v43, v43, v150
	v_mul_f32_e32 v44, v44, v150
	v_mul_f32_e32 v45, v45, v150
	v_mul_f32_e32 v46, v46, v150
	v_mul_f32_e32 v47, v47, v150
	v_mul_f32_e32 v48, v48, v150
	v_mul_f32_e32 v49, v49, v150
	v_mul_f32_e32 v50, v50, v150
	v_mul_f32_e32 v51, v51, v150
	v_mul_f32_e32 v52, v52, v150
	v_mul_f32_e32 v53, v53, v150
	v_mul_f32_e32 v54, v54, v150
	v_mul_f32_e32 v55, v55, v150
	v_mul_f32_e32 v56, v56, v150
	v_mul_f32_e32 v57, v57, v150
	v_mul_f32_e32 v58, v58, v150
	v_mul_f32_e32 v59, v59, v150
	v_mul_f32_e32 v60, v60, v150
	v_mul_f32_e32 v61, v61, v150
	v_mul_f32_e32 v62, v62, v150
	v_mul_f32_e32 v63, v63, v150
	v_mul_f32_e32 v64, v64, v150
	v_mul_f32_e32 v65, v65, v150
	v_mul_f32_e32 v66, v66, v150
	v_mul_f32_e32 v67, v67, v150
	v_mul_f32_e32 v68, v68, v150
	v_mul_f32_e32 v69, v69, v150
	v_mul_f32_e32 v70, v70, v150
	v_mul_f32_e32 v71, v71, v150
	v_mul_f32_e32 v72, v72, v150
	v_mul_f32_e32 v73, v73, v150
	v_mul_f32_e32 v74, v74, v150
	v_mul_f32_e32 v75, v75, v150
	v_mul_f32_e32 v76, v76, v150
	v_mul_f32_e32 v77, v77, v150
	v_mul_f32_e32 v78, v78, v150
	v_mul_f32_e32 v79, v79, v150
	v_mul_f32_e32 v80, v80, v150
	v_mul_f32_e32 v81, v81, v150
	v_mul_f32_e32 v2, v2, v150
	v_mul_f32_e32 v3, v3, v150
	v_mul_f32_e32 v4, v4, v150
	v_mul_f32_e32 v5, v5, v150
	v_mul_f32_e32 v6, v6, v150
	v_mul_f32_e32 v7, v7, v150
	v_mul_f32_e32 v8, v8, v150
	v_mul_f32_e32 v9, v9, v150
	v_mul_f32_e32 v10, v10, v150
	v_mul_f32_e32 v11, v11, v150
	v_mul_f32_e32 v12, v12, v150
	v_mul_f32_e32 v13, v13, v150
	v_mul_f32_e32 v14, v14, v150
	v_mul_f32_e32 v15, v15, v150
	v_mul_f32_e32 v16, v16, v150
	v_mul_f32_e32 v17, v17, v150
.LBB0_24:
	s_mov_b32 m0, s30
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_mov_b32 m0, s29
	v_cndmask_b32_e64 v148, 0, v148, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_mov_b32 m0, s28
	v_cvt_i32_f32_e32 v149, v148
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v150, v148
	v_cmp_lt_f32_e32 vcc, v148, v150
	s_nop 1
	v_subbrev_co_u32_e32 v148, vcc, 0, v149, vcc
	v_add_u32_e32 v148, 0x78, v148
	v_med3_i32 v148, v148, 1, v181
	v_cndmask_b32_e64 v202, v180, v148, s[6:7]
	v_sub_u32_e32 v148, 0x7f, v202
	v_cvt_f32_i32_e32 v148, v148
	s_add_i32 s6, s31, 4
	s_cmp_lt_i32 s6, s83
	s_cselect_b32 s6, s6, s92
	v_add_f32_e32 v203, v193, v148
	v_fma_f32 v82, v82, v195, v203
	v_fma_f32 v83, v83, v195, v203
	v_fma_f32 v86, v86, v195, v203
	v_fma_f32 v87, v87, v195, v203
	v_fma_f32 v90, v90, v195, v203
	v_fma_f32 v91, v91, v195, v203
	v_fma_f32 v94, v94, v195, v203
	v_fma_f32 v95, v95, v195, v203
	v_fma_f32 v98, v98, v195, v203
	v_fma_f32 v99, v99, v195, v203
	v_fma_f32 v102, v102, v195, v203
	v_fma_f32 v103, v103, v195, v203
	v_fma_f32 v106, v106, v195, v203
	v_fma_f32 v107, v107, v195, v203
	v_fma_f32 v110, v110, v195, v203
	v_fma_f32 v111, v111, v195, v203
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v98, v98
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	s_lshr_b32 s6, s6, 1
	s_add_i32 s6, s6, s96
	v_fma_f32 v112, v112, v195, v203
	v_fma_f32 v109, v109, v195, v203
	v_fma_f32 v108, v108, v195, v203
	v_fma_f32 v105, v105, v195, v203
	v_fma_f32 v104, v104, v195, v203
	v_fma_f32 v101, v101, v195, v203
	v_fma_f32 v100, v100, v195, v203
	v_fma_f32 v97, v97, v195, v203
	v_fma_f32 v96, v96, v195, v203
	v_fma_f32 v93, v93, v195, v203
	v_fma_f32 v92, v92, v195, v203
	v_fma_f32 v89, v89, v195, v203
	v_fma_f32 v88, v88, v195, v203
	v_fma_f32 v85, v85, v195, v203
	v_fma_f32 v84, v84, v195, v203
	v_fmac_f32_e32 v203, v113, v195
	s_lshl_b32 s6, s6, 2
	v_cvt_pk_fp8_f32 v148, v82, v83
	v_cvt_pk_fp8_f32 v149, v86, v87
	v_cvt_pk_fp8_f32 v150, v90, v91
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v98, v99
	v_cvt_pk_fp8_f32 v153, v102, v103
	v_cvt_pk_fp8_f32 v154, v106, v107
	v_cvt_pk_fp8_f32 v155, v110, v111
	v_exp_f32_e32 v82, v85
	v_exp_f32_e32 v83, v84
	v_exp_f32_e32 v84, v89
	v_exp_f32_e32 v85, v88
	v_exp_f32_e32 v86, v93
	v_exp_f32_e32 v87, v92
	v_exp_f32_e32 v88, v97
	v_exp_f32_e32 v89, v96
	v_exp_f32_e32 v90, v101
	v_exp_f32_e32 v91, v100
	v_exp_f32_e32 v92, v105
	v_exp_f32_e32 v93, v104
	v_exp_f32_e32 v94, v109
	v_exp_f32_e32 v95, v108
	v_exp_f32_e32 v96, v203
	v_exp_f32_e32 v97, v112
	s_buffer_load_dword s6, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v93, v92 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v91, v90 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v89, v88 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v87, v86 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v85, v84 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v83, v82 op_sel:[0,0,1]
	s_nop 0
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	ds_read_b128 v[86:89], v200
	ds_read_b128 v[82:85], v201
	ds_read_b128 v[98:101], v201 offset:128
	ds_read_b128 v[102:105], v200 offset:128
	ds_read_b128 v[106:109], v201 offset:64
	ds_read_b128 v[110:113], v200 offset:64
	ds_read_b128 v[204:207], v201 offset:6144
	ds_read_b128 v[208:211], v200 offset:6144
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[212:215], v201 offset:6208
	ds_read_b128 v[216:219], v200 offset:6208
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[106:113], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[220:223], v201 offset:6272
	ds_read_b128 v[224:227], v200 offset:6272
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[98:105], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[204:211], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[204:205], v194 offset:8192
	ds_read_b64_tr_b8 v[206:207], v194 offset:10240
	ds_read_b64_tr_b8 v[208:209], v194 offset:12288
	ds_read_b64_tr_b8 v[210:211], v194 offset:14336
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[204:211], v[148:155], v[66:81], v186, v202 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[208:209], v197 offset:12288
	ds_read_b64_tr_b8 v[210:211], v197 offset:14336
	ds_read_b64_tr_b8 v[204:205], v197 offset:8192
	ds_read_b64_tr_b8 v[206:207], v197 offset:10240
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[212:219], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[220:227], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[212:213], v199 offset:8192
	ds_read_b64_tr_b8 v[214:215], v199 offset:10240
	ds_read_b64_tr_b8 v[216:217], v199 offset:12288
	ds_read_b64_tr_b8 v[218:219], v199 offset:14336
	ds_read_b64_tr_b8 v[220:221], v198 offset:8192
	ds_read_b64_tr_b8 v[222:223], v198 offset:10240
	ds_read_b64_tr_b8 v[224:225], v198 offset:12288
	ds_read_b64_tr_b8 v[226:227], v198 offset:14336
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[212:219], v[148:155], v[50:65], v186, v202 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[220:227], v[148:155], v[34:49], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[204:211], v[148:155], v[18:33], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v202 op_sel_hi:[0,0,0]
	s_setprio 0
	s_waitcnt vmcnt(3)
	s_barrier
	v_max_f32_e32 v148, v82, v82
	v_max_f32_e32 v149, v83, v83
	v_max_f32_e32 v148, v148, v149
	v_max3_f32 v148, v148, v84, v85
	v_max3_f32 v148, v148, v86, v87
	v_max3_f32 v148, v148, v88, v89
	v_max3_f32 v148, v148, v90, v91
	v_max3_f32 v148, v148, v92, v93
	v_max3_f32 v148, v148, v94, v95
	v_max3_f32 v148, v148, v96, v97
	v_max3_f32 v148, v148, v98, v99
	v_max3_f32 v148, v148, v100, v101
	v_max3_f32 v148, v148, v102, v103
	v_max3_f32 v148, v148, v104, v105
	v_max3_f32 v148, v148, v106, v107
	s_add_i32 s7, s27, 0xffffff80
	v_max3_f32 v148, v148, v108, v109
	s_min_i32 s7, s7, 64
	s_lshl_b32 s6, s6, 1
	v_max3_f32 v148, v148, v110, v111
	s_or_b32 s40, s6, s3
	s_mul_i32 s6, s7, 0xc0
	v_max3_f32 v148, v148, v112, v113
	s_max_i32 s38, s6, 0
	s_mul_i32 s6, s40, 0x3000
	v_mov_b32_e32 v149, v148
	s_mul_hi_u32 s8, s40, 0x3000
	s_add_u32 s36, s6, s64
	v_permlane32_swap_b32_e32 v148, v149
	s_addc_u32 s37, s8, s65
	s_lshl_b32 s6, s7, 7
	v_max_f32_e32 v148, v148, v148
	v_max_f32_e32 v149, v149, v149
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v149, v148, v149
	s_add_u32 s12, s6, s66
	v_fma_f32 v148, v149, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v149
	v_cmp_lt_f32_e32 vcc, s63, v148
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[34:35], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[34:35]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_26
	v_max_f32_e32 v148, v193, v193
	v_mul_f32_e64 v150, v195, -v149
	v_min_f32_e32 v148, v148, v150
	v_sub_f32_e32 v150, v148, v193
	v_exp_f32_e32 v150, v150
	v_mov_b32_e32 v193, v148
	v_fma_f32 v148, v149, v195, v148
	v_mul_f32_e32 v18, v18, v150
	v_mul_f32_e32 v19, v19, v150
	v_mul_f32_e32 v20, v20, v150
	v_mul_f32_e32 v21, v21, v150
	v_mul_f32_e32 v22, v22, v150
	v_mul_f32_e32 v23, v23, v150
	v_mul_f32_e32 v24, v24, v150
	v_mul_f32_e32 v25, v25, v150
	v_mul_f32_e32 v26, v26, v150
	v_mul_f32_e32 v27, v27, v150
	v_mul_f32_e32 v28, v28, v150
	v_mul_f32_e32 v29, v29, v150
	v_mul_f32_e32 v30, v30, v150
	v_mul_f32_e32 v31, v31, v150
	v_mul_f32_e32 v32, v32, v150
	v_mul_f32_e32 v33, v33, v150
	v_mul_f32_e32 v34, v34, v150
	v_mul_f32_e32 v35, v35, v150
	v_mul_f32_e32 v36, v36, v150
	v_mul_f32_e32 v37, v37, v150
	v_mul_f32_e32 v38, v38, v150
	v_mul_f32_e32 v39, v39, v150
	v_mul_f32_e32 v40, v40, v150
	v_mul_f32_e32 v41, v41, v150
	v_mul_f32_e32 v42, v42, v150
	v_mul_f32_e32 v43, v43, v150
	v_mul_f32_e32 v44, v44, v150
	v_mul_f32_e32 v45, v45, v150
	v_mul_f32_e32 v46, v46, v150
	v_mul_f32_e32 v47, v47, v150
	v_mul_f32_e32 v48, v48, v150
	v_mul_f32_e32 v49, v49, v150
	v_mul_f32_e32 v50, v50, v150
	v_mul_f32_e32 v51, v51, v150
	v_mul_f32_e32 v52, v52, v150
	v_mul_f32_e32 v53, v53, v150
	v_mul_f32_e32 v54, v54, v150
	v_mul_f32_e32 v55, v55, v150
	v_mul_f32_e32 v56, v56, v150
	v_mul_f32_e32 v57, v57, v150
	v_mul_f32_e32 v58, v58, v150
	v_mul_f32_e32 v59, v59, v150
	v_mul_f32_e32 v60, v60, v150
	v_mul_f32_e32 v61, v61, v150
	v_mul_f32_e32 v62, v62, v150
	v_mul_f32_e32 v63, v63, v150
	v_mul_f32_e32 v64, v64, v150
	v_mul_f32_e32 v65, v65, v150
	v_mul_f32_e32 v66, v66, v150
	v_mul_f32_e32 v67, v67, v150
	v_mul_f32_e32 v68, v68, v150
	v_mul_f32_e32 v69, v69, v150
	v_mul_f32_e32 v70, v70, v150
	v_mul_f32_e32 v71, v71, v150
	v_mul_f32_e32 v72, v72, v150
	v_mul_f32_e32 v73, v73, v150
	v_mul_f32_e32 v74, v74, v150
	v_mul_f32_e32 v75, v75, v150
	v_mul_f32_e32 v76, v76, v150
	v_mul_f32_e32 v77, v77, v150
	v_mul_f32_e32 v78, v78, v150
	v_mul_f32_e32 v79, v79, v150
	v_mul_f32_e32 v80, v80, v150
	v_mul_f32_e32 v81, v81, v150
	v_mul_f32_e32 v2, v2, v150
	v_mul_f32_e32 v3, v3, v150
	v_mul_f32_e32 v4, v4, v150
	v_mul_f32_e32 v5, v5, v150
	v_mul_f32_e32 v6, v6, v150
	v_mul_f32_e32 v7, v7, v150
	v_mul_f32_e32 v8, v8, v150
	v_mul_f32_e32 v9, v9, v150
	v_mul_f32_e32 v10, v10, v150
	v_mul_f32_e32 v11, v11, v150
	v_mul_f32_e32 v12, v12, v150
	v_mul_f32_e32 v13, v13, v150
	v_mul_f32_e32 v14, v14, v150
	v_mul_f32_e32 v15, v15, v150
	v_mul_f32_e32 v16, v16, v150
	v_mul_f32_e32 v17, v17, v150
.LBB0_26:
	s_mov_b32 m0, s20
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_mov_b32 m0, s19
	v_cndmask_b32_e64 v148, 0, v148, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_mov_b32 m0, s18
	v_cvt_i32_f32_e32 v149, v148
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v150, v148
	v_cmp_lt_f32_e32 vcc, v148, v150
	s_nop 1
	v_subbrev_co_u32_e32 v148, vcc, 0, v149, vcc
	v_add_u32_e32 v148, 0x78, v148
	v_med3_i32 v148, v148, 1, v181
	v_cndmask_b32_e64 v202, v180, v148, s[6:7]
	v_sub_u32_e32 v148, 0x7f, v202
	v_cvt_f32_i32_e32 v148, v148
	s_add_i32 s6, s31, 5
	s_cmp_lt_i32 s6, s83
	s_cselect_b32 s6, s6, s92
	v_add_f32_e32 v203, v193, v148
	v_fma_f32 v82, v82, v195, v203
	v_fma_f32 v83, v83, v195, v203
	v_fma_f32 v86, v86, v195, v203
	v_fma_f32 v87, v87, v195, v203
	v_fma_f32 v90, v90, v195, v203
	v_fma_f32 v91, v91, v195, v203
	v_fma_f32 v94, v94, v195, v203
	v_fma_f32 v95, v95, v195, v203
	v_fma_f32 v98, v98, v195, v203
	v_fma_f32 v99, v99, v195, v203
	v_fma_f32 v102, v102, v195, v203
	v_fma_f32 v103, v103, v195, v203
	v_fma_f32 v106, v106, v195, v203
	v_fma_f32 v107, v107, v195, v203
	v_fma_f32 v110, v110, v195, v203
	v_fma_f32 v111, v111, v195, v203
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v98, v98
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	s_lshr_b32 s6, s6, 1
	s_add_i32 s6, s6, s96
	v_fma_f32 v112, v112, v195, v203
	v_fma_f32 v109, v109, v195, v203
	v_fma_f32 v108, v108, v195, v203
	v_fma_f32 v105, v105, v195, v203
	v_fma_f32 v104, v104, v195, v203
	v_fma_f32 v101, v101, v195, v203
	v_fma_f32 v100, v100, v195, v203
	v_fma_f32 v97, v97, v195, v203
	v_fma_f32 v96, v96, v195, v203
	v_fma_f32 v93, v93, v195, v203
	v_fma_f32 v92, v92, v195, v203
	v_fma_f32 v89, v89, v195, v203
	v_fma_f32 v88, v88, v195, v203
	v_fma_f32 v85, v85, v195, v203
	v_fma_f32 v84, v84, v195, v203
	v_fmac_f32_e32 v203, v113, v195
	s_lshl_b32 s6, s6, 2
	v_cvt_pk_fp8_f32 v148, v82, v83
	v_cvt_pk_fp8_f32 v149, v86, v87
	v_cvt_pk_fp8_f32 v150, v90, v91
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v98, v99
	v_cvt_pk_fp8_f32 v153, v102, v103
	v_cvt_pk_fp8_f32 v154, v106, v107
	v_cvt_pk_fp8_f32 v155, v110, v111
	v_exp_f32_e32 v82, v85
	v_exp_f32_e32 v83, v84
	v_exp_f32_e32 v84, v89
	v_exp_f32_e32 v85, v88
	v_exp_f32_e32 v86, v93
	v_exp_f32_e32 v87, v92
	v_exp_f32_e32 v88, v97
	v_exp_f32_e32 v89, v96
	v_exp_f32_e32 v90, v101
	v_exp_f32_e32 v91, v100
	v_exp_f32_e32 v92, v105
	v_exp_f32_e32 v93, v104
	v_exp_f32_e32 v94, v109
	v_exp_f32_e32 v95, v108
	v_exp_f32_e32 v96, v203
	v_exp_f32_e32 v97, v112
	s_buffer_load_dword s6, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v93, v92 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v91, v90 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v89, v88 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v87, v86 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v85, v84 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v83, v82 op_sel:[0,0,1]
	s_nop 0
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	ds_read_b128 v[86:89], v200 offset:12288
	ds_read_b128 v[82:85], v201 offset:12288
	ds_read_b128 v[98:101], v201 offset:12416
	ds_read_b128 v[102:105], v200 offset:12416
	ds_read_b128 v[106:109], v201 offset:12352
	ds_read_b128 v[110:113], v200 offset:12352
	ds_read_b128 v[204:207], v201 offset:18432
	ds_read_b128 v[208:211], v200 offset:18432
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[212:215], v201 offset:18496
	ds_read_b128 v[216:219], v200 offset:18496
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[106:113], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[220:223], v201 offset:18560
	ds_read_b128 v[224:227], v200 offset:18560
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[98:105], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[204:211], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[204:205], v194 offset:16384
	ds_read_b64_tr_b8 v[206:207], v194 offset:18432
	ds_read_b64_tr_b8 v[208:209], v194 offset:20480
	ds_read_b64_tr_b8 v[210:211], v194 offset:22528
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[204:211], v[148:155], v[66:81], v186, v202 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[208:209], v197 offset:20480
	ds_read_b64_tr_b8 v[210:211], v197 offset:22528
	ds_read_b64_tr_b8 v[204:205], v197 offset:16384
	ds_read_b64_tr_b8 v[206:207], v197 offset:18432
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[212:219], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[220:227], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[212:213], v199 offset:16384
	ds_read_b64_tr_b8 v[214:215], v199 offset:18432
	ds_read_b64_tr_b8 v[216:217], v199 offset:20480
	ds_read_b64_tr_b8 v[218:219], v199 offset:22528
	ds_read_b64_tr_b8 v[220:221], v198 offset:16384
	ds_read_b64_tr_b8 v[222:223], v198 offset:18432
	ds_read_b64_tr_b8 v[224:225], v198 offset:20480
	ds_read_b64_tr_b8 v[226:227], v198 offset:22528
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[212:219], v[148:155], v[50:65], v186, v202 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[220:227], v[148:155], v[34:49], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[204:211], v[148:155], v[18:33], v186, v202 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v202 op_sel_hi:[0,0,0]
	s_setprio 0
	s_waitcnt vmcnt(3)
	s_barrier
	v_max_f32_e32 v148, v82, v82
	v_max_f32_e32 v149, v83, v83
	v_max_f32_e32 v148, v148, v149
	v_max3_f32 v148, v148, v84, v85
	v_max3_f32 v148, v148, v86, v87
	v_max3_f32 v148, v148, v88, v89
	v_max3_f32 v148, v148, v90, v91
	v_max3_f32 v148, v148, v92, v93
	v_max3_f32 v148, v148, v94, v95
	v_max3_f32 v148, v148, v96, v97
	v_max3_f32 v148, v148, v98, v99
	v_max3_f32 v148, v148, v100, v101
	v_max3_f32 v148, v148, v102, v103
	v_max3_f32 v148, v148, v104, v105
	v_max3_f32 v148, v148, v106, v107
	s_add_i32 s7, s27, 0xffffff40
	v_max3_f32 v148, v148, v108, v109
	s_min_i32 s7, s7, 64
	s_lshl_b32 s6, s6, 1
	v_max3_f32 v148, v148, v110, v111
	s_or_b32 s40, s6, s17
	s_mul_i32 s6, s7, 0xc0
	v_max3_f32 v148, v148, v112, v113
	s_max_i32 s38, s6, 0
	s_mul_i32 s6, s40, 0x3000
	v_mov_b32_e32 v149, v148
	s_mul_hi_u32 s8, s40, 0x3000
	s_add_u32 s36, s6, s64
	v_permlane32_swap_b32_e32 v148, v149
	s_addc_u32 s37, s8, s65
	s_lshl_b32 s6, s7, 7
	v_max_f32_e32 v148, v148, v148
	v_max_f32_e32 v149, v149, v149
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v149, v148, v149
	s_add_u32 s12, s6, s66
	v_fma_f32 v148, v149, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v149
	v_cmp_lt_f32_e32 vcc, s63, v148
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[34:35], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[34:35]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_19
	v_max_f32_e32 v148, v193, v193
	v_mul_f32_e64 v150, v195, -v149
	v_min_f32_e32 v148, v148, v150
	v_sub_f32_e32 v150, v148, v193
	v_exp_f32_e32 v150, v150
	v_mov_b32_e32 v193, v148
	v_fma_f32 v148, v149, v195, v148
	v_mul_f32_e32 v18, v18, v150
	v_mul_f32_e32 v19, v19, v150
	v_mul_f32_e32 v20, v20, v150
	v_mul_f32_e32 v21, v21, v150
	v_mul_f32_e32 v22, v22, v150
	v_mul_f32_e32 v23, v23, v150
	v_mul_f32_e32 v24, v24, v150
	v_mul_f32_e32 v25, v25, v150
	v_mul_f32_e32 v26, v26, v150
	v_mul_f32_e32 v27, v27, v150
	v_mul_f32_e32 v28, v28, v150
	v_mul_f32_e32 v29, v29, v150
	v_mul_f32_e32 v30, v30, v150
	v_mul_f32_e32 v31, v31, v150
	v_mul_f32_e32 v32, v32, v150
	v_mul_f32_e32 v33, v33, v150
	v_mul_f32_e32 v34, v34, v150
	v_mul_f32_e32 v35, v35, v150
	v_mul_f32_e32 v36, v36, v150
	v_mul_f32_e32 v37, v37, v150
	v_mul_f32_e32 v38, v38, v150
	v_mul_f32_e32 v39, v39, v150
	v_mul_f32_e32 v40, v40, v150
	v_mul_f32_e32 v41, v41, v150
	v_mul_f32_e32 v42, v42, v150
	v_mul_f32_e32 v43, v43, v150
	v_mul_f32_e32 v44, v44, v150
	v_mul_f32_e32 v45, v45, v150
	v_mul_f32_e32 v46, v46, v150
	v_mul_f32_e32 v47, v47, v150
	v_mul_f32_e32 v48, v48, v150
	v_mul_f32_e32 v49, v49, v150
	v_mul_f32_e32 v50, v50, v150
	v_mul_f32_e32 v51, v51, v150
	v_mul_f32_e32 v52, v52, v150
	v_mul_f32_e32 v53, v53, v150
	v_mul_f32_e32 v54, v54, v150
	v_mul_f32_e32 v55, v55, v150
	v_mul_f32_e32 v56, v56, v150
	v_mul_f32_e32 v57, v57, v150
	v_mul_f32_e32 v58, v58, v150
	v_mul_f32_e32 v59, v59, v150
	v_mul_f32_e32 v60, v60, v150
	v_mul_f32_e32 v61, v61, v150
	v_mul_f32_e32 v62, v62, v150
	v_mul_f32_e32 v63, v63, v150
	v_mul_f32_e32 v64, v64, v150
	v_mul_f32_e32 v65, v65, v150
	v_mul_f32_e32 v66, v66, v150
	v_mul_f32_e32 v67, v67, v150
	v_mul_f32_e32 v68, v68, v150
	v_mul_f32_e32 v69, v69, v150
	v_mul_f32_e32 v70, v70, v150
	v_mul_f32_e32 v71, v71, v150
	v_mul_f32_e32 v72, v72, v150
	v_mul_f32_e32 v73, v73, v150
	v_mul_f32_e32 v74, v74, v150
	v_mul_f32_e32 v75, v75, v150
	v_mul_f32_e32 v76, v76, v150
	v_mul_f32_e32 v77, v77, v150
	v_mul_f32_e32 v78, v78, v150
	v_mul_f32_e32 v79, v79, v150
	v_mul_f32_e32 v80, v80, v150
	v_mul_f32_e32 v81, v81, v150
	v_mul_f32_e32 v2, v2, v150
	v_mul_f32_e32 v3, v3, v150
	v_mul_f32_e32 v4, v4, v150
	v_mul_f32_e32 v5, v5, v150
	v_mul_f32_e32 v6, v6, v150
	v_mul_f32_e32 v7, v7, v150
	v_mul_f32_e32 v8, v8, v150
	v_mul_f32_e32 v9, v9, v150
	v_mul_f32_e32 v10, v10, v150
	v_mul_f32_e32 v11, v11, v150
	v_mul_f32_e32 v12, v12, v150
	v_mul_f32_e32 v13, v13, v150
	v_mul_f32_e32 v14, v14, v150
	v_mul_f32_e32 v15, v15, v150
	v_mul_f32_e32 v16, v16, v150
	v_mul_f32_e32 v17, v17, v150
	s_branch .LBB0_19
.LBB0_28:
	v_mov_b64_e32 v[2:3], s[40:41]
	v_mov_b64_e32 v[4:5], s[42:43]
	v_mov_b64_e32 v[6:7], s[44:45]
	v_mov_b64_e32 v[8:9], s[46:47]
	v_mov_b64_e32 v[10:11], s[48:49]
	v_mov_b64_e32 v[12:13], s[50:51]
	v_mov_b64_e32 v[14:15], s[52:53]
	v_mov_b64_e32 v[16:17], s[54:55]
	v_mov_b64_e32 v[32:33], v[16:17]
	v_mov_b64_e32 v[30:31], v[14:15]
	v_mov_b64_e32 v[28:29], v[12:13]
	v_mov_b64_e32 v[26:27], v[10:11]
	v_mov_b64_e32 v[24:25], v[8:9]
	v_mov_b64_e32 v[22:23], v[6:7]
	v_mov_b64_e32 v[20:21], v[4:5]
	v_mov_b64_e32 v[18:19], v[2:3]
	v_mov_b64_e32 v[48:49], v[16:17]
	v_mov_b64_e32 v[46:47], v[14:15]
	v_mov_b64_e32 v[44:45], v[12:13]
	v_mov_b64_e32 v[42:43], v[10:11]
	v_mov_b64_e32 v[40:41], v[8:9]
	v_mov_b64_e32 v[38:39], v[6:7]
	v_mov_b64_e32 v[36:37], v[4:5]
	v_mov_b64_e32 v[34:35], v[2:3]
	v_mov_b64_e32 v[64:65], v[16:17]
	v_mov_b64_e32 v[62:63], v[14:15]
	v_mov_b64_e32 v[60:61], v[12:13]
	v_mov_b64_e32 v[58:59], v[10:11]
	v_mov_b64_e32 v[56:57], v[8:9]
	v_mov_b64_e32 v[54:55], v[6:7]
	v_mov_b64_e32 v[52:53], v[4:5]
	v_mov_b64_e32 v[50:51], v[2:3]
	v_mov_b64_e32 v[80:81], v[16:17]
	v_mov_b64_e32 v[78:79], v[14:15]
	v_mov_b64_e32 v[76:77], v[12:13]
	v_mov_b64_e32 v[74:75], v[10:11]
	v_mov_b64_e32 v[72:73], v[8:9]
	v_mov_b64_e32 v[70:71], v[6:7]
	v_mov_b64_e32 v[68:69], v[4:5]
	v_mov_b64_e32 v[66:67], v[2:3]
	s_mov_b32 s46, s38
.LBB0_29:
	s_cmp_ge_i32 s11, s10
	s_cbranch_scc1 .LBB0_34
	s_lshr_b32 s6, s16, 2
	s_add_i32 s7, s87, s6
	s_lshl_b32 s9, s3, 6
	s_sub_i32 s9, s88, s9
	s_lshl_b32 s7, s7, 8
	s_sub_i32 s7, s9, s7
	s_lshl_b32 s6, s6, 15
	s_lshl_b32 s9, s87, 15
	v_readlane_b32 s24, v230, 15
	v_readlane_b32 s28, v230, 3
	v_readlane_b32 s22, v230, 8
	s_add_i32 s16, s9, s6
	s_add_i32 s17, s7, 0xffffff80
	v_readlane_b32 s20, v230, 2
	v_readlane_b32 s25, v230, 16
	v_readlane_b32 s29, v230, 4
	v_readlane_b32 s30, v230, 5
	v_readlane_b32 s31, v230, 6
	v_readlane_b32 s21, v230, 7
	v_readlane_b32 s23, v230, 9
	v_readlane_b32 s26, v230, 17
	v_readlane_b32 s27, v230, 18
	s_branch .LBB0_32
.LBB0_31:
	s_xor_b32 s8, s11, 2
	s_add_i32 s8, s8, s3
	s_and_b32 s8, s8, 3
	s_lshl_b32 s9, s8, 13
	s_add_i32 s15, s15, 3
	s_cmp_lt_i32 s15, s83
	s_mulk_i32 s8, 0x3000
	s_cselect_b32 s18, s15, s92
	s_add_i32 m0, s8, s33
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_add_i32 m0, s8, s81
	v_cndmask_b32_e64 v148, 0, v148, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_or_b32 m0, s95, s9
	v_cvt_i32_f32_e32 v149, v148
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v150, v148
	v_cmp_lt_f32_e32 vcc, v148, v150
	s_nop 1
	v_subbrev_co_u32_e32 v148, vcc, 0, v149, vcc
	v_add_u32_e32 v148, 0x78, v148
	v_med3_i32 v148, v148, 1, v181
	v_cndmask_b32_e64 v196, v180, v148, s[6:7]
	v_sub_u32_e32 v148, 0x7f, v196
	v_cvt_f32_i32_e32 v148, v148
	s_lshr_b32 s6, s18, 1
	s_add_i32 s6, s6, s96
	s_lshl_b32 s6, s6, 2
	v_add_f32_e32 v197, v193, v148
	v_fma_f32 v82, v82, v195, v197
	v_fma_f32 v83, v83, v195, v197
	v_fma_f32 v86, v86, v195, v197
	v_fma_f32 v87, v87, v195, v197
	v_fma_f32 v90, v90, v195, v197
	v_fma_f32 v91, v91, v195, v197
	v_fma_f32 v94, v94, v195, v197
	v_fma_f32 v95, v95, v195, v197
	v_fma_f32 v98, v98, v195, v197
	v_fma_f32 v99, v99, v195, v197
	v_fma_f32 v102, v102, v195, v197
	v_fma_f32 v103, v103, v195, v197
	v_fma_f32 v106, v106, v195, v197
	v_fma_f32 v107, v107, v195, v197
	v_fma_f32 v110, v110, v195, v197
	v_fma_f32 v111, v111, v195, v197
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v98, v98
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	v_fma_f32 v112, v112, v195, v197
	v_fma_f32 v109, v109, v195, v197
	v_fma_f32 v108, v108, v195, v197
	v_fma_f32 v105, v105, v195, v197
	v_fma_f32 v104, v104, v195, v197
	v_fma_f32 v101, v101, v195, v197
	v_fma_f32 v100, v100, v195, v197
	v_fma_f32 v97, v97, v195, v197
	v_fma_f32 v96, v96, v195, v197
	v_fma_f32 v93, v93, v195, v197
	v_fma_f32 v92, v92, v195, v197
	v_fma_f32 v89, v89, v195, v197
	v_fma_f32 v88, v88, v195, v197
	v_fma_f32 v85, v85, v195, v197
	v_fma_f32 v84, v84, v195, v197
	v_fmac_f32_e32 v197, v113, v195
	v_cvt_pk_fp8_f32 v148, v82, v83
	v_cvt_pk_fp8_f32 v149, v86, v87
	v_cvt_pk_fp8_f32 v150, v90, v91
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v98, v99
	v_cvt_pk_fp8_f32 v153, v102, v103
	v_cvt_pk_fp8_f32 v154, v106, v107
	v_cvt_pk_fp8_f32 v155, v110, v111
	v_exp_f32_e32 v82, v85
	v_exp_f32_e32 v83, v84
	v_exp_f32_e32 v84, v89
	v_exp_f32_e32 v85, v88
	v_exp_f32_e32 v86, v93
	v_exp_f32_e32 v87, v92
	v_exp_f32_e32 v88, v97
	v_exp_f32_e32 v89, v96
	v_exp_f32_e32 v90, v101
	v_exp_f32_e32 v91, v100
	v_exp_f32_e32 v92, v105
	v_exp_f32_e32 v93, v104
	v_exp_f32_e32 v94, v109
	v_exp_f32_e32 v95, v108
	v_exp_f32_e32 v96, v197
	v_exp_f32_e32 v97, v112
	s_buffer_load_dword s8, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v93, v92 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v91, v90 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v89, v88 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v87, v86 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v85, v84 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v83, v82 op_sel:[0,0,1]
	s_nop 0
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	s_add_i32 s11, s11, 1
	s_and_b32 s6, s11, 3
	s_mulk_i32 s6, 0x3000
	v_add_u32_e32 v98, s6, v115
	v_xor_b32_e32 v99, 16, v98
	ds_read_b128 v[82:85], v98
	ds_read_b128 v[86:89], v99
	ds_read_b128 v[100:103], v98 offset:128
	ds_read_b128 v[104:107], v99 offset:128
	ds_read_b128 v[198:201], v98 offset:64
	ds_read_b128 v[202:205], v99 offset:64
	ds_read_b128 v[206:209], v98 offset:6144
	ds_read_b128 v[210:213], v99 offset:6144
	s_and_b32 s6, s16, 0x6000
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[214:217], v98 offset:6272
	ds_read_b128 v[218:221], v99 offset:6272
	v_or_b32_e32 v197, s6, v194
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[198:205], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[198:201], v98 offset:6208
	ds_read_b128 v[202:205], v99 offset:6208
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[100:107], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[206:213], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[206:207], v197
	ds_read_b64_tr_b8 v[208:209], v197 offset:2048
	ds_read_b64_tr_b8 v[210:211], v197 offset:4096
	ds_read_b64_tr_b8 v[212:213], v197 offset:6144
	v_bitop3_b32 v197, s6, 32, v194 bitop3:0x36
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[198:205], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[214:221], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[198:199], v197
	ds_read_b64_tr_b8 v[200:201], v197 offset:2048
	ds_read_b64_tr_b8 v[202:203], v197 offset:4096
	ds_read_b64_tr_b8 v[204:205], v197 offset:6144
	v_bitop3_b32 v197, s6, 64, v194 bitop3:0x36
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[206:213], v[148:155], v[66:81], v186, v196 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[214:215], v197
	ds_read_b64_tr_b8 v[216:217], v197 offset:2048
	ds_read_b64_tr_b8 v[218:219], v197 offset:4096
	ds_read_b64_tr_b8 v[220:221], v197 offset:6144
	v_bitop3_b32 v197, s6, v179, v194 bitop3:0x36
	ds_read_b64_tr_b8 v[210:211], v197 offset:4096
	ds_read_b64_tr_b8 v[212:213], v197 offset:6144
	ds_read_b64_tr_b8 v[206:207], v197
	ds_read_b64_tr_b8 v[208:209], v197 offset:2048
	s_waitcnt lgkmcnt(8)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[198:205], v[148:155], v[50:65], v186, v196 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[214:221], v[148:155], v[34:49], v186, v196 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[206:213], v[148:155], v[18:33], v186, v196 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v196 op_sel_hi:[0,0,0]
	s_setprio 0
	s_sub_i32 s17, s17, 64
	s_addk_i32 s16, 0x2000
	s_cmp_lt_i32 s11, s10
	s_waitcnt vmcnt(3)
	s_barrier
	s_cbranch_scc0 .LBB0_35
.LBB0_32:
	v_max_f32_e32 v148, v82, v82
	v_max_f32_e32 v149, v83, v83
	v_max_f32_e32 v148, v148, v149
	v_max3_f32 v148, v148, v84, v85
	v_max3_f32 v148, v148, v86, v87
	v_max3_f32 v148, v148, v88, v89
	v_max3_f32 v148, v148, v90, v91
	v_max3_f32 v148, v148, v92, v93
	v_max3_f32 v148, v148, v94, v95
	v_max3_f32 v148, v148, v96, v97
	v_max3_f32 v148, v148, v98, v99
	v_max3_f32 v148, v148, v100, v101
	v_max3_f32 v148, v148, v102, v103
	v_max3_f32 v148, v148, v104, v105
	v_max3_f32 v148, v148, v106, v107
	s_add_i32 s15, s3, s11
	v_max3_f32 v148, v148, v108, v109
	s_and_b32 s6, s15, 1
	s_min_i32 s7, s17, 64
	s_lshl_b32 s8, s8, 1
	v_max3_f32 v148, v148, v110, v111
	s_or_b32 s40, s8, s6
	s_mul_i32 s6, s7, 0xc0
	v_max3_f32 v148, v148, v112, v113
	s_max_i32 s38, s6, 0
	s_mul_i32 s6, s40, 0x3000
	v_mov_b32_e32 v149, v148
	s_mul_hi_u32 s8, s40, 0x3000
	s_add_u32 s36, s6, s64
	v_permlane32_swap_b32_e32 v148, v149
	s_addc_u32 s37, s8, s65
	s_lshl_b32 s6, s7, 7
	v_max_f32_e32 v148, v148, v148
	v_max_f32_e32 v149, v149, v149
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v149, v148, v149
	s_add_u32 s12, s6, s66
	v_fma_f32 v148, v149, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v149
	v_cmp_lt_f32_e32 vcc, s63, v148
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[18:19], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[18:19]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_31
	v_max_f32_e32 v148, v193, v193
	v_mul_f32_e64 v150, v195, -v149
	v_min_f32_e32 v148, v148, v150
	v_sub_f32_e32 v150, v148, v193
	v_exp_f32_e32 v150, v150
	v_mov_b32_e32 v193, v148
	v_fma_f32 v148, v149, v195, v148
	v_mul_f32_e32 v18, v18, v150
	v_mul_f32_e32 v19, v19, v150
	v_mul_f32_e32 v20, v20, v150
	v_mul_f32_e32 v21, v21, v150
	v_mul_f32_e32 v22, v22, v150
	v_mul_f32_e32 v23, v23, v150
	v_mul_f32_e32 v24, v24, v150
	v_mul_f32_e32 v25, v25, v150
	v_mul_f32_e32 v26, v26, v150
	v_mul_f32_e32 v27, v27, v150
	v_mul_f32_e32 v28, v28, v150
	v_mul_f32_e32 v29, v29, v150
	v_mul_f32_e32 v30, v30, v150
	v_mul_f32_e32 v31, v31, v150
	v_mul_f32_e32 v32, v32, v150
	v_mul_f32_e32 v33, v33, v150
	v_mul_f32_e32 v34, v34, v150
	v_mul_f32_e32 v35, v35, v150
	v_mul_f32_e32 v36, v36, v150
	v_mul_f32_e32 v37, v37, v150
	v_mul_f32_e32 v38, v38, v150
	v_mul_f32_e32 v39, v39, v150
	v_mul_f32_e32 v40, v40, v150
	v_mul_f32_e32 v41, v41, v150
	v_mul_f32_e32 v42, v42, v150
	v_mul_f32_e32 v43, v43, v150
	v_mul_f32_e32 v44, v44, v150
	v_mul_f32_e32 v45, v45, v150
	v_mul_f32_e32 v46, v46, v150
	v_mul_f32_e32 v47, v47, v150
	v_mul_f32_e32 v48, v48, v150
	v_mul_f32_e32 v49, v49, v150
	v_mul_f32_e32 v50, v50, v150
	v_mul_f32_e32 v51, v51, v150
	v_mul_f32_e32 v52, v52, v150
	v_mul_f32_e32 v53, v53, v150
	v_mul_f32_e32 v54, v54, v150
	v_mul_f32_e32 v55, v55, v150
	v_mul_f32_e32 v56, v56, v150
	v_mul_f32_e32 v57, v57, v150
	v_mul_f32_e32 v58, v58, v150
	v_mul_f32_e32 v59, v59, v150
	v_mul_f32_e32 v60, v60, v150
	v_mul_f32_e32 v61, v61, v150
	v_mul_f32_e32 v62, v62, v150
	v_mul_f32_e32 v63, v63, v150
	v_mul_f32_e32 v64, v64, v150
	v_mul_f32_e32 v65, v65, v150
	v_mul_f32_e32 v66, v66, v150
	v_mul_f32_e32 v67, v67, v150
	v_mul_f32_e32 v68, v68, v150
	v_mul_f32_e32 v69, v69, v150
	v_mul_f32_e32 v70, v70, v150
	v_mul_f32_e32 v71, v71, v150
	v_mul_f32_e32 v72, v72, v150
	v_mul_f32_e32 v73, v73, v150
	v_mul_f32_e32 v74, v74, v150
	v_mul_f32_e32 v75, v75, v150
	v_mul_f32_e32 v76, v76, v150
	v_mul_f32_e32 v77, v77, v150
	v_mul_f32_e32 v78, v78, v150
	v_mul_f32_e32 v79, v79, v150
	v_mul_f32_e32 v80, v80, v150
	v_mul_f32_e32 v81, v81, v150
	v_mul_f32_e32 v2, v2, v150
	v_mul_f32_e32 v3, v3, v150
	v_mul_f32_e32 v4, v4, v150
	v_mul_f32_e32 v5, v5, v150
	v_mul_f32_e32 v6, v6, v150
	v_mul_f32_e32 v7, v7, v150
	v_mul_f32_e32 v8, v8, v150
	v_mul_f32_e32 v9, v9, v150
	v_mul_f32_e32 v10, v10, v150
	v_mul_f32_e32 v11, v11, v150
	v_mul_f32_e32 v12, v12, v150
	v_mul_f32_e32 v13, v13, v150
	v_mul_f32_e32 v14, v14, v150
	v_mul_f32_e32 v15, v15, v150
	v_mul_f32_e32 v16, v16, v150
	v_mul_f32_e32 v17, v17, v150
	s_branch .LBB0_31
.LBB0_34:
	v_readlane_b32 s24, v230, 15
	v_readlane_b32 s28, v230, 3
	v_readlane_b32 s22, v230, 8
	v_readlane_b32 s20, v230, 2
	v_readlane_b32 s25, v230, 16
	v_readlane_b32 s29, v230, 4
	v_readlane_b32 s30, v230, 5
	v_readlane_b32 s31, v230, 6
	v_readlane_b32 s21, v230, 7
	v_readlane_b32 s23, v230, 9
	v_readlane_b32 s26, v230, 17
	v_readlane_b32 s27, v230, 18
.LBB0_35:
	s_cmp_ge_i32 s10, s83
	s_cbranch_scc1 .LBB0_40
	s_add_i32 s6, s10, s3
	s_lshl_b32 s7, s10, 6
	s_add_i32 s7, s7, s97
	s_lshl_b32 s6, s6, 6
	s_add_i32 s9, s80, s98
	v_add_u32_e32 v148, s9, v189
	s_sub_i32 s6, s88, s6
	v_add_u32_e32 v149, s7, v1
	v_sub_u32_e32 v196, v148, v149
	s_add_i32 s11, s6, 0xffffff80
	s_lshl_b32 s16, s10, 13
	s_branch .LBB0_38
.LBB0_37:
	s_xor_b32 s8, s10, 2
	s_add_i32 s8, s8, s3
	s_and_b32 s8, s8, 3
	s_lshl_b32 s9, s8, 13
	s_add_i32 s15, s15, 3
	s_cmp_lt_i32 s15, s83
	s_mulk_i32 s8, 0x3000
	s_cselect_b32 s17, s15, s92
	s_add_i32 m0, s8, s33
	s_mov_b32 s15, s39
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_add_i32 m0, s8, s81
	v_cndmask_b32_e64 v108, 0, v108, s[6:7]
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_or_b32 m0, s95, s9
	v_cvt_i32_f32_e32 v109, v108
	buffer_load_dwordx4 v192, s[12:15], 0 offen lds
	v_trunc_f32_e32 v110, v108
	v_cmp_lt_f32_e32 vcc, v108, v110
	s_nop 1
	v_subbrev_co_u32_e32 v108, vcc, 0, v109, vcc
	v_add_u32_e32 v108, 0x78, v108
	v_med3_i32 v108, v108, 1, v181
	v_cndmask_b32_e64 v197, v180, v108, s[6:7]
	v_sub_u32_e32 v108, 0x7f, v197
	v_cvt_f32_i32_e32 v108, v108
	s_lshr_b32 s6, s17, 1
	s_add_i32 s6, s6, s96
	s_lshl_b32 s6, s6, 2
	v_add_f32_e32 v108, v193, v108
	v_fma_f32 v109, v149, v195, v108
	v_fma_f32 v110, v148, v195, v108
	v_fma_f32 v111, v151, v195, v108
	v_fma_f32 v112, v150, v195, v108
	v_fma_f32 v113, v153, v195, v108
	v_fma_f32 v148, v152, v195, v108
	v_fma_f32 v94, v94, v195, v108
	v_fma_f32 v95, v95, v195, v108
	v_fma_f32 v99, v99, v195, v108
	v_fma_f32 v96, v96, v195, v108
	v_fma_f32 v101, v101, v195, v108
	v_fma_f32 v100, v100, v195, v108
	v_fma_f32 v103, v103, v195, v108
	v_fma_f32 v102, v102, v195, v108
	v_fma_f32 v107, v107, v195, v108
	v_fma_f32 v106, v106, v195, v108
	v_exp_f32_e32 v106, v106
	v_exp_f32_e32 v107, v107
	v_exp_f32_e32 v102, v102
	v_exp_f32_e32 v103, v103
	v_exp_f32_e32 v100, v100
	v_exp_f32_e32 v101, v101
	v_exp_f32_e32 v96, v96
	v_exp_f32_e32 v99, v99
	v_exp_f32_e32 v95, v95
	v_exp_f32_e32 v94, v94
	v_exp_f32_e32 v150, v148
	v_exp_f32_e32 v113, v113
	v_exp_f32_e32 v112, v112
	v_exp_f32_e32 v111, v111
	v_exp_f32_e32 v110, v110
	v_exp_f32_e32 v109, v109
	v_fma_f32 v105, v105, v195, v108
	v_fma_f32 v98, v98, v195, v108
	v_fma_f32 v97, v97, v195, v108
	v_fma_f32 v93, v93, v195, v108
	v_fma_f32 v92, v92, v195, v108
	v_fma_f32 v91, v91, v195, v108
	v_fma_f32 v90, v90, v195, v108
	v_fma_f32 v89, v89, v195, v108
	v_fma_f32 v88, v88, v195, v108
	v_fma_f32 v87, v87, v195, v108
	v_fma_f32 v86, v86, v195, v108
	v_fma_f32 v85, v85, v195, v108
	v_fma_f32 v84, v84, v195, v108
	v_fma_f32 v83, v83, v195, v108
	v_fma_f32 v82, v82, v195, v108
	v_fmac_f32_e32 v108, v104, v195
	v_cvt_pk_fp8_f32 v148, v109, v110
	v_cvt_pk_fp8_f32 v149, v111, v112
	v_cvt_pk_fp8_f32 v150, v113, v150
	v_cvt_pk_fp8_f32 v151, v94, v95
	v_cvt_pk_fp8_f32 v152, v99, v96
	v_cvt_pk_fp8_f32 v153, v101, v100
	v_cvt_pk_fp8_f32 v154, v103, v102
	v_cvt_pk_fp8_f32 v155, v107, v106
	v_exp_f32_e32 v83, v83
	v_exp_f32_e32 v82, v82
	v_exp_f32_e32 v85, v85
	v_exp_f32_e32 v84, v84
	v_exp_f32_e32 v87, v87
	v_exp_f32_e32 v86, v86
	v_exp_f32_e32 v89, v89
	v_exp_f32_e32 v88, v88
	v_exp_f32_e32 v91, v91
	v_exp_f32_e32 v90, v90
	v_exp_f32_e32 v93, v93
	v_exp_f32_e32 v92, v92
	v_exp_f32_e32 v94, v98
	v_exp_f32_e32 v95, v97
	v_exp_f32_e32 v96, v108
	v_exp_f32_e32 v97, v105
	s_buffer_load_dword s8, s[68:71], s6 offset:0x0
	v_cvt_pk_fp8_f32 v154, v95, v94 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v153, v92, v93 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v155, v97, v96 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v152, v90, v91 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v151, v88, v89 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v150, v86, v87 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v149, v84, v85 op_sel:[0,0,1]
	v_cvt_pk_fp8_f32 v148, v82, v83 op_sel:[0,0,1]
	s_nop 0
	;;#ASMSTART
	;;#ASMEND
	s_waitcnt vmcnt(3) lgkmcnt(0)
	s_barrier
	s_setprio 1
	s_add_i32 s10, s10, 1
	s_and_b32 s6, s10, 3
	s_mulk_i32 s6, 0x3000
	v_add_u32_e32 v98, s6, v115
	v_xor_b32_e32 v99, 16, v98
	ds_read_b128 v[82:85], v98
	ds_read_b128 v[86:89], v99
	ds_read_b128 v[100:103], v98 offset:128
	ds_read_b128 v[104:107], v99 offset:128
	ds_read_b128 v[198:201], v98 offset:64
	ds_read_b128 v[202:205], v99 offset:64
	ds_read_b128 v[206:209], v98 offset:6144
	ds_read_b128 v[210:213], v99 offset:6144
	s_and_b32 s6, s16, 0x6000
	s_waitcnt lgkmcnt(6)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[82:89], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b128 v[214:217], v98 offset:6208
	ds_read_b128 v[218:221], v99 offset:6208
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[198:205], v[132:139], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	v_or_b32_e32 v198, s6, v194
	ds_read_b128 v[222:225], v98 offset:6272
	ds_read_b128 v[226:229], v99 offset:6272
	ds_read_b64_tr_b8 v[200:201], v198
	ds_read_b64_tr_b8 v[202:203], v198 offset:2048
	v_mfma_scale_f32_32x32x64_f8f6f4 v[82:97], v[100:107], v[140:147], v[82:97], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[204:205], v198 offset:4096
	s_waitcnt lgkmcnt(7)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[206:213], v[124:131], 0, v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[206:207], v198 offset:6144
	v_bitop3_b32 v198, s6, 32, v194 bitop3:0x36
	ds_read_b64_tr_b8 v[208:209], v198
	ds_read_b64_tr_b8 v[210:211], v198 offset:2048
	ds_read_b64_tr_b8 v[212:213], v198 offset:4096
	s_waitcnt lgkmcnt(9)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[214:221], v[132:139], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(7)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[98:113], v[222:229], v[140:147], v[98:113], v186, v186 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[214:215], v198 offset:6144
	v_bitop3_b32 v198, s6, 64, v194 bitop3:0x36
	ds_read_b64_tr_b8 v[216:217], v198
	ds_read_b64_tr_b8 v[218:219], v198 offset:2048
	ds_read_b64_tr_b8 v[220:221], v198 offset:4096
	s_waitcnt lgkmcnt(7)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[66:81], v[200:207], v[148:155], v[66:81], v186, v197 op_sel_hi:[0,0,0]
	ds_read_b64_tr_b8 v[222:223], v198 offset:6144
	v_bitop3_b32 v198, s6, v179, v194 bitop3:0x36
	ds_read_b64_tr_b8 v[206:207], v198 offset:6144
	ds_read_b64_tr_b8 v[200:201], v198
	ds_read_b64_tr_b8 v[202:203], v198 offset:2048
	ds_read_b64_tr_b8 v[204:205], v198 offset:4096
	s_waitcnt lgkmcnt(8)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[50:65], v[208:215], v[148:155], v[50:65], v186, v197 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(4)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[34:49], v[216:223], v[148:155], v[34:49], v186, v197 op_sel_hi:[0,0,0]
	s_waitcnt lgkmcnt(0)
	v_mfma_scale_f32_32x32x64_f8f6f4 v[18:33], v[200:207], v[148:155], v[18:33], v186, v197 op_sel_hi:[0,0,0]
	v_mfma_scale_f32_32x32x64_f8f6f4 v[2:17], v[116:123], v[148:155], v[2:17], v186, v197 op_sel_hi:[0,0,0]
	s_setprio 0
	s_sub_i32 s11, s11, 64
	s_addk_i32 s16, 0x2000
	s_cmp_lg_u32 s83, s10
	v_subrev_u32_e32 v196, 64, v196
	s_waitcnt vmcnt(3)
	s_barrier
	s_cbranch_scc0 .LBB0_40
.LBB0_38:
	v_cmp_lt_i32_e32 vcc, -1, v196
	v_cmp_lt_i32_e64 s[6:7], 0, v196
	s_add_i32 s15, s3, s10
	v_cndmask_b32_e32 v149, v178, v82, vcc
	v_cndmask_b32_e64 v148, v178, v83, s[6:7]
	v_max_f32_e32 v82, v149, v149
	v_max_f32_e32 v83, v148, v148
	v_cmp_lt_i32_e32 vcc, 1, v196
	v_cmp_lt_i32_e64 s[6:7], 2, v196
	v_max_f32_e32 v150, v82, v83
	v_cndmask_b32_e32 v82, v178, v84, vcc
	v_cndmask_b32_e64 v83, v178, v85, s[6:7]
	v_cmp_lt_i32_e32 vcc, 7, v196
	v_cmp_lt_i32_e64 s[6:7], 8, v196
	v_max3_f32 v84, v150, v82, v83
	v_cndmask_b32_e32 v151, v178, v86, vcc
	v_cndmask_b32_e64 v150, v178, v87, s[6:7]
	v_cmp_lt_i32_e32 vcc, 9, v196
	v_cmp_lt_i32_e64 s[6:7], 10, v196
	v_max3_f32 v86, v84, v151, v150
	v_cndmask_b32_e32 v84, v178, v88, vcc
	v_cndmask_b32_e64 v85, v178, v89, s[6:7]
	v_cmp_lt_i32_e32 vcc, 15, v196
	v_cmp_lt_i32_e64 s[6:7], 16, v196
	v_max3_f32 v88, v86, v84, v85
	v_cndmask_b32_e32 v153, v178, v90, vcc
	v_cndmask_b32_e64 v152, v178, v91, s[6:7]
	v_cmp_lt_i32_e32 vcc, 17, v196
	v_cmp_lt_i32_e64 s[6:7], 18, v196
	v_max3_f32 v88, v88, v153, v152
	v_cndmask_b32_e32 v86, v178, v92, vcc
	v_cndmask_b32_e64 v87, v178, v93, s[6:7]
	v_cmp_lt_i32_e32 vcc, 23, v196
	v_cmp_lt_i32_e64 s[6:7], 24, v196
	v_max3_f32 v90, v88, v86, v87
	v_cndmask_b32_e32 v94, v178, v94, vcc
	v_cndmask_b32_e64 v95, v178, v95, s[6:7]
	v_cmp_lt_i32_e32 vcc, 25, v196
	v_cmp_lt_i32_e64 s[6:7], 26, v196
	v_max3_f32 v90, v90, v94, v95
	v_cndmask_b32_e32 v88, v178, v96, vcc
	v_cndmask_b32_e64 v89, v178, v97, s[6:7]
	v_cmp_lt_i32_e32 vcc, 31, v196
	v_cmp_lt_i32_e64 s[6:7], 32, v196
	v_max3_f32 v92, v90, v88, v89
	s_and_b32 s9, s15, 1
	v_cndmask_b32_e64 v96, v178, v99, s[6:7]
	v_cndmask_b32_e32 v99, v178, v98, vcc
	v_cmp_lt_i32_e32 vcc, 33, v196
	v_cmp_lt_i32_e64 s[6:7], 34, v196
	v_max3_f32 v92, v92, v99, v96
	v_cndmask_b32_e32 v90, v178, v100, vcc
	v_cndmask_b32_e64 v91, v178, v101, s[6:7]
	v_cmp_lt_i32_e32 vcc, 39, v196
	v_cmp_lt_i32_e64 s[6:7], 40, v196
	v_max3_f32 v97, v92, v90, v91
	v_cndmask_b32_e32 v101, v178, v102, vcc
	v_cndmask_b32_e64 v100, v178, v103, s[6:7]
	v_cmp_lt_i32_e32 vcc, 41, v196
	v_cmp_lt_i32_e64 s[6:7], 42, v196
	v_max3_f32 v97, v97, v101, v100
	v_cndmask_b32_e32 v92, v178, v104, vcc
	v_cndmask_b32_e64 v93, v178, v105, s[6:7]
	v_cmp_lt_i32_e32 vcc, 47, v196
	v_cmp_lt_i32_e64 s[6:7], 48, v196
	v_max3_f32 v104, v97, v92, v93
	v_cndmask_b32_e32 v103, v178, v106, vcc
	v_cndmask_b32_e64 v102, v178, v107, s[6:7]
	v_cmp_lt_i32_e32 vcc, 49, v196
	v_cmp_lt_i32_e64 s[6:7], 50, v196
	v_max3_f32 v104, v104, v103, v102
	v_cndmask_b32_e32 v97, v178, v108, vcc
	v_cndmask_b32_e64 v98, v178, v109, s[6:7]
	v_cmp_lt_i32_e32 vcc, 55, v196
	v_cmp_lt_i32_e64 s[6:7], 56, v196
	v_max3_f32 v108, v104, v97, v98
	v_cndmask_b32_e32 v107, v178, v110, vcc
	v_cndmask_b32_e64 v106, v178, v111, s[6:7]
	v_cmp_lt_i32_e32 vcc, 57, v196
	v_cmp_lt_i32_e64 s[6:7], 58, v196
	s_min_i32 s12, s11, 64
	s_lshl_b32 s8, s8, 1
	v_cndmask_b32_e64 v104, v178, v113, s[6:7]
	v_cndmask_b32_e32 v105, v178, v112, vcc
	v_max3_f32 v108, v108, v107, v106
	s_or_b32 s40, s8, s9
	s_mul_i32 s8, s12, 0xc0
	v_max3_f32 v108, v108, v105, v104
	s_max_i32 s38, s8, 0
	s_mul_i32 s6, s40, 0x3000
	v_mov_b32_e32 v109, v108
	s_mul_hi_u32 s7, s40, 0x3000
	s_add_u32 s36, s6, s64
	v_permlane32_swap_b32_e32 v108, v109
	s_addc_u32 s37, s7, s65
	s_lshl_b32 s6, s12, 7
	v_max_f32_e32 v108, v108, v108
	v_max_f32_e32 v109, v109, v109
	s_max_i32 s14, s6, 0
	s_lshl_b64 s[6:7], s[40:41], 13
	v_max_f32_e32 v109, v108, v109
	s_add_u32 s12, s6, s66
	v_fma_f32 v108, v109, v195, v193
	s_addc_u32 s13, s7, s67
	v_cmp_lg_f32_e64 s[6:7], s1, v109
	v_cmp_lt_f32_e32 vcc, s63, v108
	v_cmp_le_f32_e64 s[8:9], s0, v193
	s_and_b64 s[18:19], s[6:7], vcc
	s_or_b64 s[8:9], s[8:9], s[18:19]
	s_and_b64 vcc, s[6:7], s[8:9]
	s_cbranch_vccz .LBB0_37
	v_max_f32_e32 v108, v193, v193
	v_mul_f32_e64 v110, v195, -v109
	v_min_f32_e32 v108, v108, v110
	v_sub_f32_e32 v110, v108, v193
	v_exp_f32_e32 v110, v110
	v_mov_b32_e32 v193, v108
	v_fma_f32 v108, v109, v195, v108
	v_mul_f32_e32 v18, v18, v110
	v_mul_f32_e32 v19, v19, v110
	v_mul_f32_e32 v20, v20, v110
	v_mul_f32_e32 v21, v21, v110
	v_mul_f32_e32 v22, v22, v110
	v_mul_f32_e32 v23, v23, v110
	v_mul_f32_e32 v24, v24, v110
	v_mul_f32_e32 v25, v25, v110
	v_mul_f32_e32 v26, v26, v110
	v_mul_f32_e32 v27, v27, v110
	v_mul_f32_e32 v28, v28, v110
	v_mul_f32_e32 v29, v29, v110
	v_mul_f32_e32 v30, v30, v110
	v_mul_f32_e32 v31, v31, v110
	v_mul_f32_e32 v32, v32, v110
	v_mul_f32_e32 v33, v33, v110
	v_mul_f32_e32 v34, v34, v110
	v_mul_f32_e32 v35, v35, v110
	v_mul_f32_e32 v36, v36, v110
	v_mul_f32_e32 v37, v37, v110
	v_mul_f32_e32 v38, v38, v110
	v_mul_f32_e32 v39, v39, v110
	v_mul_f32_e32 v40, v40, v110
	v_mul_f32_e32 v41, v41, v110
	v_mul_f32_e32 v42, v42, v110
	v_mul_f32_e32 v43, v43, v110
	v_mul_f32_e32 v44, v44, v110
	v_mul_f32_e32 v45, v45, v110
	v_mul_f32_e32 v46, v46, v110
	v_mul_f32_e32 v47, v47, v110
	v_mul_f32_e32 v48, v48, v110
	v_mul_f32_e32 v49, v49, v110
	v_mul_f32_e32 v50, v50, v110
	v_mul_f32_e32 v51, v51, v110
	v_mul_f32_e32 v52, v52, v110
	v_mul_f32_e32 v53, v53, v110
	v_mul_f32_e32 v54, v54, v110
	v_mul_f32_e32 v55, v55, v110
	v_mul_f32_e32 v56, v56, v110
	v_mul_f32_e32 v57, v57, v110
	v_mul_f32_e32 v58, v58, v110
	v_mul_f32_e32 v59, v59, v110
	v_mul_f32_e32 v60, v60, v110
	v_mul_f32_e32 v61, v61, v110
	v_mul_f32_e32 v62, v62, v110
	v_mul_f32_e32 v63, v63, v110
	v_mul_f32_e32 v64, v64, v110
	v_mul_f32_e32 v65, v65, v110
	v_mul_f32_e32 v66, v66, v110
	v_mul_f32_e32 v67, v67, v110
	v_mul_f32_e32 v68, v68, v110
	v_mul_f32_e32 v69, v69, v110
	v_mul_f32_e32 v70, v70, v110
	v_mul_f32_e32 v71, v71, v110
	v_mul_f32_e32 v72, v72, v110
	v_mul_f32_e32 v73, v73, v110
	v_mul_f32_e32 v74, v74, v110
	v_mul_f32_e32 v75, v75, v110
	v_mul_f32_e32 v76, v76, v110
	v_mul_f32_e32 v77, v77, v110
	v_mul_f32_e32 v78, v78, v110
	v_mul_f32_e32 v79, v79, v110
	v_mul_f32_e32 v80, v80, v110
	v_mul_f32_e32 v81, v81, v110
	v_mul_f32_e32 v2, v2, v110
	v_mul_f32_e32 v3, v3, v110
	v_mul_f32_e32 v4, v4, v110
	v_mul_f32_e32 v5, v5, v110
	v_mul_f32_e32 v6, v6, v110
	v_mul_f32_e32 v7, v7, v110
	v_mul_f32_e32 v8, v8, v110
	v_mul_f32_e32 v9, v9, v110
	v_mul_f32_e32 v10, v10, v110
	v_mul_f32_e32 v11, v11, v110
	v_mul_f32_e32 v12, v12, v110
	v_mul_f32_e32 v13, v13, v110
	v_mul_f32_e32 v14, v14, v110
	v_mul_f32_e32 v15, v15, v110
	v_mul_f32_e32 v16, v16, v110
	v_mul_f32_e32 v17, v17, v110
	s_branch .LBB0_37
	.p2align	5, , 4
.LBB0_40:
	v_readlane_b32 s6, v230, 13
	v_readlane_b32 s7, v230, 14
	s_and_b64 s[6:7], s[6:7], exec
	s_cbranch_scc0 .LBB0_42
	s_barrier
.LBB0_42:
	s_lshl_b32 s6, s99, 1
	s_ashr_i32 s7, s6, 31
	s_lshl_b32 s3, s93, 12
	s_lshl_b64 s[6:7], s[6:7], 2
	s_or_b32 s80, s80, 1
	s_nop 2
	v_or_b32_e32 v3, s3, v166
	v_or_b32_e32 v4, s3, v168
	s_add_u32 s6, s76, s6
	v_add_u32_e32 v16, v3, v173
	v_add_u32_e32 v17, v3, v172
	v_add_u32_e32 v82, v3, v171
	v_add_u32_e32 v3, v3, v170
	v_or_b32_e32 v5, s3, v161
	v_add_u32_e32 v85, v4, v161
	s_addc_u32 s7, s77, s7
	s_waitcnt vmcnt(0)
	s_barrier
	ds_write_b128 v3, v[78:81]
	ds_write_b128 v82, v[74:77]
	ds_write_b128 v17, v[70:73]
	ds_write_b128 v16, v[66:69]
	s_waitcnt lgkmcnt(0)
	v_add_u32_e32 v83, v5, v168
	v_add_u32_e32 v84, v5, v169
	ds_read_b128 v[66:69], v85 offset:2048
	ds_read_b128 v[70:73], v84 offset:2048
	ds_read_b128 v[74:77], v83
	ds_read_b128 v[78:81], v84
	ds_write_b128 v3, v[62:65]
	ds_write_b128 v82, v[58:61]
	ds_write_b128 v17, v[54:57]
	ds_write_b128 v16, v[50:53]
	s_waitcnt lgkmcnt(0)
	ds_read_b128 v[8:11], v85 offset:2048
	ds_read_b128 v[50:53], v84 offset:2048
	ds_read_b128 v[54:57], v83
	ds_read_b128 v[58:61], v84
	ds_write_b128 v3, v[46:49]
	ds_write_b128 v82, v[42:45]
	ds_write_b128 v17, v[38:41]
	ds_write_b128 v16, v[34:37]
	s_waitcnt lgkmcnt(0)
	ds_read_b128 v[4:7], v85 offset:2048
	ds_read_b128 v[12:15], v84 offset:2048
	ds_read_b128 v[34:37], v83
	ds_read_b128 v[38:41], v84
	ds_write_b128 v3, v[30:33]
	ds_write_b128 v82, v[26:29]
	ds_write_b128 v17, v[22:25]
	ds_write_b128 v16, v[18:21]
	s_waitcnt lgkmcnt(0)
	global_load_dword v3, v187, s[6:7] offset:4
	s_ashr_i32 s3, s2, 31
	s_lshl_b64 s[6:7], s[2:3], 17
	s_add_u32 s92, s6, s60
	s_addc_u32 s11, s7, s61
	s_ashr_i32 s83, s82, 31
	s_lshl_b64 s[6:7], s[82:83], 12
	s_add_u32 s8, s6, s74
	s_addc_u32 s9, s7, s75
	s_lshl_b32 s10, s97, 12
	v_cmp_gt_f32_e32 vcc, s0, v193
	ds_read_b128 v[16:19], v85 offset:2048
	ds_read_b128 v[20:23], v84 offset:2048
	ds_read_b128 v[24:27], v83
	ds_read_b128 v[28:31], v84
	v_cndmask_b32_e64 v32, v178, -v193, vcc
	v_mov_b32_e32 v33, v32
	v_mov_b32_e32 v42, v2
	v_mov_b32_e32 v43, v2
	v_readlane_b32 s16, v230, 0
	v_readlane_b32 s17, v230, 1
	v_permlane16_swap_b32_e32 v43, v42
	s_waitcnt vmcnt(0)
	v_readfirstlane_b32 s6, v3
	s_cmp_lt_i32 s6, 2
	s_cselect_b64 s[6:7], -1, 0
	v_mov_b32_e32 v3, v32
	s_and_b64 vcc, s[6:7], exec
	s_cselect_b32 s10, s10, 0
	v_permlane16_swap_b32_e32 v33, v3
	v_cmp_eq_u32_e64 s[6:7], v33, v32
	s_lshl_b64 s[12:13], s[2:3], 10
	s_add_u32 s36, s12, s56
	v_cndmask_b32_e64 v33, v33, v3, s[6:7]
	v_cndmask_b32_e64 v3, v32, v33, s[16:17]
	v_cndmask_b32_e64 v32, v33, v32, s[16:17]
	v_cmp_eq_u32_e64 s[2:3], v43, v2
	s_addc_u32 s14, s13, s57
	v_cmp_lg_f32_e64 s[6:7], s1, v3
	v_cndmask_b32_e64 v44, v43, v42, s[2:3]
	v_cmp_lg_f32_e64 s[2:3], s1, v32
	s_add_u32 s44, s12, s58
	v_cndmask_b32_e64 v42, 0, v3, s[6:7]
	v_cndmask_b32_e64 v43, 0, v32, s[2:3]
	v_cndmask_b32_e64 v33, v2, v44, s[16:17]
	v_cndmask_b32_e64 v2, v44, v2, s[16:17]
	s_addc_u32 s2, s13, s59
	s_cbranch_vccnz .LBB0_44
	v_sub_f32_e32 v43, v32, v43
	v_sub_f32_e32 v42, v3, v42
	v_exp_f32_e32 v62, v42
	v_exp_f32_e32 v42, v43
	v_readlane_b32 s3, v230, 12
	v_lshl_or_b32 v65, s93, 5, v159
	v_mul_f32_e32 v63, v33, v62
	v_mul_f32_e32 v2, v2, v42
	v_rcp_f32_e32 v43, v2
	v_cmp_lt_f32_e32 vcc, 0, v2
	v_rcp_f32_e32 v64, v63
	v_lshl_or_b32 v82, v65, 9, v188
	v_cndmask_b32_e32 v43, 0, v43, vcc
	v_mul_f32_e32 v33, v42, v43
	v_mul_f32_e32 v33, s3, v33
	v_cmp_lt_f32_e32 vcc, 0, v63
	s_mov_b32 s95, s39
	s_and_b32 s93, s11, 0xffff
	v_mul_f32_e32 v42, v78, v33
	v_mul_f32_e32 v43, v79, v33
	v_mul_f32_e32 v44, v80, v33
	v_mul_f32_e32 v45, v81, v33
	v_mul_f32_e32 v46, v74, v33
	v_mul_f32_e32 v47, v75, v33
	v_mul_f32_e32 v48, v76, v33
	v_mul_f32_e32 v49, v77, v33
	v_mul_f32_e32 v58, v58, v33
	v_mul_f32_e32 v59, v59, v33
	v_mul_f32_e32 v60, v60, v33
	v_mul_f32_e32 v61, v61, v33
	v_mul_f32_e32 v54, v33, v54
	v_mul_f32_e32 v55, v33, v55
	v_mul_f32_e32 v56, v33, v56
	v_mul_f32_e32 v57, v33, v57
	v_mul_f32_e32 v38, v33, v38
	v_mul_f32_e32 v39, v33, v39
	v_mul_f32_e32 v40, v33, v40
	v_mul_f32_e32 v41, v33, v41
	v_mul_f32_e32 v34, v33, v34
	v_mul_f32_e32 v35, v33, v35
	v_mul_f32_e32 v36, v33, v36
	v_mul_f32_e32 v37, v33, v37
	s_waitcnt lgkmcnt(0)
	v_mul_f32_e32 v28, v33, v28
	v_mul_f32_e32 v29, v33, v29
	v_mul_f32_e32 v30, v33, v30
	v_mul_f32_e32 v31, v33, v31
	v_mul_f32_e32 v24, v33, v24
	v_mul_f32_e32 v25, v33, v25
	v_mul_f32_e32 v26, v33, v26
	v_mul_f32_e32 v27, v33, v27
	v_cndmask_b32_e32 v33, 0, v64, vcc
	buffer_store_dwordx4 v[24:27], v82, s[92:95], 0 offen offset:448
	buffer_store_dwordx4 v[28:31], v82, s[92:95], 0 offen offset:384
	buffer_store_dwordx4 v[34:37], v82, s[92:95], 0 offen offset:320
	buffer_store_dwordx4 v[38:41], v82, s[92:95], 0 offen offset:256
	buffer_store_dwordx4 v[54:57], v82, s[92:95], 0 offen offset:192
	buffer_store_dwordx4 v[58:61], v82, s[92:95], 0 offen offset:128
	buffer_store_dwordx4 v[46:49], v82, s[92:95], 0 offen offset:64
	buffer_store_dwordx4 v[42:45], v82, s[92:95], 0 offen
	v_mul_f32_e32 v24, v62, v33
	v_lshl_or_b32 v36, s80, 4, v159
	v_mul_f32_e32 v37, s3, v24
	v_lshlrev_b32_e32 v64, 2, v65
	v_mul_f32_e32 v32, 0x3f317218, v32
	s_mov_b32 s38, s46
	s_and_b32 s37, s14, 0xffff
	s_mov_b32 s47, s39
	s_and_b32 s45, s2, 0xffff
	v_lshl_or_b32 v38, v36, 9, v188
	v_mul_f32_e32 v16, v37, v16
	v_mul_f32_e32 v17, v37, v17
	v_mul_f32_e32 v18, v37, v18
	v_mul_f32_e32 v19, v37, v19
	buffer_store_dword v32, v64, s[36:39], 0 offen
	buffer_store_dword v2, v64, s[44:47], 0 offen
	v_mul_f32_e32 v24, v70, v37
	v_mul_f32_e32 v25, v71, v37
	v_mul_f32_e32 v26, v72, v37
	v_mul_f32_e32 v27, v73, v37
	v_mul_f32_e32 v28, v66, v37
	v_mul_f32_e32 v29, v67, v37
	v_mul_f32_e32 v30, v68, v37
	v_mul_f32_e32 v31, v69, v37
	v_mul_f32_e32 v32, v37, v50
	v_mul_f32_e32 v33, v37, v51
	v_mul_f32_e32 v34, v37, v52
	v_mul_f32_e32 v35, v37, v53
	v_mul_f32_e32 v8, v37, v8
	v_mul_f32_e32 v9, v37, v9
	v_mul_f32_e32 v10, v37, v10
	v_mul_f32_e32 v11, v37, v11
	v_mul_f32_e32 v12, v37, v12
	v_mul_f32_e32 v13, v37, v13
	v_mul_f32_e32 v14, v37, v14
	v_mul_f32_e32 v15, v37, v15
	v_mul_f32_e32 v4, v37, v4
	v_mul_f32_e32 v5, v37, v5
	v_mul_f32_e32 v6, v37, v6
	v_mul_f32_e32 v7, v37, v7
	v_mul_f32_e32 v20, v37, v20
	v_mul_f32_e32 v21, v37, v21
	v_mul_f32_e32 v22, v37, v22
	v_mul_f32_e32 v23, v37, v23
	v_lshlrev_b32_e32 v2, 2, v36
	v_mul_f32_e32 v3, 0x3f317218, v3
	buffer_store_dwordx4 v[16:19], v38, s[92:95], 0 offen offset:448
	buffer_store_dwordx4 v[20:23], v38, s[92:95], 0 offen offset:384
	buffer_store_dwordx4 v[4:7], v38, s[92:95], 0 offen offset:320
	buffer_store_dwordx4 v[12:15], v38, s[92:95], 0 offen offset:256
	buffer_store_dwordx4 v[8:11], v38, s[92:95], 0 offen offset:192
	buffer_store_dwordx4 v[32:35], v38, s[92:95], 0 offen offset:128
	buffer_store_dwordx4 v[28:31], v38, s[92:95], 0 offen offset:64
	buffer_store_dwordx4 v[24:27], v38, s[92:95], 0 offen
	buffer_store_dword v3, v2, s[36:39], 0 offen
	buffer_store_dword v63, v2, s[44:47], 0 offen
	s_branch .LBB0_45
.LBB0_44:
	v_sub_f32_e32 v32, v32, v43
	v_sub_f32_e32 v3, v3, v42
	v_exp_f32_e32 v32, v32
	v_exp_f32_e32 v3, v3
	v_readlane_b32 s2, v230, 12
	s_mov_b32 s11, s39
	v_mul_f32_e32 v2, v2, v32
	v_mul_f32_e32 v33, v33, v3
	v_rcp_f32_e32 v43, v2
	v_rcp_f32_e32 v42, v33
	v_cmp_lt_f32_e32 vcc, 0, v2
	s_and_b32 s9, s9, 0xffff
	s_nop 0
	v_cndmask_b32_e32 v2, 0, v43, vcc
	v_cmp_lt_f32_e32 vcc, 0, v33
	v_mul_f32_e32 v2, v32, v2
	v_mul_f32_e32 v2, s2, v2
	v_cndmask_b32_e32 v32, 0, v42, vcc
	v_mul_f32_e32 v3, v3, v32
	v_mul_f32_e32 v42, v80, v2
	v_mul_f32_e32 v43, v81, v2
	v_mul_f32_e32 v44, v76, v2
	v_mul_f32_e32 v45, v77, v2
	v_mul_f32_e32 v46, v78, v2
	v_mul_f32_e32 v47, v79, v2
	v_mul_f32_e32 v48, v74, v2
	v_mul_f32_e32 v49, v75, v2
	v_mul_f32_e32 v33, v60, v2
	v_mul_f32_e32 v60, v61, v2
	v_mul_f32_e32 v56, v2, v56
	v_mul_f32_e32 v57, v2, v57
	v_mul_f32_e32 v32, v58, v2
	v_mul_f32_e32 v58, v59, v2
	v_mul_f32_e32 v54, v2, v54
	v_mul_f32_e32 v55, v2, v55
	v_mul_f32_e32 v40, v2, v40
	v_mul_f32_e32 v41, v2, v41
	v_mul_f32_e32 v36, v2, v36
	v_mul_f32_e32 v37, v2, v37
	v_mul_f32_e32 v38, v2, v38
	v_mul_f32_e32 v39, v2, v39
	v_mul_f32_e32 v34, v2, v34
	v_mul_f32_e32 v35, v2, v35
	s_waitcnt lgkmcnt(0)
	v_mul_f32_e32 v30, v2, v30
	v_mul_f32_e32 v31, v2, v31
	v_mul_f32_e32 v59, v2, v26
	v_mul_f32_e32 v27, v2, v27
	v_mul_f32_e32 v28, v2, v28
	v_mul_f32_e32 v29, v2, v29
	v_mul_f32_e32 v24, v2, v24
	v_mul_f32_e32 v2, v2, v25
	v_mul_f32_e32 v3, s2, v3
	v_cvt_pk_bf16_f32 v26, v24, v2
	v_cvt_pk_bf16_f32 v24, v28, v29
	v_cvt_pk_bf16_f32 v25, v30, v31
	v_cvt_pk_bf16_f32 v28, v38, v39
	v_cvt_pk_bf16_f32 v31, v36, v37
	v_cvt_pk_bf16_f32 v29, v40, v41
	v_cvt_pk_bf16_f32 v38, v48, v49
	v_cvt_pk_bf16_f32 v36, v46, v47
	v_cvt_pk_bf16_f32 v39, v44, v45
	v_cvt_pk_bf16_f32 v37, v42, v43
	v_mul_f32_e32 v40, v72, v3
	v_mul_f32_e32 v41, v73, v3
	v_mul_f32_e32 v42, v68, v3
	v_mul_f32_e32 v43, v69, v3
	v_mul_f32_e32 v44, v70, v3
	v_mul_f32_e32 v45, v71, v3
	v_mul_f32_e32 v46, v66, v3
	v_mul_f32_e32 v47, v67, v3
	v_mul_f32_e32 v48, v3, v52
	v_mul_f32_e32 v49, v3, v53
	v_mul_f32_e32 v52, v3, v10
	v_mul_f32_e32 v11, v3, v11
	v_mul_f32_e32 v10, v3, v50
	v_mul_f32_e32 v50, v3, v51
	v_mul_f32_e32 v51, v3, v8
	v_mul_f32_e32 v53, v3, v9
	v_mul_f32_e32 v14, v3, v14
	v_mul_f32_e32 v15, v3, v15
	v_mul_f32_e32 v9, v3, v6
	v_mul_f32_e32 v7, v3, v7
	v_mul_f32_e32 v6, v3, v12
	v_mul_f32_e32 v12, v3, v13
	v_mul_f32_e32 v8, v3, v4
	v_mul_f32_e32 v13, v3, v5
	v_mul_f32_e32 v22, v3, v22
	v_mul_f32_e32 v23, v3, v23
	v_mul_f32_e32 v5, v3, v18
	v_mul_f32_e32 v18, v3, v19
	v_mul_f32_e32 v2, v3, v20
	v_mul_f32_e32 v19, v3, v21
	v_mul_f32_e32 v4, v3, v16
	v_mul_f32_e32 v3, v3, v17
	v_cvt_pk_bf16_f32 v27, v59, v27
	v_cvt_pk_bf16_f32 v4, v4, v3
	v_cvt_pk_bf16_f32 v2, v2, v19
	v_cvt_pk_bf16_f32 v5, v5, v18
	v_cvt_pk_bf16_f32 v3, v22, v23
	v_cvt_pk_bf16_f32 v30, v34, v35
	v_cvt_pk_bf16_f32 v34, v54, v55
	v_cvt_pk_bf16_f32 v32, v32, v58
	v_cvt_pk_bf16_f32 v35, v56, v57
	v_cvt_pk_bf16_f32 v33, v33, v60
	v_lshl_or_b32 v20, s93, 13, v174
	v_permlane16_swap_b32_e32 v25, v27
	v_permlane16_swap_b32_e32 v24, v26
	v_cvt_pk_bf16_f32 v8, v8, v13
	v_cvt_pk_bf16_f32 v6, v6, v12
	v_cvt_pk_bf16_f32 v9, v9, v7
	v_cvt_pk_bf16_f32 v7, v14, v15
	v_cvt_pk_bf16_f32 v12, v51, v53
	v_cvt_pk_bf16_f32 v10, v10, v50
	v_cvt_pk_bf16_f32 v13, v52, v11
	v_cvt_pk_bf16_f32 v11, v48, v49
	v_cvt_pk_bf16_f32 v16, v46, v47
	v_cvt_pk_bf16_f32 v14, v44, v45
	v_cvt_pk_bf16_f32 v17, v42, v43
	v_cvt_pk_bf16_f32 v15, v40, v41
	v_lshl_or_b32 v18, s80, 12, v174
	v_permlane16_swap_b32_e32 v3, v5
	v_permlane16_swap_b32_e32 v2, v4
	v_permlane16_swap_b32_e32 v37, v39
	v_permlane16_swap_b32_e32 v36, v38
	v_permlane16_swap_b32_e32 v33, v35
	v_permlane16_swap_b32_e32 v32, v34
	v_permlane16_swap_b32_e32 v29, v31
	v_permlane16_swap_b32_e32 v28, v30
	buffer_store_dwordx4 v[24:27], v20, s[8:11], 0 offen offset:192
	buffer_store_dwordx4 v[28:31], v20, s[8:11], 0 offen offset:128
	buffer_store_dwordx4 v[32:35], v20, s[8:11], 0 offen offset:64
	buffer_store_dwordx4 v[36:39], v20, s[8:11], 0 offen
	v_permlane16_swap_b32_e32 v15, v17
	v_permlane16_swap_b32_e32 v14, v16
	v_permlane16_swap_b32_e32 v11, v13
	v_permlane16_swap_b32_e32 v10, v12
	v_permlane16_swap_b32_e32 v7, v9
	v_permlane16_swap_b32_e32 v6, v8
	buffer_store_dwordx4 v[2:5], v18, s[8:11], 0 offen offset:192
	buffer_store_dwordx4 v[6:9], v18, s[8:11], 0 offen offset:128
	buffer_store_dwordx4 v[10:13], v18, s[8:11], 0 offen offset:64
	buffer_store_dwordx4 v[14:17], v18, s[8:11], 0 offen
.LBB0_45:
	v_readlane_b32 s44, v230, 10
	s_mov_b32 s26, 0x2aaaaaab
	s_mov_b32 s27, 0x15555556
	s_movk_i32 s34, 0xc0
	v_readlane_b32 s45, v230, 11
.LBB0_46:
	s_and_saveexec_b64 s[2:3], s[44:45]
	s_cbranch_execz .LBB0_3
.LBB0_47:
	v_mbcnt_lo_u32_b32 v2, exec_lo, 0
	v_mbcnt_hi_u32_b32 v2, exec_hi, v2
	v_cmp_eq_u32_e32 vcc, 0, v2
	s_mov_b64 s[8:9], exec
	s_and_saveexec_b64 s[6:7], vcc
	s_cbranch_execz .LBB0_2
	s_bcnt1_i32_b64 s8, s[8:9]
	v_mov_b32_e32 v3, s8
	global_atomic_add v3, v187, v3, s[78:79] sc0
	s_branch .LBB0_2
.LBB0_49:
	s_waitcnt vmcnt(3)
.LBB0_50:
	s_and_b64 s[6:7], s[42:43], exec
	s_barrier
	s_cbranch_scc0 .LBB0_52
	s_barrier
	s_waitcnt vmcnt(3)
.LBB0_52:
	s_and_b64 s[6:7], s[12:13], exec
	s_barrier
	s_cbranch_scc0 .LBB0_55
	s_lshl_b32 s2, s3, 6
	s_sub_i32 s6, s98, s2
	s_or_b32 s2, s3, 2
	s_add_i32 s7, s2, s86
	s_sub_i32 s8, s6, s84
	s_lshl_b32 s6, s7, 6
	s_add_i32 s7, s8, 0xffffff80
.LBB0_54:
	s_xor_b32 s8, s86, 2
	s_add_i32 s8, s8, s3
	s_min_i32 s9, s7, 64
	s_and_b32 s11, s8, 3
	s_lshl_b32 s8, s9, 7
	s_add_i32 s12, s2, s86
	s_cmp_lt_i32 s12, s83
	s_mulk_i32 s9, 0xc0
	s_cselect_b32 s10, s8, 0
	s_cselect_b32 s8, s12, s92
	s_cselect_b32 s38, s9, 0
	s_lshr_b32 s8, s8, 1
	s_add_i32 s8, s8, s96
	s_lshl_b32 s8, s8, 2
	s_buffer_load_dword s40, s[68:71], s8 offset:0x0
	s_and_b32 s12, s6, 64
	s_mul_i32 s8, s12, 0xc0
	s_add_u32 s8, s8, s64
	s_addc_u32 s13, 0, s65
	s_waitcnt lgkmcnt(0)
	s_mul_i32 s9, s40, 0x6000
	s_add_u32 s36, s8, s9
	s_mul_hi_u32 s8, s40, 0x6000
	s_addc_u32 s8, s13, s8
	s_and_b32 s37, s8, 0xffff
	s_lshl_b64 s[8:9], s[40:41], 14
	s_lshl_b32 s13, s11, 13
	s_lshl_b32 s12, s12, 7
	s_add_u32 s12, s12, s66
	s_addc_u32 s16, 0, s67
	s_add_u32 s8, s12, s8
	s_mulk_i32 s11, 0x3000
	s_addc_u32 s9, s16, s9
	s_add_i32 s12, s11, s14
	s_add_i32 m0, s12, 0x8000
	s_add_i32 s11, s11, s15
	buffer_load_dwordx4 v190, s[36:39], 0 offen lds
	s_add_i32 m0, s11, 0x8000
	s_mov_b32 s11, s39
	buffer_load_dwordx4 v191, s[36:39], 0 offen lds
	s_and_b32 s9, s9, 0xffff
	s_or_b32 m0, s95, s13
	s_sub_i32 s7, s7, 64
	buffer_load_dwordx4 v192, s[8:11], 0 offen lds
	s_add_i32 s6, s6, 64
	s_add_i32 s86, s86, 1
	s_cmp_lt_i32 s86, s83
	s_waitcnt vmcnt(3)
	s_barrier
	s_waitcnt vmcnt(3)
	s_barrier
	s_cbranch_scc1 .LBB0_54
.LBB0_55:
	s_and_b64 s[2:3], s[18:19], exec
	s_cbranch_scc0 .LBB0_57
	s_barrier
.LBB0_57:
	s_waitcnt vmcnt(0)
	s_barrier
	s_and_saveexec_b64 s[2:3], s[44:45]
	s_cbranch_execz .LBB0_3
	s_branch .LBB0_47
.LBB0_58:
	s_endpgm
.Lfunc_end0:
	.size	pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4, .Lfunc_end0-pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4
	.section	.rodata,"a",@progbits
	.p2align	6, 0x0
	.amdhsa_kernel pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4
		.amdhsa_group_segment_fixed_size 81920
		.amdhsa_private_segment_fixed_size 0
		.amdhsa_kernarg_size 144
		.amdhsa_user_sgpr_count 2
		.amdhsa_user_sgpr_dispatch_ptr 0
		.amdhsa_user_sgpr_queue_ptr 0
		.amdhsa_user_sgpr_kernarg_segment_ptr 1
		.amdhsa_user_sgpr_dispatch_id 0
		.amdhsa_user_sgpr_kernarg_preload_length 0
		.amdhsa_user_sgpr_kernarg_preload_offset 0
		.amdhsa_user_sgpr_private_segment_size 0
		.amdhsa_uses_dynamic_stack 0
		.amdhsa_enable_private_segment 0
		.amdhsa_system_sgpr_workgroup_id_x 1
		.amdhsa_system_sgpr_workgroup_id_y 0
		.amdhsa_system_sgpr_workgroup_id_z 0
		.amdhsa_system_sgpr_workgroup_info 0
		.amdhsa_system_vgpr_workitem_id 0
		.amdhsa_next_free_vgpr 231
		.amdhsa_next_free_sgpr 100
		.amdhsa_accum_offset 232
		.amdhsa_reserve_vcc 1
		.amdhsa_float_round_mode_32 0
		.amdhsa_float_round_mode_16_64 0
		.amdhsa_float_denorm_mode_32 3
		.amdhsa_float_denorm_mode_16_64 3
		.amdhsa_dx10_clamp 1
		.amdhsa_ieee_mode 1
		.amdhsa_fp16_overflow 0
		.amdhsa_tg_split 0
		.amdhsa_exception_fp_ieee_invalid_op 0
		.amdhsa_exception_fp_denorm_src 0
		.amdhsa_exception_fp_ieee_div_zero 0
		.amdhsa_exception_fp_ieee_overflow 0
		.amdhsa_exception_fp_ieee_underflow 0
		.amdhsa_exception_fp_ieee_inexact 0
		.amdhsa_exception_int_div_zero 0
	.end_amdhsa_kernel
	.text

	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.num_vgpr, 231
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.num_agpr, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.numbered_sgpr, 100
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.num_named_barrier, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.private_seg_size, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.uses_vcc, 1
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.uses_flat_scratch, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.has_dyn_sized_stack, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.has_recursion, 0
	.set .Lpa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.has_indirect_call, 0
	.p2alignl 6, 3212836864
	.fill 256, 4, 3212836864
	.section	.AMDGPU.gpr_maximums,"",@progbits
	.set amdgpu.max_num_vgpr, 0
	.set amdgpu.max_num_agpr, 0
	.set amdgpu.max_num_sgpr, 0
	.set amdgpu.max_num_named_barrier, 0
	.text
	.section	".note.GNU-stack","",@progbits
	.amdgpu_metadata
---
amdhsa.kernels:
  - .agpr_count:     0
    .args:
      - .address_space:  global
        .offset:         0
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         8
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         16
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         24
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         32
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         40
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         48
        .size:           8
        .value_kind:     global_buffer
      - .offset:         56
        .size:           4
        .value_kind:     by_value
      - .offset:         60
        .size:           4
        .value_kind:     by_value
      - .offset:         64
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         72
        .size:           8
        .value_kind:     global_buffer
      - .offset:         80
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         88
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         96
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         104
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         112
        .size:           8
        .value_kind:     global_buffer
      - .offset:         120
        .size:           4
        .value_kind:     by_value
      - .address_space:  global
        .offset:         128
        .size:           8
        .value_kind:     global_buffer
      - .address_space:  global
        .offset:         136
        .size:           8
        .value_kind:     global_buffer
    .group_segment_fixed_size: 81920
    .kernarg_segment_align: 8
    .kernarg_segment_size: 144
    .max_flat_workgroup_size: 512
    .name:           pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4
    .private_segment_fixed_size: 0
    .reqd_workgroup_size:
      - 512
      - 1
      - 1
    .sgpr_count:     106
    .sgpr_spill_count: 19
    .symbol:         pa_decode_pingpong_persist_kvfp8_d192_v128_bs128_gqa16_mtp16_m2r8c4_s4_direct_mx32_v4.kd
    .uniform_work_group_size: 1
    .uses_dynamic_stack: false
    .vgpr_count:     231
    .vgpr_spill_count: 0
    .wavefront_size: 64
amdhsa.target:   amdgcn-amd-amdhsa-unknown-gfx950
amdhsa.version:
  - 1
  - 2
...

	.end_amdgpu_metadata
