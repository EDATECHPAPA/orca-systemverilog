module alu (
  input wire [7:0] a, b,
  input wire [1:0] op,
  output reg [7:0] result,
  output wire zero
);
  wire [7:0] bit_xor;
  genvar i;
  generate
    for (i = 0; i < 8; i = i + 1) begin : xor_lane
      assign bit_xor[i] = a[i] ^ b[i];
    end
  endgenerate

  always @* begin
    case (op)
      2'b00: result = a + b;
      2'b01: result = a - b;
      2'b10: result = bit_xor;
      2'b11: result = a & 8'hF0;
      default: result = 8'hxx;
    endcase
  end
  assign zero = (result == 8'd0);
endmodule
