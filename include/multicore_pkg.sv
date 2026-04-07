
`ifndef MULTICORE_PKG_SV
`define MULTICORE_PKG_SV

package multicore_pkg;
  import uvm_pkg::*;
  `include "uvm_macros.svh"

  // DPI Imports
  import "DPI-C" function void cpp_gen_request(int core_id, bit [15:0] addr, bit [7:0] data, bit wr_en);
  import "DPI-C" function int  cpp_has_request(int core_id);
  import "DPI-C" function void cpp_get_request(int core_id, output bit [15:0] addr, output bit [7:0] data, output bit wr_en);
  import "DPI-C" function void cpp_check_coherence(int core_id, bit [15:0] addr, bit [7:0] data);

  `include "core_item.svh"
  `include "core_driver.sv"
  `include "core_agent.sv"
  `include "multicore_env.sv"
  `include "../sequences/cpp_poll_sequence.sv"
  `include "../tests/multicore_base_test.sv"

endpackage

`endif
