.data
buf:        .space 16               # vung dem >= 11 byte cho utoa
div_pairs:  .word 100,        7
            .word 0xFFFFFFFF, 10
            .word 7,          10
            .word 25521145,   10
            .word 12345,      0

utoa_vals:  .word 0, 7, 10, 4294967295, 25521145, 1000000005

.text
.globl main


main:
        li    $a0, 4294967295
        la    $a1, buf
        jal   utoa
        li    $v0, 10
        syscall

loop_32:
        lw    $s2, 0($s0)           # A
        lw    $s3, 4($s0)           # B

        # 1) Chia phan mem divu_sw
        move  $a0, $s2
        move  $a1, $s3
        jal   divu_sw
        move  $a0, $v0              # thuong
        move  $a1, $v1              # so du
        jal   print_pair

        # 2) Chia phan cung divu
        divu  $s2, $s3
        mflo  $a0                   # thuong
        mfhi  $a1                   # so du
        jal   print_pair

        addiu $s0, $s0, 8
        addiu $s1, $s1, -1
        bne   $s1, $zero, loop_32

        # --- BUOC 3.3: Doi 6 gia tri sang chuoi thap phan ---
        la    $s0, utoa_vals
        li    $s1, 6

loop_33:
        lw    $s2, 0($s0)           # gia tri can doi
        move  $a0, $s2
        la    $a1, buf
        jal   utoa                  # ghi chuoi vao buf

        # In chuoi do utoa tao
        la    $a0, buf
        li    $v0, 4
        syscall

        # In dau '/'
        li    $a0, 47               # '/'
        li    $v0, 11
        syscall

        # In lai gia tri bang syscall 36 de doi chieu
        move  $a0, $s2
        li    $v0, 36
        syscall

        # Xuong dong
        li    $a0, 10
        li    $v0, 11
        syscall

        addiu $s0, $s0, 4
        addiu $s1, $s1, -1
        bne   $s1, $zero, loop_33

        li    $v0, 10
        syscall


divu_sw:
        bne   $a1, $zero, divu_ok
        addiu $v0, $zero, -1        # 0xFFFFFFFF
        addu  $v1, $a0, $zero       # so du = so bi chia
        jr    $ra

divu_ok:
        addu  $t0, $a0, $zero       # rem_lo = so bi chia
        addu  $t1, $zero, $zero     # rem_hi = 0
        addu  $t2, $zero, $zero     # div_lo = 0
        addu  $t3, $a1, $zero       # div_hi = so chia
        addu  $v0, $zero, $zero     # thuong = 0
        addiu $t4, $zero, 33        # 33 buoc

divu_loop:
        # Kiem tra So chia ($t3:$t2) <= So du ($t1:$t0)
        sltu  $t5, $t1, $t3         # rem_hi < div_hi?
        bne   $t5, $zero, divu_skip
        bne   $t1, $t3, divu_sub    # rem_hi > div_hi -> tru
        sltu  $t5, $t0, $t2         # rem_lo < div_lo?
        bne   $t5, $zero, divu_skip

divu_sub:
        # So du = So du - So chia (64 bit)
        sltu  $t5, $t0, $t2         # bit muon tu nua thap
        subu  $t0, $t0, $t2
        subu  $t1, $t1, $t3
        subu  $t1, $t1, $t5
        sll   $v0, $v0, 1           # dich trai Thuong, dat bit 0 = 1
        ori   $v0, $v0, 1
        j     divu_shift

divu_skip:
        sll   $v0, $v0, 1           # dich trai Thuong, bit 0 = 0

divu_shift:
        # Dich phai So chia 64 bit sang phai 1 bit
        sll   $t5, $t3, 31          # bit 0 cua div_hi -> bit 31
        srl   $t2, $t2, 1
        or    $t2, $t2, $t5
        srl   $t3, $t3, 1

        addiu $t4, $t4, -1
        bne   $t4, $zero, divu_loop

        addu  $v1, $t0, $zero       # $v1 = so du
        jr    $ra


rev_range:
        slt   $t0, $a1, $a2
        beq   $t0, $zero, rev_end
        addu  $t1, $a0, $a1
        addu  $t2, $a0, $a2
        lbu   $t3, 0($t1)
        lbu   $t4, 0($t2)
        sb    $t4, 0($t1)
        sb    $t3, 0($t2)
        addiu $a1, $a1, 1
        addiu $a2, $a2, -1
        j     rev_range
rev_end:
        jr    $ra


utoa:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        addu  $s0, $a0, $zero       # val
        addu  $s1, $a1, $zero       # buf
        addu  $s2, $zero, $zero     # count = 0

        bne   $s0, $zero, utoa_loop
        addiu $t0, $zero, 48        # '0'
        sb    $t0, 0($s1)
        sb    $zero, 1($s1)
        addiu $v0, $zero, 1
        j     utoa_epilogue

utoa_loop:
        addu  $a0, $s0, $zero
        addiu $a1, $zero, 10
        jal   divu_sw
        addiu $t0, $v1, 48          # du + '0'
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        addu  $s0, $v0, $zero       # val = thuong
        bne   $s0, $zero, utoa_loop

        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)         # ky tu ket thuc '\0'
        addu  $a0, $s1, $zero
        addu  $a1, $zero, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        addu  $v0, $s2, $zero

utoa_epilogue:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra


utoa_hw:
        addiu $sp, $sp, -16
        sw    $ra, 12($sp)
        sw    $s0, 8($sp)
        sw    $s1, 4($sp)
        sw    $s2, 0($sp)

        addu  $s0, $a0, $zero
        addu  $s1, $a1, $zero
        addu  $s2, $zero, $zero

        bne   $s0, $zero, utoahw_loop
        addiu $t0, $zero, 48
        sb    $t0, 0($s1)
        sb    $zero, 1($s1)
        addiu $v0, $zero, 1
        j     utoahw_epilogue

utoahw_loop:
        addiu $t0, $zero, 10
        divu  $s0, $t0
        mflo  $v0
        mfhi  $v1
        addiu $t0, $v1, 48
        addu  $t1, $s1, $s2
        sb    $t0, 0($t1)
        addiu $s2, $s2, 1
        addu  $s0, $v0, $zero
        bne   $s0, $zero, utoahw_loop

        addu  $t1, $s1, $s2
        sb    $zero, 0($t1)
        addu  $a0, $s1, $zero
        addu  $a1, $zero, $zero
        addiu $a2, $s2, -1
        jal   rev_range
        addu  $v0, $s2, $zero

utoahw_epilogue:
        lw    $s2, 0($sp)
        lw    $s1, 4($sp)
        lw    $s0, 8($sp)
        lw    $ra, 12($sp)
        addiu $sp, $sp, 16
        jr    $ra



print_pair:
        move  $t9, $a1
        li    $v0, 34               # in so nguyen dang hex
        syscall
        li    $a0, 32               # dau cach
        li    $v0, 11
        syscall
        move  $a0, $t9
        li    $v0, 34
        syscall
        li    $a0, 10               # xuong dong
        li    $v0, 11
        syscall
        jr    $ra