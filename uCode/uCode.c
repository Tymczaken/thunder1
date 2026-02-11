#include <stdio.h>
#include <stdint.h>


//Signals:
//AGU
#define AGUS_INC	0x00001
#define AGUS_JAL	0x00002
#define AGUS_JALR	0x00003
#define AGUS_BRANCH	0x00004

#define	RA			0x00008	//RegisterAddress

//Immiediate type
#define IT_I		0x00010
#define IT_S		0x00020
#define IT_B		0x00030
#define IT_U		0x00040
#define IT_J		0x00050

#define	UI			0x00080	//Use Immiediate

//WriteSelect
#define	WS_ALU		0x00000	//WriteSelect=ALU
#define	WS_AGU		0x00100	//WriteSelect=AGU
#define	WS_IMM		0x00200	//WriteSelect=IMM
#define	WS_BUS		0x00300	//WriteSelect=BUS

#define	WR			0x00800	//WriteRegister
#define WB			0x01000	//WriteBus
#define	IBR			0x02000	//IgnoreBusReady
#define IE			0x04000	//InstructionEnd
#define TII			0x08000	//Trap Illegal Instruction
#define SYST		0x10000 //System Trap

FILE * file;


void genIns32(int MAJ_OP,uint32_t sig0,uint32_t sig1,uint32_t sig2,uint32_t sig3){
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 20'h%05x;\n",MAJ_OP,0,sig0);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 20'h%05x;\n",MAJ_OP,1,sig1);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 20'h%05x;\n",MAJ_OP,2,sig2);
	fprintf(file,"assign Microcode[9'b%05b11%02b] = 20'h%05x;\n",MAJ_OP,3,sig3);
}
void uCodeGen(){
	//OPCODE 00:3 LOAD
	genIns32(0x0,
			0,
			IT_I | RA | AGUS_INC,
			IT_I | WR | WS_BUS | RA | IE,
			0);
	//OPCODE 03:3 FENCE
	genIns32(0x3,
			0,
			IBR | AGUS_INC | IE,
			IBR | IE,
			0);
	//OPCODE 04:3 OP-IMM
	genIns32(0x4,
			0,
			IBR | WR | WS_ALU | UI | IT_I | AGUS_INC,
			IBR | IE,
			0);
	//OPCODE 05:3 AUIPC
	genIns32(0x05,
			0,
			IBR | IT_U | WR | WS_AGU | AGUS_INC,
			IBR | WR | WS_AGU | IE,
			0);
	//OPCODE 08:3 STORE
	genIns32(0x8,
			0,
			IT_S | RA | WB | AGUS_INC,
			IE,
			0);
	//OPCODE 0C:3 OP
	genIns32(0xC,
			0,
			IBR | WR | WS_ALU | AGUS_INC,
			IBR | IE,
			0);
	//OPCODE 0D:3 LUI
	genIns32(0x0D,
			0,
			IBR | IT_U | WR | WS_IMM | AGUS_INC,
			IBR | IE,
			0);
	//OPCODE 18:3 BRANCH
	genIns32(0x18,
			0,
			IBR | IT_B | AGUS_BRANCH,
			IBR | IE | AGUS_INC,
			0);
	//OPCODE 19:3 JALR
	genIns32(0x19,
			0,
			IBR | WR | IT_I | WS_AGU | AGUS_JALR,
			IBR | IE,
			0);
	//OPCODE 1B:3 JAL
	genIns32(0x1B,
			0,
			IBR | IT_J | WS_AGU | AGUS_JAL,
			IBR | IE | WR | WS_AGU | AGUS_JAL,
			0);
	//OPCODE 1C:3 SYSTEM
	genIns32(0x1C,
			0,
			IBR | WR | IT_J | WS_AGU | AGUS_JAL,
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

