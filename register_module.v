module register_module(in,clk,en,rst,out);

parameter WIDTH = 18;

parameter RSTTYPE = "SYNC";
parameter REG = 1;
input [WIDTH - 1 : 0] in;
input clk,rst,en;
output reg [WIDTH - 1 : 0] out;


generate
    if (RSTTYPE == "ASYNC") begin 
        always @(posedge clk or posedge rst) begin
            if (rst)
                out <= 0;
            else
                out <= in;
        end
    end else if (RSTTYPE == "SYNC") begin
        always @(posedge clk) begin
            if (rst)
                out <= 0;
            else
                out <= in;
        end
    end else begin
        always @(posedge clk) begin
            out <= in;
        end
    end
endgenerate
endmodule


