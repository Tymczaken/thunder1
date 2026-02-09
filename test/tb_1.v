module testbench();//test działania układu dekodera instrukcji

	reg clk;
	reg reset;
	reg	SBReady;
	wire [31:0] Address;
	
	reg [31:0] mem [0:63];
	wire [31:0] data = mem[Address[7:2]];
	wire [31:0] data_out;
	wire BW;
	reg bw;
	reg [31:0] Addr;
	cpu cpu_1(
		.Gclk(clk),
		.Greset(reset),
		.addr(Address),
		.SBData_in(data),
		.SBReady(SBReady),
		.SBData_out(data_out),
		.BusWrite(BW)
	);
	always @(posedge clk) begin
		if(bw)
			mem[Address[7:2]]<=data_out;
	end
	always @(negedge clk) begin
		bw <=BW;
		Addr<=Address;
	end

	always #5
			clk = ~clk;
	initial begin : test
		integer i;
		for (i = 0; i < 64; i = i + 1) begin
			mem[i]=0;
		end
		mem[0] <=32'h00318193;
		mem[1] <=32'h04302023;
		mem[2] <=32'h00118193;
		mem[3] <=32'h04302423;
		mem[4] <=32'h04002183;
		mem[5] <=32'h000011B7;
		mem[6] <=32'h00001197;
		$monitor("Time %0t, clk %0d, address=%0d, x3=%0d mem[16]=%0d, signal=%H, step=%H",
			$time,clk,cpu_1.Address_o,cpu_1.rb.q[3],mem[16],cpu_1.signals, cpu_1.ID.step);	
		clk=0;
		reset=1;
		SBReady=0;
		#10
		reset=0;
		#20
		SBReady=1;
		#10
		SBReady=1;



		#300 $finish;
	
		
	end
endmodule
