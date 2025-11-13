module cpu(clk,reset, read_data, mem_cmd, mem_addr, write_data);
    // Top level module inputs and output/regs
    input clk, reset;
    input [15:0] read_data;
    output [1:0] mem_cmd;
    output [15:0] write_data;
    output [8:0] mem_addr;
    wire N, V, Z;

// These are wires inbetween the machines, labelled accordingly
    wire [1:0] vsel, nsel, op, shift, ALUop;
    wire loada, loadb, loadc, loads, asel, bsel;
    wire [15:0] instructwire, sximm5, sximm8;
    wire [2:0] opcode, readnum, writenum;
    wire [8:0] datawrite;
// New wires for Lab 7
    wire load_ir, reset_pc, load_pc, addr_sel,  load_addr; 
    wire [8:0] data_address_out, PC;

    // This is the instruction register
    vDFFE12 IR(.clk(clk), .en(load_ir), .in(read_data), .out(instructwire));

    // This is the program counter
    Counter progcount(.clk(clk), .reset_pc(reset_pc), .load_pc(load_pc), .count(PC));

    // This is the instantiation of the instruction decoder, which can be found below.
    instructiondecoder IDC(.instructwire(instructwire), .nsel(nsel), .opcode(opcode), .op(op), .ALUop(ALUop), .shift(shift), .sximm5(sximm5), .sximm8(sximm8), .readnum(readnum), .writenum(writenum));

    // This is the instantiation of the datapath which can be found below.
    datapath DP(.clk(clk), .readnum(readnum), .vsel(vsel), .loada(loada), .loadb(loadb), .shift(shift), .asel(asel), .bsel(bsel), .ALUop(ALUop), .loadc(loadc), .loads(loads), .writenum(writenum), .write(write), .N(N), .V(V), .Z(Z), .datapath_out(write_data),
    // Below this are the new inputs, feel free to change
    .sximm5(sximm5), .sximm8(sximm8), .mdata(read_data));

    FSM CONTROLLER(.clk(clk), .reset(reset), .opcode(opcode), .op(op), .nsel(nsel), .loada(loada), .loadb(loadb), .loadc(loadc), .loads(loads), .asel(asel), .bsel(bsel), .write(write), .vsel(vsel),
    // Below are new inputs for lab 7
    .load_ir(load_ir), .load_pc(load_pc), .reset_pc(reset_pc), .addr_sel(addr_sel), .load_addr(load_addr), .mem_cmd(mem_cmd)); 

    // This is the instantiation of the Data Addresss register
    assign datawrite = write_data[8:0];
    vDFFE123 DA(.clk(clk), .en(load_addr), .in(datawrite), .out(data_address_out));


    // Address MUX
    assign mem_addr = addr_sel ? PC : data_address_out;
    
endmodule

// This is the instruction decoder, as given by Figure 8
module instructiondecoder(instructwire, nsel, opcode, op, ALUop, shift, sximm5, sximm8, readnum, writenum);
    input [15:0] instructwire;
    input [1:0] nsel;   // This can be changed, look for ways to optimize?
    output [2:0] opcode;
    output [1:0] op, ALUop, shift;
    
    //sximm8 and sximm5: these are the extended bit values
    output reg [15:0] sximm5;
    output reg [15:0] sximm8;

    //readnum and writenum: values that come from nsel MUX
    output reg [2:0] readnum, writenum;

    // direct state machine outputs
    assign opcode = instructwire[15:13];
    assign op = instructwire[12:11];

    //Other outputs:
    assign ALUop = instructwire[12:11];
    assign shift = instructwire[4:3];

// R MUX SECTION BELOW: CAN BE OPTIMIZED
    //This is what goes into the R mux, guided by nsel
    wire [2:0] rn = instructwire[10:8];
    wire [2:0] rd = instructwire[7:5];
    wire [2:0] rm = instructwire[2:0]; // this can be optimized

// imm8 and imm5: these are the bits that will get extended 
    wire [4:0] imma5 = instructwire[4:0];
    wire [7:0] imma8 = instructwire[7:0];





    // R mux:
    always @(*) begin
        case(nsel)
            2'b00: begin // If 00, then pick rn, which we can classify as option 1
                writenum = rn;
                readnum = rn;
            end
            2'b01: begin // 01, rd, option 2
                writenum = rd;
                readnum = rd;
            end
            2'b10: begin // 10, rm, option 3
                writenum = rm;
                readnum = rm;
            end
        endcase
    end



    // Sign extend procedures below:

    always@(*) begin

        if(imma5[4] == 1'b1) begin
            sximm5 = {11'b1, imma5[4:0]};
        end 

        else begin
             sximm5 = {11'b0, imma5[4:0]};
        end
    
        if(imma8[7] == 1'b1)begin 
             sximm8 = {8'b1, imma8[7:0]};
        end

        else begin
            sximm8 = {8'b0, imma8[7:0]};
        end

    end 


endmodule

module Counter(clk, reset_pc, load_pc, count) ;
    parameter n=9 ;
    input reset_pc, clk, load_pc; // reset and clock
    output reg [n-1:0] count ;
    wire [n-1:0] next_pc = reset_pc ? 0 : count + 1 ;
    vDFFE123 CNT(.clk(clk), .en(load_pc), .in(next_pc), .out(count)) ;
endmodule

//This instantiates a 9 bit register
module vDFFE123(clk, en, in, out) ;
  parameter n = 9;  // width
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


// Here is a model for a register
// This instatiates a register with 16 bit data
module vDFFE12(clk, en, in, out) ;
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

`define MREAD 2'b01
`define MWRITE 2'b11

// Definitions if all the states
`define RST 5'b00000
`define IF1 5'b00001
`define IF2 5'b00010
`define UpdatePC 5'b00011
`define decode 5'b00100
`define getA 5'b00101
`define getB 5'b00110
`define compute 5'b00111
`define loadReg 5'b01000
`define computeReg 5'b01001
`define writeReg 5'b01010
`define writeImm 5'b01011
`define compare 5'b01100
`define LDR_GETA 5'b01101
`define LDR_COMPUTE 5'b01110
`define LDR_COMPUTE2 5'b01111
`define LDR_WRITE 5'b10000
`define STR_GETA 5'b10001
`define STR_COMPUTE 5'b10010
`define STR_GETB 5'b10011
`define STR_COMPUTE2 5'b10100
`define HALT 5'b10101

// This is the Finite State Machine inspired from figure 4
module  FSM(clk, reset, opcode, op, nsel, loada, loadb, loadc, loads, asel, bsel, write, vsel,
// below this are the new inputs, feel free to change
load_ir, load_pc, reset_pc, addr_sel, load_addr, mem_cmd); 

// declaring inputs and outputs
input clk, reset;
input [2:0] opcode;
input [1:0] op;
output reg [1:0] nsel, vsel;
output reg loada, loadb, loadc, loads, write, asel, bsel;

//New outputs
output reg load_ir, load_pc, reset_pc, addr_sel, load_addr;
output reg [1:0] mem_cmd;


//present state
reg [4:0] ps;

always @(posedge clk) begin
    
    //if reset is pressed go back to initial state (wait)
    if(reset) begin
        ps <= `RST;
    end

    else begin 

        case(ps)

        // Different state changes so we can run all the arm instructions
        `RST : ps <= `IF1; 
        `IF1 : ps <= `IF2;
        `IF2 : ps <= `UpdatePC;
        `UpdatePC : ps <= `decode;
        `decode : ps <= ((opcode == 3'b110) && (op == 2'b10)) ? `writeImm : ((opcode == 3'b110) && (op == 2'b00)) ? `loadReg : (opcode == 3'b101) ? `getA : (opcode == 3'b011) ? `LDR_GETA : (opcode == 3'b100) ? `STR_GETA : (opcode == 3'b111) ?  `HALT : `IF1; // look at opcode and op value and change states accordingly
        `writeImm : ps <= `IF1; //go back to wait
        `loadReg : ps <= `computeReg; //state to load reg value
        `computeReg : ps <= `writeReg; //state to go through ALU 
        `writeReg : ps <= `IF1; // state to update reg value
        `getA :  ps <= `getB; // after getting A value get B value
        `getB : ps <=  ((op == 01)) ? `compare : `compute; // depending on op value we will go to Compare state or compute state where we ADD, AND or NOT the A and B values
        `compare : ps <= `IF1; // run CMP function
        `compute : ps <= `writeReg;  // after computing value go to write
        `LDR_GETA : ps <= `LDR_COMPUTE;
        `LDR_COMPUTE2 : ps <= `LDR_WRITE;
        `LDR_WRITE : ps <= `IF1;
        `STR_GETA : ps <= `STR_COMPUTE;
        `STR_COMPUTE : ps <= `STR_GETB;
        `STR_GETB : ps <= `STR_COMPUTE2;
        `STR_COMPUTE2 : ps <= `IF1;
        `HALT : ps <= `HALT;

        default : ps <= `RST; // default back to the initial state

        endcase

    end

end

always_comb begin 

    case(ps)

        //Initiate all values and set w to HIGH
        `RST : begin 
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b1; //
            reset_pc = 1'b1; //
            addr_sel = 1'b0;
            load_addr = 1'b0;
            mem_cmd = 2'b00;
            
        end 
        
         `IF1 : begin 
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; //
            reset_pc = 1'b0; //
            addr_sel = 1'b1; //
            load_addr = 1'b0;
            mem_cmd = `MREAD; //
            
        end 
        
         `IF2 : begin 
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b1; //
            load_pc = 1'b0;
            reset_pc = 1'b0;
            addr_sel = 1'b1;
            load_addr = 1'b0;
            mem_cmd = `MREAD;  
            
        end 
        
         `UpdatePC : begin 
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0; //
            load_pc = 1'b1; //
            reset_pc = 1'b0;
            addr_sel = 1'b0; //
            load_addr = 1'b0;
            mem_cmd = `MREAD;
            
        end 
        

        // state to view opcode and op value
        `decode : begin 
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; //
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; //
          
        end

        // write Immediate value to a register
        `writeImm : begin

            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00; // RN
            write = 1'b1; // HIGH
            vsel = 2'b10; // ITTERMIDATE VALUE INPUT
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
           

        end

        `loadReg : begin
            loada = 1'b0;
            loadb = 1'b1; //HIGH
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b10; // RM
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        

    
        end

        `computeReg : begin
            loada = 1'b0;
            loadb = 1'b0; // LOW
            loadc = 1'b1; // HIGH
            loads = 1'b0;
            asel = 1'b1; // ALL ZEROS
            bsel = 1'b0; // LOAD B value
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        

        end

        `compare : begin
            loada = 1'b0;
            loadb = 1'b0; 
            loadc = 1'b0;  
            loads = 1'b1; // ONLY STATE THAT CHANGES STATUS VALUE
            asel = 1'b0; 
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        
        end

        `writeReg : begin

            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b01; // RD
            write = 1'b1; // HIGH
            vsel = 2'b00; // LOAD OUTPUT BACK TO REGISTER
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        

          
        end

        `getA :  begin

            loada = 1'b1; // HIGH
            loadb = 1'b0; //LOW
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00; // RN
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
            

        end

        `getB : begin 
            
        
            loada = 1'b0; // LOW
            loadb = 1'b1; // HIGH
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b10; //RM
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
            

        end

        `compute :  begin


            loada = 1'b0; // LOW
            loadb = 1'b0;// LOW
            loadc = 1'b1; // HIGH
            loads = 1'b0; // LOW
            asel = 1'b0; // A value
            bsel = 1'b0; // B value
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b0; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        

        end 


        `LDR_GETA :  begin

            loada = 1'b1; // HIGH
            loadb = 1'b0; // LOW
            loadc = 1'b0; 
            loads = 1'b0;
            asel = 1'b0;  // LOAD A
            bsel = 1'b1;  // IMM 5
            nsel = 2'b00; //RN
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0;
            reset_pc = 1'b0; 
            addr_sel = 1'b1; 
            load_addr = 1'b0;
            mem_cmd = `MREAD; 


        end 


        `LDR_COMPUTE :  begin

            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b1; 
            loads = 1'b0;
            asel = 1'b0;  // LOAD A
            bsel = 1'b1;  // IMM 5
            nsel = 2'b00; 
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0;
            load_addr = 1'b1;
            mem_cmd = `MREAD; 

        end 

    
        `LDR_COMPUTE2 :  begin

            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b1; 
            loads = 1'b0;
            asel = 1'b0;  
            bsel = 1'b1;  
            nsel = 2'b00; 
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0; //
            load_addr = 1'b1; //
            mem_cmd = `MREAD; 

        end 

        `LDR_WRITE :  begin

            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b1; 
            loads = 1'b0;
            asel = 1'b0;  
            bsel = 1'b1;  
            nsel = 2'b01; // RD 
            write = 1'b1; //
            vsel = 2'b11; // mdata
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0; 
            load_addr = 1'b0; //
            mem_cmd = `MREAD; 

        end 

        `STR_GETA :  begin

            loada = 1'b1; // HIGH
            loadb = 1'b0; // LOW
            loadc = 1'b0; 
            loads = 1'b0;
            asel = 1'b0;  // LOAD A
            bsel = 1'b1;  // IMM 5
            nsel = 2'b00; //RN
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0;
            reset_pc = 1'b0; 
            addr_sel = 1'b1; 
            load_addr = 1'b0;
            mem_cmd = `MREAD; 


        end 

        `STR_COMPUTE :  begin

            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b1; // HIGH
            loads = 1'b0;
            asel = 1'b0;  // LOAD A
            bsel = 1'b1;  // IMM 5
            nsel = 2'b00; 
            write = 1'b0;
            vsel = 2'b00; 
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0; //
            load_addr = 1'b1; //
            mem_cmd = 2'b00; 

        end 

        `STR_GETB :  begin

            loada = 1'b0;  //LOW
            loadb = 1'b1;  // HIGH
            loadc = 1'b0;  //LOW
            loads = 1'b0;
            asel = 1'b0;  
            bsel = 1'b0;  
            nsel = 2'b01; //RD
            write = 1'b0;
            vsel = 2'b00; 
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0; 
            load_addr = 1'b0; //
            mem_cmd = 2'b00;

        end 

         `STR_COMPUTE2 :  begin

            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b1; // HIGH
            loads = 1'b0; 
            asel = 1'b1;  // 16'b {0}
            bsel = 1'b0;  // load B
            nsel = 2'b00; 
            write = 1'b0;
            vsel = 2'b00; 
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0; //
            load_addr = 1'b0; //
            mem_cmd = `MWRITE;

        end 


        `HALT : begin

            
            loada = 1'b0; 
            loadb = 1'b0; 
            loadc = 1'b0; 
            loads = 1'b0; 
            asel = 1'b0; 
            bsel = 1'b0; 
            nsel = 2'b00; 
            write = 1'b0;
            vsel = 2'b00; 
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0;
            addr_sel = 1'b0;
            load_addr = 1'b0;
            mem_cmd = 2'b00;

        end 
        // same as wait state
        default : begin
            loada = 1'b0;
            loadb = 1'b0;
            loadc = 1'b0;
            loads = 1'b0;
            asel = 1'b0;
            bsel = 1'b0; 
            nsel = 2'b00;
            write = 1'b0;
            vsel = 2'b00;
            load_ir = 1'b0;
            load_pc = 1'b0; 
            reset_pc = 1'b0; 
            addr_sel = 1'b1; 
            load_addr = 1'b0;
            mem_cmd = 2'b00; 
        end

    endcase

end     

endmodule
