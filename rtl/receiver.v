`timescale 1ns / 1ps

module receiver (
    input  wire       rx_in,
    input  wire       rx_enable,
    output reg        rx_ready,
    input  wire       rx_ready_clear,
    input  wire       clk,
    input  wire       reset,
    input  wire       rx_sample_enable,
    output reg [7:0]  rx_data_out,
    output reg        parity_error,
    output reg        framing_error
);

    localparam WAIT_START  = 2'b00;
    localparam READ_DATA   = 2'b01;
    localparam READ_PARITY = 2'b10;
    localparam READ_STOP   = 2'b11;

    reg [1:0] state;
    reg [3:0] rx_sample_count;
    reg [2:0] rx_bit_index;
    reg [7:0] rx_shift_data;
    reg       rx_sync1, rx_sync2;
    reg       bad_parity;
    reg       wait_for_idle;

    always @(posedge clk) begin
        if (reset) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx_in;
            rx_sync2 <= rx_sync1; // use the second stage
        end
    end

    always @(posedge clk) begin
        if (reset) begin
            state           <= WAIT_START;
            rx_sample_count <= 0;
            rx_bit_index    <= 0;
            rx_shift_data   <= 0;
            rx_data_out     <= 0;
            rx_ready        <= 0;
            bad_parity      <= 0;
            wait_for_idle   <= 0;
            parity_error    <= 0;
            framing_error   <= 0;
        end else begin
            if (rx_ready_clear) begin
                rx_ready      <= 0;
                parity_error  <= 0;
                framing_error <= 0;
            end

            if (!rx_enable) begin
                state           <= WAIT_START;
                rx_sample_count <= 0;
                rx_bit_index    <= 0;
                rx_shift_data   <= 0;
                bad_parity      <= 0;
                wait_for_idle   <= 0;
            end else if (rx_sample_enable) begin
                case (state)
                    WAIT_START: begin
                        if (rx_sync2 || wait_for_idle) begin
                            rx_sample_count <= 0;
                            if (rx_sync2)
                                wait_for_idle <= 0;
                        end else if (rx_sample_count == 7) begin
                            state           <= READ_DATA;
                            rx_sample_count <= 0;
                            rx_bit_index    <= 0;
                        end else
                            rx_sample_count <= rx_sample_count + 1;
                    end

                    READ_DATA: begin
                        if (rx_sample_count == 15) begin
                            rx_sample_count <= 0;
                            rx_shift_data[rx_bit_index] <= rx_sync2;
                            if (rx_bit_index == 7)
                                state <= READ_PARITY;
                            else
                                rx_bit_index <= rx_bit_index + 1;
                        end else
                            rx_sample_count <= rx_sample_count + 1;
                    end

                    READ_PARITY: begin
                        if (rx_sample_count == 15) begin
                            bad_parity <= (rx_sync2 != (^rx_shift_data));
                            rx_sample_count <= 0;
                            state <= READ_STOP;
                        end else
                            rx_sample_count <= rx_sample_count + 1;
                    end

                    READ_STOP: begin
                        if (rx_sample_count == 15) begin
                            state           <= WAIT_START;
                            rx_sample_count <= 0;
                            parity_error    <= bad_parity;
                            framing_error   <= !rx_sync2;
                            wait_for_idle   <= !rx_sync2; // wait for high after a bad stop
                            rx_ready        <= rx_sync2 && !bad_parity;
                            if (rx_sync2 && !bad_parity)
                                rx_data_out <= rx_shift_data;
                        end else
                            rx_sample_count <= rx_sample_count + 1;
                    end

                    default: begin
                        state           <= WAIT_START;
                        rx_sample_count <= 0;
                    end
                endcase
            end
        end
    end

endmodule
