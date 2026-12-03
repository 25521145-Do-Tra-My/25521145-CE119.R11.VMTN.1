        .text
main:
        # addu, cặp 1: 0x7FFFFFFF + 1 
        li    $t0, 0x7FFFFFFF
        li    $t1, 0x00000001   
        addu  $t2, $t0, $t1
        jal   in_t2             
        # ---- addu, cặp 2: 0xFFFFFFFF + 1 ----
        li    $t0, 0xFFFFFFFF   
        li    $t1, 0x00000001   
        addu  $t2, $t0, $t1     
        jal   in_t2             

        # ---- add, cặp 2 (chạy trước cặp 1 vì cặp 1  có tràn và làm dừng chương trình) ----
        add   $t2, $t0, $t1     # cú pháp: add đích, nguồn1, nguồn2 | cộng có dấu, báo ngoại lệ nếu tràn có dấu ($t0, $t1 vẫn là cặp 2)
        jal   in_t2             # in $t2

        # ---- add, cặp 1: dự kiến báo ngoại lệ và dừng ----
        li    $t0, 0x7FFFFFFF   # $t0 = A của cặp 1
        li    $t1, 0x00000001   # $t1 = B của cặp 1
       
        add   $t2, $t0, $t1     # tràn có dấu: dự kiến dừng tại đây
        jal   in_t2             # chỉ chạy tới đây nếu không có ngoại lệ

        li    $v0, 10           # cú pháp: li đích, số | $v0 = 10: chọn syscall thoát chương trình
        syscall                 # kết thúc

in_t2:                          # thủ tục: in $t2 dạng hex rồi xuống dòng
        move  $a0, $t2          # cú pháp: move đích, nguồn | $a0 = $t2: syscall in đọc từ $a0
        li    $v0, 34           # $v0 = 34: chọn in số dạng hex
        syscall                 # in $t2
        li    $a0, 10           # $a0 = 10: mã ASCII của xuống dòng
        li    $v0, 11           # $v0 = 11: chọn in một ký tự
        syscall                 # xuống dòng
        jr    $ra               # cú pháp: jr thanh_ghi | quay về chỗ vừa gọi