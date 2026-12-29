# Point-by-Point Response to Round-3 Review (`review3/README.md`)

We thank the reviewer for the thorough Round-3 audit and the acceptance recommendation for the analytical manuscript. All minor wording and scope-boundary items have been addressed:

1. **Exact Lean 4 + Mathlib4 scope boundary (`paper.tex`, `paper.pdf`, `ISSUE_DRAFT.md`, `submission/README.md`, `lean-mathlib/README.md`):**
   - Explicitly stated that `CharacteristicSolution` includes range preservation (`hA_range`, Lemma 2), and that `lean-mathlib/` formally proves Lemmas 3–7, $L^1$-translation continuity, envelope collapse $W = 0$, and ray equality on good labels strictly after the stated bound, together with the algebraic bound chain eq. `(2)`.
   - Explicitly listed the analytical steps remaining in `paper.tex`: passage from the PDE energy solution to the characteristic interface, Lemma 2 (range preservation), return from a.e. ray equality to $u_t(t, \cdot) = 0$ in $L^2(0, L)$ including the closed endpoint $t = T_{\mathrm{bound}}$ via $u_t \in C([0, \infty); L^2)$, and the half-period reflection-cancellation integral $H(t)$ of Proposition 8.
   - Narrowed the Proposition 8 Lean claim to the ceiling/rounding step (given `hH` and `hub`) and the limiting-ratio squeeze (given the two-sided bracket).
   - Narrowed the standalone `lean/StringStoppingAlgebra.lean` description to the rational algebraic steps of Proposition 9, the Rankine–Hugoniot flux balance, and single-step properties of the discrete pairing update.
2. **Table 1 caption:** Added an explicit reference to both Lemma 7 and the strip-averaging step in the proof of Theorem 1 for the continuum decay inequality.
3. **Relative paths:** Replaced local absolute paths with relative `cd lean-mathlib` / `cd lean` commands in `lean-mathlib/README.md` and `lean/README.md`.
4. **AI Contribution & Acknowledgments:** Credited Codex (Astra-6.3 light) for independent adversarial review, blind numerical stress testing, and suggesting the half-period reflection-cancellation lower-bound proof in Proposition 8.
