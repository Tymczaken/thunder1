`define RESETVECTOR 32'b0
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
	output	reg [31:0]	rd,
	output	reg		IAMEx
);
	wire	IAlignB = 4;
	wire	[1:0]	len=2'b10;
	wire	PC_Inc = AGUS==1;
	wire	jal_sig = AGUS==2;
	wire	jalr_sig = AGUS==3;
	wire	branch_sig = AGUS==4;
	wire	[2:0]	branch = funct3;//funct3
	reg		[31:0]	ProgCount; //ProgramCounter
	wire	[7:0]	branch_stat;
	assign branch_stat[0]	=	rs1==rs2;
	assign branch_stat[1]	=	(rs1!=rs2);
	assign branch_stat[3:2]=	0;
	assign branch_stat[4]	=	($signed(rs1)<$signed(rs2));
	assign branch_stat[5]	=	($signed(rs1)>=$signed(rs2));
	assign branch_stat[6]	=	(rs1<rs2);
	assign branch_stat[7]	=	(rs1>=rs2);

	assign Address_o = regAddr ? rs1+immiediate : ProgCount;
	wire	[31:0]	rs1Imm=rs1+immiediate;
	wire	[31:0]	PCImm = ProgCount+immiediate;
	always @(negedge clk) begin
		if(jal_sig || jalr_sig)
			rd<=ProgCount+4;
		else
			rd<=ProgCount+immiediate;
	end
	always @(posedge clk) begin
		if(branch_sig) begin
			if(branch_stat[branch]==1) begin
				if (IAlignB == 4 && ~(PCImm[1]))
					IAMEx <= 1;
				else
					ProgCount<=PCImm;
			end
			else
				ProgCount<=ProgCount+4;
		end
		else if(jal_sig)begin
			if (IAlignB == 4 && ~(PCImm[1]))
				IAMEx <= 1;
			else
				ProgCount<=PCImm;
		end
		else if(jalr_sig) begin
			if (IAlignB == 4 && ~(rs1Imm[1]))
				IAMEx <= 1;
			else
				ProgCount<={rs1Imm[31:1],1'b0};
		end
		else if(PC_Inc)
			ProgCount<=ProgCount+4;
		if(reset)
			ProgCount<=`RESETVECTOR;
			IAMEx<=0;
	end



endmodule
