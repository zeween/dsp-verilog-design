module MUX (X,rst,cen,clk,out);
parameter sel=0;
parameter size=18;
parameter rsttype="SYNC";
input  [size-1:0] X;
input  rst,clk,cen;
output reg [size-1:0] out;

reg [size-1:0]X_reg;
generate
    if (rsttype=="SYNC") begin
        always @(posedge clk) begin
            if(rst)begin
              X_reg<=0;  
            end
            else
                X_reg<=X;
        end
    end
    else begin
        always @(posedge clk or posedge rst) begin
            if (rst) begin
                X_reg<=0;
            end
            else if (cen) begin
                X_reg <= X;
            end
        end
    end
endgenerate

always @( *) begin
    if (sel) begin
        out = X_reg;
    end
    else
    out = X;
end
endmodule 