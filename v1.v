module v1(
    input  wire       clk,
    input  wire [7:0]  sw,
    input  wire        key0,
    input  wire        key1,
    input  wire        rxd,
    output wire        txd,
    output wire [7:0]  led
);

    wire clk_16x;
    wire clk_x;

    // 原分频模块
    divclk u_divclk(
        .clk(clk),
        .clk_16x(clk_16x),
        .clk_x(clk_x)
    );

    // 0.5s tick
    wire tick_0p5s;
    tick_0p5s u_tick(
        .clk_50m(clk),
        .rst_n(1'b1),       // 如果你有全局复位，请接入；此处先保持一直运行
        .tick(tick_0p5s)
    );

    // UART RX
    wire [7:0] data_disp;
    wire       data_ready;
    wire       data_error;

    wire       rx_valid;
    wire [7:0] rx_byte;

    uart_rx u_rx(
        .clk_16x(clk_16x),
        .rxd(rxd),
        .data_disp(data_disp),
        .data_ready(data_ready),
        .data_error(data_error),
        .rx_valid(rx_valid),   // 新增
        .rx_byte(rx_byte)      // 新增
    );

    // cmd parser: 'A' enable send, 'B' disable
    wire send_enable;
    cmd_parser u_cmd(
        .clk(clk),
        .rst_n(1'b1),
        .rx_valid(rx_valid),
        .rx_byte(rx_byte),
        .send_enable(send_enable)
    );

    // Fake sensors update on tick
    wire [7:0]  temp_raw, humi_raw;
    wire        dht_valid;

    dht11_driver u_dht_fake(
        .clk(clk),
        .rst_n(1'b1),
        .tick(tick_0p5s),
        .temp(temp_raw),
        .humi(humi_raw),
        .valid(dht_valid)
    );

    wire [15:0] dist_raw;
    wire        dist_valid;

    hcsr04_driver u_dist_fake(
        .clk(clk),
        .rst_n(1'b1),
        .tick(tick_0p5s),
        .distance(dist_raw),
        .valid(dist_valid)
    );

    // Cache
    wire [7:0]  temp, humi;
    wire [15:0] dist;

    data_cache u_cache(
        .clk(clk),
        .rst_n(1'b1),
        .dht_valid(dht_valid),
        .temp_in(temp_raw),
        .humi_in(humi_raw),
        .dist_valid(dist_valid),
        .dist_in(dist_raw),
        .temp(temp),
        .humi(humi),
        .dist(dist)
    );

    // Framer
    wire        framer_ready;
    wire [4:0]  frame_len;
    wire [7:0]  frame [0:19];
    wire        framer_start;

    protocol_framer u_framer(
        .clk(clk_x),
        .rst_n(1'b1),
        .start(framer_start),
        .temp(temp),
        .humi(humi),
        .dist(dist),
        .ready(framer_ready),
        .frame_flat(frame_flat),
        .frame_len(frame_len)
    );

    // UART TX (modified): supports scheduler send_req/send_data
    wire tx_busy;
    wire send_req;
    wire [7:0] send_data;

    uart_tx u_tx(
        .clk_x(clk_x),
        .btn({key1, key0}),
        .data_in(sw),
        .txd(txd),
        .send_req(send_req),     // 新增
        .send_data(send_data),   // 新增
        .tx_busy(tx_busy)        // 新增
    );

    // Scheduler
    tx_scheduler u_sched(
        .clk_x(clk_x),
        .rst_n(1'b1),
        .send_enable(send_enable),
        .temp(temp),
        .humi(humi),
        .dist(dist),
        .framer_start(framer_start),
        .framer_ready(framer_ready),
        .frame_len(frame_len),
        .frame_flat(frame_flat),
        .tx_busy(tx_busy),
        .send_req(send_req),
        .send_data(send_data)
    );

    // LED policy: B -> off, A -> show last received byte
    assign led = send_enable ? data_disp : 8'b0;

endmodule
