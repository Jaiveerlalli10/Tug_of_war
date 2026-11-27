module normal_light (
    input  logic clock, reset,
    
  // L - True when left key (KEY[3]) is pressed
  // R - True when right key (KEY[0]) is pressed
  // NL - True when the light to the left of this one is ON
  // NR - True when the light on the right of this one is ON
  input logic L, R, NL, NR,

  // lightOn – True when this normal light should be ON/lit
  output logic lightOn
);

    logic ps = 1'b0;
    logic ns;

    always_comb begin
        if (ps) begin
            // stays ON unless pulled away to a neighbor
            ns = ~((L & ~R) | (R & ~L));
        end else begin
            // turns ON if a neighbor passes the light over
            ns = (NR & L & ~R) | (NL & R & ~L);
        end
    end

    always_ff @(posedge clock) begin
        if (reset)
            ps <= 1'b0;
        else
            ps <= ns;
    end

    assign lightOn = ps;

endmodule



module normal_light_tb();
  logic clock, reset;
  logic L, R, NL, NR;
  logic lightOn;

  // YOUR CODE GOES HERE

  normal_light dut (.clock(clock), .reset(reset), .L(L), 
      .R(R), .NL(NL), .NR(NR), .lightOn(lightOn));

  always begin
    #10 clock = ~clock;
  end
  
  initial begin
  clock = 0;
  reset = 1;
  L = 0;
   R= 0;
   NL = 0;
   NR = 0;

  // TC: holding reset should turn light off
   @(posedge clock);
   @(posedge clock);
    reset = 0;

  //TC: turnring on from left neighbor
   @(posedge clock);
   @(posedge clock);
  NL = 1;
   R = 1;
   @(posedge clock);
NL = 0;
R = 0;
   @(posedge clock);

  // TC: holding state stability check
   @(posedge clock);
   @(posedge clock);
  // light should stay on here

  // TC: turn off / pulled away
  R = 1;
  NR = 1;
   @(posedge clock);
R = 0;
NR = 0;
   @(posedge clock);

  // TC: random inputs while off
  L = 1;
  @(posedge clock);
  L = 0;
  @(posedge clock);

  //clearing inputs
  L = 0;
  R = 0;
  NL = 0;
  NR = 0;

  // pressing a button without its neighbor lit
   @(posedge clock);
   R = 1;
   @(posedge clock);
   R = 0;

  // light should move to the left
   @(posedge clock);
    R = 1;
    NR = 1;
    @(posedge clock);

  // light should be off
   @(posedge clock);
    R = 0; 
    NR = 0;

  // light turning on from right neighbor
   @(posedge clock);
    NR = 1;
    L = 1;
    @(posedge clock);
    NR = 0;
    L = 0;

   @(posedge clock);
   @(posedge clock);
   @(posedge clock);
    reset = 1;
   @(posedge clock);
   @(posedge clock);


$stop;
end

endmodule