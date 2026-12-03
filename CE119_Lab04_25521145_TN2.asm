.data
pairs:  .word 0xFFFFFFFF, 0xFFFFFFFF
        .word 0x80000000, 0x80000000
        .word 0x7FFFFFFF, 0x80000000
        .word 25521145,   25521145
        .word -25521145,  25521145

.text
.globl main

main:
        li    $a0, 25521145
        li    $a1, 25521145
        jal   multu_sw
        li    $v0, 10
        syscall
test_loop:
        lw    $s2, 0($s0)           # $s2 = A
        lw    $s3, 4($s0)           # $s3 = B

        # 1. Nhan khong dau bang phan mem (multu_sw)
        move  $a0, $s2
        move  $a1, $s3
        jal   multu_sw
        move  $a0, $v1              # nua cao
        move  $a1, $v0              # nua thap
        jal   print_pair

        # 2. Nhan khong dau bang phan cung (multu)
        multu $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        # 3. Nhan co dau bang phan mem (mult_sw)
        move  $a0, $s2
        move  $a1, $s3
        jal   mult_sw
        move  $a0, $v1              # nua cao
        move  $a1, $v0              # nua thap
        jal   print_pair

        # 4. Nhan co dau bang phan cung (mult)
        mult  $s2, $s3
        mfhi  $a0
        mflo  $a1
        jal   print_pair

        addiu $s0, $s0, 8           # cap tiep theo
        addiu $s1, $s1, -1
        bne   $s1, $zero, test_loop

        li    $v0, 10               # thoat chuong trinh
        syscall


multu_sw:
        addu  $v0, $zero, $zero     # tich_thap = 0
        addu  $v1, $zero, $zero     # tich_cao  = 0
        addu  $t0, $a0, $zero       # sobinhan_thap = A
        addu  $t1, $zero, $zero     # sobinhan_cao  = 0
        addu  $t2, $a1, $zero       # sonhan = B
        addiu $t3, $zero, 32        # bien dem = 32 vong

multu_loop:
        andi  $t4, $t2, 1           # lay bit 0 cua so nhan
        beq   $t4, $zero, multu_skip

        # Tich 64 bit += So bi nhan 64 bit
        addu  $v0, $v0, $t0         # cong nua thap
        sltu  $t5, $v0, $t0         # bit nho C tu nua thap
        addu  $v1, $v1, $t1         # cong nua cao
        addu  $v1, $v1, $t5         # cong them bit nho C

multu_skip:
        # Dich trai So bi nhan 64 bit sang trai 1 bit
        srl   $t4, $t0, 31          # trich bit 31 cua nua thap truoc khi dich
        sll   $t1, $t1, 1           # dich trai nua cao
        or    $t1, $t1, $t4         # day bit 31 vao bit 0 nua cao
        sll   $t0, $t0, 1           # dich trai nua thap

        # Dich phai So nhan 1 bit
        srl   $t2, $t2, 1

        addiu $t3, $t3, -1
        bne   $t3, $zero, multu_loop
        jr    $ra


mult_sw:
        addiu $sp, $sp, -8
        sw    $ra, 4($sp)
        sw    $s0, 0($sp)

        xor   $s0, $a0, $a1         # bit 31 = 1 neu A va B trai dau

        # Lay tri tuyet doi khong dau bang subu (tranh tran voi 0x80000000)
        bgez  $a0, mult_sw_abs_b
        subu  $a0, $zero, $a0
mult_sw_abs_b:
        bgez  $a1, mult_sw_call
        subu  $a1, $zero, $a1

mult_sw_call:
        jal   multu_sw              # $v0 = lo, $v1 = hi cua |A|*|B|

        # Neu hai so trai dau -> lay bu 2 cho tich 64 bit ($v1:$v0)
        bgez  $s0, mult_sw_done
        nor   $v0, $v0, $zero
        nor   $v1, $v1, $zero
        addiu $v0, $v0, 1
        sltiu $t0, $v0, 1           # nho = 1 neu $v0 quay ve 0
        addu  $v1, $v1, $t0

mult_sw_done:
        lw    $s0, 0($sp)
        lw    $ra, 4($sp)
        addiu $sp, $sp, 8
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