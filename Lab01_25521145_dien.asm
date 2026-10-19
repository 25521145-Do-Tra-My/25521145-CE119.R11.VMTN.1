# Vai tro cac thanh ghi $s*:
#   $s0 = x, so kWh nguoi dung nhap
#   $s1 = tong tien dien
#   $s2 = nguong cua bac truoc
#   $s3 = chi so bac i (0..5)
#   $s4 = so bac (6)

        .data
cap:      .word 50, 100, 200, 300, 400, 9999
gia:      .word 1700, 1760, 2050, 2600, 2950, 3100
msg_nhap: .asciiz "Nhap so kWh (0..9999): "
msg_loi:  .asciiz "Gia tri khong hop le, nhap lai.\n"
msg_kq:   .asciiz "Tien dien: "
msg_dong: .asciiz " dong\n"

        .text
main:
nhap:
        li    $v0, 4
        la    $a0, msg_nhap
        syscall

        li    $v0, 5
        syscall
        move  $s0, $v0

        sltiu $t0, $s0, 10000
        bne   $t0, $zero, tinh

        li    $v0, 4
        la    $a0, msg_loi
        syscall
        j     nhap

tinh:
        li    $s1, 0
        li    $s2, 0
        li    $s3, 0
        li    $s4, 6

vong:
        beq   $s3, $s4, xong
        slt   $t0, $s2, $s0
        beq   $t0, $zero, xong

        sll   $t1, $s3, 2
        lw    $t2, cap($t1)
        lw    $t3, gia($t1)

        slt   $t4, $s0, $t2
        beq   $t4, $zero, dung_cap
        move  $t2, $s0
dung_cap:
        sub   $t5, $t2, $s2
        mul   $t5, $t5, $t3
        add   $s1, $s1, $t5
        lw    $s2, cap($t1)
        addi  $s3, $s3, 1
        j     vong

xong:
        li    $v0, 4
        la    $a0, msg_kq
        syscall

        li    $v0, 1
        move  $a0, $s1
        syscall

        li    $v0, 4
        la    $a0, msg_dong
        syscall

        li    $v0, 10
        syscall