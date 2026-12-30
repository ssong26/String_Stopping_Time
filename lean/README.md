# Tier-A Mathlib4 Formal Verification — `PC-90986`

- **Toolchain**: `leanprover/lean4:v4.37.1` + **Mathlib4 `v4.37.1`** (`58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf`).
- **Status**: **2,268 lines across 6 Lean files — builds cleanly (`lake build`, exit 0), ZERO `sorry`, ZERO custom axioms.** Every theorem depends solely on `[propext, Classical.choice, Quot.sound]`.
- **Build command**:
  ```bash
  cd lean
  lake build
  ```

## Module Map (Mirrors `paper/stopping_time.tex` Sections 2 to 5)

| File | Lines | Formally Verified Results (over `ℝ` + Mathlib4 Measure Theory) |
|---|---:|---|
| `StringStopping/Basic.lean` | 294 | `InSgn`, `inSgn_iff_mul_eq_abs`, `inSgn_mono`, `max_abs_sum_diff`, `CharacteristicSolution` interface (Section 2), `odd_friction_antisymmetry` (`eq:star`), `lip_le_of_ae_deriv_nonpos` (via `AbsolutelyContinuousOnInterval.integral_deriv_eq_sub`), **Lemma 3** (`two_label_comparison`) |
| `StringStopping/Envelopes.lean` | 366 | Extended rays `Aup`, `Alo` (before the start of a ray: slope `-1` and `+1`), real `sSup`/`sInf` envelopes `U`, `V` over all of `𝒮`, `W = U - V`, **Lemma 4** (`envelope_bounds`, `U_initial`, `extended_comparison`, `V_le_A_le_U`, `U_sub_A_antitone`, `A_sub_V_antitone`, `W_antitone_snd`), `1`-Lipschitz bounds, `P`-periodicity |
| `StringStopping/SpeedsAndSymmetry.lean` | 352 | **Lemma 5** (`envelope_speeds_U`, `envelope_speeds_V`) via Mathlib's Lebesgue differentiation theorem, **Lemma 6** (`envelope_symmetry_U`, `envelope_symmetry_V`) on the whole half-plane `{s + p ≥ 0}` |
| `StringStopping/GapDecay.lean` | 727 | `L1_translation_tendsto_zero` (continuity of translations in `L¹(ℝ)`), **Lemma 7** (`gap_decay_outside_B`: `W_1 + W_2 ≤ -2` a.e. outside the product set, via Rademacher and Fubini) |
| `StringStopping/MainTheorem.lean` | 509 | `diagonal_collapse` (`W(osc + m, osc - m) = 0` for `m = 0` and `m = L`), **Theorem 1** (`explicit_stopping_time_upper_bound`: zero gap and ray equality for `t ≥ osc + min(x, L - x)`, hence for `t ≥ osc + L/2`), arithmetic of **Proposition 8** (`proposition8_recursion`, `proposition8_excess`) |
| `StringStopping.lean` | 20 | Root imports + `#print axioms` audit on all 13 main theorems |

`ConsistencyCheck.lean` (not part of the library; run `lake env lean ConsistencyCheck.lean`) gives an instance of `CharacteristicSolution` with `Δ > 0`, a string at rest, so the hypotheses are consistent.

## Explicit Scope Boundary (What Is Assumed vs. Formally Proved)
- **Assumed in `CharacteristicSolution` (`Basic.lean`)**: The Section 2 Brézis (1973) energy-solution ray representation `A(s, p)`, odd $2L$-periodic Borel friction selection, range preservation `hA_range` (Lemma 2), and the characteristic differential inclusion `eq:char-inc`.
- **Formally proved in Lean 4 + Mathlib4**: Lemmas 3–7, $L^1$-translation continuity, `W(t+x, t-x) = 0` and the ray equality `A(t+x, t-x) = A(t-x, t+x)` on good labels for all `t ≥ osc(P₀) + min(x, L-x)`, where `osc(P₀)` stands for `(M_+ - M_-)/2`. For Proposition 8 only the arithmetic: the recursion `T(c) = 2L + T(c - L)` of the stated formula and its value `2c + L/2 - ε` at `c = (k + 1/2)L + ε`.
- **Lemma 4(a)**: `U_initial` proves that `U(s, -s)` is the supremum of `A(y, -y)` over `𝒮`, so it does not depend on `s`; this is what Lemma 6 uses. That it equals `M_+` is proved in the paper only.
- **Proved in `stopping_time.tex`, outside Lean**: the construction of `CharacteristicSolution` from the energy solution, Lemma 2 (range preservation), the return from the ray equality to `u_t(t, ·) = 0` in `L²(0, L)`, and that the explicit functions in Propositions 8 and 9 solve the equation.
