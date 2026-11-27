module synch (
    input  logic clk, 
    input  logic reset, 
    input  logic in, 
    output logic out = 1'b0
);

    logic mid = 1'b0;

    // flip flops
    always_ff @(posedge clk) begin
        if (reset) begin
            mid <= 1'b0;
            out <= 1'b0;
        end else begin
            mid <= in;
            out <= mid;
        end
    end

endmodule

module synch_tb();
    logic clk = 0;
    logic reset = 1;
    logic in = 0;
    logic out;

    synch dut (.clk(clk), .reset(reset), .in(in), .out(out)
    );
        
    always begin
        #10 clk = ~clk;
    end

    initial begin
        // TC: hold reset active, verify output is 0
        @(posedge clk);
        @(posedge clk);
        reset = 0;

        // TC: wait for 2 clock cyclyes and should see out after
        @(posedge clk);
        in = 1;
        
        @(posedge clk); 
        @(posedge clk);

        // TC: turn input off
        @(posedge clk);
        in = 0;

        @(posedge clk);
        @(posedge clk);

        //TC: test reset
        @(posedge clk);
        in = 1;
        @(posedge clk);
        reset = 1;
        @(posedge clk);
        reset = 0;

        @(posedge clk);
        @(posedge clk);

        //TC: in/out
        @(posedge clk);
        in = 1;
        @(posedge clk);
        in = 0;
        
        @(posedge clk);
        @(posedge clk);
        in = 1;
    
        @(posedge clk);
        @(posedge clk);
        in = 0;
        @(posedge clk);


        $stop;
    end

endmodule