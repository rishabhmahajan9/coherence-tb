
`ifndef MULTICORE_ENV_SV
`define MULTICORE_ENV_SV

class multicore_env extends uvm_env;
  `uvm_component_utils(multicore_env)

  core_agent agents[4];

  function new(string name = "multicore_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    for (int i = 0; i < 4; i++) begin
      agents[i] = core_agent::type_id::create($sformatf("agents[%0d]", i), this);
    end
  endfunction

endclass

`endif
