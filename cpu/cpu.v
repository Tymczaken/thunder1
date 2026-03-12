`define AHB
module thunder1(
`ifndef Zicsr
	output			trap_out,
`endif
	`ifdef SB
	output	[31:0]	addr,
	input	[31:0]	SBData_in,
	input			SBReady,
	output			BusWrite,
	output	[31:0]	SBData_out,
	input Gclk,
	input Greset
	`endif
	`ifdef AHB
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
	`endif
);
	wire	clk;
	wire	reset;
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
	wire			WriteBus;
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
	wire		bus_ready;
	wire		IIExID;
	InstructionDecoder ID(
		.clk(clk),
		.reset(reset),
		.data(ID_data),
		.bus_ready(bus_ready),
		.signals(signals),
		.agus(agus),
		.ra(ra),
		.useImm(UseImm),
		.WriteSelect(WriteSelect),
		.WriteReg(WriteReg),
		.WriteBus(WriteBus),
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
	wire	[31:0]	bus_rd;
`ifdef SB
	assign clk = Gclk;
	assign reset=Greset;	
	assign addr=Address_o;
	assign bus_rd=SBData_in;
	assign ID_data=SBData_in;
	assign SBData_out=rs2;
	assign bus_ready=SBReady;
	assign BusWrite =WriteBus;
`elsif AHB
	AHBAccessUnit AHBAU(
		//CLOCK RESET
		.clk(clk),
		.reset(reset),
		//CPU
		.size(),
		.address(Address_o),
		.rs2(rs2),
		.read(read_sig),
		.write(write_sig),
		.IFetch(IF_sig),
		.Ready(bus_ready),
		.rd(bus_rd),
		.INSTRUCTION(ID_data),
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
`endif




//RD writeback
	assign rd = WriteSelect[2] ? (
	WriteSelect[1] ?(
		WriteSelect[0]	? 0 : 0
	):(
		WriteSelect[0]	? 0 : 0
	)
	):(WriteSelect[1] ?(
		WriteSelect[0]	? bus_rd : immiediate
	):(
		WriteSelect[0]	? agu_rd : alu_rd
	)
	);


endmodule
