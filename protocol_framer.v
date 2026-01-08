module protocol_framer (
    input  wire        clk,
    input  wire        rst_n,

    input  wire        start,
    input  wire [7:0]  temp,
    input  wire [7:0]  humi,
    input  wire [15:0] dist,

    output reg         ready,
    output reg [159:0] frame_flat,  // 20 bytes packed
    output reg [4:0]   frame_len
);

    function [7:0] to_ascii_digit(input [3:0] d);
        begin
            to_ascii_digit = 8'd48 + d;
        end
    endfunction

    // 简化：把数字拆十进制（综合OK，资源略多但实验足够）
    reg [7:0]  t_clip, h_clip;
    reg [15:0] d_clip;
    reg [3:0]  t_tens, t_ones, h_tens, h_ones;
    reg [3:0]  d_thou, d_hund, d_tens, d_ones;

    // 写一个便捷任务：往 frame_flat 的第 idx 个字节写值
    task set_byte(input integer idx, input [7:0] v);
        begin
            frame_flat[idx*8 +: 8] = v;
        end
    endtask

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ready     <= 1'b0;
            frame_len <= 5'd0;
            frame_flat<= 160'd0;
        end else begin
            ready <= 1'b0;
            if (start) begin
                // clip
                t_clip = (temp > 8'd99) ? 8'd99 : temp;
                h_clip = (humi > 8'd99) ? 8'd99 : humi;
                d_clip = (dist > 16'd9999) ? 16'd9999 : dist;

                // split
                t_tens = t_clip / 10;  t_ones = t_clip % 10;
                h_tens = h_clip / 10;  h_ones = h_clip % 10;

                d_thou = d_clip / 1000;
                d_hund = (d_clip % 1000) / 100;
                d_tens = (d_clip % 100) / 10;
                d_ones = d_clip % 10;

                // build "T=tt,H=hh,D=dddd\r\n" => 18 bytes
                frame_flat = 160'd0;

                set_byte(0, "T");
                set_byte(1, "=");
                set_byte(2, to_ascii_digit(t_tens));
                set_byte(3, to_ascii_digit(t_ones));
                set_byte(4, ",");
                set_byte(5, "H");
                set_byte(6, "=");
                set_byte(7, to_ascii_digit(h_tens));
                set_byte(8, to_ascii_digit(h_ones));
                set_byte(9, ",");
                set_byte(10,"D");
                set_byte(11,"=");
                set_byte(12,to_ascii_digit(d_thou));
                set_byte(13,to_ascii_digit(d_hund));
                set_byte(14,to_ascii_digit(d_tens));
                set_byte(15,to_ascii_digit(d_ones));
                set_byte(16,8'h0D);
                set_byte(17,8'h0A);

                frame_len <= 5'd18;
                ready     <= 1'b1;
            end
        end
    end
endmodule
