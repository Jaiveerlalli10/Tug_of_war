module center_light (
  input logic clock, reset,
  input logic L, R, NL, NR,
  output logic lightOn
);

logic ps = 1'b1;
logic ns;

  always_comb begin
    if (ps) begin
        // stays on unless pulled left or right by a single player
        ns = ~((L & ~R) | (R & ~L));
    end else begin
        // neighbor puts teh LED back in the center
        ns = (NL & R & ~L) | (NR & L & ~R);
    end
end

    always_ff @(posedge clock) begin
        if (reset)
            ps <= 1'b1;
        else
            ps <= ns;
    end
    
    assign lightOn = ps;
    endmodule

    module center_light_tb();
    logic clock, reset;
    logic L, R, NL, NR;
    logic lightOn;

    center_light dut (
        .clock(clock), .reset(reset), .L(L), .R(R), .NL(NL), .NR(NR), .lightOn(lightOn)
        );

    always begin
        #10 clock = ~clock;
    end
    
    initial begin
        clock = 0;
        reset = 1;
        L = 0;
        R = 0;
        NL = 0;
        NR = 0;

    // TC: center lights should start on during reset
      @(posedge clock);
      @(posedge clock);
      reset = 0;

      @(posedge clock);
      @(posedge clock);

    // TC: turn off when pulled
      R = 1;
      NR = 1;
      @(posedge clock);
      R = 0;
      NR = 0;

      //TC: turn on frmo neighbor
      @(posedge clock);
      NL = 1;
      R = 1;
      @(posedge clock);
      NL = 0;
      R = 0;

      R = 1;
      @(posedge clock);
      NL = 1;
      @(posedge clock);
      @(posedge clock);
      R = 0;
      NL = 0;
      @(posedge clock);
      L = 1;
      NL = 1;
      @(posedge clock);
      reset = 1;



      //TC reset in middle check
      @(posedge clock);
      reset = 1;
      @(posedge clock);
      reset = 0;

      @(posedge clock);
      @(posedge clock);
      $stop;
  end

endmodule