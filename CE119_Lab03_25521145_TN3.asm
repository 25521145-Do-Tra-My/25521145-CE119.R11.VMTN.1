.data
n_val:  .word 20
msg:    .asciiz "F(n) = "

.text
.globl main
main:
        la    $a0, n_val
        lw    $a0, 0($a0)
        jal   fib_rec           # Doi thanh jal fib_iter khi can do fib_iter
        move  $s0, $v0

        la    $a0, msg
        li    $v0, 4
        syscall
        move  $a0, $s0
        li    $v0, 1
        syscall

        li    $v0, 10
        syscall

# fib_rec: tinh F(n) bang de quy (thu tuc khong la)
# Tham so : $a0 = n (n >= 0)
# Tra ve  : $v0 = F(n)
# Thanh ghi: $s0, $s1, $ra (khung 12 byte), $t0
fib_rec:
        addi  $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)

        slti  $t0, $a0, 2
        bne   $t0, $zero, fr_base

        move  $s0, $a0
        addi  $a0, $s0, -1
        jal   fib_rec
        move  $s1, $v0
        addi  $a0, $s0, -2
        jal   fib_rec
        add   $v0, $s1, $v0
        j     fr_end

fr_base:
        move  $v0, $a0

fr_end:
        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addi  $sp, $sp, 12
        jr    $ra

# fib_iter: tinh F(n) bang vong lap (thu tuc la)
# Tham so : $a0 = n    Tra ve : $v0 = F(n)
# Thanh ghi: $t0-$t3
fib_iter:
        move  $v0, $zero        # a = F(0)
        li    $t0, 1            # b = F(1)
        move  $t1, $zero        # i = 0
fi_loop:
        slt   $t2, $t1, $a0
        beq   $t2, $zero, fi_done
        addu  $t3, $v0, $t0     # a + b
        move  $v0, $t0
        move  $t0, $t3
        addiu $t1, $t1, 1
        j     fi_loop
fi_done:
        jr    $ra