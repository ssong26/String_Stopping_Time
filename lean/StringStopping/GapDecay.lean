import StringStopping.SpeedsAndSymmetry
import Mathlib.MeasureTheory.Function.ContinuousMapDense
import Mathlib.Analysis.Calculus.FDeriv.Measurable
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar

/-!
# Physics Commons PC-90986: `L¹`-Translation & Lemma 7 (Gap Decay Outside `B`)

This module proves over `ℝ`:
- `L1_translation_tendsto_zero`: strong continuity of translations in `L¹(ℝ)`;
- 2D Lipschitzness of `U`, `V`, `W` on open rectangles in `{s + p > R}`;
- **Lemma 7** (`gap_decay_outside_B`): for any shift `m` with `2m = km * P`,
  `fderiv (uncurry W) (s, p) (1, 0) + fderiv (uncurry W) (s, p) (0, 1) ≤ -2`
  for a.e. `(s, p) ∈ Q_m \ B_m`.
-/

open MeasureTheory Set Filter Topology

namespace StringStopping

/-! ## Section 1: Strong Continuity of Translations in `L¹(ℝ)` -/

/-- Strong continuity of translations in `L¹(ℝ)`: for any `f ∈ L¹(ℝ)`,
    `∫ t, |f (t + h) - f t| → 0` as `h → 0`. -/
theorem L1_translation_tendsto_zero {f : ℝ → ℝ} (hf : Integrable f volume) :
    Tendsto (fun h : ℝ => ∫ t : ℝ, |f (t + h) - f t| ∂volume) (𝓝 0) (𝓝 0) := by
  rw [Metric.tendsto_nhds]
  intro ε hε
  have hε3 : 0 < ε / 3 := by linarith
  rcases hf.exists_hasCompactSupport_integral_sub_le hε3 with
    ⟨g, hg_supp, hg_err, hg_cont, hg_int⟩
  obtain ⟨M, hM_sub⟩ : ∃ M : ℝ, 1 ≤ M ∧ tsupport g ⊆ Icc (-M) M := by
    obtain ⟨R, hR⟩ := hg_supp.isBounded.subset_closedBall (0 : ℝ)
    refine ⟨max R 1, le_max_right _ _, fun x hx => ?_⟩
    have hx' := hR hx
    simp only [Metric.mem_closedBall, dist_zero_right, Real.norm_eq_abs] at hx'
    rw [mem_Icc]
    have h1 := abs_le.mp hx'
    have hRle : R ≤ max R 1 := le_max_left _ _
    constructor <;> linarith
  have hg_uc : UniformContinuous g := hg_supp.uniformContinuous_of_continuous hg_cont
  let Klen : ℝ := 2 * (M + 1)
  have hKlen_pos : 0 < Klen := by linarith [hM_sub.1]
  have hη_pos : 0 < ε / (3 * Klen) := by positivity
  rw [Metric.uniformContinuous_iff] at hg_uc
  rcases hg_uc (ε / (3 * Klen)) hη_pos with ⟨δ, hδ_pos, hδ_uc⟩
  filter_upwards [Metric.ball_mem_nhds (0 : ℝ) (lt_min hδ_pos one_pos)] with h hh
  simp only [Metric.mem_ball, dist_zero_right, Real.norm_eq_abs, lt_min_iff] at hh
  rcases hh with ⟨hh_δ, hh_1⟩
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (integral_nonneg fun _ => abs_nonneg _)]
  have hfg_shift : Integrable (fun t => |f (t + h) - g (t + h)|) volume := by
    have h1 : Integrable (fun t => |f t - g t|) volume := (hf.sub hg_int).norm
    exact h1.comp_add_right h
  have hgg_shift : Integrable (fun t => |g (t + h) - g t|) volume :=
    ((hg_int.comp_add_right h).sub hg_int).norm
  have hgf : Integrable (fun t => |g t - f t|) volume := (hg_int.sub hf).norm
  have hff_shift : Integrable (fun t => |f (t + h) - f t|) volume :=
    ((hf.comp_add_right h).sub hf).norm
  have htri : ∫ t, |f (t + h) - f t| ≤
      (∫ t, |f (t + h) - g (t + h)|) + (∫ t, |g (t + h) - g t|) + (∫ t, |g t - f t|) := by
    have hpt : ∀ t, |f (t + h) - f t| ≤
        |f (t + h) - g (t + h)| + |g (t + h) - g t| + |g t - f t| := fun t => by
      have h1 : f (t + h) - f t = (f (t + h) - g (t + h)) + ((g (t + h) - g t) + (g t - f t)) := by ring
      rw [h1]
      calc |(f (t + h) - g (t + h)) + ((g (t + h) - g t) + (g t - f t))|
          ≤ |f (t + h) - g (t + h)| + |(g (t + h) - g t) + (g t - f t)| := abs_add_le _ _
        _ ≤ |f (t + h) - g (t + h)| + (|g (t + h) - g t| + |g t - f t|) := by gcongr; exact abs_add_le _ _
        _ = _ := by ring
    calc ∫ t, |f (t + h) - f t|
        ≤ ∫ t, (|f (t + h) - g (t + h)| + |g (t + h) - g t| + |g t - f t|) :=
          integral_mono hff_shift ((hfg_shift.add hgg_shift).add hgf) hpt
      _ = (∫ t, (|f (t + h) - g (t + h)| + |g (t + h) - g t|)) + ∫ t, |g t - f t| :=
          integral_add (hfg_shift.add hgg_shift) hgf
      _ = (∫ t, |f (t + h) - g (t + h)|) + (∫ t, |g (t + h) - g t|) + ∫ t, |g t - f t| := by
          rw [integral_add hfg_shift hgg_shift]
  have hterm1 : ∫ t, |f (t + h) - g (t + h)| ≤ ε / 3 := by
    rw [integral_add_right_eq_self (fun t => |f t - g t|) h]
    simpa [Real.norm_eq_abs] using hg_err
  have hterm3 : ∫ t, |g t - f t| ≤ ε / 3 := by
    have heq : (fun t => |g t - f t|) = fun t => |f t - g t| := funext fun t => abs_sub_comm _ _
    rw [heq]
    simpa [Real.norm_eq_abs] using hg_err
  have hterm2 : ∫ t, |g (t + h) - g t| < ε / 3 := by
    let K : Set ℝ := Icc (-(M + 1)) (M + 1)
    have hsupp_diff : ∀ t, t ∉ K → |g (t + h) - g t| = 0 := by
      intro t ht
      have hgt0 : g t = 0 := by
        by_contra hne
        have hmem : t ∈ tsupport g := subset_tsupport g hne
        have hI := hM_sub.2 hmem
        exact ht ⟨by linarith [hI.1], by linarith [hI.2]⟩
      have hgth0 : g (t + h) = 0 := by
        by_contra hne
        have hmem : t + h ∈ tsupport g := subset_tsupport g hne
        have hI := hM_sub.2 hmem
        have hh' := abs_le.mp hh_1.le
        exact ht ⟨by linarith [hI.1], by linarith [hI.2]⟩
      rw [hgt0, hgth0, sub_self, abs_zero]
    have heq_K : ∫ t, |g (t + h) - g t| = ∫ t in K, |g (t + h) - g t| :=
      (setIntegral_eq_integral_of_forall_compl_eq_zero hsupp_diff).symm
    rw [heq_K]
    have hstrict : ∃ c < ε / (3 * Klen), ∀ t ∈ K, |g (t + h) - g t| ≤ c := by
      have hcont_diff : Continuous (fun t => |g (t + h) - g t|) :=
        ((hg_cont.comp (continuous_id.add continuous_const)).sub hg_cont).abs
      have hKne : K.Nonempty := ⟨0, ⟨by linarith [hM_sub.1], by linarith [hM_sub.1]⟩⟩
      obtain ⟨t0, ht0K, ht0_max⟩ := isCompact_Icc.exists_isMaxOn hKne hcont_diff.continuousOn
      refine ⟨|g (t0 + h) - g t0|, ?_, fun t ht => ht0_max ht⟩
      have hd : dist (t0 + h) t0 < δ := by simpa [Real.dist_eq] using hh_δ
      simpa [Real.dist_eq] using hδ_uc hd
    rcases hstrict with ⟨c, hc_lt, hc_bound⟩
    have hle_c : ∫ t in K, |g (t + h) - g t| ≤ ∫ _ in K, c :=
      setIntegral_mono_on hgg_shift.integrableOn (integrableOn_const (hs := measure_Icc_lt_top.ne))
        measurableSet_Icc hc_bound
    rw [integral_const, smul_eq_mul, Measure.real_def, Measure.restrict_apply_univ,
      Real.volume_Icc, ENNReal.toReal_ofReal (by linarith [hM_sub.1])] at hle_c
    have hlen : M + 1 - -(M + 1) = Klen := by ring
    rw [hlen] at hle_c
    have hmul_lt : Klen * c < Klen * (ε / (3 * Klen)) := mul_lt_mul_of_pos_left hc_lt hKlen_pos
    have hcancel : Klen * (ε / (3 * Klen)) = ε / 3 := by field_simp
    linarith
  linarith

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-! ## Section 2: 2D Lipschitzness & Partial Derivatives from Fréchet Derivatives -/

lemma U_lipschitzOn_rect {R a b c d : ℝ}
    (hR : min sol.Δ sol.P < R) (hdom : R < a + c) :
    LipschitzOnWith 2 (Function.uncurry sol.U) (Ioo a b ×ˢ Ioo c d) := by
  refine LipschitzOnWith.of_dist_le_mul fun z1 hz1 z2 hz2 => ?_
  simp only [NNReal.coe_ofNat, Function.uncurry, Real.dist_eq]
  have h1 := sol.U_lip_snd (s := z1.1) (p1 := z1.2) (p2 := z2.2) hR
    (by linarith [hz1.1.1, hz1.2.1]) (by linarith [hz1.1.1, hz2.2.1])
  have h2 := sol.U_lip_fst z2.2 z1.1 z2.1
  have hd1 : |z1.1 - z2.1| ≤ dist z1 z2 := by
    rw [Prod.dist_eq, ← Real.dist_eq]; exact le_max_left _ _
  have hd2 : |z1.2 - z2.2| ≤ dist z1 z2 := by
    rw [Prod.dist_eq, ← Real.dist_eq]; exact le_max_right _ _
  have htri : |sol.U z1.1 z1.2 - sol.U z2.1 z2.2| ≤
      |sol.U z1.1 z1.2 - sol.U z1.1 z2.2| + |sol.U z1.1 z2.2 - sol.U z2.1 z2.2| := by
    simpa [sub_add_sub_cancel] using abs_add_le (sol.U z1.1 z1.2 - sol.U z1.1 z2.2)
      (sol.U z1.1 z2.2 - sol.U z2.1 z2.2)
  linarith

lemma V_lipschitzOn_rect {R a b c d : ℝ}
    (hR : min sol.Δ sol.P < R) (hdom : R < a + c) :
    LipschitzOnWith 2 (Function.uncurry sol.V) (Ioo a b ×ˢ Ioo c d) := by
  refine LipschitzOnWith.of_dist_le_mul fun z1 hz1 z2 hz2 => ?_
  simp only [NNReal.coe_ofNat, Function.uncurry, Real.dist_eq]
  have h1 := sol.V_lip_snd (s := z1.1) (p1 := z1.2) (p2 := z2.2) hR
    (by linarith [hz1.1.1, hz1.2.1]) (by linarith [hz1.1.1, hz2.2.1])
  have h2 := sol.V_lip_fst z2.2 z1.1 z2.1
  have hd1 : |z1.1 - z2.1| ≤ dist z1 z2 := by
    rw [Prod.dist_eq, ← Real.dist_eq]; exact le_max_left _ _
  have hd2 : |z1.2 - z2.2| ≤ dist z1 z2 := by
    rw [Prod.dist_eq, ← Real.dist_eq]; exact le_max_right _ _
  have htri : |sol.V z1.1 z1.2 - sol.V z2.1 z2.2| ≤
      |sol.V z1.1 z1.2 - sol.V z1.1 z2.2| + |sol.V z1.1 z2.2 - sol.V z2.1 z2.2| := by
    simpa [sub_add_sub_cancel] using abs_add_le (sol.V z1.1 z1.2 - sol.V z1.1 z2.2)
      (sol.V z1.1 z2.2 - sol.V z2.1 z2.2)
  linarith

lemma W_lipschitzOn_rect {R a b c d : ℝ}
    (hR : min sol.Δ sol.P < R) (hdom : R < a + c) :
    LipschitzOnWith 4 (Function.uncurry sol.W) (Ioo a b ×ˢ Ioo c d) := by
  refine LipschitzOnWith.of_dist_le_mul fun z1 hz1 z2 hz2 => ?_
  have hU := (sol.U_lipschitzOn_rect hR hdom (b := b) (d := d)).dist_le_mul z1 hz1 z2 hz2
  have hV := (sol.V_lipschitzOn_rect hR hdom (b := b) (d := d)).dist_le_mul z1 hz1 z2 hz2
  simp only [NNReal.coe_ofNat, Function.uncurry, Real.dist_eq, W] at hU hV ⊢
  have htri : |sol.U z1.1 z1.2 - sol.V z1.1 z1.2 - (sol.U z2.1 z2.2 - sol.V z2.1 z2.2)| ≤
      |sol.U z1.1 z1.2 - sol.U z2.1 z2.2| + |sol.V z1.1 z1.2 - sol.V z2.1 z2.2| := by
    have : sol.U z1.1 z1.2 - sol.V z1.1 z1.2 - (sol.U z2.1 z2.2 - sol.V z2.1 z2.2) =
        (sol.U z1.1 z1.2 - sol.U z2.1 z2.2) + -(sol.V z1.1 z1.2 - sol.V z2.1 z2.2) := by ring
    rw [this]
    exact (abs_add_le _ _).trans (by rw [abs_neg])
  linarith

/-- Extracting 1D partial derivatives from a 2D Fréchet derivative. -/
lemma hasDerivAt_snd_of_hasFDerivAt {F : ℝ → ℝ → ℝ} {Llin : ℝ × ℝ →L[ℝ] ℝ} {s p : ℝ}
    (h : HasFDerivAt (Function.uncurry F) Llin (s, p)) :
    HasDerivAt (F s) (Llin (0, 1)) p := by
  have hc : HasDerivAt (fun q : ℝ => (s, q)) (0, 1) p :=
    (hasDerivAt_const p s).prodMk (hasDerivAt_id p)
  exact h.comp_hasDerivAt p hc

lemma hasDerivAt_fst_of_hasFDerivAt {F : ℝ → ℝ → ℝ} {Llin : ℝ × ℝ →L[ℝ] ℝ} {s p : ℝ}
    (h : HasFDerivAt (Function.uncurry F) Llin (s, p)) :
    HasDerivAt (fun r => F r p) (Llin (1, 0)) s := by
  have hc : HasDerivAt (fun r : ℝ => (r, p)) (1, 0) s :=
    (hasDerivAt_id s).prodMk (hasDerivAt_const s p)
  exact h.comp_hasDerivAt s hc

/-- For any open set `Ω` on which `F(s, p) = F(p, s)`, if `F` is Fréchet differentiable at `(s, p) ∈ Ω`,
    then `fderiv (uncurry F) (s, p) (1, 0) = fderiv (uncurry F) (p, s) (0, 1)` (when also differentiable at `(p, s)`). -/
lemma fderiv_fst_eq_swap_snd {F : ℝ → ℝ → ℝ} {s p : ℝ} {Ω : Set (ℝ × ℝ)}
    (hopen : IsOpen Ω) (hz : (s, p) ∈ Ω)
    (hsym : ∀ z ∈ Ω, F z.1 z.2 = F z.2 z.1)
    (h1 : DifferentiableAt ℝ (Function.uncurry F) (s, p))
    (h2 : DifferentiableAt ℝ (Function.uncurry F) (p, s)) :
    fderiv ℝ (Function.uncurry F) (s, p) (1, 0) = fderiv ℝ (Function.uncurry F) (p, s) (0, 1) := by
  have hd1 : HasDerivAt (fun r => F r p) (fderiv ℝ (Function.uncurry F) (s, p) (1, 0)) s :=
    hasDerivAt_fst_of_hasFDerivAt h1.hasFDerivAt
  have hd2 : HasDerivAt (fun r => F p r) (fderiv ℝ (Function.uncurry F) (p, s) (0, 1)) s :=
    hasDerivAt_snd_of_hasFDerivAt h2.hasFDerivAt
  have heq : (fun r => F r p) =ᶠ[𝓝 s] (fun r => F p r) := by
    have hcont : Continuous (fun r : ℝ => (r, p)) := continuous_id.prodMk continuous_const
    filter_upwards [hcont.continuousAt.preimage_mem_nhds (hopen.mem_nhds hz)] with r hr
    exact hsym (r, p) hr
  exact hd1.unique (hd2.congr_of_eventuallyEq heq)

/-! ## Section 3: Lemma 7 (Gap Decay Outside `B`) over `ℝ` -/

/-- If `f` is continuous on an open set `Q`, then `Q.indicator f` is measurable. -/
lemma measurable_indicator_of_continuousOn_open {X Y : Type*}
    [TopologicalSpace X] [MeasurableSpace X] [OpensMeasurableSpace X]
    [TopologicalSpace Y] [MeasurableSpace Y] [BorelSpace Y] [Zero Y]
    {Q : Set X} {f : X → Y} (hQ : IsOpen Q) (hf : ContinuousOn f Q) :
    Measurable (Q.indicator f) := by
  classical
  refine measurable_of_isOpen fun U hU => ?_
  have heq : Q.indicator f ⁻¹' U = (Q ∩ f ⁻¹' U) ∪ if (0 : Y) ∈ U then Qᶜ else ∅ := by
    ext x
    by_cases hx : x ∈ Q
    · simp [Set.indicator_of_mem hx, hx]
    · by_cases h0 : (0 : Y) ∈ U <;> simp [Set.indicator_of_notMem hx, hx, h0]
  rw [heq]
  have h1 : IsOpen (Q ∩ f ⁻¹' U) := hf.isOpen_inter_preimage hQ hU
  have h2 : MeasurableSet (if (0 : Y) ∈ U then Qᶜ else ∅) := by
    split_ifs <;> [exact hQ.measurableSet.compl; exact MeasurableSet.empty]
  exact h1.measurableSet.union h2

/-- **Lemma 7 (Gap decay outside `B`)**:
    Let `R > min(Δ, P)`, `t0 = (R + P)/2`, `T > t0`, `m` with `2m = km * P`,
    and `Q = (t0 + m, T + m) × (t0 - m, T - m)`. Suppose `W(T + m, T - m) > 0`.
    Let `SV = {s ∈ (t0+m, T+m) ∩ 𝒮 | A(s, T-m) = V(s, T-m)}` and
    `SU = {s ∈ (t0+m, T+m) ∩ 𝒮 | A(s, T-m) = U(s, T-m)}`, and
    `B = {(s, p) | (s ∈ SV ∧ p + 2m ∈ SU) ∨ (s ∈ SU ∧ p + 2m ∈ SV)}`.
    Then for a.e. `z ∈ Q`:
    `W` is Fréchet differentiable at `z`, and `z ∉ B → fderiv W z (1, 0) + fderiv W z (0, 1) ≤ -2`. -/
theorem gap_decay_outside_B {R T m : ℝ} {km : ℤ}
    (hR : min sol.Δ sol.P < R)
    (hm : 2 * m = (km : ℝ) * sol.P)
    (hT : (R + sol.P) / 2 < T)
    (hW_pos : 0 < sol.W (T + m) (T - m)) :
    let t0 := (R + sol.P) / 2
    let Q := Ioo (t0 + m) (T + m) ×ˢ Ioo (t0 - m) (T - m)
    let SV := { s ∈ Ioo (t0 + m) (T + m) ∩ sol.S | sol.A s (T - m) = sol.V s (T - m) }
    let SU := { s ∈ Ioo (t0 + m) (T + m) ∩ sol.S | sol.A s (T - m) = sol.U s (T - m) }
    let B := { z : ℝ × ℝ | (z.1 ∈ SV ∧ z.2 + 2 * m ∈ SU) ∨ (z.1 ∈ SU ∧ z.2 + 2 * m ∈ SV) }
    ∀ᵐ z ∂((volume.prod volume).restrict Q),
      DifferentiableAt ℝ (Function.uncurry sol.W) z ∧
      (z ∉ B → fderiv ℝ (Function.uncurry sol.W) z (1, 0) +
               fderiv ℝ (Function.uncurry sol.W) z (0, 1) ≤ -2) := by
  intro t0 Q SV SU B
  have hQ_meas : MeasurableSet Q := measurableSet_Ioo.prod measurableSet_Ioo
  have hQ_open : IsOpen Q := isOpen_Ioo.prod isOpen_Ioo
  have hR_dom : R < (t0 + m) + (t0 - m) := by simp only [t0]; linarith [sol.hP_pos]
  have hR_pos : 0 < R := lt_of_le_of_lt (le_min sol.hΔ_nonneg sol.hP_pos.le) hR
  -- Symmetric partner rectangle `Q_sw := Prod.swap '' Q = Ioo (t0 - m) (T - m) ×ˢ Ioo (t0 + m) (T + m)`
  let Qsw : Set (ℝ × ℝ) := Ioo (t0 - m) (T - m) ×ˢ Ioo (t0 + m) (T + m)
  have hQsw_meas : MeasurableSet Qsw := measurableSet_Ioo.prod measurableSet_Ioo
  have hQsw_open : IsOpen Qsw := isOpen_Ioo.prod isOpen_Ioo
  -- Step 1: 2D Rademacher on `U`, `V` on `Q` and on `Qsw`
  have hU_diff_Q : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      DifferentiableAt ℝ (Function.uncurry sol.U) z := by
    have hlip := sol.U_lipschitzOn_rect hR hR_dom (b := T + m) (d := T - m)
    filter_upwards [hlip.ae_differentiableWithinAt hQ_meas, ae_restrict_mem hQ_meas] with z hdw hz
    exact hdw.differentiableAt (hQ_open.mem_nhds hz)
  have hV_diff_Q : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      DifferentiableAt ℝ (Function.uncurry sol.V) z := by
    have hlip := sol.V_lipschitzOn_rect hR hR_dom (b := T + m) (d := T - m)
    filter_upwards [hlip.ae_differentiableWithinAt hQ_meas, ae_restrict_mem hQ_meas] with z hdw hz
    exact hdw.differentiableAt (hQ_open.mem_nhds hz)
  have hU_diff_Qsw : ∀ᵐ z ∂((volume.prod volume).restrict Qsw),
      DifferentiableAt ℝ (Function.uncurry sol.U) z := by
    have hlip := sol.U_lipschitzOn_rect hR (by linarith [sol.hP_pos] : R < (t0 - m) + (t0 + m))
      (b := T - m) (d := T + m)
    filter_upwards [hlip.ae_differentiableWithinAt hQsw_meas, ae_restrict_mem hQsw_meas] with z hdw hz
    exact hdw.differentiableAt (hQsw_open.mem_nhds hz)
  have hV_diff_Qsw : ∀ᵐ z ∂((volume.prod volume).restrict Qsw),
      DifferentiableAt ℝ (Function.uncurry sol.V) z := by
    have hlip := sol.V_lipschitzOn_rect hR (by linarith [sol.hP_pos] : R < (t0 - m) + (t0 + m))
      (b := T - m) (d := T + m)
    filter_upwards [hlip.ae_differentiableWithinAt hQsw_meas, ae_restrict_mem hQsw_meas] with z hdw hz
    exact hdw.differentiableAt (hQsw_open.mem_nhds hz)
  -- Pull back `Qsw` differentiability to `Q` via `Measure.measurePreserving_swap`
  have hswap_pres : MeasurePreserving Prod.swap (volume.prod volume) (volume.prod volume) :=
    Measure.measurePreserving_swap (μ := (volume : Measure ℝ)) (ν := (volume : Measure ℝ))
  have hU_diff_swap : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      DifferentiableAt ℝ (Function.uncurry sol.U) z.swap := by
    rw [ae_restrict_iff' hQ_meas]
    have h1 := hswap_pres.quasiMeasurePreserving.ae ((ae_restrict_iff' hQsw_meas).mp hU_diff_Qsw)
    filter_upwards [h1] with z hz hzQ
    exact hz ⟨hzQ.2, hzQ.1⟩
  have hV_diff_swap : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      DifferentiableAt ℝ (Function.uncurry sol.V) z.swap := by
    rw [ae_restrict_iff' hQ_meas]
    have h1 := hswap_pres.quasiMeasurePreserving.ae ((ae_restrict_iff' hQsw_meas).mp hV_diff_Qsw)
    filter_upwards [h1] with z hz hzQ
    exact hz ⟨hzQ.2, hzQ.1⟩
  -- Measurability of `U` and `V` on `ℝ × ℝ`? Better: measurability of the 4 bad sets inside `Q`!
  -- Notice `U` and `V` are continuous on `Q`, hence measurable on `Q`, and `fderiv` is measurable!
  have hU_meas_Q : Measurable (Q.indicator (Function.uncurry sol.U)) :=
    measurable_indicator_of_continuousOn_open hQ_open
      (sol.U_lipschitzOn_rect hR hR_dom (b := T + m) (d := T - m)).continuousOn
  have hV_meas_Q : Measurable (Q.indicator (Function.uncurry sol.V)) :=
    measurable_indicator_of_continuousOn_open hQ_open
      (sol.V_lipschitzOn_rect hR hR_dom (b := T + m) (d := T - m)).continuousOn
  have hU2_meas : Measurable (fun z : ℝ × ℝ => fderiv ℝ (Function.uncurry sol.U) z (0, 1)) :=
    measurable_fderiv_apply_const ℝ (Function.uncurry sol.U) (0, 1)
  have hV2_meas : Measurable (fun z : ℝ × ℝ => fderiv ℝ (Function.uncurry sol.V) z (0, 1)) :=
    measurable_fderiv_apply_const ℝ (Function.uncurry sol.V) (0, 1)
  have hA_swap_meas : Measurable (fun z : ℝ × ℝ => sol.A z.2 z.1) :=
    sol.hA_meas.comp measurable_swap
  have hf_char_meas : Measurable (fun z : ℝ × ℝ => -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) := by
    refine Measurable.neg ?_
    exact sol.hf_meas.comp (((measurable_fst.add measurable_snd).div_const 2).prodMk
      ((measurable_fst.sub measurable_snd).div_const 2))
  -- Helper: prove an a.e. property on `Q` for `U2`, `V2` using `Measure.ae_prod_iff_ae_ae` on a measurable predicate!
  have h_snd_rules_Q : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      (sol.A z.2 z.1 < sol.U z.1 z.2 → fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1) ∧
      (sol.V z.1 z.2 < sol.A z.2 z.1 → fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1) ∧
      (sol.A z.1 z.2 = sol.V z.1 z.2 →
        fderiv ℝ (Function.uncurry sol.V) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) ∧
      (sol.A z.1 z.2 = sol.U z.1 z.2 →
        fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) := by
    -- Rewrite using `Q.indicator` so the predicate is manifestly `MeasurableSet` on `ℝ × ℝ`!
    let P_set : Set (ℝ × ℝ) :=
      { z | z ∈ Q →
        (sol.A z.2 z.1 < Q.indicator (Function.uncurry sol.U) z →
          fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1) ∧
        (Q.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 →
          fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1) ∧
        (sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.V) z →
          fderiv ℝ (Function.uncurry sol.V) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) ∧
        (sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.U) z →
          fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) }
    have hP_meas : MeasurableSet P_set := by
      have m1 : MeasurableSet { z : ℝ × ℝ | sol.A z.2 z.1 < Q.indicator (Function.uncurry sol.U) z } :=
        measurableSet_lt hA_swap_meas hU_meas_Q
      have m2 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 } :=
        measurableSet_eq_fun hU2_meas measurable_const
      have m3 : MeasurableSet { z : ℝ × ℝ | Q.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 } :=
        measurableSet_lt hV_meas_Q hA_swap_meas
      have m4 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 } :=
        measurableSet_eq_fun hV2_meas measurable_const
      have m5 : MeasurableSet { z : ℝ × ℝ | sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.V) z } :=
        measurableSet_eq_fun sol.hA_meas hV_meas_Q
      have m6 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) =
          -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) } :=
        measurableSet_eq_fun hV2_meas hf_char_meas
      have m7 : MeasurableSet { z : ℝ × ℝ | sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.U) z } :=
        measurableSet_eq_fun sol.hA_meas hU_meas_Q
      have m8 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) =
          -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) } :=
        measurableSet_eq_fun hU2_meas hf_char_meas
      have heq : P_set = Qᶜ ∪
          (({ z : ℝ × ℝ | sol.A z.2 z.1 < Q.indicator (Function.uncurry sol.U) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 }) ∩
          (({ z : ℝ × ℝ | Q.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 }) ∩
          (({ z : ℝ × ℝ | sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.V) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) =
              -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) }) ∩
          ({ z : ℝ × ℝ | sol.A z.1 z.2 = Q.indicator (Function.uncurry sol.U) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) =
              -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) })))) := by
        ext z; simp only [P_set, mem_union, mem_compl_iff, mem_inter_iff, mem_setOf_eq, imp_iff_not_or]
      rw [heq]
      exact hQ_meas.compl.union
        ((m1.compl.union m2).inter
          ((m3.compl.union m4).inter
            ((m5.compl.union m6).inter (m7.compl.union m8))))
    have hP_ae : ∀ᵐ z ∂(volume.prod volume), z ∈ P_set := by
      refine (Measure.ae_prod_iff_ae_ae (μ := (volume : Measure ℝ))
        (ν := (volume : Measure ℝ)) hP_meas).mpr ?_
      -- Also slice `hU_diff_Q` and `hV_diff_Q` by `Measure.ae_ae_of_ae_prod`!
      have hUd_slice := Measure.ae_ae_of_ae_prod ((ae_restrict_iff' hQ_meas).mp hU_diff_Q)
      have hVd_slice := Measure.ae_ae_of_ae_prod ((ae_restrict_iff' hQ_meas).mp hV_diff_Q)
      filter_upwards [sol.hS_ae, hUd_slice, hVd_slice] with s hsS hUd_s hVd_s
      by_cases hsQ : s ∈ Ioo (t0 + m) (T + m)
      · have hsQ' := hsQ; simp only [t0] at hsQ'
        have hsub_A : Ioo (t0 - m) (T - m) ⊆ Ioi (-s) := fun p hp => by
          simp only [t0, mem_Ioo] at hp
          show -s < p; linarith [hsQ'.1, hp.1, sol.hP_pos, hR_pos]
        have hsub_R : Ioo (t0 - m) (T - m) ⊆ Ioi (R - s) := fun p hp => by
          simp only [t0, mem_Ioo] at hp
          show R - s < p; linarith [hsQ'.1, hp.1, sol.hP_pos]
        have hA_ae := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_A (sol.hA_deriv s hsS))
        have hU_sp := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_R (sol.envelope_speeds_U hR s))
        have hV_sp := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_R (sol.envelope_speeds_V hR s))
        filter_upwards [hUd_s, hVd_s, hA_ae, hU_sp, hV_sp] with p hUd hVd hA hUs hVs hzQ
        have hpQ : p ∈ Ioo (t0 - m) (T - m) := hzQ.2
        have hUd' := hasDerivAt_snd_of_hasFDerivAt (hUd hzQ).hasFDerivAt
        have hVd' := hasDerivAt_snd_of_hasFDerivAt (hVd hzQ).hasFDerivAt
        simp only [Set.indicator_of_mem hzQ, Function.uncurry]
        refine ⟨fun hlt => hUd'.unique (hUs hpQ hlt),
                fun hlt => hVd'.unique (hVs hpQ hlt), ?_, ?_⟩
        · -- `A s p = V s p → V_2(s, p) = ∂_2 A(s, p)` via `IsLocalMin.hasDerivAt_eq_zero`!
          intro heq
          have hmin : IsLocalMin (fun q => sol.A s q - sol.V s q) p := by
            filter_upwards [isOpen_Ioo.mem_nhds hpQ] with q hq
            show sol.A s p - sol.V s p ≤ sol.A s q - sol.V s q
            have hq' := hq; simp only [t0] at hq'
            have hVA := (sol.V_le_A_le_U (s := s) (p := q) hsS
              (by linarith [hsQ'.1, hq'.1, sol.hP_pos, hR_pos])).1
            linarith
          have hd_diff := (hA hpQ).1.sub hVd'
          have h0 := IsLocalMin.hasDerivAt_eq_zero hmin hd_diff
          linarith
        · -- `A s p = U s p → U_2(s, p) = ∂_2 A(s, p)` via `IsLocalMin.hasDerivAt_eq_zero`!
          intro heq
          have hmin : IsLocalMin (fun q => sol.U s q - sol.A s q) p := by
            filter_upwards [isOpen_Ioo.mem_nhds hpQ] with q hq
            show sol.U s p - sol.A s p ≤ sol.U s q - sol.A s q
            have hq' := hq; simp only [t0] at hq'
            have hAU := (sol.V_le_A_le_U (s := s) (p := q) hsS
              (by linarith [hsQ'.1, hq'.1, sol.hP_pos, hR_pos])).2
            linarith
          have hd_diff := hUd'.sub (hA hpQ).1
          have h0 := IsLocalMin.hasDerivAt_eq_zero hmin hd_diff
          linarith
      · exact Filter.Eventually.of_forall fun p hzQ => absurd hzQ.1 hsQ
    rw [ae_restrict_iff' hQ_meas]
    filter_upwards [hP_ae] with z hz hzQ
    have h := hz hzQ
    simpa [Set.indicator_of_mem hzQ, Function.uncurry] using h
  -- Exact same 4 rules on `Qsw`, pulled back to `Q` via `Prod.swap`!
  have h_snd_rules_Qsw : ∀ᵐ z ∂((volume.prod volume).restrict Qsw),
      (sol.A z.2 z.1 < sol.U z.1 z.2 → fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1) ∧
      (sol.V z.1 z.2 < sol.A z.2 z.1 → fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1) ∧
      (sol.A z.1 z.2 = sol.V z.1 z.2 →
        fderiv ℝ (Function.uncurry sol.V) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) ∧
      (sol.A z.1 z.2 = sol.U z.1 z.2 →
        fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) := by
    have hU_meas_Qsw : Measurable (Qsw.indicator (Function.uncurry sol.U)) :=
      measurable_indicator_of_continuousOn_open hQsw_open
        (sol.U_lipschitzOn_rect hR (by simp only [t0]; linarith [sol.hP_pos]) (b := T - m) (d := T + m)).continuousOn
    have hV_meas_Qsw : Measurable (Qsw.indicator (Function.uncurry sol.V)) :=
      measurable_indicator_of_continuousOn_open hQsw_open
        (sol.V_lipschitzOn_rect hR (by simp only [t0]; linarith [sol.hP_pos]) (b := T - m) (d := T + m)).continuousOn
    let P_set : Set (ℝ × ℝ) :=
      { z | z ∈ Qsw →
        (sol.A z.2 z.1 < Qsw.indicator (Function.uncurry sol.U) z →
          fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1) ∧
        (Qsw.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 →
          fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1) ∧
        (sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.V) z →
          fderiv ℝ (Function.uncurry sol.V) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) ∧
        (sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.U) z →
          fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) }
    have hP_meas : MeasurableSet P_set := by
      have m1 : MeasurableSet { z : ℝ × ℝ | sol.A z.2 z.1 < Qsw.indicator (Function.uncurry sol.U) z } :=
        measurableSet_lt hA_swap_meas hU_meas_Qsw
      have m2 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 } :=
        measurableSet_eq_fun hU2_meas measurable_const
      have m3 : MeasurableSet { z : ℝ × ℝ | Qsw.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 } :=
        measurableSet_lt hV_meas_Qsw hA_swap_meas
      have m4 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 } :=
        measurableSet_eq_fun hV2_meas measurable_const
      have m5 : MeasurableSet { z : ℝ × ℝ | sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.V) z } :=
        measurableSet_eq_fun sol.hA_meas hV_meas_Qsw
      have m6 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) =
          -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) } :=
        measurableSet_eq_fun hV2_meas hf_char_meas
      have m7 : MeasurableSet { z : ℝ × ℝ | sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.U) z } :=
        measurableSet_eq_fun sol.hA_meas hU_meas_Qsw
      have m8 : MeasurableSet { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) =
          -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) } :=
        measurableSet_eq_fun hU2_meas hf_char_meas
      have heq : P_set = Qswᶜ ∪
          (({ z : ℝ × ℝ | sol.A z.2 z.1 < Qsw.indicator (Function.uncurry sol.U) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 }) ∩
          (({ z : ℝ × ℝ | Qsw.indicator (Function.uncurry sol.V) z < sol.A z.2 z.1 }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 }) ∩
          (({ z : ℝ × ℝ | sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.V) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.V) z (0, 1) =
              -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) }) ∩
          ({ z : ℝ × ℝ | sol.A z.1 z.2 = Qsw.indicator (Function.uncurry sol.U) z }ᶜ ∪
            { z : ℝ × ℝ | fderiv ℝ (Function.uncurry sol.U) z (0, 1) =
              -sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2) })))) := by
        ext z; simp only [P_set, mem_union, mem_compl_iff, mem_inter_iff, mem_setOf_eq, imp_iff_not_or]
      rw [heq]
      exact hQsw_meas.compl.union
        ((m1.compl.union m2).inter
          ((m3.compl.union m4).inter
            ((m5.compl.union m6).inter (m7.compl.union m8))))
    have hP_ae : ∀ᵐ z ∂(volume.prod volume), z ∈ P_set := by
      refine (Measure.ae_prod_iff_ae_ae (μ := (volume : Measure ℝ))
        (ν := (volume : Measure ℝ)) hP_meas).mpr ?_
      have hUd_slice := Measure.ae_ae_of_ae_prod ((ae_restrict_iff' hQsw_meas).mp hU_diff_Qsw)
      have hVd_slice := Measure.ae_ae_of_ae_prod ((ae_restrict_iff' hQsw_meas).mp hV_diff_Qsw)
      filter_upwards [sol.hS_ae, hUd_slice, hVd_slice] with s hsS hUd_s hVd_s
      by_cases hsQ : s ∈ Ioo (t0 - m) (T - m)
      · have hsQ' := hsQ; simp only [t0] at hsQ'
        have hsub_A : Ioo (t0 + m) (T + m) ⊆ Ioi (-s) := fun p hp => by
          simp only [t0, mem_Ioo] at hp
          show -s < p; linarith [hsQ'.1, hp.1, sol.hP_pos, hR_pos]
        have hsub_R : Ioo (t0 + m) (T + m) ⊆ Ioi (R - s) := fun p hp => by
          simp only [t0, mem_Ioo] at hp
          show R - s < p; linarith [hsQ'.1, hp.1, sol.hP_pos]
        have hA_ae := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_A (sol.hA_deriv s hsS))
        have hU_sp := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_R (sol.envelope_speeds_U hR s))
        have hV_sp := (ae_restrict_iff' measurableSet_Ioo).mp
          (ae_restrict_of_ae_restrict_of_subset hsub_R (sol.envelope_speeds_V hR s))
        filter_upwards [hUd_s, hVd_s, hA_ae, hU_sp, hV_sp] with p hUd hVd hA hUs hVs hzQ
        have hpQ : p ∈ Ioo (t0 + m) (T + m) := hzQ.2
        have hUd' := hasDerivAt_snd_of_hasFDerivAt (hUd hzQ).hasFDerivAt
        have hVd' := hasDerivAt_snd_of_hasFDerivAt (hVd hzQ).hasFDerivAt
        simp only [Set.indicator_of_mem hzQ, Function.uncurry]
        refine ⟨fun hlt => hUd'.unique (hUs hpQ hlt),
                fun hlt => hVd'.unique (hVs hpQ hlt), ?_, ?_⟩
        · intro heq
          have hmin : IsLocalMin (fun q => sol.A s q - sol.V s q) p := by
            filter_upwards [isOpen_Ioo.mem_nhds hpQ] with q hq
            show sol.A s p - sol.V s p ≤ sol.A s q - sol.V s q
            have hq' := hq; simp only [t0] at hq'
            have hVA := (sol.V_le_A_le_U (s := s) (p := q) hsS
              (by linarith [hsQ'.1, hq'.1, sol.hP_pos, hR_pos])).1
            linarith
          have h0 := IsLocalMin.hasDerivAt_eq_zero hmin ((hA hpQ).1.sub hVd')
          linarith
        · intro heq
          have hmin : IsLocalMin (fun q => sol.U s q - sol.A s q) p := by
            filter_upwards [isOpen_Ioo.mem_nhds hpQ] with q hq
            show sol.U s p - sol.A s p ≤ sol.U s q - sol.A s q
            have hq' := hq; simp only [t0] at hq'
            have hAU := (sol.V_le_A_le_U (s := s) (p := q) hsS
              (by linarith [hsQ'.1, hq'.1, sol.hP_pos, hR_pos])).2
            linarith
          have h0 := IsLocalMin.hasDerivAt_eq_zero hmin (hUd'.sub (hA hpQ).1)
          linarith
      · exact Filter.Eventually.of_forall fun p hzQ => absurd hzQ.1 hsQ
    rw [ae_restrict_iff' hQsw_meas]
    filter_upwards [hP_ae] with z hz hzQ
    have h := hz hzQ
    simpa [Set.indicator_of_mem hzQ, Function.uncurry] using h
  -- Pull `h_snd_rules_Qsw` back to `Q` via `Prod.swap`, and combine with `z.1 ∈ S`, `z.2 ∈ S`!
  have h_fst_rules_Q : ∀ᵐ z ∂((volume.prod volume).restrict Q),
      (sol.A z.1 z.2 < sol.U z.2 z.1 → fderiv ℝ (Function.uncurry sol.U) z.swap (0, 1) = -1) ∧
      (sol.V z.2 z.1 < sol.A z.1 z.2 → fderiv ℝ (Function.uncurry sol.V) z.swap (0, 1) = 1) ∧
      (sol.A z.2 z.1 = sol.V z.2 z.1 →
        fderiv ℝ (Function.uncurry sol.V) z.swap (0, 1) = -sol.f_tilde ((z.2 + z.1) / 2) ((z.2 - z.1) / 2)) ∧
      (sol.A z.2 z.1 = sol.U z.2 z.1 →
        fderiv ℝ (Function.uncurry sol.U) z.swap (0, 1) = -sol.f_tilde ((z.2 + z.1) / 2) ((z.2 - z.1) / 2)) := by
    rw [ae_restrict_iff' hQ_meas]
    have h1 := hswap_pres.quasiMeasurePreserving.ae ((ae_restrict_iff' hQsw_meas).mp h_snd_rules_Qsw)
    filter_upwards [h1] with z hz hzQ
    exact hz ⟨hzQ.2, hzQ.1⟩
  have hS_both : ∀ᵐ z : ℝ × ℝ ∂((volume.prod volume).restrict Q), z.1 ∈ sol.S ∧ z.2 ∈ sol.S := by
    have h1 : ∀ᵐ z : ℝ × ℝ ∂(volume.prod volume), z.1 ∈ sol.S :=
      Measure.ae_prod_iff_ae_ae (sol.hS_meas.preimage measurable_fst) |>.mpr
        (by filter_upwards [sol.hS_ae] with s hs; exact Filter.Eventually.of_forall fun _ => hs)
    have h2 : ∀ᵐ z : ℝ × ℝ ∂(volume.prod volume), z.2 ∈ sol.S :=
      hswap_pres.quasiMeasurePreserving.ae h1
    exact ae_restrict_of_ae (h1.and h2)
  -- Final assembly at a.e. `z = (s, p) ∈ Q`!
  filter_upwards [hU_diff_Q, hV_diff_Q, hU_diff_swap, hV_diff_swap,
    h_snd_rules_Q, h_fst_rules_Q, hS_both, ae_restrict_mem hQ_meas] with
    z hUd hVd hUd_sw hVd_sw ⟨hU2_sp, hV2_sp, hV2_eq, hU2_eq⟩
    ⟨hU1_ps, hV1_ps, hV1_eq, hU1_eq⟩ ⟨hsS, hpS⟩ hzQ
  have hW_diff : DifferentiableAt ℝ (Function.uncurry sol.W) z := hUd.sub hVd
  refine ⟨hW_diff, fun hnotB => ?_⟩
  -- Express `fderiv W z` as `fderiv U z - fderiv V z`
  have hzQ1 := hzQ.1; have hzQ2 := hzQ.2
  simp only [t0] at hzQ1 hzQ2
  have hfW : fderiv ℝ (Function.uncurry sol.W) z =
      fderiv ℝ (Function.uncurry sol.U) z - fderiv ℝ (Function.uncurry sol.V) z :=
    (hUd.hasFDerivAt.sub hVd.hasFDerivAt).fderiv
  have hfW_eval : ∀ v : ℝ × ℝ, fderiv ℝ (Function.uncurry sol.W) z v =
      fderiv ℝ (Function.uncurry sol.U) z v - fderiv ℝ (Function.uncurry sol.V) z v := fun v => by
    rw [hfW]; rfl
  rw [hfW_eval (1, 0), hfW_eval (0, 1)]
  -- By symmetry on `{s + p > R + P}`, `U z.1 z.2 = U z.2 z.1` and `V z.1 z.2 = V z.2 z.1`,
  -- and `fderiv U z (1, 0) = fderiv U z.swap (0, 1)`, `fderiv V z (1, 0) = fderiv V z.swap (0, 1)`
  let Ω : Set (ℝ × ℝ) := { w : ℝ × ℝ | R + sol.P < w.1 + w.2 }
  have hΩ_open : IsOpen Ω := isOpen_lt continuous_const (continuous_fst.add continuous_snd)
  have hzΩ : z ∈ Ω := by show R + sol.P < z.1 + z.2; linarith [hzQ1.1, hzQ2.1]
  have hU_sym_z : sol.U z.1 z.2 = sol.U z.2 z.1 := sol.envelope_symmetry_U hR hzΩ
  have hV_sym_z : sol.V z.1 z.2 = sol.V z.2 z.1 := sol.envelope_symmetry_V hR hzΩ
  have hU1_sw : fderiv ℝ (Function.uncurry sol.U) z (1, 0) =
      fderiv ℝ (Function.uncurry sol.U) z.swap (0, 1) :=
    fderiv_fst_eq_swap_snd hΩ_open hzΩ (fun w hw => sol.envelope_symmetry_U hR hw) hUd hUd_sw
  have hV1_sw : fderiv ℝ (Function.uncurry sol.V) z (1, 0) =
      fderiv ℝ (Function.uncurry sol.V) z.swap (0, 1) :=
    fderiv_fst_eq_swap_snd hΩ_open hzΩ (fun w hw => sol.envelope_symmetry_V hR hw) hVd hVd_sw
  -- `W_1 ≤ 0` and `W_2 ≤ 0` (from `W_antitone_fst` and `W_antitone_snd`)
  have hW1_nonpos : fderiv ℝ (Function.uncurry sol.U) z (1, 0) -
      fderiv ℝ (Function.uncurry sol.V) z (1, 0) ≤ 0 := by
    have hdW1 : HasDerivAt (fun r => sol.W r z.2)
        (fderiv ℝ (Function.uncurry sol.W) z (1, 0)) z.1 :=
      hasDerivAt_fst_of_hasFDerivAt hW_diff.hasFDerivAt
    have hanti : AntitoneOn (fun r => sol.W r z.2) (Ioi (R + sol.P - z.2)) :=
      sol.W_antitone_fst hR
    have hle : fderiv ℝ (Function.uncurry sol.W) z (1, 0) ≤ 0 := by
      have hlim : ∀ᶠ r in 𝓝[>] z.1, slope (fun r => sol.W r z.2) z.1 r ≤ 0 := by
        filter_upwards [self_mem_nhdsWithin] with r hr
        rw [slope_def_field]
        exact div_nonpos_of_nonpos_of_nonneg
          (sub_nonpos.mpr (hanti (by show R + sol.P - z.2 < z.1; linarith [hzQ1.1, hzQ2.1])
            (by show R + sol.P - z.2 < r; linarith [hzQ1.1, hzQ2.1, mem_Ioi.mp hr]) (mem_Ioi.mp hr).le))
          (sub_nonneg.mpr (mem_Ioi.mp hr).le)
      have ht : Tendsto (slope (fun r => sol.W r z.2) z.1) (𝓝[>] z.1)
          (𝓝 (fderiv ℝ (Function.uncurry sol.W) z (1, 0))) :=
        (hasDerivAt_iff_tendsto_slope.mp hdW1).mono_left (nhdsWithin_mono z.1 fun _ hx => ne_of_gt hx)
      exact le_of_tendsto ht hlim
    simpa [hfW] using hle
  have hW2_nonpos : fderiv ℝ (Function.uncurry sol.U) z (0, 1) -
      fderiv ℝ (Function.uncurry sol.V) z (0, 1) ≤ 0 := by
    have hdW2 : HasDerivAt (sol.W z.1) (fderiv ℝ (Function.uncurry sol.W) z (0, 1)) z.2 :=
      hasDerivAt_snd_of_hasFDerivAt hW_diff.hasFDerivAt
    have hanti : AntitoneOn (sol.W z.1) (Ioi (R - z.1)) := sol.W_antitone_snd hR
    have hle : fderiv ℝ (Function.uncurry sol.W) z (0, 1) ≤ 0 := by
      have hlim : ∀ᶠ q in 𝓝[>] z.2, slope (sol.W z.1) z.2 q ≤ 0 := by
        filter_upwards [self_mem_nhdsWithin] with q hq
        rw [slope_def_field]
        exact div_nonpos_of_nonpos_of_nonneg
          (sub_nonpos.mpr (hanti (by show R - z.1 < z.2; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
            (by show R - z.1 < q; linarith [hzQ1.1, hzQ2.1, sol.hP_pos, mem_Ioi.mp hq]) (mem_Ioi.mp hq).le))
          (sub_nonneg.mpr (mem_Ioi.mp hq).le)
      have ht : Tendsto (slope (sol.W z.1) z.2) (𝓝[>] z.2)
          (𝓝 (fderiv ℝ (Function.uncurry sol.W) z (0, 1))) :=
        (hasDerivAt_iff_tendsto_slope.mp hdW2).mono_left (nhdsWithin_mono z.2 fun _ hx => ne_of_gt hx)
      exact le_of_tendsto ht hlim
    simpa [hfW] using hle
  -- Envelope bounds at `z` and `z.swap`, and strict positivity `V < U`
  have hbnd_sp := sol.V_le_A_le_U (s := z.1) (p := z.2) hsS (by linarith [hzQ1.1, hzQ2.1, sol.hP_pos, hR_pos])
  have hbnd_ps := sol.V_le_A_le_U (s := z.2) (p := z.1) hpS (by linarith [hzQ1.1, hzQ2.1, sol.hP_pos, hR_pos])
  have hW_sp_pos : sol.V z.1 z.2 < sol.U z.1 z.2 := by
    have h1 : sol.W (T + m) (T - m) ≤ sol.W (T + m) z.2 :=
      sol.W_antitone_snd hR (by show R - (T + m) < z.2; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
        (by show R - (T + m) < T - m; linarith [hzQ1.1, hzQ2.2, sol.hP_pos]) hzQ2.2.le
    have h2 : sol.W (T + m) z.2 ≤ sol.W z.1 z.2 :=
      sol.W_antitone_fst hR (by show R + sol.P - z.2 < z.1; linarith [hzQ1.1, hzQ2.1])
        (by show R + sol.P - z.2 < T + m; linarith [hzQ1.2, hzQ2.1]) hzQ1.2.le
    unfold W at h1 h2 hW_pos; linarith
  -- Contact membership implications: `A(s, p) = V(s, p) → s ∈ SV`, `A(p, s) = U(p, s) → p + 2m ∈ SU`, etc.
  have hmem_SV : sol.A z.1 z.2 = sol.V z.1 z.2 → z.1 ∈ SV := fun heq => by
    refine ⟨⟨hzQ.1, hsS⟩, ?_⟩
    have hanti := sol.A_sub_V_antitone hR hsS
      (by show R - z.1 < z.2; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
      (by show R - z.1 < T - m; linarith [hzQ1.1, hzQ2.2, sol.hP_pos]) hzQ2.2.le
    have hge := (sol.V_le_A_le_U (s := z.1) (p := T - m) hsS (by linarith [hzQ1.1, hzQ2.2, sol.hP_pos, hR_pos])).1
    linarith
  have hmem_SU : sol.A z.1 z.2 = sol.U z.1 z.2 → z.1 ∈ SU := fun heq => by
    refine ⟨⟨hzQ.1, hsS⟩, ?_⟩
    have hanti := sol.U_sub_A_antitone hR hsS
      (by show R - z.1 < z.2; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
      (by show R - z.1 < T - m; linarith [hzQ1.1, hzQ2.2, sol.hP_pos]) hzQ2.2.le
    have hle := (sol.V_le_A_le_U (s := z.1) (p := T - m) hsS (by linarith [hzQ1.1, hzQ2.2, sol.hP_pos, hR_pos])).2
    linarith
  have hp2m_S : z.2 + 2 * m ∈ sol.S := by rw [hm]; exact sol.hS_per z.2 km hpS
  have hmem_SV_p : sol.A z.2 z.1 = sol.V z.2 z.1 → z.2 + 2 * m ∈ SV := fun heq => by
    refine ⟨⟨⟨by linarith [hzQ.2.1], by linarith [hzQ.2.2]⟩, hp2m_S⟩, ?_⟩
    have hA_per : sol.A (z.2 + 2 * m) (z.1 - 2 * m) = sol.A z.2 z.1 := by
      rw [hm]; exact sol.hA_per z.2 z.1 km
    have hV_per : sol.V (z.2 + 2 * m) (z.1 - 2 * m) = sol.V z.2 z.1 := by
      rw [hm]; exact sol.V_per z.2 z.1 km
    have hanti : sol.A (z.2 + 2 * m) (T - m) - sol.V (z.2 + 2 * m) (T - m) ≤
        sol.A (z.2 + 2 * m) (z.1 - 2 * m) - sol.V (z.2 + 2 * m) (z.1 - 2 * m) :=
      sol.A_sub_V_antitone hR hp2m_S
        (by show R - (z.2 + 2 * m) < z.1 - 2 * m; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
        (by show R - (z.2 + 2 * m) < T - m; linarith [hzQ1.1, hzQ1.2, hzQ2.1, sol.hP_pos])
        (by linarith [hzQ1.2])
    have hge := (sol.V_le_A_le_U (s := z.2 + 2 * m) (p := T - m) hp2m_S
      (by linarith [hzQ1.1, hzQ1.2, hzQ2.1, sol.hP_pos, hR_pos])).1
    rw [hA_per, hV_per] at hanti
    linarith [hanti, hge, heq]
  have hmem_SU_p : sol.A z.2 z.1 = sol.U z.2 z.1 → z.2 + 2 * m ∈ SU := fun heq => by
    refine ⟨⟨⟨by linarith [hzQ.2.1], by linarith [hzQ.2.2]⟩, hp2m_S⟩, ?_⟩
    have hA_per : sol.A (z.2 + 2 * m) (z.1 - 2 * m) = sol.A z.2 z.1 := by
      rw [hm]; exact sol.hA_per z.2 z.1 km
    have hU_per : sol.U (z.2 + 2 * m) (z.1 - 2 * m) = sol.U z.2 z.1 := by
      rw [hm]; exact sol.U_per z.2 z.1 km
    have hanti : sol.U (z.2 + 2 * m) (T - m) - sol.A (z.2 + 2 * m) (T - m) ≤
        sol.U (z.2 + 2 * m) (z.1 - 2 * m) - sol.A (z.2 + 2 * m) (z.1 - 2 * m) :=
      sol.U_sub_A_antitone hR hp2m_S
        (by show R - (z.2 + 2 * m) < z.1 - 2 * m; linarith [hzQ1.1, hzQ2.1, sol.hP_pos])
        (by show R - (z.2 + 2 * m) < T - m; linarith [hzQ1.1, hzQ1.2, hzQ2.1, sol.hP_pos])
        (by linarith [hzQ1.2])
    have hle := (sol.V_le_A_le_U (s := z.2 + 2 * m) (p := T - m) hp2m_S
      (by linarith [hzQ1.1, hzQ1.2, hzQ2.1, sol.hP_pos, hR_pos])).2
    rw [hA_per, hU_per] at hanti
    linarith [hanti, hle, heq]
  -- Now complete the exact 4-case split of Lemma 7!
  by_cases h_int_sp : sol.V z.1 z.2 < sol.A z.1 z.2 ∧ sol.A z.1 z.2 < sol.U z.1 z.2
  · have h1 : fderiv ℝ (Function.uncurry sol.U) z (1, 0) = -1 := by
      rw [hU1_sw]; exact hU1_ps (by linarith [h_int_sp.2, hU_sym_z])
    have h2 : fderiv ℝ (Function.uncurry sol.V) z (1, 0) = 1 := by
      rw [hV1_sw]; exact hV1_ps (by linarith [h_int_sp.1, hV_sym_z])
    linarith
  · by_cases h_int_ps : sol.V z.2 z.1 < sol.A z.2 z.1 ∧ sol.A z.2 z.1 < sol.U z.2 z.1
    · have h1 : fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 :=
        hU2_sp (by linarith [h_int_ps.2, hU_sym_z])
      have h2 : fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 :=
        hV2_sp (by linarith [h_int_ps.1, hV_sym_z])
      linarith
    · have h_bd_sp : sol.A z.1 z.2 = sol.V z.1 z.2 ∨ sol.A z.1 z.2 = sol.U z.1 z.2 := by
        rcases eq_or_lt_of_le hbnd_sp.1 with h | h
        · exact Or.inl h.symm
        · rcases eq_or_lt_of_le hbnd_sp.2 with h' | h'
          · exact Or.inr h'
          · exact absurd ⟨h, h'⟩ h_int_sp
      have h_bd_ps : sol.A z.2 z.1 = sol.V z.2 z.1 ∨ sol.A z.2 z.1 = sol.U z.2 z.1 := by
        rcases eq_or_lt_of_le hbnd_ps.1 with h | h
        · exact Or.inl h.symm
        · rcases eq_or_lt_of_le hbnd_ps.2 with h' | h'
          · exact Or.inr h'
          · exact absurd ⟨h, h'⟩ h_int_ps
      have hstar : (-sol.f_tilde ((z.1 + z.2) / 2) ((z.1 - z.2) / 2)) +
          (-sol.f_tilde ((z.2 + z.1) / 2) ((z.2 - z.1) / 2)) = 0 := by
        rw [add_comm z.2 z.1]
        exact sol.odd_friction_antisymmetry z.1 z.2
      rcases h_bd_sp with hspV | hspU
      · rcases h_bd_ps with hpsV | hpsU
        · -- Matched lower contact: `A = V` at both `(s, p)` and `(p, s)`
          have hU1_m1 : fderiv ℝ (Function.uncurry sol.U) z (1, 0) = -1 := by
            rw [hU1_sw]; exact hU1_ps (by linarith [hspV, hW_sp_pos, hU_sym_z])
          have hU2_m1 : fderiv ℝ (Function.uncurry sol.U) z (0, 1) = -1 :=
            hU2_sp (by linarith [hpsV, hW_sp_pos, hV_sym_z])
          have hV2_d := hV2_eq hspV
          have hV1_d : fderiv ℝ (Function.uncurry sol.V) z (1, 0) =
              -sol.f_tilde ((z.2 + z.1) / 2) ((z.2 - z.1) / 2) := by
            rw [hV1_sw]; exact hV1_eq hpsV
          linarith
        · exact absurd (Or.inl ⟨hmem_SV hspV, hmem_SU_p hpsU⟩) hnotB
      · rcases h_bd_ps with hpsV | hpsU
        · exact absurd (Or.inr ⟨hmem_SU hspU, hmem_SV_p hpsV⟩) hnotB
        · -- Matched upper contact: `A = U` at both `(s, p)` and `(p, s)`
          have hV1_p1 : fderiv ℝ (Function.uncurry sol.V) z (1, 0) = 1 := by
            rw [hV1_sw]; exact hV1_ps (by linarith [hspU, hW_sp_pos, hV_sym_z])
          have hV2_p1 : fderiv ℝ (Function.uncurry sol.V) z (0, 1) = 1 :=
            hV2_sp (by linarith [hpsU, hW_sp_pos, hU_sym_z])
          have hU2_d := hU2_eq hspU
          have hU1_d : fderiv ℝ (Function.uncurry sol.U) z (1, 0) =
              -sol.f_tilde ((z.2 + z.1) / 2) ((z.2 - z.1) / 2) := by
            rw [hU1_sw]; exact hU1_eq hpsU
          linarith

end CharacteristicSolution

end StringStopping
