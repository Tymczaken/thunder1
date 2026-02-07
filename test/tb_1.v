module testbench();//test działania układu dekodera instrukcji

	reg clk;
	reg reset;
	reg	SBReady;
	wire [31:0] Address;
	
	reg [31:0] mem [0:63];
	wire [31:0] data = mem[Address[7:2]];
	
	cpu cpu_1(
		.Gclk(clk),
		.Greset(reset),
		.addr(Address),
		.SBData_in(data),//addi x3,x3,1
		.SBReady(SBReady)
	);
	

	alway #5
			clk = ~clk;
	initial begin : test
		integer i;
		for (i = 0; i < 64; i = i + 1) begin
			mem[i]=0;
		end
		mem[0] <=32'h00118193;
		mem[1] <=32'h00118193;
		mem[2] <=32'h00118193;
		mem[3] <=32'h00118193;
		$monitor("Time %0t, clk %0d, address=%0d, x3=%0d, signal=%H, step=%H",
			$time,clk,cpu_1.Address_o,cpu_1.rb.q[3],cpu_1.signals, cpu_1.ID.step);	
		clk=0;
		reset=1;
		SBReady=0;
		#10
		reset=0;
		#10
		SBReady=1;
		#10
		SBReady=1;



		#160 $finish;
	
		
	end
endmodule
