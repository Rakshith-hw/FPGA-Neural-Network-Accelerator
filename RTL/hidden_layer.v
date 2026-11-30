module hidden_layer (
    input wire clk,
    input wire reset,
    input wire start,
    input wire signed [7:0] stream_pixel,
    input wire stream_valid,
    output reg ready,
    output reg signed [24:0] neuron_out
);
    reg [9:0] pixel_counter;
    reg running;
    reg clear_acc;

    // 1-Cycle Alignment Registers (Aligns Pixel i with Weight i)
    reg signed [7:0] pixel_d1;
    reg mac_valid_d1;
    reg flush_cycle;
    reg done_latch;

    wire signed [7:0] current_weight;
    wire signed [24:0] mac_acc_out;

    // Instantiate On-Chip Weight ROM (1-cycle read latency)
    weight_rom u_rom (
        .clk(clk),
        .addr(pixel_counter),
        .weight_out(current_weight)
    );

    // Instantiate 25-bit MAC Processing Element
    neuron u_pe (
        .clk(clk),
        .reset(reset),
        .clear_acc(clear_acc),
        .valid_in(mac_valid_d1),
        .pixel(pixel_d1),
        .weight(current_weight),
        .acc_out(mac_acc_out)
    );

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            pixel_counter <= 10'd0;
            running       <= 1'b0;
            clear_acc     <= 1'b1;
            pixel_d1      <= 8'sd0;
            mac_valid_d1  <= 1'b0;
            flush_cycle   <= 1'b0;
            done_latch    <= 1'b0;
            ready         <= 1'b0;
            neuron_out    <= 25'sd0;
        end else begin
            // Default single-cycle pulse resets
            flush_cycle  <= 1'b0;
            mac_valid_d1 <= 1'b0;

            if (!running && !flush_cycle && !done_latch && !ready) begin
                if (start && stream_valid) begin
                    // Cycle 0: ROM reads addr 0; latch Pixel 0 into pipeline
                    running       <= 1'b1;
                    clear_acc     <= 1'b0;
                    pixel_counter <= 10'd1;
                    pixel_d1      <= stream_pixel;
                    mac_valid_d1  <= 1'b1; // Enables MAC on next edge (1st of 784)
                end else begin
                    clear_acc <= 1'b1;
                end
            end else if (running) begin
                if (stream_valid) begin
                    pixel_d1     <= stream_pixel;
                    mac_valid_d1 <= 1'b1; // Enables MAC on next edge (2nd to 784th)

                    if (pixel_counter == 10'd783) begin
                        running     <= 1'b0;
                        flush_cycle <= 1'b1; // Next edge completes 784th MAC
                    end else begin
                        pixel_counter <= pixel_counter + 10'd1;
                    end
                end
            end else if (flush_cycle) begin
                // 784th MAC updates mac_acc_out on this clock edge
                done_latch <= 1'b1;
            end else if (done_latch) begin
                // mac_acc_out now holds all 784 products; latch ReLU output cleanly
                done_latch <= 1'b0;
                ready      <= 1'b1;
                neuron_out <= (mac_acc_out[24] == 1'b1) ? 25'sd0 : mac_acc_out;
            end else if (!start) begin
                ready         <= 1'b0;
                pixel_counter <= 10'd0;
                clear_acc     <= 1'b1;
            end
        end
    end
endmodule
