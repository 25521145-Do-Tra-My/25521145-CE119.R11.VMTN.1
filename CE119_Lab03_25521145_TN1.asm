.data
msg:    .asciiz "Ket qua: "
.text
.globl main
main:
        li    $a0, 5            # x = 5
        jal   outer             # v0 = outer(5)
        move  $s0, $v0
        li    $v0, 4
        la    $a0, msg
        syscall
        move  $a0, $s0
        li    $v0, 1
        syscall
        li    $v0, 10
        syscall
# outer(x) = inner(x) + 1
outer:
        addi $sp, $sp, -4    # addi $rt, $rs, imm : $sp = $sp - 4, xin 4 byte trong stack
        sw $ra, 0($sp)       # sw $rt, offset($rs) : cất $ra (đường về main) vào địa chỉ $sp
    	jal inner            # jal label : gọi inner, $ra bị ghi đè nhưng bản gốc đã cất rồi
    	addi $v0, $v0, 1     # addi $rt, $rs, imm : $v0 = $v0 + 1
    	lw $ra, 0($sp)       # lw $rt, offset($rs) : nạp lại $ra gốc từ stack
    	addi $sp, $sp, 4     # addi $rt, $rs, imm : $sp = $sp + 4, trả lại 4 byte
    	jr $ra  
# inner(x) = 2 * x
inner:
        add   $v0, $a0, $a0
        jr    $ra
