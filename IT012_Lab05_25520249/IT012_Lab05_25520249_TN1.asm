# Ho ten: Nguyen Cong Danh	# MSSV: 25520249	# Ma nguon 2 -- thu tuc tier

.data
prompt: .asciiz "Nhap dien nang (kWh): "
msg:    .asciiz "Bac: "

.text
.globl main
main:
  li   $v0, 4
  la   $a0, prompt
  syscall

  li   $v0, 5           # doc kWh, ket qua o $v0
  syscall

  # >>> dat tham so va goi tier
  add  $a0, $v0,$zero
  jal  tier

  # >>> in "Bac: " roi in ket qua cua tier
  add  $t0, $v0,$zero
  li   $v0, 4
  la   $a0, msg
  syscall

  li   $v0, 1
  add  $a0, $t0,$zero
  syscall

  li   $v0, 10
  syscall

# tier: $a0 = dien nang (kWh), tra ve $v0 = bac gia (1..4), thanh ghi su dung:$t0
tier:
  # >>> xac dinh bac theo Bang 2
  slti $t0,$a0, 101
  bne  $t0,$zero, bac1

  slti $t0,$a0, 151
  bne  $t0,$zero, bac2

  slti $t0,$a0, 201
  bne  $t0,$zero, bac3

  li   $v0, 4
  jr   $ra
bac1:
  li   $v0, 1
  jr   $ra
bac2:
  li   $v0, 2
  jr   $ra
bac3:
  li   $v0, 3
  jr   $ra