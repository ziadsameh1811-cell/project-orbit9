# ORBIT 9: The Lost Galaxy — VHDL version (Xilinx ISE 14.7)

Single-cycle MIPS-subset processor (lw, sw, beq, j, add, sub, and, or, slt) running the
"ORBIT 9" satellite-rescue program. This is a line-by-line VHDL-93 conversion of the original
Verilog project; behaviour, program, memory contents and test cases are unchanged.

## IMPORTANT: verification status (please read)

The conversion was done in an environment with **no VHDL simulator and no Xilinx tools**.
Therefore:

* **The VHDL has NOT been compiled and NOT been simulated** — not in ISE, ISim, GHDL or anything else.
  No waveform was generated, and none is included.
* What *was* checked (with scripts, not a VHDL compiler):
  * a Python reference model of the original Verilog reproduces all expected values in the
    original testbench and the instruction counts 72 / 56 / 41 from the old README;
  * the instruction ROM and initial data memory in the VHDL are identical to the Verilog
    (generated from / compared against the Verilog source);
  * every entity matches its component declaration in the package, every port map names exactly
    the ports of its entity (18 instantiations), parentheses are balanced;
  * the testbench's expected values and counts equal the reference model's.
* `sim/expected_trace.txt` is the trace produced by that **Python model** (not by a simulator).
  After you simulate, compare it with the `orbit9_trace.txt` that ISim writes (`diff`/`fc`) — they
  should be identical.

Expect that ISE may still report a small syntax/semantic error on first compile; see
"If you get a compile error" below.

## Folder layout

```
ORBIT9_VHDL/
├── pkg/orbit9_pkg.vhd          package + package body (types, encodings, text helpers, components)
├── src/                        design sources (add all of these to the ISE project)
│   ├── orbit9_top.vhd          TOP LEVEL - same 6 ports as the Verilog top
│   ├── orbit9_core.vhd         the full datapath (structure of the old orbit9_top.v) + dbg_* ports
│   ├── pc.vhd  adder.vhd  mux2.vhd  sign_extend.vhd  alu.vhd  alu_control.vhd
│   ├── control_unit.vhd  register_file.vhd  instruction_memory.vhd  data_memory.vhd
├── sim/
│   ├── tb_orbit9.vhd           testbench (Simulation only)
│   └── expected_trace.txt      reference trace from the Python model of the Verilog design
├── ise/
│   ├── orbit9_sim.prj          ISim/fuse project file (command-line flow)
│   ├── run_isim.bat / .sh      command-line ISim run (fuse + simulate)
│   ├── isim_run.tcl            "run all; exit"
│   ├── create_ise_project.tcl  optional xtclsh script to create orbit9.xise (untested)
│   └── ghdl_run.sh             optional GHDL run (untested)
├── gui/orbit9_gui.html         unchanged viewer (loads orbit9_trace.txt)
└── docs/README_AR.md           Arabic notes, updated for VHDL
```

## Verilog → VHDL mapping

| Verilog | VHDL |
|---|---|
| adder, mux2 (`#(WIDTH)`), pc, sign_extend, alu, alu_control, control_unit, register_file, instruction_memory, data_memory | same names, one entity each in `src/` (mux2: `generic WIDTH`) |
| orbit9_top | `orbit9_top` (same 6 ports) instantiating `orbit9_core` (the original structure: 4 mux2, 2 adders, etc.) |
| `sign_extend` ports `in` / `out` | `data_in` / `data_out` (`in`/`out` are VHDL reserved words) |
| shared constants/encodings | `pkg/orbit9_pkg.vhd` (opcodes, ALUOp, funct, ALU codes, types) |
| `$fdisplay` hex formatting | `to_hex_str` / `to_bin_str` in the package body (VHDL-93 has no `to_hstring`) |
| testbench `dut.u_dmem.mem[k]`, `dut.reg_dst` … | not expressible in VHDL-93/ISim 14.7 → `dbg_*` ports on `orbit9_core` / `data_memory` |

### Two deliberate, minimal deviations (both forced by the language)

1. **Test-access ports.** Verilog testbenches can reach into the DUT (`dut.u_dmem.mem[...]`); VHDL-93
   cannot (external names are VHDL-2008, unsupported by ISE 14.7). So the testbench needs real ports.
   They were added to `data_memory` and `orbit9_core` (the `dbg_*` ports), and `orbit9_top` ties them
   off, so **the top-level interface and the synthesizable design are unchanged**. The testbench
   simulates `orbit9_core` and, in parallel, the real `orbit9_top`, and checks that they behave
   identically during test 1.
2. **Power-up values.** `pc` and the register file have an initial value of 0 (Verilog starts with `X`
   until reset). The first reset clears them anyway; this only avoids `U` warnings at time 0.

Trace file detail: for `beq` lines the last column (write data) is not meaningful; as in the
Verilog design it shows `write_back`, i.e. the ALU result (e.g. `fffffff0`). The GUI ignores it
unless RegWrite/MemWrite is set. (The demo data embedded in the GUI shows `00000000` there.)

## Open, compile and simulate in ISE 14.7 (GUI)

1. **File → New Project.** Name `orbit9`, Top-level source type: **HDL**.
2. Family **Spartan6**, Device **XC6SLX9**, Package **TQG144**, Speed **-3**,
   Simulator **ISim (VHDL/Verilog)**, Preferred Language **VHDL**.
3. **Project → Add Source…** add `pkg/orbit9_pkg.vhd` and every file in `src/`
   (ISE works out the compile order itself; the package is compiled first).
4. **Project → Add Source…** add `sim/tb_orbit9.vhd`, Association = **Simulation**.
5. In the Hierarchy pane set **View: Simulation**, select `tb_orbit9`.
6. Under *ISim Simulator* run **Behavioral Check Syntax**, then **Simulate Behavioral Model**.
7. In the ISim console type `restart`, then `run all`. The simulation stops by itself when the
   testbench is done (the clock process stops). If ISim asks something at the end, answer **No**
   to closing the program.
8. Expected console lines (Notes): `PASS: test N mem[..] = ..` for every check,
   `Test 1 finished in 72 instructions` (56 for test 2, 41 for test 3), `PASS: test N instruction
   count = ..`, and finally **`ALL TESTS PASSED`**. Any `FAIL:` line is reported as an error.
9. `orbit9_trace.txt` is written to ISim's working directory (the project folder, as before).
   Compare with `sim/expected_trace.txt`, or load it in `gui/orbit9_gui.html`.
10. Waveforms: in the Instance/Object panes drag `clk`, `reset`, `pc_out`, `instruction`, `alu_result`,
    `halted` into the wave window, then `restart` and `run all` (or `run 2 us`; the whole test run takes
    well under 3 µs of simulated time).

### Command-line alternative (untested)

From an *ISE Design Suite Command Prompt*: `cd ise` then `run_isim.bat` (Linux: `source .../settings64.sh; ./run_isim.sh`).

### Synthesis (optional)

*View: Implementation*, select `orbit9_top`, **Synthesize – XST**. As in the original project there is
no UCF/board constraint file; the design is meant for simulation (its 99 output/input pins
would not fit a real board without a wrapper anyway).

## If you get a compile error

Because it could not be compiled here, please send me the exact message (file + line) and I will fix it.
Spots most likely to need attention in a strict ISE 14.7 run: the constant case-choices from the package
(`when OP_LW =>` — if rejected, replace with the literal bit strings, whose values are listed in
`pkg/orbit9_pkg.vhd`), and port-map actuals that are literals (`x"00000004"`, `'0'`) in `orbit9_core` /
`orbit9_top` (if rejected, declare a constant or signal and connect that).

## Test cases (unchanged)

| Test | Link | Satellite signals | Priorities | Chosen sat | Failed tries | Send order | Status | Diff | Instr. |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 0,0,1,1 | 35,80,55 | 2,9,5 | 2 | 2 | P2, P3, P1 | 1 | 45 | 72 |
| 2 | 1,1,1,1 | 90,40,60 | 7,3,8 | 1 | 0 | P3, P1, P2 | 1 | 0 | 56 |
| 3 | 0,0,0,0 | 35,80,55 | 2,9,5 | 0 | 4 | none | 2 | 0 | 41 |
