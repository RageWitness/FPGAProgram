//0.5 秒节拍（基于 50MHz）
module tick_0p5s (
    input  wire clk_50m,
    input  wire rst_n,
    output reg  tick
);
    // 0.5s = 25,000,000 cycles @ 50MHz
    localparam integer HALF_SEC_CNT = 25_000_000;
    reg [24:0] cnt; // enough for 25,000,000

    always @(posedge clk_50m or negedge rst_n) begin
        if (!rst_n) begin
            cnt  <= 25'd0;
            tick <= 1'b0;
        end else begin
            tick <= 1'b0;
            if (cnt == HALF_SEC_CNT-1) begin
                cnt  <= 25'd0;
                tick <= 1'b1; // one-cycle pulse
            end else begin
                cnt <= cnt + 1'b1;
            end
        end
    end
endmodule
