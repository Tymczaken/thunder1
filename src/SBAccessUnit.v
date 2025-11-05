module SBAccessUnit(
	//CPU connection
	input	[1:0]	size,
	input	[31:0]	address,
	input	[31:0]	rs2,
	output	[31:0]	rd,

	//BUS connection
	
	input	rst,
	input	clk,
	output	[31:0]	busADDR,
	output	[2:0]	BSIZE,
	output	[31:0]	HWDATA,
	input	[31:0]	HRDATA,
	output	HWRITE
);
endmodule
