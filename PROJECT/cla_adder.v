`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.01.2026 16:45:50
// Design Name: 
// Module Name: cla_adder
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module cla_adder (
    input  [7:0] a,
    input  [7:0] b,
    input        cin,
    output [7:0] sum,
    output       cout
);
    wire [7:0] p, g;
    wire [8:0] c;

    assign p = a ^ b;
    assign g = a & b;

    assign c[0] = cin;
    assign c[1] = g[0] | (p[0] & c[0]);
    assign c[2] = g[1] | (p[1] & c[1]);
    assign c[3] = g[2] | (p[2] & c[2]);
    assign c[4] = g[3] | (p[3] & c[3]);
    assign c[5] = g[4] | (p[4] & c[4]);
    assign c[6] = g[5] | (p[5] & c[5]);
    assign c[7] = g[6] | (p[6] & c[6]);
    assign c[8] = g[7] | (p[7] & c[7]);

    assign sum  = p ^ c[7:0];
    assign cout = c[8];
endmodule

module logic_unit (
    input  [7:0] a,
    input  [7:0] b,
    input  [2:0] opcode,
    output reg [7:0] y
);
    always @(*) begin
        case (opcode)
            3'b010: y = a & b;  // AND
            3'b011: y = a | b;  // OR
            3'b100: y = a ^ b;  // XOR
            default: y = 8'b0;
        endcase
    end
endmodule


module shifter (
    input  [7:0] a,
    input        dir,   // 0 = SHL, 1 = SHR
    output reg [7:0] y
);
    always @(*) begin
        if (dir == 1'b0)
            y = a << 1;
        else
            y = a >> 1;
    end
endmodule


module alu_risc_top (
    input  clk,
    input  [7:0] a,
    input  [7:0] b,
    input  [2:0] opcode,
    output reg [7:0] result
);

    wire [7:0] add_out;
    wire [7:0] logic_out;
    wire [7:0] shift_out;
    wire cout_unused;

    // ======================
    // ADD / SUB (CLA)
    // ======================
    cla_adder ADD (
        .a(a),
        .b(opcode == 3'b001 ? ~b : b),
        .cin(opcode == 3'b001),
        .sum(add_out),
        .cout(cout_unused)
    );

    // ======================
    // LOGIC
    // ======================
  logic_unit LOG (
    .a(a),
    .b(b),
    .opcode(opcode),
    .y(logic_out)
);
    // ======================
    // SHIFTER
    // ======================
    shifter SH (
        .a(a),
        .dir(opcode == 3'b110), // SHR only for opcode 6
        .y(shift_out)
    );

    // ======================
    // REGISTERED OUTPUT
    // (RTL clock-gating idea)
    // ======================
    always @(posedge clk) begin
        case (opcode)
            3'b000: result <= add_out;    // ADD
            3'b001: result <= add_out;    // SUB
            3'b010,
            3'b011,
            3'b100: result <= logic_out;  // AND OR XOR
            3'b101,
            3'b110: result <= shift_out;  // SHL SHR
            default: result <= 8'b0;
        endcase
    end

endmodule
