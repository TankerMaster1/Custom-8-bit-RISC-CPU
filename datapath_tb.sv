module datapath_tb();

reg clk, vsel, loada,loadb,asel,bsel,loadc,loads,write;            
reg [2:0] readnum, writenum;
reg [1:0] shift, ALUop;
reg [15:0] sximm5, sximm8;
wire [15:0] datapath_out;
wire N, V, Z;

reg err;

datapath DUT(.clk(clk), .readnum(readnum),.vsel(vsel),.loada(loada), .loadb(loadb),.shift(shift), .asel(asel), .bsel(bsel), .ALUop(ALUop), .loadc(loadc), .loads(loads), .writenum(writenum), .write(write), .N(N),.V(V),.Z(Z), .datapath_out(datapath_out),
// below this are the new inputs, feel free to change
.sximm5(sximm5), .sximm8(sximm8));

task autocheck;
    // Parameters for the autocheck
    input [15:0] expected_datapath_out;
    input expected_N;
    input expected_V;
    input expected_Z;

    begin
        if( datapath_out !== expected_datapath_out) begin
        $display("ERROR, expected datapath_out is %b, but datapath_out = %b", expected_datapath_out,datapath_out);
            err = 1'b1;
        end
        
    end

    begin
        if( Z !== expected_N) begin
        $display("ERROR, expected N is %b, but N = %b", expected_N,N);
            err = 1'b1;
        end 
    end

    begin
        if( V !== expected_V) begin
        $display("ERROR, expected V is %b, but V = %b", expected_V,V);
            err = 1'b1;
        end 
    end

    begin
        if( Z !== expected_Z) begin
        $display("ERROR, expected Z is %b, but Z = %b", expected_Z,Z);
            err = 1'b1;
        end 
    end

endtask

initial begin
        clk = 0; #5;
        forever begin
            clk = 1; #5;
            clk = 0; #5;
        end
end



initial begin

// CHECK CASES
// CASE 1
// Datapath = 16'b0000000000000000

// CASE 2
// MOV r0, #7 
// MOV r1, #2
// ADD r2, r1, r0, LSL#1

// CASE 3
// CMP r1, r2

// CASE 4
// CMP r1, r1

// CASE 5
// AND r3, r2, #16


// inital conditions of variables
$display("Initializing");

err = 1'b0;


// CASE 1
//setting data out = 16'b0000000000000000
$display("CASE 1");
//writeback
$display("Setting data to all 0s");
sximm8 = 16'b0000000000000000;
sximm5 = 16'b0000000000000000;
vsel = 2'b00;
writenum = 3'b000;
write = 1'b0;

//Register Read
$display("Load a = 0, Load b = 0");
loadb = 1'b0;
loada = 1'b0;
readnum = 3'b000;

//execute
$display("Checking data output:");
loads = 1'b1;
loadc = 1'b1;
ALUop = 2'b00;
bsel = 1'b1;
asel = 1'b1;
shift = 2'b00;
#10; //10

autocheck(16'b0000000000000000,1'b0,1'b0,1'b0);

//reset execute inputs
loads = 1'b0;
loadc = 1'b0;
ALUop = 2'b00;
bsel = 1'b0;
asel = 1'b0;
shift = 2'b00;

//CASE 2
//Performing MOV r0, #7
$display("CASE 2");
//writeback
$display("Setting r0 as 0000000000000111 (7)");
sximm8 = 16'b0000000000000111;
vsel = 2'b10;
writenum = 3'b000;
write = 1'b1;
#10; //20

//Performing MOV r1, #2

//writeback
$display("Setting r1 as b0000000000000010 (2)");
sximm8 = 16'b0000000000000010;
vsel = 2'b10;
writenum = 3'b001;
write = 1'b1;
#10; //30

//r1 --> load a
//Register Read
$display("Load r1 into load a");
loadb = 1'b0;
loada = 1'b1;
readnum = 3'b001;
#10; //40

//r0 --> load b
//Register Read
$display("Load r0 into load b");
loadb = 1'b1;
loada = 1'b0;
readnum = 3'b000;
#10; //50

// Execute ADD r2, r1, r0, LSL#1
//execute
$display("Executing ADD r2 and r1 and checking:");
loadc = 1'b1;
ALUop = 2'b00;
bsel = 1'b0;
asel = 1'b0;
shift = 2'b01;
#10; //60

//writeback
$display("Write data output 0000000000010000 (16) into r2");
sximm8 = 16'b0000000000000010;
vsel = 2'b00;
writenum = 3'b010;
write = 1'b1;
#10; //70

autocheck(16'b0000000000010000,1'b0,1'b0, 1'b0);

//reset execute inputs
loads = 1'b0;
loadc = 1'b0;
ALUop = 2'b00;
bsel = 1'b0;
asel = 1'b0;
shift = 2'b00;

//CASE 3
//CMP r1, r2 (Forget to press write)
$display("CASE 3");

//load r1 in a
//Register Read
$display("Load a = 0, Load b = 0");
loadb = 1'b0;
loada = 1'b1;
readnum = 3'b001;

//load r2 in b
//Register Read
$display("Load a = 0, Load b = 0");
loadb = 1'b1;
loada = 1'b0;
readnum = 3'b010;


// Execute CMP r1, r2
//execute
$display("Executing AND r3 and r2 with r3 shift right");
loads = 1'b1;
loadc = 1'b0;
ALUop = 2'b01;
bsel = 1'b0;
asel = 1'b0;
shift = 2'b00;
#10; //120;


autocheck(16'b0000000000010000,1'b1, 1'b1, 1'b0);

// CASE 4  
// CMP r1, r1

//load r1 in b
//Register Read
$display("Load a = 0, Load b = 0");
loadb = 1'b0;
loada = 1'b1;
readnum = 3'b001;

//execute
$display("Executes CMP r1, r1");
loads = 1'b1;
loadc = 1'b0;
ALUop = 2'b01;
bsel = 1'b0;
asel = 1'b0;
shift = 2'b00;
#10; //150

autocheck(16'b0000000000010000,1'b0, 1'b0, 1'b1);

//CASE 5
//AND r3, r2, #16


//r0 --> load a
$display("Load r2 0000000000010000 (7) into load a");
//Register Read
loada = 1'b1;
loadb = 1'b0;
readnum = 3'b010;
#10; //180


//execute
$display("Executes SUB r7, r0, r6, LSR #1");
sximm5 = 16'b0000000000010000;
loads = 1'b0;
loadc = 1'b1;
ALUop = 2'b10;
bsel = 1'b1;
asel = 1'b0;
shift = 2'b00;
#10; //200

//writeback
$display("Writes data output 0000000000010000 (0) into r2");
                            
vsel = 2'b00;
writenum = 3'b011;
write = 1'b1;
#10; //210

autocheck(16'b0000000000010000, 1'b0, 1'b0, 1'b0);



//Checking if there is an error
if ( ~err ) $display("PASSED");
else $display("FAILED");
$stop;
end

endmodule: datapath_tb