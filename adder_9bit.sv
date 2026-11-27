module adder_9bit (
    input logic [8:0] a,
    input logic [8:0] b, 
    input logic cin, 
    output logic [8:0] sum,
    output logic cout
);

logic [9:0] c;
always_comb begin
    c[0] = cin;

    for (int i =0; i < 9; i++) begin
        sum[i] = a[i] ^ b[i] ^ c[i];
        c[i+1] = (a[i] & b[i] & ~c[i]) | (a[i] & ~b[i] & c[i]) | 
                (~a[i] & b[i] & c[i]) | (a[i] & b[i] & c[i]);
        end
        cout = c[9];
        end
endmodule


module adder_9bit_tb();
logic clk;
logic [8:0] a;
logic [8:0] b;
logic cin;
logic [8:0] sum;
logic cout;

adder_9bit dut (.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout)
);

initial begin
clk = 0;
end
always begin
    #10 clk = ~clk;
end

    initial begin
        // addition with 1 input being 0
        a = 9'd100; 
        b = 9'd0; 
        cin = 0;
        @(posedge clk);
        @(posedge clk);


        // equal to 511
        a = 9'd500; 
        b = 9'd11; 
        cin = 0;
        @(posedge clk);

        @(posedge clk);


        // should be 0
        a = 9'b111111111; 
        b = 9'b000000001; 
        cin = 0;
        @(posedge clk);
        @(posedge clk);


        // should be 88 because of unsigned overflow
        a = 9'd400; 
        b = 9'd200; 
        cin = 0;
        @(posedge clk);
        @(posedge clk);


        // 255 + 1 = 256, 100000000, -256 signed
        a = 9'd255; 
        b = 9'd1; 
        cin = 0;
        @(posedge clk);
        @(posedge clk);

        //Negative signed overflow, -200  + -200 = +112 and cout= 1
        a = 9'd312;
        b = 9'd312;
        cin = 0;
        @(posedge clk);
        @(posedge clk);


        // carry in should make this 1.
        a = 9'd0; 
        b = 9'd0; 
        cin = 1;
        @(posedge clk);
        @(posedge clk);

        // carry in should reset this to 0 and cout should be up
        a= 9'd511;
        b = 9'd0;
        cin = 1;
        @(posedge clk);
        @(posedge clk);




        $stop;
    end

endmodule