JAL	zero,test_routine

test_mem: .word 0
li t6,0xDEADBEEF
jalr x0,t6
.balign 4
test_routine:
	jal x1,.test_jmp
	addi x3,x3,3
	SW x3,160(x0)
	add x3,x3,x3
	SW x3,160(x0)
	LW x3,160(x0)
	lui x3,0x01
	auipc x3,0x1
	blt x0,x3,test_routine
.loop:
	jal zero,.loop
.test_jmp:
	jalr zero,x1,0
