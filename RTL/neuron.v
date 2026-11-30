module neuron (
    input wire clk,
    input wire reset,
    input wire clear_acc,
    input wire valid_in,                // Gates accumulation to valid aligned cycles
    input wire signed [7:0] pixel,
    input wire signed [7:0] weight,
    output reg signed [24:0] acc_out    // Widened from [15:0] to [24:0] (25-bit)
);
    wire signed [15:0] mult_result;

    // Signed 8x8 Integer Multiplier
    assign mult_result = pixel * weight;

    // Synchronous 25-bit Accumulator Register
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            acc_out <= 25'sd0;
        end else if (clear_acc) begin
            acc_out <= 25'sd0;
        end else if (valid_in) begin
            acc_out <= acc_out + {{9{mult_result[15]}}, mult_result}; // Explicit sign-extension
        end
    end
