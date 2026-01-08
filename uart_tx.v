//发送器设计
module uart_tx(clk_x,data_in,btn,txd,led,send_req,send_data,tx_busy);
	input clk_x;
	input [7:0] data_in;
	input [1:0] btn;
       input send_req;      //**外部请求：打一拍表示“发送 send_data”
       input [7:0]  send_data;     //**外部要发送的字节
       output reg txd;
       output tx_busy;       //**发送忙：非idle表示忙
       output reg [7:0] led;

	reg [10:0] clk_x_cnt=0;
	reg [7:0] data_in_buf;
	reg[1:0] btn_out0,btn_out1,btn_down;
	parameter idle=5'b00000,
	            start=5'b00001,
	            b0=5'b00011,
	            b1=5'b00010,
	            b2=5'b00110,
	            b3=5'b00111,
	            b4=5'b00101,
	            b5=5'b00100,
	            b6=5'b01100,
	            b7=5'b01101,
	            check=5'b01111,
	            stop=5'b01110;	
	reg [4:0] present_state=idle;
	assign tx_busy = (present_state != idle);//**

	always @ (posedge clk_x)
	begin
    	btn_out0<=btn;
		btn_out1<=btn_out0;
              btn_down <= (~btn_out0) & btn_out1;
	end	
		
	always @ (posedge clk_x)
	 begin 
	   led[4:0]<=present_state;//将状态信息送LED显示
	 if (btn_down[0]) //如果KEY0按下，复位
	    begin
	       present_state <= idle;     
	       led[5] <= 0;	//指示空闲状态       
	       clk_x_cnt <= 'd0;
	       txd<= 1; 
	    end
	    else
	    begin
            led[5] <= 0; //指示开始发送数据
            case(present_state)
                            idle: begin
                            txd <= 1'b1;

                            if (send_req) begin
                                   data_in_buf   <= send_data;
                                   present_state <= start;
                            end else if (btn_down[1]) begin
                                   data_in_buf   <= data_in;
                                   present_state <= start;
                            end else begin
                                   present_state <= idle;
                            end
                            end

                        start:    begin
                        	        led[5] <= 1; //指示正在发送数据
                                    txd <= 'd0;  //发送起始位  
                                    present_state <= b0;
                                end                  
                        b0:    begin
                                            txd <= data_in_buf[0];  //发送位0 
                                            present_state <= b1;
                               end
                        b1:    begin
                                           txd <= data_in_buf[1];  //发送位1
                                           present_state <= b2;
                               end
                        b2:    begin
                                           txd <= data_in_buf[2]; //发送位2
                                           present_state <= b3;
                               end
                        b3:    begin
                                           txd <= data_in_buf[3]; //发送位3
                                           present_state <= b4;
                               end
                        b4:    begin
                                            txd <= data_in_buf[4]; //发送位4
                                            present_state <= b5;
                              end
                       b5:    begin
                                          txd <= data_in_buf[5];  //发送位5
                                          present_state <= b6;
                              end
                       b6:    begin
                                          txd <= data_in_buf[6];  //发送位6
                                          present_state <= b7;
                              end
                       b7:    begin
                                          txd <= data_in_buf[7]; //发送位7
                                          present_state <= check;
                              end                                     
                        check:    begin   //发送偶校验位
                                   txd <= data_in_buf[7]^data_in_buf[6]^data_in_buf[5]^data_in_buf[4]^
                                          data_in_buf[3]^data_in_buf[2]^data_in_buf[1]^data_in_buf[0];

                                   end                                       
                        stop:    begin                                                                    
                                     txd <= 'd1; //发送停止位
                                     led[5] <= 0; //指示发送数据完成
                                     present_state <=idle; //回到空闲态
                                end
                   endcase    	           
	    end
     end
endmodule													
