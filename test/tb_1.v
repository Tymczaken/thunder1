module testbench();//test działania układu dekodera instrukcji

	reg clk;
	reg reset;
	reg	SBReady;

	cpu cpu_1(
		.Gclk(clk),
		.Greset(reset),
		//.addr(),
		.SBData_in(32'h00118193),//addi x3,x3,1
		.SBReady(SBReady)
	);

	always #5
			clk = ~clk;
	initial begin
		$monitor("Time %0t, clk %0d, address=%0d, x3=%0d, signal=%H, step=%H",
			$time,clk,cpu_1.AGU.PC,cpu_1.rb.q[3],cpu_1.signals, cpu_1.ID.step);	
		clk=0;
		reset=1;
		SBReady=0;
		#10
		reset=0;
		#10
		SBReady=1;
		#10
		SBReady=1;



		#100 $finish;
	
		
	end
endmodule
