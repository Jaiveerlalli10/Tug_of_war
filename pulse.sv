
module pulse (input logic clk, reset, in, output logic out);

  enum logic {ZERO, ONE} ps = ZERO, ns;

  assign ns = in ? ONE : ZERO;

  always_ff @(posedge clk)
    ps <= reset ? ZERO : ns;

  assign out = (ps == ZERO) & in;

endmodule

module pulse_tb();
logic clk;
logic reset;
logic in;
logic out;

pulse dut (.clk(clk), .reset(reset), .in(in), .out(out));
always begin
  #10 clk = ~clk;
end
initial begin
  clk = 0; 
  reset = 1;
   in = 0;

   //TC: testing reset 
   @(posedge clk);
   @(posedge clk);
reset =0;

    //TC: the input is 1
   @(posedge clk);
    in = 1;

  // TC: input of 1 is held down, should only get output of 1/5 in this case
    for (int i = 0; i < 5; i++) begin
      @(posedge clk);
    end

  //TC: going from ONE to ZERO should go back to ZERO state
    in = 0;
    for (int i = 0; i < 5; i++) begin
      @(posedge clk);
    end

  //TC: tapping fsat and seeing what happens
   @(posedge clk);
    in = 1;
   @(posedge clk);
   @(posedge clk);

    in = 0;
   @(posedge clk);
   @(posedge clk);

  $stop;
  end

endmodule