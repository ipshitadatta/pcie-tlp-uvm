import tlp_pkg::*;

module reg_file (
  input  logic        clk,
  input  logic        rst_n,

  // Write port
  input  logic        wr_en,
  input  logic [7:0]  wr_addr,   // byte address
  input  logic [31:0] wr_data,

  // Read port
  input  logic        rd_en,
  input  logic [7:0]  rd_addr,
  output logic [31:0] rd_data,

  // Status outputs
  output logic        mem_space_en,    // command reg bit 1
  output logic        bus_master_en    // command reg bit 2
);

  // ─── 16 x 32-bit register file ──────────────────────────
  logic [31:0] regs [0:REG_FILE_DEPTH-1];

  // ─── Reset / initialise to PCIe spec defaults ───────────
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      regs[0]  <= 32'hDEAD_10DE;  // Vendor ID (fake NVIDIA-ish) | Device ID
      regs[1]  <= 32'h0000_0000;  // Command | Status — reset 0
      regs[2]  <= 32'h0302_0000;  // Class code (display controller) | Rev ID
      regs[3]  <= 32'h0000_0000;  // BIST | Header | Lat timer | Cache line
      regs[4]  <= 32'hFFFF_FFF0;  // BAR0 — 64-bit, mem, prefetchable
      regs[5]  <= 32'hFFFF_FFFF;  // BAR1 — upper 32 of BAR0
      regs[6]  <= 32'h0000_0000;  // BAR2
      regs[7]  <= 32'h0000_0000;  // BAR3
      regs[8]  <= 32'h0000_0000;  // BAR4
      regs[9]  <= 32'h0000_0000;  // BAR5
      regs[10] <= 32'h0000_0000;  // Cardbus CIS
      regs[11] <= 32'hDEAD_10DE;  // Subsystem vendor | Subsystem ID
      regs[12] <= 32'h0000_0000;  // Expansion ROM
      regs[13] <= 32'h0000_0040;  // Cap ptr = 0x40 | reserved
      regs[14] <= 32'h0000_0000;  // reserved
      regs[15] <= 32'h0000_01FF;  // Int line | Int pin | Min Gnt | Max Lat
    end else if (wr_en) begin
      case (wr_addr[7:2])  // word-aligned index (byte addr >> 2)
        // Command register (offset 0x04) — RW
        6'h01: regs[1][15:0]  <= wr_data[15:0];
        // Status register (offset 0x06) — W1C on upper 16 bits
        // W1C: writing a 1 clears the bit, writing 0 has no effect
        6'h01: regs[1][31:16] <= regs[1][31:16] & ~wr_data[31:16];
        // BAR0 (offset 0x10) — RW
        6'h04: regs[4]        <= wr_data;
        // BAR1 (offset 0x14) — RW
        6'h05: regs[5]        <= wr_data;
        // All other registers are read-only — ignore writes
        default: ; // RO — no write
      endcase
    end
  end

  // ─── Read (combinational) ───────────────────────────────
  always_comb begin
    rd_data = 32'hDEAD_BEEF;  // default for unmapped
    if (rd_en)
      rd_data = regs[rd_addr[7:2]];
  end

  // ─── Status signal outputs ──────────────────────────────
  assign mem_space_en  = regs[1][1];   // Command reg bit 1
  assign bus_master_en = regs[1][2];   // Command reg bit 2

endmodule
