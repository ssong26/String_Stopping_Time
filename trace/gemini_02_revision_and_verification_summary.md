# Summary of Proof Evolution, Revisions & Verification

## 1. Core Mathematical Result (Unchanged Across All Audits)
For every $L > 0$ and $(u_0, u_1) \in (W^{1,\infty}(0, L) \cap H_0^1(0, L)) \times L^\infty(0, L)$ (with $P_0 = u_0' + u_1$ on $\mathbb{T}_{2L}$):
$$T_{\mathrm{stop}}(u_0, u_1) \le \operatorname{osc}(P_0) + \min\bigl(\operatorname{osc}(P_0), L\bigr) + \frac{3}{2}L \le \operatorname{osc}(P_0) + \frac{5}{2}L \le 2\bigl\|\,|u_0'| + |u_1|\,\bigr\|_{L^\infty(0, L)} + \frac{5}{2}L.$$
No BV, continuity, or derivative assumptions are required.

### Evolution of the Proof
1. **First-principles framework (`notes/01`–`03`)**: Pairwise characteristic PDE, uniform $L^\infty$ convergence, parabolic exact family, and explicit linear-time large-amplitude oscillation contraction ($D > 32L \implies \Delta D \le -0.05L$ per $9L$).
2. **Audit of `#9736` (`solution/complete_proof.md`)**: Verified Zhang & Cui's qualitative proof and isolated why its weak-$\ast$ averaging step gave no explicit time bound.
3. **Explicit upper bound breakthrough (`solution/explicit_upper_bound_proof.md`)**: Replaced weak-$\ast$ averaging with (i) $P$-Cutoff Equivalence Lemma, (ii) odd-friction antisymmetry $(\star)$ + disjoint contact sets giving $W_1 + W_2 \le -2$ a.e. outside $B$, and (iii) $L^1$-translation collapse along both symmetry diagonals $x = 0$ and $x = L$.
4. **Sharpness strengthened in Review Round 1 (Proposition 8)**: Added a rigorous half-period reflection-cancellation integral proof of $2c - L < T_{\mathrm{stop}}(c) \le 2c + \frac{5}{2}L$ for constant-velocity data, proving $T/c \to 2$ and $T/\operatorname{osc}(P_0) \to 1$ as $c \to \infty$ at fixed $L$.

---

## 2. All Issues Caught & Resolved Across Audits

| Stage | Issue / Finding | Category | Resolution |
|---|---|---|---|
| **Internal Blind Referee** (`solution/adversarial_audit_report.md`) | Verdict `MINOR_REVISIONS` (0 fatal flaws); 8 self-containment & clarity refinements | Rigor / Exposition | Inlined 3 auxiliary lemmas, added range preservation proof, justified boundary Dirac-free odd extension, cited Rademacher, fixed $W$ notation collision, tightened shifted-box coincidence and $T=s_*$ contradiction. |
| **Review Round 1 — R1** (`review/REPORT.md`) | Abstract cited unproved fixed-$k$ right-limit peak as sharpness proof | Scientific rigor | Demoted fixed-$k$ right-limit to conjecture; added rigorous **Proposition 8** ($2c - L < T \le 2c + \frac{5}{2}L$). *(Noted minor $-2\varepsilon$ vs. $-\varepsilon$ algebra slip in reviewer's remark.)* |
| **Review Round 1 — R2** | CHECK 2 only asserted `T <= bound`; near-threshold numerical detectors miss jumps | Numerical rigor | Converted CHECK 2 to two-sided bracket spot check; added **CHECK 5** near $c = 0.5L$ documenting unresolved regimes. |
| **Review Round 1 — R3** | Symmetrizing an arbitrary full-line Borel representative does not ensure everywhere periodicity; implicit weak-$\ast$ limit | Measure theory | Defined $\tilde{f}$ on $(0, L)$ first, clipped to $[-1, 1]$, extended oddly, set $0$ on $L\mathbb{Z}$ and $\{t=0\}$, copied $P$-periodically; wrote out $f_n v_n = |v_n| \to fv = |v|$ explicitly. |
| **Review Round 1 — R4** | CHECK 3 tested only $U$ cutoff and lacked mesh refinement / slope diagnostics | Numerical rigor | Tested both $U$ and $V$ cutoff (`0.00e+00`), reported symmetry across $N \in \{24, 48, 96\}$, measured secant slopes over $[2, 2.5]$, verified $W(s_*) = 0$. |
| **Review Round 1 — R5** | Table 1 mixed sampled vs. continuous quantities; called finite-grid tests "non-BV evidence" | Terminology | Explicitly labeled sampled vs. continuous values; replaced "non-BV evidence" with "rough discrete samples". |
| **Review Round 1 — R6** | `notes/02` claimed small-velocity piecewise solution was globally $C^1$ | Regularity | Corrected to $W^{1,\infty}$ with explicit distributional Rankine–Hugoniot check; clarified $|c-L|$ vs. $-(c-L)$. |
| **Lean 4 + Mathlib4 Build** (`lean-mathlib/`) | Lemma 5 needed $\delta < \min(\eta/2, 1)$ so $\delta^2 < \eta$ even when $\eta > 4$ | Formal rigor | Tightened $\delta$-bound in both `SpeedsAndSymmetry.lean` and `paper.tex` / `paper.pdf`. |
| **Review Round 2** (`review2/README.md`) | Table 1 caption claimed discrete slopes $\le -2$ while $N=96$ was $-1.9940$; CHECK 5 had no assertions; Remark shared `[theorem]` counter | Reporting / Consistency | Reported exact secant slopes vs. `-1.85` diagnostic threshold; updated CHECK 5 banner; decoupled `\newtheorem{remark}{Remark}` so all numbering matches across every file. |
| **Review Round 3** (`review3/README.md`) | Formalization wording overstated what was proved vs. assumed in `CharacteristicSolution` and Proposition 8; absolute paths in READMEs | Formal scope | Narrowed scope wording in Abstract, Remark 2, `ISSUE_DRAFT.md`, `submission/README.md`, and `lean-mathlib/README.md`; converted paths to relative `cd` commands. |
| **Review Round 4** (`review4/README.md`) | `paper.pdf` omitted Remark 3 present in `paper.tex`; `ISSUE_DRAFT.md` cited `RESPONSE.md`; Acknowledgments said `"blind"` | Editorial parity | Added Remark 3 to HTML render and regenerated `paper.pdf`; updated `ISSUE_DRAFT.md` to list `RESPONSE_round1..4.md`; removed `"blind"` while keeping requested attribution. |

---

## 3. Process Improvement Created for Future Projects
To prevent similar avoidable issues (`R1`–`R6`) in future problems, created a reusable starter template at `_template/` containing:
- `CLAIMS.md` — hard ledger separating `[PROVED]`, `[CONJECTURE / NUMERICAL]`, `[CITED]`, and `[REFUTED]`;
- `AUDIT_CHECKLIST.md` — mandatory pre-draft/pre-submission gate covering claim hygiene, measure-theory/regularity pitfalls, numerical/test rigor, and two-stage adversarial review;
- `PROBLEM.md`, `README.md`, `HANDOFF.md`, `RECORD.md`.
