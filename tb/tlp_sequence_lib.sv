`include "uvm_macros.svh"
import uvm_pkg::*;
import tlp_pkg::*;

// ─── Base sequence ───────────────────────────────────────────
class tlp_base_seq extends uvm_sequence #(tlp_seq_item);
  `uvm_object_utils(tlp_base_seq)
  function new(string name = "tlp_base_seq");
    super.new(name);
  endfunction
endclass

// ─── Single MWr ──────────────────────────────────────────────
class tlp_mwr_seq extends tlp_base_seq;
  `uvm_object_utils(tlp_mwr_seq)

  function new(string name = "tlp_mwr_seq");
    super.new(name);
  endfunction

  task body();
    tlp_seq_item item;
    item = tlp_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with { tlp_type == MWR; length == 1; })
      `uvm_fatal("RAND", "MWr randomization failed")
    finish_item(item);
    `uvm_info("MWR_SEQ", $sformatf("Sent MWr: %s", item.convert2string()), UVM_LOW)
  endtask
endclass

// ─── Single MRd ──────────────────────────────────────────────
class tlp_mrd_seq extends tlp_base_seq;
  `uvm_object_utils(tlp_mrd_seq)

  function new(string name = "tlp_mrd_seq");
    super.new(name);
  endfunction

  task body();
    tlp_seq_item item;
    item = tlp_seq_item::type_id::create("item");
    start_item(item);
    if (!item.randomize() with { tlp_type == MRD; length == 1; })
      `uvm_fatal("RAND", "MRd randomization failed")
    finish_item(item);
    `uvm_info("MRD_SEQ", $sformatf("Sent MRd: %s", item.convert2string()), UVM_LOW)
  endtask
endclass

// ─── Sanity sequence: MWr then MRd ───────────────────────────
class tlp_sanity_seq extends tlp_base_seq;
  `uvm_object_utils(tlp_sanity_seq)

  function new(string name = "tlp_sanity_seq");
    super.new(name);
  endfunction

  task body();
    tlp_mwr_seq mwr = tlp_mwr_seq::type_id::create("mwr");
    tlp_mrd_seq mrd = tlp_mrd_seq::type_id::create("mrd");
    mwr.start(m_sequencer);
    mrd.start(m_sequencer);
  endtask
endclass

// ─── Random sequence: 50 mixed TLPs ──────────────────────────
class tlp_random_seq extends tlp_base_seq;
  `uvm_object_utils(tlp_random_seq)
  int unsigned num_pkts = 50;

  function new(string name = "tlp_random_seq");
    super.new(name);
  endfunction

  task body();
    tlp_seq_item item;
    repeat (num_pkts) begin
      item = tlp_seq_item::type_id::create("item");
      start_item(item);
      if (!item.randomize())
        `uvm_fatal("RAND", "Random TLP randomization failed")
      finish_item(item);
    end
    `uvm_info("RAND_SEQ", $sformatf("Sent %0d random TLPs", num_pkts), UVM_LOW)
  endtask
endclass
