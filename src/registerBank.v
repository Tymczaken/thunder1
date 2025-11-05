module register(
	input			clk,
	input			reset,
	input	[31:0]	in,
	input			w,
	output reg [31:0]	out
);
	always @ (posedge clk or posedge reset) begin
		if(w)
			out = in;
		else if(reset)
			out=0;
		else
			out = out;
	end
endmodule

module registerBank(
	input clk,
	input reset,
	input w,
	input	[4:0]	rd,
	input	[4:0]	rs1,
	input	[4:0]	rs2,
	input	[31:0]	in,
	output	[31:0]	out1,
	output	[31:0]	out2
);
	//Wyjście ze wszystkich rejestrów + przypisanie na stałe wartości x0=0
	wire	[31:0]	q	[31:0];
	assign q[0]=32'b0;


	genvar i;
	generate
		for(i=1; i <32;i=i+1) begin
			register reg_i (
				.clk(~clk),
				.reset(reset),
				.w((rd==i) && w),
				.in(in),
				.out(q[i])
			);
		end
	endgenerate
	assign out1 = q[rs1];
	assign out2 = q[rs2];
endmodule
