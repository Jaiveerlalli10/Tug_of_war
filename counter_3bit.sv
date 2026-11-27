module counter_3bit (
    input logic clk, reset, inc,
    output logic [6:0] HEX
);

    logic [2:0] ps = 3'b000;
    logic [2:0] ns;
    always_comb begin
        if (inc) begin
            ns = ps + 3'b001;
        end else begin
            ns = ps;
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            ps <= 3'b000;
        end else begin
            ps <= ns;
        end
    end

    always_comb  begin
        case(ps)
            3'd0: HEX = 7'b1000000;
            3'd1: HEX = 7'b1111001;
            3'd2: HEX = 7'b0100100;
            3'd3: HEX = 7'b0110000;
            3'd4: HEX = 7'b0011001;
            3'd5: HEX = 7'b0010010;
            3'd6: HEX = 7'b0000010;
            3'd7: HEX = 7'b1111000;
            default : HEX = 7'b1111111;
        endcase
    end
endmodule


module counter_3bit_tb();
logic clk;
logic reset;
logic inc;
logic [6:0] HEX;
counter_3bit dut (.clk(clk),.reset(reset), .inc(inc), .HEX(HEX)
);

always begin
    #10 clk = ~clk;
end
 
 initial begin
        
        // start with reset
        clk   = 0;
        reset = 1;
        inc   = 0;
        @(posedge clk);
        @(posedge clk);

        //release reset
        reset = 0;
        @(posedge clk);
        @(posedge clk);

        // incerment up to 7
        for (int i = 0; i < 7; i++) begin
            inc = 1;
            @(posedge clk);
            inc = 0;
            @(posedge clk);
        end

        // should wrap back around to 0 after incrementing from 7
        inc = 1;
        @(posedge clk);
        inc = 0;
        @(posedge clk);

        // increment a couple times and then reset mid count
        inc = 1;
        @(posedge clk);
        inc = 0;
        @(posedge clk);
        inc = 1;
        @(posedge clk);
        inc = 0;
        @(posedge clk);

        reset = 1;
        @(posedge clk);
        @(posedge clk);

        // even when inc = 1 reset should still take us back to 0
        inc = 1;
        @(posedge clk);
        inc = 0;
        reset = 0;
        @(posedge clk);

        $stop;
    end

endmodule

