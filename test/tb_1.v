module testbench();//test działania układu dekodera instrukcji

	reg clk;
	reg reset;
	reg	bus_ready;
	wire [31:0] Address;
	
	reg [31:0] mem [0:63];
	wire [31:0] data_in = mem[Address[7:2]];
	wire [31:0] data_out;
	wire BW;
	reg bw;
	reg [31:0] Addr;
	thunder1 cpu_1(
		.clk(clk),
		.reset(reset),
		.address_bus(Address),
		.data_in(data_in),
		.data_out(data_out),
		.data_IF(data_in),
		.bus_ready(bus_ready),
		.write(BW)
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
		mem[0] <=32'h0080006F;
		mem[1] <=32'h00000000;
		mem[2] <=32'h028000EF;
		mem[3] <=32'h00318193;
		mem[4] <=32'h0A302023;
		mem[5] <=32'h003181B3;
		mem[6] <=32'h0A302023;
		mem[7] <=32'h0A002183;
		mem[8] <=32'h000011B7;
		mem[9] <=32'h00001197;
		mem[10]<=32'hFE3040E3;
		mem[11]<=32'h0000006F;
		mem[12]<=32'h00008067;
		$monitor("Time %0t, clk %0d, address=%0h,jal=%0d x3=%0d mem[16]=%0d, signal=%H, step=%H",
			$time,clk,cpu_1.Address_o,cpu_1.AGU.branch_stat,cpu_1.rb.q[3],mem[16],cpu_1.signals, cpu_1.ID.step);	
		clk=0;
		reset=1;
		bus_ready=0;
		#10
		reset=0;
		#20
		bus_ready=1;
		#10
		bus_ready=1;
		#500
		$finish;
	end
endmodule
