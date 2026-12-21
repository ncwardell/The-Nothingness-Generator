"""Arithmetic, graph, numeral and physics checks for the generator."""
from itertools import permutations, product
import math
import unittest


def advance(v):
    j, sign = v
    return ((j + sign) % 3, sign)


def cross(v):
    j, sign = v
    return (j, -sign)


def recurrence(a, b, size):
    values = [0, 1]
    while len(values) < size:
        values.append(a * values[-1] + b * values[-2])
    return values


def histories(n, size=3, reverse=True, retrace=False):
    # Each word records the actual edges taken. Do not merge common endpoints.
    states = [((0, 1), None, ())]
    for _ in range(n):
        result = []
        for here, previous, word in states:
            j, sign = here
            step = sign if reverse else 1
            moves = [((j + step) % size, sign), cross(here)]
            for digit, dest in enumerate(moves):
                if retrace or dest != previous:
                    result.append((dest, here, word + (digit,)))
        states = result
    return states


class Checks(unittest.TestCase):
    def test_spectrum_bounds(self):
        # Rational enclosures for Proofs/Spectrum.lean. No measured inputs.
        from fractions import Fraction as F

        scale = 10**8
        l, h = F(161803398, scale), F(161803399, scale)
        self.assertLess(l*l, l+1)
        self.assertGreater(h*h, h+1)

        # Machin's identity, with alternating partial sums bracketing atan.
        def atan(q, n):
            return sum(F((-1)**i, (2*i+1)*q**(2*i+1)) for i in range(n))

        pi_lo = 16*atan(5, 8) - 4*atan(239, 3)
        pi_hi = 16*atan(5, 9) - 4*atan(239, 2)
        x_lo, x_hi = 1/(55*h+34), 1/(55*l+34)  # phi^(-10)
        b_lo, b_hi = 1-(h+5)*x_hi**2, 1-(l+5)*x_lo**2
        a, b = F(729734, scale), F(729735, scale)
        self.assertGreater(b_lo, 0)
        self.assertLess(5*pi_hi*a*a + b_hi*a - x_lo, 0)
        self.assertGreater(5*pi_lo*b*b + b_lo*b - x_hi, 0)
        self.assertGreater(a*(1+4*a), F(751034, scale))
        self.assertLess(b*(1+4*b), F(751036, scale))

        # Generate the excluded intervals by rounding inward between
        # adjacent signed couplings. The Lean proof rules out all other d.
        for d, c, gap in [(11, 4, (205169, 206769)), (17, -4, (3466852, 3492314))]:
            def band(s):
                den = [scale-s*v for v in (751034, 751036)]
                f = recurrence(1, 1, d+1)
                return [F(1000*(scale*f[d-1]+p*f[d]), t)
                        for p, t in [(161803398, max(den)), (161803399, min(den))]]

            self.assertEqual((math.ceil(band(c)[1]), math.floor(band(c+1)[0])), gap)

    def test_physics_equations(self):
        # Regression against the stated formulas, independent of reference data.
        phi = (1+math.sqrt(5))/2
        x = phi**-10
        b = 1-(phi**2+4)*x*x
        alpha = 2*x/(b+math.sqrt(b*b+20*math.pi*x))
        strong = 1/(2*phi**3+alpha)
        weak = phi/7+alpha**2
        muon = phi**11/(1-5*alpha*(1+4*alpha))
        planck = phi**(107+1/(4*math.pi))
        self.assertAlmostEqual(1/strong, 28*(weak-alpha**2)+2+alpha, places=12)
        for actual, expected in [(1/alpha, 137.036175688), (strong, 0.11793240949),
                                 (weak, 0.23120096390), (muon, 206.769582641),
                                 (planck, 2.38950649178e22)]:
            self.assertTrue(math.isclose(actual, expected, rel_tol=5e-11))

    def test_recurrence(self):
        f = recurrence(1, 1, 50)
        self.assertEqual(recurrence(-1, 1, 50),
                         [(-1)**(n+1) * x for n, x in enumerate(f)])
        for a, period in [(1, 6), (-1, 3)]:
            values = recurrence(a, -1, 50)
            self.assertEqual(values[period:], values[:-period])
            self.assertFalse(any(values[j:j+2] == [0, 1] for j in range(1, period)))

    def test_invariant_and_inverse(self):
        for k in range(-4, 5):
            def q(x, y):
                return x*x - k*x*y - y*y
            for u, v in product(range(-8, 9), repeat=2):
                x, y = k*u+v, u
                self.assertEqual(q(x, y), -q(u, v))
                self.assertEqual((y, x-k*y), (u, v))

    def test_prism(self):
        nodes = tuple(product(range(3), (1, -1)))
        for x in nodes:
            self.assertEqual(cross(cross(x)), x)
            self.assertEqual(advance(advance(advance(x))), x)
            self.assertEqual(cross(advance(cross(x))), advance(advance(x)))
        group = {nodes}
        while True:
            expanded = group | {tuple(map(move, perm)) for move in (advance, cross)
                                for perm in group}
            if expanded == group:
                break
            group = expanded
        self.assertEqual(len(group), 6)
        self.assertEqual({perm[0] for perm in group}, set(nodes))

    def test_internal_witness(self):
        def read(w, x):
            return int(x in (w, advance(w), advance(advance(w))))
        nodes = tuple(product(range(3), (1, -1)))
        for w, x in product(nodes, repeat=2):
            self.assertEqual(read(w, cross(x)), 1-read(w, x))
            for move in (advance, cross):
                self.assertEqual(read(move(w), move(x)), read(w, x))
        w, x = (1, 1), (0, 1)
        for _ in range(6):
            mate = cross(x)
            self.assertNotIn(w, (x, mate))
            self.assertEqual((read(w, x), read(w, mate)), (1, 0))
            w, x = advance(w), advance(x)
            self.assertEqual(cross(x), advance(advance(mate)))

    def test_traversal(self):
        start = (0, 1)
        def valid(route):
            return all(y in (advance(x), cross(x))
                       for x, y in zip(route, route[1:] + route[:1]))
        tours = [(start,) + p for p in permutations(
            [x for x in product(range(3), (1, -1)) if x != start])
            if valid((start,) + p)]
        self.assertEqual(len(tours), 3)
        self.assertIn((start, (1, 1), (2, 1), (2, -1), (1, -1), (0, -1)), tours)
        self.assertFalse(valid((start, (0, -1), (2, -1), (1, 1), (1, -1), (2, 1))))

    def test_histories(self):
        f = recurrence(1, 1, 16)
        for n in range(13):
            walks = histories(n)
            self.assertEqual(len(walks), f[n+2])
            self.assertLessEqual(len({x for x, _, _ in walks}), 6)
            self.assertEqual(len(histories(n, retrace=True)), 2**n)
            for size in (3, 4, 5):
                for reverse in (True, False):
                    self.assertEqual(len(histories(n, size, reverse)), f[n+2])
            values = []
            for _, _, word in walks:
                self.assertFalse(any(x and y for x, y in zip(word, word[1:])))
                values.append(sum(bit*f[n+1-i] for i, bit in enumerate(word)))
            self.assertEqual(sorted(values), list(range(f[n+2])))

    def test_loshi(self):
        # L5 applies here to complete, isolated groups of two or more words.
        names = 'Eksah Eklahk Lo Loshi Sheklahk Shiloshi Syn'.split()
        f = recurrence(1, 1, 10)
        def parse(group):
            tokens = group.split()
            if len(tokens) < 2 or any(x not in names for x in tokens):
                return None
            indices = [names.index(x)+2 for x in tokens]
            if any(i-j < 2 for i, j in zip(indices, indices[1:])):
                return None
            return sum(f[i] for i in indices)
        self.assertEqual(parse('Lo Eksah'), 4)
        self.assertEqual(parse('Loshi Eksah'), 6)
        for phrase in ('Eksah Loshi', 'Loshi Lo', 'Lo Lo', 'Lo, Eksah',
                       'Vahk shi Eksah Loshi', 'Syn', 'Vahk Lo'):
            self.assertIsNone(parse(phrase))


if __name__ == '__main__':
    unittest.main(verbosity=2)
