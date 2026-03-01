module SystemUnit(
	input			SysIns,
	input	[2:0]	funct3,
	input	[11:0]	funct12,
	output			ECallEx,
	output			EBreakEx,
	output			EIIx
);
	assign ECallEx	= SysIns && (funct12==0);
	assign EBreakEx	= SysIns && (funct12==1);
	assign EIIx		= SysIns && (|funct12[11:1]);
endmodule
