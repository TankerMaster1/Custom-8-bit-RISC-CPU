module cpu_tb();
    // The regs and wires being changed in the testbench:
    reg clk, reset, s, load;
    reg [15:0] in;
    wire [15:0] out;
    wire N, V, Z, w;
    reg err;

    cpu CPU(clk,reset,s,load,in,out,N,V,Z,w);

    // As usual, this is the autocheck task, checks if execution is correct.
    task autocheck;
        // Parameters for the autocheck
        input [15:0] expected_out;
        input expected_N, expected_V, expected_Z, expected_w;

        begin
            if( out !== expected_out) begin
            $display("ERROR, expected out is %b, but out = %b", expected_out,out);
                err = 1'b1;
            end
        end

        begin
            if( N !== expected_N) begin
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
        begin
            if( w !== expected_w) begin
            $display("ERROR, expected w is %b, but w = %b", expected_w,w);
                err = 1'b1;
            end 
        end
        
    endtask

    task clockedge;
        begin
            clk = 1; #1;
            clk = 0; #4;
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


// SUMMARY: 
// Case #1: 
// MOV R0, #7
// MOV R1, #2
// ADD R2, R1, R0, LSL #1 // answer is 16
//  -- Reset inbetween to check if reset works
// Case #2: 
// MOV R0, #10
// MOV R1, #8
// AND R4, R0, R1 // answer is 2
// Case #3:
// MOV R1, R1, LSL #1  // testing the shift case for MOV
// load is set to zero, load is not expected:
// MOV R0, #19 -> does not load, runs the code MOV R1, #10 instead
// ADD R2, R1, R0
// Case #4:
// MOV R5, #8
// CMP R2, R5 // should output V = 1 and N = 1
// Case #5:
// CMP R5, R5 // 8-8 = 0, Z = 1;
// Case #6:
// MVN R3, R4 <- checks the not

$display("Initializing");
err = 1'b0;
reset = 1'b1;
s = 1'b0;

#10;

// -------------------------------------------------------------------------
// Case #1: Adding 7*2 + 2 = 16
reset = 1'b0;
s = 1'b0;
$display("MOV R0, #7"); // Adding 7 to r0
in = 16'b1101000000000111;
load = 1'b1;


#10;         // press the clk button once
load = 1'b0;
s = 1'b1;
#10;         // press it another time
s = 1'b0;
#10;         // keep pressing the clock till it gets to 
#10;

$display("MOV R1, #2"); // Adding 2 to R1
in = 16'b1101000100000010;
load = 1'b1;
s = 1'b0;


#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;

$display("ADD R2, R1, R0, LSL #1");
in = 16'b1010000101001000;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;           // this one is pressed more since you have to get past more present states
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck here = out is 16 in binary
autocheck(16'b0000000000010000, 1'b0, 1'b0, 1'b0, 1'b1);

//resets:
reset = 1'b1;
s = 1'b0;

//---------------------------------------------------------------------------
// Case #2: AND 10 and 8 = 8
reset = 1'b0;
s = 1'b0;
$display("MOV R0, #10"); // Adding 10 to r0
in = 16'b1101000000001010;
load = 1'b1;

#10;            // press the button once
load = 1'b0;
s = 1'b1;
#10;           // another time while pressing s
s = 1'b0;
#10;           //again till it gets to wait
#10;



$display("MOV R1, #8"); // Adding number 8 to R1
in = 16'b1101000100001000;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;



$display("AND R1 and R0, store in R4");
in = 16'b1011000110000000;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck here = out is 8 in binary
autocheck(16'b0000000000001000, 1'b0, 1'b0, 1'b0, 1'b1);

//resets:
reset = 1'b1;
s = 1'b1;
//---------------------------------------------------------------------------
// Case #3: AND 10 and 8 = 8
// MOV R1, R1, LSL #1  // testing the shift case for MOV
// load is set to zero, load is not expected:
// MOV R0, #19 -> does not load, runs the code MOV R1, #10 instead
// CMP R0, R1
reset = 1'b0;
s = 1'b0;
$display("MOV R1, R1, LSL #1"); // Shifting R1 by 1: 8*2 = 16
in = 16'b1100000000101001;
load = 1'b1;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;



$display("MOV R0, #19"); // Failed add to R0, still #10
in = 16'b1101000000010011;
load = 1'b0; //// here
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;



$display("ADD R2, R1, R0");
in = 16'b1010000100100000;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck here = 26, failed load earlier
autocheck(16'b0000000000011010, 1'b0, 1'b0, 1'b0, 1'b1);

//resets:
reset = 1'b1;
s = 1'b1;

//---------------------------------------------------------------------------
// Case #4: Compare r2 (26) and r5 (8) // Test to see if register still remembers
// MOV R5, #8
// CMP R5, R2 // should output N = 1
reset = 1'b0;
s = 1'b0;

$display("MOV R5, #8"); // Adding number 8 to R5
in = 16'b1101010100001000;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;


// compare r5 -r2, 8 - 26
$display("CMP R5, R2");
in = 16'b1010110100000010;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck here = V = 1, N = 1
autocheck(16'b0000000000011010, 1'b1, 1'b1, 1'b0, 1'b1);

//resets:
reset = 1'b1;
s = 1'b1;
//---------------------------------------------------------------------------
// Case #5: test if Z works
// CMP R5, R5
reset = 1'b0;
s = 1'b0;

// Takes R5 (8) and compares it with itself: 8-8 = 0
$display("CMP R5, R5");
in = 16'b1010110100000101;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck output is the same, Z should be 1: 
autocheck(16'b0000000000011010, 1'b0, 1'b0, 1'b1, 1'b1);

//resets:
reset = 1'b1;
s = 1'b1;

//---------------------------------------------------------------------------
// Case #6: test if MVN works
// CMP R5, R5
reset = 1'b0;
s = 1'b0;

// Takes R4 (8) and nots it and stores in R3
$display("MVN R3, R4"); 
in = 16'b1011100001100100;
load = 1'b1;
s = 1'b0;

#10;
load = 1'b0;
s = 1'b1;
#10;
s = 1'b0;
#10;
#10;
#10;
#10;
#10;
#10;
#10;

//autocheck output is the notted, Z should be 1 because status doesnt change 
autocheck(16'b1111111111110111, 1'b0, 1'b0, 1'b1, 1'b1);

//resets:
reset = 1'b1;
s = 1'b1;

//---------------------------------------------------------------------------

//Checking if there is an error
if ( ~err ) $display("PASSED");
else $display("FAILED");
$stop;
end


endmodule: cpu_tb