
`ifndef CORE_DRIVER_SV
`define CORE_DRIVER_SV

class core_driver extends uvm_driver #(core_item);
  `uvm_component_utils(core_driver)
  
  virtual core_if.drv vif;

  function new(string name = "core_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual core_if.drv)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", {"virtual interface must be set for: ", get_full_name(), ".vif"})
  endfunction

  virtual task run_phase(uvm_phase phase);
    vif.drv_cb.valid <= 0;
    @(posedge vif.rst_n);
    forever begin
      seq_item_port.get_next_item(req);
      drive_item(req);
      seq_item_port.item_done();
    end
  endtask

  virtual task drive_item(core_item item);
    @(vif.drv_cb);
    vif.drv_cb.addr  <= item.addr;
    vif.drv_cb.wdata <= item.wdata;
    vif.drv_cb.wr_en <= item.wr_en;
    vif.drv_cb.valid <= 1;
    wait(vif.drv_cb.ready);
    @(vif.drv_cb);
    if (!item.wr_en) begin
       item.rdata = vif.drv_cb.rdata;
    end
    vif.drv_cb.valid <= 0;
  endtask

endclass

`endif
