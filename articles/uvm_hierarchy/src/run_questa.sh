#!/bin/bash
set -e

sources=(./uvm/sc_uvm_pkg.sv)
case "$1" in
    tb_minimal|tb_antipattern) ;;
    *) sources+=(./test/test_pkg.sv) ;;
esac
sources+=("./test/$1.sv")

mkdir -p ./out/questa
vlog "${sources[@]}" \
    +incdir+./uvm/ -work ./out/work -l ./out/questa/compile.log
vsim -c $1 -do "run -a; quit -f" -work ./out/work -l ./out/questa/sim.log
