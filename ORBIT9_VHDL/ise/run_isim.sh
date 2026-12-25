#!/bin/sh
# Command-line ISim run (Xilinx ISE 14.7). Source the ISE settings first, e.g.
#   source /opt/Xilinx/14.7/ISE_DS/settings64.sh
cd "$(dirname "$0")" || exit 1
fuse work.tb_orbit9 -prj orbit9_sim.prj -o tb_orbit9_isim || exit 1
./tb_orbit9_isim -tclbatch isim_run.tcl
