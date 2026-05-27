`include "uvm_macros.svh"
import uvm_pkg::*;
import tlp_pkg::*;
import tlp_tb_pkg::*;

module tb_top;

  logic clk;
  initial clk = 0;
  always #5 clk = ~clk;

  tlp_if dut_if(.clk(clk));

  // Local wires for credit counter outputs (used by SVA only)
  logic [4:0] w_credits_p;
  logic [4:0] w_credits_np;
  logic [5:0] w_credits_cpl;

  tlp_parser u_parser (
    .clk        (clk),
    .rst_n      (dut_if.rst_n),
    .tlp_valid  (dut_if.tlp_valid),
    .tlp_data   (dut_if.tlp_data),
    .tlp_ready  (dut_if.tlp_ready),
    .pkt_valid  (dut_if.pkt_valid),
    .pkt_header (dut_if.pkt_header),
    .pkt_data   (),
    .pkt_len    ()
  );

  credit_manager u_credit (
    .clk           (clk),
    .rst_n         (dut_if.rst_n),
    .consume_valid (1'b0),
    .consume_type  (POSTED),
    .return_valid  (1'b0),
    .return_type   (POSTED),
    .return_count  (4'b0),
    .credit_ok_p   (dut_if.credit_ok_p),
    .credit_ok_np  (dut_if.credit_ok_np),
    .credit_ok_cpl (dut_if.credit_ok_cpl),
    .credits_p     (w_credits_p),
    .credits_np    (w_credits_np),
    .credits_cpl   (w_credits_cpl)
  );

  // SVA module connected to DUT signals
  tlp_sva u_sva (
    .clk          (clk),
    .rst_n        (dut_if.rst_n),
    .tlp_valid    (dut_if.tlp_valid),
    .tlp_ready    (dut_if.tlp_ready),
    .tlp_data     (dut_if.tlp_data),
    .pkt_valid    (dut_if.pkt_valid),
    .pkt_header   (dut_if.pkt_header),
    .credit_ok_p  (dut_if.credit_ok_p),
    .credit_ok_np (dut_if.credit_ok_np),
    .credit_ok_cpl(dut_if.credit_ok_cpl),
    .credits_p    (w_credits_p),
    .credits_np   (w_credits_np),
    .credits_cpl  (w_credits_cpl)
  );

  initial begin
    dut_if.rst_n = 0;
    repeat(5) @(posedge clk);
    dut_if.rst_n = 1;
  end

  initial begin
    uvm_config_db #(virtual tlp_if)::set(null, "uvm_test_top.*", "vif", dut_if);
    run_test();
  end

endmodule
