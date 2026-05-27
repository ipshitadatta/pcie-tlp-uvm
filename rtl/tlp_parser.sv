import tlp_pkg::*;

module tlp_parser (
  input  logic                      clk,
  input  logic                      rst_n,

  // Raw TLP input (128-bit bus = 4 DWORDs)
  input  logic                      tlp_valid,
  input  logic [TLP_DATA_WIDTH-1:0] tlp_data,
  output logic                      tlp_ready,

  // Parsed output
  output logic                      pkt_valid,
  output tlp_header_t               pkt_header,
  output logic [31:0]               pkt_data [0:MAX_PAYLOAD-1],
  output logic [4:0]                pkt_len    // actual payload DWORDs
);

  // ─── Internal ───────────────────────────────────────────
  logic [2:0]  fmt;
  logic [4:0]  typ;
  logic [9:0]  length;
  logic [7:0]  tag;
  logic [15:0] req_id;
  logic [63:0] address;
  logic [2:0]  cpl_status;
  logic [11:0] byte_count;

  // ─── DWord extraction from 128-bit bus ──────────────────
  // DW0 = bits[127:96], DW1 = bits[95:64], DW2 = bits[63:32], DW3 = bits[31:0]
  logic [31:0] dw0, dw1, dw2, dw3;
  assign dw0 = tlp_data[127:96];
  assign dw1 = tlp_data[95:64];
  assign dw2 = tlp_data[63:32];
  assign dw3 = tlp_data[31:0];

  // ─── Header decode (combinational) ──────────────────────
  assign fmt    = dw0[28:26];
  assign typ    = dw0[20:16];
  assign length = dw0[9:0];

  // ─── TLP type decode ─────────────────────────────────────
  tlp_type_e decoded_type;

  always_comb begin
    decoded_type = MWR; // default
    casez ({fmt, typ})
      8'b010_00000 : decoded_type = MWR;   // 3DW MWr
      8'b011_00000 : decoded_type = MWR;   // 4DW MWr
      8'b000_00000 : decoded_type = MRD;   // 3DW MRd
      8'b001_00000 : decoded_type = MRD;   // 4DW MRd
      8'b010_01010 : decoded_type = CPLD;  // CplD
      default      : decoded_type = MWR;
    endcase
  end

  // ─── Field extraction per type ──────────────────────────
  always_comb begin
    req_id     = dw1[31:16];
    tag        = dw1[15:8];
    byte_count = 12'b0;
    cpl_status = 3'b0;
    address    = 64'b0;

    case (decoded_type)
      MWR, MRD: begin
        // 4DW addressing: DW2 = addr[63:32], DW3 = addr[31:2] + reserved
        address = {dw2, dw3[31:2], 2'b00};
      end
      CPLD: begin
        cpl_status = dw1[14:12];
        byte_count = {dw1[11:0]};
        // DW2 = lower addr, requester ID already in dw1
        address    = {32'b0, dw2};
      end
    endcase
  end

  // ─── Output registration ────────────────────────────────
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      pkt_valid             <= 1'b0;
      pkt_header.tlp_type   <= MWR;
      pkt_header.length     <= 10'b0;
      pkt_header.requester_id <= 16'b0;
      pkt_header.tag        <= 8'b0;
      pkt_header.address    <= 64'b0;
      pkt_header.cpl_status <= 3'b0;
      pkt_header.byte_count <= 12'b0;
      pkt_len               <= 5'b0;
    end else if (tlp_valid && tlp_ready) begin
      pkt_valid                 <= 1'b1;
      pkt_header.tlp_type       <= decoded_type;
      pkt_header.length         <= length;
      pkt_header.requester_id   <= req_id;
      pkt_header.tag            <= tag;
      pkt_header.address        <= address;
      pkt_header.cpl_status     <= cpl_status;
      pkt_header.byte_count     <= byte_count;
      pkt_len                   <= (length > MAX_PAYLOAD) ? MAX_PAYLOAD : length[4:0];
    end else begin
      pkt_valid <= 1'b0;
    end
  end

  // Always ready to accept (no backpressure in this design)
  assign tlp_ready = 1'b1;

  // Initialise data array
  initial foreach (pkt_data[i]) pkt_data[i] = 32'b0;

endmodule
