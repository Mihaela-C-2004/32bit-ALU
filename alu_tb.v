`include "alu.v"

module alu_32bit_tb;

    parameter CLK_PERIOD = 10;

    reg signed [31:0] operand_a;
    reg signed [31:0] operand_b;
    reg [3:0] alu_operation;
    reg ENABLE;
    reg CLK;
    reg RESET;
    wire signed [31:0] result;
    wire carry_out;
    wire [3:0] flags;

    // ALU operations
    localparam ADD    = 4'b0000;
    localparam SUB    = 4'b0001;
    localparam MULT   = 4'b0010;
    localparam DIV    = 4'b0011;
    localparam AND    = 4'b0100;
    localparam OR     = 4'b0101;
    localparam XOR    = 4'b0110;
    localparam NOT_a  = 4'b0111;
    localparam NOT_b  = 4'b1000;
    localparam NAND   = 4'b1001;
    localparam NOR    = 4'b1010;
    localparam XNOR   = 4'b1011;
    localparam LSL    = 4'b1100;
    localparam LSR    = 4'b1101;
    localparam ASL    = 4'b1110;
    localparam ASR    = 4'b1111;

    alu_32bit alu_inst (
        .operand_a(operand_a),
        .operand_b(operand_b),
        .alu_operation(alu_operation),
        .ENABLE(ENABLE),
        .CLK(CLK),
        .RESET(RESET),
        .result(result),
        .carry_out(carry_out),
        .flags(flags)
    );

    initial begin

        $dumpfile("alu.vcd");
        $dumpvars(0,alu_32bit_tb);

        CLK = 0;
        RESET = 0;
        ENABLE = 0;

        #10;
        CLK = 1;
        RESET = 1;

        ENABLE = 1;
        operand_a = -5;
        operand_b = -2;
        alu_operation = ADD;

        $display("Operation\tOperand A\tOperand B\tResult\t\tFlags");
        $monitor("%b\t%d\t%d\t%d\t\t%b", alu_operation, operand_a, operand_b, result, flags);

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = -3;
        operand_b = -4;
        alu_operation = SUB;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 5;
        operand_b = 3;
        alu_operation = MULT;
        
        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 21;
        operand_b = 3;
        alu_operation = DIV;
        
        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 5;
        operand_b = 3;
        alu_operation = AND;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 4;
        operand_b = 2;
        alu_operation = OR;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 6;
        operand_b = 4;
        alu_operation = XOR;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 4;
        operand_b = 5;
        alu_operation = NOT_a;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 7;
        operand_b = 2;
        alu_operation = NOT_b;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 3;
        operand_b = 2;
        alu_operation = NAND;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 3;
        operand_b = 2;
        alu_operation = NOR;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 3;
        operand_b = 2;
        alu_operation = XNOR;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 3;
        operand_b = 1;
        alu_operation = LSL;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 2;
        operand_b = 1;
        alu_operation = LSR;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 3;
        operand_b = 1;
        alu_operation = ASL;

        #10 CLK = 0;

        #10 CLK = 1;
        operand_a = 50;
        operand_b = 2;
        alu_operation = ASR;

        #10 CLK = 0;

        $finish;
    end

endmodule
