module AHBAccessUnit(
	//CPU connection
	input	[1:0]	size,
	input	[31:0]	address,
	input	[31:0]	rs2,
	input			WriteBus,
	output			BusReady,
	output	[31:0]	rd,
	output			clk,
	output			reset,

	//BUS connection
	
	input	HRESETn,
	input	HCLK,
	output	[31:0]	HADDR,
	output	[2:0]	HSIZE,
	output	[1:0]	HTRANS,
	output	[31:0]	HWDATA,
	output	HWRITE,
	input	[31:0]	HRDATA,
	input	HREADY,
	input	HRESP
);
	assign reset	= ~HRESETn;
	assign clk		= HCLK;
	assign HSIZE	= {1'b0,size};	
endmodule
