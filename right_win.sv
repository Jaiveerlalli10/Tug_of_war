module right_win (
    input  logic clk,
    input  logic reset,
    input  logic led1,
    input  logic L,
    input  logic R,
    output logic win = 1'b0
);
    //right player wins when led1 and R is pressed, and L is not pressed
    always_ff @(posedge clk) begin
        if (reset) begin
            win <= 1'b0;
        end else begin
            win <= led1 && R && !L;
        end
    end
endmodule



module right_win_tb();
    logic clk;
    logic reset;
    logic led1;
    logic L;
    logic R;
    logic win;

    right_win dut (.clk(clk), .reset(reset), .led1(led1), .L(L), .R(R), .win(win)
    );

    always #10 clk = ~clk;

    initial begin
        // reset state 
        clk = 1'b0;
        reset = 1'b1;
        led1 = 1'b1;
        L = 1'b0;
        R = 1'b1;
        @(posedge clk);

        // win should be 0 after release reset
        reset = 1'b0;
        led1  = 1'b0;
        L = 1'b0;
        R = 1'b0;
        @(posedge clk);

        // R is pressed away, win should still be 0
        led1 = 1'b0;
        L = 1'b0;
        R = 1'b1;
        @(posedge clk);

        // not pressing while led1 is on
        led1 = 1'b1;
        L = 1'b0;
        R = 1'b0;
        @(posedge clk);

        // L is pressed, win should still be 0
        led1 = 1'b1;
        L = 1'b1;
        R = 1'b0;
        @(posedge clk);

        // win should go to 1
        led1 = 1'b1;
        L = 1'b0;
        R = 1'b1;
        @(posedge clk);

        // should go to 0 after
        led1 = 1'b0;
        L = 1'b0;
        R = 1'b0;
        @(posedge clk);

        // pressing while reset is on
        led1 = 1'b1;
        L = 1'b1;
        R = 1'b1;
        @(posedge clk);

        // win, reset, should go back to 0
        led1 = 1'b1;
        L = 1'b0;
        R = 1'b1;
        @(posedge clk);
        reset = 1'b1;
        @(posedge clk);
        reset = 1'b0;
        led1  = 1'b0;
        R = 1'b0;
        @(posedge clk);

        // win should be on after reset
        R= 1'b1;
        led1 = 1'b1;
        L = 1'b0;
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