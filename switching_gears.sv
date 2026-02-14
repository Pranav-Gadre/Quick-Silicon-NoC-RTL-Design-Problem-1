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
	
	assign data_valid_o = ready_i & (bit_cnt >= 20);
	assign ready_o      = 1;
	assign data_o       = gearbox;
	
	reg [15:0] data_i_d0;
	reg [15:0] data_i_d1;
	reg [19:0] gearbox;
	
	reg [6:0] bit_cnt;
  reg [6:0] bit_cnt_store;

	always_comb begin 
		bit_cnt = 0;
		if (data_valid_i & (~data_valid_o)) begin 
			bit_cnt = bit_cnt + 16;
		end else if ((~data_valid_i) & data_valid_o & (bit_cnt >= 20)) begin 
			bit_cnt = bit_cnt - 20;
		end else if (data_valid_i & data_valid_o) begin 
			bit_cnt = bit_cnt - 4;
		end else if ((~data_valid_i) & data_valid_o) begin 
			bit_cnt = 0;
		end else begin 
			bit_cnt = bit_cnt_store;
		end
	end 
	// companion FF for bit_cnt
	always_ff @ (posedge clk or posedge reset) begin 
		if (reset) 
			bit_cnt_store <= 0;
		else 
			bit_cnt_store <= bit_cnt;
	end 
	
	always_ff @ (posedge clk or posedge reset) begin 
		if (reset) begin 
			data_i_d0 <= 0;
			data_i_d1 <= 0;
		end else begin 
			if (data_valid_i) begin 
				data_i_d0 <= data_i;
				data_i_d1 <= data_i_d0;
			end 
		end 
	end 
	
	always_ff @ (posedge clk or posedge reset) begin 
		if (reset) begin 
			gearbox <= 0;
		end else begin 
			case (bit_cnt) 
			default: gearbox <= 20'd0;
			32 : gearbox <= {data_i_d1[15:0], data_i_d0[15:12]};
			28 : gearbox <= {data_i_d1[11:0], data_i_d0[15:8] };
			24 : gearbox <= {data_i_d1[7:0] , data_i_d0[15:4] };
			20 : gearbox <= {data_i_d1[3:0] , data_i_d0[15:0] };
			16 : gearbox <= {data_i_d0      ,  4'd0};
			12 : gearbox <= {data_i_d0[11:0],  8'd0};
			8  : gearbox <= {data_i_d0[7:0] , 12'd0};
			4  : gearbox <= {data_i_d0[3:0] , 16'd0};
			0  : gearbox <= {20'd0};
			endcase
		end 
	end 

endmodule
