module AddressGenerationUnit (
	input clk,
	input reset,
	input	[2:0]	funct3,
	input	[31:0]	immiediate,
	input	[31:0]	rs1,
	input	[31:0]	rs2,
	input	[2:0]	AGUS,
	input			regAddr,
	output	[31:0]	Address_o,
	output	reg [31:0]	rd
);
	wire	[1:0]	len=2'b10;
	wire	PC_Inc = AGUS==1;
	wire	jal_sig = AGUS==2;
	wire	jalr_sig = AGUS==3;
	wire	branch_sig = AGUS==4;
	wire	[2:0]	branch = funct3;//funct3
	reg		[31:0]	PC; //ProgramCounter
	wire	[7:0]	branch_stat;
	assign branch_stat[0]	=	rs1==rs2;
	assign branch_stat[1]	=	(rs1!=rs2);
	assign branch_stat[3:2]=	0;
	assign branch_stat[4]	=	($signed(rs1)<$signed(rs2));
	assign branch_stat[5]	=	($signed(rs1)>=$signed(rs2));
	assign branch_stat[6]	=	(rs1<rs2);
	assign branch_stat[7]	=	(rs1>=rs2);

	assign Address_o = regAddr ? rs1+immiediate : PC;
	wire	[31:0]	rs1Imm=rs1+immiediate;
	always @(negedge clk) begin
		if(branch_sig)
			if(branch_stat[branch])begin
				PC=PC+immiediate;
			end
		else if(jal_sig)
			PC=PC+immiediate;
		else if(jalr_sig)
			PC={rs1Imm[31:1],1'b0};
		else if(PC_Inc)
			PC=PC+2*len;
	end
		
	always @(posedge clk) begin
		if(reset)
			PC=0;
		if(jal_sig)
			rd=PC+2*len;
		else if(jalr_sig)
			rd=PC+2*len;
		else
			rd=PC+immiediate;
	end



endmodule
