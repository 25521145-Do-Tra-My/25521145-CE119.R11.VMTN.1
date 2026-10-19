# Vai tro cac thanh ghi $s*:
#   $s0 = a (5), cong vao cao do
#   $s1 = do dai 1 don vi nhip (ms) = 150 + 10*b = 190
#   $s2 = chi so nhac i (0..14)
#   $s3 = tong thoi luong du kien (ms), cong don
#   $s4 = so nhac (15)
#   $s5 = thoi diem bat dau (ms)
#   $s6 = thoi gian do duoc (ms)

        .data
cao:    .word 64, 64, 65, 67, 67, 65, 64, 62, 60, 60, 62, 64, 64, 62, 62
dai:    .word 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 1, 4
cach:   .asciiz " "
xdong:  .asciiz "\n"
msg_t1: .asciiz "Tong du kien (ms): "
msg_t2: .asciiz "Thoi gian do duoc (ms): "

        .text
main:
        li    $s0, 5
        li    $s1, 190
        li    $s2, 0
        li    $s3, 0
        li    $s4, 15

        li    $v0, 30
        syscall
        move  $s5, $a0

lap:
        beq   $s2, $s4, xong

        sll   $t0, $s2, 2
        lw    $t1, cao($t0)
        lw    $t2, dai($t0)
        add   $t1, $t1, $s0
        mul   $t2, $t2, $s1
        add   $s3, $s3, $t2

        li    $v0, 1
        move  $a0, $t1
        syscall
        li    $v0, 4
        la    $a0, cach
        syscall
        li    $v0, 1
        move  $a0, $t2
        syscall
        li    $v0, 4
        la    $a0, xdong
        syscall

        li    $v0, 31
        move  $a0, $t1
        move  $a1, $t2
        li    $a2, 0
        li    $a3, 100
        syscall

        li    $v0, 32
        move  $a0, $t2
        syscall

        addi  $s2, $s2, 1
        j     lap

xong:
        li    $v0, 30
        syscall
        sub   $s6, $a0, $s5

        li    $v0, 4
        la    $a0, msg_t1
        syscall
        li    $v0, 1
        move  $a0, $s3
        syscall
        li    $v0, 4
        la    $a0, xdong
        syscall

        li    $v0, 4
        la    $a0, msg_t2
        syscall
        li    $v0, 1
        move  $a0, $s6
        syscall
        li    $v0, 4
        la    $a0, xdong
        syscall

        li    $v0, 10
        syscall