module switching_gears (
  input wire clk,
  input wire reset,
  
  //incoming interface
  input  wire [15:0] data_i,
  input  wire        data_valid_i,
  output wire        ready_o,

  //outgoing interface
  output wire [19:0] data_o,
  output wire        data_valid_o,
  input  wire        ready_i  
);
  
  parameter INIT  = 0,
            ONE   = 1,
            TWO   = 2,
            THREE = 3;
  
  reg [15:0] data_i_d0;
  reg [15:0] data_i_d1;
  reg [19:0] gearbox, gearbox_store;
  
  reg [6:0] bit_cnt;
  reg [1:0] shift_state;
  
  assign data_valid_o = (bit_cnt >= 20);
  assign ready_o      = (bit_cnt <= 16);
  assign data_o       = gearbox;
  
  
  always @ (posedge clk or posedge reset) begin 
    if (reset) begin 
      bit_cnt <= 0;
    end else begin 
      if (data_valid_i & ready_i & (bit_cnt >= 20)) begin 
        bit_cnt <= bit_cnt - 20;
      end else if ((~data_valid_i) & ready_i & (bit_cnt >= 20)) begin 
        bit_cnt <= bit_cnt - 20;
      end else if (data_valid_i & bit_cnt <= 16) begin 
        bit_cnt <= bit_cnt + 16;
      end else begin 
        bit_cnt <= bit_cnt;
      end
    end 
  end 
  // companion FF for bit_cnt
  always_ff @ (posedge clk or posedge reset) begin 
    if (reset) begin 
      gearbox_store <= 0;
      shift_state   <= INIT;
    end else begin 
      gearbox_store <= gearbox;
      case (shift_state)
      INIT  : shift_state <= (data_valid_o & ready_i) ? ONE   : INIT;
      ONE   : shift_state <= (data_valid_o & ready_i) ? TWO   : ONE;
      TWO   : shift_state <= (data_valid_o & ready_i) ? THREE : TWO;
      THREE : shift_state <= (data_valid_o & ready_i) ? INIT  : THREE;
      endcase
    end 
  end 
  
  always_ff @ (posedge clk or posedge reset) begin 
    if (reset) begin 
      data_i_d0 <= 0;
      data_i_d1 <= 0;
    end else begin 
      if (data_valid_i & ready_o) begin 
        data_i_d0 <= data_i;
        data_i_d1 <= data_i_d0;
      end 
    end 
  end 
  
  always_comb begin 
    if (reset) begin 
      gearbox = 0;
    end else begin 
      case (shift_state) 
      default: gearbox = gearbox_store;
      INIT  : gearbox = {data_i_d0[3:0] , data_i_d1[15:0]};
      ONE   : gearbox = {data_i_d0[7:0] , data_i_d1[15:4]};
      TWO   : gearbox = {data_i_d0[11:0], data_i_d1[15:8]};
      THREE : gearbox = {data_i_d0[15:0], data_i_d1[15:12]};
      endcase
    end 
  end 

endmodule
