`timescale 1ns / 1ps

module baudrate(
    input  wire clk,
    input  wire reset,
    output wire rx_sample_enable,
    output wire tx_bit_enable
);

    parameter RX_MAX = 325;
    parameter TX_MAX = 5208;

    reg [8:0]  rx_cycle_count;
    reg [12:0] tx_cycle_count;

    assign rx_sample_enable = (rx_cycle_count == 0);
    assign tx_bit_enable    = (tx_cycle_count == 0);

    always @(posedge clk) begin
        if (reset || rx_cycle_count >= RX_MAX - 1)
            rx_cycle_count <= 0;
        else
            rx_cycle_count <= rx_cycle_count + 1;
    end

    always @(posedge clk) begin
        if (reset || tx_cycle_count >= TX_MAX - 1)
            tx_cycle_count <= 0;
        else
            tx_cycle_count <= tx_cycle_count + 1;
    end

endmodule
