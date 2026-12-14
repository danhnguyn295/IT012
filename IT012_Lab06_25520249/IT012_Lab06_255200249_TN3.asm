# Ho ten: Nguyen Cong Danh - MSSV: 25520249 - Muc dich: Lap bao cao AQI cuoi ngay bang thu tuc long nhau (du lieu rieng D = 2, aqi[10] = 195)
# Ke hoach dung thanh ghi trong main:
# $s0, $s1: gia tri kiem tra (111, 222) phai duoc bao toan sau loi goi day_report
# $s2: so gio tu muc Kem tro len tra ve tu day_report
# $s3, $s4: chi so AQI cao nhat va gio tuong ung tra ve tu max_hour

.data
aqi:    .word  62,  58,  55,  52,  50,  57,  78, 112, 135, 128, 104,  92
        .word  85,  80,  83,  95, 118, 300, 168, 155, 131, 108,  88,  70
cnt:    .word  0, 0, 0, 0, 0, 0      # so gio cua muc 1..6
n1:     .asciiz "Tot"
n2:     .asciiz "Trung binh"
n3:     .asciiz "Kem"
n4:     .asciiz "Xau"
n5:     .asciiz "Rat xau"
n6:     .asciiz "Nguy hai"
colon:  .asciiz ": "
hrs:    .asciiz " gio\n"
mbad:   .asciiz "Tu muc Kem tro len: "
m1:     .asciiz "Cao nhat: "
m2:     .asciiz " luc "
        .align 2
names:  .word  n1, n2, n3, n4, n5, n6

.text
.globl main
main:
  li   $s0, 111           # hai gia tri dung de kiem tra
  li   $s1, 222
  la   $a0, aqi
  li   $a1, 24
  la   $a2, cnt
  jal  day_report
  add  $s2, $v0, $zero    # so gio tu muc Kem tro len

  la   $a0, cnt
  jal  print_counts

  li   $v0, 4
  la   $a0, mbad
  syscall
  li   $v0, 1
  add  $a0, $s2, $zero
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall

  la   $a0, aqi
  li   $a1, 24
  jal  max_hour
  add  $s3, $v0, $zero    # AQI cao nhat
  add  $s4, $v1, $zero    # gio cao nhat

  li   $v0, 4
  la   $a0, m1
  syscall
  li   $v0, 1
  add  $a0, $s3, $zero
  syscall
  li   $v0, 4
  la   $a0, m2
  syscall
  li   $v0, 1
  add  $a0, $s4, $zero
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall

  li   $v0, 10
  syscall

# Thu tuc: day_report
# Tham so: $a0 = dia chi mang aqi, $a1 = so gio n, $a2 = dia chi mang cnt
# Gia tri tra ve: $v0 = so gio co muc >= 3 (tu muc Kem tro len)
# Thanh ghi su dung: $s0, $s1, $s2, $s3, $s4, $t0, $t1, $v0, $ra
day_report:
  # >>> mo dau: cap phat khung 24 byte, cat $ra va cac $s se dung
  addi $sp, $sp, -24
  sw   $s0, 0($sp)
  sw   $s1, 4($sp)
  sw   $s2, 8($sp)
  sw   $s3, 12($sp)
  sw   $s4, 16($sp)
  sw   $ra, 20($sp)

  # >>> chep tham so sang $s; i = 0; dem = 0
  add  $s0, $a0, $zero    # $s0 = dia chi mang aqi
  add  $s1, $a1, $zero    # $s1 = so gio n
  add  $s2, $a2, $zero    # $s2 = dia chi mang cnt
  li   $s3, 0             # $s3 = i = 0
  li   $s4, 0             # $s4 = dem = 0

dr_loop:
  # >>> thoat neu i == so gio
  beq  $s3, $s1, dr_done

  # >>> $a0 = aqi[i]; goi aqi_level
  sll  $t0, $s3, 2        # $t0 = 4 * i
  add  $t0, $s0, $t0      # dia chi aqi[i]
  lw   $a0, 0($t0)        # $a0 = aqi[i]
  jal  aqi_level          # $v0 = muc (1..6)

  # >>> cnt[muc - 1] = cnt[muc - 1] + 1  (lw, addi, sw)
  addi $t0, $v0, -1       # $t0 = muc - 1
  sll  $t0, $t0, 2        # $t0 = 4 * (muc - 1)
  add  $t0, $s2, $t0      # dia chi cnt[muc - 1]
  lw   $t1, 0($t0)        # doc cnt[muc - 1]
  addi $t1, $t1, 1        # tang len 1
  sw   $t1, 0($t0)        # ghi lai cnt[muc - 1]

  # >>> neu muc >= 3 thi dem = dem + 1
  slti $t0, $v0, 3        # $t0 = 1 neu muc < 3
  bne  $t0, $zero, dr_next
  addi $s4, $s4, 1        # dem = dem + 1

dr_next:
  # >>> i = i + 1, quay lai dr_loop
  addi $s3, $s3, 1
  j    dr_loop

dr_done:
  # >>> $v0 = dem
  add  $v0, $s4, $zero

  # >>> ket thuc: khoi phuc thanh ghi, giai phong khung
  lw   $s0, 0($sp)
  lw   $s1, 4($sp)
  lw   $s2, 8($sp)
  lw   $s3, 12($sp)
  lw   $s4, 16($sp)
  lw   $ra, 20($sp)
  addi $sp, $sp, 24
  jr   $ra

# Thu tuc: aqi_level
# Tham so: $a0 = chi so AQI (0..500)
# Gia tri tra ve: $v0 = muc (1..6)
# Thanh ghi su dung: $t0, $v0
aqi_level:
  li   $v0, 1
  slti $t0, $a0, 51
  bne  $t0, $zero, aqi_done
  addi $v0, $v0, 1
  slti $t0, $a0, 101
  bne  $t0, $zero, aqi_done
  addi $v0, $v0, 1
  slti $t0, $a0, 151
  bne  $t0, $zero, aqi_done
  addi $v0, $v0, 1
  slti $t0, $a0, 201
  bne  $t0, $zero, aqi_done
  addi $v0, $v0, 1
  slti $t0, $a0, 301
  bne  $t0, $zero, aqi_done
  addi $v0, $v0, 1
aqi_done:
  jr   $ra

# Thu tuc: max_hour
# Tham so: $a0 = dia chi mang, $a1 = so phan tu (>= 1)
# Gia tri tra ve: $v0 = gia tri lon nhat, $v1 = chi so cua no
# Thanh ghi su dung: $t0, $t1, $t2, $t3, $v0, $v1
max_hour:
  lw   $v0, 0($a0)
  li   $v1, 0
  li   $t0, 1
mh_loop:
  beq  $t0, $a1, mh_done
  sll  $t1, $t0, 2
  add  $t1, $a0, $t1
  lw   $t2, 0($t1)
  slt  $t3, $v0, $t2
  beq  $t3, $zero, mh_next
  add  $v0, $t2, $zero
  add  $v1, $t0, $zero
mh_next:
  addi $t0, $t0, 1
  j    mh_loop
mh_done:
  jr   $ra

# print_counts (cho san): $a0 = dia chi mang cnt
print_counts:
  add  $t0, $a0, $zero    # con tro vao cnt
  la   $t1, names         # con tro vao bang ten muc
  li   $t2, 6             # so muc con lai
pc_loop:
  beq  $t2, $zero, pc_done
  li   $v0, 4
  lw   $a0, 0($t1)        # ten muc
  syscall
  la   $a0, colon
  syscall
  li   $v0, 1
  lw   $a0, 0($t0)        # so gio cua muc
  syscall
  li   $v0, 4
  la   $a0, hrs
  syscall
  addi $t0, $t0, 4
  addi $t1, $t1, 4
  addi $t2, $t2, -1
  j    pc_loop
pc_done:
  jr   $ra