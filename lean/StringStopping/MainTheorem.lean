import StringStopping.GapDecay

/-!
# Physics Commons PC-90986: Theorem 1 over `ℝ`

- `ae_comp_charAffine`: null-set preservation of `(t, x) ↦ (t + m + x, t - m - x)`;
- `diagonal_collapse`: `W(ω + m, ω - m) = 0` at `ω = osc(P₀)`, for `m = 0` (`x = 0`) and `m = L`
  (`x = L`), via 2D Rademacher + Lemma 7, Fubini and `L1_translation_tendsto_zero`;
- **Theorem 1** (`explicit_stopping_time_upper_bound`): for `x ∈ (0, L)` and
  `t ≥ osc(P₀) + min(x, L - x)`, in particular for `t ≥ osc(P₀) + L/2`, `W(t + x, t - x) = 0` and
  (for a.e. `(t, x)`) `A(t + x, t - x) = A(t - x, t + x)`; and the bound chain eq. `(3)`;
- **Proposition 8**, arithmetic only (`proposition8_recursion`, `proposition8_excess`).
-/

open MeasureTheory Set Filter Topology

namespace StringStopping

/-! ## Section 1: Null-Set Preservation of `(t, x) ↦ (t + m + x, t - m - x)` -/

/-- The invertible linear map `E(t, x) = (t + x, t - x)` on `ℝ × ℝ`. -/
noncomputable def charLinearEquiv : (ℝ × ℝ) ≃ₗ[ℝ] (ℝ × ℝ) :=
  { toFun := fun p => (p.1 + p.2, p.1 - p.2)
    invFun := fun q => ((q.1 + q.2) / 2, (q.1 - q.2) / 2)
    left_inv := fun ⟨t, x⟩ => by ext <;> dsimp <;> ring
    right_inv := fun ⟨s, p⟩ => by ext <;> dsimp <;> ring
    map_add' := fun ⟨t1, x1⟩ ⟨t2, x2⟩ => by ext <;> dsimp <;> ring
    map_smul' := fun c ⟨t, x⟩ => by ext <;> dsimp <;> ring }

/-- `Φ_m(t, x) = (t + m + x, t - m - x)` preserves 2D Lebesgue null sets. -/
lemma ae_comp_charAffine (m : ℝ) {P : ℝ × ℝ → Prop}
    (hP : ∀ᵐ z ∂((volume : Measure ℝ).prod volume), P z) :
    ∀ᵐ w : ℝ × ℝ ∂((volume : Measure ℝ).prod volume), P (w.1 + m + w.2, w.1 - m - w.2) := by
  have htrans : MeasurePreserving (fun z : ℝ × ℝ => z + (m, -m))
      ((volume : Measure ℝ).prod volume) ((volume : Measure ℝ).prod volume) :=
    measurePreserving_add_right ((volume : Measure ℝ).prod volume) (m, -m)
  have hP1 : ∀ᵐ z ∂((volume : Measure ℝ).prod volume), P (z + (m, -m)) :=
    htrans.quasiMeasurePreserving.ae hP
  rw [ae_iff] at hP1 ⊢
  have hpre : { w : ℝ × ℝ | ¬ P (w.1 + m + w.2, w.1 - m - w.2) } =
      charLinearEquiv ⁻¹' { z : ℝ × ℝ | ¬ P (z + (m, -m)) } := by
    ext ⟨t, x⟩
    simp only [mem_setOf_eq, mem_preimage, charLinearEquiv, LinearEquiv.coe_mk,
      LinearMap.coe_mk, AddHom.coe_mk, Prod.mk_add_mk]
    have h1 : t + m + x = t + x + m := by ring
    have h2 : t - m - x = t - x + -m := by ring
    rw [h1, h2]
  rw [hpre]
  have h1 := Measure.addHaar_preimage_linearEquiv ((volume : Measure ℝ).prod volume) charLinearEquiv
    { z : ℝ × ℝ | ¬ P (z + (m, -m)) }
  rw [h1, hP1, mul_zero]

namespace CharacteristicSolution

variable {L : ℝ} {hL : 0 < L} (sol : CharacteristicSolution L hL)

/-! ## Section 2: Unified Diagonal Collapse (`W(s_* + m, s_* - m) = 0`) -/

/-- **Unified Diagonal Collapse**:
    For `s_* := Δ / 2 = osc(P₀)` and any shift `m` with `2m = km * P`
    (in particular `m = 0` with `km = 0` and `m = L` with `km = 1`),
    `W(s_* + m, s_* - m) = 0`. -/
theorem diagonal_collapse {m : ℝ} {km : ℤ}
    (hm : 2 * m = (km : ℝ) * sol.P) :
    let s_star := sol.Δ / 2
    sol.W (s_star + m) (s_star - m) = 0 := by
  intro s_star
  have hW_nonneg : 0 ≤ sol.W (s_star + m) (s_star - m) := by
    have hb := sol.envelope_bounds (s := s_star + m) (p := s_star - m)
      (by dsimp only [s_star]; linarith [sol.hP_pos, sol.hΔ_nonneg])
    unfold W; linarith [hb.2.1]
  by_contra hne
  have hpos : 0 < sol.W (s_star + m) (s_star - m) := lt_of_le_of_ne hW_nonneg (Ne.symm hne)
  have hΔ_pos : 0 < sol.Δ := by
    have hb := sol.envelope_bounds (s := s_star + m) (p := s_star - m)
      (by dsimp only [s_star]; linarith [sol.hP_pos, sol.hΔ_nonneg])
    unfold W at hpos; unfold Δ; linarith [hb.1, hb.2.2]
  have ht0_lt : 0 < s_star := by dsimp only [s_star]; linarith
  -- Apply Lemma 7 (`gap_decay_outside_B`) on `Q := Ioo (m) (s_star + m) ×ˢ Ioo (-m) (s_star - m)`
  let Q : Set (ℝ × ℝ) := Ioo (m) (s_star + m) ×ˢ Ioo (-m) (s_star - m)
  let SV : Set ℝ := { s ∈ Ioo (m) (s_star + m) ∩ sol.S | sol.A s (s_star - m) = sol.V s (s_star - m) }
  let SU : Set ℝ := { s ∈ Ioo (m) (s_star + m) ∩ sol.S | sol.A s (s_star - m) = sol.U s (s_star - m) }
  let B : Set (ℝ × ℝ) := { z : ℝ × ℝ | (z.1 ∈ SV ∧ z.2 + 2 * m ∈ SU) ∨ (z.1 ∈ SU ∧ z.2 + 2 * m ∈ SV) }
  have hQ_meas : MeasurableSet Q := measurableSet_Ioo.prod measurableSet_Ioo
  have hSV_meas : MeasurableSet SV := by
    have hA : Measurable (fun s => sol.A s (s_star - m)) :=
      sol.hA_meas.comp (measurable_id.prodMk measurable_const)
    have hV : Measurable (fun s => sol.V s (s_star - m)) :=
      (LipschitzWith.of_dist_le_mul (K := 1) fun x y => by
        simpa [Real.dist_eq] using sol.V_lip_fst (s_star - m) x y).continuous.measurable
    exact (measurableSet_Ioo.inter sol.hS_meas).inter (measurableSet_eq_fun hA hV)
  have hSU_meas : MeasurableSet SU := by
    have hA : Measurable (fun s => sol.A s (s_star - m)) :=
      sol.hA_meas.comp (measurable_id.prodMk measurable_const)
    have hU : Measurable (fun s => sol.U s (s_star - m)) :=
      (LipschitzWith.of_dist_le_mul (K := 1) fun x y => by
        simpa [Real.dist_eq] using sol.U_lip_fst (s_star - m) x y).continuous.measurable
    exact (measurableSet_Ioo.inter sol.hS_meas).inter (measurableSet_eq_fun hA hU)
  have hdisj : Disjoint SV SU := by
    rw [Set.disjoint_left]
    intro s hsV hsU
    have hsV1 : m < s ∧ s < sol.Δ / 2 + m := hsV.1.1
    have h1 : sol.W (s_star + m) (s_star - m) ≤ sol.W s (s_star - m) :=
      sol.W_antitone_fst
        (by show -(s_star - m) ≤ s; dsimp only [s_star]; linarith [hsV1.1, hΔ_pos])
        (by show -(s_star - m) ≤ s_star + m; dsimp only [s_star]; linarith [hsV1.2, hΔ_pos])
        (by dsimp only [s_star]; exact hsV1.2.le)
    unfold W at h1 hpos; linarith [hsV.2, hsU.2]
  have hgap := sol.gap_decay_outside_B hm hpos
  -- Step 1: For any `0 < t1 < t2 < s_star`, prove `W(t2 + m, t2 - m) - W(t1 + m, t1 - m) ≤ -2 * (t2 - t1)`!
  have hdecay : ∀ t1 t2 : ℝ, 0 < t1 → t1 < t2 → t2 < s_star →
      sol.W (t2 + m) (t2 - m) - sol.W (t1 + m) (t1 - m) ≤ -2 * (t2 - t1) := by
    intro t1 t2 ht1 ht12 ht2
    -- Prove `≤ -2 * (t2 - t1) + ε` for every `ε > 0` by letting strip half-width `ℓ ↓ 0`
    refine le_of_forall_pos_le_add fun ε hε => ?_
    let fU : ℝ → ℝ := SU.indicator (fun _ => (1 : ℝ))
    let fV : ℝ → ℝ := SV.indicator (fun _ => (1 : ℝ))
    have hfU_int : Integrable fU volume := by
      have hfin : volume SU < ⊤ :=
        lt_of_le_of_lt (measure_mono fun s hs => hs.1.1) measure_Ioo_lt_top
      exact (integrableOn_const (hs := hfin.ne)).integrable_indicator hSU_meas
    have hfV_int : Integrable fV volume := by
      have hfin : volume SV < ⊤ :=
        lt_of_le_of_lt (measure_mono fun s hs => hs.1.1) measure_Ioo_lt_top
      exact (integrableOn_const (hs := hfin.ne)).integrable_indicator hSV_meas
    -- By `L1_translation_tendsto_zero`, pick small `ℓ > 0` where:
    -- (1) `ℓ < min (t1) (s_star - t2)` (so `[t1, t2] × [-ℓ, ℓ]` maps into `Q`),
    -- (2) `8 * ℓ < ε / 2` (so `|K_ℓ(t) - W(t + m, t - m)| ≤ 4 * ℓ < ε / 4`),
    -- (3) for all `|x| < ℓ`, `∫ |fU(t + 2x) - fU(t)| + ∫ |fV(t + 2x) - fV(t)| < ε / 4`.
    have hLU := L1_translation_tendsto_zero hfU_int
    have hLV := L1_translation_tendsto_zero hfV_int
    have hsum_tend : Tendsto (fun x : ℝ =>
        (∫ t : ℝ, |fU (t + 2 * x) - fU t| ∂volume) +
        (∫ t : ℝ, |fV (t + 2 * x) - fV t| ∂volume)) (𝓝 0) (𝓝 0) := by
      have h2x : Tendsto (fun x : ℝ => (2 : ℝ) * x) (𝓝 0) (𝓝 0) := by
        have hc : Continuous (fun x : ℝ => (2 : ℝ) * x) := continuous_const.mul continuous_id
        simpa using hc.tendsto (0 : ℝ)
      simpa using (hLU.comp h2x).add (hLV.comp h2x)
    rw [Metric.tendsto_nhds] at hsum_tend
    have hε4 : 0 < ε / 4 := by linarith
    rcases Metric.eventually_nhds_iff.mp (hsum_tend (ε / 4) hε4) with ⟨δL1, hδL1_pos, hδL1⟩
    let M0 : ℝ := min (min (t1) (s_star - t2)) (min (ε / 16) δL1)
    let ℓ : ℝ := M0 / 2
    have hM0_pos : 0 < M0 :=
      lt_min (lt_min (by linarith) (by linarith)) (lt_min (by linarith) hδL1_pos)
    have hℓ_pos : 0 < ℓ := by dsimp only [ℓ]; linarith
    have h2ℓ : 2 * ℓ = M0 := by dsimp only [ℓ]; ring
    have hℓ_t1 : ℓ < t1 := by
      have : M0 ≤ t1 := le_trans (min_le_left _ _) (min_le_left _ _)
      linarith
    have hℓ_t2 : ℓ < s_star - t2 := by
      have : M0 ≤ s_star - t2 := le_trans (min_le_left _ _) (min_le_right _ _)
      linarith
    have hℓ_ε : 8 * ℓ ≤ ε / 2 := by
      have : M0 ≤ ε / 16 := le_trans (min_le_right _ _) (min_le_left _ _)
      linarith
    have hℓ_δ : ℓ < δL1 := by
      have : M0 ≤ δL1 := le_trans (min_le_right _ _) (min_le_right _ _)
      linarith
    -- Pull back Lemma 7 to `(t, x) ∈ Ioo t1 t2 ×ˢ Ioo (-ℓ) ℓ` via `ae_comp_charAffine`!
    have hgap_pull : ∀ᵐ w : ℝ × ℝ ∂((volume : Measure ℝ).prod volume),
        (w.1 + m + w.2, w.1 - m - w.2) ∈ Q →
        DifferentiableAt ℝ (Function.uncurry sol.W) (w.1 + m + w.2, w.1 - m - w.2) ∧
        ((w.1 + m + w.2, w.1 - m - w.2) ∉ B →
          fderiv ℝ (Function.uncurry sol.W) (w.1 + m + w.2, w.1 - m - w.2) (1, 0) +
          fderiv ℝ (Function.uncurry sol.W) (w.1 + m + w.2, w.1 - m - w.2) (0, 1) ≤ -2) :=
      ae_comp_charAffine m ((ae_restrict_iff' hQ_meas).mp hgap)
    -- Slice by `x ∈ Ioo (-ℓ) ℓ` using `Measure.ae_ae_of_ae_prod` (after swapping `(t, x)` to `(x, t)`)!
    have hgap_swap : ∀ᵐ p : ℝ × ℝ ∂((volume : Measure ℝ).prod volume),
        (p.2 + m + p.1, p.2 - m - p.1) ∈ Q →
        DifferentiableAt ℝ (Function.uncurry sol.W) (p.2 + m + p.1, p.2 - m - p.1) ∧
        ((p.2 + m + p.1, p.2 - m - p.1) ∉ B →
          fderiv ℝ (Function.uncurry sol.W) (p.2 + m + p.1, p.2 - m - p.1) (1, 0) +
          fderiv ℝ (Function.uncurry sol.W) (p.2 + m + p.1, p.2 - m - p.1) (0, 1) ≤ -2) :=
      (Measure.measurePreserving_swap (μ := (volume : Measure ℝ))
        (ν := (volume : Measure ℝ))).quasiMeasurePreserving.ae hgap_pull
    have hgap_slice := Measure.ae_ae_of_ae_prod hgap_swap
    -- For a.e. `x ∈ Ioo (-ℓ) ℓ`, FTC in `t ∈ [t1, t2]` gives:
    -- `W(t2 + m + x, t2 - m - x) - W(t1 + m + x, t1 - m - x) ≤ -2 * (t2 - t1) + 2 * (∫ |fU(t+2x)-fU(t)| + ∫ |fV(t+2x)-fV(t)|)`!
    have hslice_bound : ∀ᵐ x ∂(volume.restrict (Ioo (-ℓ) ℓ)),
        sol.W (t2 + m + x) (t2 - m - x) - sol.W (t1 + m + x) (t1 - m - x) ≤
        -2 * (t2 - t1) + ε / 2 := by
      rw [ae_restrict_iff' measurableSet_Ioo]
      filter_upwards [hgap_slice] with x hx hxI
      have hxm : |x| < ℓ := abs_lt.mpr hxI
      let gx : ℝ → ℝ := fun t => sol.W (t + m + x) (t - m - x)
      -- `gx` is `4`-Lipschitz on `[t1, t2]`, hence `AbsolutelyContinuousOnInterval`
      have hgx_lip : LipschitzOnWith 4 gx (Icc t1 t2) := by
        refine LipschitzOnWith.of_dist_le_mul fun a ha b hb => ?_
        have hWlip := sol.W_lipschitzOn_rect (a := m) (b := s_star + m)
          (c := -m) (d := s_star - m)
        have haQ : (a + m + x, a - m - x) ∈ Q :=
          ⟨⟨by linarith [ha.1, hxI.1], by linarith [ha.2, hxI.2]⟩,
           ⟨by linarith [ha.1, hxI.2], by linarith [ha.2, hxI.1]⟩⟩
        have hbQ : (b + m + x, b - m - x) ∈ Q :=
          ⟨⟨by linarith [hb.1, hxI.1], by linarith [hb.2, hxI.2]⟩,
           ⟨by linarith [hb.1, hxI.2], by linarith [hb.2, hxI.1]⟩⟩
        have hd := hWlip.dist_le_mul _ haQ _ hbQ
        have hdist_eq : dist (a + m + x, a - m - x) (b + m + x, b - m - x) = dist a b := by
          rw [Prod.dist_eq, Real.dist_eq, Real.dist_eq, Real.dist_eq]
          have h1 : a + m + x - (b + m + x) = a - b := by ring
          have h2 : a - m - x - (b - m - x) = a - b := by ring
          rw [h1, h2, max_self]
        simpa [gx, Function.uncurry, hdist_eq] using hd
      have hgx_ac : AbsolutelyContinuousOnInterval gx t1 t2 := by
        rw [← uIcc_of_le ht12.le] at hgx_lip
        exact hgx_lip.absolutelyContinuousOnInterval
      have hftc : ∫ t in Ioc t1 t2, deriv gx t = gx t2 - gx t1 := by
        rw [← intervalIntegral.integral_of_le ht12.le]
        exact hgx_ac.integral_deriv_eq_sub
      -- Pointwise bound: for a.e. `t ∈ Ioc t1 t2`,
      -- `deriv gx t ≤ -2 + 2 * (|fU (t + m - x) - fU (t + m + x)| + |fV (t + m - x) - fV (t + m + x)|)`!
      have hpt_t : ∀ᵐ t ∂(volume.restrict (Ioc t1 t2)),
          deriv gx t ≤ -2 + 2 * (|fU (t + m - x) - fU (t + m + x)| +
                                 |fV (t + m - x) - fV (t + m + x)|) := by
        rw [ae_restrict_iff' measurableSet_Ioc]
        filter_upwards [hx, compl_mem_ae_iff.mpr (measure_singleton t2)] with t ht hnt2 htIoc
        have htIoo : t ∈ Ioo t1 t2 := ⟨htIoc.1, lt_of_le_of_ne htIoc.2 hnt2⟩
        have htQ : (t + m + x, t - m - x) ∈ Q :=
          ⟨⟨by linarith [htIoo.1, hxI.1], by linarith [htIoo.2, hxI.2]⟩,
           ⟨by linarith [htIoo.1, hxI.2], by linarith [htIoo.2, hxI.1]⟩⟩
        rcases ht htQ with ⟨hWdiff, hnotB⟩
        -- Chain rule: `HasDerivAt gx (fderiv W (t+m+x, t-m-x) (1, 1)) t`
        have hcurve : HasDerivAt (fun r : ℝ => (r + m + x, r - m - x)) ((1 : ℝ), (1 : ℝ)) t := by
          have h1 : HasDerivAt (fun r : ℝ => r + m + x) 1 t :=
            ((hasDerivAt_id t).add_const m).add_const x
          have h2 : HasDerivAt (fun r : ℝ => r - m - x) 1 t :=
            ((hasDerivAt_id t).sub_const m).sub_const x
          exact h1.prodMk h2
        have hdgx : HasDerivAt gx (fderiv ℝ (Function.uncurry sol.W) (t + m + x, t - m - x) (1, 1)) t := by
          simpa [gx, Function.comp_def, Function.uncurry] using
            hWdiff.hasFDerivAt.comp_hasDerivAt t hcurve
        have hlin_add : fderiv ℝ (Function.uncurry sol.W) (t + m + x, t - m - x) (1, 1) =
            fderiv ℝ (Function.uncurry sol.W) (t + m + x, t - m - x) (1, 0) +
            fderiv ℝ (Function.uncurry sol.W) (t + m + x, t - m - x) (0, 1) := by
          have h11 : ((1 : ℝ), (1 : ℝ)) = ((1 : ℝ), (0 : ℝ)) + ((0 : ℝ), (1 : ℝ)) := by ext <;> norm_num
          rw [h11, map_add]
        rw [hdgx.deriv, hlin_add]
        -- Also `deriv gx t ≤ 0` everywhere it exists (since `gx` is antitone on `[t1, t2]`!)
        have hgx_anti : deriv gx t ≤ 0 := by
          have htQ1 : m < t + m + x := htQ.1.1
          have htQ2 : -m < t - m - x := htQ.2.1
          have hlim : ∀ᶠ r in 𝓝[>] t, slope gx t r ≤ 0 := by
            filter_upwards [nhdsWithin_le_nhds (isOpen_Ioo.mem_nhds htIoo), self_mem_nhdsWithin] with r hr hrgt
            rw [slope_def_field]
            have h1 : sol.W (r + m + x) (r - m - x) ≤ sol.W (r + m + x) (t - m - x) :=
              sol.W_antitone_snd
                (by show -(r + m + x) ≤ t - m - x; linarith [htQ1, htQ2, mem_Ioi.mp hrgt])
                (by show -(r + m + x) ≤ r - m - x; linarith [htQ1, htQ2, mem_Ioi.mp hrgt])
                (by linarith [mem_Ioi.mp hrgt])
            have h2 : sol.W (r + m + x) (t - m - x) ≤ sol.W (t + m + x) (t - m - x) :=
              sol.W_antitone_fst
                (by show -(t - m - x) ≤ t + m + x; linarith [htQ1, htQ2])
                (by show -(t - m - x) ≤ r + m + x; linarith [htQ1, htQ2, mem_Ioi.mp hrgt])
                (by linarith [mem_Ioi.mp hrgt])
            exact div_nonpos_of_nonpos_of_nonneg (by simp only [gx]; linarith)
              (sub_nonneg.mpr (mem_Ioi.mp hrgt).le)
          have htend : Tendsto (slope gx t) (𝓝[>] t) (𝓝 (deriv gx t)) :=
            (hasDerivAt_iff_tendsto_slope.mp (by rwa [hdgx.deriv])).mono_left
              (nhdsWithin_mono t fun _ h => ne_of_gt h)
          exact le_of_tendsto htend hlim
        rw [hdgx.deriv, hlin_add] at hgx_anti
        by_cases hB : (t + m + x, t - m - x) ∈ B
        · -- In `B`: either `(t+m+x ∈ SV ∧ t+m-x ∈ SU)` or `(t+m+x ∈ SU ∧ t+m-x ∈ SV)`!
          -- In both cases, `|fU(t+m-x) - fU(t+m+x)| + |fV(t+m-x) - fV(t+m+x)| ≥ 1`, so RHS ≥ 0 ≥ LHS!
          rcases hB with ⟨h1, h2⟩ | ⟨h1, h2⟩
          · have h2' : t + m - x ∈ SU := by convert h2 using 1; ring
            have hnotU : t + m + x ∉ SU := fun hu => Set.disjoint_left.mp hdisj h1 hu
            have hdiffU : |fU (t + m - x) - fU (t + m + x)| = 1 := by
              simp [fU, Set.indicator_of_mem h2', Set.indicator_of_notMem hnotU]
            have hnnV : 0 ≤ |fV (t + m - x) - fV (t + m + x)| := abs_nonneg _
            linarith
          · have h2' : t + m - x ∈ SV := by convert h2 using 1; ring
            have hnotV : t + m + x ∉ SV := fun hv => Set.disjoint_left.mp hdisj hv h1
            have hdiffV : |fV (t + m - x) - fV (t + m + x)| = 1 := by
              simp [fV, Set.indicator_of_mem h2', Set.indicator_of_notMem hnotV]
            have hnnU : 0 ≤ |fU (t + m - x) - fU (t + m + x)| := abs_nonneg _
            linarith
        · have hle := hnotB hB
          have hnnU : 0 ≤ |fU (t + m - x) - fU (t + m + x)| := abs_nonneg _
          have hnnV : 0 ≤ |fV (t + m - x) - fV (t + m + x)| := abs_nonneg _
          linarith
      -- Integrate `hpt_t` over `Ioc t1 t2`
      have hint_gx : IntegrableOn (deriv gx) (Ioc t1 t2) volume :=
        (intervalIntegrable_iff_integrableOn_Ioc_of_le ht12.le).mp hgx_ac.intervalIntegrable_deriv
      have hint_U_full : Integrable (fun t => |fU (t + m - x) - fU (t + m + x)|) volume := by
        have h1 : Integrable (fun t => fU (t + (m - x))) volume := hfU_int.comp_add_right (m - x)
        have h2 : Integrable (fun t => fU (t + (m + x))) volume := hfU_int.comp_add_right (m + x)
        simpa [add_sub_assoc, add_assoc] using (h1.sub h2).norm
      have hint_V_full : Integrable (fun t => |fV (t + m - x) - fV (t + m + x)|) volume := by
        have h1 : Integrable (fun t => fV (t + (m - x))) volume := hfV_int.comp_add_right (m - x)
        have h2 : Integrable (fun t => fV (t + (m + x))) volume := hfV_int.comp_add_right (m + x)
        simpa [add_sub_assoc, add_assoc] using (h1.sub h2).norm
      have hint_UV : Integrable (fun t => |fU (t + m - x) - fU (t + m + x)| +
          |fV (t + m - x) - fV (t + m + x)|) volume := hint_U_full.add hint_V_full
      have hint_rhs : IntegrableOn (fun t => -2 + 2 * (|fU (t + m - x) - fU (t + m + x)| +
          |fV (t + m - x) - fV (t + m + x)|)) (Ioc t1 t2) volume :=
        (integrableOn_const (hs := measure_Ioc_lt_top.ne)).add (hint_UV.integrableOn.const_mul 2)
      have hint_le := integral_mono_ae hint_gx hint_rhs hpt_t
      rw [hftc] at hint_le
      have hrhs_eq : ∫ t in Ioc t1 t2, (-2 + 2 * (|fU (t + m - x) - fU (t + m + x)| +
          |fV (t + m - x) - fV (t + m + x)|)) =
          (t2 - t1) * (-2) + 2 * ∫ t in Ioc t1 t2, (|fU (t + m - x) - fU (t + m + x)| +
          |fV (t + m - x) - fV (t + m + x)|) := by
        rw [integral_add (integrableOn_const (hs := measure_Ioc_lt_top.ne))
          (hint_UV.integrableOn.const_mul 2),
          integral_const, integral_const_mul, smul_eq_mul, Measure.real_def,
          Measure.restrict_apply_univ, Real.volume_Ioc, ENNReal.toReal_ofReal (sub_nonneg.mpr ht12.le)]
      rw [hrhs_eq] at hint_le
      -- Extend the nonnegative integrand from `Ioc t1 t2` to all of `ℝ` and shift by `m + x`
      have hset_le : ∫ t in Ioc t1 t2, (|fU (t + m - x) - fU (t + m + x)| +
          |fV (t + m - x) - fV (t + m + x)|) ≤
          (∫ t : ℝ, |fU (t + 2 * (-x)) - fU t| ∂volume) +
          (∫ t : ℝ, |fV (t + 2 * (-x)) - fV t| ∂volume) := by
        have h1 := setIntegral_le_integral (s := Ioc t1 t2) hint_UV
          (Filter.Eventually.of_forall fun _ => add_nonneg (abs_nonneg _) (abs_nonneg _))
        rw [integral_add hint_U_full hint_V_full] at h1
        have hshU : ∫ t : ℝ, |fU (t + m - x) - fU (t + m + x)| =
            ∫ t : ℝ, |fU (t + 2 * (-x)) - fU t| := by
          have heq : (fun t : ℝ => |fU (t + m - x) - fU (t + m + x)|) =
              fun t : ℝ => |fU ((t + (m + x)) + 2 * (-x)) - fU (t + (m + x))| := by
            funext t; congr 2 <;> ring_nf
          rw [heq]
          exact integral_add_right_eq_self (μ := volume) (fun t => |fU (t + 2 * (-x)) - fU t|) (m + x)
        have hshV : ∫ t : ℝ, |fV (t + m - x) - fV (t + m + x)| =
            ∫ t : ℝ, |fV (t + 2 * (-x)) - fV t| := by
          have heq : (fun t : ℝ => |fV (t + m - x) - fV (t + m + x)|) =
              fun t : ℝ => |fV ((t + (m + x)) + 2 * (-x)) - fV (t + (m + x))| := by
            funext t; congr 2 <;> ring_nf
          rw [heq]
          exact integral_add_right_eq_self (μ := volume) (fun t => |fV (t + 2 * (-x)) - fV t|) (m + x)
        linarith
      -- Apply `hδL1` at `-x` (since `|-x| = |x| < ℓ < δL1`)!
      have hnegx_lt : dist (-x) (0 : ℝ) < δL1 := by
        rw [Real.dist_eq, sub_zero, abs_neg]; linarith
      have hL1_small := hδL1 hnegx_lt
      rw [Real.dist_eq, sub_zero, abs_of_nonneg (add_nonneg
        (integral_nonneg fun _ => abs_nonneg _) (integral_nonneg fun _ => abs_nonneg _))] at hL1_small
      simp only [gx] at hint_le
      linarith
    -- Since `Ioo (-ℓ) ℓ` has positive measure, `hslice_bound` holds at SOME `x ∈ Ioo (-ℓ) ℓ`!
    -- (Even simpler than averaging `K_ℓ`! Just pick ONE good `x ∈ Ioo (-ℓ) ℓ` where `|x| < ℓ`!)
    have hex_x : ∃ x ∈ Ioo (-ℓ) ℓ,
        sol.W (t2 + m + x) (t2 - m - x) - sol.W (t1 + m + x) (t1 - m - x) ≤
        -2 * (t2 - t1) + ε / 2 := by
      have hpos_vol : volume (Ioo (-ℓ) ℓ) ≠ 0 := by
        rw [Real.volume_Ioo]
        exact (ENNReal.ofReal_pos.mpr (by linarith)).ne'
      have : (ae (volume.restrict (Ioo (-ℓ) ℓ))).NeBot :=
        ae_neBot.mpr (by rw [ne_eq, Measure.restrict_eq_zero]; exact hpos_vol)
      rcases (hslice_bound.and (ae_restrict_mem measurableSet_Ioo)).exists with ⟨x, h1, h2⟩
      exact ⟨x, h2, h1⟩
    rcases hex_x with ⟨x, hxI, hbound_x⟩
    -- Compare `W(t + m + x, t - m - x)` to `W(t + m, t - m)` using `W_lipschitzOn_rect` (`|x| < ℓ`, error `≤ 4 * ℓ` each)!
    have hWlip := sol.W_lipschitzOn_rect (a := m) (b := s_star + m)
      (c := -m) (d := s_star - m)
    have hd2 : |sol.W (t2 + m + x) (t2 - m - x) - sol.W (t2 + m) (t2 - m)| ≤ 4 * ℓ := by
      have h1 := hWlip.dist_le_mul (t2 + m + x, t2 - m - x)
        ⟨⟨by linarith [hxI.1], by linarith [hxI.2]⟩, ⟨by linarith [hxI.2], by linarith [hxI.1]⟩⟩
        (t2 + m, t2 - m)
        ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩
      have hdist : dist (t2 + m + x, t2 - m - x) (t2 + m, t2 - m) ≤ ℓ := by
        rw [Prod.dist_eq, Real.dist_eq, Real.dist_eq]
        have : t2 + m + x - (t2 + m) = x := by ring
        have : t2 - m - x - (t2 - m) = -x := by ring
        rw [‹t2 + m + x - (t2 + m) = x›, ‹t2 - m - x - (t2 - m) = -x›, abs_neg, max_self]
        exact (abs_lt.mpr hxI).le
      simp only [NNReal.coe_ofNat, Function.uncurry, Real.dist_eq] at h1
      linarith
    have hd1 : |sol.W (t1 + m + x) (t1 - m - x) - sol.W (t1 + m) (t1 - m)| ≤ 4 * ℓ := by
      have h1 := hWlip.dist_le_mul (t1 + m + x, t1 - m - x)
        ⟨⟨by linarith [hxI.1], by linarith [hxI.2]⟩, ⟨by linarith [hxI.2], by linarith [hxI.1]⟩⟩
        (t1 + m, t1 - m)
        ⟨⟨by linarith, by linarith⟩, ⟨by linarith, by linarith⟩⟩
      have hdist : dist (t1 + m + x, t1 - m - x) (t1 + m, t1 - m) ≤ ℓ := by
        rw [Prod.dist_eq, Real.dist_eq, Real.dist_eq]
        have : t1 + m + x - (t1 + m) = x := by ring
        have : t1 - m - x - (t1 - m) = -x := by ring
        rw [‹t1 + m + x - (t1 + m) = x›, ‹t1 - m - x - (t1 - m) = -x›, abs_neg, max_self]
        exact (abs_lt.mpr hxI).le
      simp only [NNReal.coe_ofNat, Function.uncurry, Real.dist_eq] at h1
      linarith
    rw [abs_le] at hd1 hd2
    linarith
  -- Step 2: Choose `t1` close to `0` and `t2` close to `s_star` to contradict `W(s_star + m, s_star - m) > 0`!
  let δ : ℝ := min ((s_star) / 4) (sol.W (s_star + m) (s_star - m) / 8)
  have hδ_pos : 0 < δ := lt_min (by linarith) (by linarith)
  have hδ1 : δ ≤ (s_star) / 4 := min_le_left _ _
  have hδ2 : δ ≤ sol.W (s_star + m) (s_star - m) / 8 := min_le_right _ _
  have hstep := hdecay δ (s_star - δ) (by linarith) (by linarith) (by linarith)
  -- `W(δ + m, δ - m) ≤ Δ` and `W(s_star + m, s_star - m) ≤ W(s_star - δ + m, s_star - δ - m)`
  have hW_t1_le : sol.W (δ + m) (δ - m) ≤ sol.Δ := by
    have hb := sol.envelope_bounds (s := δ + m) (p := δ - m)
      (by linarith [sol.hP_pos])
    unfold W Δ; linarith [hb.1, hb.2.2]
  have hW_t2_ge : sol.W (s_star + m) (s_star - m) ≤ sol.W (s_star - δ + m) (s_star - δ - m) := by
    have h1 : sol.W (s_star + m) (s_star - m) ≤ sol.W (s_star + m) (s_star - δ - m) :=
      sol.W_antitone_snd
        (by show -(s_star + m) ≤ s_star - δ - m; dsimp only [s_star] at hδ1 ⊢; linarith [sol.hP_pos])
        (by show -(s_star + m) ≤ s_star - m; dsimp only [s_star]; linarith [sol.hP_pos, hΔ_pos])
        (by linarith)
    have h2 : sol.W (s_star + m) (s_star - δ - m) ≤ sol.W (s_star - δ + m) (s_star - δ - m) :=
      sol.W_antitone_fst
        (by show -(s_star - δ - m) ≤ s_star - δ + m; dsimp only [s_star] at hδ1 ⊢; linarith)
        (by show -(s_star - δ - m) ≤ s_star + m; dsimp only [s_star] at hδ1 ⊢; linarith)
        (by linarith)
    linarith
  have hgap_eq : s_star = sol.Δ / 2 := rfl
  linarith

/-! ## Section 3: Theorem 1 (Optimal Explicit Stopping-Time Bound) -/

/-- **Theorem 1**: set `osc(P₀) := Δ / 2 = (M_+ - M_-) / 2` and let `x ∈ (0, L)`.
    1. For every `t ≥ osc(P₀) + min(x, L - x)` the envelope gap vanishes, `W(t + x, t - x) = 0`, and
       if `t + x ∈ 𝒮` and `t - x ∈ 𝒮` (which holds for a.e. `(t, x)`), then
       `A(t + x, t - x) = A(t - x, t + x)`, i.e. `u_t(t, x) = 0` (`eq:local`).
    2. In particular this holds for every `t ≥ osc(P₀) + L / 2`.
    3. `osc(P₀) + L / 2 ≤ 2 M + L / 2` if `osc(P₀) ≤ 2 M`. -/
theorem explicit_stopping_time_upper_bound :
    let osc := sol.Δ / 2
    (∀ t x : ℝ, 0 < x → x < L → osc + min x (L - x) ≤ t →
      sol.W (t + x) (t - x) = 0 ∧
      (t + x ∈ sol.S → t - x ∈ sol.S → sol.A (t + x) (t - x) = sol.A (t - x) (t + x))) ∧
    (∀ t x : ℝ, 0 < x → x < L → osc + L / 2 ≤ t →
      sol.W (t + x) (t - x) = 0 ∧
      (t + x ∈ sol.S → t - x ∈ sol.S → sol.A (t + x) (t - x) = sol.A (t - x) (t + x))) ∧
    (∀ M : ℝ, osc ≤ 2 * M → osc + L / 2 ≤ 2 * M + L / 2) := by
  intro osc
  have main : ∀ t x : ℝ, 0 < x → x < L → osc + min x (L - x) ≤ t →
      sol.W (t + x) (t - x) = 0 ∧
      (t + x ∈ sol.S → t - x ∈ sol.S → sol.A (t + x) (t - x) = sol.A (t - x) (t + x)) := by
    intro t x hx0 hxL ht
    have hosc : 0 ≤ osc := by have := sol.hΔ_nonneg; simp only [osc]; linarith
    have hmin : 0 < min x (L - x) := lt_min hx0 (by linarith)
    have hdom : 0 ≤ (t + x) + (t - x) := by linarith
    have hdiag0 : sol.W osc osc = 0 := by
      simpa using sol.diagonal_collapse (m := 0) (km := 0) (by norm_num)
    have hdiagL : sol.W (osc + L) (osc - L) = 0 :=
      sol.diagonal_collapse (m := L) (km := 1) (by simp [P])
    have hW_nonneg : 0 ≤ sol.W (t + x) (t - x) := by
      have hb := sol.envelope_bounds (s := t + x) (p := t - x) hdom
      unfold W; linarith [hb.2.1]
    -- `W` is antitone in both variables on `{s + p ≥ 0}`
    have hmono : ∀ s0 p0 : ℝ, 0 ≤ s0 + p0 → s0 ≤ t + x → p0 ≤ t - x →
        sol.W (t + x) (t - x) ≤ sol.W s0 p0 := by
      intro s0 p0 h0 hs hp
      have h1 : sol.W (t + x) (t - x) ≤ sol.W (t + x) p0 :=
        sol.W_antitone_snd (by show -(t + x) ≤ p0; linarith) (by show -(t + x) ≤ t - x; linarith) hp
      have h2 : sol.W (t + x) p0 ≤ sol.W s0 p0 :=
        sol.W_antitone_fst (by show -p0 ≤ s0; linarith) (by show -p0 ≤ t + x; linarith) hs
      exact h1.trans h2
    have hW_zero : sol.W (t + x) (t - x) = 0 := by
      apply le_antisymm _ hW_nonneg
      rcases le_total x (L - x) with hmid | hmid
      · rw [min_eq_left hmid] at ht
        rw [← hdiag0]
        exact hmono osc osc (by linarith) (by linarith) (by linarith)
      · rw [min_eq_right hmid] at ht
        rw [← hdiagL]
        exact hmono (osc + L) (osc - L) (by linarith) (by linarith) (by linarith)
    refine ⟨hW_zero, fun htx_S hmx_S => ?_⟩
    have hb1 := sol.V_le_A_le_U (s := t + x) (p := t - x) htx_S hdom
    have hb2 := sol.V_le_A_le_U (s := t - x) (p := t + x) hmx_S (by linarith)
    have hUsym := sol.envelope_symmetry_U hdom
    have hVsym := sol.envelope_symmetry_V hdom
    unfold W at hW_zero
    linarith
  refine ⟨main, fun t x hx0 hxL ht => main t x hx0 hxL (le_trans ?_ ht), fun M hM => by linarith⟩
  have h1 : min x (L - x) ≤ L / 2 := by
    rcases le_total x (L / 2) with h | h
    · exact (min_le_left _ _).trans h
    · exact (min_le_right _ _).trans (by linarith)
  linarith

end CharacteristicSolution

/-! ## Section 4: Proposition 8 (Constant Initial Velocity), Arithmetic Only

The explicit solution in Proposition 8 is not formalized. -/

/-- The stopping time for constant initial velocity `c > 0`, as stated in Proposition 8. -/
noncomputable def constantVelocityTime (L c : ℝ) : ℝ := c + L * ((⌈c / L - 1 / 2⌉ : ℤ) : ℝ)

/-- One period `2L` of the motion lowers `c` by `L`. -/
theorem proposition8_recursion {L c : ℝ} (hL : 0 < L) :
    constantVelocityTime L c = 2 * L + constantVelocityTime L (c - L) := by
  unfold constantVelocityTime
  have h : c / L - 1 / 2 = ((c - L) / L - 1 / 2) + 1 := by field_simp; ring
  rw [h, Int.ceil_add_one]
  push_cast
  ring

/-- For `c = (k + 1/2) L + ε` with `0 < ε ≤ L` the formula gives `2c + L/2 - ε`; since
    `osc(P₀) = 2c`, the additive constant `L/2` in Theorem 1 is optimal. -/
theorem proposition8_excess {L ε : ℝ} (hL : 0 < L) (hε : 0 < ε) (hεL : ε ≤ L) (k : ℕ) :
    constantVelocityTime L ((k + 1 / 2) * L + ε) = 2 * ((k + 1 / 2) * L + ε) + L / 2 - ε := by
  unfold constantVelocityTime
  have h : ⌈((k + 1 / 2) * L + ε) / L - 1 / 2⌉ = (k : ℤ) + 1 := by
    have e : ((k + 1 / 2) * L + ε) / L - 1 / 2 = k + ε / L := by field_simp; ring
    rw [e, Int.ceil_eq_iff]
    push_cast
    have h1 : 0 < ε / L := div_pos hε hL
    have h2 : ε / L ≤ 1 := (div_le_one hL).mpr hεL
    constructor <;> linarith
  rw [h]
  push_cast
  ring

end StringStopping
