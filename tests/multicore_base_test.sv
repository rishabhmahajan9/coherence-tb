
`ifndef MULTICORE_BASE_TEST_SV
`define MULTICORE_BASE_TEST_SV

class multicore_base_test extends uvm_test;
  `uvm_component_utils(multicore_base_test)

  multicore_env env;

  function new(string name = "multicore_base_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    env = multicore_env::type_id::create("env", this);
  endfunction

  virtual task run_phase(uvm_phase phase);
    cpp_poll_sequence seqs[4];

    phase.raise_objection(this);

    for (int i = 0; i < 4; i++) begin
      seqs[i] = cpp_poll_sequence::type_id::create($sformatf("seqs[%0d]", i));
      seqs[i].core_id = i;
      fork
        int id = i;
        seqs[id].start(env.agents[id].sequencer);
      join_none
    end

    // Sequence to generate coherence tests
    generate_coherence_tests();

    #1000ns;
    phase.drop_objection(this);
  endtask

  virtual task generate_coherence_tests();
    // Test: Core 0 writes to addr 0x1234, Core 1 reads from addr 0x1234
    `uvm_info(get_type_name(), "Generating Coherence Test: Core 0 WR 0x1234, Core 1 RD 0x1234", UVM_LOW)
    multicore_pkg::cpp_gen_request(0, 16'h1234, 8'hAA, 1'b1);
    #100ns;
    multicore_pkg::cpp_gen_request(1, 16'h1234, 8'h00, 1'b0);
    #100ns;

    // Test: Core 2 writes to addr 0x5678, Core 3 reads from addr 0x5678
    `uvm_info(get_type_name(), "Generating Coherence Test: Core 2 WR 0x5678, Core 3 RD 0x5678", UVM_LOW)
    multicore_pkg::cpp_gen_request(2, 16'h5678, 8'hBB, 1'b1);
    #100ns;
    multicore_pkg::cpp_gen_request(3, 16'h5678, 8'h00, 1'b0);
    #100ns;
  endtask

endclass

`endif
