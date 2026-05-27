import tlp_pkg::*;

interface tlp_if (input logic clk);
  logic                      rst_n;
  logic                      tlp_valid;
  logic [TLP_DATA_WIDTH-1:0] tlp_data;
  logic                      tlp_ready;
  logic                      pkt_valid;
  tlp_header_t               pkt_header;
  logic                      credit_ok_p;
  logic                      credit_ok_np;
  logic                      credit_ok_cpl;
endinterface
