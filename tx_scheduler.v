module tx_scheduler #(
    parameter integer CLKX_HZ = 9600
)(
    input  wire        clk_x,
    input  wire        rst_n,

    input  wire        send_enable,

    input  wire [7:0]  temp,
    input  wire [7:0]  humi,
    input  wire [15:0] dist,

    output reg         framer_start,
    input  wire        framer_ready,
    input  wire [4:0]  frame_len,
    input  wire [159:0] frame_flat,

    input  wire        tx_busy,
    output reg         send_req,
    output reg  [7:0]  send_data
);

    localparam integer HALF_SEC_CNT = (CLKX_HZ/2); // 9600/2=4800
    reg [12:0] tick_cnt;
    reg        tick_0p5s;

    reg [4:0] idx;
    reg       sending;

    // 从 frame_flat 取第 idx 个字节（case 实现，最稳）
    function [7:0] get_byte(input [4:0] i, input [159:0] f);
        begin
            case(i)
                5'd0:  get_byte = f[0*8  +: 8];
                5'd1:  get_byte = f[1*8  +: 8];
                5'd2:  get_byte = f[2*8  +: 8];
                5'd3:  get_byte = f[3*8  +: 8];
                5'd4:  get_byte = f[4*8  +: 8];
                5'd5:  get_byte = f[5*8  +: 8];
                5'd6:  get_byte = f[6*8  +: 8];
                5'd7:  get_byte = f[7*8  +: 8];
                5'd8:  get_byte = f[8*8  +: 8];
                5'd9:  get_byte = f[9*8  +: 8];
                5'd10: get_byte = f[10*8 +: 8];
                5'd11: get_byte = f[11*8 +: 8];
                5'd12: get_byte = f[12*8 +: 8];
                5'd13: get_byte = f[13*8 +: 8];
                5'd14: get_byte = f[14*8 +: 8];
                5'd15: get_byte = f[15*8 +: 8];
                5'd16: get_byte = f[16*8 +: 8];
                5'd17: get_byte = f[17*8 +: 8];
                5'd18: get_byte = f[18*8 +: 8];
                5'd19: get_byte = f[19*8 +: 8];
                default: get_byte = 8'h00;
            endcase
        end
    endfunction

    always @(posedge clk_x or negedge rst_n) begin
        if (!rst_n) begin
            tick_cnt     <= 13'd0;
            tick_0p5s    <= 1'b0;
            framer_start <= 1'b0;
            send_req     <= 1'b0;
            send_data    <= 8'd0;
            idx          <= 5'd0;
            sending      <= 1'b0;
        end else begin
            tick_0p5s    <= 1'b0;
            framer_start <= 1'b0;
            send_req     <= 1'b0;

            // 0.5s tick
            if (tick_cnt == HALF_SEC_CNT-1) begin
                tick_cnt  <= 13'd0;
                tick_0p5s <= 1'b1;
            end else begin
                tick_cnt <= tick_cnt + 1'b1;
            end

            // start frame build
            if (tick_0p5s && send_enable && !sending) begin
                framer_start <= 1'b1;
            end

            if (framer_ready) begin
                sending <= 1'b1;
                idx     <= 5'd0;
            end

            if (sending) begin
                if (!tx_busy) begin
                    if (idx < frame_len) begin
                        send_data <= get_byte(idx, frame_flat);
                        send_req  <= 1'b1; // one clk_x pulse
                        idx       <= idx + 1'b1;
                    end else begin
                        sending <= 1'b0;
                    end
                end
            end
        end
    end
endmodule
