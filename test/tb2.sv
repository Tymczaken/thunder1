module testbench();//test działania układu dekodera instrukcji
	reg clk;
	reg reset;
	reg	SBReady;
	wire [31:0] Address;
	
	reg [7:0] mem [0:65535];
	wire [31:0] data = {mem[Address[15:0]+3],mem[Address[15:0]+2],mem[Address[15:0]+1],mem[Address[15:0]]};
	wire [31:0] data_out;
	wire BW;
	reg bw;
	reg [31:0] Addr;
	thunder1 cpu(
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
		$readmemh("my.hex",mem);
		$monitor("Time %0t, clk %0d, address=%0h,jal=%0d x3=%0d mem[16]=%0d, signal=%H, step=%H",
			$time,clk,cpu.Address_o,cpu.AGU.branch_stat,cpu.rb.q[3],mem[16],cpu.signals, cpu.ID.step);	
		clk=0;
		reset=1;
		SBReady=0;
		#10
		reset=0;
		#20
		SBReady=1;
	end
	string f_name;
	always @(posedge clk) begin
		if(cpu.AGU.ProgCount == 32'hDEAD_BEEF) begin
			$value$plusargs("signature=%s",f_name);
			dump_sig(f_name);
			$finish;
		end
	end
	task dump_sig(string file_name);
		integer f;
		f = $fopen(file_name, "w");
		for(int i = {mem[3],mem[2],mem[1],mem[0]}; i<{mem[7],mem[6],mem[5],mem[4]}; i+=4) begin
			$fwrite(f, "%h\n" ,{mem[i+3],mem[i+2],mem[i+1],mem[i]});
		end
		$fclose(f);
	endtask
endmodule
