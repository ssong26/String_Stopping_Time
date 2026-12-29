/*
 * Scan T_stop(c) for:
 *   1. Constant velocity u0 = 0, u1 = c  (P0 = +c on (0,L), -c on (L,2L))
 *   2. Parabolic shape   u0'(x) = c*(1 - 2x/L), u1 = 0
 *   3. Triangular shape  u0'(x) = +c on (0,L/2), -c on (L/2,L), u1 = 0
 * for c in [0.05, 3.0] with N = 256, L = 1.0.
 */

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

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

int main(void) {
    double L = 1.0;
    int N = 256;
    int M = 2 * N;
    double h = L / N;
    double *P0 = (double *)malloc(M * sizeof(double));

    printf("%6s | %10s | %10s | %10s | %10s\n", "c", "T(const u1)", "T(parab)", "T(triang)", "T(u1)-2c");
    printf("-----------------------------------------------------------\n");
    for (int i = 1; i <= 24; i++) {
        double c = 0.125 * i;
        /* 1. Const velocity */
        for (int j = 0; j < M; j++) P0[j] = (j < N) ? c : -c;
        double t1 = simulate(P0, N, L, 4.0 * c + 4.0);
        /* 2. Parabola u0' = c*(1-2x) */
        for (int j = 0; j < M; j++) {
            double xi = (j + 0.5) * h;
            double x = (xi < L) ? xi : (2.0 * L - xi);
            P0[j] = c * (1.0 - 2.0 * x / L);
        }
        double t2 = simulate(P0, N, L, 4.0 * c + 4.0);
        /* 3. Triangle u0' = +c on (0,L/2), -c on (L/2,L) */
        for (int j = 0; j < M; j++) {
            double xi = (j + 0.5) * h;
            double x = (xi < L) ? xi : (2.0 * L - xi);
            P0[j] = (x < 0.5 * L) ? c : -c;
        }
        double t3 = simulate(P0, N, L, 4.0 * c + 4.0);
        printf("%6.3f | %10.4f | %10.4f | %10.4f | %+10.4f\n", c, t1, t2, t3, t1 - 2.0 * c);
    }
    free(P0);
    return 0;
}
