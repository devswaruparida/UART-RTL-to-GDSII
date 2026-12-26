`timescale 1ns / 1ps

module uart (
    input  wire [7:0] tx_data_in,
    input  wire       tx_enable,
    input  wire       clk,
    input  wire       reset,
    input  wire       rx_in,
    output wire       tx_out,
    output wire       tx_busy,
    output wire       rx_ready,
    input  wire       rx_ready_clear,
    input  wire       rx_enable,
    output wire [7:0] rx_data_out,
    output wire       tx_parity_debug,
    output wire       rx_parity_debug,
    output wire       parity_error,
    output wire       framing_error
);

    wire tx_bit_enable;
    wire rx_sample_enable;

    baudrate baud_inst(
        .clk(clk),
        .reset(reset),
        .rx_sample_enable(rx_sample_enable),
        .tx_bit_enable(tx_bit_enable)
    );

    transmitter tx_inst(
        .tx_data_in(tx_data_in),
        .tx_enable(tx_enable),
        .clk(clk),
        .reset(reset),
        .tx_bit_enable(tx_bit_enable),
        .tx_out(tx_out),
        .tx_busy(tx_busy),
        .parity_debug(tx_parity_debug)
    );

    receiver rx_inst(
        .rx_in(rx_in),
        .rx_enable(rx_enable),
        .rx_ready(rx_ready),
        .rx_ready_clear(rx_ready_clear),
        .clk(clk),
        .reset(reset),
        .rx_sample_enable(rx_sample_enable),
        .rx_data_out(rx_data_out),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

    assign rx_parity_debug = ^rx_data_out;

endmodule
