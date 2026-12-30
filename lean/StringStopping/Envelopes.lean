import StringStopping.Basic

/-!
# Physics Commons PC-90986: Characteristic Envelopes (Section 3, Lemma 4)

- `neg`: the solution `-A` (the string `-u`); it turns statements on `U` into statements on `V`;
- `Aup`, `Alo`: the extensions `A⁺`, `A⁻` of a ray to parameters `p < -y` before its start (`eq:ext`);
- the envelopes `U`, `V` over **all** labels `y ∈ 𝒮`, and the gap `W := U - V` (`eq:env`);
- **Lemma 4** on the closed half-plane `{s + p ≥ 0}`: range bounds, `V ≤ A ≤ U` on `𝒮`, equal values
  at `(s, -s)` and `(-s, s)`, `1`-Lipschitz continuity, `P`-periodicity, and monotonicity in `p` of
  `U - A`, `A - V` and `W`.
-/

open MeasureTheory Set Filter Topology

namespace StringStopping

theorem InSgn.neg {f z : ℝ} (h : InSgn f z) : InSgn (-f) (-z) := by
  obtain ⟨h1, h2, h3⟩ := h
  refine ⟨by rwa [abs_neg], fun hz => ?_, fun hz => ?_⟩
  · rw [h3 (by linarith)]; ring
  · rw [h2 (by linarith)]

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-! ## Section 1: Reflection `u ↦ -u` -/

/-- The characteristic form of `-u`. -/
def neg : CharacteristicSolution L hL where
  M_neg := -sol.M_pos
  M_pos := -sol.M_neg
  hM_le := neg_le_neg sol.hM_le
  f_tilde := fun t x => -sol.f_tilde t x
  A := fun s p => -sol.A s p
  S := sol.S
  hS_meas := sol.hS_meas
  hS_ae := sol.hS_ae
  hS_per := sol.hS_per
  hf_meas := sol.hf_meas.neg
  hf_bound := fun t x => by rw [abs_neg]; exact sol.hf_bound t x
  hf_odd := fun t x => by rw [sol.hf_odd]
  hf_per := fun t x k => by rw [sol.hf_per]
  hA_meas := sol.hA_meas.neg
  hA_per := fun s p k => by rw [sol.hA_per]
  hA_lip := fun s => by
    refine LipschitzOnWith.of_dist_le_mul fun p hp q hq => ?_
    rw [dist_neg_neg]
    exact (sol.hA_lip s).dist_le_mul p hp q hq
  hA_range := fun s hs p hp =>
    ⟨neg_le_neg (sol.hA_range s hs p hp).2, neg_le_neg (sol.hA_range s hs p hp).1⟩
  hA_deriv := fun s hs => by
    filter_upwards [sol.hA_deriv s hs] with p hp
    refine ⟨hp.1.neg, ?_⟩
    have h := hp.2.neg
    have e : -(sol.A s p - sol.A p s) = -sol.A s p - -sol.A p s := by ring
    rwa [e] at h

@[simp] lemma neg_A (s p : ℝ) : sol.neg.A s p = -sol.A s p := rfl
@[simp] lemma neg_S : sol.neg.S = sol.S := rfl

/-! ## Section 2: Extended Rays and Envelopes -/

/-- `A⁺(y, p)`: equal to `A(y, p)` if `y + p ≥ 0`, and `A(y, -y) - (y + p)` before the start. -/
noncomputable def Aup (y p : ℝ) : ℝ :=
  if 0 ≤ y + p then sol.A y p else sol.A y (-y) - (y + p)

/-- `A⁻(y, p)`: equal to `A(y, p)` if `y + p ≥ 0`, and `A(y, -y) + (y + p)` before the start. -/
noncomputable def Alo (y p : ℝ) : ℝ :=
  if 0 ≤ y + p then sol.A y p else sol.A y (-y) + (y + p)

/-- Upper envelope `U(s, p) = sup_{y ∈ 𝒮} (A⁺(y, p) - |y - s|)`. -/
noncomputable def U (s p : ℝ) : ℝ :=
  sSup { r : ℝ | ∃ y ∈ sol.S, r = sol.Aup y p - |y - s| }

/-- Lower envelope `V(s, p) = inf_{y ∈ 𝒮} (A⁻(y, p) + |y - s|)`. -/
noncomputable def V (s p : ℝ) : ℝ :=
  sInf { r : ℝ | ∃ y ∈ sol.S, r = sol.Alo y p + |y - s| }

/-- Envelope gap `W(s, p) := U(s, p) - V(s, p)`. -/
noncomputable def W (s p : ℝ) : ℝ := sol.U s p - sol.V s p

lemma neg_Aup (y p : ℝ) : sol.neg.Aup y p = -sol.Alo y p := by
  unfold Aup Alo; split_ifs
  · rfl
  · rw [neg_A]; ring

/-- `V` is `-U` for the reflected solution. -/
lemma V_eq_neg (s p : ℝ) : sol.V s p = -sol.neg.U s p := by
  unfold V U
  rw [Real.sInf_def]
  congr 2
  ext r
  simp only [Set.mem_neg, mem_ofPred_eq, neg_S, neg_Aup]
  constructor
  · rintro ⟨y, hy, h⟩; exact ⟨y, hy, by linarith⟩
  · rintro ⟨y, hy, h⟩; exact ⟨y, hy, by linarith⟩

lemma Aup_of_nonneg {y p : ℝ} (h : 0 ≤ y + p) : sol.Aup y p = sol.A y p := ite_eq_left h

lemma Aup_of_nonpos {y p : ℝ} (h : y + p ≤ 0) : sol.Aup y p = sol.A y (-y) - (y + p) := by
  rcases eq_or_lt_of_le h with h0 | h0
  · have : p = -y := by linarith
    subst this
    rw [sol.Aup_of_nonneg (by linarith)]; ring
  · exact ite_eq_right (not_le.mpr h0)

/-- `A⁺(y, ·)` is `1`-Lipschitz on all of `ℝ`. -/
lemma Aup_lip (y p1 p2 : ℝ) : |sol.Aup y p1 - sol.Aup y p2| ≤ |p1 - p2| := by
  wlog h : p1 ≤ p2 generalizing p1 p2
  · rw [abs_sub_comm, abs_sub_comm p1]; exact this p2 p1 (le_of_not_ge h)
  rcases le_total 0 (y + p1) with h1 | h1
  · rw [sol.Aup_of_nonneg h1, sol.Aup_of_nonneg (by linarith)]
    exact sol.hA_lip_dist y p1 p2 (by linarith) (by linarith)
  rcases le_total (y + p2) 0 with h2 | h2
  · rw [sol.Aup_of_nonpos h1, sol.Aup_of_nonpos h2]
    have : sol.A y (-y) - (y + p1) - (sol.A y (-y) - (y + p2)) = -(p1 - p2) := by ring
    rw [this, abs_neg]
  · rw [sol.Aup_of_nonpos h1, sol.Aup_of_nonneg h2]
    have hl := abs_le.mp (sol.hA_lip_dist y (-y) p2 le_rfl (by linarith))
    rw [abs_of_nonpos (by linarith : -y - p2 ≤ 0)] at hl
    rw [abs_of_nonpos (by linarith : p1 - p2 ≤ 0), abs_le]
    constructor <;> linarith [hl.1, hl.2]

lemma Aup_per (y p : ℝ) (k : ℤ) :
    sol.Aup (y + (k : ℝ) * sol.P) (p - (k : ℝ) * sol.P) = sol.Aup y p := by
  unfold Aup
  have e1 : y + (k : ℝ) * sol.P + (p - (k : ℝ) * sol.P) = y + p := by ring
  have e2 : -(y + (k : ℝ) * sol.P) = -y - (k : ℝ) * sol.P := by ring
  rw [e1, e2, sol.hA_per y p k, sol.hA_per y (-y) k]

/-- A label contributes at most `M_+ + |s + p|` everywhere. -/
lemma cand_le {y : ℝ} (hy : y ∈ sol.S) (s p : ℝ) :
    sol.Aup y p - |y - s| ≤ sol.M_pos + |s + p| := by
  have h0 := abs_nonneg (s + p)
  have h1 := neg_abs_le (s + p)
  rcases le_total 0 (y + p) with h | h
  · rw [sol.Aup_of_nonneg h]
    linarith [(sol.hA_range y hy p (by linarith)).2, abs_nonneg (y - s)]
  · rw [sol.Aup_of_nonpos h]
    linarith [(sol.hA_range y hy (-y) le_rfl).2, neg_abs_le (y - s)]

/-- On `{s + p ≥ 0}` a label contributes at most `M_+` (`eq:notyet`). -/
lemma cand_le_M_pos {y s p : ℝ} (hy : y ∈ sol.S) (hsp : 0 ≤ s + p) :
    sol.Aup y p - |y - s| ≤ sol.M_pos := by
  rcases le_total 0 (y + p) with h | h
  · rw [sol.Aup_of_nonneg h]
    linarith [(sol.hA_range y hy p (by linarith)).2, abs_nonneg (y - s)]
  · rw [sol.Aup_of_nonpos h]
    linarith [(sol.hA_range y hy (-y) le_rfl).2, neg_abs_le (y - s)]

lemma U_set_nonempty (s p : ℝ) :
    { r : ℝ | ∃ y ∈ sol.S, r = sol.Aup y p - |y - s| }.Nonempty := by
  rcases sol.exists_mem_S_in_Ioo (a := 0) (b := 1) one_pos with ⟨y, hyS, _⟩
  exact ⟨_, y, hyS, rfl⟩

lemma U_set_bddAbove (s p : ℝ) :
    BddAbove { r : ℝ | ∃ y ∈ sol.S, r = sol.Aup y p - |y - s| } :=
  ⟨sol.M_pos + |s + p|, by rintro r ⟨y, hyS, rfl⟩; exact sol.cand_le hyS s p⟩

lemma cand_le_U {y : ℝ} (hy : y ∈ sol.S) (s p : ℝ) : sol.Aup y p - |y - s| ≤ sol.U s p :=
  le_csSup (sol.U_set_bddAbove s p) ⟨y, hy, rfl⟩

/-! ## Section 3: Lemma 4 -/

lemma U_le_M_pos {s p : ℝ} (hsp : 0 ≤ s + p) : sol.U s p ≤ sol.M_pos := by
  apply csSup_le (sol.U_set_nonempty s p)
  rintro r ⟨y, hyS, rfl⟩
  exact sol.cand_le_M_pos hyS hsp

lemma A_le_U {s p : ℝ} (hs : s ∈ sol.S) (hsp : 0 ≤ s + p) : sol.A s p ≤ sol.U s p := by
  have h := sol.cand_le_U hs s p
  rwa [sub_self, abs_zero, sub_zero, sol.Aup_of_nonneg hsp] at h

/-- `V(s, p) ≤ A(s, p) ≤ U(s, p)` for `s ∈ 𝒮` and `s + p ≥ 0`. -/
lemma V_le_A_le_U {s p : ℝ} (hs : s ∈ sol.S) (hsp : 0 ≤ s + p) :
    sol.V s p ≤ sol.A s p ∧ sol.A s p ≤ sol.U s p := by
  refine ⟨?_, sol.A_le_U hs hsp⟩
  have h := sol.neg.A_le_U (s := s) (p := p) hs hsp
  rw [neg_A] at h
  rw [V_eq_neg]; linarith

/-- `U` is `1`-Lipschitz in its first variable `s`. -/
lemma U_lip_fst (p s1 s2 : ℝ) : |sol.U s1 p - sol.U s2 p| ≤ |s1 - s2| := by
  have hone : ∀ a b : ℝ, sol.U a p - sol.U b p ≤ |a - b| := fun a b => by
    have hle : sol.U a p ≤ sol.U b p + |a - b| := by
      apply csSup_le (sol.U_set_nonempty a p)
      rintro r ⟨y, hyS, rfl⟩
      have hb := sol.cand_le_U hyS b p
      have htri : |y - b| ≤ |y - a| + |a - b| := by
        simpa [sub_add_sub_cancel] using abs_add_le (y - a) (a - b)
      linarith
    linarith
  rw [abs_le]
  exact ⟨by have := hone s2 s1; rw [abs_sub_comm] at this; linarith, hone s1 s2⟩

lemma V_lip_fst (p s1 s2 : ℝ) : |sol.V s1 p - sol.V s2 p| ≤ |s1 - s2| := by
  have h := sol.neg.U_lip_fst p s1 s2
  rw [V_eq_neg, V_eq_neg, abs_sub_comm]
  have e : -sol.neg.U s2 p - -sol.neg.U s1 p = sol.neg.U s1 p - sol.neg.U s2 p := by ring
  rwa [e]

/-- `U` is `1`-Lipschitz in its second variable `p`. -/
lemma U_lip_snd (s p1 p2 : ℝ) : |sol.U s p1 - sol.U s p2| ≤ |p1 - p2| := by
  have hone : ∀ a b : ℝ, sol.U s a - sol.U s b ≤ |a - b| := fun a b => by
    have hle : sol.U s a ≤ sol.U s b + |a - b| := by
      apply csSup_le (sol.U_set_nonempty s a)
      rintro r ⟨y, hyS, rfl⟩
      linarith [sol.cand_le_U hyS s b, (abs_le.mp (sol.Aup_lip y a b)).2]
    linarith
  rw [abs_le]
  exact ⟨by have := hone p2 p1; rw [abs_sub_comm] at this; linarith, hone p1 p2⟩

lemma V_lip_snd (s p1 p2 : ℝ) : |sol.V s p1 - sol.V s p2| ≤ |p1 - p2| := by
  have h := sol.neg.U_lip_snd s p1 p2
  rw [V_eq_neg, V_eq_neg, abs_sub_comm]
  have e : -sol.neg.U s p2 - -sol.neg.U s p1 = sol.neg.U s p1 - sol.neg.U s p2 := by ring
  rwa [e]

/-- `P`-periodicity of `U` and `V`. -/
lemma U_per (s p : ℝ) (k : ℤ) :
    sol.U (s + (k : ℝ) * sol.P) (p - (k : ℝ) * sol.P) = sol.U s p := by
  unfold U
  congr 1
  ext r
  constructor
  · rintro ⟨y, hyS, rfl⟩
    refine ⟨y - (k : ℝ) * sol.P, ?_, ?_⟩
    · have := sol.hS_per y (-k) hyS; simpa [Int.cast_neg, sub_eq_add_neg] using this
    · have h1 := sol.Aup_per (y - (k : ℝ) * sol.P) p k
      rw [sub_add_cancel] at h1
      rw [h1]
      congr 2; ring
  · rintro ⟨y, hyS, rfl⟩
    refine ⟨y + (k : ℝ) * sol.P, sol.hS_per y k hyS, ?_⟩
    rw [sol.Aup_per y p k]
    congr 2; ring

lemma V_per (s p : ℝ) (k : ℤ) :
    sol.V (s + (k : ℝ) * sol.P) (p - (k : ℝ) * sol.P) = sol.V s p := by
  rw [V_eq_neg, V_eq_neg]; exact congrArg _ (sol.neg.U_per s p k)

/-- On the initial line, `U(s, -s) = sup_{y ∈ 𝒮} A(y, -y)` for every `s`. -/
lemma U_initial (s : ℝ) : sol.U s (-s) = sSup { r : ℝ | ∃ y ∈ sol.S, r = sol.A y (-y) } := by
  have hbdd : BddAbove { r : ℝ | ∃ y ∈ sol.S, r = sol.A y (-y) } :=
    ⟨sol.M_pos, by rintro r ⟨y, hyS, rfl⟩; exact (sol.hA_range y hyS (-y) le_rfl).2⟩
  apply le_antisymm
  · apply csSup_le (sol.U_set_nonempty s (-s))
    rintro r ⟨y, hyS, rfl⟩
    refine le_trans ?_ (le_csSup hbdd ⟨y, hyS, rfl⟩)
    rcases le_total 0 (y + -s) with h | h
    · rw [sol.Aup_of_nonneg h, abs_of_nonneg (by linarith)]
      have hl := (abs_le.mp (sol.hA_lip_dist y (-s) (-y) (by linarith) le_rfl)).2
      rw [abs_of_nonneg (by linarith : 0 ≤ -s - -y)] at hl
      linarith
    · rw [sol.Aup_of_nonpos h, abs_of_nonpos (by linarith)]
      linarith
  · obtain ⟨y0, hy0, _⟩ := sol.exists_mem_S_in_Ioo (a := 0) (b := 1) one_pos
    have hne : { r : ℝ | ∃ y ∈ sol.S, r = sol.A y (-y) }.Nonempty := ⟨sol.A y0 (-y0), y0, hy0, rfl⟩
    apply csSup_le hne
    rintro r ⟨y, hyS, rfl⟩
    -- a translate `y' = y - kP ≤ s` of `y` has the same initial value
    let k : ℤ := ⌈(y - s) / sol.P⌉
    have hk : (y - s) ≤ (k : ℝ) * sol.P :=
      (div_le_iff₀ sol.hP_pos).mp (Int.le_ceil ((y - s) / sol.P))
    have hy'S : y - (k : ℝ) * sol.P ∈ sol.S := by
      have := sol.hS_per y (-k) hyS; simpa [Int.cast_neg, sub_eq_add_neg] using this
    have hval : sol.A (y - (k : ℝ) * sol.P) (-(y - (k : ℝ) * sol.P)) = sol.A y (-y) := by
      have h1 := sol.hA_per (y - (k : ℝ) * sol.P) (-(y - (k : ℝ) * sol.P)) k
      have e1 : y - (k : ℝ) * sol.P + (k : ℝ) * (2 * L) = y := by unfold P; ring
      have e2 : -(y - (k : ℝ) * sol.P) - (k : ℝ) * (2 * L) = -y := by unfold P; ring
      rw [e1, e2] at h1
      exact h1.symm
    have h := sol.cand_le_U hy'S s (-s)
    rw [sol.Aup_of_nonpos (by linarith), abs_of_nonpos (by linarith), hval] at h
    linarith

/-- `0 ≤ W ≤ Δ` and `M_- ≤ V ≤ U ≤ M_+` on `{s + p ≥ 0}`. -/
lemma envelope_bounds {s p : ℝ} (hsp : 0 ≤ s + p) :
    sol.M_neg ≤ sol.V s p ∧ sol.V s p ≤ sol.U s p ∧ sol.U s p ≤ sol.M_pos := by
  have hV_lo : sol.M_neg ≤ sol.V s p := by
    have h := sol.neg.U_le_M_pos (s := s) (p := p) hsp
    rw [V_eq_neg]; change _ ≤ -sol.M_neg at h; linarith
  refine ⟨hV_lo, ?_, sol.U_le_M_pos hsp⟩
  refine le_of_forall_pos_le_add fun ε hε => ?_
  rcases sol.exists_mem_S_in_Ioo (a := s) (b := s + ε / 2) (by linarith) with ⟨y, hyS, hyI⟩
  have hb := sol.V_le_A_le_U (s := y) (p := p) hyS (by linarith [hyI.1])
  have hd : |y - s| ≤ ε / 2 := by rw [abs_le]; constructor <;> linarith [hyI.1, hyI.2]
  linarith [(abs_le.mp (sol.U_lip_fst p y s)).2, (abs_le.mp (sol.V_lip_fst p y s)).1, hb.1, hb.2]

/-- Comparison of a ray with an extended ray: the excess `(A⁺(y, p) - A(a, p) - |y - a|)_+` does not
    increase in `p ≥ -a`, also not when the ray `y` starts. -/
lemma extended_comparison {a y p1 p2 : ℝ} (ha : a ∈ sol.S) (hy : y ∈ sol.S)
    (h1 : -a ≤ p1) (h12 : p1 ≤ p2) :
    max (sol.Aup y p2 - sol.A a p2 - |y - a|) 0 ≤ max (sol.Aup y p1 - sol.A a p1 - |y - a|) 0 := by
  -- before the start of `y`
  have hbefore : ∀ q1 q2 : ℝ, -a ≤ q1 → q1 ≤ q2 → y + q2 ≤ 0 →
      max (sol.Aup y q2 - sol.A a q2 - |y - a|) 0 ≤ max (sol.Aup y q1 - sol.A a q1 - |y - a|) 0 := by
    intro q1 q2 hq1 hq12 hq2
    apply max_le_max _ le_rfl
    rw [sol.Aup_of_nonpos hq2, sol.Aup_of_nonpos (by linarith)]
    have hl := (abs_le.mp (sol.hA_lip_dist a q1 q2 hq1 (by linarith))).2
    rw [abs_of_nonpos (by linarith : q1 - q2 ≤ 0)] at hl
    linarith
  -- after the start of `y`: Lemma 3
  have hafter : ∀ q1 q2 : ℝ, -a ≤ q1 → q1 ≤ q2 → 0 ≤ y + q1 →
      max (sol.Aup y q2 - sol.A a q2 - |y - a|) 0 ≤ max (sol.Aup y q1 - sol.A a q1 - |y - a|) 0 := by
    intro q1 q2 hq1 hq12 hq
    rw [sol.Aup_of_nonneg hq, sol.Aup_of_nonneg (by linarith)]
    have hd : max (-a) (-y) ≤ q1 := max_le hq1 (by linarith)
    exact sol.two_label_comparison ha hy hd (hd.trans hq12) hq12
  rcases le_total 0 (y + p1) with h | h
  · exact hafter p1 p2 h1 h12 h
  rcases le_total (y + p2) 0 with h' | h'
  · exact hbefore p1 p2 h1 h12 h'
  · exact (hafter (-y) p2 (by linarith) (by linarith) (by linarith)).trans
      (hbefore p1 (-y) h1 (by linarith) (by linarith))

/-- `p ↦ U(s, p) - A(s, p)` is antitone on `[-s, ∞)` for `s ∈ 𝒮`. -/
lemma U_sub_A_antitone {s : ℝ} (hs : s ∈ sol.S) :
    AntitoneOn (fun p => sol.U s p - sol.A s p) (Ici (-s)) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ici] at hp1 hp2
  have hle : sol.U s p2 ≤ sol.A s p2 + (sol.U s p1 - sol.A s p1) := by
    apply csSup_le (sol.U_set_nonempty s p2)
    rintro r ⟨y, hyS, rfl⟩
    have h := sol.extended_comparison hs hyS hp1 hp12
    have h1 : max (sol.Aup y p1 - sol.A s p1 - |y - s|) 0 ≤ sol.U s p1 - sol.A s p1 :=
      max_le (by linarith [sol.cand_le_U hyS s p1]) (by linarith [sol.A_le_U hs (by linarith : 0 ≤ s + p1)])
    linarith [le_max_left (sol.Aup y p2 - sol.A s p2 - |y - s|) 0]
  show sol.U s p2 - sol.A s p2 ≤ sol.U s p1 - sol.A s p1
  linarith

/-- `p ↦ A(s, p) - V(s, p)` is antitone on `[-s, ∞)` for `s ∈ 𝒮`. -/
lemma A_sub_V_antitone {s : ℝ} (hs : s ∈ sol.S) :
    AntitoneOn (fun p => sol.A s p - sol.V s p) (Ici (-s)) := by
  intro p1 hp1 p2 hp2 hp12
  have h : sol.neg.U s p2 - sol.neg.A s p2 ≤ sol.neg.U s p1 - sol.neg.A s p1 :=
    sol.neg.U_sub_A_antitone (s := s) hs hp1 hp2 hp12
  rw [neg_A, neg_A] at h
  show sol.A s p2 - sol.V s p2 ≤ sol.A s p1 - sol.V s p1
  rw [V_eq_neg, V_eq_neg]; linarith

/-- `p ↦ W(s, p)` is antitone on `[-s, ∞)` for ALL `s ∈ ℝ`. -/
lemma W_antitone_snd {s : ℝ} : AntitoneOn (sol.W s) (Ici (-s)) := by
  intro p1 hp1 p2 hp2 hp12
  simp only [mem_Ici] at hp1 hp2
  refine le_of_forall_pos_le_add fun ε hε => ?_
  rcases sol.exists_mem_S_in_Ioo (a := s) (b := s + ε / 4) (by linarith) with ⟨s', hs'S, hs'I⟩
  have hdist : |s' - s| ≤ ε / 4 := by rw [abs_le]; constructor <;> linarith [hs'I.1, hs'I.2]
  have hs'p1 : -s' ≤ p1 := by linarith [hs'I.1]
  have hs'p2 : -s' ≤ p2 := by linarith
  have hUA := sol.U_sub_A_antitone hs'S hs'p1 hs'p2 hp12
  have hAV := sol.A_sub_V_antitone hs'S hs'p1 hs'p2 hp12
  have hWs' : sol.W s' p2 ≤ sol.W s' p1 := by unfold W; linarith
  have hU1 := abs_le.mp (sol.U_lip_fst p1 s' s)
  have hV1 := abs_le.mp (sol.V_lip_fst p1 s' s)
  have hU2 := abs_le.mp (sol.U_lip_fst p2 s' s)
  have hV2 := abs_le.mp (sol.V_lip_fst p2 s' s)
  unfold W at hWs' ⊢
  linarith

end CharacteristicSolution

end StringStopping
