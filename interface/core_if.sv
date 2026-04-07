
interface core_if (input logic clk, input logic rst_n);
  logic [15:0] addr;
  logic [7:0]  wdata;
  logic [7:0]  rdata;
  logic        wr_en;
  logic        valid;
  logic        ready;

  clocking drv_cb @(posedge clk);
    default input #1ns output #1ns;
    output addr, wdata, wr_en, valid;
    input  ready, rdata;
  endclocking

  clocking mon_cb @(posedge clk);
    default input #1ns output #1ns;
    input addr, wdata, rdata, wr_en, valid, ready;
  endclocking

  modport drv (clocking drv_cb, input clk, rst_n);
  modport mon (clocking mon_cb, input clk, rst_n);

endinterface : core_if
