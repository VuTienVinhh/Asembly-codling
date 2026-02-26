# Phan du lieu (.data)
# Khai bao may chuoi thong bao, hang so, voi may vung nho dung cho game.
.data
prompt1:    .asciiz "Player 1, please input your coordinates (row,col): " # Nhac Player 1 nhap
prompt2:    .asciiz "Player 2, please input your coordinates (row,col): " # Nhac Player 2 nhap
err_msg:    .asciiz "Invalid input or cell occupied. Try again.\n" # Bao loi neu nhap sai / o da danh
newline:    .asciiz "\n" # Xuong dong thoi
win1:       .asciiz "Player 1 wins!\n" # Thong bao P1 thang
win2:       .asciiz "Player 2 wins!\n" # Thong bao P2 thang
tie_msg:    .asciiz "Tie!\n"            # Thong bao hoa
filename:   .asciiz "result.txt"      # Ten file de luu ket qua
space_char: .byte ' '               # In dau cach cho dep
buffer:     .space 16               # Cho de luu input toa do "hang,cot"
board:      .space 225              # Ban co 15x15 (225 o)

.align 2                    # Can le cho mang dirs
dirs:       .word 1,0, 0,1, 1,1, 1,-1 # Cac huong (dx, dy) de check thang: ngang, doc, cheo xuoi, cheo nguoc

# Phan code (.text)
.text

# Khoi tao ban co roi vao vong lap game chinh.
main:
    # Khoi tao ban co, dien '.' vao het.
    la   $t0, board      # $t0 tro den dau ban co
    li   $t1, 225        # Dem 225 o
init_loop:
    beq  $t1, $zero, game_start # Het roi thi bat dau game
    li   $t2, '.'        # Ky tu o trong
    sb   $t2, 0($t0)     # Ghi '.' vao o hien tai
    addi $t0, $t0, 1     # Qua o tiep theo
    addi $t1, $t1, -1    # Giam bo dem
    j    init_loop

    # Thiet lap ban dau cho game
game_start:
    li   $s3, 0          # $s3 = so luot da choi, bat dau = 0
    li   $s2, 1          # $s2 = nguoi choi hien tai, 1 = P1, 2 = P2

# Vong lap game chinh (game_loop)
# Moi luot: In ban co -> Lay input -> Check input -> Dat co -> Check thang/hoa -> Doi nguoi choi.
game_loop:
    # In ban co ra
    jal  display_board

    # Lay input toa do tu nguoi choi
read_input:
    # Hien thi loi nhac dung cho P1 hoac P2
    li   $v0, 4
    li   $t6, 1
    beq  $s2, $t6, pr1   # Neu $s2 = 1 (P1) thi nhay pr1
    la   $a0, prompt2    # Khong thi dung prompt2 (P2)
    j    pr_print
pr1:
    la   $a0, prompt1    # Dung prompt1 (P1)
pr_print:
    syscall              # In ra loi nhac da chon

    # Doc chuoi toa do nguoi dung nhap vao buffer
    li   $v0, 8
    la   $a0, buffer
    li   $a1, 16         # Buffer co 16 byte
    syscall

    # Goi ham phan tich chuoi toa do "hang,cot" thanh so
    jal  parse_coords    # Ket qua vao $s0 (hang), $s1 (cot). Neu loi $s0 = -1

    # Kiem tra xem toa do co hop le khong
    blt  $s0, $zero, invalid # Ham parse bao loi hoac hang < 0
    bgt  $s0, 14,    invalid # Hang > 14 (0-14 la hop le)
    blt  $s1, $zero, invalid # Cot < 0
    bgt  $s1, 14,    invalid # Cot > 14

    # Tinh dia chi o trong mang board tu toa do (hang, cot)
    li   $t0, 15         # Chieu rong ban co
    mul  $t1, $s0, $t0   # offset_hang = hang * 15
    add  $t2, $t1, $s1   # offset_tong = offset_hang + cot
    la   $t3, board      # Dia chi bat dau cua board
    add  $t3, $t3, $t2   # Dia chi cu the cua o = base + offset

    # Kiem tra xem o nay da co ai danh chua
    lb   $t4, 0($t3)     # Doc ky tu tai o do
    li   $t5, '.'        # Ky tu o trong
    bne  $t4, $t5, invalid # Neu khong phai la '.' thi la da bi danh roi -> bao loi

    # Dat co vao o da chon
    li   $t6, 'X'        # Quan X
    li   $t7, 'O'        # Quan O
    li   $t8, 1
    beq  $s2, $t8, place_X # Neu la P1 ($s2=1) thi dat X
    sb   $t7, 0($t3)     # Nguoc lai (P2) dat O
    j    placed
place_X:
    sb   $t6, 0($t3)     # P1 dat X
placed:
    # Da dat co xong

    # Kiem tra xem game ket thuc chua
    # Co ai thang khong?
    jal  check_win       # Ham nay tra ve $v0=1 neu thang, $v0=0 neu chua
    li   $t8, 1
    beq  $v0, $t8, player_wins # Neu $v0=1 thi nhay den luc thang

    # Neu chua thang, check xem co hoa khong (het o)
    addi $s3, $s3, 1     # Tang tong so luot da choi
    li   $t9, 225        # Ban co co 225 o
    beq  $s3, $t9, tie   # Neu da choi het 225 luot -> hoa

    # Neu chua thang, chua hoa -> doi luot choi
    li   $t6, 1
    beq  $s2, $t6, to_player2 # Neu dang la P1 thi doi sang P2
    li   $s2, 1          # Neu dang la P2 thi doi ve P1
    j    game_loop       # Quay lai dau vong lap cho luot moi

to_player2:
    li   $s2, 2          # Doi nguoi choi hien tai thanh P2
    j    game_loop       # Quay lai dau vong lap

# Xu ly input khong hop le (invalid)
# In ra thong bao loi roi yeu cau nhap lai.
invalid:
    li   $v0, 4
    la   $a0, err_msg
    syscall
    j    read_input      # Bat nhap lai tu dau

# Xu ly khi co nguoi thang (player_wins)
# In ban co lan cuoi, bao ai thang, luu file roi thoat.
player_wins:
    jal  display_board   # In ban co lan cuoi
    li   $v0, 4
    li   $t6, 1
    beq  $s2, $t6, pw1_msg # Check xem P1 ($s2=1) hay P2 ($s2=2) thang
    la   $a0, win2       # Chuan bi in "P2 thang"
    j    show_msg
pw1_msg:
    la   $a0, win1       # Chuan bi in "P1 thang"
show_msg:
    syscall              # In thong bao thang
    jal  write_result    # Goi ham ghi ket qua ra file
    j    exit_prog       # Thoat game

# Xu ly khi hoa (tie)
# In ban co lan cuoi, bao hoa, luu file roi thoat.
tie:
    li   $s2, 3          # Dat $s2=3 de ham write_result biet la hoa
    jal  display_board   # In ban co lan cuoi
    li   $v0, 4
    la   $a0, tie_msg
    syscall              # In thong bao "Hoa!"
    jal  write_result    # Goi ham ghi ket qua ra file
    j    exit_prog       # Thoat game

# Ket thuc chuong trinh (exit_prog)
# Chi don gian la goi syscall de thoat.
exit_prog:
    li   $v0, 10         # syscall exit
    syscall

# Ham display_board: In ban co ra console
# Lap qua tung o, in ky tu ra kem theo dau cach, het hang thi xuong dong.
display_board:
    la   $t0, board      # Con tro den o dau tien
    li   $t1, 15         # Dem so hang (15 hang)
disp_row:                # Bat dau xu ly 1 hang
    beq  $t1, $zero, disp_end # Het 15 hang thi xong
    li   $t2, 15         # Dem so cot trong hang (15 cot)
disp_col:                # Bat dau xu ly 1 cot
    beq  $t2, $zero, next_row # Het 15 cot thi sang hang moi
    lb   $a0, 0($t0)     # Lay ky tu trong o
    li   $v0, 11         # syscall in ky tu
    syscall
    li   $a0, ' '        # In them dau cach
    li   $v0, 11
    syscall
    addi $t0, $t0, 1     # Chuyen con tro den o tiep theo trong bo nho
    addi $t2, $t2, -1    # Giam bo dem cot
    j    disp_col        # Lap lai voi cot tiep theo
next_row:                # Xu ly khi het 1 hang
    li   $v0, 4          # syscall in chuoi
    la   $a0, newline    # Chuoi can in la ky tu xuong dong
    syscall
    addi $t1, $t1, -1    # Giam bo dem hang
    j    disp_row        # Lap lai voi hang tiep theo
disp_end:
    jr   $ra             # Quay ve cho da goi ham nay

# Ham parse_coords: Phan tich chuoi "hang,cot" thanh so nguyen
# Doc tu bien buffer, ket qua vao $s0 (hang), $s1 (cot).
# Neu chuoi loi (khong phai so, nhieu dau phay...) thi dat $s0 = -1.
parse_coords:
    la   $t0, buffer     # $t0 tro vao chuoi input
    li   $s0, 0          # Khoi tao hang = 0
    li   $s1, 0          # Khoi tao cot = 0
    li   $t2, 0          # $t2 = trang thai: 0=dang doc hang, 1=dang doc cot
    li   $t7, 0          # $t7 = co bao loi: 0=chua loi, 1=co loi

pc0:                     # Vong lap xu ly tung ky tu
    lb   $t3, 0($t0)     # Lay ky tu hien tai
    beq  $t3, $zero, pc_done # Neu la null terminator -> het chuoi
    beq  $t3, 10,    pc_done # Neu la newline (ASCII 10) -> het chuoi

    # Kiem tra xem co phai dau phay khong
    li   $t8, ','
    beq  $t3, $t8,  pc_col

    # Kiem tra xem co phai la chu so ('0' den '9') khong
    li   $t4, '0'
    li   $t5, '9'
    blt  $t3, $t4, pc_mark_invalid # Nho hon '0' -> loi
    bgt  $t3, $t5, pc_mark_invalid # Lon hon '9' -> loi

    # Neu la chu so va chua co loi truoc do, thi cong vao bien hang/cot
    bne  $t7, $zero, pc_skip # Neu co loi roi thi bo qua, khong tinh toan nua

    # Chuyen ky tu chu so thanh gia tri so
    sub  $t6, $t3, $t4   # VD: '5' - '0' = 5
    # Cong vao hang hay cot?
    beq  $t2, 1, pc_addc # Neu $t2=1 (dang doc cot) thi nhay den pc_addc
    # Cong vao hang ($s0)
    mul  $s0, $s0, 10    # Nhan hang hien tai voi 10 (dich trai 1 chu so)
    add  $s0, $s0, $t6   # Cong so moi vao
    j    pc_skip
pc_addc:
    # Cong vao cot ($s1)
    mul  $s1, $s1, 10    # Nhan cot hien tai voi 10
    add  $s1, $s1, $t6   # Cong so moi vao

pc_skip:                 # Di toi ky tu tiep theo
    addi $t0, $t0, 1
    j    pc0

pc_mark_invalid:         # Neu gap ky tu khong hop le
    li   $t7, 1          # Bat co loi len
    j pc_skip            # Van di tiep de het chuoi

pc_col:                  # Xu ly khi gap dau phay ','
    bne  $t7, $zero, pc_col_invalid # Neu da co loi roi thi dau phay nay cung la loi
    bne  $t2, $zero, pc_col_invalid # Neu da o trang thai doc cot ($t2=1) ma gap them ',' -> loi (chi chap nhan 1 dau phay)
    # Day la dau phay hop le dau tien
    li   $t2, 1          # Chuyen sang trang thai doc cot
    addi $t0, $t0, 1     # Bo qua dau phay, doc ky tu tiep theo
    j    pc0

pc_col_invalid:          # Xu ly khi gap dau phay khong hop le
    li   $t7, 1          # Bat co loi
    addi $t0, $t0, 1     # Bo qua dau phay loi nay
    j    pc0             # Tiep tuc doc het chuoi

pc_done:                 # Xu ly khi het chuoi input
    beq  $t7, $zero, pc_return_valid # Neu co loi ($t7=0) thi tra ve binh thuong
    li   $s0, -1         # Neu co loi ($t7=1) thi dat $s0 = -1 de bao loi

pc_return_valid:         # Tra ve cho ham goi
    jr   $ra

# Ham check_win: Kiem tra thang
# Check xem tai ($s0, $s1) co du 5 quan lien tiep cua nguoi choi $s2 khong.
# Quet theo 4 huong (ngang, doc, 2 cheo). Tra ve $v0=1 neu thang, 0 neu chua.
check_win:
    # Check xem da du luot de thang chua (it nhat 5 quan cua nguoi thang)
    # Tong so luot ($s3) phai >= 5 moi co the thang duoc? Thuc ra phai >= 9?
    # Thoi, check >= 5 cho don gian, vi 1 nguoi phai danh it nhat 5 quan moi thang.
    move $t0, $s3       # $s3 la tong so luot
    li   $t1, 4          # So sanh voi 4
    blt  $t0, $t1, no_win # Neu tong luot < 5 thi chac chan chua ai thang

    # Xac dinh ky tu quan co cua nguoi choi hien tai ('X' hay 'O')
    li   $s4, 'X'        # Gia su la 'X' (P1)
    li   $t8, 1
    beq  $s2, $t8, keep_X # Neu $s2=1 thi dung la 'X'
    li   $s4, 'O'        # Neu khong ($s2=2) thi la 'O'
keep_X:
    # $s4 bay gio la ky tu quan co can check ('X' hoac 'O')

    # Lap qua 4 huong trong mang 'dirs'
    la   $t9, dirs       # $t9 tro den mang huong
    li   $t4, 4          # Dem 4 huong
dir_loop:
    beq  $t4, $zero, no_win # Check het 4 huong roi ma chua thang thi la chua thang

    # Lay huong hien tai (dx, dy)
    lw   $t0, 0($t9)     # $t0 = dx
    lw   $t1, 4($t9)     # $t1 = dy
    li   $t5, 1          # $t5 = dem so quan lien tiep, bat dau = 1 (tinh ca quan vua dat)
    move $t2, $s0      # $t2 = hang hien tai de check
    move $t3, $s1      # $t3 = cot hien tai de check

    # Dem tien theo huong (dx, dy)
forward:
    add  $t2, $t2, $t0   # Tinh toa do (hang, cot) ke tiep theo huong dx, dy
    add  $t3, $t3, $t1
    # Check xem co ra khoi ban co khong
    blt  $t2, $zero, backward # hang < 0
    bgt  $t2, 14,    backward # hang > 14
    blt  $t3, $zero, backward # cot < 0
    bgt  $t3, 14,    backward # cot > 14
    # Neu van trong ban co, tinh dia chi o do
    mul  $t6, $t2, 15    # offset_hang
    add  $t6, $t6, $t3   # offset_tong
    la   $t7, board      # base address
    add  $t7, $t7, $t6   # dia chi o can check
    # Lay ky tu tai o do
    lb   $t6, 0($t7)
    # So sanh voi ky tu quan co cua minh ($s4)
    bne  $t6, $s4, backward # Neu khac -> het day lien tiep theo huong nay -> dung lai, chuyen sang dem lui
    # Neu giong -> tang bo dem len
    addi $t5, $t5, 1
    # Kiem tra luon xem du 5 chua, du thi thang luon khoi dem nguoc
    # li $t7, 5
    # bge $t5, $t7, win # Optimization: neu du 5 roi thi thang luon
    j    forward         # Tiep tuc dem tien

    # Dem lui theo huong nguoc lai (-dx, -dy)
backward:
    move $t2, $s0      # Reset toa do ve o ban dau ($s0, $s1)
    move $t3, $s1
    lw   $t0, 0($t9)     # Lay lai dx, dy cua huong hien tai
    lw   $t1, 4($t9)
    neg  $t0, $t0      # Dao nguoc huong: dx = -dx
    neg  $t1, $t1      # dy = -dy
back_loop:
    add  $t2, $t2, $t0   # Tinh toa do ke tiep theo huong nguoc lai
    add  $t3, $t3, $t1
    # Check xem co ra khoi ban co khong
    blt  $t2, $zero, done_count # hang < 0
    bgt  $t2, 14,    done_count # hang > 14
    blt  $t3, $zero, done_count # cot < 0
    bgt  $t3, 14,    done_count # cot > 14
    # Tinh dia chi o
    mul  $t6, $t2, 15
    add  $t6, $t6, $t3
    la   $t7, board
    add  $t7, $t7, $t6
    # Lay ky tu tai o
    lb   $t6, 0($t7)
    # So sanh voi ky tu quan co cua minh ($s4)
    bne  $t6, $s4, done_count # Neu khac -> het day lien tiep -> dung dem lui
    # Neu giong -> tang bo dem ($t5)
    addi $t5, $t5, 1
    # Kiem tra luon xem du 5 chua
    # li $t7, 5
    # bge $t5, $t7, win # Optimization
    j    back_loop       # Tiep tuc dem lui

    # Da dem xong ca 2 chieu (tien va lui) cho huong hien tai
done_count:
    # Kiem tra xem tong so quan lien tiep ($t5) co >= 5 khong
    li   $t6, 5
    bge  $t5, $t6, win   # Neu >= 5 -> Thang roi!

    # Neu chua du 5, thi chuyen sang check huong tiep theo
    addi $t9, $t9, 8     # Di chuyen con tro den cap (dx, dy) tiep theo trong mang dirs (moi cap la 2 words = 8 bytes)
    addi $t4, $t4, -1    # Giam bo dem huong
    j    dir_loop        # Lap lai voi huong moi

no_win:                  # Neu check het ca 4 huong ma $t5 chua bao gio >= 5
    li   $v0, 0          # Tra ve 0 (chua thang)
    jr   $ra
win:                     # Neu co luc nao do $t5 >= 5
    li   $v0, 1          # Tra ve 1 (da thang)
    jr   $ra

# Ham write_result: Ghi ket qua game ra file "result.txt"
# Ghi toan bo ban co luc ket thuc, kem theo thong bao ai thang hoac hoa.
write_result:
    # Luu may thanh ghi $s va $ra vao stack truoc khi dung syscall
    addi $sp, $sp, -24 # Mo stack
    sw   $ra, 20($sp)  # Luu dia chi tra ve
    sw   $s0, 16($sp)  # Luu cac thanh ghi $s dang dung
    sw   $s1, 12($sp)
    sw   $s2, 8($sp)   # Luu $s2 (ket qua: 1=P1 win, 2=P2 win, 3=Tie)
    sw   $s3, 4($sp)
    sw   $s4, 0($sp)

    # Mo file "result.txt" de ghi
    li   $v0, 13         # syscall open file
    la   $a0, filename   # Ten file
    li   $a1, 1          # Flag = 1: WriteOnly (neu file co san thi xoa noi dung cu - O_TRUNC, neu chua co thi tao moi - O_CREAT)
    li   $a2, 0          # Mode (khong can thiet lam khi flag co O_CREAT tren MARS/SPIM)
    syscall
    bltz $v0, write_fail # Neu $v0 < 0 la loi mo file -> bo qua ghi
    move $s5, $v0      # Luu file descriptor vao $s5 (so nguyen > 0 neu thanh cong)

    # Ghi trang thai ban co vao file
    # Logic giong ham display_board nhung dung syscall 15 (write file) thay vi 11/4 (print)
    la   $t0, board      # Con tro den ban co
    li   $t1, 15         # Dem hang
write_file_row_loop:
    beq  $t1, $zero, write_board_done # Het hang
    li   $t2, 15         # Dem cot
write_file_col_loop:
    beq  $t2, $zero, write_file_next_row # Het cot
    # Ghi ky tu cua o
    li   $v0, 15         # syscall write file
    move $a0, $s5      # Argument 1: file descriptor
    move $a1, $t0      # Argument 2: dia chi cua buffer can ghi (o day la dia chi cua ky tu trong board)
    li   $a2, 1        # Argument 3: so byte can ghi (1 byte)
    syscall
    # Ghi dau cach
    li   $v0, 15
    move $a0, $s5
    la   $a1, space_char # Dia chi cua ky tu cach trong .data
    li   $a2, 1
    syscall
    # Chuyen sang o tiep theo
    addi $t0, $t0, 1
    addi $t2, $t2, -1
    j    write_file_col_loop
write_file_next_row:
    # Ghi ky tu xuong dong
    li   $v0, 15
    move $a0, $s5
    la   $a1, newline    # Dia chi cua ky tu newline trong .data
    li   $a2, 1
    syscall
    # Chuyen sang hang tiep theo
    addi $t1, $t1, -1
    j    write_file_row_loop

write_board_done: # Ghi xong ban co
    # Ghi them thong bao ket qua (P1 thang/ P2 thang/ Hoa)
    lw   $s2, 8($sp)     # Lay lai gia tri ket qua $s2 tu stack
    # Chuan bi $a1 (dia chi chuoi thong bao) va $a2 (do dai chuoi)
    li   $t6, 1
    beq  $s2, $t6, write_msg_p1 # Neu $s2 = 1
    li   $t6, 2
    beq  $s2, $t6, write_msg_p2 # Neu $s2 = 2
    # Neu khong phai 1 hoac 2 thi la 3 (hoa)
    la   $a1, tie_msg    # Dia chi chuoi "Tie!\n"
    li   $a2, 5          # Do dai = 5 bytes
    j    do_write_final_msg
write_msg_p1:
    la   $a1, win1       # Dia chi chuoi "Player 1 wins!\n"
    li   $a2, 15         # Do dai = 15 bytes
    j    do_write_final_msg
write_msg_p2:
    la   $a1, win2       # Dia chi chuoi "Player 2 wins!\n"
    li   $a2, 15         # Do dai = 15 bytes
do_write_final_msg:
    # Thuc hien ghi thong bao vao file
    li   $v0, 15         # syscall write file
    move $a0, $s5      # File descriptor
                       # $a1, $a2 da duoc set o tren
    syscall

    # Dong file lai
    li   $v0, 16         # syscall close file
    move $a0, $s5      # File descriptor can dong
    syscall

    # Ket thuc ham (hoac nhay den day neu mo file bi loi)
write_fail:
    # Khoi phuc lai cac thanh ghi da luu trong stack
    lw   $s4, 0($sp)
    lw   $s3, 4($sp)
    lw   $s2, 8($sp)
    lw   $s1, 12($sp)
    lw   $s0, 16($sp)
    lw   $ra, 20($sp)    # Quan trong: khoi phuc dia chi tra ve
    addi $sp, $sp, 24  # Tra lai khong gian stack da muon
    jr   $ra             # Quay ve ham da goi write_result