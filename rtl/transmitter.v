`timescale 1ns / 1ps

module transmitter(
    input  wire [7:0] tx_data_in,
    input  wire       tx_enable,
    input  wire       clk,
    input  wire       reset,
    input  wire       tx_bit_enable,
    output reg        tx_out,
    output wire       tx_busy,
    output wire       parity_debug
);

    localparam IDLE   = 3'b000;
    localparam START  = 3'b001;
    localparam DATA   = 3'b010;
    localparam PARITY = 3'b011;
    localparam STOP   = 3'b100;

    reg [7:0] tx_shift_data;
    reg [2:0] tx_bit_index;
    reg [2:0] state;

    assign parity_debug = ^tx_shift_data;
    assign tx_busy      = (state != IDLE);

    always @(posedge clk) begin
        if (reset) begin
            tx_out        <= 1'b1;
            tx_shift_data <= 0;
            tx_bit_index  <= 0;
            state         <= IDLE;
        end else begin
            case (state)
                IDLE: begin
                    tx_out <= 1'b1;
                    if (tx_enable) begin
                        state         <= START;
                        tx_shift_data <= tx_data_in;
                        tx_bit_index  <= 0;
                    end
                end

                START: begin
                    if (tx_bit_enable) begin
                        tx_out <= 1'b0;
                        state  <= DATA;
                    end
                end

                DATA: begin
                    if (tx_bit_enable) begin
                        tx_out <= tx_shift_data[tx_bit_index];
                        if (tx_bit_index == 7)
                            state <= PARITY;
                        else
                            tx_bit_index <= tx_bit_index + 1;
                    end
                end

                PARITY: begin
                    if (tx_bit_enable) begin
                        tx_out <= parity_debug;
                        state  <= STOP;
                    end
                end

                STOP: begin
                    if (tx_bit_enable) begin
                        tx_out <= 1'b1;
                        state  <= IDLE;
                    end
                end

                default: begin
                    state  <= IDLE;
                    tx_out <= 1'b1;
                end
            endcase
        end
    end

endmodule
