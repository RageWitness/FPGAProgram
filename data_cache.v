//缓存最新数据 + 状态位
module data_cache (
    input  wire clk,
    input  wire rst_n,

    input  wire        dht_valid,
    input  wire [7:0]  temp_in,
    input  wire [7:0]  humi_in,

    input  wire        dist_valid,
    input  wire [15:0] dist_in,

    output reg  [7:0]  temp,
    output reg  [7:0]  humi,
    output reg  [15:0] dist
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            temp <= 8'd0;
            humi <= 8'd0;
            dist <= 16'd0;
        end else begin
            if (dht_valid) begin
                temp <= temp_in;
                humi <= humi_in;
            end
            if (dist_valid) begin
                dist <= dist_in;
            end
        end
    end
endmodule
