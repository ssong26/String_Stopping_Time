# Blind Adversarial Referee Report: `explicit_upper_bound_proof.md`

**Date**: 2026-12-29  
**Auditor**: Independent Blind Adversarial Referee (zero prior conversation context)  
**Target**: `PC-90986/solution/explicit_upper_bound_proof.md`  
**Verdict**: **`MINOR_REVISIONS` (0 Critical/Fatal Flaws; all 8 minor/moderate refinements subsequently applied)**

---

## Executive Summary
An independent blind referee attempted to break every step of `explicit_upper_bound_proof.md`—checking all coordinate transformations, signs, factors of $2$, boundary cases ($R = P$, $\Delta = 0$, $\Delta < P$, $\Delta \ge P$), measure-theoretic subtleties (null sets, Borel measurability, Fubini, transposition, set-valued $\operatorname{Sgn}(0)$), PDE weak-solution rigor, the shifted second-diagonal box, and independent numerical tests on nasty/asymmetric/non-BV data.

- **Critical / Fatal Flaws**: **None found.**
- **Core Proof Architecture**: Verified as mathematically sound and airtight ($P$-Cutoff Equivalence Lemma, odd-friction antisymmetry $(\star)$, derivative coincidence on contact intervals, 4-case Gap Decay Lemma outside $B$, $L^1$-translation collapse along $x = 0$ and $x = L$, two-quadrant covering, final algebra).
- **Independent Numerical Adversarial Check**: Zero violations of the bound across constant velocity ($c \in \{0.2, 0.5, 1.0, 1.51, 2.51, 3.51\}$), asymmetric zero-mean spikes ($\operatorname{osc} = 10$), random non-BV $L^\infty$ data, pure slope, and tiny oscillation ($\Delta < P$); machine-precision ($< 10^{-14}$) agreement for $P$-Cutoff Equivalence and symmetry on $\{s + p > R + P\}$; mesh convergence of diagonal decay slope along both $x = 0$ and $x = L$ to $\le -2$.

---

## Revisions Requested & Status (All 8 Addressed)

### Moderate / Technical Refinements
1. **Range preservation justification**: Justify $\frac{d}{dt}\int \Phi_\pm \le 0$ for non-BV energy solutions directly in characteristic coordinates via 1D Lipschitz chain rule along rays + Fubini. -> **Fixed in Step 1.3**.
2. **Distributional odd extension & clipping of $f$**: Explicitly explain absence of boundary Dirac masses at $x \in L\mathbb{Z}$ (from $H^2_{\text{loc}}$ odd extensions in $D(\mathcal{A})$ + contraction limit) and clip Borel $f$ to $[-1, 1]$ everywhere before symmetrizing $\tilde{f}$. -> **Fixed in Step 1.1**.
3. **True self-containment**: Inline the three cross-referenced lemmas (two-label comparison, envelope speeds, symmetry on $\{s + p > R + P\}$) instead of deferring to `complete_proof.md`. -> **Fixed (Steps 1.4 and 2, Lemmas 2–3)**.

### Minor Slips / Clarifications
4. **Notation collision ($W$)**: Removed `W = u_x + v` in Step 1 so $W := U - V$ is unambiguous. -> **Fixed**.
5. **Rademacher's theorem**: Explicitly cited in Step 4 for $\partial_t W(t+x, t-x) = (W_1 + W_2)(t+x, t-x)$ a.e. -> **Fixed**.
6. **Boundary $(t_0, t_0)$ & contradiction for $W(s_*, s_*) = 0$**: Used $W(t_1, t_1) \le \Delta$ before $t_1 \downarrow t_0$ and deduced $W(s_*, s_*) = 0$ directly by contradiction ($T = s_* \implies s_* < s_*$). -> **Fixed**.
7. **Derivative coincidence on shifted box $Q$**: Explicitly verified $V_1(s, p) = V_2(p + 2L, s - 2L)$ and $\partial_2 A(p + 2L, s - 2L) = \partial_2 A(p, s)$ a.e. -> **Fixed**.
8. **Cleaner $R$ choice**: Fixed $R > \min(\Delta, P)$ uniformly in Step 2 (with $R \downarrow \min(\Delta, P)$ in Step 5). -> **Fixed**.
