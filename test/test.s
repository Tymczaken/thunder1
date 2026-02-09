addi x3,x3,3
SW x3,64(x0)
addi x3,x3,1
SW x3,72(x0)
LW x3,64(x0)
lui x3,0x01
auipc x3,0x1
