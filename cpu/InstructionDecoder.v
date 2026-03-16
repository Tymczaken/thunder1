module InstructionDecoder(
	input	clk,
	input	reset,
	input	[31:0] inst,
	input	bus_ready,
	output	reg [19:0]	signals,
	output	[2:0]	agus,
	output			ra,
	output			useImm,
	output	[2:0]	WriteSelect,
	output			WriteReg,
	output			WriteBus,
	output			SysIns,
	output	[31:0]	immiediate,
	output	[2:0]	funct3,
	output	[6:0]	funct7,
	output	[11:0]	funct12,
	output			alu_arg1,
	output			alu_arg2,
	output	[2:0]	bus_size,
	output	[4:0]	rd,
	output	[4:0]	rs1,
	output	[4:0]	rs2,
	output			IIEx
);
	reg	[31:0]	instruction;
	//signal divide
	assign agus					= signals[2:0];	//AddressGenSelect
	assign ra					= signals[3];	//RegisterAddress
	wire [2:0]	immiediate_type	= signals[6:4];
	assign useImm				= signals[7];
	assign WriteSelect			= signals[10:8];
	assign WriteReg				= signals[11];
	assign WriteBus				= signals[12];
	wire IBusReady				= signals[13];	//IgnoreBusReady
	wire IEnd					= signals[14];	//InstructionEnd
	assign IIEx					= signals[15];	//Illegal Instruction Exception
	assign SysIns				= signals[16];	//System instruction
	

	//Immiediate_Decode
	wire sign=instruction[31];
	wire [5:0] inst3025=instruction[30:25];
	wire [7:0] inst1912=instruction[19:12];
	wire [31:0] Iimm={{21{sign}},inst3025,rs2};
	wire [31:0] Simm={{21{sign}},inst3025,rd};
	wire [31:0] Bimm={{20{sign}},rd[0],inst3025,rd[4:1],1'b0};
	wire [31:0]	Uimm={instruction[31:12],12'b0};
	wire [31:0] Jimm={{12{sign}},inst1912,rs2[0],inst3025,rs2[4:1],1'b0};

	assign immiediate = immiediate_type[2] ? (
	immiediate_type[1]? ( 
	immiediate_type[0]? (0 ) : (0) //7 6
	):( 
	immiediate_type[0]? (Jimm) : (Uimm) //5 4
	)
	):(
	immiediate_type[1]? ( 
	immiediate_type[0]? (Bimm) : (Simm) //3 2
	):( 
	immiediate_type[0]? Iimm : {32'b0} //1I 0
	)	
	);
	
	//Instruction Segmentation 32b
	wire	[6:0]	opcode = instruction[6:0];
	assign rd = 	instruction[11:7];
	assign funct3 = instruction[14:12];
	assign rs1= 	instruction[19:15];
	assign rs2= 	instruction[24:20];
	assign funct7 = instruction[31:25];
	assign funct12=	instruction[31:20];
	//ALU ARGUMENT
	assign alu_arg2 = funct7[5];
	assign alu_arg1 = funct7[5] & (~signals[7]);

	//Instruction Decode
	wire	[19:0]	Microcode	[0:511];
	`include "build/uCode.vi"
	reg [1:0]	step;
	wire[8:0]	Microaddress={opcode,step};
	always @(posedge clk) begin
		if(reset)
			step=4;	
		else begin
			case(step)
				2'h0 : signals <= 0;
				2'h1 : signals <= Microcode[Microaddress];
				2'h2 : signals <= Microcode[Microaddress];
				2'h3 : signals <= Microcode[Microaddress];
			endcase

		end
		if(IBusReady || bus_ready) begin
			if(step==0 && bus_ready)
				instruction =inst;
			if(IEnd && step>0)
				step=0;
			else
				step<=step+1;
			
		end
	end





endmodule


/*
ID Signal Decode:[13:0]
IR - Ignore READY [13]
RR - register register [12]
BS - BUS SIZE[11:10] 
WR - WRITE REG [9]
UI - Use Immiediate [8]
WS - WriteSelect[7:6]
IT - immiediate TYPE[5:3]
RA - register address [2]
AGUS - AGU signal [1:0]	0=PC INC	1=JAL	2=JALR	3=BRANCH
*/




