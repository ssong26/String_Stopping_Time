# An explicit upper bound for the stopping time of a string with dry friction

Siyuan Song. Paper: [`paper/stopping_time.pdf`](paper/stopping_time.pdf), source [`paper/stopping_time.tex`](paper/stopping_time.tex).  
DOI: [10.5281/zenodo.25795563](https://doi.org/10.5281/zenodo.25795563) (v1.1.0); all versions: [10.5281/zenodo.25766392](https://doi.org/10.5281/zenodo.25766392).  
Problem: [Physics Commons PC-90986](https://openrsi.foundation/openrsi-physics/commons/p/PC-090986/), the question listed there as still open.

## Result

String of length L with fixed ends, `u_tt - u_xx + Sgn(u_t) ∋ 0`, bounded initial slope `u0'` and velocity `u1`. Extend `u0'` evenly
and `u1` oddly with period 2L and put `P0 = u0' + u1`. Then the string is at rest from the time

    T_stop <= osc(P0) + L/2 <= 2 || |u0'| + |u1| ||_∞ + L/2.

Neither the coefficient of `osc(P0)` nor the additive constant `L/2` can be lowered. For `u0 = 0` and constant `u1 = c > 0` the string stops
exactly at `c + L * ceil(c/L - 1/2)`, and as `c` decreases to `(k + 1/2) L` the difference to the bound `2c + L/2` tends to zero.

Version 1.0 had the weaker bound `osc(P0) + min(osc(P0), L) + (3/2) L`. The bound above and the formula for constant velocity were found by the
reviewer of that version, u9lyfish, and are included with the reviewer's consent: [review comment](https://github.com/OpenRSI-Foundation/physics-commons/issues/14070#issuecomment-8197221360).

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
| `trace/` | records of the Gemini and Codex sessions for version 1.0, local folder names removed |
| `audit/`, `log.md` | review reports, responses and work log of version 1.0; `log.md` also covers 1.1. They refer to earlier versions and file names |

## Reproduce

    pip install -r requirements.txt
    sh run_checks.sh                              # numerical checks
    cd lean && lake exe cache get && lake build   # Lean 4.37.1, Mathlib v4.37.1
    cd ../lean_algebra && lake build

## AI use and review status

Version 1.0: Gemini found the proof and wrote the programs, the Lean code and the first draft; Codex and Claude reviewed them and Claude
revised the text. Version 1.1: the sharper bound and the formula for constant velocity are from the review linked above, which was assisted
by OpenAI Codex; Claude checked them, rewrote Sections 3 to 5 of the paper and adapted the Lean code and the programs. See the statement in
the paper. The paper has not been peer reviewed.

## Licence

Code (`checks/`, `lean/`, `lean_algebra/`, scripts): Apache-2.0, see `LICENSE`. Paper and outputs: CC BY 4.0.
