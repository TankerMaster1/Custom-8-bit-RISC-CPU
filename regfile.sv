// DEFINE VARIABLES:

`define empty 8'b00000000
`define one   8'b00000001
`define two   8'b00000010
`define three 8'b00000100
`define four  8'b00001000
`define five  8'b00010000
`define six   8'b00100000
`define seven 8'b01000000
`define eight 8'b10000000



module regfile(data_in,writenum,write,readnum,clk,data_out);
    //external inputs and outputs
    input [15:0] data_in;
    input [2:0] writenum, readnum;
    input write, clk;           
    output reg [15:0] data_out;
    
    
    // "internal" regs
    reg [7:0] writewire;                        // readwire and writewire are one hot mux wires
    reg [7:0] readwire;
    reg [15:0] R0, R1, R2, R3, R4, R5, R6, R7;  // Storage registers


    //This is the first block: The decoder of writenum
    always @(*) begin
        // "upper" decoder for the write numbers, will only switch if write is on
        case(writenum)
                3'b000: writewire = `one;       // writewire is assigned a one hot assignment
                3'b001: writewire = `two;
                3'b010: writewire = `three;
                3'b011: writewire = `four;
                3'b100: writewire = `five;
                3'b101: writewire = `six;
                3'b110: writewire = `seven;
                3'b111: writewire = `eight;
                default: writewire = `empty;
        endcase       


        //lower decoder used to read numbers, nothing else is needed to be on
        case(readnum)
            3'b000: readwire = `one;           // readwire is assigned a one hot assignment
            3'b001: readwire = `two;
            3'b010: readwire = `three;
            3'b011: readwire = `four;
            3'b100: readwire = `five;
            3'b101: readwire = `six;
            3'b110: readwire = `seven;
            3'b111: readwire = `eight;
            default: readwire = `empty;
        endcase

        //This is the call case: output will call whatever is called from readwire
        case(readwire)
            `one: data_out = R0;
            `two: data_out = R1;
            `three: data_out = R2;
            `four: data_out = R3;
            `five: data_out = R4;
            `six: data_out = R5;
            `seven: data_out = R6;
            `eight: data_out = R7;
            default: data_out = 16'b0000000000000000;

        endcase
    end

    //This is the second block: The clock/sequential input function
    always @(posedge clk ) begin
        
        // Only turns on if write is on, this is the mux output
        if (write && writewire ==`one)
         R0 = data_in;
        if (write && writewire ==`two)
         R1 = data_in;
        if (write && writewire ==`three)
         R2 = data_in;
        if (write && writewire ==`four)
         R3 = data_in;
        if (write && writewire ==`five)
         R4 = data_in;
        if (write && writewire ==`six)
         R5 = data_in;
        if (write && writewire ==`seven)
         R6 = data_in;
        if (write && writewire ==`eight)
         R7 = data_in;
         
    end

endmodule