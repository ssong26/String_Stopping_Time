import StringStopping
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv

open MeasureTheory Set Real
open StringStopping

theorem hasDerivAt_resting (L : ℝ) (hL : 0 < L) (s p : ℝ) :
    HasDerivAt (fun p => 2 * L / π * cos (π * ((s - p) / 2) / L))
      (-(-sin (π * ((s - p) / 2) / L))) p := by
  have h1 : HasDerivAt (fun p => π * ((s - p) / 2) / L) (π * (-1 / 2) / L) p :=
    ((((hasDerivAt_id p).const_sub s).div_const 2).const_mul π).div_const L
  have h2 := (h1.cos).const_mul (2 * L / π)
  have hp : π ≠ 0 := pi_ne_zero
  have hL' : L ≠ 0 := hL.ne'
  refine h2.congr_deriv ?_
  field_simp

/-- A string at rest with `u_x = a cos(π x / L)`, `2a = 2L/π`, satisfies every field of
`CharacteristicSolution`, with `Δ > 0`. So the hypotheses of the main theorem are consistent. -/
noncomputable def restingString (L : ℝ) (hL : 0 < L) : CharacteristicSolution L hL where
  M_neg := -(2 * L / π)
  M_pos := 2 * L / π
  hM_le := by have : 0 < 2 * L / π := by positivity
              linarith
  f_tilde := fun _ x => -sin (π * x / L)
  A := fun s p => 2 * L / π * cos (π * ((s - p) / 2) / L)
  S := univ
  hS_meas := MeasurableSet.univ
  hS_ae := by simp
  hS_per := by simp
  hf_meas := by unfold Function.uncurry; fun_prop
  hf_bound := fun t x => by rw [abs_neg]; exact abs_sin_le_one _
  hf_odd := fun t x => by
    have : π * -x / L = -(π * x / L) := by ring
    rw [this, sin_neg]
  hf_per := fun t x k => by
    have : π * (x + k * (2 * L)) / L = π * x / L + k * (2 * π) := by field_simp
    rw [this, sin_add_int_mul_two_pi]
  hA_meas := by unfold Function.uncurry; fun_prop
  hA_per := fun s p k => by
    have : π * ((s + k * (2 * L) - (p - k * (2 * L))) / 2) / L
        = π * ((s - p) / 2) / L + k * (2 * π) := by field_simp; ring
    simp only [this, cos_add_int_mul_two_pi]
  hA_lip := fun s => by
    refine (LipschitzWith.lipschitzOnWith (s := Ici (-s)) ?_)
    refine lipschitzWith_of_nnNorm_deriv_le (fun p => (hasDerivAt_resting L hL s p).differentiableAt) fun p => ?_
    have h := hasDerivAt_resting L hL s p
    rw [h.deriv, ← NNReal.coe_le_coe, coe_nnNorm, Real.norm_eq_abs, neg_neg]
    exact abs_sin_le_one _
  hA_range := fun s _ p _ => by
    have h0 : 0 < 2 * L / π := by positivity
    constructor
    · nlinarith [neg_one_le_cos (π * ((s - p) / 2) / L)]
    · nlinarith [cos_le_one (π * ((s - p) / 2) / L)]
  hA_deriv := fun s _ => Filter.Eventually.of_forall fun p => by
    refine ⟨hasDerivAt_resting L hL s p, ?_⟩
    have : π * ((p - s) / 2) / L = -(π * ((s - p) / 2) / L) := by ring
    rw [this, cos_neg, sub_self]
    exact ⟨by rw [abs_neg]; exact abs_sin_le_one _, fun h => absurd h (lt_irrefl _), fun h => absurd h (lt_irrefl _)⟩

theorem restingString_Δ_pos (L : ℝ) (hL : 0 < L) : 0 < (restingString L hL).Δ := by
  have : 0 < 2 * L / π := by positivity
  show 0 < 2 * L / π - -(2 * L / π)
  linarith

#print axioms restingString
#print axioms restingString_Δ_pos
