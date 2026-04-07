
`ifndef CORE_AGENT_SV
`define CORE_AGENT_SV

typedef uvm_sequencer #(core_item) core_sequencer;

class core_agent extends uvm_agent;
  `uvm_component_utils(core_agent)

  core_driver    driver;
  core_sequencer sequencer;

  function new(string name = "core_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (get_is_active() == UVM_ACTIVE) begin
      sequencer = core_sequencer::type_id::create("sequencer", this);
      driver    = core_driver::type_id::create("driver", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    if (get_is_active() == UVM_ACTIVE) begin
      driver.seq_item_port.connect(sequencer.seq_item_export);
    end
  endfunction

endclass

`endif
