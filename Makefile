
.PHONY: all test1 test_riscof

uCodeEXE = build/uCode

all: uCode test1 test_riscof

uCodeCom:
	gcc uCode/uCode.c -o ${uCodeEXE}
uCode: uCodeCom
	${uCodeEXE} build/uCode.vi
test1: uCode
	iverilog cpu/*.v test/tb_1.v
	./a.out
test2: uCode
	iverilog -g2009 cpu/*.v test/tb2.sv
	./a.out
test_riscof: uCode
	iverilog -g2012 cpu/*.v test/tb.sv -o build/test_riscof
