import Mathlib.Analysis.Calculus.Rademacher
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.LocalExtr.Basic
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Integral.IntervalIntegral.AbsolutelyContinuousFun
import Mathlib.MeasureTheory.Covering.Differentiation
import Mathlib.Topology.Order.Basic

/-!
# Physics Commons PC-90986: Basic Definitions & Lemma 3

This module defines:
- The maximal monotone sign graph `InSgn (f z : ℝ)` and its monotonicity;
- The `CharacteristicSolution` interface packaging Section 2.1 (Brézis 1973 energy
  solution + odd $2L$-periodic Borel ray representation);
- `lip_le_of_ae_deriv_nonpos`: any Lipschitz function on `[a, b]` with `deriv ≤ 0` a.e.
  on `(a, b)` satisfies `g b ≤ g a` (via `LipschitzOnWith.absolutelyContinuousOnInterval`
  and `AbsolutelyContinuousOnInterval.integral_deriv_eq_sub`);
- **Lemma 3** (`two_label_comparison`): for any $a, y \in \mathcal{S}$,
  $p \mapsto \max(A(y, p) - A(a, p) - |y - a|, 0)$ is antitone on $[\max(-a, -y), \infty)$.
-/

open MeasureTheory Set Filter Topology

namespace StringStopping

/-! ## Section 1: Maximal Monotone Sign Graph `Sgn` over `ℝ` -/

/-- The maximal monotone dry-friction sign graph `f ∈ Sgn(z)`. -/
def InSgn (f z : ℝ) : Prop :=
  |f| ≤ 1 ∧ (0 < z → f = 1) ∧ (z < 0 → f = -1)

theorem inSgn_iff_mul_eq_abs (f z : ℝ) :
    InSgn f z ↔ |f| ≤ 1 ∧ f * z = |z| := by
  constructor
  · rintro ⟨hf, hpos, hneg⟩
    refine ⟨hf, ?_⟩
    rcases lt_trichotomy z 0 with hz | rfl | hz
    · rw [hneg hz, abs_of_neg hz]; ring
    · simp
    · rw [hpos hz, abs_of_pos hz]; ring
  · rintro ⟨hf, hmul⟩
    refine ⟨hf, ?_, ?_⟩
    · intro hz
      rw [abs_of_pos hz] at hmul
      nlinarith
    · intro hz
      rw [abs_of_neg hz] at hmul
      nlinarith

theorem inSgn_mono {f1 f2 z1 z2 : ℝ}
    (h1 : InSgn f1 z1) (h2 : InSgn f2 z2) (hgt : z2 < z1) :
    f2 ≤ f1 := by
  rcases h1 with ⟨hf1, hp1, _⟩
  rcases h2 with ⟨hf2, _, hn2⟩
  rw [abs_le] at hf1 hf2
  by_cases h : 0 < z1
  · rw [hp1 h]; exact hf2.2
  · have hneg2 : z2 < 0 := by linarith
    rw [hn2 hneg2]; exact hf1.1

/-- Pointwise norm identity justifying `‖P₀‖_{L∞(T_{2L})} = ‖|u₀'| + |u₁|‖_{L∞(0,L)}`. -/
theorem max_abs_sum_diff (u v : ℝ) :
    max |u + v| |u - v| = |u| + |v| := by
  have h1 : |u + v| ≤ |u| + |v| := abs_add_le u v
  have h2 : |u - v| ≤ |u| + |v| := by simpa [sub_eq_add_neg, abs_neg] using abs_add_le u (-v)
  apply le_antisymm (max_le h1 h2)
  rcases le_total 0 u with hu | hu <;> rcases le_total 0 v with hv | hv
  · rw [abs_of_nonneg hu, abs_of_nonneg hv]
    exact le_trans (by rw [abs_of_nonneg (by linarith)]) (le_max_left _ _)
  · rw [abs_of_nonneg hu, abs_of_nonpos hv]
    exact le_trans (by rw [abs_of_nonneg (show 0 ≤ u - v by linarith)]; linarith) (le_max_right _ _)
  · rw [abs_of_nonpos hu, abs_of_nonneg hv]
    exact le_trans (by rw [abs_of_nonpos (show u - v ≤ 0 by linarith)]; linarith) (le_max_right _ _)
  · rw [abs_of_nonpos hu, abs_of_nonpos hv]
    exact le_trans (by rw [abs_of_nonpos (show u + v ≤ 0 by linarith)]; linarith) (le_max_left _ _)

/-! ## Section 2: `CharacteristicSolution` Interface (Section 2.1) -/

/-- The `CharacteristicSolution` interface packaging the output of Section 2.1 of `paper.tex`
    (Brézis 1973 energy solution + odd $2L$-periodic Borel ray representation). -/
structure CharacteristicSolution (L : ℝ) (hL : 0 < L) where
  /-- Essential infimum and supremum of `2 P₀` on `[0, 2L]`. -/
  M_neg : ℝ
  M_pos : ℝ
  hM_le : M_neg ≤ M_pos
  /-- Pointwise odd, `2L`-periodic Borel friction selection `f̃(t, x)`. -/
  f_tilde : ℝ → ℝ → ℝ
  /-- Characteristic ray function `A(s, p)`. -/
  A : ℝ → ℝ → ℝ
  /-- Full-measure `2L`-periodic Borel set of good characteristic labels `𝒮 ⊂ ℝ`. -/
  S : Set ℝ
  hS_meas : MeasurableSet S
  hS_ae : ∀ᵐ s ∂volume, s ∈ S
  hS_per : ∀ s (k : ℤ), s ∈ S → s + (k : ℝ) * (2 * L) ∈ S
  /-- Properties of `f̃`: -/
  hf_meas : Measurable (Function.uncurry f_tilde)
  hf_bound : ∀ t x, |f_tilde t x| ≤ 1
  hf_odd : ∀ t x, f_tilde t (-x) = -f_tilde t x
  hf_per : ∀ t x (k : ℤ), f_tilde t (x + (k : ℝ) * (2 * L)) = f_tilde t x
  /-- Properties of `A(s, p)`: -/
  hA_meas : Measurable (Function.uncurry A)
  hA_per : ∀ s p (k : ℤ), A (s + (k : ℝ) * (2 * L)) (p - (k : ℝ) * (2 * L)) = A s p
  hA_lip : ∀ s, LipschitzOnWith 1 (A s) (Ici (-s))
  /-- Range preservation (Lemma 2): `M_- ≤ A(s, p) ≤ M_+` for `s ∈ 𝒮`, `p ≥ -s`. -/
  hA_range : ∀ s ∈ S, ∀ p, -s ≤ p → M_neg ≤ A s p ∧ A s p ≤ M_pos
  /-- Characteristic differential inclusion along good rays `s ∈ 𝒮` (`eq:char-inc`): -/
  hA_deriv : ∀ s ∈ S, ∀ᵐ p ∂(volume.restrict (Ioi (-s))),
    HasDerivAt (A s) (-f_tilde ((s + p) / 2) ((s - p) / 2)) p ∧
    InSgn (f_tilde ((s + p) / 2) ((s - p) / 2)) (A s p - A p s)

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-- Period `P := 2L`. -/
abbrev P (_sol : CharacteristicSolution L hL) : ℝ := 2 * L

/-- Oscillation `Δ := M_+ - M_- = 2 osc(P₀)`. -/
abbrev Δ (sol : CharacteristicSolution L hL) : ℝ := sol.M_pos - sol.M_neg

lemma hP_pos : 0 < sol.P := by unfold P; linarith

lemma hΔ_nonneg : 0 ≤ sol.Δ := sub_nonneg.mpr sol.hM_le

/-- Odd-friction antisymmetry (`eq:star`):
    `(-f̃((s+p)/2, (s-p)/2)) + (-f̃((s+p)/2, (p-s)/2)) = 0` everywhere! -/
theorem odd_friction_antisymmetry (s p : ℝ) :
    (-sol.f_tilde ((s + p) / 2) ((s - p) / 2)) +
    (-sol.f_tilde ((s + p) / 2) ((p - s) / 2)) = 0 := by
  have h : (p - s) / 2 = -((s - p) / 2) := by ring
  rw [h, sol.hf_odd]
  ring

/-- `A s` is `1`-Lipschitz in its real distance form on `[-s, ∞)`. -/
lemma hA_lip_dist (s q1 q2 : ℝ) (h1 : -s ≤ q1) (h2 : -s ≤ q2) :
    |sol.A s q1 - sol.A s q2| ≤ |q1 - q2| := by
  have h := sol.hA_lip s
  have hd := h.dist_le_mul q1 h1 q2 h2
  simpa [Real.dist_eq] using hd

/-- Density of `𝒮`: every nonempty open interval `(a, b)` contains a point of `𝒮`. -/
lemma exists_mem_S_in_Ioo {a b : ℝ} (hab : a < b) : ∃ y ∈ sol.S, y ∈ Ioo a b := by
  have hpos : 0 < volume (Ioo a b) := by
    rw [Real.volume_Ioo]
    exact ENNReal.ofReal_pos.mpr (sub_pos.mpr hab)
  have hnull : volume (Ioo a b \ sol.S) = 0 :=
    measure_mono_null (fun _ hx => hx.2) (ae_iff.mp sol.hS_ae)
  have hne : (Ioo a b ∩ sol.S).Nonempty := by
    by_contra hemp
    rw [Set.not_nonempty_iff_eq_empty] at hemp
    have hsub : Ioo a b ⊆ Ioo a b \ sol.S := by
      intro x hx
      refine ⟨hx, fun hxS => ?_⟩
      have : x ∈ Ioo a b ∩ sol.S := ⟨hx, hxS⟩
      rw [hemp] at this
      exact this
    have h0 : volume (Ioo a b) = 0 := measure_mono_null hsub hnull
    exact hpos.ne' h0
  rcases hne with ⟨y, hyI, hyS⟩
  exact ⟨y, hyS, hyI⟩

/-! ## Section 3: Lipschitz Antitone Criterion & Lemma 3 (Two-Label Comparison) -/

/-- A Lipschitz function `g` on `[a, b]` with `deriv g ≤ 0` a.e. on `(a, b)` satisfies `g b ≤ g a`. -/
theorem lip_le_of_ae_deriv_nonpos {g : ℝ → ℝ} {C : NNReal} {a b : ℝ}
    (hab : a ≤ b)
    (hlip : LipschitzOnWith C g (Icc a b))
    (hderiv : ∀ᵐ t ∂(volume.restrict (Ioo a b)), ∀ d, HasDerivAt g d t → d ≤ 0) :
    g b ≤ g a := by
  rcases eq_or_lt_of_le hab with rfl | hlt
  · exact le_rfl
  have hac : AbsolutelyContinuousOnInterval g a b := by
    rw [← uIcc_of_le hab] at hlip
    exact hlip.absolutelyContinuousOnInterval
  have hftc : ∫ t in a..b, deriv g t = g b - g a := hac.integral_deriv_eq_sub
  have hae_nonpos : ∀ᵐ t ∂(volume.restrict (Ioc a b)), deriv g t ≤ 0 := by
    have hlip_oo : LipschitzOnWith C g (Ioo a b) := hlip.mono Ioo_subset_Icc_self
    have hae_diff : ∀ᵐ t ∂(volume.restrict (Ioo a b)), DifferentiableAt ℝ g t := by
      filter_upwards [hlip_oo.ae_differentiableWithinAt measurableSet_Ioo,
        ae_restrict_mem measurableSet_Ioo] with t hdw ht
      exact hdw.differentiableAt (isOpen_Ioo.mem_nhds ht)
    rw [ae_restrict_iff' measurableSet_Ioc]
    filter_upwards [(ae_restrict_iff' measurableSet_Ioo).mp hae_diff,
      (ae_restrict_iff' measurableSet_Ioo).mp hderiv,
      compl_mem_ae_iff.mpr (measure_singleton b)] with t hdt hle hnb hIoc
    have hIoo : t ∈ Ioo a b := ⟨hIoc.1, lt_of_le_of_ne hIoc.2 hnb⟩
    exact hle hIoo (deriv g t) (hdt hIoo).hasDerivAt
  have hint_nonpos : ∫ t in a..b, deriv g t ≤ 0 := by
    rw [intervalIntegral.integral_of_le hab]
    exact integral_nonpos_of_ae hae_nonpos
  linarith

/-- Helper: if `g` is Lipschitz on `[a, b]` and `deriv g t ≤ 0` a.e. on `{t ∈ (a, b) | g t > 0}`,
    then `max (g b) 0 ≤ max (g a) 0`. (Avoids needing the general Lipschitz chain rule for `max`.) -/
theorem lip_pos_part_le_of_ae_deriv_nonpos_on_pos {g : ℝ → ℝ} {C : NNReal} {a b : ℝ}
    (hab : a ≤ b)
    (hlip : LipschitzOnWith C g (Icc a b))
    (hderiv : ∀ᵐ t ∂(volume.restrict (Ioo a b)), 0 < g t → ∀ d, HasDerivAt g d t → d ≤ 0) :
    max (g b) 0 ≤ max (g a) 0 := by
  by_cases hgb : g b ≤ 0
  · rw [max_eq_right hgb]; exact le_max_right _ _
  · let h : ℝ → ℝ := fun t => max (g t) 0
    have hlip_h : LipschitzOnWith C h (Icc a b) := by
      have hmax : LipschitzWith 1 (fun x : ℝ => max x 0) := by
        refine LipschitzWith.of_dist_le_mul fun x y => ?_
        simp only [NNReal.coe_one, one_mul, Real.dist_eq]
        rcases le_total 0 x with hx | hx <;> rcases le_total 0 y with hy | hy
        · rw [max_eq_left hx, max_eq_left hy]
        · rw [max_eq_left hx, max_eq_right hy, sub_zero, abs_of_nonneg hx]
          rw [abs_of_nonneg (by linarith)]; linarith
        · rw [max_eq_right hx, max_eq_left hy, zero_sub, abs_neg, abs_of_nonneg hy]
          rw [abs_of_nonpos (by linarith)]; linarith
        · rw [max_eq_right hx, max_eq_right hy, sub_self, abs_zero]; exact abs_nonneg _
      have hcomp := hmax.comp_lipschitzOnWith hlip
      rw [one_mul] at hcomp
      exact hcomp
    apply lip_le_of_ae_deriv_nonpos hab hlip_h
    have hcont : ContinuousOn g (Icc a b) := hlip.continuousOn
    filter_upwards [hderiv, ae_restrict_mem measurableSet_Ioo] with t hdt ht d hd
    rcases lt_trichotomy (g t) 0 with hlt | heq | hgt
    · -- `g t < 0`: `h` is identically `0` near `t`, so `d = 0 ≤ 0`
      have hopen : ∀ᶠ x in 𝓝 t, g x < 0 :=
        (hcont.continuousAt (Icc_mem_nhds ht.1 ht.2)).eventually (Iio_mem_nhds hlt)
      have heq0 : h =ᶠ[𝓝 t] fun _ => (0 : ℝ) := by
        filter_upwards [hopen] with x hx
        exact max_eq_right hx.le
      have hd0 : HasDerivAt h 0 t := (hasDerivAt_const t (0 : ℝ)).congr_of_eventuallyEq heq0
      rw [hd.unique hd0]
    · -- `g t = 0`: `h` has a global minimum `0` at `t`, so `d = 0 ≤ 0`
      have hmin : IsLocalMin h t := by
        refine Filter.Eventually.of_forall fun x => ?_
        show h t ≤ h x
        simp only [h, heq, max_self]
        exact le_max_right _ _
      rw [IsLocalMin.hasDerivAt_eq_zero hmin hd]
    · -- `g t > 0`: `h` agrees with `g` near `t`, so `HasDerivAt g d t`, hence `d ≤ 0`
      have hopen : ∀ᶠ x in 𝓝 t, 0 < g x :=
        (hcont.continuousAt (Icc_mem_nhds ht.1 ht.2)).eventually (Ioi_mem_nhds hgt)
      have heqg : g =ᶠ[𝓝 t] h := by
        filter_upwards [hopen] with x hx
        exact (max_eq_left hx.le).symm
      exact hdt hgt d (hd.congr_of_eventuallyEq heqg)

/-- **Lemma 3 (Two-label comparison)**:
    For any `a, y ∈ 𝒮` with `d := |y - a|`, the function
    `p ↦ max (A y p - A a p - |y - a|) 0` is antitone on `[max (-a) (-y), ∞)`. -/
theorem two_label_comparison {a y : ℝ} (ha : a ∈ sol.S) (hy : y ∈ sol.S) :
    AntitoneOn (fun p => max (sol.A y p - sol.A a p - |y - a|) 0) (Ici (max (-a) (-y))) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ici, max_le_iff] at hp1 hp2
  let d : ℝ := |y - a|
  let g : ℝ → ℝ := fun p => sol.A y p - sol.A a p - d
  have hlip_y : LipschitzOnWith 1 (sol.A y) (Icc p1 p2) :=
    (sol.hA_lip y).mono fun q hq => le_trans hp1.2 hq.1
  have hlip_a : LipschitzOnWith 1 (sol.A a) (Icc p1 p2) :=
    (sol.hA_lip a).mono fun q hq => le_trans hp1.1 hq.1
  have hlip_g : LipschitzOnWith 2 g (Icc p1 p2) := by
    refine LipschitzOnWith.of_dist_le_mul fun q1 hq1 q2 hq2 => ?_
    have hyq := hlip_y.dist_le_mul q1 hq1 q2 hq2
    have haq := hlip_a.dist_le_mul q1 hq1 q2 hq2
    simp only [NNReal.coe_ofNat, NNReal.coe_one, one_mul, Real.dist_eq, g] at hyq haq ⊢
    have htri : |sol.A y q1 - sol.A a q1 - d - (sol.A y q2 - sol.A a q2 - d)| ≤
        |sol.A y q1 - sol.A y q2| + |sol.A a q1 - sol.A a q2| := by
      have : sol.A y q1 - sol.A a q1 - d - (sol.A y q2 - sol.A a q2 - d) =
          (sol.A y q1 - sol.A y q2) + -(sol.A a q1 - sol.A a q2) := by ring
      rw [this]
      exact (abs_add_le _ _).trans (by rw [abs_neg])
    linarith
  apply lip_pos_part_le_of_ae_deriv_nonpos_on_pos hp12 hlip_g
  -- Combine a.e. differentiability of `A y` and `A a` on `Ioo p1 p2`
  have hsub_y : Ioo p1 p2 ⊆ Ioi (-y) := fun q hq => lt_of_le_of_lt hp1.2 hq.1
  have hsub_a : Ioo p1 p2 ⊆ Ioi (-a) := fun q hq => lt_of_le_of_lt hp1.1 hq.1
  have hy_ae := ae_restrict_of_ae_restrict_of_subset hsub_y (sol.hA_deriv y hy)
  have ha_ae := ae_restrict_of_ae_restrict_of_subset hsub_a (sol.hA_deriv a ha)
  filter_upwards [hy_ae, ha_ae, ae_restrict_mem measurableSet_Ioo] with q ⟨hdy, hsy⟩ ⟨hda, hsa⟩ hq hpos dval hd
  -- `g` has derivative `(-f̃_y) - (-f̃_a)` at `q`
  have hdg : HasDerivAt g
      ((-sol.f_tilde ((y + q) / 2) ((y - q) / 2)) - (-sol.f_tilde ((a + q) / 2) ((a - q) / 2))) q :=
    (hdy.sub hda).sub_const d
  rw [hd.unique hdg]
  -- Since `q > max (-a) (-y)`, we have `-q < a` and `-q < y`, so `A q` is `1`-Lipschitz on `[a, y]`
  have hlip_q : |sol.A q y - sol.A q a| ≤ d :=
    sol.hA_lip_dist q y a (by linarith [hp1.2, hq.1]) (by linarith [hp1.1, hq.1])
  rw [abs_le] at hlip_q
  have hgt : sol.A a q - sol.A q a < sol.A y q - sol.A q y := by
    simp only [g] at hpos
    linarith
  have hmono := inSgn_mono hsy hsa hgt
  linarith

end CharacteristicSolution

end StringStopping
