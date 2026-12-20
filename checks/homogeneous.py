"""Exhaustive cross-check, independent of Lean. Python 3 standard library."""
import itertools
import unittest


def compose(a, b):
    return tuple(a[j] for j in b)


def orders(n):
    """All ordered pairs of permutations, including disconnected systems.

    For each f and each vertex j, store a bitset of permutations g with
    gf=fg and g(0)=j. Intersect the two bitsets to test homogeneity.
    """
    indices = tuple(range(n))
    maps = tuple(itertools.permutations(indices))
    sym = {}
    for f in maps:
        masks = [0] * n
        for i, g in enumerate(maps):
            if all(f[g[x]] == g[f[x]] for x in indices):
                masks[g[0]] |= 1 << i
        sym[f] = masks
    for a, b in itertools.product(maps, repeat=2):
        if not all(u & v for u, v in zip(sym[a], sym[b])):
            continue
        if compose(a, b) == compose(b, a):
            continue
        if any(a[m[x]] != x and b[m[x]] != x
               for x in indices for m in (a, b)):
            yield (b, a) if compose(a, a) == indices else (a, b)


def trace(w, opposite=True):
    j, s = 0, 1
    path = [(j, s)]
    for c in w:
        if c == 'D':
            s = -s
        else:
            j = (j + (s if opposite else 1)) % 3
        path.append((j, s))
    return path


def words(n):
    return {s for w in itertools.product('VD', repeat=n)
            if 'DD' not in (s := ''.join(w))}


class Checks(unittest.TestCase):
    def test_minimum(self):
        for n in range(1, 7):
            models = list(orders(n))
            print(f'{n} positions: {len(models)} ordered labeled solutions')
            self.assertEqual(len(models), 240 if n == 6 else 0)
            for r, p in models:
                ident = tuple(range(n))
                rr = compose(r, r)
                self.assertEqual(compose(r, rr), ident)
                self.assertEqual(compose(p, p), ident)
                self.assertEqual(compose(p, compose(r, p)), rr)
                for i in ident:
                    self.assertEqual({i, r[i], rr[i], p[i], r[p[i]], rr[p[i]]},
                                     set(ident))

    def test_history_controls(self):
        for n, count in enumerate([1, 2, 3, 5, 8, 13, 21]):
            self.assertEqual(len(words(n)), count)
        self.assertEqual(sum('DD' not in w + w for w in words(6)), 18)
        covers = set()
        for n in range(7):
            paths = {w: trace(w) for w in words(n)}
            full = {w for w, path in paths.items() if len(set(path)) == 6}
            returns = {w for w, path in paths.items() if path[0] == path[-1]}
            if n < 5:
                self.assertFalse(full)
            if n == 5:
                covers = full
                self.assertEqual(len(covers), 3)
                self.assertFalse(full & returns)
            if n == 6:
                tours = full & returns
                self.assertEqual(returns, tours | {'VVVVVV'})
                self.assertEqual(tours, {'VVDVVD', 'VDVVDV', 'DVVDVV'})
                self.assertEqual({w[:-1] for w in tours}, covers)
        self.assertEqual({w for w in words(6) if trace(w, False)[-1] == (0, 1)},
                         {'VVVVVV'})

    def test_two_step_relations(self):
        # Forgetting resolution gives all four endpoint types, but five histories.
        h = words(3)
        self.assertEqual([[sum(w[0] == a and w[-1] == b for w in h)
                           for b in 'VD'] for a in 'VD'], [[2, 1], [1, 1]])
        self.assertNotEqual(trace('VVV')[-1], trace('VDV')[-1])


if __name__ == '__main__':
    unittest.main(verbosity=2)
