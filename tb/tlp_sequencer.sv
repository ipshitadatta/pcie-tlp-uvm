`include "uvm_macros.svh"
import uvm_pkg::*;
import tlp_pkg::*;

class tlp_sequencer extends uvm_sequencer #(tlp_seq_item);
  `uvm_component_utils(tlp_sequencer)

  function new(string name = "tlp_sequencer", uvm_component parent = null);
    super.new(name, parent);
  endfunction

endclass
