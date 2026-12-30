"""Checks the explicit solution for u0 = 0, u1 = c in Proposition 8 (exact rational arithmetic, L = 1)
and, through it, the formula T_stop = c + ceil(c - 1/2)."""
from fractions import Fraction as F
from math import ceil
import random
a = F(1, 2)
q = lambda x: x * (1 - x) / 2
J = lambda b, z: b * z - z * z / 2


def u(c, t, x):
    """Displacement in Proposition 8; None after the stop."""
    r = min(x, 1 - x)
    while c > 1 and t >= 2:
        t -= 2; c -= 1
    if t <= min(c, a):
        return J(c, min(t, r))
    if c <= a:
        return J(c, min(c, r))
    b = c - a
    if t <= 3 * a:
        return q(x) + b * max(-r, min(r, a - (t - a)))
    s = min(t - 3 * a, b)
    return a * a / 2 - a * b + J(b, max(s, a - r))


def T(c):
    return c + ceil(c - a)


rng = random.Random(3)
h = F(1, 10**6)
tested = moving = 0
for c in [F(k, 40) for k in range(1, 140)] + [F(1, 2) + F(1, 1000), F(3, 2) + F(1, 1000)]:
    # scheme identity on characteristic squares: u(N) + u(S) - u(E) - u(W) = -h^2 f, exact where u is a
    # polynomial of degree 2; squares that meet a line of kinks are tested in the next loop
    for _ in range(60):
        t = F(rng.randrange(1, 10**5), 10**5) * (T(c) + 1); x = F(rng.randrange(1, 10**5), 10**5)
        if t <= 2 * h or min(x, 1 - x) <= 2 * h: continue
        box = u(c, t + h, x) + u(c, t - h, x) - u(c, t, x + h) - u(c, t, x - h)
        v = (u(c, t + h, x) - u(c, t - h, x)) / (2 * h)
        v1 = (u(c, t + 2 * h, x) - u(c, t, x)) / (2 * h)
        f = -box / h**2
        assert abs(f) <= 1, (c, t, x, f)
        if v > 2 * h: assert f == 1 or v1 != v and f >= -1, (c, t, x, v, f)
        if v < -2 * h: assert f == -1, (c, t, x, v, f)
        if t > T(c) + h: assert v == 0
        tested += 1; moving += v != 0
    # total impulse over large characteristic squares (integral form, sees concentrated terms):
    # |u(N)+u(S)-u(E)-u(W)| <= area/2 = H^2 because |f| <= 1
    for _ in range(60):
        H = F(rng.randrange(1, 500), 1000)
        t = H + F(rng.randrange(0, 1000), 1000) * T(c); x = H + F(rng.randrange(0, 1001), 1000) * (1 - 2 * H)
        assert abs(u(c, t + H, x) + u(c, t - H, x) - u(c, t, x + H) - u(c, t, x - H)) <= H * H
    # motion just before T, rest after T
    e = F(1, 10**4)
    assert any(u(c, T(c) - e, F(i, 200)) != u(c, T(c) - 2 * e, F(i, 200)) for i in range(201))
    assert all(u(c, T(c), F(i, 200)) == u(c, T(c) + k * e, F(i, 200)) for i in range(201) for k in (1, 50, 9000))
    # initial data and ends
    assert all(u(c, F(0), F(i, 50)) == 0 for i in range(51)) and u(c, T(c) / 3, F(0)) == 0 == u(c, T(c) / 3, F(1))
print("explicit solution for constant velocity: 141 values of c,", tested, "points,", moving, "of them moving: OK")
for k in range(4):
    c = k + F(1, 2) + F(1, 100)
    print("c =", float(c), " T =", float(T(c)), " osc(P0) + L/2 - T =", float(2 * c + F(1, 2) - T(c)))
