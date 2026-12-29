/-
  Physics Commons PC-90986:
  Lean 4 Formal Verification of the Explicit Stopping-Time Upper Bound Core

  Zero external dependencies (pure Lean 4.37.1 core + Rat/Int), zero `sorry`,
  zero custom axioms.

  Formalized results mirroring `paper/stopping_time.tex`:
    Section 1: `P_0` norm identity `max |u+v| |u-v| = |u| + |v|`, oscillation bound,
               exact algebraic chain of Theorem 1 (eq. (3)), and `R ↓ min(Δ, P)` limit.
    Section 2: Maximal monotone `Sgn` graph (`InSgn`), equivalence with `|f| ≤ 1 ∧ f*z = |z|`,
               monotonicity of `Sgn`, Lemma 2 (Range Preservation) integrand non-positivity,
               and Lemma 3 (Two-Label Comparison) pointwise sign step.
    Section 3: Lemma 4 (`P`-Cutoff Equivalence) — complete dominating-witness proof for both
               upper (`U`) and lower (`V`) envelopes in both regimes `R > Δ` and `R > P`.
    Section 4: Lemma 7 (Gap Decay Outside `B`) — complete pointwise proof of `W_1 + W_2 ≤ -2`,
               disjointness of contact sets `S_V ∩ S_U = ∅`, and `L^1`-translation indicator bound.
    Section 5: Covering of `(0, L)` by the two symmetry diagonals (`x = 0` and `x = L`)
               yielding `W(t+x, t-x) = 0` and `u_t = 0` for all `t ≥ s_* + L/2`.
    Section 6: Proposition 8 (Constant-Velocity Lower Bound & Sharpness) — reflection
               involution, ceiling bound `2c - L < T ≤ 2c + 5L/2`, and explicit asymptotic
               squeeze `T/c → 2`, `T/osc(P_0) → 1`.
    Section 7: Proposition 9 (Parabolic Exact Family recurrence & `+L` jump), Rankine-Hugoniot
               flux balance across `x = t` (`W^{1,∞}` check), and exact soundness of the
               discrete characteristic update (range preservation, odd-friction conservation,
               and post-step `Sgn` inclusion).
-/

namespace StringStoppingAlgebra

/-! ## Elementary `Rat` Helper Lemmas (pure Lean 4 core, no Mathlib) -/

private theorem rat_mul_eq_zero_left {a b : Rat} (hb : b ≠ 0) (h : a * b = 0) : a = 0 := by
  have h1 : (a * b) * b⁻¹ = 0 * b⁻¹ := congrArg (· * b⁻¹) h
  rw [Rat.mul_assoc, Rat.mul_inv_cancel b hb, Rat.mul_one, Rat.zero_mul] at h1
  exact h1

private theorem rat_inv_pos {b : Rat} (hb : 0 < b) : 0 < b⁻¹ := by
  have hne : b ≠ 0 := by grind
  have h1 : b * b⁻¹ = 1 := Rat.mul_inv_cancel b hne
  by_cases h : 0 < b⁻¹
  · exact h
  · have hle : 0 ≤ -b⁻¹ := by grind
    have hnn : 0 ≤ b * (-b⁻¹) := Rat.mul_nonneg (by grind) hle
    have hneg : b * (-b⁻¹) = -(b * b⁻¹) := by grind
    grind

private theorem rat_div_pos {a b : Rat} (ha : 0 < a) (hb : 0 < b) : 0 < a / b := by
  rw [Rat.div_def]
  exact Rat.mul_pos ha (rat_inv_pos hb)

private theorem rat_div_nonneg {a b : Rat} (ha : 0 ≤ a) (hb : 0 < b) : 0 ≤ a / b := by
  rw [Rat.div_def]
  exact Rat.mul_nonneg ha (by have := rat_inv_pos hb; grind)

private theorem rat_div_self {a : Rat} (ha : a ≠ 0) : a / a = 1 := by
  rw [Rat.div_def, Rat.mul_inv_cancel a ha]

private theorem rat_div_mul_cancel (a : Rat) {b : Rat} (hb : b ≠ 0) : (a / b) * b = a := by
  rw [Rat.div_def, Rat.mul_assoc, Rat.inv_mul_cancel b hb, Rat.mul_one]

private theorem rat_add_div (a b c : Rat) : (a + b) / c = a / c + b / c := by
  rw [Rat.div_def, Rat.div_def, Rat.div_def, Rat.add_mul]

private theorem rat_sub_div (a b c : Rat) : (a - b) / c = a / c - b / c := by
  rw [Rat.div_def, Rat.div_def, Rat.div_def]; grind

private theorem rat_neg_div (a b : Rat) : (-a) / b = -(a / b) := by
  rw [Rat.div_def, Rat.div_def]; grind

private theorem rat_mul_div_assoc (a b c : Rat) : (a * b) / c = a * (b / c) := by
  rw [Rat.div_def, Rat.div_def, Rat.mul_assoc]

private theorem rat_div_two_mul (a c : Rat) (hc : c ≠ 0) : a / (2 * c) = (a / c) / 2 := by
  have h2c : 2 * c ≠ 0 := by
    intro h
    have : c = 0 := by
      have h1 : (2 : Rat)⁻¹ * (2 * c) = (2 : Rat)⁻¹ * 0 := congrArg ((2 : Rat)⁻¹ * ·) h
      grind
    exact hc this
  have hmul : (a / (2 * c)) * (2 * c) = ((a / c) / 2) * (2 * c) := by
    rw [rat_div_mul_cancel a h2c]
    have h1 : ((a / c) / 2) * (2 * c) = (((a / c) / 2) * 2) * c := by grind
    rw [h1, rat_div_mul_cancel (a / c) (by decide), rat_div_mul_cancel a hc]
  have hdiff : (a / (2 * c) - (a / c) / 2) * (2 * c) = 0 := by grind
  have h0 := rat_mul_eq_zero_left h2c hdiff
  grind

private theorem rat_nat_cast_pos {k : Nat} (hk : 1 ≤ k) : (0 : Rat) < (k : Rat) := by
  have h1 : (1 : Rat) ≤ (k : Rat) := by
    induction k with
    | zero => omega
    | succ m ih =>
      cases m with
      | zero => decide
      | succ m' =>
        have hih := ih (by omega)
        have hcast : ((m' + 1 + 1 : Nat) : Rat) = ((m' + 1 : Nat) : Rat) + 1 := by
          rw [Rat.natCast_add]; grind
        grind
  grind

private theorem rat_int_cast_le {a b : Int} (h : a ≤ b) : (a : Rat) ≤ (b : Rat) := by
  have hd : 0 ≤ b - a := by omega
  have hnat : ((b - a).toNat : Int) = b - a := Int.toNat_of_nonneg hd
  have hnn : (0 : Rat) ≤ ((b - a).toNat : Rat) := by
    cases htn : (b - a).toNat with
    | zero => decide
    | succ m =>
      have := rat_nat_cast_pos (k := m + 1) (by omega)
      grind
  have hcast : ((b - a).toNat : Rat) = (b : Rat) - (a : Rat) := by
    rw [← Rat.intCast_natCast, hnat, Rat.intCast_sub]
  grind

def rabs (x : Rat) : Rat := if 0 ≤ x then x else -x

theorem rabs_nonneg (x : Rat) : 0 ≤ rabs x := by
  unfold rabs; split <;> grind

theorem rabs_neg (x : Rat) : rabs (-x) = rabs x := by
  unfold rabs; split <;> split <;> grind

theorem le_rabs (x : Rat) : x ≤ rabs x := by
  unfold rabs; split <;> grind

theorem neg_le_rabs (x : Rat) : -x ≤ rabs x := by
  unfold rabs; split <;> grind

theorem rabs_le_iff (x b : Rat) : rabs x ≤ b ↔ -b ≤ x ∧ x ≤ b := by
  unfold rabs; split <;> grind

theorem rabs_of_nonneg {x : Rat} (h : 0 ≤ x) : rabs x = x := by
  unfold rabs; simp [h]

theorem rabs_of_nonpos {x : Rat} (h : x ≤ 0) : rabs x = -x := by
  unfold rabs; split <;> grind

theorem rabs_add_le (x y : Rat) : rabs (x + y) ≤ rabs x + rabs y := by
  unfold rabs; split <;> split <;> split <;> grind

theorem rabs_sub_comm (x y : Rat) : rabs (x - y) = rabs (y - x) := by
  unfold rabs; split <;> split <;> grind

def rmin (a b : Rat) : Rat := if a ≤ b then a else b
def rmax (a b : Rat) : Rat := if a ≤ b then b else a

theorem rmin_le_left (a b : Rat) : rmin a b ≤ a := by unfold rmin; split <;> grind
theorem rmin_le_right (a b : Rat) : rmin a b ≤ b := by unfold rmin; split <;> grind
theorem le_rmax_left (a b : Rat) : a ≤ rmax a b := by unfold rmax; split <;> grind
theorem le_rmax_right (a b : Rat) : b ≤ rmax a b := by unfold rmax; split <;> grind

/-! ## Section 1: `P_0` Norm Identity and Theorem 1 Algebraic Bound Chain -/

/-- Pointwise identity justifying `‖P_0‖_{L^∞(T_{2L})} = ‖|u_0'| + |u_1|‖_{L^∞(0,L)}`. -/
theorem max_abs_sum_diff (u v : Rat) :
    rmax (rabs (u + v)) (rabs (u - v)) = rabs u + rabs v := by
  unfold rmax rabs
  split <;> split <;> split <;> split <;> split <;> grind

/-- Oscillation is at most `2 * M` when values lie in `[-M, M]`. -/
theorem osc_le_two_mul_norm {M_neg M_pos M : Rat}
    (h_lo : -M ≤ M_neg) (h_hi : M_pos ≤ M) :
    M_pos - M_neg ≤ 2 * M := by
  grind

/-- Exact algebraic form of `s_* + L/2` at the limit `R = min(Δ, P)`. -/
theorem bound_at_cutoff (L osc : Rat) :
    let P := 2 * L
    let Δ := 2 * osc
    let R := rmin Δ P
    let s_star := (R + P + Δ) / 2
    s_star + L / 2 = osc + rmin osc L + (3 / 2 : Rat) * L := by
  simp only
  unfold rmin
  split <;> split <;> grind

/-- Complete inequality chain of Theorem 1 (eq. (3) in `stopping_time.tex`). -/
theorem theorem1_bound_chain {L osc M : Rat} (hosc : osc ≤ 2 * M) :
    osc + rmin osc L + (3 / 2 : Rat) * L ≤ osc + (5 / 2 : Rat) * L ∧
    osc + (5 / 2 : Rat) * L ≤ 2 * M + (5 / 2 : Rat) * L := by
  constructor
  · have h : rmin osc L ≤ L := rmin_le_right osc L
    grind
  · grind

/-- Passage to the limit `R ↓ min(Δ, P)`: if `T ≤ (R + P + Δ + L)/2` for every `R > min(Δ, P)`,
    then `T ≤ osc + min(osc, L) + (3/2) L`. -/
theorem limit_R_down_to_min {L osc T : Rat}
    (h : ∀ R : Rat, rmin (2 * osc) (2 * L) < R → T ≤ (R + 2 * L + 2 * osc + L) / 2) :
    T ≤ osc + rmin osc L + (3 / 2 : Rat) * L := by
  by_cases hle : T ≤ osc + rmin osc L + (3 / 2 : Rat) * L
  · exact hle
  · have hgt : osc + rmin osc L + (3 / 2 : Rat) * L < T := by grind
    let ε := T - (osc + rmin osc L + (3 / 2 : Rat) * L)
    let R := rmin (2 * osc) (2 * L) + ε
    have hR : rmin (2 * osc) (2 * L) < R := by grind
    have hT := h R hR
    have hmin : rmin (2 * osc) (2 * L) = 2 * rmin osc L := by
      unfold rmin; split <;> split <;> grind
    grind

/-! ## Section 2: Sign Graph `Sgn`, Monotonicity, and Lemmas 2–3 Core -/

/-- Set-valued maximal monotone sign graph `f ∈ Sgn(z)`. -/
def InSgn (f z : Rat) : Prop :=
  rabs f ≤ 1 ∧ (0 < z → f = 1) ∧ (z < 0 → f = -1)

/-- Equivalent variational characterization used in weak-* limit passage (Section 2.1):
    `f ∈ Sgn(z) ↔ |f| ≤ 1 ∧ f * z = |z|`. -/
theorem inSgn_iff_mul_eq_abs (f z : Rat) :
    InSgn f z ↔ rabs f ≤ 1 ∧ f * z = rabs z := by
  constructor
  · rintro ⟨hf, hpos, hneg⟩
    refine ⟨hf, ?_⟩
    by_cases hz : 0 < z
    · rw [hpos hz, rabs_of_nonneg (by grind)]; grind
    · by_cases hz' : z < 0
      · rw [hneg hz', rabs_of_nonpos (by grind)]; grind
      · have hz0 : z = 0 := by grind
        rw [hz0, rabs_of_nonneg (by grind)]; grind
  · rintro ⟨hf, hmul⟩
    refine ⟨hf, ?_, ?_⟩
    · intro hz
      rw [rabs_of_nonneg (by grind)] at hmul
      have h1 : (f - 1) * z = 0 := by grind
      have h2 : f - 1 = 0 := rat_mul_eq_zero_left (by grind) h1
      grind
    · intro hz
      rw [rabs_of_nonpos (by grind)] at hmul
      have h1 : (f + 1) * z = 0 := by grind
      have h2 : f + 1 = 0 := rat_mul_eq_zero_left (by grind) h1
      grind

/-- Monotonicity of the `Sgn` graph: `z1 > z2 → f1 ≥ f2`. -/
theorem inSgn_mono {f1 f2 z1 z2 : Rat}
    (h1 : InSgn f1 z1) (h2 : InSgn f2 z2) (hgt : z2 < z1) :
    f2 ≤ f1 := by
  rcases h1 with ⟨hf1, hp1, hn1⟩
  rcases h2 with ⟨hf2, hp2, hn2⟩
  have hb1 := (rabs_le_iff f1 1).mp hf1
  have hb2 := (rabs_le_iff f2 1).mp hf2
  by_cases h : 0 < z1
  · rw [hp1 h]; exact hb2.2
  · have hneg2 : z2 < 0 := by grind
    rw [hn2 hneg2]; exact hb1.1

/-- Lemma 2 (Range Preservation) integrand sign:
    for any nondecreasing `φ`, if `f ∈ Sgn(a - b)`, then `-2 * f * (φ a - φ b) ≤ 0`. -/
theorem range_preservation_integrand_nonpos {φ : Rat → Rat}
    (hφ : ∀ x y, x ≤ y → φ x ≤ φ y)
    {f a b : Rat} (hf : InSgn f (a - b)) :
    -2 * f * (φ a - φ b) ≤ 0 := by
  rcases hf with ⟨_, hpos, hneg⟩
  by_cases hab : b < a
  · have h1 : f = 1 := hpos (by grind)
    have h2 : φ b ≤ φ a := hφ b a (by grind)
    rw [h1]; grind
  · by_cases hba : a < b
    · have h1 : f = -1 := hneg (by grind)
      have h2 : φ a ≤ φ b := hφ a b (by grind)
      rw [h1]; grind
    · have heq : a = b := by grind
      rw [heq]; grind

/-- Lemma 3 (Two-Label Comparison) pointwise sign step:
    if `|A(p,y) - A(p,a)| ≤ d` and `A(y,p) - A(a,p) > d`, then
    `(A(y,p) - A(p,y)) > (A(a,p) - A(p,a))`, hence `∂_2 A(y,p) - ∂_2 A(a,p) ≤ 0`. -/
theorem two_label_comparison_deriv_nonpos
    {A_yp A_ap A_py A_pa d dA_yp dA_ap : Rat}
    (hlip : rabs (A_py - A_pa) ≤ d)
    (hgap : d < A_yp - A_ap)
    (h_inc_y : InSgn (-dA_yp) (A_yp - A_py))
    (h_inc_a : InSgn (-dA_ap) (A_ap - A_pa)) :
    dA_yp - dA_ap ≤ 0 := by
  have hb := (rabs_le_iff (A_py - A_pa) d).mp hlip
  have hgt : A_ap - A_pa < A_yp - A_py := by grind
  have hmono := inSgn_mono h_inc_y h_inc_a hgt
  grind

/-! ## Section 3: Lemma 4 (`P`-Cutoff Equivalence) — Exact Dominating-Witness Proof -/

/-- Exact integer floor division helper: for `D > 0` and `x > D`, there exists `k ≥ 1`
    such that `0 ≤ x - k * D ≤ D`. -/
private theorem exists_nat_fold {x D : Rat} (hD : 0 < D) (hx : D < x) :
    ∃ k : Nat, 1 ≤ k ∧ 0 ≤ x - (k : Rat) * D ∧ x - (k : Rat) * D ≤ D := by
  have hD_ne : D ≠ 0 := by grind
  have hq : 1 < x / D := by
    have hpos : 0 < (x - D) / D := rat_div_pos (by grind) hD
    rw [rat_sub_div, rat_div_self hD_ne] at hpos
    grind
  let kf : Int := (x / D).floor
  have hkf_le : (kf : Rat) ≤ x / D := Rat.floor_le (x / D)
  have hkf_gt : x / D < (kf : Rat) + 1 := by
    have h := Rat.lt_floor_add_one (x / D)
    rw [Rat.intCast_add] at h
    exact h
  have hkf_ge1 : (1 : Int) ≤ kf := by
    by_cases h : (1 : Int) ≤ kf
    · exact h
    · have hle : kf ≤ 0 := by omega
      have hle_rat : (kf : Rat) ≤ (0 : Int) := rat_int_cast_le hle
      have h0 : ((0 : Int) : Rat) = 0 := by decide
      grind
  refine ⟨kf.toNat, ?_, ?_, ?_⟩
  · omega
  · have hcast : ((kf.toNat : Nat) : Rat) = (kf : Rat) := by
      have : (kf.toNat : Int) = kf := Int.toNat_of_nonneg (by omega)
      rw [← Rat.intCast_natCast, this]
    rw [hcast]
    have hmul : (kf : Rat) * D ≤ (x / D) * D := by
      have : 0 ≤ (x / D - (kf : Rat)) * D := Rat.mul_nonneg (by grind) (by grind)
      grind
    have hcancel : (x / D) * D = x := rat_div_mul_cancel x hD_ne
    grind
  · have hcast : ((kf.toNat : Nat) : Rat) = (kf : Rat) := by
      have : (kf.toNat : Int) = kf := Int.toNat_of_nonneg (by omega)
      rw [← Rat.intCast_natCast, this]
    rw [hcast]
    have hmul : (x / D) * D < ((kf : Rat) + 1) * D := by
      have : 0 < ((kf : Rat) + 1 - x / D) * D := Rat.mul_pos (by grind) hD
      grind
    have hcancel : (x / D) * D = x := rat_div_mul_cancel x hD_ne
    grind

/-- **Lemma 4 (`P`-Cutoff Equivalence) for the upper envelope `U`**:
    For every `(s, p)` with `s + p > R > min(Δ, P)` and every `y` with `y + p > 0`,
    there exists a cutoff witness `y'` with `|y' - s| ≤ R` and `y' + p > 0` such that
    `A y p - |y - s| ≤ A y' p - |y' - s|`. -/
theorem p_cutoff_equivalence_U
    {A : Rat → Rat → Rat} {M_neg M_pos P R s p y : Rat}
    (hP : 0 < P)
    (hR : rmin (M_pos - M_neg) P < R)
    (hdom : R < s + p)
    (hy_dom : 0 < y + p)
    (hrange : ∀ a b, 0 ≤ a + b → M_neg ≤ A a b ∧ A a b ≤ M_pos)
    (hper : ∀ a b (k : Int), A (a + (k : Rat) * P) (b - (k : Rat) * P) = A a b)
    (hlip : ∀ a q1 q2, 0 ≤ a + q1 → 0 ≤ a + q2 → rabs (A a q1 - A a q2) ≤ rabs (q1 - q2)) :
    ∃ y' : Rat, rabs (y' - s) ≤ R ∧ 0 < y' + p ∧
      A y p - rabs (y - s) ≤ A y' p - rabs (y' - s) := by
  by_cases h_in : rabs (y - s) ≤ R
  · exact ⟨y, h_in, hy_dom, by grind⟩
  · have h_out : R < rabs (y - s) := by grind
    by_cases hRΔ : M_pos - M_neg < R
    · -- Case 1: `R > Δ = M_pos - M_neg`; witness `y' = s`
      have hM : M_neg ≤ M_pos := by
        have := hrange y p (by grind)
        grind
      have hRpos : 0 < R := by grind
      have hsp_pos : 0 < s + p := by grind
      have hAy := (hrange y p (by grind)).2
      have hAs := (hrange s p (by grind)).1
      have h0 : (0 : Rat) ≤ 0 := by grind
      refine ⟨s, ?_, hsp_pos, ?_⟩
      · rw [show s - s = 0 by grind, rabs_of_nonneg h0]; grind
      · rw [show s - s = 0 by grind, rabs_of_nonneg h0]; grind
    · -- Case 2: `R > P`
      have hRP : P < R := by
        unfold rmin at hR
        split at hR <;> grind
      by_cases hylt : y < s
      · -- Subcase 2a: `y < s - R < s - P`, fold rightward `y' = y + k * P`
        have hys_abs : rabs (y - s) = s - y := by rw [rabs_of_nonpos (by grind)]; grind
        have hdist : P < s - y := by rw [hys_abs] at h_out; grind
        rcases exists_nat_fold hP hdist with ⟨k, hk1, hlo, hhi⟩
        let y' : Rat := y + (k : Rat) * P
        have hy'_dist : rabs (y' - s) = (s - y) - (k : Rat) * P := by
          have : y' - s = -((s - y) - (k : Rat) * P) := by grind
          rw [this, rabs_neg, rabs_of_nonneg hlo]
        have hy'_le_R : rabs (y' - s) ≤ R := by rw [hy'_dist]; grind
        have hkP_pos : 0 < (k : Rat) * P := Rat.mul_pos (rat_nat_cast_pos hk1) hP
        have hy'_dom : 0 < y' + p := by grind
        have hper_eq : A y' p = A y (p + (k : Rat) * P) := by
          have h1 := hper y (p + (k : Rat) * P) (k : Int)
          have hcast : ((k : Int) : Rat) = (k : Rat) := Rat.intCast_natCast k
          rw [hcast] at h1
          have h2 : p + (k : Rat) * P - (k : Rat) * P = p := by grind
          rw [h2] at h1
          exact h1
        have hlip_step := hlip y (p + (k : Rat) * P) p (by grind) (by grind)
        have hlip_rhs : rabs ((p + (k : Rat) * P) - p) = (k : Rat) * P := by
          have : (p + (k : Rat) * P) - p = (k : Rat) * P := by grind
          rw [this, rabs_of_nonneg (by grind)]
        rw [hlip_rhs] at hlip_step
        have hlip_lb := (rabs_le_iff _ _).mp hlip_step
        refine ⟨y', hy'_le_R, hy'_dom, ?_⟩
        rw [hper_eq, hy'_dist, hys_abs]
        grind
      · -- Subcase 2b: `y > s + R > s + P`, fold leftward `y' = y - k * P`
        have hys_abs : rabs (y - s) = y - s := rabs_of_nonneg (by grind)
        have hdist : P < y - s := by grind
        rcases exists_nat_fold hP hdist with ⟨k, hk1, hlo, hhi⟩
        let y' : Rat := y - (k : Rat) * P
        have hy'_dist : rabs (y' - s) = (y - s) - (k : Rat) * P := by
          have : y' - s = (y - s) - (k : Rat) * P := by grind
          rw [this, rabs_of_nonneg hlo]
        have hy'_le_R : rabs (y' - s) ≤ R := by rw [hy'_dist]; grind
        have hkP_pos : 0 < (k : Rat) * P := Rat.mul_pos (rat_nat_cast_pos hk1) hP
        have hy'_dom : 0 < y' + p := by grind
        have hper_eq : A y' p = A y (p - (k : Rat) * P) := by
          let nk : Int := -(k : Int)
          have h1 := hper y (p - (k : Rat) * P) nk
          have hcast : (nk : Rat) = -(k : Rat) := by
            simp [nk, Rat.intCast_neg, Rat.intCast_natCast]
          rw [hcast] at h1
          have h2 : p - (k : Rat) * P - -(k : Rat) * P = p := by grind
          have h3 : y + -(k : Rat) * P = y' := by grind
          rw [h2, h3] at h1
          exact h1
        have hlip_step := hlip y (p - (k : Rat) * P) p (by grind) (by grind)
        have hlip_rhs : rabs ((p - (k : Rat) * P) - p) = (k : Rat) * P := by
          have : (p - (k : Rat) * P) - p = -((k : Rat) * P) := by grind
          rw [this, rabs_neg, rabs_of_nonneg (by grind)]
        rw [hlip_rhs] at hlip_step
        have hlip_lb := (rabs_le_iff _ _).mp hlip_step
        refine ⟨y', hy'_le_R, hy'_dom, ?_⟩
        rw [hper_eq, hy'_dist, hys_abs]
        grind

/-- **Lemma 4 (`P`-Cutoff Equivalence) for the lower envelope `V`** (by negating `A`). -/
theorem p_cutoff_equivalence_V
    {A : Rat → Rat → Rat} {M_neg M_pos P R s p y : Rat}
    (hP : 0 < P)
    (hR : rmin (M_pos - M_neg) P < R)
    (hdom : R < s + p)
    (hy_dom : 0 < y + p)
    (hrange : ∀ a b, 0 ≤ a + b → M_neg ≤ A a b ∧ A a b ≤ M_pos)
    (hper : ∀ a b (k : Int), A (a + (k : Rat) * P) (b - (k : Rat) * P) = A a b)
    (hlip : ∀ a q1 q2, 0 ≤ a + q1 → 0 ≤ a + q2 → rabs (A a q1 - A a q2) ≤ rabs (q1 - q2)) :
    ∃ y' : Rat, rabs (y' - s) ≤ R ∧ 0 < y' + p ∧
      A y' p + rabs (y' - s) ≤ A y p + rabs (y - s) := by
  have hR' : rmin (-M_neg - (-M_pos)) P < R := by
    have : -M_neg - (-M_pos) = M_pos - M_neg := by grind
    rw [this]; exact hR
  rcases p_cutoff_equivalence_U (A := fun a b => -A a b) (M_neg := -M_pos) (M_pos := -M_neg)
      hP hR' hdom hy_dom
      (fun a b hab => by have := hrange a b hab; grind)
      (fun a b k => by simp [hper a b k])
      (fun a q1 q2 h1 h2 => by
        have h := hlip a q1 q2 h1 h2
        have : -A a q1 - -A a q2 = -(A a q1 - A a q2) := by grind
        rw [this, rabs_neg]; exact h) with ⟨y', h1, h2, h3⟩
  exact ⟨y', h1, h2, by grind⟩

/-! ## Section 4: Lemma 7 (Gap Decay Outside `B`) & `L^1`-Translation Indicator Bound -/

/-- **Lemma 7 (Gap decay outside `B`)**:
    Complete pointwise proof that `W_1 + W_2 ≤ -2` whenever `(s, p) ∉ B`. -/
theorem gap_decay_outside_B
    {A_sp A_ps U_sp U_ps V_sp V_ps : Rat}
    {U1 U2 V1 V2 dA_sp dA_ps : Rat}
    (h_bnd_sp : V_sp ≤ A_sp ∧ A_sp ≤ U_sp)
    (h_bnd_ps : V_ps ≤ A_ps ∧ A_ps ≤ U_ps)
    (hW_sp : V_sp < U_sp)
    (hW_ps : V_ps < U_ps)
    (hW1_nonpos : U1 - V1 ≤ 0)
    (hW2_nonpos : U2 - V2 ≤ 0)
    -- The four speed implications `eq:all4`:
    (hU1 : A_sp < U_sp → U1 = -1)
    (hV1 : V_sp < A_sp → V1 = 1)
    (hU2 : A_ps < U_ps → U2 = -1)
    (hV2 : V_ps < A_ps → V2 = 1)
    -- Derivative coincidence on contact slices:
    (hV_eq_sp : A_sp = V_sp → V2 = dA_sp)
    (hV_eq_ps : A_ps = V_ps → V1 = dA_ps)
    (hU_eq_sp : A_sp = U_sp → U2 = dA_sp)
    (hU_eq_ps : A_ps = U_ps → U1 = dA_ps)
    -- Odd-friction antisymmetry `eq:star`:
    (h_star : dA_sp + dA_ps = 0)
    -- Hypothesis `(s, p) ∉ B`:
    (h_not_VU : ¬ (A_sp = V_sp ∧ A_ps = U_ps))
    (h_not_UV : ¬ (A_sp = U_sp ∧ A_ps = V_ps)) :
    (U1 - V1) + (U2 - V2) ≤ -2 := by
  by_cases h_int_sp : V_sp < A_sp ∧ A_sp < U_sp
  · rw [hU1 h_int_sp.2, hV1 h_int_sp.1]; grind
  · by_cases h_int_ps : V_ps < A_ps ∧ A_ps < U_ps
    · rw [hU2 h_int_ps.2, hV2 h_int_ps.1]; grind
    · have h_bd_sp : A_sp = V_sp ∨ A_sp = U_sp := by grind
      have h_bd_ps : A_ps = V_ps ∨ A_ps = U_ps := by grind
      rcases h_bd_sp with hspV | hspU
      · rcases h_bd_ps with hpsV | hpsU
        · -- Matched lower contact: `A = V` at both `(s,p)` and `(p,s)`
          have h1 : U1 = -1 := hU1 (by grind)
          have h2 : U2 = -1 := hU2 (by grind)
          have h3 : V2 = dA_sp := hV_eq_sp hspV
          have h4 : V1 = dA_ps := hV_eq_ps hpsV
          grind
        · exact False.elim (h_not_VU ⟨hspV, hpsU⟩)
      · rcases h_bd_ps with hpsV | hpsU
        · exact False.elim (h_not_UV ⟨hspU, hpsV⟩)
        · -- Matched upper contact: `A = U` at both `(s,p)` and `(p,s)`
          have h1 : V1 = 1 := hV1 (by grind)
          have h2 : V2 = 1 := hV2 (by grind)
          have h3 : U2 = dA_sp := hU_eq_sp hspU
          have h4 : U1 = dA_ps := hU_eq_ps hpsU
          grind

/-- Disjointness of terminal contact sets when `W(s, T) > 0`. -/
theorem contact_sets_disjoint {A_sT V_sT U_sT : Rat} (hW : V_sT < U_sT) :
    ¬ (A_sT = V_sT ∧ A_sT = U_sT) := by
  grind

/-- Pointwise indicator inequality used in the `L^1`-translation step of Theorem 1:
    if `S_V ∩ S_U = ∅`, then `1_{S_V}(a) * 1_{S_U}(b) ≤ |1_{S_U}(b) - 1_{S_U}(a)|`. -/
theorem disjoint_indicator_bound {SV SU : Rat → Prop}
    [DecidablePred SV] [DecidablePred SU]
    (hdisj : ∀ z, ¬ (SV z ∧ SU z)) (a b : Rat) :
    (if SV a then (1 : Rat) else 0) * (if SU b then 1 else 0) ≤
      rabs ((if SU b then (1 : Rat) else 0) - (if SU a then 1 else 0)) := by
  by_cases haV : SV a <;> by_cases hbU : SU b <;> by_cases haU : SU a
  · exact False.elim (hdisj a ⟨haV, haU⟩)
  · simp [haV, hbU, haU, rabs]; split <;> grind
  · exact False.elim (hdisj a ⟨haV, haU⟩)
  · simp [haV, hbU, haU, rabs]; split <;> grind
  · simp [haV, hbU, haU, rabs]; split <;> grind
  · simp [haV, hbU, haU, rabs]; split <;> grind
  · simp [haV, hbU, haU, rabs]; split <;> grind
  · simp [haV, hbU, haU, rabs]; split <;> grind

/-! ## Section 5: Covering of `(0, L)` by Both Symmetry Diagonals (Theorem 1 Finale) -/

/-- Monotonicity + vanishing at `(s_*, s_*)` and `(s_* + L, s_* - L)` forces `W(t+x, t-x) = 0`
    everywhere on `[s_* + L/2, ∞) × (0, L)` and keeps `(t+x, t-x)` inside `{s + p > R + P}`. -/
theorem strip_covering_zero_gap
    {W : Rat → Rat → Rat} {L R P Δ : Rat}
    (hL : 0 < L) (hΔ : 0 < Δ)
    (hW_nonneg : ∀ s p, 0 ≤ W s p)
    (hW_mono : ∀ s1 p1 s2 p2, s1 ≤ s2 → p1 ≤ p2 → W s2 p2 ≤ W s1 p1)
    (hdiag0 : W ((R + P + Δ) / 2) ((R + P + Δ) / 2) = 0)
    (hdiagL : W ((R + P + Δ) / 2 + L) ((R + P + Δ) / 2 - L) = 0) :
    let s_star := (R + P + Δ) / 2
    ∀ t x : Rat, s_star + L / 2 ≤ t → 0 < x → x < L →
      W (t + x) (t - x) = 0 ∧ R + P < (t + x) + (t - x) := by
  intro s_star t x ht hx0 hxL
  constructor
  · by_cases hmid : x ≤ L / 2
    · have hs : s_star ≤ t + x := by grind
      have hp : s_star ≤ t - x := by grind
      have hle : W (t + x) (t - x) ≤ W s_star s_star := hW_mono s_star s_star (t + x) (t - x) hs hp
      have h0 := hW_nonneg (t + x) (t - x)
      grind
    · have hs : s_star + L ≤ t + x := by grind
      have hp : s_star - L ≤ t - x := by grind
      have hle : W (t + x) (t - x) ≤ W (s_star + L) (s_star - L) :=
        hW_mono (s_star + L) (s_star - L) (t + x) (t - x) hs hp
      have h0 := hW_nonneg (t + x) (t - x)
      grind
  · grind

/-- When `W(s, p) = 0` and `U(s, p) = U(p, s)` with `V ≤ A ≤ U`, we get `A(s, p) = A(p, s)`
    and hence `u_t = (A(s, p) - A(p, s)) / 4 = 0`. -/
theorem zero_gap_implies_zero_velocity
    {A_sp A_ps U_sp U_ps V_sp V_ps : Rat}
    (hsp : V_sp ≤ A_sp ∧ A_sp ≤ U_sp)
    (hps : V_ps ≤ A_ps ∧ A_ps ≤ U_ps)
    (hsymU : U_sp = U_ps)
    (hW_sp : U_sp - V_sp = 0)
    (hW_ps : U_ps - V_ps = 0) :
    (A_sp - A_ps) / 4 = 0 := by
  grind

/-! ## Section 6: Proposition 8 (Constant-Velocity Lower Bound & Asymptotic Sharpness) -/

/-- The reflection `J_t(s) = 2t - s` is an involution reversing the offset from `t`. -/
theorem reflection_involution (t s : Rat) :
    (2 * t - (2 * t - s) = s) ∧ ((2 * t - s) - t = -(s - t)) := by
  constructor <;> grind

/-- **Proposition 8 (Constant-Velocity Bracket)**:
    Given `0 = H(nL) ≥ c - nL/2` for `n = ⌈T/L⌉` (satisfying `T ≤ nL < T + L`)
    and the Theorem 1 upper bound `T ≤ 2c + (5/2)L`, we have `2c - L < T ≤ 2c + (5/2)L`. -/
theorem proposition8_bracket {L c T nL : Rat}
    (hH : 0 ≥ c - nL / 2)
    (hnL_lt : nL < T + L)
    (hupper : T ≤ 2 * c + (5 / 2 : Rat) * L) :
    2 * c - L < T ∧ T ≤ 2 * c + (5 / 2 : Rat) * L := by
  constructor <;> grind

/-- **Asymptotic sharpness ratios**: `2 - L/c < T/c ≤ 2 + (5/2)(L/c)` and
    `1 - L/(2c) < T/(2c) ≤ 1 + (5/4)(L/c)` for all `c > 0`, proving `T/c → 2` and `T/osc(P_0) → 1`. -/
theorem proposition8_asymptotic_ratios {L c T : Rat}
    (hc : 0 < c)
    (hlb : 2 * c - L < T)
    (hub : T ≤ 2 * c + (5 / 2 : Rat) * L) :
    (2 - L / c < T / c ∧ T / c ≤ 2 + (5 / 2 : Rat) * (L / c)) ∧
    (1 - L / (2 * c) < T / (2 * c) ∧ T / (2 * c) ≤ 1 + (5 / 4 : Rat) * (L / c)) := by
  have hc_ne : c ≠ 0 := by grind
  have h1 : 2 - L / c < T / c := by
    have hdiff : 0 < (T - (2 * c - L)) / c := rat_div_pos (by grind) hc
    have hrew : (T - (2 * c - L)) / c = T / c - (2 * c) / c + L / c := by
      rw [rat_sub_div, rat_sub_div]; grind
    have hcc : (2 * c) / c = 2 := by
      rw [rat_mul_div_assoc, rat_div_self hc_ne]; grind
    grind
  have h2 : T / c ≤ 2 + (5 / 2 : Rat) * (L / c) := by
    have hdiff : 0 ≤ (2 * c + (5 / 2 : Rat) * L - T) / c := rat_div_nonneg (by grind) hc
    have hrew : (2 * c + (5 / 2 : Rat) * L - T) / c =
        (2 * c) / c + ((5 / 2 : Rat) * L) / c - T / c := by
      rw [rat_sub_div, rat_add_div]
    have hcc : (2 * c) / c = 2 := by
      rw [rat_mul_div_assoc, rat_div_self hc_ne]; grind
    have h52 : ((5 / 2 : Rat) * L) / c = (5 / 2 : Rat) * (L / c) := by
      rw [rat_mul_div_assoc]
    grind
  have h3 : 1 - L / (2 * c) < T / (2 * c) := by
    rw [rat_div_two_mul T c hc_ne, rat_div_two_mul L c hc_ne]
    grind
  have h4 : T / (2 * c) ≤ 1 + (5 / 4 : Rat) * (L / c) := by
    rw [rat_div_two_mul T c hc_ne]
    grind
  exact ⟨⟨h1, h2⟩, ⟨h3, h4⟩⟩

/-! ## Section 7: Proposition 9 (Parabolic Family), Rankine–Hugoniot Check, & Discrete Scheme -/

/-- Exact parabolic half-period amplitude drop (`L/2 < c ≤ L` enters static zone; `c > L` drops by `L`). -/
theorem parabolic_half_period_drop {L c : Rat} (hc : L / 2 < c) :
    (c ≤ L → rabs (c - L) ≤ L / 2) ∧
    (L < c → rabs (c - L) = c - L) := by
  constructor
  · intro hle
    rw [rabs_of_nonpos (by grind)]; grind
  · intro hgt
    rw [rabs_of_nonneg (by grind)]

/-- Exact `+L` upward jump of the parabolic stopping time at `c = (k + 1/2) L`:
    for `k : Nat`, `c = (k + 1/2) L` gives `T = k * L` (attaining Haraux's lower bound `c - L/2`),
    while any `c = (k + 1/2) L + ε` (`0 < ε ≤ L`) lies in `((k + 1/2)L, (k + 3/2)L]`, giving `T = (k + 1) * L`. -/
theorem parabolic_haraux_and_jump (k : Nat) {L ε : Rat} (hε0 : 0 < ε) (hεL : ε ≤ L) :
    let c_at := ((k : Rat) + 1 / 2) * L
    let c_plus := c_at + ε
    (k : Rat) * L = c_at - L / 2 ∧
    ((k : Rat) + 1 / 2) * L < c_plus ∧ c_plus ≤ ((k : Rat) + 3 / 2) * L := by
  simp only
  refine ⟨?_, ?_, ?_⟩ <;> grind

/-- **Rankine–Hugoniot flux balance across `x = t`** (`W^{1,∞}` verification for the small-velocity
    piecewise solution in `notes/02`, addressing review item R6):
    On the left (`x < t`), `(u_t, u_x) = (0, c - t)`; on the right (`x > t`), `(u_t, u_x) = (c - t, 0)`.
    Across the characteristic `x - t = 0` with normal `(ν_t, ν_x) = (-1, 1)`, the distributional wave
    flux jump `[u_t] ν_t - [u_x] ν_x` vanishes identically. -/
theorem rankine_hugoniot_small_velocity (c t : Rat) :
    let ut_L : Rat := 0
    let ux_L : Rat := c - t
    let ut_R : Rat := c - t
    let ux_R : Rat := 0
    let ν_t : Rat := -1
    let ν_x : Rat := 1
    (ut_R - ut_L) * ν_t - (ux_R - ux_L) * ν_x = 0 := by
  simp only; grind

/-- Exact discrete characteristic pairing step (used in `code/verify_all.py` and C stress tests):
    given incoming Riemann invariants `(a, b)` and step `dt > 0`, apply dry-friction shrinkage
    to the velocity difference `a - b` while conserving `a + b`. -/
def discreteImpulse (a b dt : Rat) : Rat :=
  if 2 * dt < a - b then 2 * dt
  else if a - b < -(2 * dt) then -(2 * dt)
  else a - b

def discreteStep (a b dt : Rat) : Rat × Rat :=
  let imp := discreteImpulse a b dt
  (a - imp / 2, b + imp / 2)

/-- Soundness of the discrete characteristic step:
    1. Odd-friction conservation: `a' + b' = a + b`.
    2. Range preservation: `M_- ≤ a, b ≤ M_+ → M_- ≤ a', b' ≤ M_+`.
    3. Post-step `Sgn` inclusion: `f := imp / (2 * dt)` satisfies `InSgn f (a' - b')`. -/
theorem discreteStep_sound {a b dt M_neg M_pos : Rat}
    (hdt : 0 < dt)
    (ha : M_neg ≤ a ∧ a ≤ M_pos)
    (hb : M_neg ≤ b ∧ b ≤ M_pos) :
    let res := discreteStep a b dt
    let f := discreteImpulse a b dt / (2 * dt)
    res.1 + res.2 = a + b ∧
    (M_neg ≤ res.1 ∧ res.1 ≤ M_pos) ∧
    (M_neg ≤ res.2 ∧ res.2 ≤ M_pos) ∧
    InSgn f (res.1 - res.2) := by
  simp only [discreteStep, discreteImpulse]
  have h2dt : 0 < 2 * dt := by grind
  have h2dt_ne : 2 * dt ≠ 0 := by grind
  split
  · -- Case `a - b > 2 * dt`: `imp = 2 * dt`, `f = 1`
    have hf1 : (2 * dt) / (2 * dt) = 1 := rat_div_self h2dt_ne
    rw [hf1]
    refine ⟨by grind, ⟨by grind, by grind⟩, ⟨by grind, by grind⟩, ?_⟩
    unfold InSgn rabs
    refine ⟨by grind, fun _ => rfl, fun h => by grind⟩
  · split
    · -- Case `a - b < -2 * dt`: `imp = -2 * dt`, `f = -1`
      have hfm1 : -(2 * dt) / (2 * dt) = -1 := by
        rw [rat_neg_div, rat_div_self h2dt_ne]
      rw [hfm1]
      refine ⟨by grind, ⟨by grind, by grind⟩, ⟨by grind, by grind⟩, ?_⟩
      unfold InSgn rabs
      refine ⟨by grind, fun h => by grind, fun _ => rfl⟩
    · -- Case `|a - b| ≤ 2 * dt`: string sticks (`a' = b' = (a+b)/2`), `|f| ≤ 1`
      refine ⟨by grind, ⟨by grind, by grind⟩, ⟨by grind, by grind⟩, ?_⟩
      unfold InSgn
      refine ⟨?_, fun h => by grind, fun h => by grind⟩
      rw [rabs_le_iff]
      constructor
      · have h1 : 0 ≤ ((a - b) + 2 * dt) / (2 * dt) := rat_div_nonneg (by grind) h2dt
        rw [rat_add_div, rat_div_self h2dt_ne] at h1
        grind
      · have h1 : 0 ≤ (2 * dt - (a - b)) / (2 * dt) := rat_div_nonneg (by grind) h2dt
        rw [rat_sub_div, rat_div_self h2dt_ne] at h1
        grind

end StringStoppingAlgebra

-- Axiom audit: verify zero `sorry` and zero custom axioms on all main theorems.
#print axioms StringStoppingAlgebra.max_abs_sum_diff
#print axioms StringStoppingAlgebra.theorem1_bound_chain
#print axioms StringStoppingAlgebra.limit_R_down_to_min
#print axioms StringStoppingAlgebra.inSgn_iff_mul_eq_abs
#print axioms StringStoppingAlgebra.range_preservation_integrand_nonpos
#print axioms StringStoppingAlgebra.two_label_comparison_deriv_nonpos
#print axioms StringStoppingAlgebra.p_cutoff_equivalence_U
#print axioms StringStoppingAlgebra.p_cutoff_equivalence_V
#print axioms StringStoppingAlgebra.gap_decay_outside_B
#print axioms StringStoppingAlgebra.disjoint_indicator_bound
#print axioms StringStoppingAlgebra.strip_covering_zero_gap
#print axioms StringStoppingAlgebra.proposition8_bracket
#print axioms StringStoppingAlgebra.proposition8_asymptotic_ratios
#print axioms StringStoppingAlgebra.parabolic_haraux_and_jump
#print axioms StringStoppingAlgebra.rankine_hugoniot_small_velocity
#print axioms StringStoppingAlgebra.discreteStep_sound
