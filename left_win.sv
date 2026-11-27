module left_win (
    input  logic clk,
    input  logic reset,
    input  logic led9,
    input  logic L,
    input  logic R,
    output logic win = 1'b0
);
    /// left win when led 9 and L is pressed and R is not pressed
    always_ff @(posedge clk) begin
        if (reset) begin
            win <= 1'b0;
        end else begin
            win <= led9 && L && !R;
        end
    end
endmodule





module left_win_tb();
    logic clk;
    logic reset;
    logic led9;
    logic L;
    logic R;
    logic win;

    left_win dut (.clk(clk), .reset(reset), .led9(led9), .L(L), .R(R), .win(win)
    );

    always #10 clk = ~clk;

    initial begin
        // reset state 
        clk= 1'b0;
        reset = 1'b1;
        led9  = 1'b1;
        L = 1'b1;
        R = 1'b0;
        @(posedge clk);

        // win should be 0 after release reset
        reset = 1'b0;
        led9 = 1'b0;
        L = 1'b0;
        R = 1'b0;
        @(posedge clk);

        // L is pressed away, win should still eb 0
        led9 = 1'b0;
         L = 1'b1; 
         R = 1'b0;
        @(posedge clk);

        // not pressing while led9 is on
        led9 = 1'b1; 
        L = 1'b0; 
        R = 1'b0;
        @(posedge clk);

        // R is pressed, win should still be 0
        led9 = 1'b1; 
        L = 1'b0; 
        R = 1'b1;
        @(posedge clk);

        //win should go to 1
        led9 = 1'b1; 
        L = 1'b1; 
        R = 1'b0;
        @(posedge clk);

        // should go to 0 after
        led9 = 1'b0; 
        L = 1'b0; 
        R = 1'b0;
        @(posedge clk);

        // pressing while reset is on
        led9 = 1'b1; 
        L = 1'b1; 
        R = 1'b1;
        @(posedge clk);

        // win, reset, should go back to 0
        led9 = 1'b1; 
        L = 1'b1; 
        R = 1'b0;
        @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        @(posedge clk);

        reset = 1'b0;
        L = 1'b0;
        led9 = 1'b0;
        reset = 1'b0;
        @(posedge clk);

        // win should be on after reset
        L= 1'b1;
        led9 = 1'b1;
        @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        @(posedge clk);
        reset = 1'b0;
        @(posedge clk);
        @(posedge clk);




        $stop;
    end
endmodule