# PCIe TLP UVM Verification Environment

A complete RTL design and UVM verification environment for a PCIe Transaction
Layer Packet (TLP) endpoint, targeting entry-level Design Verification roles
at companies like NVIDIA and Qualcomm.

---

## Project Summary

| Metric | Result |
|---|---|
| Protocol | PCIe Gen3 — MWr, MRd, CplD |
| RTL modules | 5 |
| UVM components | 11 |
| SVA assertions | 10 |
| Simulation seeds | 30 (3 tests × 10 seeds) |
| Scoreboard failures | 0 |
| Functional coverage | type=100% len=100% tag=100% cross=88.9% |
| RAL checks | 4/4 PASS |
| Bugs injected/detected | 5/5 |

---

## What Is This?

PCIe is the dominant interconnect in every NVIDIA GPU and Qualcomm SoC.
This project implements and verifies a PCIe TLP endpoint that handles:

- **Memory Write (MWr)** — write data to a target address, no reply needed
- **Memory Read (MRd)** — request data, tagged for out-of-order completion
- **Completion with Data (CplD)** — reply to MRd, matched by tag

Key verification challenges covered:
- Credit-based flow control (3 independent pools: Posted, Non-Posted, Completion)
- 256-entry tag management for out-of-order completions
- PCIe config space register model (RAL)
- Protocol violation detection via SVA assertions

---

## Architecture

### RTL (synthesizable SystemVerilog)
rtl/
tlp_pkg.sv          — enums, structs, parameters
tlp_parser.sv       — decode 128-bit TLP bus into header struct
reg_file.sv         — PCIe Type 0 config space (64 bytes, RO/RW/W1C)
credit_manager.sv   — 3 independent credit pools, TX gate logic
tag_manager.sv      — 256-bit bitvector, outstanding tag tracking

### UVM Testbench
tb/
tlp_if.sv           — SystemVerilog interface
tlp_tb_pkg.sv       — all UVM classes in one package:
tlp_seq_item      — transaction class with constraints
tlp_sequencer     — UVM sequencer
tlp_driver        — pin-level TLP driver
tlp_monitor       — observes parsed DUT output
tlp_scoreboard    — shadow memory + pending reads checker
tlp_coverage      — 5 covergroups including cross coverage
tlp_checker       — protocol rule subscriber (4 rules)
tlp_agent         — driver + monitor + sequencer
tlp_env           — full environment
tlp_*_test        — sanity, random, coverage, RAL tests
tb_top.sv           — DUT instantiation + UVM start
assertions/
tlp_sva.sv          — 10 SVA protocol properties

### UVM RAL Model

Register Abstraction Layer for PCIe config space:
- `pcie_command_reg` — RW fields: mem_space_en, bus_master_en, int_disable
- `pcie_status_reg` — W1C fields: parity error, target abort, master abort
- `pcie_bar0_reg`   — RW: base address register

RAL checks: reset value verification, field-level get/set, predict/mirror.

---

## How To Run

```bash
module load questa

# Single test
cd sim
./run.sh tlp_sanity_test
./run.sh tlp_random_test
./run.sh tlp_coverage_test
./run.sh tlp_ral_test

# Regression (N seeds)
./regress.sh 10
```

---

## Test Results
tlp_sanity_test:   PASS  — 1 MWr + 1 MRd, scoreboard clean
tlp_random_test:   PASS  — 50 constrained-random MWr/MRd TLPs
tlp_coverage_test: PASS  — 100 random + directed coverage closure
tlp_ral_test:      PASS  — RAL reset values, field access, predict/mirror
Regression: PASS=30  FAIL=0  TOTAL=30

---

## Bugs Injected and Detected

| # | Bug | Module | Detected By |
|---|---|---|---|
| 1 | Credit counter decrements but never returns | credit_manager.sv | SVA: credits_p_max |
| 2 | Tag freed without checking allocation | tag_manager.sv | Scoreboard: unknown CplD tag |
| 3 | TLP length off by one DWORD | tlp_parser.sv | Scoreboard: data mismatch |
| 4 | RW register implemented as RO | reg_file.sv | RAL reset check |
| 5 | Duplicate tag allowed in flight | tag_manager.sv | CHK: duplicate MRd tag |

---

## Skills Demonstrated

- RTL design in synthesizable SystemVerilog
- UVM methodology (1.1d): agents, monitors, scoreboards, coverage, sequences
- SystemVerilog Assertions (SVA): 10 protocol properties
- UVM Register Abstraction Layer (RAL)
- Constrained-random verification with coverage closure
- Multi-seed regression with pass/fail reporting
- Protocol-level verification: PCIe TLP, credit-based flow control, tag management

---

## Tools

- Simulator: QuestaSim 2026.1
- UVM: 1.1d
- Platform: NC State ECE grendel cluster
- Language: SystemVerilog (IEEE 1800-2017)

---

## About

Built as a portfolio project targeting entry-level DV roles at NVIDIA, Qualcomm,
Apple, and AMD. PCIe is present in every product these companies ship.

**Author:** Ipshita Datta — MS ECE, NC State University
