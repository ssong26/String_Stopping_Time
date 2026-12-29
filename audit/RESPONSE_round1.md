# Point-by-Point Response to Review Comments (`review/README.md` & `review/REPORT.md`)

We thank the reviewer for the thorough adversarial check, the 7,113-run stress suite (`review/stress.csv`), and the clean half-period integral lower-bound proof. We independently audited every review item (R1–R6) and incorporated all verified improvements across `submission/paper.tex`, `submission/paper.pdf`, `submission/ISSUE_DRAFT.md`, `submission/code/verify_all.py`, `solution/explicit_upper_bound_proof.md`, and `notes/02_exact_families_and_upper_bound_analysis.md`.

---

## Item-by-Item Response

### R1 — Distinguish the two limits & prove leading-order sharpness rigorously
- **Audit**: **Accepted in full.** Our previous Abstract, Remark 1, and `ISSUE_DRAFT.md` cited the unproved fixed-$k$ right-limit peak ($T_{\text{stop}} \to 2c + \frac{1}{2}L$ as $c \downarrow (k+\frac{1}{2})L$) as proof of sharpness. We independently verified every step of the reviewer's half-period reflection-cancellation integral proof of $2c - L < T_{\text{stop}}(c) \le 2c + \frac{5}{2}L$ (including Fubini, oddness cancellation on $I \cap J_t(I)$, $L^2$-continuity + strong continuity of periodic translations to upgrade $H(t)$ from a.e. $t$ to all $t$, and $\lceil T/L \rceil L < T + L$).
- **Minor algebra clarification on `REPORT.md`**: For $c = (k + \frac{1}{2})L + \varepsilon$, the empirical formula $c + (k+1)L = (2k + \frac{3}{2})L + \varepsilon$ equals $2c + \frac{1}{2}L - \varepsilon$ (not $-2\varepsilon$, which would give the constant $(2k+\frac{3}{2})L$). Regardless, because the fixed-$k$ right-limit is not proved analytically, we removed it from the Abstract and demoted it to a numerical conjecture.
- **Changes made**: Added **Proposition 8** ($2c - L < T_{\text{stop}}(c) \le 2c + \frac{5}{2}L$, proving $\lim_{c\to\infty} T/c = 2$ and $\lim_{c\to\infty} T/\operatorname{osc}(P_0) = 1$) in `submission/paper.tex` / `paper.pdf`, and updated the Abstract, Remark 1, `submission/ISSUE_DRAFT.md`, and `solution/explicit_upper_bound_proof.md`.

### R2 — Stopping-time test interpretation & threshold-sensitivity regression
- **Audit**: **Accepted in full.** Near static-friction jump thresholds (e.g., $c = 0.5 + 10^{-13}$), finite-grid residual stopping detectors have unresolved sensitivity zones and cannot be used to infer right-hand limits.
- **Changes made**: Renamed CHECK 2 in `submission/code/verify_all.py` to *"Constant-Velocity Upper/Lower Bound Spot Check"* (now asserting both the rigorous lower bound $2c - L$ up to $O(h)$ and the Theorem 1 upper bound), and added **CHECK 5** (*"Threshold-Sensitivity & Mesh-Refinement Regression Near $c = 0.5 L$"*) explicitly reproducing and flagging the unresolved parabolic ($c = 0.50001$, $c = 0.5 + 10^{-13}$) and tolerance-sensitive constant-velocity ($c = 0.5 + 10^{-13}$, $\text{tol} = 10^{-12}$ vs $10^{-15}$) cases. Regenerated `submission/code/check_output.txt`.

### R3 — Section 2 Borel representative construction & weak-$\ast$ limit passage
- **Audit**: **Accepted in full.** Symmetrizing an arbitrary full-line Borel representative does not guarantee everywhere $P$-periodicity.
- **Changes made**: In Section 2.1 of `submission/paper.tex` (and `solution/explicit_upper_bound_proof.md`), constructed $\tilde{f}$ by selecting a Borel representative on $(0,\infty)\times(0,L)$, clipping to $[-1, 1]$ everywhere, extending oddly to $(-L, L)$, setting to $0$ on $L\mathbb{Z}$ and $\{t = 0\}$, and copying $P$-periodically; chose a bounded $P$-periodic Borel representative of $2P_0$ in $[M_-, M_+]$; and added the explicit weak-$\ast$ limit argument ($f_n \rightharpoonup^* f$ with $|f|\le 1$ a.e., testing $f_n v_n = |v_n|$ against $\varphi \in C_c^\infty$ to recover $fv = |v|$ a.e.).

### R4 — Expand CHECK 3 in `verify_all.py`
- **Audit**: **Accepted in full (and refined in Round 2).**
- **Changes made**: Upgraded CHECK 3 in `submission/code/verify_all.py` to test **both** $U$ and $V$ for $P$-Cutoff Equivalence (`U_cut err = 0.00e+00`, `V_cut err = 0.00e+00`), report symmetry discrepancies across $N \in \{24, 48, 96\}$ (`0.0548 -> 0.0287 -> 0.0155`), measure secant slopes over $[2, 2.5]$ at $x = 0$ (`-2.0348, -2.0116, -1.9940`) and $x = L$ (`-3.0062, -3.0414, -3.0374`) against the diagnostic threshold `-1.85` (noting that the continuum $-2$ decay inequality is established analytically in Lemma 7), and verify terminal vanishing $W(s_*, s_*) = W(s_*+L, s_*-L) = 0$.

### R5 — Table 1 sampled vs. continuous quantities & rough discrete sample wording
- **Audit**: **Accepted in full.**
- **Changes made**: Updated Table 1 in `submission/paper.tex` / `paper.pdf` and `verify_all.py` to explicitly distinguish sampled vs. continuous values (noting continuous $\operatorname{osc} = 3.0$, bound $= 5.5$ alongside sampled $2.9883, 5.4883$ for the parabolic case), and replaced "non-BV data" with **"rough discrete samples"** (pointing to the analytical proof for general non-BV data).

### R6 — Fix `notes/02_exact_families_and_upper_bound_analysis.md`
- **Audit**: **Accepted in full.** The piecewise small-velocity solution is $W^{1,\infty}$ (not $C^1$ across $x = t$ and $x = L - t$).
- **Changes made**: Replaced the $C^1$ claim in Proposition 2 of `notes/02_exact_families_and_upper_bound_analysis.md` with an explicit distributional Rankine–Hugoniot verification ($[u_t]\nu_t - [u_x]\nu_x = 0$ across $x = t$ and $x = L - t$), and clarified the signed coefficient $-(c - L)$ vs. amplitude $|c - L|$ (including the $L/2 < c \le L$ immediate-stop step) in Proposition 1 and `paper.tex` Proposition 9.
