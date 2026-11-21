.data
n_val:  .word 20
msg:    .asciiz "F(n) = "

.text
.globl main
main:
        la    $a0, n_val
        lw    $a0, 0($a0)
        jal   fib_opt
        move  $s0, $v0

        la    $a0, msg
        li    $v0, 4
        syscall
        move  $a0, $s0
        li    $v0, 1
        syscall

        li    $v0, 10
        syscall

# fib_opt: tinh F(n) de quy toi uu truong hop co so
# Tham so : $a0 = n (n >= 0)
# Tra ve  : $v0 = F(n)
# Thanh ghi: $s0, $s1, $ra (chi cap khung 12 byte khi n >= 2), $t0
fib_opt:
        slti  $t0, $a0, 2
        beq   $t0, $zero, fo_rec
        move  $v0, $a0
        jr    $ra

fo_rec:
        addi  $sp, $sp, -12
        sw    $ra, 8($sp)
        sw    $s0, 4($sp)
        sw    $s1, 0($sp)

        move  $s0, $a0
        addi  $a0, $s0, -1
        jal   fib_opt
        move  $s1, $v0
        addi  $a0, $s0, -2
        jal   fib_opt
        add   $v0, $s1, $v0

        lw    $s1, 0($sp)
        lw    $s0, 4($sp)
        lw    $ra, 8($sp)
        addi  $sp, $sp, 12
        jr    $ra