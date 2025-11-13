// Define M values
`define MREAD  2'b01
`define MWRITE 2'b11

module lab7_top(KEY,SW,LEDR,HEX0,HEX1,HEX2,HEX3,HEX4,HEX5);
    input [3:0] KEY;
    input [9:0] SW;
    output [9:0] LEDR;
    output [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;

    wire [15:0] write_data, read_data;
    wire [8:0]  mem_addr;
    wire [1:0] mem_cmd;
    wire [15:0] dout;

    RAM MEM(.clk(~KEY[0]),.read_address(mem_addr[7:0]),.write_address(mem_addr[7:0]),.write(write),.din(write_data),.dout(dout));

    cpu CPU(.clk(~KEY[0]),.reset(~KEY[1]), .read_data(read_data), .mem_cmd(mem_cmd), .mem_addr(mem_addr), .write_data(write_data));
// STAGE 1:
    // write wire

    assign write = (`MWRITE == mem_cmd) ? 1'b1 : 1'b0;

    // equality comparators:
    wire rwire;
    wire msel;
    assign rwire = (`MREAD == mem_cmd) ? 1'b1 : 1'b0;
    assign msel = (1'b0 == mem_addr[8]) ? 1'b1 : 1'b0;

    // other wires:
    //assign read_address =  mem_addr[7:0];

    // tri-state driver:
    assign read_data = (rwire && msel) ? dout : {16{1'bz}};

// STAGE 3:
    //assign write_address =  mem_addr[7:0];

    // equality comparator:
    wire wwire;
    assign wwire = (`MWRITE == msel) ? 1'b1 : 1'b0;



endmodule


module RAM(clk,read_address,write_address,write,din,dout);
    parameter data_width = 16;
    parameter addr_width = 8;
    parameter filename = "data.txt";
    input clk;
    input [addr_width-1:0] read_address, write_address;
    input write;
    input [data_width-1:0] din;
    output [data_width-1:0] dout;
    reg [data_width-1:0] dout;
    reg [data_width-1:0] mem [2**addr_width-1:0];
    initial $readmemb(filename, mem);
    always @ (posedge clk) begin
    if (write)
    mem[write_address] <= din;
    dout <= mem[read_address]; // dout doesn't get din in this clock cycle
    // (this is due to Verilog non-blocking assignment "<=")
    end

endmodule


// This instatiates a register with 16 bit data
module vDFFE1234(clk, en, in, out) ;
  parameter n = 8;  // width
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