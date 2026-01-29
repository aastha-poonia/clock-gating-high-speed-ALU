`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.01.2026 16:52:12
// Design Name: 
// Module Name: tb_alu_risc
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


module tb_alu_risc;

    reg clk;
    reg [7:0] a, b;
    reg [2:0] opcode;
    wire [7:0] result;

    alu_risc_top DUT (
        .clk(clk),
        .a(a),
        .b(b),
        .opcode(opcode),
        .result(result)
    );

    // Clock: 10 ns period
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        a = 8'd10;
        b = 8'd5;

        @(negedge clk); opcode = 3'b000; // ADD → 15
        @(negedge clk); opcode = 3'b001; // SUB → 5
        @(negedge clk); opcode = 3'b010; // AND → 0
        @(negedge clk); opcode = 3'b011; // OR  → 15
        @(negedge clk); opcode = 3'b100; // XOR → 15
        @(negedge clk); opcode = 3'b101; // SHL → 20
        @(negedge clk); opcode = 3'b110; // SHR → 5

        #20 $stop;
    end

endmodule
