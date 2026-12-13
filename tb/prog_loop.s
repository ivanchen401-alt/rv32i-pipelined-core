addi x1, x0, 4      # counter = 4
        addi x2, x0, 0      # sum = 0
loop:
        beq  x1, x0, done   # if counter == 0, exit loop
        add  x2, x2, x1     # sum += counter
        addi x1, x1, -1     # counter -= 1
        jal  x0, loop       # jump back to loop
done:
        addi x3, x2, 5      # x3 = 10 + 5 = 15