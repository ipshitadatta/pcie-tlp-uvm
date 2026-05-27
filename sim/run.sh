#!/bin/bash
set -e

RTL_DIR="../rtl"
TB_DIR="../tb"
AST_DIR="../assertions"
UVM_HOME="/mnt/apps/public/COE/mg_apps/questa2026.1/questasim/verilog_src/uvm-1.1d/src"
UVM_DPI="/mnt/apps/public/COE/mg_apps/questa2026.1/questasim/uvm-1.1d/linux_x86_64/uvm_dpi"
TEST=${1:-tlp_sanity_test}

echo "=== Cleaning work library ==="
rm -rf work
vlib work

echo "=== Compiling RTL ==="
vlog -sv \
  +incdir+${RTL_DIR} \
  ${RTL_DIR}/tlp_pkg.sv \
  ${RTL_DIR}/tlp_parser.sv \
  ${RTL_DIR}/reg_file.sv \
  ${RTL_DIR}/credit_manager.sv \
  ${RTL_DIR}/tag_manager.sv

echo "=== Compiling Assertions ==="
vlog -sv \
  +incdir+${RTL_DIR} \
  ${AST_DIR}/tlp_sva.sv

echo "=== Compiling TB ==="
vlog -sv \
  +incdir+${TB_DIR} \
  +incdir+${RTL_DIR} \
  +incdir+${UVM_HOME} \
  ${UVM_HOME}/uvm_pkg.sv \
  ${TB_DIR}/tlp_if.sv \
  ${TB_DIR}/tlp_tb_pkg.sv \
  ${TB_DIR}/tb_top.sv

echo "=== Running: ${TEST} ==="
vsim -batch -do "run -all; quit -f" \
  +UVM_TESTNAME=${TEST} \
  +UVM_VERBOSITY=UVM_LOW \
  -sv_seed random \
  -sv_lib ${UVM_DPI} \
  work.tb_top

echo "=== Done ==="
