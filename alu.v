`ifndef ALU_V
`define ALU_V

`include "fac.v"
`include "rca.v"
`include "xor_gate.v"
`include "booth_radix2.v"
`include "non_restoring.v"

module alu_32bit (

    input signed [31:0] operand_a,
    input signed [31:0] operand_b,
    input [3:0] alu_operation,
    input ENABLE,
    input CLK,
    input RESET,
    output reg signed [31:0] result,
    output reg carry_out,
    output reg [3:0] flags
);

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

integer i = 0;
wire signed [31:0] sign_bit;
wire signed [31:0] res;
wire cout;
wire [3:0] flg;
wire signed [31:0] real_b;
reg [31:0] shift_value;
reg sign;

reg [2:0] st;
reg [2:0] st_nxt;
wire booth_stop, div_stop;
wire signed [63:0] booth_result;
wire signed [31:0] division_result;

xor_gate inst1 (.b(operand_b), .op(alu_operation[0]), .result(real_b));

rca inst2 (.operand_a(operand_a), .operand_b(real_b), .CLK(CLK), .result(res), .carry_out(cout), .flags(flg));

booth_radix2 inst3 (.clk(CLK), .bgn(ENABLE), .rst_b(RESET), .ibusa(operand_a), .ibusb(operand_b), .stop(booth_stop), .obus(booth_result));

non_restoring inst4 (.CLK(CLK), .bgn(ENABLE), .RESET(RESET), .ibusa(operand_a), .ibusb(operand_b), .stop(div_stop), .obus(division_result));

always @(*) begin

  flags = 4'b0;
  carry_out = 1'b0;

  case(alu_operation)

        ADD: if (ENABLE) begin
                result = res;
                flags = flg;
                carry_out = cout;
             end
             else begin
                    result = 32'b0;
                    flags = 4'b0;
                    carry_out = 1'b0;
            end

        SUB: if (ENABLE) begin
                result = res;
                flags = flg;
                carry_out = cout;
             end
             else begin
                    result = 32'b0;
                    flags = 4'b0;
                    carry_out = 1'b0;
             end

        MULT: if (ENABLE) begin
                /*result = operand_a * operand_b;*/
                result = booth_result[31:0];
                carry_out = booth_stop;
              end
              else begin
                result = 32'b0;
              end

        DIV:  if (ENABLE) begin
                /*result = operand_a / operand_b;*/
                result = division_result;
                carry_out = div_stop;
              end
              else begin
                result = 32'b0;
              end

        AND:   if (ENABLE) begin
                  for (i = 0; i < 32; i = i + 1) begin
                    result[i] = operand_a[i] & operand_b[i];
                  end
               end
               else begin
                    result = 32'b0;
               end

        OR:    if (ENABLE) begin
                  for (i = 0; i < 32; i = i + 1) begin
                    result[i] = operand_a[i] | operand_b[i];
                  end
               end
               else begin
                    result = 32'b0;
               end

        XOR:   if (ENABLE) begin
                  for (i = 0; i < 32; i = i + 1) begin
                    result[i] = operand_a[i] ^ operand_b[i];
                  end
               end
               else begin
                    result = 32'b0;
               end

        NOT_a: if (ENABLE) begin
                    for (i = 0; i < 32; i = i + 1) begin
                      result[i] = ~operand_a[i];
                    end
               end
               else begin
                    result = 32'b0;
               end

        NOT_b: if (ENABLE) begin
                    for (i = 0; i < 32; i = i + 1) begin
                      result[i] = ~operand_b[i];
                    end
               end
               else begin
                    result = 32'b0;
               end

        NAND:  if (ENABLE) begin
                    for (i = 0; i < 32; i = i + 1) begin
                        result[i] = ~(operand_a[i] & operand_b[i]);
                    end
               end
               else begin
                    result = 32'b0;
               end

        NOR:   if (ENABLE) begin
                    for (i = 0; i < 32; i = i + 1) begin
                        result[i] = ~(operand_a[i] | operand_b[i]);
                    end
               end
               else begin
                    result = 32'b0;
               end

        XNOR:  if (ENABLE) begin
                    for (i = 0; i < 32; i = i + 1) begin
                        result[i] = (operand_a[i] & operand_b[i]) | (~operand_a[i] & ~operand_b[i]);
                    end
                end
                else begin
                    result = 32'b0;
                end

        LSL:   if (ENABLE) begin
                 for (i = 31; i >= operand_b[4:0]; i = i - 1) begin
                    result[i] = operand_a[i - operand_b[4:0]];
                  end
                  for (i = operand_b[4:0] - 1; i >= 0; i = i - 1) begin
                    result[i] = 0;
                  end
               end
               else begin
                   result = 32'b0;
               end

        LSR:   if (ENABLE) begin
                  for (i = 0; i < 32 - operand_b[4:0] - 1; i = i + 1) begin
			              result[i] = operand_a[i + operand_b[4:0]];
                  end
		              for (i = 32 - operand_b[4:0]; i < 32; i = i + 1) begin
			              result[i] = 0;
                  end
               end
               else begin
                   result = 32'b0;
               end

        ASL:   if (ENABLE) begin
                sign = operand_a[0];
		            for (i = 31; i >= operand_b[4:0]; i = i - 1) begin
			            result[i] = operand_a[i - operand_b[4:0]];
		            end
                for (i = operand_b[4:0] - 1; i >= 0; i = i - 1) begin
                  result[i] = sign;
                end
               end
               else begin
                   result = 32'b0;
               end

        ASR:   if (ENABLE) begin
                sign = operand_a[31];
                for (i = 0; i < 32 - operand_b[4:0] - 1; i = i + 1) begin
                    result[i] = operand_a[i + operand_b[4:0]];
                end
                for(i = 32 - operand_b[4:0]; i < 32; i = i + 1) begin
                          result[i] = sign;
		            end
               end
               else begin
                   result = 32'b0;
               end

        default: result = 32'b0;

    endcase
end

endmodule

`endif