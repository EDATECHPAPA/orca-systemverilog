`ifndef UVM_ENV_PKG_SVH
`define UVM_ENV_PKG_SVH
package uvm_env_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
      super.build_phase(phase);
`ifdef FIFO_DEBUG
      `uvm_info("FIFO_ENV", "Debug enabled", UVM_LOW)
`endif
    endfunction
  endclass
endpackage
`endif
