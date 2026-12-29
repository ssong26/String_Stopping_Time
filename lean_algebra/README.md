# Lean 4 Formal Verification — `PC-90986`

- **Toolchain**: `leanprover/lean4:v4.37.1` (pure Lean 4 core, **zero external dependencies**, **zero `sorry`**, **zero custom axioms**).
- **Build command**:
  ```bash
  cd lean_algebra
  lake build
  ```

## What Is Formally Verified in `StringStoppingAlgebra.lean`

All 16 core algebraic, order-theoretic, geometric, and discrete-scheme theorems from `paper/stopping_time.tex` compile cleanly and depend only on standard Lean axioms (`[propext, Classical.choice, Quot.sound]`):

1. **Section 1 — Norm Identity & Theorem 1 Bound Chain**:
   - `max_abs_sum_diff`: $\max(|u+v|, |u-v|) = |u| + |v|$.
   - `bound_at_cutoff`, `theorem1_bound_chain`: exact equality $s_* + L/2 = \operatorname{osc}(P_0) + \min(\operatorname{osc}(P_0), L) + \frac{3}{2}L \le \operatorname{osc}(P_0) + \frac{5}{2}L \le 2M + \frac{5}{2}L$.
   - `limit_R_down_to_min`: exact passage $R \downarrow \min(\Delta, P)$.
2. **Section 2 — Sign Graph `Sgn` & Lemmas 2–3 Core**:
   - `inSgn_iff_mul_eq_abs`: $f \in \operatorname{Sgn}(z) \iff |f| \le 1 \land f z = |z|$ (used in Section 2.1 weak-$\ast$ limit passage).
   - `inSgn_mono`: monotonicity of $\operatorname{Sgn}$.
   - `range_preservation_integrand_nonpos`: Lemma 2 integrand sign $-2f(\phi(a) - \phi(b)) \le 0$.
   - `two_label_comparison_deriv_nonpos`: Lemma 3 pointwise comparison step $\partial_2 A(y,p) - \partial_2 A(a,p) \le 0$.
3. **Section 3 — Lemma 4 (`P`-Cutoff Equivalence)**:
   - `p_cutoff_equivalence_U` & `p_cutoff_equivalence_V`: complete dominating-witness proof in both regimes $R > \Delta$ and $R > P$ (folding left/right by $kP$).
4. **Section 4 — Lemma 7 (Gap Decay Outside $B$) & Disjoint Indicator Bound**:
   - `gap_decay_outside_B`: full case-split proof of $W_1 + W_2 \le -2$ outside $B$.
   - `contact_sets_disjoint` & `disjoint_indicator_bound`: $\mathbf{1}_{S_V}(a)\mathbf{1}_{S_U}(b) \le |\mathbf{1}_{S_U}(b) - \mathbf{1}_{S_U}(a)|$.
5. **Section 5 — Two-Diagonal Strip Covering**:
   - `strip_covering_zero_gap`: vanishing on $(s_*, s_*)$ and $(s_*+L, s_*-L)$ forces $W(t+x, t-x) = 0$ on $[s_*+L/2, \infty) \times (0, L)$.
   - `zero_gap_implies_zero_velocity`: $W = 0$ + symmetry $\implies u_t = 0$.
6. **Section 6 — Proposition 8 (Constant-Velocity Lower Bound & Sharpness)**:
   - `reflection_involution`: $J_t(J_t(s)) = s$ and $J_t(s) - t = -(s - t)$.
   - `proposition8_bracket` & `proposition8_asymptotic_ratios`: $2c - L < T \le 2c + \frac{5}{2}L$ and explicit squeeze bounds $T/c \to 2$, $T/(2c) \to 1$.
7. **Section 7 — Proposition 9, Rankine–Hugoniot Check, & Discrete Scheme Soundness**:
   - `parabolic_half_period_drop` & `parabolic_haraux_and_jump`: half-period drop to $|c-L|$, Haraux bound attainment, and $+L$ upward jump.
   - `rankine_hugoniot_small_velocity`: distributional flux balance across $x = t$ ($W^{1,\infty}$ check from review item R6).
   - `discreteStep_sound`: exact odd-friction conservation, range preservation, and post-step `InSgn` inclusion for the discrete solver in `checks/verify_all.py`.

## Scope Boundary
This pure Lean 4 core formalization verifies the algebraic, geometric, order-theoretic, and discrete-scheme backbone over `Rat`/`Int` without Mathlib. The real-analysis / measure-theoretic layer (Brezis semigroup existence, Lebesgue differentiation, Fubini, Rademacher's theorem, and $L^1$-translation continuity) remains proved analytically in `paper/stopping_time.tex`.
