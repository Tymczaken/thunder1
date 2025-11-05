

all:
	make test1

test1:
	iverilog src/*.v test/tb_1.v
	./a.out
