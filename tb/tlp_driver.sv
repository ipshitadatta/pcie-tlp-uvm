`include "uvm_macros.svh"
import uvm_pkg::*;
import tlp_pkg::*;

class tlp_driver extends uvm_driver #(tlp_seq_item);
  `uvm_component_utils(tlp_driver)

  // Virtual interface handle — connected in tb_top
  virtual interface tlp_if vif;

  function new(string name = "tlp_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual tlp_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "tlp_driver: no virtual interface found in config_db")
  endfunction

  task run_phase(uvm_phase phase);
    tlp_seq_item req;
    // Wait for reset to deassert
    @(posedge vif.clk iff vif.rst_n === 1'b1);
    forever begin
      seq_item_port.get_next_item(req);
      drive_tlp(req);
      seq_item_port.item_done();
    end
  endtask

  // ─── Drive one TLP onto the bus ──────────────────────────
  task drive_tlp(tlp_seq_item item);
    logic [127:0] hdr;

    // Build 128-bit header word
    case (item.tlp_type)
      MWR: begin
        // fmt=3'b011 (4DW MWr with data), type=5'b00000
        hdr[127:96] = {3'b011, 5'b00000, 1'b0, 3'b000, 4'b0000,
                       2'b00, item.length};
        hdr[95:64]  = {16'hCAFE, item.tag, 8'h00}; // req_id=0xCAFE
        hdr[63:32]  = item.address[63:32];
        hdr[31:0]   = {item.address[31:2], 2'b00};
      end
      MRD: begin
        // fmt=3'b001 (4DW MRd no data), type=5'b00000
        hdr[127:96] = {3'b001, 5'b00000, 1'b0, 3'b000, 4'b0000,
                       2'b00, item.length};
        hdr[95:64]  = {16'hCAFE, item.tag, 8'hFF};
        hdr[63:32]  = item.address[63:32];
        hdr[31:0]   = {item.address[31:2], 2'b00};
      end
      CPLD: begin
        // fmt=3'b010 (3DW CplD with data), type=5'b01010
        hdr[127:96] = {3'b010, 5'b01010, 1'b0, 3'b000, 4'b0000,
                       2'b00, item.length};
        hdr[95:64]  = {16'hBEEF, item.cpl_status, 1'b0,
                       12'(item.length * 4)};
        hdr[63:32]  = {16'hCAFE, item.tag, 8'h00};
        hdr[31:0]   = 32'b0;
      end
    endcase

    // Assert valid for one cycle with header
    @(posedge vif.clk);
    vif.tlp_valid <= 1'b1;
    vif.tlp_data  <= hdr;

    // Wait for ready
    @(posedge vif.clk iff vif.tlp_ready === 1'b1);
    vif.tlp_valid <= 1'b0;
    vif.tlp_data  <= 128'b0;

    // Drive payload DWORDs one per cycle
    foreach (item.data[i]) begin
      @(posedge vif.clk);
      vif.tlp_valid <= 1'b1;
      vif.tlp_data  <= {item.data[i], 96'b0};
      @(posedge vif.clk iff vif.tlp_ready === 1'b1);
      vif.tlp_valid <= 1'b0;
    end

    // One idle cycle between packets
    @(posedge vif.clk);
  endtask

endclass
