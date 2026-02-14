module switching_gears (
  input clk,
  input reset,
  
  //incoming interface
  input [15:0] data_i,
  input        data_valid_i,
  output        ready_o,

  //outgoing interface
  output [19:0] data_o,
  output         data_valid_o,
  input         ready_i  
);



endmodule