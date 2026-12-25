#!/bin/sh
# OPTIONAL (UNTESTED): same check with the open-source GHDL simulator, if you have it.
cd "$(dirname "$0")" || exit 1
mkdir -p ghdl_work && cd ghdl_work || exit 1
ghdl -a --std=93c ../../pkg/orbit9_pkg.vhd ../../src/*.vhd ../../sim/tb_orbit9.vhd &&
ghdl -e --std=93c tb_orbit9 && ghdl -r --std=93c tb_orbit9
