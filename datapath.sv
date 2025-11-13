module datapath(clk,readnum,vsel,loada,loadb,shift,asel,bsel,ALUop,loadc,loads,writenum,write,N,V,Z,datapath_out,
// below this are the new inputs, feel free to change
sximm5, sximm8, mdata);
  
// These are the "external" inputs and outputs, meaning these are the "universal" inputs   
input clk, loada,loadb,asel,bsel,loadc,loads,write;            
input [1:0] vsel;
input [2:0] readnum, writenum;
input [1:0] shift, ALUop;

output reg [15:0] datapath_out;
output reg N, V, Z;

// New inputs from lab 6 & 7:
input [15:0] sximm5, sximm8 ,mdata;
reg [7:0] PC = 8'b0;


// regs related to regfile
reg [15:0] data_out;

// regs related to the shifter
reg [15:0] sout;
reg [15:0] in;

// regs related to the ALU
reg [15:0] out;
reg N_out, V_out, Z_out; 
// internal regs related to datapath
reg [15:0] data_in;

// regs related to loada,loadb,loadc
reg [15:0] out_a;

//internal regs related to asel,bsel
reg [15:0] Ain, Bin;

// INSTANTIATION
regfile REGFILE(data_in,writenum,write,readnum,clk,data_out);


// These are the load enablers A and B
vDFFE1 A(.clk(clk), .en(loada), .in(data_out), .out(out_a));
vDFFE1 B(.clk(clk), .en(loadb), .in(data_out), .out(in));

// This is the shifer located under B
shifter SHIFTER(.in(in),
.shift(shift),
.sout(sout));


// This is the ALU located after A and B
ALU alu(.Ain(Ain),
.Bin(Bin),
.ALUop(ALUop),
.out(out),
.N(N_out),
.V(V_out),
.Z(Z_out));

// This is load C and S located after ALU
vDFFE1 C(.clk(clk), .en(loadc), .in(out), .out(datapath_out));
vDFFE3 S(.clk(clk), .en(loads), .N_out(N_out), .V_out(V_out), .Z_out(Z_out), .N(N), .V(V), .Z(Z));


// This is the second block: "Combinational logic block". Anything related to combinational will be put here

// This is the [modified] selecter for data_in
always @(*) begin
  if (vsel == 2'b00)
    data_in = datapath_out;
  if (vsel == 2'b01)
    data_in = {8'b0, PC}; // for now this is zero
  if (vsel == 2'b10)
    data_in = sximm8;
  if (vsel == 2'b11)
    data_in = mdata; // for now this is zero
end


//Multiplexer asel and bsel
assign Ain = asel ? 16'b0000000000000000 : out_a;
assign Bin = bsel ? sximm5 : sout;

endmodule


// This instatiates a register with 16 bit data
module vDFFE1(clk, en, in, out) ;
  parameter n = 16;  // width
  input clk, en ;
  input  [n-1:0] in ;
  output [n-1:0] out ;
  reg    [n-1:0] out ;
  wire   [n-1:0] next_out ;

  // Prints "in" or "out" depending on en
  assign next_out = en ? in : out;

  always_ff @(posedge clk)
    out = next_out;  
endmodule

// This instantiates a register with 1 bit data (no parameter needed)
module vDFFE2(clk, en, in, out) ;
  input clk, en;
  input  in; 
  output  out;
  reg out;
  wire   next_out ;

  // Prints "in" or "out" depending on en
  assign next_out = en ? in : out;

  always_ff @(posedge clk)
    out = next_out;  
endmodule

// This is a new register added in lab 6, which is 3 bits
module vDFFE3(clk, en, N_out, V_out, Z_out, N, V, Z) ;
  input clk, en, N_out, V_out, Z_out;
  output reg N, V, Z;
  reg   nextN_out ;
  reg   nextV_out ;
  reg   nextZ_out ;

  // Prints "in" or "out" depending on en
  assign nextN_out = en ? N_out : N;
  assign nextV_out = en ? V_out : V;
  assign nextZ_out = en ? Z_out : Z;


  always_ff @(posedge clk) begin
    N = nextN_out;  
    V = nextV_out;
    Z = nextZ_out;

  end
endmodule
             
