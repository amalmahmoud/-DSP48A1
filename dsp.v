module dsp(A,B,C,D,BCIN,CARRYIN,M,P,CARRYOUT,CARRYOUTF,CLK,OPMODE,
CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP,
RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,BCOUT,PCIN,PCOUT);



parameter A0REG =  0;
parameter A1REG =  1;
parameter B0REG =  0;
parameter B1REG =  1;
parameter CREG  =  1;
parameter DREG  =  1; 
parameter MREG  =  1;
parameter PREG  =  1;
parameter CARRYINREG = 1;
parameter CARRYOUTREG = 1;
parameter OPMODEREG   = 1;
parameter CARRYINSEL = "OPMODE5";
parameter B_INPUT = "DIRECT";
parameter RSTTYPE = "SYNC";

input [ 17: 0 ] A,B,D,BCIN;
input [ 47 : 0 ] C,PCIN;
input CLK,CARRYIN,CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP;
input RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;
input [ 7 : 0 ] OPMODE;


output  [17 : 0 ] BCOUT;
output  [47 : 0] P,PCOUT;
output  [ 35 : 0 ] M;
output  CARRYOUT,CARRYOUTF;

    wire [17:0] B_muxed = (B_INPUT == "DIRECT") ? B : 
                          (B_INPUT == "CASCADE") ? BCIN : 18'b0;

    // Stage 1 registers
    wire [17:0] D_reg, A0_reg, B0_reg;
    register_module #(.WIDTH(18),.RSTTYPE(RSTTYPE),.REG(DREG)) D_STAGE(.in(D),     .clk(CLK), .en(CED), .rst(RSTD), .out(D_reg));
    register_module #(.WIDTH(18),.RSTTYPE(RSTTYPE),.REG(A0REG)) A0_STAGE(.in(A),    .clk(CLK), .en(CEA),.rst(RSTA), .out(A0_reg));
    register_module #(.WIDTH(18),.RSTTYPE(RSTTYPE),.REG(B0REG)) B0_STAGE(.in(B_muxed), .clk(CLK), .en(CEB), .rst(RSTB), .out(B0_reg));

    // C register
    wire [47:0] C_reg;
    register_module #(.WIDTH(48),.RSTTYPE(RSTTYPE),.REG(CREG)) C_STAGE(.in(C), .clk(CLK), .en(CEC), .rst(RSTC), .out(C_reg));

    // Pre-Adder/Subtractor
    wire opmode6;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE6_REG(.in(OPMODE[6]), .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode6));
    wire [17:0] pre_add_result = opmode6 ? D_reg - B0_reg : D_reg + B0_reg;

    // Stage 2 A and B registers
    wire opmode4;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE4_REG(.in(OPMODE[4]),  .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode4));
    wire [17:0] B1_input = opmode4 ? pre_add_result : B0_reg;

    wire [17:0] A1_reg, B1_reg;
    register_module #(.WIDTH(18),.RSTTYPE(RSTTYPE),.REG(A1REG)) A1_STAGE(.in(A0_reg), .clk(CLK), .en(CEA), .rst(RSTA), .out(A1_reg));
    register_module #(.WIDTH(18),.RSTTYPE(RSTTYPE),.REG(B1REG)) B1_STAGE(.in(B1_input), .clk(CLK), .en(CEB), .rst(RSTB), .out(B1_reg));

    assign BCOUT = B1_reg;

    // Multiplier
    wire [35:0] mult_result = A1_reg * B1_reg;
    wire [35:0] M_reg_out;
    register_module #(.WIDTH(36),.RSTTYPE(RSTTYPE),.REG(MREG)) M_STAGE(.in(mult_result), .clk(CLK), .en(CEM),.rst(RSTM), .out(M_reg_out));
    assign M = MREG ? M_reg_out : mult_result;

    // X multiplexer
    wire [1:0] opmode01;
    register_module #(.WIDTH(2),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE01_REG(.in(OPMODE[1:0]),  .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode01));
    wire [47:0] x_mux_out;
    wire disable_post_x;
    assign {x_mux_out, disable_post_x} = (opmode01 == 2'd0) ? {48'd0, 1'b1} :
                                         (opmode01 == 2'd1) ? {{12{1'b0}}, M_reg_out, 1'b0} :
                                         (opmode01 == 2'd2) ? {PCOUT, 1'b0} :
                                         { {D[11:0], A, B}, 1'b0 };

    // Z multiplexer
    wire [1:0] opmode32;
    register_module #(.WIDTH(2),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE32_REG(.in(OPMODE[3:2]),  .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode32));
    wire [47:0] z_mux_out;
    wire disable_post_z;
    assign {z_mux_out, disable_post_z} = (opmode32 == 2'd0) ? {48'd0, 1'b1} :
                                         (opmode32 == 2'd1) ? {PCIN, 1'b0} :
                                         (opmode32 == 2'd2) ? {PCOUT, 1'b0} :
                                         {C_reg, 1'b0};

    // Carry-in logic
    wire opmode5;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE5_REG(.in(OPMODE[5]),  .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode5));
    wire carry_mux_out = (CARRYINSEL == "CARRYIN")  ? CARRYIN :
                         (CARRYINSEL == "OPMODE5") ? opmode5 : 1'b0;

    wire carryin_reg_out;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(CARRYINREG)) CIN_STAGE(.in(carry_mux_out), .clk(CLK) ,.en(CECARRYIN) ,.rst(RSTCARRYIN), .out(carryin_reg_out));
    wire CIN = CARRYINREG ? carryin_reg_out : carry_mux_out;

    // Post-adder/subtractor
    wire opmode7;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(OPMODEREG)) OPMODE7_REG(.in(OPMODE[7]),  .clk(CLK), .en(CEOPMODE), .rst(RSTOPMODE), .out(opmode7));
    wire [47:0] post_adder_out;
    wire carryout_tmp;
    assign {carryout_tmp, post_adder_out} = opmode7 ?
                    z_mux_out - (x_mux_out + CIN) :
                    z_mux_out + x_mux_out + CIN;

    wire [47:0] P_in = disable_post_x ? z_mux_out :
                       disable_post_z ? x_mux_out :
                       post_adder_out;

    wire [47:0] P_reg_out;
    register_module #(.WIDTH(48),.RSTTYPE(RSTTYPE),.REG(PREG)) P_STAGE(.in(P_in), .clk(CLK), .en(CEP),.rst(RSTP), .out(P_reg_out));
    assign P = PREG ? P_reg_out : P_in;
    assign PCOUT = P;
    
    wire carryout_reg;
    register_module #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(CARRYOUTREG)) CYO_STAGE(.in(carryout_tmp), .clk(CLK),  .en(CECARRYIN),.rst(RSTCARRYIN), .out(carryout_reg));
    assign CARRYOUT  = carryout_reg;
    assign CARRYOUTF = carryout_reg;


    endmodule