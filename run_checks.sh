#!/bin/sh
# Numerical checks; not part of the proof. About two minutes.
set -e
cd "$(dirname "$0")"; mkdir -p outputs build
python3 checks/verify_all.py > outputs/verify_all.txt
python3 checks/independent_simulation.py > outputs/independent_simulation.txt
for f in scan_constant_vel test_extreme_roughness fast_search; do
  cc -O3 checks/$f.c -lm -o build/$f && ./build/$f > outputs/$f.txt
done
tail -n 1 outputs/verify_all.txt
