module shifter(in,shift,sout);
    // Initializing the inputs for the Shifter Unit
    input [15:0] in;
    input [1:0] shift;
    output reg [15:0] sout;
    
    // Only block: Combinational logic only, shifts according to shift input
    always_comb begin
        case (shift)
            // No change to original
            2'b00:
                sout[15:0] = in[15:0];
            
            //Shift to the left
            2'b01: begin
                sout[15:1] = in[14:0];
                sout[0] = 1'b0;
            end
            
            //Shift to the right
            2'b10: begin
                sout[14:0] = in[15:1];
                sout[15] = 1'b0;
            end
            
            //Shift to the right and MSB is in[15]
            2'b11: begin
                sout[14:0] = in[15:1];
                sout[15] = in[15];
            end
            default: sout[15:0] = 16'b1101010101010101; //just in case anything goes wrong
        endcase
    end
endmodule
