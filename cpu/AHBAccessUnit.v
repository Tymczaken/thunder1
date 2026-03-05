module AHBAccessUnit
	#(parameter DATA_WIDTH=32,
	parameter ADDR_WIDTH=32)(
	//CPU connection
	input	[1:0]				size,
	input	[ADDR_WIDTH-1:0]	address,
	input	[31:0]				rs2,
	input						WriteBus,
	output						BusReady,
	output	[31:0]				rd,
	output						clk,
	output						reset,

	//BUS connection
	
	input	HRESETn,
	input	HCLK,
	output	reg	[ADDR_WIDTH-1:0]	HADDR,
	output	reg	[2:0]				HSIZE,
	output	reg	[1:0]				HTRANS,
	output	reg	[DATA_WIDTH-1:0]	HWDATA,
	output	reg						HWRITE,
	input		[DATA_WIDTH-1:0]	HRDATA,
	input							HREADY,
	input							HRESP
);
	assign reset	= ~HRESETn;
	assign clk		= HCLK;
	reg busy;
	reg [1:0] status;
	always @(posedge clk) begin
		HADDR = address;
		HSIZE = {1'b0,size};

		
	end
endmodule
