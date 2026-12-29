# An explicit upper bound for the stopping time of a string with dry friction

Siyuan Song. Paper: [`paper/stopping_time.pdf`](paper/stopping_time.pdf), source [`paper/stopping_time.tex`](paper/stopping_time.tex).  
DOI: [10.5281/zenodo.25766393](https://doi.org/10.5281/zenodo.25766393) (v1.0.1).  
Problem: [Physics Commons PC-90986](https://openrsi.foundation/openrsi-physics/commons/p/PC-090986/), the question listed there as still open.

## Result

String of length L with fixed ends, `u_tt - u_xx + Sgn(u_t) ∋ 0`, bounded initial slope `u0'` and velocity `u1`. Extend `u0'` evenly
and `u1` oddly with period 2L and put `P0 = u0' + u1`. Then the string is at rest from the time

    T_stop <= osc(P0) + min(osc(P0), L) + (3/2) L <= 2 || |u0'| + |u1| ||_∞ + (5/2) L.

The coefficient of `osc(P0)` in `osc(P0) + (5/2) L` cannot be lowered: Cabannes' triangular strings stop exactly at `osc(P0)`.
The best additive constant is open.

That every such string stops was proved before by X. Zhang and Z. Cui
([#9736](https://github.com/OpenRSI-Foundation/physics-commons/issues/9736)), without a bound on the time. The envelopes used here are theirs.

## Contents

| Folder | Content |
|---|---|
| `paper/` | the paper |
| `lean/` | Lean 4 + Mathlib formalization, starting from the characteristic form of the equation; see `lean/README.md` for the scope |
| `lean_algebra/` | Lean file without Mathlib that checks algebraic steps |
| `checks/` | numerical checks, not part of the proof |
| `outputs/` | outputs of `run_checks.sh` |
| `trace/` | records of the Gemini and Codex sessions, local folder names removed |
| `audit/`, `log.md` | review reports, responses and work log; they refer to earlier versions and file names |

## Reproduce

    pip install -r requirements.txt
    sh run_checks.sh                              # numerical checks
    cd lean && lake exe cache get && lake build   # Lean 4.37.1, Mathlib v4.37.1
    cd ../lean_algebra && lake build

## AI use and review status

Gemini found the proof and wrote the programs, the Lean code and the first draft; Codex and Claude reviewed them and Claude revised the
text. See the statement in the paper. The paper has not been peer reviewed.

## Licence

Code (`checks/`, `lean/`, `lean_algebra/`, scripts): Apache-2.0, see `LICENSE`. Paper and outputs: CC BY 4.0.
