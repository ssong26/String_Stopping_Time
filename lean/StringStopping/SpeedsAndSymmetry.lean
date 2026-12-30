import StringStopping.Envelopes
import Mathlib.MeasureTheory.Covering.OneDim

/-!
# Physics Commons PC-90986: Envelope Speeds & Symmetry (Lemmas 5–6)

- **Lemma 5** (`envelope_speeds_U`, `envelope_speeds_V`): for every fixed `s ∈ ℝ` and a.e. `p > -s`,
  `U(s, p) > A(p, s) → HasDerivAt (U s) (-1) p` and `V(s, p) < A(p, s) → HasDerivAt (V s) 1 p`.
- **Lemma 6** (`envelope_symmetry_U`, `envelope_symmetry_V`): `U(s, p) = U(p, s)` and
  `V(s, p) = V(p, s)` on the whole closed half-plane `{s + p ≥ 0}`, without a waiting time.
-/

open MeasureTheory Set Filter Topology IsUnifLocDoublingMeasure

namespace StringStopping

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-! ## Helper: Derivative Bounds for `1`-Lipschitz Functions -/

/-- If `g` is `1`-Lipschitz on an open set containing `p` and `HasDerivAt g d p`, then `|d| ≤ 1`. -/
lemma abs_deriv_le_one_of_lip {g : ℝ → ℝ} {p d : ℝ} {Uset : Set ℝ}
    (hopen : IsOpen Uset) (hp : p ∈ Uset)
    (hlip : ∀ x ∈ Uset, ∀ y ∈ Uset, |g x - g y| ≤ |x - y|)
    (hd : HasDerivAt g d p) : |d| ≤ 1 := by
  have hlim : ∀ᶠ y in 𝓝[≠] p, |slope g p y| ≤ 1 := by
    filter_upwards [nhdsWithin_le_nhds (hopen.mem_nhds hp), self_mem_nhdsWithin] with y hy hne
    have hne' : y - p ≠ 0 := sub_ne_zero.mpr hne
    rw [slope_def_field, abs_div, div_le_one (abs_pos.mpr hne')]
    exact hlip y hy p hp
  have htend : Tendsto (fun y => |slope g p y|) (𝓝[≠] p) (𝓝 |d|) :=
    (hasDerivAt_iff_tendsto_slope.mp hd).abs
  exact le_of_tendsto htend hlim

/-! ## Section 1: Lemma 5 (Envelope Speeds) -/

/-- Helper: `q ↦ if -s < q then A q s else 0` is `LocallyIntegrable` on `ℝ`. -/
lemma locallyIntegrable_A_swap {s : ℝ} :
    LocallyIntegrable (fun q => if -s < q then sol.A q s else 0) volume := by
  let h : ℝ → ℝ := fun q => if -s < q then sol.A q s else 0
  have hmeas : Measurable h := by
    have hA : Measurable (fun q => sol.A q s) :=
      sol.hA_meas.comp (measurable_id.prodMk measurable_const)
    exact Measurable.ite (measurableSet_Ioi) hA measurable_const
  let C : ℝ := max |sol.M_neg| |sol.M_pos|
  have hC_nonneg : 0 ≤ C := le_trans (abs_nonneg _) (le_max_left _ _)
  have hbound : ∀ᵐ q ∂volume, ‖h q‖ ≤ C := by
    filter_upwards [sol.hS_ae] with q hqS
    simp only [h, Real.norm_eq_abs]
    split_ifs with hq
    · have hr := sol.hA_range q hqS s (by linarith)
      rw [abs_le]
      constructor
      · have h1 : -|sol.M_neg| ≤ sol.M_neg := neg_abs_le _
        have h2 : |sol.M_neg| ≤ C := le_max_left _ _
        linarith
      · have h1 : sol.M_pos ≤ |sol.M_pos| := le_abs_self _
        have h2 : |sol.M_pos| ≤ C := le_max_right _ _
        linarith
    · simpa using hC_nonneg
  intro x
  refine ⟨Ioo (x - 1) (x + 1), Ioo_mem_nhds (by linarith) (by linarith), ?_⟩
  exact IntegrableOn.of_bound measure_Ioo_lt_top hmeas.aestronglyMeasurable.restrict C
    (ae_restrict_of_ae hbound)

/-- **Lemma 5 (Upper Envelope Speed)**:
    For every fixed `s ∈ ℝ` and a.e. `p > -s`,
    `U(s, p) > A(p, s) → HasDerivAt (U s) (-1) p`. -/
theorem envelope_speeds_U (s : ℝ) :
    ∀ᵐ p ∂(volume.restrict (Ioi (-s))),
      sol.A p s < sol.U s p → HasDerivAt (sol.U s) (-1) p := by
  let h : ℝ → ℝ := fun q => if -s < q then sol.A q s else 0
  have hloc : LocallyIntegrable h volume := sol.locallyIntegrable_A_swap
  -- By Rademacher, `U s` is differentiable a.e. on `Ioi (-s)`
  have hlip_U : LipschitzOnWith 1 (sol.U s) (Ioi (-s)) := by
    refine LipschitzOnWith.of_dist_le_mul fun p1 hp1 p2 hp2 => ?_
    simp only [NNReal.coe_one, one_mul, Real.dist_eq]
    exact sol.U_lip_snd s p1 p2
  have hae_diff : ∀ᵐ p ∂(volume.restrict (Ioi (-s))), DifferentiableAt ℝ (sol.U s) p := by
    filter_upwards [hlip_U.ae_differentiableWithinAt measurableSet_Ioi,
      ae_restrict_mem measurableSet_Ioi] with p hdw hp
    exact hdw.differentiableAt (isOpen_Ioi.mem_nhds hp)
  -- By Lebesgue differentiation, a.e. `p` is a Lebesgue point of `h`
  have hae_leb : ∀ᵐ p ∂(volume.restrict (Ioi (-s))),
      Tendsto (fun b => ⨍ q in Icc p b, ‖h q - h p‖ ∂volume) (𝓝[>] p) (𝓝 0) := by
    have h1 := (vitaliFamily volume 1).ae_tendsto_average_norm_sub hloc
    filter_upwards [ae_restrict_of_ae h1] with p hp
    exact hp.comp p.tendsto_Icc_vitaliFamily_right
  filter_upwards [hae_diff, hae_leb, ae_restrict_mem measurableSet_Ioi] with p hdiff hleb hp hgt
  -- Set `d := deriv (U s) p`. Since `U s` is `1`-Lipschitz, `d ≥ -1`.
  -- We prove `d ≤ -1` by comparing slopes `(U s (p + δ) - U s p) / δ`.
  let d : ℝ := deriv (sol.U s) p
  have hd : HasDerivAt (sol.U s) d p := hdiff.hasDerivAt
  have hd_ge : -1 ≤ d := by
    have habs := abs_deriv_le_one_of_lip isOpen_Ioi hp
      (fun x _ y _ => sol.U_lip_snd s x y) hd
    exact (abs_le.mp habs).1
  have hp_mem : -s < p := mem_Ioi.mp hp
  have hhp : h p = sol.A p s := by simp [h, hp_mem]
  let η : ℝ := (sol.U s p - sol.A p s) / 4
  have hη : 0 < η := by change 0 < (sol.U s p - sol.A p s) / 4; linarith
  -- Show `d ≤ -1 + ε` for every `ε > 0`
  have hd_le : d ≤ -1 := by
    refine le_of_forall_pos_le_add fun ε hε => ?_
    have hslope_ev : ∀ᶠ b in 𝓝[>] p, d - ε / 3 < slope (sol.U s) p b := by
      have ht : Tendsto (slope (sol.U s) p) (𝓝[>] p) (𝓝 d) :=
        (hasDerivAt_iff_tendsto_slope.mp hd).mono_left (nhdsWithin_mono p fun _ hx => ne_of_gt hx)
      exact ht.eventually (Ioi_mem_nhds (by linarith))
    have hleb_ev : ∀ᶠ b in 𝓝[>] p, ⨍ q in Icc p b, ‖h q - h p‖ ∂volume < η * (ε / 6) :=
      hleb.eventually (Iio_mem_nhds (by positivity))
    have hsmall_ev : ∀ᶠ b in 𝓝[>] p, b - p < min (min (η / 2) 1) (ε / 3) := by
      have hsub : Tendsto (fun b => b - p) (𝓝[>] p) (𝓝 (p - p)) :=
        (continuous_id.sub continuous_const).continuousAt.tendsto.mono_left nhdsWithin_le_nhds
      rw [sub_self] at hsub
      exact hsub.eventually (Iio_mem_nhds (lt_min (lt_min (by linarith) one_pos) (by linarith)))
    have hev : ∀ᶠ b in 𝓝[>] p,
        p < b ∧ d - ε / 3 < slope (sol.U s) p b ∧
        ⨍ q in Icc p b, ‖h q - h p‖ ∂volume < η * (ε / 6) ∧
        b - p < min (min (η / 2) 1) (ε / 3) := by
      filter_upwards [self_mem_nhdsWithin, hslope_ev, hleb_ev, hsmall_ev] with b hb h1 h2 h3
      exact ⟨hb, h1, h2, h3⟩
    rcases hev.exists with ⟨b, hpb, hslope_b, hleb_b, hsmall_b⟩
    let δ : ℝ := b - p
    have hδ_pos : 0 < δ := sub_pos.mpr hpb
    have hδ_η : δ < η / 2 :=
      lt_of_lt_of_le (lt_of_lt_of_le hsmall_b (min_le_left _ _)) (min_le_left _ _)
    have hδ_1 : δ < 1 :=
      lt_of_lt_of_le (lt_of_lt_of_le hsmall_b (min_le_left _ _)) (min_le_right _ _)
    have hδ_ε : δ < ε / 3 := lt_of_lt_of_le hsmall_b (min_le_right _ _)
    have hδ2_pos : 0 < δ ^ 2 := sq_pos_of_pos hδ_pos
    -- Pick `y ∈ 𝒮` with `A⁺ y b - |y - s| > U s b - δ^2`
    have hex_y : ∃ y ∈ sol.S, sol.U s b - δ ^ 2 < sol.Aup y b - |y - s| := by
      have hlt : sol.U s b - δ ^ 2 < sol.U s b := by linarith
      rcases exists_lt_of_lt_csSup (sol.U_set_nonempty s b) hlt with ⟨r, ⟨y, hyS, rfl⟩, hr⟩
      exact ⟨y, hyS, hr⟩
    rcases hex_y with ⟨y, hyS, hBy_b⟩
    -- `B_y(q) := A⁺(y, q) - |y - s|` is `1`-Lipschitz, and `B_y(p) ≤ U(s, p)`.
    let By : ℝ → ℝ := fun q => sol.Aup y q - |y - s|
    have hBy_p : By p ≤ sol.U s p := sol.cand_le_U hyS s p
    have hBy_lip : LipschitzOnWith 1 By (Icc p b) := by
      refine LipschitzOnWith.of_dist_le_mul fun q1 _ q2 _ => ?_
      simp only [NNReal.coe_one, one_mul, Real.dist_eq, By, sub_sub_sub_cancel_right]
      exact sol.Aup_lip y q1 q2
    have hBy_ac : AbsolutelyContinuousOnInterval By p b := by
      rw [← uIcc_of_le hpb.le] at hBy_lip
      exact hBy_lip.absolutelyContinuousOnInterval
    have hftc : ∫ q in p..b, deriv By q = By b - By p := hBy_ac.integral_deriv_eq_sub
    -- Bound `deriv By q ≤ -1 + 2 * (|h q - h p| / η)` a.e. on `Ioc p b`!
    -- (This avoids even needing to define the bad set `E_δ` and Markov's inequality separately!)
    have hpointwise : ∀ᵐ q ∂(volume.restrict (Ioc p b)),
        deriv By q ≤ -1 + (2 / η) * ‖h q - h p‖ := by
      have hne : ∀ᵐ q ∂(volume : Measure ℝ), q ≠ -y := compl_mem_ae_iff.mpr (measure_singleton _)
      filter_upwards [ae_restrict_of_ae ((ae_restrict_iff' measurableSet_Ioi).mp (sol.hA_deriv y hyS)),
        ae_restrict_of_ae sol.hS_ae, ae_restrict_of_ae hne,
        ae_restrict_mem measurableSet_Ioc] with q hderiv hqS hqy hqI
      rcases lt_or_gt_of_ne hqy with hqlt | hqgt
      · -- Before the start of the ray `y` the slope is `-1`
        have hBy_deriv : HasDerivAt By (-1) q := by
          have hlin : HasDerivAt (fun r => sol.A y (-y) - (y + r) - |y - s|) (-1) q := by
            simpa using (((hasDerivAt_id q).const_add y).const_sub (sol.A y (-y))).sub_const |y - s|
          refine hlin.congr_of_eventuallyEq ?_
          filter_upwards [Iio_mem_nhds hqlt] with r hr
          simp only [By]
          rw [sol.Aup_of_nonpos (by linarith [mem_Iio.mp hr])]
        rw [hBy_deriv.deriv]
        have : 0 ≤ (2 / η) * ‖h q - h p‖ := by positivity
        linarith
      obtain ⟨hdy, hsy⟩ := hderiv hqgt
      have hBy_deriv : HasDerivAt By (-sol.f_tilde ((y + q) / 2) ((y - q) / 2)) q := by
        refine (hdy.sub_const |y - s|).congr_of_eventuallyEq ?_
        filter_upwards [Ioi_mem_nhds hqgt] with r hr
        simp only [By]
        rw [sol.Aup_of_nonneg (by linarith [mem_Ioi.mp hr])]
      rw [hBy_deriv.deriv]
      have hq_gt : -s < q := lt_trans hp_mem hqI.1
      have hhq : h q = sol.A q s := by simp [h, hq_gt]
      have hnorm_nonneg : 0 ≤ ‖h q - h p‖ := norm_nonneg _
      by_cases hgood : h q ≤ h p + η
      · -- Good point: show `A y q > A q y`, so `f_tilde = 1`, hence `-f_tilde = -1`!
        have hBy_q_ge : sol.U s p - 2 * δ - δ ^ 2 < By q := by
          have h1 := abs_le.mp (sol.Aup_lip y b q)
          have h2 := abs_le.mp (sol.U_lip_snd s b p)
          have hqb : |b - q| ≤ δ := by rw [abs_of_nonneg (by linarith [hqI.2])]; linarith [hqI.1]
          have hbp : |b - p| = δ := abs_of_pos hδ_pos
          simp only [By] at hBy_b ⊢
          linarith
        have hδ2_lt : δ ^ 2 < η := by nlinarith
        have hBy_q_gt : h p + 2 * η < By q := by
          rw [hhp]
          have hη_eq : sol.U s p - sol.A p s = 4 * η := by ring
          linarith
        -- Since `q ∈ 𝒮` and `q + y > 0`, `|A q s - A q y| ≤ |s - y| = |y - s|`
        have hAq_lip : |sol.A q s - sol.A q y| ≤ |y - s| := by
          have h1 := sol.hA_lip_dist q s y (by linarith) (by linarith)
          rwa [abs_sub_comm s y] at h1
        have hAq_le : sol.A q y ≤ sol.A q s + |y - s| := by linarith [(abs_le.mp hAq_lip).1]
        have hAy_gt_Aq : sol.A q y < sol.A y q := by
          simp only [By] at hBy_q_gt
          rw [sol.Aup_of_nonneg (by linarith : 0 ≤ y + q)] at hBy_q_gt
          rw [hhq] at hgood
          linarith
        have hf1 : sol.f_tilde ((y + q) / 2) ((y - q) / 2) = 1 :=
          hsy.2.1 (sub_pos.mpr hAy_gt_Aq)
        rw [hf1]
        have : 0 ≤ (2 / η) * ‖h q - h p‖ := by positivity
        linarith
      · -- Bad point: `η < h q - h p ≤ ‖h q - h p‖`, so `(2 / η) * ‖h q - h p‖ ≥ 2`,
        -- while `-f_tilde ≤ 1 = -1 + 2`!
        push Not at hgood
        have hnorm_gt : η < ‖h q - h p‖ := by
          rw [Real.norm_eq_abs]
          exact lt_of_lt_of_le (by linarith) (le_abs_self _)
        have hf_bound : -sol.f_tilde ((y + q) / 2) ((y - q) / 2) ≤ 1 := by
          have := (abs_le.mp (sol.hf_bound ((y + q) / 2) ((y - q) / 2))).1
          linarith
        have h2le : 2 ≤ (2 / η) * ‖h q - h p‖ := by
          calc (2 : ℝ) = (2 / η) * η := by field_simp
            _ ≤ (2 / η) * ‖h q - h p‖ :=
              mul_le_mul_of_nonneg_left hnorm_gt.le (div_nonneg (by norm_num) hη.le)
        linarith
    -- Integrate `hpointwise` over `Ioc p b`
    have hint_By : IntegrableOn (deriv By) (Ioc p b) volume :=
      (intervalIntegrable_iff_integrableOn_Ioc_of_le hpb.le).mp hBy_ac.intervalIntegrable_deriv
    have hint_h : IntegrableOn (fun q => ‖h q - h p‖) (Ioc p b) volume := by
      have h1 : IntegrableOn (fun q => h q - h p) (Icc p b) volume :=
        (hloc.integrableOn_isCompact isCompact_Icc).sub
          (integrableOn_const (hs := measure_Icc_lt_top.ne))
      exact IntegrableOn.mono_set h1.norm Ioc_subset_Icc_self
    have hint_rhs : IntegrableOn (fun q => -1 + (2 / η) * ‖h q - h p‖) (Ioc p b) volume :=
      (integrableOn_const (hs := measure_Ioc_lt_top.ne)).add (hint_h.const_mul (2 / η))
    have hint_le : ∫ q in Ioc p b, deriv By q ≤ ∫ q in Ioc p b, (-1 + (2 / η) * ‖h q - h p‖) :=
      integral_mono_ae hint_By hint_rhs hpointwise
    rw [intervalIntegral.integral_of_le hpb.le] at hftc
    rw [hftc] at hint_le
    rw [integral_add (integrableOn_const (hs := measure_Ioc_lt_top.ne)) (hint_h.const_mul (2 / η)),
      integral_const, integral_const_mul, smul_eq_mul, Measure.real_def,
      Measure.restrict_apply_univ, Real.volume_Ioc, ENNReal.toReal_ofReal hδ_pos.le] at hint_le
    -- Relate `∫ q in Ioc p b, ‖h q - h p‖` to the average `⨍ q in Icc p b, ‖h q - h p‖`
    have havg_eq : ∫ q in Ioc p b, ‖h q - h p‖ = δ * ⨍ q in Icc p b, ‖h q - h p‖ ∂volume := by
      rw [← integral_Icc_eq_integral_Ioc, setAverage_eq, smul_eq_mul, Measure.real_def,
        Real.volume_Icc, ENNReal.toReal_ofReal hδ_pos.le]
      field_simp
    rw [havg_eq] at hint_le
    have hmul_leb : (2 / η) * (δ * ⨍ q in Icc p b, ‖h q - h p‖ ∂volume) < δ * (ε / 3) := by
      have h1 : (2 / η) * (δ * ⨍ q in Icc p b, ‖h q - h p‖ ∂volume) <
          (2 / η) * (δ * (η * (ε / 6))) := by
        apply mul_lt_mul_of_pos_left _ (by positivity)
        exact mul_lt_mul_of_pos_left hleb_b hδ_pos
      have h2 : (2 / η) * (δ * (η * (ε / 6))) = δ * (ε / 3) := by field_simp; ring
      linarith
    -- Now `U s b - U s p < δ^2 + By b - By p ≤ δ^2 - δ + δ * (ε / 3)`
    have hU_diff : sol.U s b - sol.U s p < δ ^ 2 - δ + δ * (ε / 3) := by linarith
    -- Divide by `δ > 0`: `slope (U s) p b = (U s b - U s p) / δ < δ - 1 + ε / 3 < -1 + 2ε/3`
    have hslope_ub : slope (sol.U s) p b < -1 + 2 * (ε / 3) := by
      rw [slope_def_field]
      have h1 : (sol.U s b - sol.U s p) / δ < (δ ^ 2 - δ + δ * (ε / 3)) / δ :=
        div_lt_div_of_pos_right hU_diff hδ_pos
      have h2 : (δ ^ 2 - δ + δ * (ε / 3)) / δ = δ - 1 + ε / 3 := by field_simp
      linarith
    linarith
  have hd_eq : d = -1 := le_antisymm hd_le hd_ge
  rwa [hd_eq] at hd

/-- **Lemma 5 (Lower Envelope Speed)**: for every fixed `s ∈ ℝ` and a.e. `p > -s`,
    `V(s, p) < A(p, s) → HasDerivAt (V s) 1 p`. This is the statement on `U` for `-u`. -/
theorem envelope_speeds_V (s : ℝ) :
    ∀ᵐ p ∂(volume.restrict (Ioi (-s))),
      sol.V s p < sol.A p s → HasDerivAt (sol.V s) 1 p := by
  filter_upwards [sol.neg.envelope_speeds_U s] with p hp hlt
  have h := hp (by rw [neg_A]; rw [V_eq_neg] at hlt; linarith)
  have hV : sol.V s = fun q => -sol.neg.U s q := funext fun q => sol.V_eq_neg s q
  rw [hV]
  have h2 := h.neg
  rw [neg_neg] at h2
  exact h2

/-! ## Section 2: Lemma 6 (Envelope Symmetry on `{s + p ≥ 0}`) -/

/-- On the initial line the envelope is symmetric. -/
lemma U_initial_symm (s : ℝ) : sol.U s (-s) = sol.U (-s) s := by
  have h := sol.U_initial (-s)
  rw [neg_neg] at h
  rw [sol.U_initial s, h]

/-- One-sided inequality `U(s, p) ≤ U(p, s)` on `{s + p ≥ 0}`, started on the initial line. -/
lemma envelope_symmetry_U_le {s p : ℝ} (hdom : 0 ≤ s + p) : sol.U s p ≤ sol.U p s := by
  have hq_le : -s ≤ p := by linarith
  let g : ℝ → ℝ := fun r => sol.U s r - sol.U r s
  have hlip_g : LipschitzOnWith 2 g (Icc (-s) p) := by
    refine LipschitzOnWith.of_dist_le_mul fun r1 _ r2 _ => ?_
    simp only [NNReal.coe_ofNat, Real.dist_eq, g]
    have h1 := sol.U_lip_snd s r1 r2
    have h2 := sol.U_lip_fst s r1 r2
    rw [abs_le] at h1 h2 ⊢
    constructor <;> linarith [h1.1, h1.2, h2.1, h2.2]
  have hpos_le : max (g p) 0 ≤ max (g (-s)) 0 := by
    apply lip_pos_part_le_of_ae_deriv_nonpos_on_pos hq_le hlip_g
    have hsub : Ioo (-s) p ⊆ Ioi (-s) := fun r hr => hr.1
    have hsp_ae := ae_restrict_of_ae_restrict_of_subset hsub (sol.envelope_speeds_U s)
    -- `r ↦ U r s` is differentiable a.e.
    have hlip_fst : LipschitzOnWith 1 (fun r => sol.U r s) (Ioo (-s) p) := by
      refine LipschitzOnWith.of_dist_le_mul fun r1 _ r2 _ => ?_
      simp only [NNReal.coe_one, one_mul, Real.dist_eq]
      exact sol.U_lip_fst s r1 r2
    have hdiff_fst : ∀ᵐ r ∂(volume.restrict (Ioo (-s) p)),
        DifferentiableAt ℝ (fun r => sol.U r s) r := by
      filter_upwards [hlip_fst.ae_differentiableWithinAt measurableSet_Ioo,
        ae_restrict_mem measurableSet_Ioo] with r hdw hr
      exact hdw.differentiableAt (isOpen_Ioo.mem_nhds hr)
    filter_upwards [hsp_ae, hdiff_fst, ae_restrict_of_ae sol.hS_ae,
      ae_restrict_mem measurableSet_Ioo] with r hspd hdf hrS hrI hpos d hd
    have hArs : sol.A r s ≤ sol.U r s := (sol.V_le_A_le_U hrS (by linarith [hrI.1])).2
    have hUgtA : sol.A r s < sol.U s r := by simp only [g] at hpos; linarith
    have hU2 : HasDerivAt (sol.U s) (-1) r := hspd hUgtA
    have hU1_abs : |deriv (fun r => sol.U r s) r| ≤ 1 :=
      abs_deriv_le_one_of_lip isOpen_univ (mem_univ r) (fun x _ y _ => sol.U_lip_fst s x y)
        hdf.hasDerivAt
    have hdg : HasDerivAt g (-1 - deriv (fun r => sol.U r s) r) r := hU2.sub hdf.hasDerivAt
    rw [hd.unique hdg]
    linarith [(abs_le.mp hU1_abs).1]
  have hgq : g (-s) = 0 := sub_eq_zero.mpr (sol.U_initial_symm s)
  rw [hgq, max_self] at hpos_le
  have hgp_le : g p ≤ 0 := (le_max_left _ _).trans hpos_le
  simp only [g] at hgp_le
  linarith

/-- **Lemma 6 (Symmetry of `U` on `{s + p ≥ 0}`)**: `U(s, p) = U(p, s)`. -/
theorem envelope_symmetry_U {s p : ℝ} (hdom : 0 ≤ s + p) : sol.U s p = sol.U p s :=
  le_antisymm (sol.envelope_symmetry_U_le hdom) (sol.envelope_symmetry_U_le (by linarith))

/-- **Lemma 6 (Symmetry of `V` on `{s + p ≥ 0}`)**: `V(s, p) = V(p, s)`. -/
theorem envelope_symmetry_V {s p : ℝ} (hdom : 0 ≤ s + p) : sol.V s p = sol.V p s := by
  rw [V_eq_neg, V_eq_neg, sol.neg.envelope_symmetry_U hdom]

/-- Symmetry of `W = U - V` on `{s + p ≥ 0}`. -/
lemma W_symm {s p : ℝ} (hdom : 0 ≤ s + p) : sol.W s p = sol.W p s := by
  unfold W
  rw [sol.envelope_symmetry_U hdom, sol.envelope_symmetry_V hdom]

/-- `W` is antitone in its first variable `s` on `[-p, ∞)`. -/
lemma W_antitone_fst {p : ℝ} : AntitoneOn (fun s => sol.W s p) (Ici (-p)) := by
  intro s1 hs1 s2 hs2 hs12
  simp only [mem_Ici] at hs1 hs2
  dsimp only
  rw [sol.W_symm (s := s2) (p := p) (by linarith), sol.W_symm (s := s1) (p := p) (by linarith)]
  exact sol.W_antitone_snd hs1 hs2 hs12

end CharacteristicSolution

end StringStopping
