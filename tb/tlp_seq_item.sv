`include "uvm_macros.svh"
import uvm_pkg::*;
import tlp_pkg::*;

class tlp_seq_item extends uvm_sequence_item;
  `uvm_object_utils(tlp_seq_item)

  // ─── Randomisable fields ─────────────────────────────────
  rand tlp_type_e   tlp_type;
  rand logic [7:0]  tag;
  rand logic [63:0] address;
  rand logic [9:0]  length;       // payload in DWORDs
  rand logic [31:0] data [];      // dynamic array, sized to length
  rand logic [2:0]  cpl_status;   // for CplD only

  // ─── Constraints ─────────────────────────────────────────
  constraint c_length {
    length inside {[1:MAX_PAYLOAD]};
  }

  constraint c_addr_aligned {
    address[1:0] == 2'b00;        // must be DWORD-aligned
  }

  constraint c_addr_range {
    address inside {[64'h0000_0000:64'h0000_FFFF]};  // 64KB window
  }

  constraint c_tag_range {
    tag inside {[0:MAX_TAGS-1]};
  }

  constraint c_data_size {
    data.size() == length;
  }

  constraint c_cpl_status_mostly_ok {
    cpl_status dist { 3'b000 := 90, 3'b001 := 5, 3'b100 := 5 };
  }

  // ─── Constructor ─────────────────────────────────────────
  function new(string name = "tlp_seq_item");
    super.new(name);
  endfunction

  // ─── Convert to string (for UVM log messages) ────────────
  function string convert2string();
    return $sformatf("type=%s tag=0x%02h addr=0x%016h len=%0d",
                     tlp_type.name(), tag, address, length);
  endfunction

endclass
