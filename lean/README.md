# Tier-A Mathlib4 Formal Verification — `PC-90986`

- **Toolchain**: `leanprover/lean4:v4.37.1` + **Mathlib4 `v4.37.1`** (`58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf`).
- **Status**: **2,811 lines across 6 Lean files — builds cleanly (`lake build`, exit 0), ZERO `sorry`, ZERO custom axioms.** Every theorem depends solely on `[propext, Classical.choice, Quot.sound]`.
- **Build command**:
  ```bash
  cd lean
  lake build
  ```

## Module Map (Mirrors `paper/stopping_time.tex` Sections 2 to 5)

| File | Lines | Formally Verified Results (over `ℝ` + Mathlib4 Measure Theory) |
|---|---:|---|
| `StringStopping/Basic.lean` | 294 | `InSgn`, `inSgn_iff_mul_eq_abs`, `inSgn_mono`, `max_abs_sum_diff`, `CharacteristicSolution` interface (Section 2), `odd_friction_antisymmetry` (`eq:star`), `lip_le_of_ae_deriv_nonpos` (via `AbsolutelyContinuousOnInterval.integral_deriv_eq_sub`), **Lemma 3** (`two_label_comparison`) |
| `StringStopping/Envelopes.lean` | 581 | Real `sSup`/`sInf` envelopes `U`, `V`, `U_cut`, `V_cut`, `W = U - V`, **Lemma 4** (`p_cutoff_equivalence_U`, `p_cutoff_equivalence_V`), `1`-Lipschitzness in `s` and `p`, `P`-periodicity, `M_- ≤ V ≤ U ≤ M_+`, `V ≤ A ≤ U` on `𝒮`, monotonicity of `U - A`, `A - V`, and `W` |
| `StringStopping/SpeedsAndSymmetry.lean` | 600 | **Lemma 5** (`envelope_speeds_U`, `envelope_speeds_V`) via Mathlib's Lebesgue differentiation theorem (`VitaliFamily.ae_tendsto_average_norm_sub` + `tendsto_Icc_vitaliFamily_right`), **Lemma 6** (`envelope_symmetry_U`, `envelope_symmetry_V`) on `{s + p > R + P}` |
| `StringStopping/GapDecay.lean` | 749 | `L1_translation_tendsto_zero` (strong continuity of translations in `L¹(ℝ)` via `Integrable.exists_hasCompactSupport_integral_sub_le`), **Lemma 7** (`gap_decay_outside_B`: `W_1 + W_2 ≤ -2` a.e. on `Q_m \ B_m` via 2D Rademacher, `measurable_fderiv_apply_const`, Fubini, and `IsLocalMin.hasDerivAt_eq_zero`) |
| `StringStopping/MainTheorem.lean` | 567 | `ae_comp_charAffine` (`addHaar_preimage_linearEquiv`), `diagonal_collapse` (unified proof of `W(s_* + m, s_* - m) = 0` for both `m = 0` and `m = L`), **Theorem 1** (`explicit_stopping_time_upper_bound` + bound chain eq. `(3)`), **Proposition 8** (`proposition8_constant_velocity_bracket`, `proposition8_asymptotic_sharpness`) |
| `StringStopping.lean` | 20 | Root imports + `#print axioms` audit on all 13 main theorems |

`ConsistencyCheck.lean` (not part of the library; run `lake env lean ConsistencyCheck.lean`) gives an instance of `CharacteristicSolution` with `Δ > 0`, a string at rest, so the hypotheses are consistent.

## Explicit Scope Boundary (What Is Assumed vs. Formally Proved)
- **Assumed in `CharacteristicSolution` (`Basic.lean`)**: The Section 2 Brézis (1973) energy-solution ray representation `A(s, p)`, odd $2L$-periodic Borel friction selection, range preservation `hA_range` (Lemma 2), and the characteristic differential inclusion `eq:char-inc`.
- **Formally proved in Lean 4 + Mathlib4**: Lemmas 3–7, $L^1$-translation continuity, envelope collapse `W(t+x, t-x) = 0`, ray equality `A(t+x, t-x) = A(t-x, t+x)` on good labels strictly after `T_bound`, the algebraic bound chain eq. `(3)`, and (for Proposition 8) the ceiling/rounding deduction given the half-period integral estimate `hH` and upper bound `hub`, plus the limiting ratios `T/c → 2` and `T/(2c) → 1` given the two-sided bracket.
- **Proved analytically in `stopping_time.tex` (outside Lean)**: The PDE energy-solution construction of `CharacteristicSolution`, Lemma 2 (range preservation), the return from a.e. ray equality to `u_t(t, ·) = 0` in `L²(0, L)` including the closed endpoint `t = T_bound` via `u_t ∈ C([0, ∞); L²)`, and the half-period reflection-cancellation integral `H(t)` establishing `hH` in Proposition 8.
