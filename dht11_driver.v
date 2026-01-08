module dht11_driver #(
    parameter [7:0] T0 = 8'd25,  H0 = 8'd60,
    parameter [7:0] T1 = 8'd26,  H1 = 8'd58,
    parameter [7:0] T2 = 8'd24,  H2 = 8'd62,
    parameter [7:0] T3 = 8'd27,  H3 = 8'd55
)(
    input  wire clk,
    input  wire rst_n,
    input  wire tick,          // 0.5s tick
    output reg  [7:0] temp,
    output reg  [7:0] humi,
    output reg        valid
);
    reg [1:0] idx;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idx   <= 2'd0;
            temp  <= T0;
            humi  <= H0;
            valid <= 1'b0;
        end else begin
            valid <= 1'b0;
            if (tick) begin
                idx <= idx + 1'b1;
                case (idx)
                    2'd0: begin temp <= T0; humi <= H0; end
                    2'd1: begin temp <= T1; humi <= H1; end
                    2'd2: begin temp <= T2; humi <= H2; end
                    2'd3: begin temp <= T3; humi <= H3; end
                endcase
                valid <= 1'b1;
            end
        end
    end
endmodule
