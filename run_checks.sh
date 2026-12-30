#!/bin/sh
# Numerical checks; not part of the proof. The programs run at the same time; about one minute.
set -e
cd "$(dirname "$0")"; mkdir -p outputs build
for f in scan_constant_vel test_extreme_roughness fast_search; do cc -O3 checks/$f.c -lm -o build/$f; done
pids=""
for f in verify_all independent_simulation constant_velocity_exact; do
  python3 checks/$f.py > outputs/$f.txt & pids="$pids $!"
done
for f in scan_constant_vel test_extreme_roughness fast_search; do
  ./build/$f > outputs/$f.txt & pids="$pids $!"
done
for p in $pids; do wait "$p"; done
tail -n 1 outputs/verify_all.txt
