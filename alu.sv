// Defines for binary actions
`define add 2'b00
`define sub 2'b01
`define and 2'b10
`define not 2'b11

module ALU(Ain,Bin,ALUop,out,N, V, Z);
    
    // Inputs and outputs are written here
    input [15:0] Ain, Bin;
    input [1:0] ALUop;
    output reg [15:0] out;
    output reg N, V, Z;

    // Runs combinations outputs based on the input of ALUop "ALU operator", whilst checking Z, which is 1 when it is all zero
    always_comb begin
        case(ALUop)

            // ADDS A and B
            `add: begin
                out = Ain + Bin;
                N = 1'b0;
                V = 1'b0;
                Z = 1'b0;
            

            end

            // SUBS B from A
            `sub: begin 
                out = Ain - Bin;

                if((Ain[15] == 1'b1 & Bin[15] == 1'b1 & out[15] == 1'b0 )| (Ain[15] == 1'b0 & Bin[15] == 1'b0 & out[15] == 1'b1) ) 
                    V = 1'b1;
                else
                    V = 1'b0;
            
                
                if(Ain - Bin == 16'b0000000000000000)
                Z = 1'b1;
                else 
                Z = 1'b0;

                if(out[15] == 1'b1 )
                N = 1'b1;
                else
                N = 1'b0;
            end

            // ANDS A and B (prints out 1 on that bit if same bits are one)
            `and: begin
                out = Ain & Bin;
                N = 1'b0;
                V = 1'b0;
                Z = 1'b0;
            end

            // NOT: reverses B
            `not: begin 
                out = ~Bin;
                N = 1'b0;
                V = 1'b0;
                Z = 1'b0;
            end 

            default: begin
                out = Ain + Bin; // Backup
                N = 1'b0;
                V = 1'b0;
                Z = 1'b0;
            end

        endcase

    end
endmodule

