module dsp_tb();

reg [ 17: 0 ] A,B,D,BCIN;
reg [ 47 : 0 ] C,PCIN;
reg CLK,CARRYIN,CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP;
reg RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;
reg [ 7 : 0 ] OPMODE;


wire [17 : 0 ] BCOUT;
wire [47 : 0] P,PCOUT;
wire [ 35 : 0 ] M;
wire CARRYOUT,CARRYOUTF;


dsp DUT(A,B,C,D,BCIN,CARRYIN,M,P,CARRYOUT,CARRYOUTF,CLK,OPMODE,
CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP,
RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,BCOUT,PCIN,PCOUT);



initial begin
    CLK = 0;
    forever 
    #1 CLK = ~CLK;
end



initial begin

    //2.1. Verify Reset Operation
    RSTA = 1; 
    RSTB = 1;
    RSTC = 1;
    RSTD = 1; 
    RSTM = 1; 
    RSTP = 1;
    RSTOPMODE = 1;
    RSTCARRYIN = 1;

    repeat(20) begin
    A = $random;
    B= $random;
    D = $random;
    BCIN = $random;
    C = $random;
    PCIN= $random;
    OPMODE = $random;
    CARRYIN = $random; 
    CEA = 0;
    CEB = 0;
    CEC = 0;
    CECARRYIN= 0;
    CED = 0;
    CEM = 0;
    CEOPMODE = 0;
    CEP = 0;
   
    @(negedge CLK);
    if( BCOUT != 0 || P != 0 || PCOUT != 0 || M != 0 || CARRYOUT != 0 || CARRYOUTF != 0) begin
        $display("Outputs Not Zero!");
        $stop;
    end
    end

    RSTA = 0; 
    RSTB = 0; 
    RSTC = 0; 
    RSTD = 0;
    RSTM = 0;
    RSTP = 0; 
    RSTOPMODE = 0;  
    RSTCARRYIN = 0;

    CEA = 1; 
    CEB = 1; 
    CEC = 1; 
    CED = 1;
    CEM = 1; 
    CEP = 1; 
    CEOPMODE = 1; 
    CECARRYIN = 1;
   // 2.2. Verify DSP Path 1
    A = 20;
    B = 10;
    C = 350;
    D = 25;
    OPMODE = 8'b11011101;
    BCIN = $random;
    PCIN= $random;
    CARRYIN = $random; 
    repeat(4) @(negedge CLK);
    if(BCOUT != 18'hF || M != 36'h12c || P != 48'h32 || PCOUT != 48'h32 || CARRYOUT != 0 || CARRYOUTF != 0) begin 
        $display("Incorrect Outputs");
        $stop;
    end

    //2.3. Verify DSP Path 2
    A = 20;
    B = 10;
    C = 350;
    D = 25;
    OPMODE = 8'b00010000;

    BCIN = $random;
    PCIN= $random;
    CARRYIN = $random; 
    repeat(3) @(negedge CLK);
    if(BCOUT != 18'h23 || M != 36'h2bc || P != 0 || PCOUT != 0 || CARRYOUT != 0 || CARRYOUTF != 0) begin 
        $display("Incorrect Outputs");
        $stop;
    end

    //2.4. Verify DSP Path 3
    A = 20;
    B = 10;
    C = 350;
    D = 25;
    OPMODE = 8'b00001010;

    BCIN = $random;
    PCIN= $random;
    CARRYIN = $random; 
    repeat(3) @(negedge CLK);
    if(BCOUT != 18'ha || M != 36'hc8 || P != PCOUT  || CARRYOUT != CARRYOUTF ) begin 
        $display("Incorrect Outputs");
        $stop;
    end
    //2.5. Verify DSP Path 4
    A = 5;
    B = 6;
    C = 350;
    D = 25;
    PCIN= 3000;
    OPMODE =  8'b10100111;

    BCIN = $random;
    CARRYIN = $random; 
    repeat(3) @(negedge CLK);
    if(BCOUT != 18'h6 || M != 36'h1e || P != 48'hfe6fffec0bb1 || PCOUT != 48'hfe6fffec0bb1  || CARRYOUT != 1 ||   CARRYOUTF != 1 ) begin 
        $display("Incorrect Outputs");
        $stop;
    end
    $stop;
    end
    initial begin 
        $monitor("BCOUT  =%h, M = %h , P = %h, PCOUT = %h, CARRYOUT = %h, CARRYOUTF= %h",BCOUT,M,P,PCOUT,CARRYOUT,CARRYOUTF);
    end
endmodule

