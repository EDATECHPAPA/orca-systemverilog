module arbiter_sva (input logic clk, rst_n, req, grant);
  sequence grant_in_window;
    ##[1:4] grant;
  endsequence

  property bounded_response;
    @(posedge clk) disable iff (!rst_n)
      $rose(req) |-> grant_in_window;
  endproperty

  property grant_requires_request;
    @(posedge clk) disable iff (!rst_n) grant |-> req;
  endproperty

  response: assert property (bounded_response);
  valid_grant: assert property (grant_requires_request);
  served: cover property (@(posedge clk) disable iff (!rst_n)
                          $rose(req) ##[1:4] grant);
endmodule
