#!/usr/bin/env python3
"""
Reproducible Verification Suite for:
  "An explicit upper bound for the stopping time of a string with dry friction"
  (Physics Commons PC-90986)

Pure Python 3 (standard library only). Verifies:
  1. Exact parabolic stopping-time formula T_stop(c) = ceil(c/L - 1/2)_+ * L (away from jump thresholds).
  2. Constant initial velocity: T_stop(c) = c + L*ceil(c/L - 1/2), and T_stop(c) <= 2c + L/2.
  3. Direct checks on the (s, p)-grid for N in {24, 48, 96}, with the envelopes of Section 3:
       - V <= A <= U, U = M_+ and V = M_- on s + p = 0, W nonincreasing in p (Lemma 4),
       - symmetry of U and V on all of s + p >= 0 (Lemma 6), up to the mesh size,
       - W(t+m, t-m) <= 2 osc(P0) - 2t for m = 0, L, and W = 0 there at t = osc(P0).
  4. Universal upper bound on rough discrete samples (distinguishing sampled vs continuous values).
  5. Threshold-sensitivity & mesh-refinement regression near c = 0.5*L (documenting unresolved
     finite-grid regimes).
"""

import math
import random


def simulate_characteristic(P0, L=1.0, t_max=20.0, tol=1e-12):
    """Exact characteristic-splitting solver for d/dt P(xi,t) in -Sgn(P(xi,t)-P(2t-xi,t))."""
    M = len(P0)
    assert M % 2 == 0
    N = M // 2
    h = L / N
    dt = 0.5 * h
    two_dt = h
    n_steps = int(math.ceil(t_max / dt))
    confirm_steps = 2 * N

    P = list(P0)
    consec_zero = 0
    for k in range(n_steps):
        shift = (k - 1) % M
        v_inf = 0.0
        P_new = P[:]
        for j in range(M):
            p = (shift - j) % M
            if j < p:
                diff = P[j] - P[p]
                ad = abs(diff)
                if ad > two_dt:
                    v = 0.5 * (ad - two_dt)
                    if v > v_inf:
                        v_inf = v
                    delta = dt if diff > 0.0 else -dt
                else:
                    delta = 0.5 * diff
                P_new[j] = P[j] - delta
                P_new[p] = P[p] + delta
        P = P_new
        if v_inf <= tol:
            consec_zero += 1
            if consec_zero == confirm_steps:
                return (k + 1 - confirm_steps) * dt
        else:
            consec_zero = 0
    return None


def build_P0_from_funcs(u0p_fn, u1_fn, L=1.0, N=256):
    h = L / N
    M = 2 * N
    P0 = [0.0] * M
    for j in range(N):
        x = (j + 0.5) * h
        P0[j] = u0p_fn(x) + u1_fn(x)
    for j in range(N, M):
        x = 2.0 * L - (j + 0.5) * h
        P0[j] = u0p_fn(x) - u1_fn(x)
    mean = sum(P0) / M
    return [v - mean for v in P0]


def theorem_bound(P0, L=1.0):
    osc = max(P0) - min(P0)
    return osc + 0.5 * L


def test_1_parabolic_family():
    print("=" * 84)
    print("CHECK 1: Exact Parabolic Family u0'(x) = c*(1 - 2x/L), u1 = 0  (L=1, N=256)")
    print("         (Values of c bounded away from half-integer jump thresholds; see CHECK 5)")
    print("=" * 84)
    L, N = 1.0, 256
    print(f"{'c':>6} | {'Exact T':>8} | {'Sim T_stop':>10} | {'Cont Bound':>10} | {'Samp Bound':>10} | {'Pass':>4}")
    print("-" * 64)
    all_ok = True
    for c in [0.40, 0.50, 0.625, 1.00, 1.50, 1.625, 2.50, 3.00]:
        P0 = build_P0_from_funcs(lambda x, cc=c: cc * (1.0 - 2.0 * x / L), lambda x: 0.0, L=L, N=N)
        t_sim = simulate_characteristic(P0, L=L, t_max=10.0)
        t_exact = max(0, math.ceil(c / L - 0.5)) * L
        osc_cont = 2.0 * c
        bnd_cont = osc_cont + 0.5 * L
        bnd_samp = theorem_bound(P0, L=L)
        ok = (t_sim is not None) and (abs(t_sim - t_exact) < 0.02) and (t_sim <= bnd_samp + 1e-6)
        all_ok = all_ok and ok
        print(f"{c:6.3f} | {t_exact:8.4f} | {t_sim:10.4f} | {bnd_cont:10.4f} | {bnd_samp:10.4f} | {'OK' if ok else 'FAIL':>4}")
    assert all_ok, "Parabolic check failed"


def test_2_constant_velocity():
    print("\n" + "=" * 84)
    print("CHECK 2: Constant initial velocity, T_stop(c) = c + L*ceil(c/L - 1/2)  (L=1, N=256)")
    print("         Close to c = (k+1/2)L the grid values are too small; they converge with N.")
    print("=" * 84)
    L = 1.0
    print(f"{'c':>6} | {'Exact T':>8} | {'Sim N=64':>9} | {'Sim N=256':>9} | {'Bound':>8} | {'Pass':>4}")
    print("-" * 60)
    all_ok = True
    for c in [0.25, 0.50, 0.55, 0.625, 1.00, 1.55, 1.625, 2.00, 2.55, 3.00]:
        t = [simulate_characteristic([c] * N + [-c] * N, L=L, t_max=4.0 * c + 4.0) for N in (64, 256)]
        exact = c + L * math.ceil(c / L - 0.5)
        bnd = theorem_bound([c, -c], L=L)
        ok = abs(t[1] - exact) < 0.1 and abs(t[1] - exact) <= abs(t[0] - exact) + 1e-9 and max(t) <= bnd + 1e-6
        all_ok = all_ok and ok
        print(f"{c:6.3f} | {exact:8.4f} | {t[0]:9.4f} | {t[1]:9.4f} | {bnd:8.4f} | {'OK' if ok else 'FAIL':>4}")
    assert all_ok, "Constant velocity check failed"


def run_sp_grid_for_N(N, blocks, osc):
    """A(s, p) for a step function, and the envelopes with the extension of Section 3."""
    L = 1.0
    M = 2 * N                      # M cells per period P = 2L
    ds = 2.0 * L / M
    raw = [blocks[(j * len(blocks)) // M] for j in range(M)]
    mean = sum(raw) / M
    raw = [v - mean for v in raw]
    scale = osc / (max(raw) - min(raw))
    P0 = [v * scale for v in raw]
    Delta = 2.0 * osc
    Mp, Mm = 2.0 * max(P0), 2.0 * min(P0)

    K_max = int(round(2.0 * (osc + 1.5) / ds)) + 2
    A_t = [[2.0 * v for v in P0]]
    for k in range(K_max):
        prev, nxt = A_t[-1], A_t[-1][:]
        for i_s in range(M):
            i_p = (k - i_s) % M
            if i_s < i_p:
                diff = prev[i_s] - prev[i_p]
                delta = (ds if diff > 0.0 else -ds) if abs(diff) > 2.0 * ds else 0.5 * diff
                nxt[i_s] = prev[i_s] - delta
                nxt[i_p] = prev[i_p] + delta
        A_t.append(nxt)

    def get_UV(i_s, i_p):
        # labels y < -p contribute 2 P0(y) -+ (s + p); one period of them is enough
        k = i_s + i_p
        u, v = Mp - k * ds, Mm + k * ds
        for y in range(max(-i_p, i_s - k), i_s + int(Delta / ds) + 2):
            if y + i_p > K_max:
                break
            a, d = A_t[y + i_p][y % M], abs(y - i_s) * ds
            u, v = max(u, a - d), min(v, a + d)
        return u, v

    n = int(round(osc / ds))
    err_init = err_brk = err_mono = err_sym = err_decay = 0.0
    step = max(1, M // 12)
    for i_s in range(0, M, step):
        u, v = get_UV(i_s, -i_s)
        err_init = max(err_init, abs(u - Mp), abs(v - Mm))
        w_old = Delta
        for i_p in range(-i_s, 2 * n - i_s, step):
            u, v = get_UV(i_s, i_p)
            a = A_t[i_s + i_p][i_s % M]
            err_brk = max(err_brk, a - u, v - a)
            err_mono = max(err_mono, (u - v) - w_old)
            w_old = u - v
            u2, v2 = get_UV(i_p, i_s)
            err_sym = max(err_sym, abs(u - u2), abs(v - v2))
    end = 0.0
    for m in (0, N):
        for i_t in range(0, n + 1):
            u, v = get_UV(i_t + m, i_t - m)
            err_decay = max(err_decay, (u - v) - (Delta - 2.0 * i_t * ds))
        end = max(end, u - v)
    return err_init, err_brk, err_mono, err_sym, err_decay, end, ds


def test_3_sp_grid_lemmas():
    print("\n" + "=" * 84)
    print("CHECK 3: Envelopes from the initial time on, for N = 24, 48, 96")
    print("         init: U = M_+, V = M_- on s+p = 0;  bracket: V <= A <= U;  mono: W nonincreasing")
    print("         sym: U, V symmetric;  decay: excess of W(t+m,t-m) over 2 osc - 2t;  end: W at t = osc")
    print("=" * 84)
    print(f"{'data':>8} | {'N':>3} | {'init':>8} | {'bracket':>8} | {'mono':>8} | {'sym':>8} | {'decay':>8} | {'end':>8}")
    print("-" * 78)
    data = {
        "steps": ([-1.0, 2.0, -0.5, 1.5, -1.0, 0.5, 2.0, -1.5], 5.0),
        "velocity": ([1.0, -1.0], 1.25),
        "small": ([1.0, 0.0, -1.0, 0.5, 1.0, -1.0], 0.5),
    }
    for name, (blocks, osc) in data.items():
        for N in [24, 48, 96]:
            e = run_sp_grid_for_N(N, blocks, osc)
            print(f"{name:>8} | {N:3d} | " + " | ".join(f"{max(0.0, v):8.1e}" for v in e[:6]))
            ds = e[6]
            assert max(e[:3]) < 1e-9, "init, bracket or monotonicity failed"
            assert max(e[3:6]) <= 4.0 * ds + 1e-9, "symmetry, decay or end value above the mesh size"


def test_4_rough_discrete_samples():
    print("\n" + "=" * 84)
    print("CHECK 4: Universal Bound on Rough Discrete Samples (L=1, N=256)")
    print("         (Finite-resolution discrete samples; general non-BV case is proved analytically)")
    print("=" * 84)
    L, N = 1.0, 256
    M = 2 * N
    h = L / N
    rng = random.Random(777)

    def in_cantor(x, depth=8):
        for _ in range(depth):
            x *= 3.0
            d = int(math.floor(x))
            if d == 1:
                return False
            x -= d
        return True

    cases = []
    p_cantor = [1.0 if in_cantor((j + 0.5) * h / (2.0 * L)) else -0.1 for j in range(M)]
    m = sum(p_cantor) / M
    cases.append(("Finite-depth Cantor indicator (d=8)", [v - m for v in p_cantor]))

    p_weier = [sum((0.7**k) * math.sin((3**k) * math.pi * (j + 0.5) * h / L) for k in range(1, 11)) for j in range(M)]
    m = sum(p_weier) / M
    cases.append(("10-mode Weierstrass sample", [v - m for v in p_weier]))

    p_rad = [rng.choice([-2.0, 2.0]) for _ in range(M)]
    m = sum(p_rad) / M
    cases.append(("Piecewise-const Rademacher +-2", [v - m for v in p_rad]))

    k_sp = max(1, M // 20)
    p_sp = [5.0] * k_sp + [-5.0 * k_sp / (M - k_sp)] * (M - k_sp)
    cases.append(("Asymmetric spike (+5 on 5%)", p_sp))

    p_tiny = [rng.uniform(-0.15, 0.15) for _ in range(M)]
    m = sum(p_tiny) / M
    cases.append(("Tiny random sample (osc < 0.3 < L)", [v - m for v in p_tiny]))

    para = [abs((j + 0.5) * h - L) - 0.5 * L for j in range(M)]
    p_ps = [para[j] + rng.choice([-0.2, 0.2]) for j in range(M)]
    m = sum(p_ps) / M
    cases.append(("Saturated parabola + random +-0.2", [v - m for v in p_ps]))

    print(f"{'Rough discrete sample':<38} | {'Samp osc':>8} | {'T_stop':>8} | {'Samp Bnd':>8} | {'Pass':>4}")
    print("-" * 78)
    all_ok = True
    for name, P0 in cases:
        osc = max(P0) - min(P0)
        bnd = theorem_bound(P0, L=L)
        t_sim = simulate_characteristic(P0, L=L, t_max=bnd + 2.0)
        ok = (t_sim is not None) and (t_sim <= bnd + 1e-6)
        all_ok = all_ok and ok
        print(f"{name:<38} | {osc:8.4f} | {t_sim:8.4f} | {bnd:8.4f} | {'OK' if ok else 'FAIL':>4}")
    assert all_ok, "Rough discrete sample check failed"


def test_5_threshold_sensitivity_regression():
    print("\n" + "=" * 84)
    print("CHECK 5: Threshold-Sensitivity Diagnostic Demonstration Near c = 0.5*L (L=1)")
    print("         Documents unresolved finite-grid regimes near the static-friction jump.")
    print("=" * 84)
    L = 1.0
    print(f"{'Family':<11} | {'c':>15} | {'N':>4} | {'tol':>7} | {'Sim T_stop':>11} | {'Note'}")
    print("-" * 84)

    # 1. Parabolic c = 0.50001 across N = 16, 64, 256 (exact T = 1.0)
    for N in [16, 64, 256]:
        c = 0.50001
        P0 = build_P0_from_funcs(lambda x, cc=c: cc * (1.0 - 2.0 * x / L), lambda x: 0.0, L=L, N=N)
        t_sim = simulate_characteristic(P0, L=L, t_max=4.0, tol=1e-12)
        print(f"{'parabolic':<11} | {c:15.13f} | {N:4d} | {'1e-12':>7} | {t_sim:11.6f} | exact=1.0 (converging slowly)")

    # 2. Parabolic c = 0.5 + 1e-13 at N = 256, tol = 1e-12 (unresolved: misses motion!)
    c_tiny = 0.5 + 1e-13
    P0 = build_P0_from_funcs(lambda x, cc=c_tiny: cc * (1.0 - 2.0 * x / L), lambda x: 0.0, L=L, N=256)
    t_sim = simulate_characteristic(P0, L=L, t_max=4.0, tol=1e-12)
    print(f"{'parabolic':<11} | {c_tiny:15.13f} | {256:4d} | {'1e-12':>7} | {t_sim:11.6f} | UNRESOLVED (exact=1.0; tol>eps)")

    # 3. Constant velocity c = 0.5 + 1e-13 at N = 256, tol = 1e-12 vs 1e-15 (tolerance-sensitive)
    for tol in [1e-12, 1e-15]:
        P0 = [c_tiny] * 256 + [-c_tiny] * 256
        t_sim = simulate_characteristic(P0, L=L, t_max=4.0, tol=tol)
        print(f"{'velocity':<11} | {c_tiny:15.13f} | {256:4d} | {tol:7.0e} | {t_sim:11.6f} | UNRESOLVED (tol-sensitive)")


if __name__ == "__main__":
    test_1_parabolic_family()
    test_2_constant_velocity()
    test_3_sp_grid_lemmas()
    test_4_rough_discrete_samples()
    test_5_threshold_sensitivity_regression()
    print("\nALL ASSERTED CHECKS PASSED. CHECK 5 reports unresolved near-threshold cases separately.")
