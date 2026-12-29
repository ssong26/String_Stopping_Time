/*
 * Targeted test of extreme rough / non-BV / multi-scale / Cantor-like initial data
 * at high resolution (N = 512, 1024) to stress-test the universal upper bound conjecture
 *     T_stop <= 2 * ||P0||_inf + 0.5 * L
 * and measure grid-refinement convergence of T_stop.
 */

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static unsigned long long rng_state = 20261229ULL;
static inline unsigned long long xorshift64(void) {
    unsigned long long x = rng_state;
    x ^= x << 13; x ^= x >> 7; x ^= x << 17;
    rng_state = x;
    return x;
}
static inline double rand_u01(void) {
    return (xorshift64() >> 11) * (1.0 / 9007199254740992.0);
}

static void zero_mean_and_scale(double *P, int M, double target_amp) {
    double sum = 0.0;
    for (int i = 0; i < M; i++) sum += P[i];
    double mean = sum / M;
    double mx = 0.0;
    for (int i = 0; i < M; i++) {
        P[i] -= mean;
        if (fabs(P[i]) > mx) mx = fabs(P[i]);
    }
    if (mx > 1e-15 && target_amp > 0.0) {
        double s = target_amp / mx;
        for (int i = 0; i < M; i++) P[i] *= s;
    }
}

static double simulate(const double *P0, int N, double L, double t_max) {
    int M = 2 * N;
    double h = L / N;
    double dt = 0.5 * h;
    double two_dt = h;
    int n_steps = (int)ceil(t_max / dt);
    int confirm_steps = 2 * N;
    int consec_zero = 0;

    double *P_buf = (double *)malloc(M * sizeof(double));
    double *P_new = (double *)malloc(M * sizeof(double));
    memcpy(P_buf, P0, M * sizeof(double));

    double result = -1.0;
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
        double *tmp = P_buf; P_buf = P_new; P_new = tmp;
        if (v_inf <= 1e-12) {
            consec_zero++;
            if (consec_zero == confirm_steps) {
                result = (k + 1 - confirm_steps) * dt;
                break;
            }
        } else {
            consec_zero = 0;
        }
    }
    free(P_buf);
    free(P_new);
    return result;
}

static int in_cantor(double x, int depth) {
    /* x in [0, 1) */
    for (int d = 0; d < depth; d++) {
        x *= 3.0;
        int digit = (int)floor(x);
        if (digit == 1) return 0;
        x -= digit;
    }
    return 1;
}

int main(void) {
    double L = 1.0;
    int Ns[] = {256, 512, 1024};
    printf("Stress-testing extreme rough / non-BV initial data (L=1.0, ||P0||_inf = 1.0)\n");
    printf("--------------------------------------------------------------------------------\n");
    printf("%-42s | %8s | %8s | %8s\n", "Initial datum", "N=256", "N=512", "N=1024");
    printf("--------------------------------------------------------------------------------\n");

    const char *names[] = {
        "Constant velocity u1 = 1 (P0 = +-1)",
        "Cantor-set indicator (depth 8)",
        "Weierstrass sum_{k=1..12} 0.7^k sin(3^k pi x)",
        "Rademacher random +-1 (i.i.d. per cell)",
        "Saturated parabola + 0.5*Rademacher +-1",
        "Sparse spikes (1% cells +1, 1% cells -1)",
        "Chirp sign(sin(1 / (x + 0.002)))",
        "Const velocity u1 = 0.75 (P0 = +-0.75)"
    };
    int n_cases = 8;

    for (int c = 0; c < n_cases; c++) {
        double ts[3];
        for (int ni = 0; ni < 3; ni++) {
            int N = Ns[ni];
            int M = 2 * N;
            double h = L / N;
            double *P0 = (double *)malloc(M * sizeof(double));
            rng_state = 1000ULL + c * 97ULL + ni;

            if (c == 0) {
                for (int j = 0; j < M; j++) P0[j] = (j < N) ? 1.0 : -1.0;
            } else if (c == 1) {
                for (int j = 0; j < M; j++) {
                    double xi = (j + 0.5) * h / (2.0 * L);
                    P0[j] = in_cantor(xi, 8) ? 1.0 : -0.1;
                }
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 2) {
                for (int j = 0; j < M; j++) {
                    double xi = (j + 0.5) * h;
                    double s = 0.0;
                    for (int k = 1; k <= 12; k++) {
                        s += pow(0.7, k) * sin(pow(3.0, k) * 3.141592653589793 * xi / L);
                    }
                    P0[j] = s;
                }
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 3) {
                for (int j = 0; j < M; j++) P0[j] = (rand_u01() < 0.5) ? 1.0 : -1.0;
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 4) {
                for (int j = 0; j < M; j++) {
                    double xi = (j + 0.5) * h;
                    double tri = fabs(xi - L) - 0.5 * L;
                    P0[j] = tri + ((rand_u01() < 0.5) ? 0.5 : -0.5);
                }
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 5) {
                for (int j = 0; j < M; j++) {
                    double r = rand_u01();
                    P0[j] = (r < 0.01) ? 1.0 : ((r < 0.02) ? -1.0 : 0.0);
                }
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 6) {
                for (int j = 0; j < M; j++) {
                    double xi = (j + 0.5) * h;
                    double x = (xi < L) ? xi : (2.0 * L - xi);
                    P0[j] = (sin(1.0 / (x + 0.002)) >= 0.0) ? 1.0 : -1.0;
                }
                zero_mean_and_scale(P0, M, 1.0);
            } else if (c == 7) {
                for (int j = 0; j < M; j++) P0[j] = (j < N) ? 0.75 : -0.75;
            }
            ts[ni] = simulate(P0, N, L, 10.0);
            free(P0);
        }
        printf("%-42s | %8.4f | %8.4f | %8.4f\n", names[c], ts[0], ts[1], ts[2]);
    }
    return 0;
}
