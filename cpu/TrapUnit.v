module TrapUnit(
	input IAMEx,	// Instruction Address Misaligned Exception ExCode=0
	input IIEx,		// Illegal Instruction Exception
	input ECallEx,	// ECall Exception = 8,9,11
	input EBreakEx,	// EBreak Exception	ExCode=3
	output trap
);
	assign trap = IAMEx || IIEx || ECallEx || EBreakEx;



endmodule
