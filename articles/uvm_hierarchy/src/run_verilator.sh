#!/bin/bash
set -e

sources=(./uvm/sc_uvm_pkg.sv)
case "$1" in
    tb_minimal|tb_antipattern) ;;
    *) sources+=(./test/test_pkg.sv) ;;
esac
sources+=("./test/$1.sv")

mkdir -p ./out/verilator
verilator --binary "${sources[@]}" \
    +incdir+./uvm/ --trace --trace-params --trace-structs -top-module $1 \
        -Mdir out/verilator
out/verilator/V$1