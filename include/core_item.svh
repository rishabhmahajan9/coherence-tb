
`ifndef CORE_ITEM_SVH
`define CORE_ITEM_SVH

class core_item extends uvm_sequence_item;
  rand logic [15:0] addr;
  rand logic [7:0]  wdata;
  logic [7:0]       rdata;
  rand logic        wr_en;

  `uvm_object_utils_begin(core_item)
    `uvm_field_int(addr,  UVM_ALL_ON)
    `uvm_field_int(wdata, UVM_ALL_ON)
    `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_field_int(wr_en, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "core_item");
    super.new(name);
  endfunction

endclass

`endif
