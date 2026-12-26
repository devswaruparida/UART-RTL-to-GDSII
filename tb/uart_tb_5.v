`timescale 1ns / 1ps

module uart_tb_5;

    reg [7:0] tx_data = 0;
    reg clk = 0;
    reg reset = 1;
    reg tx_enable = 0;
    reg rx_enable = 1;
    reg rx_ready_clear = 0;
    reg flip_line = 0;
    integer pass_count = 0;
    integer fail_count = 0;

    wire tx_busy, rx_ready;
    wire [7:0] rx_data;
    wire serial_line;
    wire tx_parity_debug, rx_parity_debug;
    wire parity_error, framing_error;

    uart uut(
        .tx_data_in(tx_data),
        .tx_enable(tx_enable),
        .clk(clk),
        .reset(reset),
        .rx_in(serial_line ^ flip_line),
        .tx_out(serial_line),
        .tx_busy(tx_busy),
        .rx_ready(rx_ready),
        .rx_ready_clear(rx_ready_clear),
        .rx_enable(rx_enable),
        .rx_data_out(rx_data),
        .tx_parity_debug(tx_parity_debug),
        .rx_parity_debug(rx_parity_debug),
        .parity_error(parity_error),
        .framing_error(framing_error)
    );

    always #10 clk = ~clk; // 50 mhz

    task check_result(input ok, input [8*32-1:0] name);
    begin
        if (ok === 1'b1) begin
            pass_count = pass_count + 1;
            $display("PASS %0s data=%h", name, tx_data);
        end else begin
            fail_count = fail_count + 1;
            $display("FAIL %0s data=%h rx=%h ready=%b parity=%b frame=%b",
                     name, tx_data, rx_data, rx_ready, parity_error, framing_error);
        end
    end
    endtask

    task clear_rx_ready;
    begin
        @(negedge clk);
        rx_ready_clear = 1;
        @(negedge clk);
        rx_ready_clear = 0;
        if ({rx_ready, parity_error, framing_error} !== 3'b000)
            $fatal(1, "status did not clear");
    end
    endtask

    task drive_tx(input [7:0] data);
    begin
        wait (tx_busy == 0);
        @(negedge clk);
        tx_data = data;
        tx_enable = 1;
        @(negedge clk);
        tx_enable = 0;
    end
    endtask

    task send_and_check(input [7:0] data);
    begin
        drive_tx(data);
        wait (rx_ready || parity_error || framing_error);
        @(negedge clk);
        check_result(rx_ready && !parity_error && !framing_error &&
                     rx_data == data && rx_parity_debug == (^data) &&
                     tx_parity_debug == (^data), "loopback");
        clear_rx_ready();
    end
    endtask

    task send_with_rx_disabled(input [7:0] data);
    begin
        rx_enable = 0;
        drive_tx(data);
        repeat (60000) @(negedge clk);
        check_result(!rx_ready && !parity_error && !framing_error, "rx disabled");
        rx_enable = 1;
    end
    endtask

    task send_bad_frame(input bad_stop);
        reg [7:0] previous;
    begin
        previous = rx_data;
        drive_tx(8'h37);
        @(negedge serial_line); // start bit
        repeat (9 * 5208) @(negedge clk);
        if (bad_stop)
            repeat (5208) @(negedge clk);
        flip_line = 1;
        repeat (5208) @(negedge clk);
        flip_line = 0;
        repeat (5208) @(negedge clk);
        if (bad_stop)
            check_result(!rx_ready && framing_error && !parity_error &&
                         rx_data == previous, "bad stop");
        else
            check_result(!rx_ready && parity_error && !framing_error &&
                         rx_data == previous, "bad parity");
        clear_rx_ready();
    end
    endtask

    initial begin
        #40000000;
        $fatal(1, "timeout after 40 ms");
    end

    initial begin
        repeat (5) @(negedge clk);
        reset = 0;

        send_and_check(8'h00);
        send_and_check(8'h01);
        send_and_check(8'h07);
        send_and_check(8'h0F);
        send_and_check(8'h10);
        send_and_check(8'h55);
        send_and_check(8'h7F);
        send_and_check(8'h80);
        send_and_check(8'hAA);
        send_and_check(8'hF0);
        send_and_check(8'hFE);
        send_and_check(8'hFF);
        send_with_rx_disabled(8'h3C);
        send_and_check(8'h3C);
        send_and_check(8'hC3);
        send_and_check(8'h5A);
        send_and_check(8'h12);
        send_and_check(8'h24);
        send_and_check(8'h81);
        send_and_check(8'hA5);

        send_bad_frame(0);
        send_and_check(8'h96);
        send_bad_frame(1);
        send_and_check(8'h69);

        drive_tx(8'h55);
        @(negedge serial_line);
        repeat (12000) @(negedge clk);
        reset = 1;
        repeat (3) @(negedge clk);
        check_result(serial_line && !tx_busy && !rx_ready && !parity_error &&
                     !framing_error && rx_data == 0, "reset mid frame");
        reset = 0;
        send_and_check(8'hA6);

        $display("passed=%0d failed=%0d", pass_count, fail_count);
        if (fail_count != 0 || pass_count != 26)
            $fatal(1, "uart test failed");
        $finish;
    end

endmodule
