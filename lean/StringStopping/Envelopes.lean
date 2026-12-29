import StringStopping.Basic

/-!
# Physics Commons PC-90986: Characteristic Envelopes & Lemma 4

This module defines the real-valued characteristic envelopes `U`, `V`, `W := U - V` over `ℝ`
and proves:
- **Lemma 4** (`p_cutoff_equivalence_U`, `p_cutoff_equivalence_V`):
  exact equality of unrestricted and `R`-cutoff `sSup`/`sInf` envelopes on `{s + p > R}`
  for any `R > min(Δ, P)`;
- All structural consequences on `{s + p > R}`:
  - Range bounds `M_- ≤ V ≤ U ≤ M_+` and `V ≤ A ≤ U` on `𝒮`;
  - `P`-periodicity `U(s + kP, p - kP) = U(s, p)` and `V(s + kP, p - kP) = V(s, p)`;
  - `1`-Lipschitzness of `U` and `V` in `s` and in `p`;
  - Monotonicity of `p ↦ U(s, p) - A(s, p)`, `p ↦ A(s, p) - V(s, p)`, and `p ↦ W(s, p)`.
-/

open MeasureTheory Set Filter Topology

namespace StringStopping

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-! ## Section 1: Unrestricted and `R`-Cutoff Envelopes -/

/-- Unrestricted upper envelope `U(s, p) = sup_{y ∈ 𝒮, y > -p} (A(y, p) - |y - s|)`. -/
noncomputable def U (s p : ℝ) : ℝ :=
  sSup { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p - |y - s| }

/-- Unrestricted lower envelope `V(s, p) = inf_{y ∈ 𝒮, y > -p} (A(y, p) + |y - s|)`. -/
noncomputable def V (s p : ℝ) : ℝ :=
  sInf { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p + |y - s| }

/-- `R`-cutoff upper envelope `U_cut(R, s, p) = sup_{y ∈ 𝒮, |y - s| ≤ R} (A(y, p) - |y - s|)`. -/
noncomputable def U_cut (R s p : ℝ) : ℝ :=
  sSup { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p - |y - s| }

/-- `R`-cutoff lower envelope `V_cut(R, s, p) = inf_{y ∈ 𝒮, |y - s| ≤ R} (A(y, p) + |y - s|)`. -/
noncomputable def V_cut (R s p : ℝ) : ℝ :=
  sInf { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p + |y - s| }

/-- Envelope gap `W(s, p) := U(s, p) - V(s, p)`. -/
noncomputable def W (s p : ℝ) : ℝ := sol.U s p - sol.V s p

/-! ## Section 2: Nonemptiness and Boundedness of Envelope Sets -/

lemma U_set_nonempty (s p : ℝ) :
    { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p - |y - s| }.Nonempty := by
  rcases sol.exists_mem_S_in_Ioo (a := -p) (b := -p + 1) (by linarith) with ⟨y, hyS, hyI⟩
  exact ⟨sol.A y p - |y - s|, y, hyS, hyI.1, rfl⟩

lemma U_set_bddAbove (s p : ℝ) :
    BddAbove { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p - |y - s| } := by
  refine ⟨sol.M_pos, ?_⟩
  rintro r ⟨y, hyS, hyp, rfl⟩
  have hhi := (sol.hA_range y hyS p (by linarith)).2
  have habs : 0 ≤ |y - s| := abs_nonneg _
  linarith

lemma V_set_nonempty (s p : ℝ) :
    { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p + |y - s| }.Nonempty := by
  rcases sol.exists_mem_S_in_Ioo (a := -p) (b := -p + 1) (by linarith) with ⟨y, hyS, hyI⟩
  exact ⟨sol.A y p + |y - s|, y, hyS, hyI.1, rfl⟩

lemma V_set_bddBelow (s p : ℝ) :
    BddBelow { r : ℝ | ∃ y ∈ sol.S, -p < y ∧ r = sol.A y p + |y - s| } := by
  refine ⟨sol.M_neg, ?_⟩
  rintro r ⟨y, hyS, hyp, rfl⟩
  have hlo := (sol.hA_range y hyS p (by linarith)).1
  have habs : 0 ≤ |y - s| := abs_nonneg _
  linarith

lemma U_cut_set_nonempty {R s p : ℝ} (hR : 0 < R) :
    { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p - |y - s| }.Nonempty := by
  rcases sol.exists_mem_S_in_Ioo (a := s - R) (b := s + R) (by linarith) with ⟨y, hyS, hyI⟩
  refine ⟨sol.A y p - |y - s|, y, hyS, ?_, rfl⟩
  rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]

lemma U_cut_set_bddAbove {R s p : ℝ} (hdom : R < s + p) :
    BddAbove { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p - |y - s| } := by
  refine ⟨sol.M_pos, ?_⟩
  rintro r ⟨y, hyS, hyR, rfl⟩
  rw [abs_le] at hyR
  have hyp : -p ≤ y := by linarith
  have hhi := (sol.hA_range y hyS p (by linarith)).2
  have habs : 0 ≤ |y - s| := abs_nonneg _
  linarith

lemma V_cut_set_nonempty {R s p : ℝ} (hR : 0 < R) :
    { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p + |y - s| }.Nonempty := by
  rcases sol.exists_mem_S_in_Ioo (a := s - R) (b := s + R) (by linarith) with ⟨y, hyS, hyI⟩
  refine ⟨sol.A y p + |y - s|, y, hyS, ?_, rfl⟩
  rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]

lemma V_cut_set_bddBelow {R s p : ℝ} (hdom : R < s + p) :
    BddBelow { r : ℝ | ∃ y ∈ sol.S, |y - s| ≤ R ∧ r = sol.A y p + |y - s| } := by
  refine ⟨sol.M_neg, ?_⟩
  rintro r ⟨y, hyS, hyR, rfl⟩
  rw [abs_le] at hyR
  have hyp : -p ≤ y := by linarith
  have hlo := (sol.hA_range y hyS p (by linarith)).1
  have habs : 0 ≤ |y - s| := abs_nonneg _
  linarith

/-- Lower bound `M_- ≤ U_cut(R, s, p)` for `0 < R < s + p` (by picking `y' ∈ 𝒮` close to `s`). -/
lemma M_neg_le_U_cut {R s p : ℝ} (hR : 0 < R) (hdom : R < s + p) :
    sol.M_neg ≤ sol.U_cut R s p := by
  refine le_of_forall_pos_le_add fun ε hε => ?_
  let δ := min R ε
  have hδ_pos : 0 < δ := lt_min hR hε
  rcases sol.exists_mem_S_in_Ioo (a := s - δ) (b := s + δ) (by linarith) with ⟨y, hyS, hyI⟩
  have hyδ : |y - s| ≤ δ := by rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]
  have hyR : |y - s| ≤ R := hyδ.trans (min_le_left R ε)
  have hyε : |y - s| ≤ ε := hyδ.trans (min_le_right R ε)
  have hyp : -p ≤ y := by rw [abs_le] at hyR; linarith
  have hlo := (sol.hA_range y hyS p (by linarith)).1
  have hle : sol.A y p - |y - s| ≤ sol.U_cut R s p :=
    le_csSup (sol.U_cut_set_bddAbove hdom) ⟨y, hyS, hyR, rfl⟩
  linarith

/-- Upper bound `V_cut(R, s, p) ≤ M_+` for `0 < R < s + p`. -/
lemma V_cut_le_M_pos {R s p : ℝ} (hR : 0 < R) (hdom : R < s + p) :
    sol.V_cut R s p ≤ sol.M_pos := by
  refine le_of_forall_pos_le_add fun ε hε => ?_
  let δ := min R ε
  have hδ_pos : 0 < δ := lt_min hR hε
  rcases sol.exists_mem_S_in_Ioo (a := s - δ) (b := s + δ) (by linarith) with ⟨y, hyS, hyI⟩
  have hyδ : |y - s| ≤ δ := by rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]
  have hyR : |y - s| ≤ R := hyδ.trans (min_le_left R ε)
  have hyε : |y - s| ≤ ε := hyδ.trans (min_le_right R ε)
  have hyp : -p ≤ y := by rw [abs_le] at hyR; linarith
  have hhi := (sol.hA_range y hyS p (by linarith)).2
  have hge : sol.V_cut R s p ≤ sol.A y p + |y - s| :=
    csInf_le (sol.V_cut_set_bddBelow hdom) ⟨y, hyS, hyR, rfl⟩
  linarith

/-! ## Section 3: Lemma 4 (`P`-Cutoff Equivalence) over `ℝ` -/

/-- **Lemma 4 (`P`-Cutoff Equivalence for `U`)**:
    For any `R > min(Δ, P)` and `(s, p)` with `s + p > R`,
    `U(s, p) = U_cut(R, s, p)`. -/
theorem p_cutoff_equivalence_U {R s p : ℝ}
    (hR : min sol.Δ sol.P < R) (hdom : R < s + p) :
    sol.U s p = sol.U_cut R s p := by
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  apply le_antisymm
  · -- `U(s, p) ≤ U_cut(R, s, p)`
    apply csSup_le (sol.U_set_nonempty s p)
    rintro r ⟨y, hyS, hyp, rfl⟩
    by_cases hyR : |y - s| ≤ R
    · exact le_csSup (sol.U_cut_set_bddAbove hdom) ⟨y, hyS, hyR, rfl⟩
    · have hout : R < |y - s| := lt_of_not_ge hyR
      by_cases hRΔ : sol.Δ < R
      · -- Case 1: `R > Δ`
        have hhi := (sol.hA_range y hyS p (by linarith)).2
        have hM := sol.M_neg_le_U_cut hR_pos hdom
        unfold Δ at hRΔ
        linarith
      · -- Case 2: `R > P`
        have hRP : sol.P < R := by
          rcases lt_or_ge sol.Δ sol.P with h | h
          · rw [min_eq_left h.le] at hR; exact absurd hR hRΔ
          · rwa [min_eq_right h] at hR
        by_cases hylt : y < s
        · -- Subcase 2a: `y < s - R < s - P`, fold rightward `y' = y + k * P`
          have hdist : sol.P < s - y := by
            rw [abs_of_neg (sub_neg.mpr hylt)] at hout; linarith
          let k : ℤ := ⌊(s - y) / sol.P⌋
          have hk_le : (k : ℝ) ≤ (s - y) / sol.P := Int.floor_le _
          have hk_gt : (s - y) / sol.P < (k : ℝ) + 1 := Int.lt_floor_add_one _
          have hP_pos := sol.hP_pos
          have hk_ge1 : (1 : ℝ) ≤ (k : ℝ) := by
            have h1 : (1 : ℝ) < (s - y) / sol.P := (one_lt_div hP_pos).mpr hdist
            have hk_pos : (0 : ℤ) < k := Int.floor_pos.mpr h1.le
            exact_mod_cast hk_pos
          have hkP_le : (k : ℝ) * sol.P ≤ s - y := (le_div_iff₀ hP_pos).mp hk_le
          have hkP_gt : s - y < ((k : ℝ) + 1) * sol.P := (div_lt_iff₀ hP_pos).mp hk_gt
          let y' : ℝ := y + (k : ℝ) * sol.P
          have hy'S : y' ∈ sol.S := sol.hS_per y k hyS
          have hy'_dist : |y' - s| = (s - y) - (k : ℝ) * sol.P := by
            rw [show y' - s = -((s - y) - (k : ℝ) * sol.P) by ring, abs_neg,
              abs_of_nonneg (by linarith)]
          have hy'_le_R : |y' - s| ≤ R := by rw [hy'_dist]; linarith
          have hkP_pos : 0 < (k : ℝ) * sol.P := mul_pos (by linarith) hP_pos
          have hper_eq : sol.A y' p = sol.A y (p + (k : ℝ) * sol.P) := by
            have h1 := sol.hA_per y (p + (k : ℝ) * sol.P) k
            have h2 : p + (k : ℝ) * sol.P - (k : ℝ) * sol.P = p := by ring
            rwa [h2] at h1
          have hlip := sol.hA_lip_dist y (p + (k : ℝ) * sol.P) p (by linarith) (by linarith)
          rw [show p + (k : ℝ) * sol.P - p = (k : ℝ) * sol.P by ring,
            abs_of_pos hkP_pos, abs_le] at hlip
          have hys_abs : |y - s| = s - y := by rw [abs_of_neg (sub_neg.mpr hylt)]; ring
          have hdom_le : sol.A y p - |y - s| ≤ sol.A y' p - |y' - s| := by
            rw [hper_eq, hy'_dist, hys_abs]; linarith [hlip.1]
          exact hdom_le.trans (le_csSup (sol.U_cut_set_bddAbove hdom) ⟨y', hy'S, hy'_le_R, rfl⟩)
        · -- Subcase 2b: `y > s + R > s + P`, fold leftward `y' = y - k * P`
          have hys_le : s ≤ y := not_lt.mp hylt
          have hdist : sol.P < y - s := by
            rw [abs_of_nonneg (sub_nonneg.mpr hys_le)] at hout; linarith
          let k : ℤ := ⌊(y - s) / sol.P⌋
          have hk_le : (k : ℝ) ≤ (y - s) / sol.P := Int.floor_le _
          have hk_gt : (y - s) / sol.P < (k : ℝ) + 1 := Int.lt_floor_add_one _
          have hP_pos := sol.hP_pos
          have hk_ge1 : (1 : ℝ) ≤ (k : ℝ) := by
            have h1 : (1 : ℝ) < (y - s) / sol.P := (one_lt_div hP_pos).mpr hdist
            have hk_pos : (0 : ℤ) < k := Int.floor_pos.mpr h1.le
            exact_mod_cast hk_pos
          have hkP_le : (k : ℝ) * sol.P ≤ y - s := (le_div_iff₀ hP_pos).mp hk_le
          have hkP_gt : y - s < ((k : ℝ) + 1) * sol.P := (div_lt_iff₀ hP_pos).mp hk_gt
          let y' : ℝ := y - (k : ℝ) * sol.P
          have hy'S : y' ∈ sol.S := by
            have := sol.hS_per y (-k) hyS
            simpa [y', Int.cast_neg, sub_eq_add_neg] using this
          have hy'_dist : |y' - s| = (y - s) - (k : ℝ) * sol.P := by
            rw [show y' - s = (y - s) - (k : ℝ) * sol.P by ring, abs_of_nonneg (by linarith)]
          have hy'_le_R : |y' - s| ≤ R := by rw [hy'_dist]; linarith
          have hkP_pos : 0 < (k : ℝ) * sol.P := mul_pos (by linarith) hP_pos
          have hy'_dom : -y ≤ p - (k : ℝ) * sol.P := by linarith
          have hper_eq : sol.A y' p = sol.A y (p - (k : ℝ) * sol.P) := by
            have h1 := sol.hA_per y (p - (k : ℝ) * sol.P) (-k)
            have h2 : y + ((-k : ℤ) : ℝ) * sol.P = y' := by push_cast; ring
            have h3 : p - (k : ℝ) * sol.P - ((-k : ℤ) : ℝ) * sol.P = p := by push_cast; ring
            rwa [h2, h3] at h1
          have hlip := sol.hA_lip_dist y (p - (k : ℝ) * sol.P) p hy'_dom (by linarith)
          rw [show p - (k : ℝ) * sol.P - p = -((k : ℝ) * sol.P) by ring,
            abs_neg, abs_of_pos hkP_pos, abs_le] at hlip
          have hys_abs : |y - s| = y - s := abs_of_nonneg (sub_nonneg.mpr hys_le)
          have hdom_le : sol.A y p - |y - s| ≤ sol.A y' p - |y' - s| := by
            rw [hper_eq, hy'_dist, hys_abs]; linarith [hlip.1]
          exact hdom_le.trans (le_csSup (sol.U_cut_set_bddAbove hdom) ⟨y', hy'S, hy'_le_R, rfl⟩)
  · -- `U_cut(R, s, p) ≤ U(s, p)`
    apply csSup_le (sol.U_cut_set_nonempty hR_pos)
    rintro r ⟨y, hyS, hyR, rfl⟩
    have hyp : -p < y := by rw [abs_le] at hyR; linarith
    exact le_csSup (sol.U_set_bddAbove s p) ⟨y, hyS, hyp, rfl⟩

/-- **Lemma 4 (`P`-Cutoff Equivalence for `V`)**:
    For any `R > min(Δ, P)` and `(s, p)` with `s + p > R`,
    `V(s, p) = V_cut(R, s, p)`. -/
theorem p_cutoff_equivalence_V {R s p : ℝ}
    (hR : min sol.Δ sol.P < R) (hdom : R < s + p) :
    sol.V s p = sol.V_cut R s p := by
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  apply le_antisymm
  · -- `V(s, p) ≤ V_cut(R, s, p)`
    apply le_csInf (sol.V_cut_set_nonempty hR_pos)
    rintro r ⟨y, hyS, hyR, rfl⟩
    have hyp : -p < y := by rw [abs_le] at hyR; linarith
    exact csInf_le (sol.V_set_bddBelow s p) ⟨y, hyS, hyp, rfl⟩
  · -- `V_cut(R, s, p) ≤ V(s, p)`
    apply le_csInf (sol.V_set_nonempty s p)
    rintro r ⟨y, hyS, hyp, rfl⟩
    by_cases hyR : |y - s| ≤ R
    · exact csInf_le (sol.V_cut_set_bddBelow hdom) ⟨y, hyS, hyR, rfl⟩
    · have hout : R < |y - s| := lt_of_not_ge hyR
      by_cases hRΔ : sol.Δ < R
      · have hlo := (sol.hA_range y hyS p (by linarith)).1
        have hM := sol.V_cut_le_M_pos hR_pos hdom
        unfold Δ at hRΔ
        linarith
      · have hRP : sol.P < R := by
          rcases lt_or_ge sol.Δ sol.P with h | h
          · rw [min_eq_left h.le] at hR; exact absurd hR hRΔ
          · rwa [min_eq_right h] at hR
        by_cases hylt : y < s
        · have hdist : sol.P < s - y := by
            rw [abs_of_neg (sub_neg.mpr hylt)] at hout; linarith
          let k : ℤ := ⌊(s - y) / sol.P⌋
          have hk_le : (k : ℝ) ≤ (s - y) / sol.P := Int.floor_le _
          have hk_gt : (s - y) / sol.P < (k : ℝ) + 1 := Int.lt_floor_add_one _
          have hP_pos := sol.hP_pos
          have hk_ge1 : (1 : ℝ) ≤ (k : ℝ) := by
            have h1 : (1 : ℝ) < (s - y) / sol.P := (one_lt_div hP_pos).mpr hdist
            have hk_pos : (0 : ℤ) < k := Int.floor_pos.mpr h1.le
            exact_mod_cast hk_pos
          have hkP_le : (k : ℝ) * sol.P ≤ s - y := (le_div_iff₀ hP_pos).mp hk_le
          have hkP_gt : s - y < ((k : ℝ) + 1) * sol.P := (div_lt_iff₀ hP_pos).mp hk_gt
          let y' : ℝ := y + (k : ℝ) * sol.P
          have hy'S : y' ∈ sol.S := sol.hS_per y k hyS
          have hy'_dist : |y' - s| = (s - y) - (k : ℝ) * sol.P := by
            rw [show y' - s = -((s - y) - (k : ℝ) * sol.P) by ring, abs_neg,
              abs_of_nonneg (by linarith)]
          have hy'_le_R : |y' - s| ≤ R := by rw [hy'_dist]; linarith
          have hkP_pos : 0 < (k : ℝ) * sol.P := mul_pos (by linarith) hP_pos
          have hper_eq : sol.A y' p = sol.A y (p + (k : ℝ) * sol.P) := by
            have h1 := sol.hA_per y (p + (k : ℝ) * sol.P) k
            have h2 : p + (k : ℝ) * sol.P - (k : ℝ) * sol.P = p := by ring
            rwa [h2] at h1
          have hlip := sol.hA_lip_dist y (p + (k : ℝ) * sol.P) p (by linarith) (by linarith)
          rw [show p + (k : ℝ) * sol.P - p = (k : ℝ) * sol.P by ring,
            abs_of_pos hkP_pos, abs_le] at hlip
          have hys_abs : |y - s| = s - y := by rw [abs_of_neg (sub_neg.mpr hylt)]; ring
          have hdom_le : sol.A y' p + |y' - s| ≤ sol.A y p + |y - s| := by
            rw [hper_eq, hy'_dist, hys_abs]; linarith [hlip.2]
          exact (csInf_le (sol.V_cut_set_bddBelow hdom) ⟨y', hy'S, hy'_le_R, rfl⟩).trans hdom_le
        · have hys_le : s ≤ y := not_lt.mp hylt
          have hdist : sol.P < y - s := by
            rw [abs_of_nonneg (sub_nonneg.mpr hys_le)] at hout; linarith
          let k : ℤ := ⌊(y - s) / sol.P⌋
          have hk_le : (k : ℝ) ≤ (y - s) / sol.P := Int.floor_le _
          have hk_gt : (y - s) / sol.P < (k : ℝ) + 1 := Int.lt_floor_add_one _
          have hP_pos := sol.hP_pos
          have hk_ge1 : (1 : ℝ) ≤ (k : ℝ) := by
            have h1 : (1 : ℝ) < (y - s) / sol.P := (one_lt_div hP_pos).mpr hdist
            have hk_pos : (0 : ℤ) < k := Int.floor_pos.mpr h1.le
            exact_mod_cast hk_pos
          have hkP_le : (k : ℝ) * sol.P ≤ y - s := (le_div_iff₀ hP_pos).mp hk_le
          have hkP_gt : y - s < ((k : ℝ) + 1) * sol.P := (div_lt_iff₀ hP_pos).mp hk_gt
          let y' : ℝ := y - (k : ℝ) * sol.P
          have hy'S : y' ∈ sol.S := by
            have := sol.hS_per y (-k) hyS
            simpa [y', Int.cast_neg, sub_eq_add_neg] using this
          have hy'_dist : |y' - s| = (y - s) - (k : ℝ) * sol.P := by
            rw [show y' - s = (y - s) - (k : ℝ) * sol.P by ring, abs_of_nonneg (by linarith)]
          have hy'_le_R : |y' - s| ≤ R := by rw [hy'_dist]; linarith
          have hkP_pos : 0 < (k : ℝ) * sol.P := mul_pos (by linarith) hP_pos
          have hy'_dom : -y ≤ p - (k : ℝ) * sol.P := by linarith
          have hper_eq : sol.A y' p = sol.A y (p - (k : ℝ) * sol.P) := by
            have h1 := sol.hA_per y (p - (k : ℝ) * sol.P) (-k)
            have h2 : y + ((-k : ℤ) : ℝ) * sol.P = y' := by push_cast; ring
            have h3 : p - (k : ℝ) * sol.P - ((-k : ℤ) : ℝ) * sol.P = p := by push_cast; ring
            rwa [h2, h3] at h1
          have hlip := sol.hA_lip_dist y (p - (k : ℝ) * sol.P) p hy'_dom (by linarith)
          rw [show p - (k : ℝ) * sol.P - p = -((k : ℝ) * sol.P) by ring,
            abs_neg, abs_of_pos hkP_pos, abs_le] at hlip
          have hys_abs : |y - s| = y - s := abs_of_nonneg (sub_nonneg.mpr hys_le)
          have hdom_le : sol.A y' p + |y' - s| ≤ sol.A y p + |y - s| := by
            rw [hper_eq, hy'_dist, hys_abs]; linarith [hlip.2]
          exact (csInf_le (sol.V_cut_set_bddBelow hdom) ⟨y', hy'S, hy'_le_R, rfl⟩).trans hdom_le

/-! ## Section 4: Structural Properties of `U`, `V`, `W` on `{s + p > R}` -/

/-- `V(s, p) ≤ A(s, p) ≤ U(s, p)` for `s ∈ 𝒮` and `s + p > 0`. -/
lemma V_le_A_le_U {s p : ℝ} (hs : s ∈ sol.S) (hsp : 0 < s + p) :
    sol.V s p ≤ sol.A s p ∧ sol.A s p ≤ sol.U s p := by
  have h1 : sol.V s p ≤ sol.A s p := by
    have := csInf_le (sol.V_set_bddBelow s p) ⟨s, hs, by linarith, rfl⟩
    simpa [V] using this
  have h2 : sol.A s p ≤ sol.U s p := by
    have := le_csSup (sol.U_set_bddAbove s p) ⟨s, hs, by linarith, rfl⟩
    simpa [U] using this
  exact ⟨h1, h2⟩

/-- `U` is `1`-Lipschitz in its first variable `s` everywhere. -/
lemma U_lip_fst (p s1 s2 : ℝ) : |sol.U s1 p - sol.U s2 p| ≤ |s1 - s2| := by
  have hone : ∀ a b : ℝ, sol.U a p - sol.U b p ≤ |a - b| := fun a b => by
    have hle : sol.U a p ≤ sol.U b p + |a - b| := by
      apply csSup_le (sol.U_set_nonempty a p)
      rintro r ⟨y, hyS, hyp, rfl⟩
      have hb : sol.A y p - |y - b| ≤ sol.U b p :=
        le_csSup (sol.U_set_bddAbove b p) ⟨y, hyS, hyp, rfl⟩
      have htri : |y - b| ≤ |y - a| + |a - b| := by
        simpa [sub_add_sub_cancel] using abs_add_le (y - a) (a - b)
      linarith
    linarith
  rw [abs_le]
  exact ⟨by have := hone s2 s1; rw [abs_sub_comm] at this; linarith, hone s1 s2⟩

/-- `V` is `1`-Lipschitz in its first variable `s` everywhere. -/
lemma V_lip_fst (p s1 s2 : ℝ) : |sol.V s1 p - sol.V s2 p| ≤ |s1 - s2| := by
  have hone : ∀ a b : ℝ, sol.V a p - sol.V b p ≤ |a - b| := fun a b => by
    have hle : sol.V a p - |a - b| ≤ sol.V b p := by
      apply le_csInf (sol.V_set_nonempty b p)
      rintro r ⟨y, hyS, hyp, rfl⟩
      have ha : sol.V a p ≤ sol.A y p + |y - a| :=
        csInf_le (sol.V_set_bddBelow a p) ⟨y, hyS, hyp, rfl⟩
      have htri : |y - a| ≤ |y - b| + |a - b| := by
        have := abs_add_le (y - b) (b - a)
        rw [sub_add_sub_cancel, abs_sub_comm b a] at this
        exact this
      linarith
    linarith
  rw [abs_le]
  exact ⟨by have := hone s2 s1; rw [abs_sub_comm] at this; linarith, hone s1 s2⟩

/-- `U` is `1`-Lipschitz in its second variable `p` on `(R - s, ∞)` (using Lemma 4). -/
lemma U_lip_snd {R s p1 p2 : ℝ}
    (hR : min sol.Δ sol.P < R) (h1 : R < s + p1) (h2 : R < s + p2) :
    |sol.U s p1 - sol.U s p2| ≤ |p1 - p2| := by
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  have hone : ∀ q1 q2 : ℝ, R < s + q1 → R < s + q2 → sol.U s q1 - sol.U s q2 ≤ |q1 - q2| :=
    fun q1 q2 hq1 hq2 => by
      rw [sol.p_cutoff_equivalence_U hR hq1, sol.p_cutoff_equivalence_U hR hq2]
      have hle : sol.U_cut R s q1 ≤ sol.U_cut R s q2 + |q1 - q2| := by
        apply csSup_le (sol.U_cut_set_nonempty hR_pos)
        rintro r ⟨y, hyS, hyR, rfl⟩
        have hq2_le : sol.A y q2 - |y - s| ≤ sol.U_cut R s q2 :=
          le_csSup (sol.U_cut_set_bddAbove hq2) ⟨y, hyS, hyR, rfl⟩
        have hyR' := abs_le.mp hyR
        have hlip := sol.hA_lip_dist y q1 q2 (by linarith) (by linarith)
        rw [abs_le] at hlip
        linarith
      linarith
  rw [abs_le]
  exact ⟨by have := hone p2 p1 h2 h1; rw [abs_sub_comm] at this; linarith, hone p1 p2 h1 h2⟩

/-- `V` is `1`-Lipschitz in its second variable `p` on `(R - s, ∞)` (using Lemma 4). -/
lemma V_lip_snd {R s p1 p2 : ℝ}
    (hR : min sol.Δ sol.P < R) (h1 : R < s + p1) (h2 : R < s + p2) :
    |sol.V s p1 - sol.V s p2| ≤ |p1 - p2| := by
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  have hone : ∀ q1 q2 : ℝ, R < s + q1 → R < s + q2 → sol.V s q1 - sol.V s q2 ≤ |q1 - q2| :=
    fun q1 q2 hq1 hq2 => by
      rw [sol.p_cutoff_equivalence_V hR hq1, sol.p_cutoff_equivalence_V hR hq2]
      have hle : sol.V_cut R s q1 - |q1 - q2| ≤ sol.V_cut R s q2 := by
        apply le_csInf (sol.V_cut_set_nonempty hR_pos)
        rintro r ⟨y, hyS, hyR, rfl⟩
        have hq1_le : sol.V_cut R s q1 ≤ sol.A y q1 + |y - s| :=
          csInf_le (sol.V_cut_set_bddBelow hq1) ⟨y, hyS, hyR, rfl⟩
        have hyR' := abs_le.mp hyR
        have hlip := sol.hA_lip_dist y q1 q2 (by linarith) (by linarith)
        rw [abs_le] at hlip
        linarith
      linarith
  rw [abs_le]
  exact ⟨by have := hone p2 p1 h2 h1; rw [abs_sub_comm] at this; linarith, hone p1 p2 h1 h2⟩

/-- `P`-periodicity of `U` and `V`. -/
lemma U_per (s p : ℝ) (k : ℤ) :
    sol.U (s + (k : ℝ) * sol.P) (p - (k : ℝ) * sol.P) = sol.U s p := by
  unfold U
  congr 1
  ext r
  constructor
  · rintro ⟨y, hyS, hyp, rfl⟩
    refine ⟨y - (k : ℝ) * sol.P, ?_, by linarith, ?_⟩
    · have := sol.hS_per y (-k) hyS; simpa [Int.cast_neg, sub_eq_add_neg] using this
    · have h1 := sol.hA_per y (p - (k : ℝ) * sol.P) (-k)
      have h2 : y + ((-k : ℤ) : ℝ) * sol.P = y - (k : ℝ) * sol.P := by push_cast; ring
      have h3 : p - (k : ℝ) * sol.P - ((-k : ℤ) : ℝ) * sol.P = p := by push_cast; ring
      rw [h2, h3] at h1
      rw [h1]
      congr 2; ring
  · rintro ⟨y, hyS, hyp, rfl⟩
    refine ⟨y + (k : ℝ) * sol.P, sol.hS_per y k hyS, by linarith, ?_⟩
    rw [sol.hA_per y p k]
    congr 2; ring

lemma V_per (s p : ℝ) (k : ℤ) :
    sol.V (s + (k : ℝ) * sol.P) (p - (k : ℝ) * sol.P) = sol.V s p := by
  unfold V
  congr 1
  ext r
  constructor
  · rintro ⟨y, hyS, hyp, rfl⟩
    refine ⟨y - (k : ℝ) * sol.P, ?_, by linarith, ?_⟩
    · have := sol.hS_per y (-k) hyS; simpa [Int.cast_neg, sub_eq_add_neg] using this
    · have h1 := sol.hA_per y (p - (k : ℝ) * sol.P) (-k)
      have h2 : y + ((-k : ℤ) : ℝ) * sol.P = y - (k : ℝ) * sol.P := by push_cast; ring
      have h3 : p - (k : ℝ) * sol.P - ((-k : ℤ) : ℝ) * sol.P = p := by push_cast; ring
      rw [h2, h3] at h1
      rw [h1]
      congr 2; ring
  · rintro ⟨y, hyS, hyp, rfl⟩
    refine ⟨y + (k : ℝ) * sol.P, sol.hS_per y k hyS, by linarith, ?_⟩
    rw [sol.hA_per y p k]
    congr 2; ring

/-- Range bounds `M_- ≤ V(s, p) ≤ U(s, p) ≤ M_+` on `{s + p > R}` (for `R > min(Δ, P)`). -/
lemma envelope_bounds {R s p : ℝ} (hR : min sol.Δ sol.P < R) (hdom : R < s + p) :
    sol.M_neg ≤ sol.V s p ∧ sol.V s p ≤ sol.U s p ∧ sol.U s p ≤ sol.M_pos := by
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  have hV_lo : sol.M_neg ≤ sol.V s p := by
    apply le_csInf (sol.V_set_nonempty s p)
    rintro r ⟨y, hyS, hyp, rfl⟩
    have := (sol.hA_range y hyS p (by linarith)).1
    have := abs_nonneg (y - s)
    linarith
  have hU_hi : sol.U s p ≤ sol.M_pos := by
    apply csSup_le (sol.U_set_nonempty s p)
    rintro r ⟨y, hyS, hyp, rfl⟩
    have := (sol.hA_range y hyS p (by linarith)).2
    have := abs_nonneg (y - s)
    linarith
  have hVU : sol.V s p ≤ sol.U s p := by
    refine le_of_forall_pos_le_add fun ε hε => ?_
    let δ := min R (ε / 2)
    have hδ_pos : 0 < δ := lt_min hR_pos (half_pos hε)
    rcases sol.exists_mem_S_in_Ioo (a := s - δ) (b := s + δ) (by linarith) with ⟨y, hyS, hyI⟩
    have hyδ : |y - s| ≤ δ := by rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]
    have hyR : |y - s| ≤ R := hyδ.trans (min_le_left _ _)
    have hyp : -p < y := by rw [abs_le] at hyR; linarith
    have hVle : sol.V s p ≤ sol.A y p + |y - s| :=
      csInf_le (sol.V_set_bddBelow s p) ⟨y, hyS, hyp, rfl⟩
    have hUge : sol.A y p - |y - s| ≤ sol.U s p :=
      le_csSup (sol.U_set_bddAbove s p) ⟨y, hyS, hyp, rfl⟩
    have hyε : |y - s| ≤ ε / 2 := hyδ.trans (min_le_right _ _)
    linarith
  exact ⟨hV_lo, hVU, hU_hi⟩

/-- `p ↦ U(s, p) - A(s, p)` is antitone on `(R - s, ∞)` for `s ∈ 𝒮` (by Lemmas 3 & 4). -/
lemma U_sub_A_antitone {R s : ℝ} (hR : min sol.Δ sol.P < R) (hs : s ∈ sol.S) :
    AntitoneOn (fun p => sol.U s p - sol.A s p) (Ioi (R - s)) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ioi] at hp1 hp2
  have h1 : R < s + p1 := by linarith
  have h2 : R < s + p2 := by linarith
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  dsimp only
  rw [sol.p_cutoff_equivalence_U hR h1, sol.p_cutoff_equivalence_U hR h2]
  have hsub : sol.U_cut R s p2 - sol.A s p2 ≤ sol.U_cut R s p1 - sol.A s p1 := by
    have hle : sol.U_cut R s p2 ≤ sol.A s p2 + (sol.U_cut R s p1 - sol.A s p1) := by
      apply csSup_le (sol.U_cut_set_nonempty hR_pos)
      rintro r ⟨y, hyS, hyR, rfl⟩
      have hdom_y : max (-s) (-y) ≤ p1 := by
        rw [max_le_iff]; rw [abs_le] at hyR; constructor <;> linarith
      have hdom_y2 : max (-s) (-y) ≤ p2 := hdom_y.trans hp12
      have hmono := sol.two_label_comparison hs hyS hdom_y hdom_y2 hp12
      have hp1_le : sol.A y p1 - |y - s| ≤ sol.U_cut R s p1 :=
        le_csSup (sol.U_cut_set_bddAbove h1) ⟨y, hyS, hyR, rfl⟩
      have hA_le : sol.A s p1 ≤ sol.U_cut R s p1 := by
        rw [← sol.p_cutoff_equivalence_U hR h1]
        exact (sol.V_le_A_le_U hs (by linarith)).2
      have hmax1 : max (sol.A y p1 - sol.A s p1 - |y - s|) 0 ≤ sol.U_cut R s p1 - sol.A s p1 :=
        max_le (by linarith) (by linarith)
      have hle2 : sol.A y p2 - sol.A s p2 - |y - s| ≤ max (sol.A y p2 - sol.A s p2 - |y - s|) 0 :=
        le_max_left _ _
      linarith
    linarith
  exact hsub

/-- `p ↦ A(s, p) - V(s, p)` is antitone on `(R - s, ∞)` for `s ∈ 𝒮` (by Lemmas 3 & 4). -/
lemma A_sub_V_antitone {R s : ℝ} (hR : min sol.Δ sol.P < R) (hs : s ∈ sol.S) :
    AntitoneOn (fun p => sol.A s p - sol.V s p) (Ioi (R - s)) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ioi] at hp1 hp2
  have h1 : R < s + p1 := by linarith
  have h2 : R < s + p2 := by linarith
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  dsimp only
  rw [sol.p_cutoff_equivalence_V hR h1, sol.p_cutoff_equivalence_V hR h2]
  have hle : sol.A s p2 - (sol.A s p1 - sol.V_cut R s p1) ≤ sol.V_cut R s p2 := by
    apply le_csInf (sol.V_cut_set_nonempty hR_pos)
    rintro r ⟨y, hyS, hyR, rfl⟩
    have hdom_y : max (-y) (-s) ≤ p1 := by
      rw [max_le_iff]; rw [abs_le] at hyR; constructor <;> linarith
    have hdom_y2 : max (-y) (-s) ≤ p2 := hdom_y.trans hp12
    have hmono := sol.two_label_comparison hyS hs hdom_y hdom_y2 hp12
    rw [abs_sub_comm s y] at hmono
    have hp1_le : sol.V_cut R s p1 ≤ sol.A y p1 + |y - s| :=
      csInf_le (sol.V_cut_set_bddBelow h1) ⟨y, hyS, hyR, rfl⟩
    have hA_ge : sol.V_cut R s p1 ≤ sol.A s p1 := by
      rw [← sol.p_cutoff_equivalence_V hR h1]
      exact (sol.V_le_A_le_U hs (by linarith)).1
    have hmax1 : max (sol.A s p1 - sol.A y p1 - |y - s|) 0 ≤ sol.A s p1 - sol.V_cut R s p1 :=
      max_le (by linarith) (by linarith)
    have hle2 : sol.A s p2 - sol.A y p2 - |y - s| ≤ max (sol.A s p2 - sol.A y p2 - |y - s|) 0 :=
      le_max_left _ _
    linarith
  linarith

/-- `p ↦ W(s, p) = U(s, p) - V(s, p)` is antitone on `(R - s, ∞)` for ALL `s ∈ ℝ`. -/
lemma W_antitone_snd {R s : ℝ} (hR : min sol.Δ sol.P < R) :
    AntitoneOn (sol.W s) (Ioi (R - s)) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ioi] at hp1 hp2
  refine le_of_forall_pos_le_add fun ε hε => ?_
  let δ := min (s + p1 - R) (ε / 4)
  have hδ_pos : 0 < δ := lt_min (by linarith) (by linarith)
  rcases sol.exists_mem_S_in_Ioo (a := s - δ) (b := s + δ) (by linarith) with ⟨s', hs'S, hs'I⟩
  have hdist : |s' - s| ≤ δ := by rw [abs_le]; constructor <;> linarith [hs'I.1, hs'I.2]
  have hs'p1 : R - s' < p1 := by
    have hδ_le : δ ≤ s + p1 - R := min_le_left _ _
    linarith [hs'I.1]
  have hs'p2 : R - s' < p2 := lt_of_lt_of_le hs'p1 hp12
  have hUA := sol.U_sub_A_antitone hR hs'S hs'p1 hs'p2 hp12
  have hAV := sol.A_sub_V_antitone hR hs'S hs'p1 hs'p2 hp12
  have hWs' : sol.W s' p2 ≤ sol.W s' p1 := by unfold W; linarith
  have hU1 := abs_le.mp (sol.U_lip_fst p1 s' s)
  have hV1 := abs_le.mp (sol.V_lip_fst p1 s' s)
  have hU2 := abs_le.mp (sol.U_lip_fst p2 s' s)
  have hV2 := abs_le.mp (sol.V_lip_fst p2 s' s)
  have hdist_ε : |s' - s| ≤ ε / 4 := hdist.trans (min_le_right _ _)
  unfold W at hWs' ⊢
  linarith

end CharacteristicSolution

end StringStopping
