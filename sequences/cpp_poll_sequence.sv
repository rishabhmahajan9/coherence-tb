
`ifndef CPP_POLL_SEQUENCE_SV
`define CPP_POLL_SEQUENCE_SV

class cpp_poll_sequence extends uvm_sequence #(core_item);
  `uvm_object_utils(cpp_poll_sequence)

  int core_id;

  function new(string name = "cpp_poll_sequence");
    super.new(name);
  endfunction

  virtual task body();
    forever begin
      if (multicore_pkg::cpp_has_request(core_id)) begin
        bit [15:0] l_addr;
        bit [7:0]  l_data;
        bit        l_wr_en;
        
        multicore_pkg::cpp_get_request(core_id, l_addr, l_data, l_wr_en);
        
        req = core_item::type_id::create("req");
        start_item(req);
        req.addr  = l_addr;
        req.wdata = l_data;
        req.wr_en = l_wr_en;
        finish_item(req);
        
        // If it was a read, we should theoretically get data back from the driver
        // For simplicity, let's assume the driver or monitor would report back.
        // In a real test, the driver would update req.data after the read.
        if (!l_wr_en) begin
           // In this simplified model, let's assume the memory/cache would be hooked up
           // and we'd call cpp_check_coherence here or in a monitor.
           // Since we don't have a real RTL, we'll simulate the read check elsewhere.
        end
      end
      #10ns; // Poll every 10ns
    end
  endtask

endclass

`endif
