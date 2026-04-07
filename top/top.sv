
module top;
  import uvm_pkg::*;
  import multicore_pkg::*;

  logic clk;
  logic rst_n;

  initial begin
    clk = 0;
    forever #5ns clk = ~clk;
  end

  initial begin
    rst_n = 0;
    #20ns rst_n = 1;
  end

  core_if core_vif[4](clk, rst_n);

  // Simplified "DUT" that simulates coherence
  bit [7:0] shared_memory [bit [15:0]];

  generate
    for (genvar i = 0; i < 4; i++) begin : cores
      assign core_vif[i].ready = 1; // Always ready in this stub

      always @(posedge clk) begin
        if (rst_n && core_vif[i].valid && core_vif[i].ready) begin
          if (core_vif[i].wr_en) begin
            shared_memory[core_vif[i].addr] = core_vif[i].wdata;
            $display("[DUT] Core %0d: WR addr=0x%h data=0x%h", i, core_vif[i].addr, core_vif[i].wdata);
          end else begin
            core_vif[i].rdata <= shared_memory.exists(core_vif[i].addr) ? shared_memory[core_vif[i].addr] : 8'h00;
            $display("[DUT] Core %0d: RD addr=0x%h data=0x%h", i, core_vif[i].addr, (shared_memory.exists(core_vif[i].addr) ? shared_memory[core_vif[i].addr] : 8'h00));
            // Report result back to C++ to check coherence
            multicore_pkg::cpp_check_coherence(i, core_vif[i].addr, (shared_memory.exists(core_vif[i].addr) ? shared_memory[core_vif[i].addr] : 8'h00));
          end
        end
      end
    end
  endgenerate

  initial begin
    // Set virtual interfaces in config_db
    for (int i = 0; i < 4; i++) begin
      uvm_config_db#(virtual core_if.drv)::set(null, $sformatf("uvm_test_top.env.agents[%0d]*", i), "vif", core_vif[i].drv);
    end

    run_test("multicore_base_test");
  end

endmodule
