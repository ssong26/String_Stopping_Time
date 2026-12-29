# Final Output Manifest — `PC-90986`

## 1. Submitted Archive
- **Path**: `../PC-90986_explicit_upper_bound_submission.zip` (940 KB / 962,676 bytes, 36 files)
- **Top-level folder inside zip**: `PC-90986_explicit_upper_bound_submission/`
  - `paper.pdf` (1,378,362 bytes) — final rendered manuscript matching `paper.tex` (including Remarks 1–3 and AI Contribution & Acknowledgments)
  - `paper.tex` — arXiv / Overleaf-ready LaTeX source (standard packages only)
  - `ISSUE_DRAFT.md` — ready-to-post Physics Commons issue text
  - `README.md` — package overview and reproduction commands
  - `code/`:
    - `verify_all.py` + `check_output.txt` (`ALL ASSERTED CHECKS PASSED. CHECK 5 reports unresolved near-threshold cases separately.`)
    - `fast_search.c`, `test_extreme_roughness.c`, `scan_constant_vel.c`
  - `lean-mathlib/` (Lean `4.37.1` + Mathlib4 `v4.37.1`, 2,811 lines across 6 `.lean` files + `lakefile.toml`, `lean-toolchain`, `lake-manifest.json`, `README.md`; `.lake/` cache excluded):
    - `StringStopping/Basic.lean` (294 lines)
    - `StringStopping/Envelopes.lean` (581 lines)
    - `StringStopping/SpeedsAndSymmetry.lean` (600 lines)
    - `StringStopping/GapDecay.lean` (749 lines)
    - `StringStopping/MainTheorem.lean` (567 lines)
    - `StringStopping.lean` (20 lines, root exports + `#print axioms`)
  - `lean/` (pure Lean `4.37.1`, 726 lines, zero external dependencies):
    - `StringStoppingAlgebra.lean`, `lakefile.toml`, `lean-toolchain`, `lake-manifest.json`, `README.md`
  - `audit/`:
    - `RECORD.md`
    - `adversarial_audit_report.md`
    - `RESPONSE_round1.md`, `RESPONSE_round2.md`, `RESPONSE_round3.md`, `RESPONSE_round4.md`

## 2. Lean 4 Verification Status (Zero `sorry`, Zero Custom Axioms)
- **`lean-mathlib/`**: `lake build` exited with code 0 (5,965 jobs). All 13 audited theorems depend solely on `[propext, Classical.choice, Quot.sound]`.
  - *Assumed in `CharacteristicSolution`*: Section 2.1 Brézis (1973) ray representation + range preservation (`hA_range`, Lemma 2).
  - *Formally proved*: Lemmas 3–7, $L^1$-translation continuity, envelope collapse $W = 0$, ray equality on good labels strictly after `T_bound`, algebraic bound chain eq. `(2)`, and (for Proposition 8) ceiling/rounding and limiting-ratio steps.
  - *Proved analytically in `paper.tex`*: PDE-to-interface passage, Lemma 2, return from a.e. ray equality to $u_t \in C([0, \infty); L^2)$ at the closed endpoint, and the half-period reflection-cancellation integral $H(t)$ in Proposition 8.
- **`lean/`**: `lake build` exited with code 0 (5 jobs, 0 warnings); independently re-checked by reviewer under Lean `4.37.0` (`review3/core.log`, exit 0). All 16 audited theorems depend solely on `[propext, Classical.choice, Quot.sound]`.

## 3. Reproduction Commands
```bash
# Pure-Python verification suite (stdlib only)
python3 code/verify_all.py

# Optional C stress tests
cc -O3 code/scan_constant_vel.c -lm -o /tmp/scan_constant_vel && /tmp/scan_constant_vel
cc -O3 code/test_extreme_roughness.c -lm -o /tmp/test_extreme_roughness && /tmp/test_extreme_roughness
cc -O3 code/fast_search.c -lm -o /tmp/fast_search && /tmp/fast_search

# Lean 4 verification (requires Lean 4.37.1 / elan)
(cd lean && lake build)
(cd lean-mathlib && lake build)

# Recompile PDF from LaTeX (on any machine with TeX Live / Overleaf)
pdflatex paper.tex && pdflatex paper.tex
```
