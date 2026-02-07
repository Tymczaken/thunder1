#include <stdio.h>
#include <stdint.h>


//Signals:
//AGU
#define AGUS_INC	0x0001
#define AGUS_JAL	0x0002
#define AGUS_JALR	0x0003
#define AGUS_BRANCH	0x0004
//RegisterAddress
#define	RA		0x0008
//Immiediate type
#define IT_I	0x0010
#define IT_S	0x0020
#define IT_B	0x0030
#define IT_U	0x0040
#define IT_J	0x0050
//Use Immiediate
#define	UI		0x0080
//WriteSelect
#define	WS_ALU	0x0000
#define	WS_AGU	0x0100
#define	WS_IMM	0x0200
#define	WS_BUS	0x0300
//WriteRegister
#define	WR		0x0800
//IgnoreBusReady
#define	IBR		0x1000
//InstructionEnd
#define IE		0x2000


FILE * file;

void genIns32(int MAJ_OP,uint16_t sig0,uint16_t sig1,uint16_t sig2,uint16_t sig3){
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 16'h%04hx;\n",MAJ_OP,0,sig0);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 16'h%04hx;\n",MAJ_OP,1,sig1);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 16'h%04hx;\n",MAJ_OP,2,sig2);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 16'h%04hx;\n",MAJ_OP,3,sig3);
}




void uCodeGen(){
	//OPCODE 0:3 LOAD
	genIns32(0x0,
			IE | IBR | WR,
			0,
			0,
			0);
	//OPCODE 4:3 OP-IMM
	genIns32(0x4,
			0,
			IBR | WR | WS_ALU | UI | IT_I,
			IBR | IE,
			0);
	//OPCODE 8:3 STORE
	genIns32(0x8,
			0,
			IBR | WR | WS_ALU | UI | IT_I,
			IBR | IE,
			0);
	//OPCODE C:3 OP
	genIns32(0xC,
			0,
			IBR | WR | WS_ALU,
			IBR | IE,
			0);
}




void main(int argc, char * argv[]){
	file=stdout;
	if(argc>1){
		file=fopen(argv[1],"w");
	}
	uCodeGen();
	if(argc>1){
		fclose(file);
	}
}
/*
//Load	0:3		0x03
assign Microcode[9'b000001100] = 16'h0000;//
assign Microcode[9'b000001101] = 16'h3090;//
assign Microcode[9'b000001110] = 16'h6000;//
assign Microcode[9'b000001111] = 16'h6000;//

//OP-IMM 4:3	0x13
assign Microcode[9'b001001100] = 16'h0000;//
assign Microcode[9'b001001101] = 16'h3090;//	IR WR UI IT=1
assign Microcode[9'b001001110] = 16'h6000;//	IE IR
assign Microcode[9'b001001111] = 16'h6000;//


//STORE	8:3		0x23



//OP	C:3		0x33
assign Microcode[{7'b0110011,2'b00}] = 16'h0000;
assign Microcode[{7'b0110011,2'b01}] = 16'h3000;
assign Microcode[{7'b0110011,2'b10}] = 16'h6000;
assign Microcode[{7'b0110011,2'b11}] = 16'h6000;
*/

//Branch	18:3	0x63


//JALR		19:3	0x67


//JAL		1b:3	0x6F

