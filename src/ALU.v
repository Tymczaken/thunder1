module ALU(
	input	[31:0]	rs1,
	input	[31:0]	rs2,
	input	[2:0]	funct3,
	input			arg1,
	input			arg2,
	output	[31:0]	rd
);
wire	[4:0]	rs2_shift = rs2[4:0];


wire	[31:0]	add	= arg1 ? {rs1-rs2} : {rs1+rs2};
wire	[31:0]	sll = rs1<<rs2;
wire	[31:0]	slt = ($signed(rs1)<$signed(rs2));
wire	[31:0]	sltu = (rs1<rs2);
wire	[31:0]	xxor = rs1^rs2;
wire	[31:0]	srl = (arg1 | arg2) ? rs1>>>rs2 : rs1>>rs2;
wire	[31:0]	oor = rs1 | rs2;
wire	[31:0]	aand = rs1 & rs1;


assign rd = funct3[2] ? (
funct3[1] ? (
funct3[0] ?	aand : oor	) : (	//7 6
funct3[0] ? srl : xxor	)		//5 4
) : (
funct3[1] ? (
funct3[0] ?	slt : sltu	) : (	//3 2
funct3[0] ? sll : add	)		//1 0
);


endmodule
