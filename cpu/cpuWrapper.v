module thunder1_1AHB(
	//BUS CONN
	input	HRESETn,
	input	HCLK,
	output	[31:0]	HADDR,
	output	[2:0]				HSIZE,
	output	[1:0]				HTRANS,
	output	[31:0]	HWDATA,
	output						HWRITE,
	input		[31:0]	HRDATA,
	input							HREADY,
	input							HRESP
);
	wire [31:0] address;
	wire [31:0] data_in;
	wire [31:0] data_out;
	wire [31:0] data_IF;
	thunder1 tdr1(
		.clk(clk),
		.reset(reset),
		.address(address),
		.data_in(data_in),
		.data_out(data_out),
		.data_IF(data_IF),
		.read(read),
		.write(write),
		.IFetch(IFetch),
		.bus_ready(bus_ready)
	);



	AHBAccessUnit AHBAU(
		//CLOCK RESET
		.clk(clk),
		.reset(reset),
		//CPU
		.size(),
		.address(address),
		.rs2(data_out),
		.read(read),
		.write(write),
		.IFetch(IFetch),
		.Ready(bus_ready),
		.data_read(data_in),
		.INSTRUCTION(data_IF),
		//BUS CONNECTION
		.HRESETn(HRESETn),
		.HCLK(HCLK),
		.HADDR(HADDR),
		.HSIZE(HSIZE),
		.HTRANS(HTRANS),
		.HWDATA(HWDATA),
		.HWRITE(HWRITE),
		.HRDATA(HRDATA),
		.HREADY(HREADY),
		.HRESP(HRESP)
	);
endmodule
