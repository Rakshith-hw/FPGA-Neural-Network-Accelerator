`timescale 1ns / 1ps

module tb_hidden_layer;
    reg clk;
    reg reset;
    reg start;
    reg signed [7:0] stream_pixel;
    reg stream_valid;
    wire ready;
    wire signed [24:0] neuron_out;

    reg signed [7:0] test_pixels [0:783];
    integer i;
    integer cycle_count;
    integer wait_cycles;

    hidden_layer dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .stream_pixel(stream_pixel),
        .stream_valid(stream_valid),
        .ready(ready),
        .neuron_out(neuron_out)
    );

    // 100 MHz System Clock (10 ns period)
    always #5 clk = ~clk;

    initial begin
        $readmemh("test_digit0.mem", test_pixels);

        clk          = 0;
        reset        = 1;
        start        = 0;
        stream_pixel = 8'sd0;
        stream_valid = 0;
        cycle_count  = 0;
        wait_cycles  = 0;

        // Hold reset for 40 ns
        #40;
        reset = 0;
        #10;

        // Stream all 784 pixels sequentially at 1 pixel per clock cycle
        @(negedge clk);
        start        = 1;
        stream_valid = 1;
        for (i = 0; i < 784; i = i + 1) begin
            stream_pixel = test_pixels[i];
            @(negedge clk);
            cycle_count = cycle_count + 1;
        end

        // De-assert valid after 784th pixel
        stream_valid = 0;
        stream_pixel = 8'sd0;

        // Pure Verilog-2001 wait loop with 20-cycle safety timeout
        while (!ready && wait_cycles < 20) begin
            @(negedge clk);
            wait_cycles = wait_cycles + 1;
        end

        #20;
        $display("==================================================");
        $display("Total Input Pixels Streamed  = %0d", cycle_count);
        $display("Hardware neuron_out (25-bit) = %0d", neuron_out);
        if (neuron_out == 25'sd67420)
            $display("PASS: Hardware output matches Python golden reference (67420)!");
        else
            $display("MISMATCH: Expected 67420, got %0d", neuron_out);
        $display("==================================================");

        #30;
        $finish;
    end
endmodule
