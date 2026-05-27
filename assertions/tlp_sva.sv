import tlp_pkg::*;

module tlp_sva (
  input logic                      clk,
  input logic                      rst_n,
  input logic                      tlp_valid,
  input logic                      tlp_ready,
  input logic [TLP_DATA_WIDTH-1:0] tlp_data,
  input logic                      pkt_valid,
  input tlp_header_t               pkt_header,
  input logic                      credit_ok_p,
  input logic                      credit_ok_np,
  input logic                      credit_ok_cpl,
  input logic [4:0]                credits_p,
  input logic [4:0]                credits_np,
  input logic [5:0]                credits_cpl
);

  // ─── Property 1: tlp_valid must hold until tlp_ready ─────
  property p_valid_stable;
    @(posedge clk) disable iff (!rst_n)
    (tlp_valid && !tlp_ready) |=> tlp_valid;
  endproperty
  a_valid_stable: assert property (p_valid_stable)
    else $error("SVA FAIL: tlp_valid dropped before tlp_ready");

  // ─── Property 2: tlp_data must be stable while valid/!ready
  property p_data_stable;
    @(posedge clk) disable iff (!rst_n)
    (tlp_valid && !tlp_ready) |=>
      $stable(tlp_data);
  endproperty
  a_data_stable: assert property (p_data_stable)
    else $error("SVA FAIL: tlp_data changed while valid/!ready");

  // ─── Property 3: pkt_valid only when rst_n asserted ──────
  property p_no_pkt_in_reset;
    @(posedge clk)
    (!rst_n) |-> !pkt_valid;
  endproperty
  a_no_pkt_in_reset: assert property (p_no_pkt_in_reset)
    else $error("SVA FAIL: pkt_valid asserted during reset");

  // ─── Property 4: credit_ok_p false when credits_p == 0 ───
  property p_credit_ok_p_zero;
    @(posedge clk) disable iff (!rst_n)
    (credits_p == 0) |-> !credit_ok_p;
  endproperty
  a_credit_ok_p_zero: assert property (p_credit_ok_p_zero)
    else $error("SVA FAIL: credit_ok_p asserted with zero credits");

  // ─── Property 5: credit_ok_np false when credits_np == 0 ─
  property p_credit_ok_np_zero;
    @(posedge clk) disable iff (!rst_n)
    (credits_np == 0) |-> !credit_ok_np;
  endproperty
  a_credit_ok_np_zero: assert property (p_credit_ok_np_zero)
    else $error("SVA FAIL: credit_ok_np asserted with zero credits");

  // ─── Property 6: credit_ok_cpl false when credits_cpl==0 ─
  property p_credit_ok_cpl_zero;
    @(posedge clk) disable iff (!rst_n)
    (credits_cpl == 0) |-> !credit_ok_cpl;
  endproperty
  a_credit_ok_cpl_zero: assert property (p_credit_ok_cpl_zero)
    else $error("SVA FAIL: credit_ok_cpl asserted with zero credits");

  // ─── Property 7: credits_p never exceeds init value ──────
  property p_credits_p_max;
    @(posedge clk) disable iff (!rst_n)
    credits_p <= CREDIT_INIT_P;
  endproperty
  a_credits_p_max: assert property (p_credits_p_max)
    else $error("SVA FAIL: credits_p exceeded initial value");

  // ─── Property 8: credits_np never exceeds init value ─────
  property p_credits_np_max;
    @(posedge clk) disable iff (!rst_n)
    credits_np <= CREDIT_INIT_NP;
  endproperty
  a_credits_np_max: assert property (p_credits_np_max)
    else $error("SVA FAIL: credits_np exceeded initial value");

  // ─── Property 9: pkt_valid is single-cycle pulse ─────────
  property p_pkt_valid_pulse;
    @(posedge clk) disable iff (!rst_n)
    pkt_valid |=> !pkt_valid;
  endproperty
  a_pkt_valid_pulse: assert property (p_pkt_valid_pulse)
    else $error("SVA FAIL: pkt_valid held high for more than 1 cycle");

  // ─── Property 10: after reset, credits restore ────────────
  property p_credits_after_reset;
    @(posedge clk)
    $rose(rst_n) |=> (credits_p == CREDIT_INIT_P);
  endproperty
  a_credits_after_reset: assert property (p_credits_after_reset)
    else $error("SVA FAIL: credits_p not restored after reset");

  // ─── Cover properties (show assertions were exercised) ────
  c_mwr_seen:  cover property (@(posedge clk) disable iff (!rst_n)
    pkt_valid && pkt_header.tlp_type == MWR);
  c_mrd_seen:  cover property (@(posedge clk) disable iff (!rst_n)
    pkt_valid && pkt_header.tlp_type == MRD);
  c_cpld_seen: cover property (@(posedge clk) disable iff (!rst_n)
    pkt_valid && pkt_header.tlp_type == CPLD);

endmodule
