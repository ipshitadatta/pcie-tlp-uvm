import tlp_pkg::*;

module credit_manager (
  input  logic       clk,
  input  logic       rst_n,

  // Credit consume — called when a TLP is about to be sent
  input  logic       consume_valid,
  input  credit_type_e consume_type,

  // Credit return — called when receiver returns credits
  input  logic       return_valid,
  input  credit_type_e return_type,
  input  logic [3:0] return_count,   // how many credits returned at once

  // TX gate — high means OK to send, low means stall
  output logic       credit_ok_p,    // Posted pool has credits
  output logic       credit_ok_np,   // Non-Posted pool has credits
  output logic       credit_ok_cpl,  // Completion pool has credits

  // Expose counts for coverage + assertions
  output logic [4:0] credits_p,
  output logic [4:0] credits_np,
  output logic [5:0] credits_cpl
);

  // ─── Three independent credit counters ──────────────────
  logic [4:0] cnt_p;    // Posted:     max 31 (5 bits)
  logic [4:0] cnt_np;   // Non-Posted: max 31 (5 bits)
  logic [5:0] cnt_cpl;  // Completion: max 63 (6 bits)

  // ─── Posted credits ─────────────────────────────────────
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      cnt_p <= CREDIT_INIT_P;
    else begin
      if (consume_valid && consume_type == POSTED && cnt_p > 0)
        cnt_p <= cnt_p - 1;
      if (return_valid && return_type == POSTED)
        cnt_p <= cnt_p + return_count[3:0];
    end
  end

  // ─── Non-Posted credits ──────────────────────────────────
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      cnt_np <= CREDIT_INIT_NP;
    else begin
      if (consume_valid && consume_type == NON_POSTED && cnt_np > 0)
        cnt_np <= cnt_np - 1;
      if (return_valid && return_type == NON_POSTED)
        cnt_np <= cnt_np + return_count[3:0];
    end
  end

  // ─── Completion credits ──────────────────────────────────
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      cnt_cpl <= CREDIT_INIT_CPL;
    else begin
      if (consume_valid && consume_type == COMPLETION && cnt_cpl > 0)
        cnt_cpl <= cnt_cpl - 1;
      if (return_valid && return_type == COMPLETION)
        cnt_cpl <= cnt_cpl + {1'b0, return_count[3:0]};
    end
  end

  // ─── TX gate outputs ─────────────────────────────────────
  assign credit_ok_p   = (cnt_p   > 0);
  assign credit_ok_np  = (cnt_np  > 0);
  assign credit_ok_cpl = (cnt_cpl > 0);

  // ─── Expose counters ─────────────────────────────────────
  assign credits_p   = cnt_p;
  assign credits_np  = cnt_np;
  assign credits_cpl = cnt_cpl;

endmodule
