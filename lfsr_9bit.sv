module lfsr_9bit (
    input logic clk, 
    input logic reset, 
    output logic [8:0] q
);

logic [8:0] ps = 9'b100000001;
logic [8:0] ns;
logic feedback_bit;

always_comb begin
// TO get Random output of numbers
    feedback_bit = ~(ps[8] ^ ps[4]);
    ns = {ps[7:0], feedback_bit};
end

always_ff @(posedge clk) begin
    if (reset) begin
    // original state
        ps <= 9'b100000001;
    end else begin
    ps <= ns;
    end
end

assign q = ps;
endmodule


module lfsr_9bit_tb();
logic clk;
logic reset;
logic[8:0] q;
logic [8:0] start_state;
logic cycle_complete;
int cycle_count;
int shift_reset;
int reset_seen;

lfsr_9bit dut (.clk(clk), .reset(reset), .q(q)
);

always begin
    #10 clk = ~clk;
end

always_comb begin 
    cycle_complete = (reset == 0) && (cycle_count > 0) && (q ==start_state)
            && (shift_reset == 511) && (reset_seen == 0);
    end

    initial begin
        clk = 0;
        reset = 1;
        cycle_count = 0;
        start_state = 9'b000000000;
        reset_seen = 0;
        shift_reset = 0;

    @(posedge clk);
    @(posedge clk);
    @(posedge clk);
    start_state = q;
    reset = 0;


for (int i = 1; i < 520; i++) begin
    @(posedge clk);
    cycle_count = i;

    if (reset == 1) begin
        shift_reset = 0;
        reset_seen = 1;
    end else begin
        shift_reset = shift_reset + 1;
    end

    if (i==5) begin
    reset= 1;
    reset_seen = 1;
    shift_reset = 0;
    @(posedge clk);
    reset = 0;
    reset_seen = 0;
    end

    end
    $stop;
    end
    endmodule

