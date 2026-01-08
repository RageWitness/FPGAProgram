//只解析 A / B，并控制发送使能与 LED 状态
module cmd_parser (
    input  wire clk,
    input  wire rst_n,
    input  wire rx_valid,
    input  wire [7:0] rx_byte,

    output reg  send_enable);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            send_enable <= 1'b0;
        end else begin
            if (rx_valid) begin
                if (rx_byte == 8'h41) begin        // 'A'
                    send_enable <= 1'b1;
                end else if (rx_byte == 8'h42) begin // 'B'
                    send_enable <= 1'b0;
                end
            end
        end
    end
endmodule
