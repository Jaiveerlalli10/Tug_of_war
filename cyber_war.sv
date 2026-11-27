module cyber_war (
    input logic CLOCK_50,
    input logic [3:0] KEY,
    input logic [9:0] SW,
    output logic [9:1] LEDR,
    output logic [6:0] HEX0,
    output logic [6:0] HEX1
);

logic [31:0] divided_clocks;
logic clk;
logic reset;
logic [8:0] lfsr_q;
logic [8:0] adder_sum;
logic cyber_cout;
logic L;
logic R_raw;
logic sync_r;
logic R;
logic left_win;
logic right_win;
logic round_reset;

assign round_reset = reset | left_win | right_win;

assign reset = SW[9];

clock_divider clk_div (
    .clock(CLOCK_50), .divided_clocks(divided_clocks)
);

assign clk = divided_clocks[20];

// LEFT PLAYER INPUT MODULES
lfsr_9bit lfsr(
    .clk(clk), .reset(reset), .q(lfsr_q)
);

adder_9bit cyber_add(
    .a(SW[8:0]), .b(lfsr_q), .cin(1'b0), .sum(adder_sum), .cout(cyber_cout)
);

assign L = cyber_cout;


//

// RIGHT PLAYER INPUT MODULES
// inverted because active low
assign R_raw = ~KEY[0];

synch synch_right(
    .clk(clk), .reset(reset), .in(R_raw), .out(sync_r)
);

pulse pulse_right(
    .clk(clk), .reset(reset), .in(sync_r), .out(R)
);
//


 // playfield lights section
    normal_light light_9 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(1'b0), .NR(LEDR[8]), .lightOn(LEDR[9])
    );
    normal_light light_8 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[9]), .NR(LEDR[7]), .lightOn(LEDR[8])
    );

    normal_light light_7 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[8]), .NR(LEDR[6]), .lightOn(LEDR[7])
    );
    normal_light light_6 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[7]), .NR(LEDR[5]), .lightOn(LEDR[6])
    );
    center_light center  (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[6]), .NR(LEDR[4]), .lightOn(LEDR[5])
    );

    normal_light light_4 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[5]), .NR(LEDR[3]), .lightOn(LEDR[4])
    );
    normal_light light_3 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[4]), .NR(LEDR[2]), .lightOn(LEDR[3])
    );
    normal_light light_2 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[3]), .NR(LEDR[1]), .lightOn(LEDR[2])
    );
    normal_light light_1 (.clock(clk), .reset(round_reset), .L(L), .R(R), .NL(LEDR[2]), .NR(1'b0), .lightOn(LEDR[1])
    );
    // WIN CONDITION MODULES
    left_win l_win (
        .clk(clk), .reset(round_reset), .led9(LEDR[9]), .L(L), .R(R), .win(left_win)

    );

    right_win r_win (
        .clk(clk), .reset(round_reset), .led1(LEDR[1]), .L(L), .R(R), .win(right_win)
    );
    //Hex displays

    counter_3bit left_score (
        .clk(clk), .reset(reset), .inc(left_win), .HEX(HEX1)
    );

    counter_3bit right_score (
        .clk(clk), .reset(reset), .inc(right_win), .HEX(HEX0)
    );
    

endmodule

module cyber_war_tb();
logic CLOCK_50;
logic clk;
logic [3:0] KEY;
logic [9:0] SW;
logic [9:1] LEDR;
logic [6:0] HEX0;
logic [6:0] HEX1;

cyber_war dut (
    .CLOCK_50(CLOCK_50), .KEY(KEY), .SW(SW), .LEDR(LEDR), .HEX0(HEX0), .HEX1(HEX1)
);

always begin
    #10 CLOCK_50 = ~CLOCK_50;
end

always begin
    #10 clk = ~clk;
end

initial begin
    CLOCK_50 = 1'b0;
    clk = 1'b0;
    KEY = 4'b1111;
    SW = 10'b0000000000;
    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);

    //reset
    SW[9] = 1'b0;
    @(posedge clk);
    @(posedge clk);

    // holding right player down should only be 1 input
    KEY[0] = 1'b0;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    KEY[0] = 1'b1;

    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);

    // pressing both buttons at the same time should not move the lights
    SW[8:0] = 9'd100;
    KEY[0] = 1'b0;
    @(posedge clk);
    SW[8:0] = 9'b000000000;
    KEY[0] = 1'b1;
    @(posedge clk);
    @(posedge clk);




    

    // right player win
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    
    
    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);
    @(posedge clk);




    // left player win and hex showing proper wins
    SW[8:0] = 9'b111111111;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);


    SW[8:0] = 9'b000000000;
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);
    @(posedge clk);


    // battle, right player win
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);

    SW[8:0] = 9'b001011010;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk); 
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);


    @(posedge clk);
    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);

    // mid game reset
    KEY[0] = 1'b0;
    @(posedge clk);
    SW[8:0] = 9'b001010100;
    @(posedge clk);
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;

    @(posedge clk);
    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    // inputs shouldnt have an effect while reset is on
    KEY[0] = 1'b0;
    @(posedge clk);
    KEY[0] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);
    @(posedge clk);


    // CHECKING DIFFICULTY
    SW[8:0] = 9'd10;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);




    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);

    SW[8:0] = 9'd300;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);




    SW[9] = 1'b1;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);

    SW[9] = 1'b0;
    @(posedge clk);

    SW[8:0] = 9'd511;
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    @(posedge clk);




    SW[9] = 1'b1;
    @(posedge clk);
    SW[9] = 1'b0;
    @(posedge clk);

    $stop;



end
endmodule




