# OPTIONAL helper (UNTESTED): creates orbit9.xise from the command line.
#   cd ise ; xtclsh create_ise_project.tcl
# If anything fails, create the project by hand as described in README.md - that is the
# supported route.
project new orbit9.xise
project set family "Spartan6"
project set device "xc6slx9"
project set package "tqg144"
project set speed "-3"
project set "Preferred Language" "VHDL"
project set "Simulator" "ISim (VHDL/Verilog)"
xfile add "../pkg/orbit9_pkg.vhd"
foreach f {adder mux2 pc sign_extend alu alu_control control_unit register_file instruction_memory data_memory orbit9_core orbit9_top} {
    xfile add "../src/$f.vhd"
}
xfile add "../sim/tb_orbit9.vhd" -view simulation
project set top "structural" "orbit9_top"
project close
