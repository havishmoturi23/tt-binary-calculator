`default_nettype none

module tt_um_binary_calculator (
    input  wire [7:0] ui_in,    // Dedicated inputs: [3:0] = num_a, [7:4] = num_b
    output wire [7:0] uo_out,   // Dedicated outputs: [7:0] = result
    input  wire [7:0] uio_in,   // IOs: Input path: [1:0] = op, [2] = equals
    output wire [7:0] uio_out,  // IOs: Output path: [3] = overflow
    output wire [7:0] uio_oe,   // IOs: Enable path (1=output, 0=input)
    input  wire       ena,      // always 1 when the design is powered
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

    // Configure uio[3] as output (overflow) and all other uio pins as inputs
    assign uio_oe = 8'b0000_1000;

    // Internal wires connecting Tiny Tapeout pins to your simple_calc chip
    wire [7:0] calc_result;
    wire       calc_overflow;

    // Instantiate your exact verified binary calculator module
    simple_calc calc_core (
        .clk      (clk),
        .rst      (~rst_n),       // Convert Tiny Tapeout's active-low reset to active-high
        .num_a    (ui_in[3:0]),   // Switches 0-3: First 4-bit binary number
        .num_b    (ui_in[7:4]),   // Switches 4-7: Second 4-bit binary number
        .op       (uio_in[1:0]),  // Bidirectional pins 0-1: 00 (+), 01 (-), 10 (*)
        .equals   (uio_in[2]),    // Bidirectional pin 2: Calculate (=) button
        .result   (calc_result),
        .overflow (calc_overflow)
    );

    // Drive outputs
    assign uo_out  = calc_result;
    assign uio_out = {4'b0000, calc_overflow, 3'b000};

    // Suppress unused signal warnings
    wire _unused = &{ena, uio_in[7:3], 1'b0};

endmodule

// --- YOUR VERIFIED BINARY CALCULATOR MODULE ---
module simple_calc (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] num_a,
    input  wire [3:0] num_b,
    input  wire [1:0] op,
    input  wire       equals,
    output reg  [7:0] result,
    output reg        overflow
);

    localparam OP_ADD = 2'b00;
    localparam OP_SUB = 2'b01;
    localparam OP_MUL = 2'b10;

    always @(posedge clk) begin
        if (rst) begin
            result   <= 8'd0;
            overflow <= 1'b0;
        end else if (equals) begin
            overflow <= 1'b0;
            case (op)
                OP_ADD: result <= {4'd0, num_a} + {4'd0, num_b};
                OP_SUB: begin
                    if (num_a >= num_b) begin
                        result <= {4'd0, num_a} - {4'd0, num_b};
                    end else begin
                        result   <= 8'd0;
                        overflow <= 1'b1;
                    end
                end
                OP_MUL:  result <= num_a * num_b;
                default: result <= 8'd0;
            endcase
        end
    end
endmodule
