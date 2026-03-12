module AHBAccessUnit
	#(parameter DATA_WIDTH=32,
	parameter ADDR_WIDTH=32)(
	//CPU connection
	output						clk,
	output						reset,
	
	input	[1:0]				size,
	input	[ADDR_WIDTH-1:0]	address,
	input	[31:0]				rs2,
	input						read,
	input						write,
	input						IFetch,
	output	reg					Ready,
	output	reg [31:0]			data_read,
	output	reg [31:0]			INSTRUCTION,
	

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
	reg [1:0] status;
	always @(posedge clk) begin
		if (Ready)
			Ready <=0;
		case (status)
			2'b00:begin//free
				if(read) begin
					status<=2'b01;
					HADDR <= address;
					HSIZE <= {1'b0,size};
					HTRANS <= 2'b10;
				end
				else if(write) begin
					status<=2'b10;
					HADDR <= address;
					HSIZE = {1'b0,size};
					HTRANS <= 2'b10;
					HWRITE <= 1;
					HWDATA <= rs2;
				end
				else if(IFetch) begin
					status<=2'b10;
					HADDR <= address;
					HSIZE = 3'b10;
					HTRANS <= 2'b10;
				end
			end
			2'b01://read
				if(HREADY) begin
					status<=2'b00;
					HADDR <= address;
					HSIZE <= {1'b0,size};
					HTRANS <= 2'b00;
					data_read	<= HRDATA;
					Ready	<=1;
				end
			2'b10://write
				if(HREADY) begin
					status<=2'b00;
					HADDR <= address;
					HSIZE = {1'b0,size};
					HTRANS <= 2'b00;
					HWRITE <= 0;
					HWDATA <= 0;
					Ready	<=1;
				end
			2'b11://IF
				if(HREADY) begin
					status<=2'b00;
					HADDR <= address;
					HSIZE <= 3'b010;
					HTRANS <= 2'b10;
					INSTRUCTION	<= HRDATA;
					Ready	<=1;
				end
			default:
				status<=0;
		endcase
		
	end
endmodule
