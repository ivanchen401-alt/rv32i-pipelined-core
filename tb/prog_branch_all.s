addi x1, x0, -5
addi x2, x0, 3
blt  x1, x2, t_blt
addi x3, x0, 99
t_blt:
addi x3, x0, 1
bge  x2, x1, t_bge
addi x4, x0, 99
t_bge:
addi x4, x0, 2
bltu x2, x1, t_bltu
addi x5, x0, 99
t_bltu:
addi x5, x0, 3
bgeu x1, x2, t_bgeu
addi x6, x0, 99
t_bgeu:
addi x6, x0, 4
bne  x1, x2, t_bne
addi x7, x0, 99
t_bne:
addi x7, x0, 5
