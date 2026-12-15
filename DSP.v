module DSP(A,B,D,C,CLK,CARRYIN,OPMODE,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,CEA,CEB,
CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,BCIN,BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);
parameter A0REG =0;
parameter A1REG =1;
parameter B0REG =0;
parameter B1REG =1;
parameter CREG =1;
parameter DREG =1;
parameter MREG =1;
parameter PREG =1;
parameter CARRYINREG =1;
parameter CARRYOUTREG =1;
parameter OPMODEREG =1;
parameter CARRYINSEL ="OPMODE5";
parameter B_INPUT ="DIRECT";
parameter RSTTYPE ="SYNC";

input [17:0] A,B,D,BCIN;
input [47:0]C,PCIN;
input[7:0]OPMODE;
input CARRYIN,CLK;
input CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
input RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE;

output CARRYOUT,CARRYOUTF;
output [47:0]P,PCOUT;
output [17:0]BCOUT;
output [35:0] M;

wire [17:0] b , D_out , B_out , A_out , pre_out , sel1 , B1REG_out , A1REG_out;
wire [47:0] C_out ,POST_out ;
wire [7:0] OP_out;
wire [35:0] MPY , M_out;
wire CIN_OUT , CYO;
reg [47:0] X_out , Z_out;

assign b =(B_INPUT=="DIRECT")? B : ((B_INPUT=="CASCADE")? BCIN :18'B0);
MUX #(.sel(DREG),.size(18),.rsttype(RSTTYPE)) DMUX (.X(D),.rst(RSTD),.clk(CLK),.cen(CED),.out(D_out));
MUX #(.sel(B0REG),.size(18),.rsttype(RSTTYPE)) B0MUX (.X(B),.rst(RSTB),.clk(CLK),.cen(CEB),.out(B_out));
MUX #(.sel(A0REG),.size(18),.rsttype(RSTTYPE)) A0MUX (.X(A),.rst(RSTA),.clk(CLK),.cen(CEA),.out(A_out));
MUX #(.sel(CREG),.size(48),.rsttype(RSTTYPE)) CMUX (.X(C),.rst(RSTC),.clk(CLK),.cen(CEC),.out(C_out));
MUX #(.sel(OPMODEREG),.size(8),.rsttype(RSTTYPE)) OPMUX (.X(OPMODE),.rst(RSTOPMODE),.clk(CLK),.cen(CEOPMODE),.out(OP_out));

assign pre_out = (OP_out[6]==1'b0)?B_out+D_out:D_out-B_out;
assign sel1 =(OP_out[4]==1'b0)?B_out:pre_out;

MUX #(.sel(B1REG),.size(18),.rsttype(RSTTYPE)) B1MUX (.X(sel1),.rst(RSTB),.clk(CLK),.cen(CEB),.out(B1REG_out));
MUX #(.sel(A1REG),.size(18),.rsttype(RSTTYPE)) A1MUX (.X(A_out),.rst(RSTA),.clk(CLK),.cen(CEA),.out(A1REG_out));

assign MPY = B1REG_out * A1REG_out;
assign BCOUT = B1REG_out;

MUX #(.sel(MREG),.size(36),.rsttype(RSTTYPE)) MMUX (.X(MPY),.rst(RSTM),.clk(CLK),.cen(CEM),.out(M_out));
assign M = M_out;
assign CARRY_CASCADE = (CARRYINSEL=="OPMODE5")? OP_out[5]:((CARRYINSEL == "CASCADE")? CARRYIN:1'b0);
MUX #(.sel(CARRYINREG),.size(1),.rsttype(RSTTYPE)) CARRYINMUX (.X(CARRY_CASCADE),.rst(RSTCARRYIN),.clk(CLK),.cen(CECARRYIN),.out(CIN_OUT));

always @( *) begin
    case (OP_out[1:0])
        2'b00:X_out = 48'b0;
        2'b01:X_out = M_out;
        2'b10:X_out = P;
        2'b11:X_out = {D_out[11:0],A1REG_out,B1REG_out};
        default : X_out = 48'b0;
    endcase
end

always @( *) begin
    case (OP_out[3:2])
        2'b00:Z_out = 48'b0;
        2'b01:Z_out = PCIN;
        2'b10:Z_out = P;
        2'b11:Z_out = C_out;
        default : Z_out = 48'b0;
    endcase
end

assign {CYO,POST_out} = (OP_out[7] == 1'b0)? Z_out+X_out+CIN_OUT:Z_out-(X_out+CIN_OUT);
MUX #(.sel(CARRYOUTREG),.size(1),.rsttype(RSTTYPE)) CARRYOUTMUX (.X(CYO),.rst(RSTCARRYIN),.clk(CLK),.cen(CECARRYIN),.out(CARRYOUT));
assign CARRYOUTF = CARRYOUT;

MUX #(.sel(PREG),.size(48),.rsttype(RSTTYPE)) PMUX (.X(POST_out),.rst(RSTP),.clk(CLK),.cen(CEP),.out(P));
assign PCOUT = P;
endmodule