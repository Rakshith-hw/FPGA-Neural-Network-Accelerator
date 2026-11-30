module weight_rom (
    input wire clk,
    input wire [9:0] addr,
    output reg signed [7:0] weight_out
);
    // Instruct Vivado to infer Block RAM cleanly
    (* rom_style = "block" *) reg signed [7:0] rom [0:783];

    // Load actual trained INT8 weights in hex format (replaces placeholder 8'sd1 loop)
    initial begin
        $readmemh("w1_neuron0.mem", rom);
    end

    // Synchronous 1-cycle registered read
    always @(posedge clk) begin
        weight_out <= rom[addr];
    end
endmodule
