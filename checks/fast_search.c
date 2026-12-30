/*
 * Fast C simulator and adversarial search for PC-90986:
 *   u_tt - u_xx + Sgn(u_t) ni 0 on (0, L) x (0, infty), u(0,t) = u(L,t) = 0.
 *
 * Searches for initial data that violate T_stop <= osc(P0) + L/2 (Theorem 1).
 * The search maximizes the excess T_stop - osc(P0) over data with |P0| <= amp.
 */

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned long long rng_state = 88172645463325252ULL;

static inline unsigned long long xorshift64(void) {
    unsigned long long x = rng_state;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    rng_state = x;
    return x;
}

static inline double rand_u01(void) {
    return (xorshift64() >> 11) * (1.0 / 9007199254740992.0);
}

static inline double rand_uniform(double a, double b) {
    return a + (b - a) * rand_u01();
}

static void project_feasible(double *P, int M, double amp) {
    for (int i = 0; i < M; i++) {
        if (P[i] > amp) P[i] = amp;
        if (P[i] < -amp) P[i] = -amp;
    }
    for (int iter = 0; iter < 40; iter++) {
        double sum = 0.0;
        for (int i = 0; i < M; i++) sum += P[i];
        double mean = sum / M;
        if (fabs(mean) < 1e-13) break;
        for (int i = 0; i < M; i++) {
            double v = P[i] - mean;
            if (v > amp) v = amp;
            if (v < -amp) v = -amp;
            P[i] = v;
        }
    }
}

static double simulate(const double *P0, int N, double L, double t_max, double *P_buf, double *P_new) {
    int M = 2 * N;
    double h = L / N;
    double dt = 0.5 * h;
    double two_dt = h;
    int n_steps = (int)ceil(t_max / dt);
    int confirm_steps = 2 * N;
    int consec_zero = 0;

    memcpy(P_buf, P0, M * sizeof(double));

    for (int k = 0; k < n_steps; k++) {
        int shift = (k - 1) % M;
        if (shift < 0) shift += M;
        double v_inf = 0.0;

        for (int j = 0; j < M; j++) {
            int p = shift - j;
            if (p < 0) p += M;
            if (p >= M) p -= M;
            if (j < p) {
                double diff = P_buf[j] - P_buf[p];
                double adiff = fabs(diff);
                double delta;
                if (adiff > two_dt) {
                    double v = 0.5 * (adiff - two_dt);
                    if (v > v_inf) v_inf = v;
                    delta = (diff > 0.0) ? dt : -dt;
                } else {
                    delta = 0.5 * diff;
                }
                P_new[j] = P_buf[j] - delta;
                P_new[p] = P_buf[p] + delta;
            } else if (j == p) {
                P_new[j] = P_buf[j];
            }
        }
        double *tmp = P_buf;
        P_buf = P_new;
        P_new = tmp;

        if (v_inf <= 1e-12) {
            consec_zero++;
            if (consec_zero == confirm_steps) {
                return (k + 1 - confirm_steps) * dt;
            }
        } else {
            consec_zero = 0;
        }
    }
    return t_max + 1.0;
}

/* Excess T_stop - osc(P0); Theorem 1 says that it is at most L/2. */
static double excess(const double *P0, int N, double L, double t_max, double *b1, double *b2) {
    double lo = P0[0], hi = P0[0];
    for (int j = 1; j < 2 * N; j++) { if (P0[j] < lo) lo = P0[j]; if (P0[j] > hi) hi = P0[j]; }
    return simulate(P0, N, L, t_max, b1, b2) - (hi - lo);
}

static void run_search(double amp, int N, int iters, double L) {
    int M = 2 * N;
    double *best = (double *)malloc(M * sizeof(double));
    double *cand = (double *)malloc(M * sizeof(double));
    double *buf1 = (double *)malloc(M * sizeof(double));
    double *buf2 = (double *)malloc(M * sizeof(double));
    double t_max = fmax(15.0, 6.0 * amp + 6.0 * L);

    /* Multiple restarts with diverse initial seeds */
    double global_best_T = -1e9;
    double *global_best = (double *)malloc(M * sizeof(double));

    for (int restart = 0; restart < 12; restart++) {
        if (restart == 0) {
            for (int j = 0; j < M; j++) best[j] = (j < N) ? amp : -amp;
        } else if (restart == 1) {
            /* Saturated triangle + random */
            for (int j = 0; j < M; j++) {
                double xi = (j + 0.5) * (L / N);
                double tri = fabs(xi - L) - 0.5 * L;
                best[j] = tri + rand_uniform(-0.2 * amp, 0.2 * amp);
            }
        } else if (restart == 2) {
            /* Random +-amp */
            for (int j = 0; j < M; j++) best[j] = (rand_u01() < 0.5) ? amp : -amp;
        } else if (restart == 3) {
            /* Asymmetric 3-level step */
            for (int j = 0; j < M; j++) {
                double r = (double)j / M;
                best[j] = (r < 0.25) ? amp : ((r < 0.75) ? 0.0 : -amp);
            }
        } else {
            for (int j = 0; j < M; j++) best[j] = rand_uniform(-amp, amp);
        }
        project_feasible(best, M, amp);
        double best_T = excess(best, N, L, t_max, buf1, buf2);

        for (int it = 0; it < iters; it++) {
            memcpy(cand, best, M * sizeof(double));
            double r = rand_u01();
            if (r < 0.35) {
                int a = (int)(xorshift64() % M);
                int w = 1 + (int)(xorshift64() % (M / 2));
                double d = rand_uniform(-0.6 * amp, 0.6 * amp);
                for (int k = 0; k < w; k++) cand[(a + k) % M] += d;
            } else if (r < 0.65) {
                /* Single-cell or small-block flip */
                int cnt = 1 + (int)(xorshift64() % 8);
                for (int c = 0; c < cnt; c++) {
                    int idx = (int)(xorshift64() % M);
                    cand[idx] = rand_uniform(-amp, amp);
                }
            } else if (r < 0.85) {
                double sigma = (rand_u01() < 0.5 ? 0.05 : 0.2) * amp;
                for (int j = 0; j < M; j++) cand[j] += rand_uniform(-sigma, sigma);
            } else {
                int freq = 1 + (int)(xorshift64() % 16);
                double a = rand_uniform(-0.5 * amp, 0.5 * amp);
                double ph = rand_uniform(0.0, 6.283185307179586);
                for (int j = 0; j < M; j++) cand[j] += a * sin(6.283185307179586 * freq * j / M + ph);
            }
            project_feasible(cand, M, amp);
            double t = excess(cand, N, L, t_max, buf1, buf2);
            if (t >= best_T) {
                best_T = t;
                memcpy(best, cand, M * sizeof(double));
            }
        }
        if (best_T > global_best_T) {
            global_best_T = best_T;
            memcpy(global_best, best, M * sizeof(double));
        }
    }

    /* Verify on 2x finer grid */
    int N2 = 2 * N;
    double *fine = (double *)malloc(2 * N2 * sizeof(double));
    double *fbuf1 = (double *)malloc(2 * N2 * sizeof(double));
    double *fbuf2 = (double *)malloc(2 * N2 * sizeof(double));
    for (int j = 0; j < M; j++) {
        fine[2 * j] = global_best[j];
        fine[2 * j + 1] = global_best[j];
    }
    double fine_T = excess(fine, N2, L, t_max, fbuf1, fbuf2);

    printf("amp=%5.2f | N=%3d | max of T - osc = %+8.4f | same data, grid 2N = %+8.4f | bound L/2 = %.4f | %s\n",
           amp, N, global_best_T, fine_T, 0.5 * L, fmax(global_best_T, fine_T) <= 0.5 * L + 1e-9 ? "OK" : "ABOVE");

    free(best); free(cand); free(buf1); free(buf2); free(global_best);
    free(fine); free(fbuf1); free(fbuf2);
}

int main(void) {
    double L = 1.0;
    double amps[] = {0.10, 0.25, 0.52, 0.75, 1.00, 1.54, 2.00, 3.00};
    int n_amps = sizeof(amps) / sizeof(amps[0]);
    printf("Search for the largest excess T_stop - osc(P0) (L=%.1f, 12 restarts x 800 iterations = 9,600 evaluations each)\n", L);
    printf("-------------------------------------------------------------------------------------------------\n");
    for (int i = 0; i < n_amps; i++) {
        run_search(amps[i], 64, 800, L);
    }
    return 0;
}
