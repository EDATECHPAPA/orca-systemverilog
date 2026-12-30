interface fifo_if #(parameter int WIDTH = 8);
  logic push, pop, full, empty;
  logic [WIDTH-1:0] din, dout;
  modport dut (input push, pop, din, output full, empty, dout);
endinterface

module rtl_fifo #(parameter int WIDTH = 8, DEPTH = 16)
  (input logic clk, rst_n, fifo_if.dut bus);
  // Match the interface width to WIDTH. DEPTH must be positive.
  typedef enum logic [1:0] {IDLE, WRITE, READ, BOTH} action_t;
  action_t action;
  logic [WIDTH-1:0] mem [0:DEPTH-1];
  int unsigned head, tail, count;

  always_comb begin
    bus.empty = count == 0;
    bus.full = count == DEPTH;
    bus.dout = bus.empty ? '0 : mem[head];
    case ({bus.push && !bus.full, bus.pop && !bus.empty})
      2'b10: action = WRITE;
      2'b01: action = READ;
      2'b11: action = BOTH;
      default: action = IDLE;
    endcase
  end

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      head <= 0;
      tail <= 0;
      count <= 0;
    end else begin
      if (action == WRITE || action == BOTH) begin
        mem[tail] <= bus.din;
        tail <= tail == DEPTH-1 ? 0 : tail + 1;
      end
      if (action == READ || action == BOTH)
        head <= head == DEPTH-1 ? 0 : head + 1;
      case (action)
        WRITE: count <= count + 1;
        READ:  count <= count - 1;
        default: count <= count;
      endcase
    end
  end
endmodule
