module hcsr04_driver #(
    parameter [15:0] D0 = 16'd123,  // cm or mm you choose
    parameter [15:0] D1 = 16'd130,
    parameter [15:0] D2 = 16'd118,
    parameter [15:0] D3 = 16'd140
)(
    input  wire clk,
    input  wire rst_n,
    input  wire tick,
    output reg  [15:0] distance,
    output reg         valid
);
    reg [1:0] idx;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idx      <= 2'd0;
            distance <= D0;
            valid    <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (tick) begin
                idx <= idx + 1'b1;
                case (idx)
                    2'd0: distance <= D0;
                    2'd1: distance <= D1;
                    2'd2: distance <= D2;
                    2'd3: distance <= D3;
                endcase
                valid <= 1'b1;
            end
        end
    end
endmodule
