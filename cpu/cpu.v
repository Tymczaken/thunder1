module thunder1(
`ifndef Zicsr
	output			trap_out,
`endif
	input	clk,
	input	reset,
	output	[31:0]	address_bus,
	input	[31:0]	data_in,
	output	[31:0]	data_out,
	output	[1:0]	bus_size,
	output	read,
	output	write,
	input	bus_ready,
	output	[31:0]	address_IF,
	input	[31:0]	data_IF,
	output	IFetch,
	input	IF_ready
);
//GENERAL SIGNALS
	//FROM INSTRUCTION
	wire	[2:0]	funct3;
	wire	[4:0]	rds;
	wire	[4:0]	rs1s;
	wire	[4:0]	rs2s;
	wire	[6:0]	funct7;
	wire	[11:0]	funct12;
	//Signals FROM DECODE
	wire	[19:0]	signals;
	wire	[2:0]	agus;
	wire			ra;
	wire			UseImm;
	wire	[2:0]	WriteSelect;
	wire			WriteReg;
	wire			SysIns;
	//ALU ARGS
	wire			alu_arg1;
	wire			alu_arg2;
	wire	[31:0]	immiediate;
	// Traps
	wire			trap;
`ifndef Zicsr
	assign trap_out = trap;
`endif
	wire IAMEx;
	wire ECallEx;
	wire EBreakEx;

//registers:
	wire 	[31:0]	rd;
	wire	[31:0]	rs1;
	wire	[31:0]	rs2;
	registerBank rb(
		.clk(clk),
		.reset(reset),
		.w(WriteReg),
		.rd(rds),
		.rs1(rs1s),
		.rs2(rs2s),
		.in(rd),
		.out1(rs1),
		.out2(rs2)
	);

//ALU
	wire	[31:0]	alu_rd;
	wire	[31:0]	alu_rs2 = UseImm ? immiediate : rs2;
	ALU alu(
		.rs1(rs1),
		.rs2(alu_rs2),
		.funct3(funct3),
		.arg1(alu_arg1),
		.arg2(alu_arg2),
		.rd(alu_rd)
	);

//AGU
	wire	[31:0]	Address_o;
	wire	[31:0]	agu_rd;
	AddressGenerationUnit AGU(
		.clk(clk),
		.reset(reset),
		.funct3(funct3),
		.regAddr(ra),
		.immiediate(immiediate),
		.rs1(rs1),
		.rs2(rs2),
		.AGUS(agus),
		.Address_o(Address_o),
		.rd(agu_rd)
	);

//Instruction Decoder
	wire [31:0]	ID_data;
	wire		IIExID;
	InstructionDecoder ID(
		.clk(clk),
		.reset(reset),
		.inst(data_IF),
		.bus_ready(bus_ready),
		.signals(signals),
		.agus(agus),
		.ra(ra),
		.useImm(UseImm),
		.WriteSelect(WriteSelect),
		.WriteReg(WriteReg),
		.WriteBus(write),
		.SysIns(SysIns),
		.immiediate(immiediate),
		.funct3(funct3),
		.funct7(funct7),
		.funct12(funct12),
		.alu_arg1(alu_arg1),
		.alu_arg2(alu_arg2),
		.rd(rds),
		.rs1(rs1s),
		.rs2(rs2s),
		.IIEx(IIExID)
	);

//SystemUnit
	wire IIExSU;
	SystemUnit SU(
		.SysIns(SysIns),
		.funct3(funct3),
		.funct12(funct12),
		.ECallEx(ECallEx),
		.EBreakEx(EBreakEx),
		.EIIx(IIExSU)
	);


//Traps
	wire IIEx = IIExSU || IIExID;
	TrapUnit TU(
		.IAMEx(IAMEx),
		.IIEx(IIEx),
		.ECallEx(ECallEx),
		.EBreakEx(EBreakEx),
		.trap(trap)
	);





//BUS ACCESS
	assign address_bus=Address_o;
	assign address_IF=Address_o;
	wire [31:0] bus_rd;
	assign bus_rd = bus_size[1] ? (
	bus_size[0]?(32'b0):({data_in[31:0]})
	):(
	bus_size[0]?({{17{data_in[15]}},data_in[14:0]}):
	({{25{data_in[7]}},data_in[6:0]})
	);




//RD writeback
	assign rd = WriteSelect[2] ? (
	WriteSelect[1] ?(
		WriteSelect[0]	? 0 : 0
	):(
		WriteSelect[0]	? 0 : 0
	)
	):(WriteSelect[1] ?(
		WriteSelect[0]	? data_in : immiediate
	):(
		WriteSelect[0]	? agu_rd : alu_rd
	)
	);


endmodule
