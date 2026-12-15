module DSP_tb ();
reg [17:0] A,B,D,BCIN;
reg [47:0] C,PCIN;
reg [7:0] OPMODE;
reg CLK,CARRYIN;
reg CEA,CEB,CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE;
reg RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE;
reg [47:0]temp;

wire CARRYOUT,CARRYOUTF;
wire [47:0]P,PCOUT;
wire [17:0]BCOUT;
wire [35:0] M;

DSP Dut(A,B,D,C,CLK,CARRYIN,OPMODE,RSTA,RSTB,RSTM,RSTP,RSTC,RSTD,RSTCARRYIN,RSTOPMODE,CEA,CEB,
CEM,CEP,CEC,CED,CECARRYIN,CEOPMODE,PCIN,BCIN,BCOUT,PCOUT,P,M,CARRYOUT,CARRYOUTF);

always #2 CLK = ~CLK;
initial begin
    CLK=0;
    temp=0;

//reset & enable check
RSTA=1'b1; RSTB=1'b1; RSTM=1'b1; RSTP=1'b1; RSTC=1'b1; RSTD=1'b1; RSTCARRYIN=1'b1; RSTOPMODE=1'b1; 
CEA=1'b1; CEB=1'b1; CEM=1'b1; CEP=1'b1; CEC=1'b1; CED=1'b1; CECARRYIN=1'b1; CEOPMODE=1'b1; 
PCIN=48'b1; C=48'b1; A=18'b1; B=18'b1; D=18'b1; BCIN=18'b1; OPMODE=8'b1; CARRYIN=1'b1;
@(negedge CLK)
RSTA=1'b0; RSTB=1'b0; RSTM=1'b0; RSTP=1'b0; RSTC=1'b0; RSTD=1'b0; RSTCARRYIN=1'b0; RSTOPMODE=1'b0;

if ((BCOUT !== 0) || (PCOUT !== 0) || (P !== 0) || (M !== 0) || (CARRYOUT !== 0) || (CARRYOUTF !== 0)) begin
    $display("error in reset or enable");
    $stop;
end
A=18'd4; B=18'd2; C=48'd10; D=18'd5;
  OPMODE = 8'b00000001;
repeat(3) @(negedge CLK);
if ((PCOUT !== (B*A)) || (P !== (B*A)) || (M !== (B*A)) || (CARRYOUT !== 0) || (CARRYOUTF !== 0) || (BCOUT !== B)) begin
    $display("error in OPMODE 00000001");
    $stop;
end

  OPMODE = 8'b00000100;
repeat(3) @(negedge CLK);
if ((BCOUT !== B) || (PCOUT !== PCIN) || (P !== PCIN) || (M !== (B*A)) || (CARRYOUT !== 0) || (CARRYOUTF !== 0)) begin
    $display("error in OPMODE 00000100");
    $stop;
end

  OPMODE = 8'b00001000;
repeat(3) @(negedge CLK);
if ((BCOUT !== B) || (PCOUT !== P) || (P !== P) || (M !== (B*A)) || (CARRYOUT !== 0) || (CARRYOUTF !== 0)) begin
    $display("error in OPMODE 00001000");
    $stop;
end

  OPMODE = 8'b00010000;
repeat(3) @(negedge CLK);
if ((BCOUT !== (B+D)) || (PCOUT !== 0) || (P !== 0) || (M !== ((B+D)*A)) || (CARRYOUT !== 0) || (CARRYOUTF !== 0)) begin
    $display("error in OPMODE 00010000");
    $stop;
end

A=18'd7; B=18'd5; C=48'd20; D=18'd11; PCIN=48'D250;

  OPMODE = 8'b11110101;
repeat(4) @(negedge CLK);
if ((BCOUT !== (D-B)) || (PCOUT !== P) || (P !== (PCIN-(((D-B)*A)+OPMODE[5]))) || (M !== ((D-B)*A)) || (CARRYOUT !== 0) || (CARRYOUTF !== 0)) begin
    $display("error in OPMODE 11110101");
    $stop;
end

  OPMODE = 8'b11111111;
repeat(4) @(negedge CLK);
if ((BCOUT !== (D-B)) || (PCOUT !== P) || (P !== (C-(({D[11:0],A,(D-B)})+OPMODE[5]))) || (M !== ((D-B)*A)) || (CARRYOUT !== 1) || (CARRYOUTF !== 1)) begin
    $display("error in OPMODE 11111111");
    $stop;
end
$stop;
end
endmodule