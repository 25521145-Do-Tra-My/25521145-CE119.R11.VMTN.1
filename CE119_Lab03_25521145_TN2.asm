.data                          # .data : bắt đầu vùng dữ liệu
str1: .asciiz "kien truc may tinh"   # label: .asciiz "chuỗi" : chuỗi kết thúc bằng byte 0
str2: .asciiz "mips"           # chuỗi thử 2
str3: .asciiz ""               # chuỗi rỗng
str4: .asciiz "a bc def"       # chuỗi thử 4
str5: .asciiz "dao chuoi tai cho tiet kiem bo nho"  # S(5) của mày
table: .word str1, str2, str3, str4, str5  # .word : mảng 5 địa chỉ trỏ tới 5 chuỗi
bar: .asciiz "|"               # dấu | để thấy rõ chuỗi rỗng
nl: .asciiz "\n"               # xuống dòng

.text                          # .text : bắt đầu vùng lệnh
.globl main                    # .globl label : cho MARS biết điểm bắt đầu là main
main:                          # main: : label bắt đầu chương trình
    la $s0, table              # la $rd, label : $s0 = địa chỉ mảng table
    li $s1, 5                  # li $rd, imm : $s1 = 5, số chuỗi cần thử
main_loop:                     # label đầu vòng lặp
    beqz $s1, main_exit        # beqz $rs, label : nếu $s1 = 0 thì nhảy tới main_exit
    lw $s2, 0($s0)             # lw $rt, off($rs) : $s2 = địa chỉ chuỗi hiện tại
    move $a0, $s2              # move $rd, $rs : $a0 = địa chỉ chuỗi (tham số)
    jal reverse_words          # jal label : gọi reverse_words, $ra = địa chỉ lệnh kế
    la $a0, bar                # la $rd, label : $a0 = địa chỉ chuỗi "|"
    li $v0, 4                  # li $rd, imm : $v0 = 4, mã in chuỗi
    syscall                    # syscall : in "|"
    move $a0, $s2              # move $rd, $rs : $a0 = địa chỉ chuỗi đã đảo
    li $v0, 4                  # li $rd, imm : $v0 = 4
    syscall                    # syscall : in chuỗi đã đảo
    la $a0, bar                # la $rd, label : $a0 = "|"
    li $v0, 4                  # li $rd, imm : $v0 = 4
    syscall                    # syscall : in "|"
    la $a0, nl                 # la $rd, label : $a0 = "\n"
    li $v0, 4                  # li $rd, imm : $v0 = 4
    syscall                    # syscall : xuống dòng
    addi $s0, $s0, 4           # addi $rt, $rs, imm : sang địa chỉ chuỗi kế (mỗi phần tử 4 byte)
    addi $s1, $s1, -1          # addi $rt, $rs, imm : giảm số chuỗi còn lại
    j main_loop                # j label : quay lại đầu vòng lặp
main_exit:                     # label thoát
    li $v0, 10                 # li $rd, imm : $v0 = 10, mã thoát
    syscall                    # syscall : kết thúc chương trình

# strlen: $a0 = địa chỉ chuỗi, trả $v0 = độ dài (thủ tục lá)
strlen:                        # strlen: : label thủ tục
    move $v0, $zero            # move $rd, $rs : $v0 = 0, bộ đếm
sl_loop:                       # label vòng lặp
    add $t0, $a0, $v0          # add $rd, $rs, $rt : $t0 = địa chỉ ký tự thứ $v0
    lb $t1, 0($t0)             # lb $rt, off($rs) : $t1 = 1 byte (ký tự) tại $t0
    beq $t1, $zero, sl_done    # beq $rs, $rt, label : gặp byte 0 thì xong
    addi $v0, $v0, 1           # addi $rt, $rs, imm : tăng bộ đếm
    j sl_loop                  # j label : lặp lại
sl_done:                       # label kết thúc
    jr $ra                     # jr $rs : về chỗ gọi

# rev_range: đảo tại chỗ [$a0, $a1], gồm cả 2 đầu (thủ tục lá)
rev_range:                     # rev_range: : label thủ tục
rr_loop:                       # label vòng lặp
    bgeu $a0, $a1, rr_done     # bgeu $rs, $rt, label : $a0 >= $a1 (không dấu) thì xong
    lb $t0, 0($a0)             # lb $rt, off($rs) : $t0 = ký tự đầu
    lb $t1, 0($a1)             # lb $rt, off($rs) : $t1 = ký tự cuối
    sb $t1, 0($a0)             # sb $rt, off($rs) : ghi ký tự cuối vào vị trí đầu
    sb $t0, 0($a1)             # sb $rt, off($rs) : ghi ký tự đầu vào vị trí cuối
    addi $a0, $a0, 1           # addi $rt, $rs, imm : đầu tiến 1
    addi $a1, $a1, -1          # addi $rt, $rs, imm : cuối lùi 1
    j rr_loop                  # j label : lặp lại
rr_done:                       # label kết thúc
    jr $ra                     # jr $rs : về chỗ gọi

# reverse_words: $a0 = địa chỉ chuỗi (thủ tục không lá)
reverse_words:                 # reverse_words: : label thủ tục
    addi $sp, $sp, -16         # addi $rt, $rs, imm : xin 16 byte trong stack (mở đầu)
    sw $ra, 12($sp)            # sw $rt, off($rs) : cất $ra vào ($sp + 12)
    sw $s0, 8($sp)             # sw $rt, off($rs) : cất $s0 của người gọi
    sw $s1, 4($sp)             # sw $rt, off($rs) : cất $s1 của người gọi
    sw $s2, 0($sp)             # sw $rt, off($rs) : cất $s2 của người gọi
    move $s0, $a0              # move $rd, $rs : $s0 = địa chỉ đầu chuỗi
    jal strlen                 # jal label : $v0 = độ dài chuỗi ($a0 vẫn là địa chỉ đầu)
    add $s2, $s0, $v0          # add $rd, $rs, $rt : $s2 = địa chỉ byte 0 cuối chuỗi
    move $a0, $s0              # move $rd, $rs : $a0 = ký tự đầu
    addi $a1, $s2, -1          # addi $rt, $rs, imm : $a1 = ký tự cuối
    jal rev_range              # jal label : đảo toàn bộ chuỗi (lần 1)
    move $s1, $s0              # move $rd, $rs : $s1 = đầu từ đang xét, bắt đầu từ đầu chuỗi
rw_loop:                       # label vòng lặp từng từ
    bgeu $s1, $s2, rw_done     # bgeu $rs, $rt, label : đã qua hết chuỗi thì xong
    move $t0, $s1              # move $rd, $rs : $t0 = con trỏ dò tìm cuối từ
rw_find:                       # label dò tìm cuối từ
    bgeu $t0, $s2, rw_found    # bgeu $rs, $rt, label : tới byte 0 thì dừng
    lb $t1, 0($t0)             # lb $rt, off($rs) : $t1 = ký tự tại $t0
    li $t2, 32                 # li $rd, imm : $t2 = 32, mã ASCII của dấu cách
    beq $t1, $t2, rw_found     # beq $rs, $rt, label : gặp dấu cách thì dừng
    addi $t0, $t0, 1           # addi $rt, $rs, imm : sang ký tự kế
    j rw_find                  # j label : dò tiếp
rw_found:                      # $t0 = dấu cách hoặc byte 0, ngay sau từ
    move $a0, $s1              # move $rd, $rs : $a0 = đầu từ
    addi $a1, $t0, -1          # addi $rt, $rs, imm : $a1 = cuối từ
    addi $s1, $t0, 1           # addi $rt, $rs, imm : $s1 = đầu từ kế (bỏ qua dấu cách), lưu trước khi jal
    jal rev_range              # jal label : đảo từ này (lần 2)
    j rw_loop                  # j label : sang từ kế
rw_done:                       # label kết thúc (phần kết thúc)
    lw $s2, 0($sp)            # lw $rt, off($rs) : nạp lại $s2 đúng offset
    lw $s1, 4($sp)            # lw $rt, off($rs) : nạp lại $s1
    lw $s0, 8($sp)            # lw $rt, off($rs) : nạp lại $s0
    lw $ra, 12($sp)           # lw $rt, off($rs) : nạp lại $ra
    addi $sp, $sp, 16          # addi $rt, $rs, imm : trả lại 16 byte
    jr $ra                     # jr $rs : về main
