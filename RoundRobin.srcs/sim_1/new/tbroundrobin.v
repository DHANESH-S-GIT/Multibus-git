`timescale 1ns / 1ps
module hclmicrotb;
 reg clk;
 reg reset;
 reg [3:0] req;
 wire [3:0] grant;
 // Instantiate DUT
 hclmicro uut (
 .clk(clk),
 .reset(reset),
 .req(req),
 .grant(grant)
 );
 // Clock generation (10ns period)
 always #5 clk = ~clk;
 initial begin
 $dumpfile("arbiter.vcd");
 $dumpvars(0, hclmicrotb);
 clk = 0;
 reset = 1;
 req = 4'b0000;
 #10 reset = 0;
 // 1. Single request
 #20 req = 4'b0001;
 #40 req = 4'b0100;
 // 2. All masters (contention)
  #40 req = 4'b1111; // should rotate M0?M1?M2?M3
 // 3. Random pattern
 #80 req = 4'b1100;
 #80 req = 4'b0011;
 //4. Fairness test
 #80 req = 4'b1000;
#80 $finish;
 end
endmodule