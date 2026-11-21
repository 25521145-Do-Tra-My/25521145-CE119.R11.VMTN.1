.data
scores:    .word 0, 8, 2, 3, 7, 10, 1, 7, 0, 3, 9, 8
n_scores:  .word 12
grade_tab: .byte 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3
           .align 2
hist:      .word 0, 0, 0, 0

str_min:   .asciiz "min="
str_max:   .asciiz " max="
str_g0:    .asciiz "g0="
str_g1:    .asciiz " g1="
str_g2:    .asciiz " g2="
str_g3:    .asciiz " g3="

.text
main:
    # 1. Goi stats
    la   $a0, scores
    lw   $a1, n_scores
    jal  stats
    move $s0, $v0               # min
    move $s1, $v1               # max

    # In dong 1: min=<val> max=<val>
    la   $a0, str_min
    li   $v0, 4
    syscall
    move $a0, $s0
    li   $v0, 1
    syscall
    la   $a0, str_max
    li   $v0, 4
    syscall
    move $a0, $s1
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall

    # 2. Goi histogram
    la   $a0, scores
    lw   $a1, n_scores
    la   $a2, grade_tab
    la   $a3, hist
    jal  histogram

    # In dong 2: g0=.. g1=.. g2=.. g3=..
    la   $s2, hist
    la   $a0, str_g0
    li   $v0, 4
    syscall
    lw   $a0, 0($s2)
    li   $v0, 1
    syscall
    la   $a0, str_g1
    li   $v0, 4
    syscall
    lw   $a0, 4($s2)
    li   $v0, 1
    syscall
    la   $a0, str_g2
    li   $v0, 4
    syscall
    lw   $a0, 8($s2)
    li   $v0, 1
    syscall
    la   $a0, str_g3
    li   $v0, 4
    syscall
    lw   $a0, 12($s2)
    li   $v0, 1
    syscall
    li   $a0, 10
    li   $v0, 11
    syscall

    # 3. Goi draw_hist (Phan mo rong)
    la   $a0, hist
    li   $a1, 4
    jal  draw_hist

    li   $v0, 10
    syscall

# stats: tim min, max trong mang word
# Tham so : $a0 = dia chi mang, $a1 = n (n >= 1)
# Tra ve  : $v0 = min, $v1 = max
# Thanh ghi: $t0, $t1
stats:
    lw   $v0, 0($a0)
    move $v1, $v0
    addi $a0, $a0, 4
    addi $a1, $a1, -1
st_loop:
    beq  $a1, $zero, st_done
    lw   $t0, 0($a0)
    slt  $t1, $t0, $v0
    beq  $t1, $zero, st_chk_max
    move $v0, $t0
st_chk_max:
    slt  $t1, $v1, $t0
    beq  $t1, $zero, st_next
    move $v1, $t0
st_next:
    addi $a0, $a0, 4
    addi $a1, $a1, -1
    j    st_loop
st_done:
    jr   $ra

# histogram: dem so luong moi nhom xep loai qua bang tra
# Tham so : $a0 = scores, $a1 = n, $a2 = grade_tab, $a3 = hist
# Tra ve  : khong co
# Thanh ghi: $t0-$t4
histogram:
    beq  $a1, $zero, hg_done
    lw   $t0, 0($a0)
    add  $t1, $a2, $t0
    lbu  $t2, 0($t1)
    sll  $t2, $t2, 2
    add  $t3, $a3, $t2
    lw   $t4, 0($t3)
    addi $t4, $t4, 1
    sw   $t4, 0($t3)
    addi $a0, $a0, 4
    addi $a1, $a1, -1
    j    histogram
hg_done:
    jr   $ra

# draw_hist: ve bieu do cot ngang pho diem bang ky tu '|'
# Tham so : $a0 = dia chi mang hist, $a1 = so nhom (4)
# Tra ve  : khong co
# Thanh ghi: $t0-$t4
draw_hist:
    move $t0, $a0
    move $t1, $a1
    li   $t2, 0
dh_group_loop:
    beq  $t2, $t1, dh_done
    li   $a0, 'g'
    li   $v0, 11
    syscall
    move $a0, $t2
    li   $v0, 1
    syscall
    li   $a0, ':'
    li   $v0, 11
    syscall
    li   $a0, ' '
    li   $v0, 11
    syscall
    lw   $t3, 0($t0)
    li   $t4, 0
dh_bar_loop:
    beq  $t4, $t3, dh_next_group
    li   $a0, '|'
    li   $v0, 11
    syscall
    addi $t4, $t4, 1
    j    dh_bar_loop
dh_next_group:
    li   $a0, 10
    li   $v0, 11
    syscall
    addi $t0, $t0, 4
    addi $t2, $t2, 1
    j    dh_group_loop
dh_done:
    jr   $ra