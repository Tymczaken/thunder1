

all: uCode test1

uCodeCom:
	gcc uCode/uCode.c -o build/uCode
uCode: uCodeCom
	build/uCode src/uCode.vi
test1:
	iverilog src/*.v test/tb_1.v
	./a.out
