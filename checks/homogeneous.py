"""Exhaustive cross-check, independent of Lean. Python 3 standard library."""
import itertools
import unittest

if __package__:
    from .unfold import locate, probe, rebuild
else:
    from unfold import locate, probe, rebuild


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
        yield a, b


def counts(a, b, start, length):
    """Keep multiplicities for identical endpoints, rejecting two-step returns."""
    states = [(None, start)]
    output = [1]
    for _ in range(length):
        states = [(x, move[x]) for prev, x in states for move in (a, b)
                  if move[x] != prev]
        output.append(len(states))
    return output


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


def polar_paths(r, p):
    """All distinct joint states seen from a pair before its orbit repeats."""
    for x in range(len(r)):
        seen = set()
        a, b = x, p[x]
        while (a, b) not in seen:
            seen.add((a, b))
            a, b = r[a], r[b]
        yield seen


def matching(n):
    return tuple((x + n // 2) % n for x in range(n))


def orbit(r, w):
    reached = set()
    while w not in reached:
        reached.add(w)
        w = r[w]
    return reached


def invariant_pair_test(r, p):
    """Search for an unordered reference and targets in different symmetry orbits.

    A relation can distinguish the inputs exactly when no symmetry fixing
    the reference pair as a set takes one target to its mate.
    """
    group = [f for f in itertools.permutations(range(len(r)))
             if compose(f, r) == compose(r, f) and compose(f, p) == compose(p, f)]
    return any(not any(f[w] in (w, p[w]) and f[x] == p[x] for f in group)
               for w in range(len(r)) for x in range(len(r)))


class Checks(unittest.TestCase):
    def test_minimum(self):
        for n in range(1, 7):
            ident = tuple(range(n))
            forked = alternating = 0
            for a, b in orders(n):
                fork = any(a[m[x]] != x and b[m[x]] != x
                           for x in ident for m in (a, b))
                both = compose(a, a) == compose(b, b) == ident
                self.assertEqual(fork, not both)
                if both:
                    alternating += 1
                    self.assertEqual(counts(a, b, 0, 7), [1] + [2] * 7)
                    # Compose only for enumerating the sites, not the paths.
                    r, p = compose(a, b), b
                else:
                    forked += 1
                    r, p = (b, a) if compose(a, a) == ident else (a, b)
                rr = compose(r, r)
                self.assertEqual(compose(r, rr), ident)
                self.assertEqual(compose(p, p), ident)
                self.assertEqual(compose(p, compose(r, p)), rr)
                for i in ident:
                    self.assertEqual({i, r[i], rr[i], p[i], r[p[i]], rr[p[i]]},
                                     set(ident))
            print(f'{n} positions: {forked} forked, {alternating} alternating')
            self.assertEqual((forked, alternating), (240, 120) if n == 6 else (0, 0))

    def test_local_separation(self):
        # Fix one matching, covering all fixed-point-free involutions up to
        # relabeling. Include every total advance, even non-bijections.
        for n in (2, 4, 6):
            k = n // 2
            sites = range(n)
            p = tuple((x + k) % n for x in sites)
            spaced = opened = 0
            for r in itertools.product(sites, repeat=n):
                if not all(r[x] % k != x % k and r[r[x]] % k != x % k
                           for x in sites):
                    continue
                spaced += 1
                self.assertTrue(all(counts(r, p, x, 2)[2] == 3 for x in sites))
                split = [r[p[x]] % k != r[x] % k for x in sites]
                if not any(split):
                    continue
                opened += 1
                self.assertTrue(all(split))
                for x in sites:
                    self.assertEqual(r[r[r[x]]], x)
                    self.assertEqual(p[r[p[x]]], r[r[x]])
            self.assertEqual((spaced, opened), (136, 8) if n == 6 else (0, 0))
            print(f'{n} sites, fixed matching: {spaced} spaced, {opened} split')

    def test_nested_records(self):
        # Reduce a history from the leaves upward, keeping the two roles ordered.
        def observe(path):
            while len(path) > 1:
                path = list(zip(path, path[1:]))
            return path[0]

        echo = (1, 0, 3, 2)
        for x in range(4):
            path = [x]
            for _ in range(10):
                path.append(echo[path[-1]])
            for n in range(9):
                v = observe(path[:n + 1])
                reverse = [path[n]]
                for _ in range(n):
                    reverse.append(echo[reverse[-1]])
                self.assertEqual(v, observe(reverse[::-1]))
                self.assertNotEqual(v, observe(path[1:n + 2]))
                self.assertEqual(v, observe(path[2:n + 3]))

    def test_syn(self):
        # Fix a matching, permit all total advances, and check the three
        # imported observation constraints before testing any conclusion.
        for n in (2, 4, 6):
            sites = range(n)
            p = matching(n)
            passed = 0
            for r in itertools.product(sites, repeat=n):
                if not all(len({x, r[x], r[r[x]]}) == 3 for x in sites):
                    continue
                if not all(r[r[x]] in (x, p[x]) or r[p[r[x]]] in (x, p[x])
                           for x in sites):
                    continue
                if any(p[x] in orbit(r, x) for x in sites):
                    continue
                passed += 1
                for x in sites:
                    outer = {x}
                    todo = [x]
                    while todo:
                        a = todo.pop()
                        for y in (r[a], p[a]):
                            if y not in outer:
                                outer.add(y)
                                todo.append(y)
                    inner = orbit(r, x)
                    inner |= {p[y] for y in inner}
                    self.assertEqual(inner == outer, x in orbit(r, r[x]))
                    self.assertEqual(r[p[x]] in inner, inner == outer)
            self.assertEqual(passed, 8 if n == 6 else 0)

    def test_syn_questions(self):
        # On a reflection-symmetric interval, every predicate of one
        # candidate invariant under reflection depends only on distance.
        for radius in range(1, 9):
            outer = range(-radius, radius + 1)
            inner = range(radius + 1)
            for q in itertools.product((False, True), repeat=radius + 1):
                self.assertEqual(any(q[abs(t)] for t in outer),
                                 any(q[abs(t)] for t in inner))
            self.assertEqual(len(set(outer) & {-1, 1}), 2)
            self.assertEqual(len(set(inner) & {-1, 1}), 1)

    def test_syn_endpoint(self):
        # No advance is discarded for merging, missing replies, or short
        # cycles. Distinctness is tested separately from equality of sets.
        for n in (2, 4, 6):
            p = matching(n)
            k = n // 2
            sites = range(n)
            strong = weak = 0
            for r in itertools.product(sites, repeat=n):
                def neighbors(u):
                    return {r[u] % k, r[p[u]] % k}

                if not all(neighbors(r[r[x]]) == {x % k, r[x] % k} for x in sites):
                    continue
                weak += 1
                if not all(x % k != r[x] % k for x in sites):
                    continue
                strong += 1
                for x in sites:
                    a, b, c = x, r[x], r[r[x]]
                    self.assertEqual(r[c], a)
                    self.assertEqual(r[p[a]], p[c])
                    self.assertEqual(len({a, b, c, p[a], p[b], p[c]}), 6)
                    self.assertEqual(neighbors(a), {b % k, c % k})
                    self.assertEqual(neighbors(b), {a % k, c % k})
            print(f'{n} sites: matching sets {weak}, distinct endpoint reports {strong}')
            self.assertEqual((weak, strong), {2:(4,0), 4:(24,0), 6:(168,8)}[n])

    def test_blind_reconstruction(self):
        # Input to probe consists solely of word comparisons. Use the
        # original permutations only for validation and to answer queries.

        for n in (6, 8):
            p = matching(n)
            half = n // 2
            tested = 0
            for r in itertools.permutations(range(n)):
                if not all(len({x % half, r[x] % half, r[r[x]] % half}) == 3
                           and x % half in (r[r[x]] % half, r[p[r[x]]] % half)
                           for x in range(n)):
                    continue
                tested += 1

                def visit(word):
                    x = 0
                    for b in word:
                        x = (r if b == 'R' else p)[x]
                    return x

                def same(u, v):
                    self.assertLessEqual(max(len(u), len(v)), depth)
                    return visit(u) % half == visit(v) % half

                for depth in range(1, half + 1):
                    k = probe(depth, same)
                    if k is not None:
                        break
                self.assertEqual(k, half)
                self.assertEqual(depth, half // 2 + 1)
                graph = rebuild(k)
                actual = {(i, side): visit('R' * i + ('P' if side < 0 else ''))
                          for i, side in graph}
                self.assertEqual(set(actual.values()), set(range(n)))
                for site, (a, b) in graph.items():
                    self.assertEqual((actual[a], actual[b]), (r[actual[site]], p[actual[site]]))
                for size in range(8):
                    for word in itertools.product('RP', repeat=size):
                        self.assertEqual(actual[locate(word, k)], visit(word))
            self.assertEqual(tested, {6: 8, 8: 48}[n])

    def test_view_thresholds(self):

        # Build the endpoint partitions of all legal histories through d.
        # Compare equality classes independently of names and site numbers.
        def view(k, d, see_pair):
            ids = {}
            report = []
            level = [(0, False, False)]
            for _ in range(d + 1):
                following = []
                for i, pole, crossed in level:
                    pos = i if k is None else i % k
                    key = pos if see_pair else (pos, pole)
                    report.append(ids.setdefault(key, len(ids)))
                    following.append((i + (-1 if pole else 1), pole, False))
                    if not crossed:
                        following.append((i, not pole, True))
                level = following
            return report

        for d in range(2, 11):
            for see_pair in (True, False):
                line = view(None, d, see_pair)
                for k in range(3, 24):
                    bound = 2*d - (1 if see_pair else 2)
                    self.assertEqual(view(k, d, see_pair) == line, k > bound)
            self.assertIsNone(probe(d, lambda u, v: False))

    def test_output_pair(self):
        # Recognition and replies imply invertibility (Origins.localModel
        # and Syn.inverse). Fix the matching by naming, then try every
        # permutation. Infer output mates from the data before using R³P.
        for n, expected in [(2, (0, 0)), (4, (0, 0)), (6, (8, 8)), (8, (48, 0))]:
            sites = range(n)
            p = matching(n)

            def records(r, mates):
                label = [min(i, mates[i]) for i in sites]
                result = {}
                for a in sites:
                    b, c = r[a], r[r[a]]
                    u, v = label[a], label[b]
                    if len({u, v, label[c]}) != 3:
                        return None
                    if u not in (label[c], label[r[mates[b]]]):
                        return None
                    self.assertNotIn((u, v), result)
                    result[u, v] = c
                return result

            allowed = fixed = 0
            for r in itertools.permutations(sites):
                inputs = records(r, p)
                if inputs is None:
                    continue
                allowed += 1
                q = [None] * n
                for (u, v), c in inputs.items():
                    q[c] = inputs[v, u]
                q = tuple(q)
                self.assertTrue(all(q[q[x]] == x != q[x] for x in sites))
                self.assertIsNotNone(records(r, q))
                self.assertEqual(q, compose(r, compose(r, compose(r, p))))
                self.assertIsNotNone(records(r, compose(r, p)))
                # All passing examples through eight sites are connected.
                self.assertEqual(orbit(r, 0) | orbit(r, p[0]), set(sites))
                self.assertEqual(any(q[x] == p[x] for x in sites), q == p)
                fixed += q == p
            self.assertEqual((allowed, fixed), expected)
            print(f'{n} sites: {allowed} pass local tests, {fixed} keep original pairs')

    def test_syn_viewpoint(self):
        # Longer closed rings and the two open rays agree at the middle.
        for size in range(3, 60):
            for x in range(size):
                a, b, c = x, (x + 1) % size, (x + 2) % size

                def neighbors(i):
                    return {(i - 1) % size, (i + 1) % size}

                self.assertEqual(neighbors(b), {a, c})
                self.assertEqual(neighbors(c) == {a, b}, size == 3)
                self.assertEqual(neighbors(a) == {b, c}, size == 3)
        for x in range(-10, 11):
            self.assertEqual({x, x + 2}, {(x + 1) - 1, (x + 1) + 1})
            self.assertNotEqual({x, x + 1}, {(x + 2) - 1, (x + 2) + 1})

    def test_syn_meeting_time(self):
        # Include even cycles, where the references may meet halfway around.
        for k in range(3, 21):
            for i, j in itertools.product(range(k + 1), repeat=2):
                self.assertEqual(i % k == (-j) % k, (i + j) % k == 0)
            first = next(i for i in range(1, k + 1) if i % k == (-i) % k)
            self.assertEqual(first, k if k % 2 else k // 2)

    def test_shiloshi(self):
        # Each act retains only its two participants. The readout also
        # works when its arguments are presented in the opposite order.
        def resolves(a, b, c):
            left, right = {a, b}, {b, c}
            return len(left) == len(right) == 2 and left & right == {b}

        for n in (2, 4, 6):
            sites = range(n)
            p = matching(n)
            half = n // 2
            counts_by_stage = [0, 0, 0]
            for r in itertools.product(sites, repeat=n):
                # Path starts at 0 without loss of generality by relabeling.
                path = [0]
                for _ in range(n + 2):
                    path.append(r[path[-1]])
                end = next(i for i in range(1, n + 1) if path[i] in path[:i])
                start = path.index(path[end])
                length = end - start
                windows = list(zip(path, path[1:], path[2:]))
                ok = [resolves(*w) for w in windows]
                self.assertEqual(all(ok), length > 2)
                if len(set(r)) == n:
                    self.assertEqual(ok[0], length > 2)
                for i, success in enumerate(ok):
                    if success and i + 3 > n:
                        self.assertGreaterEqual(i, start)
                        self.assertGreater(length, 2)
                # For the sharper bound, verify self-recognition at all sites.
                if any(p[z] in orbit(r, z) for z in sites):
                    continue
                self.assertEqual(ok, [resolves(*(v % half for v in w)) for w in windows])
                for i, success in enumerate(ok):
                    if success and i + 3 > half:
                        self.assertGreaterEqual(i, start)
                        self.assertGreater(length, 2)
                if not all(r[r[z]] in (z, p[z]) or r[p[r[z]]] in (z, p[z])
                           for z in path[:end]):
                    continue
                counts_by_stage[0] += 1
                counts_by_stage[1] += ok[0]
                counts_by_stage[2] += ok[1]
                if n == 6 and ok[1]:
                    for z in sites:
                        self.assertEqual(r[r[r[z]]], z)
                        self.assertEqual(p[r[p[z]]], r[r[z]])
            print(f'{n} sites, start 0: eligible, first test, second test = {counts_by_stage}')
            if n == 6:
                self.assertEqual(counts_by_stage[2], 8)

    def test_perspective(self):
        r = (1, 2, 0, 5, 3, 4)
        inverse = tuple(r.index(z) for z in range(6))
        p = matching(6)

        def arm(step, x):
            # All paths here have period three.
            return (x % 3, step[x] % 3, step[step[x]] % 3)

        def choose(current, destination):
            return current if r[current] % 3 == destination % 3 else p[current]

        for x in range(6):
            self.assertEqual(inverse[x], p[r[p[x]]])
            self.assertEqual({arm(r, x), arm(inverse, x)},
                             {arm(r, p[x]), arm(inverse, p[x])})
            for u in (x, p[x]):
                for f in (r[x], p[r[x]]):
                    self.assertEqual(choose(u, f), x)
                for b in (inverse[x], p[inverse[x]]):
                    self.assertEqual(choose(u, b), p[x])

    def test_renewal(self):
        # No coverage, connectivity, or permutation filter. Answers are
        # required only on a single returning orbit.
        for n in (2, 4, 6):
            sites = range(n)
            p = matching(n)
            passed = renewing = 0
            for r in itertools.product(sites, repeat=n):
                reached = [orbit(r, w) for w in sites]
                if any(p[x] in reached[x] for x in sites):
                    continue
                starts = [x for x in sites if x in reached[r[x]] and r[r[x]] != x]
                if not starts:
                    continue
                renewing += 1
                self.assertGreaterEqual(n, 6)
                answered = [r[r[y]] in (y, p[y]) or r[p[r[y]]] in (y, p[y])
                            for y in sites]
                if not any(all(answered[y] for y in reached[x]) for x in starts):
                    continue
                passed += 1
                for y in sites:
                    self.assertEqual(r[r[r[y]]], y)
                    self.assertEqual(r[p[r[y]]], p[y])
                    self.assertTrue(all((u in reached[y]) != (p[u] in reached[y])
                                        for u in sites))
            print(f'{n} sites: {renewing} self-tests with renewal, {passed} with replies')
            self.assertEqual(passed, 8 if n == 6 else 0)

    def test_lo_readings(self):
        # Enumerate all invariant binary relations on (unordered pair, site)
        # by assigning one bit per orbit of inputs under relabeling.
        r = (1, 2, 0, 5, 3, 4)
        p = matching(6)
        group = [f for f in itertools.permutations(range(6))
                 if compose(f, r) == compose(r, f) and compose(f, p) == compose(p, f)]
        inputs = set(itertools.product(range(3), range(6)))
        classes = {frozenset((f[w] % 3, f[x]) for f in group) for w, x in inputs}
        self.assertEqual(sorted(map(len, classes)), [6, 6, 6])
        off = sorted((w, x) for w, x in inputs if w != x % 3)
        valid = set()
        for bits in itertools.product((False, True), repeat=len(classes)):
            read = {v: bit for cls, bit in zip(classes, bits) for v in cls}
            self.assertTrue(all(read[w, w] == read[w, p[w]] for w in range(3)))
            picks = sum(read[w, x] != read[w, p[x]] for w, x in off)
            self.assertIn(picks, (0, len(off)))
            if picks:
                valid.add(tuple(read[key] for key in off))
        toward = tuple(r[x] % 3 == w for w, x in off)
        self.assertEqual(valid, {toward, tuple(not b for b in toward)})

    def test_reference(self):
        for n in (2, 4, 6):
            sites = range(n)
            p = matching(n)
            surveyed = passed = reciprocal = 0
            for r in itertools.product(sites, repeat=n):
                reached = [orbit(r, w) for w in sites]

                def reads(w, x):
                    return (x in reached[w]) != (p[x] in reached[w])

                full = [all(reads(w, x) for x in sites) for w in sites]
                repeat = [full[w] and reads(r[w], w) for w in sites]
                anchor = any(repeat[w] and repeat[p[w]] for w in sites)
                self.assertEqual(anchor, all(full))
                if not anchor:
                    continue
                surveyed += 1
                test = invariant_pair_test(r, p)
                self.assertEqual(test, any(r[p[x]] not in (r[x], p[r[x]]) for x in sites))
                if all(r[r[x]] in (x, p[x]) or r[p[r[x]]] in (x, p[x]) for x in sites):
                    progress = any(r[r[x]] != x for x in sites)
                    self.assertEqual(test, progress)
                    if progress:
                        reciprocal += 1
                        self.assertTrue(all(r[p[r[x]]] == p[x] for x in sites))
                if test:
                    passed += 1
                    self.assertTrue(all(r[x] not in (x, p[x]) and
                                        r[r[x]] not in (x, p[x]) for x in sites))
            print(f'{n} sites: {surveyed} repeatable surveys, {passed} also pass pair test')
            self.assertEqual(reciprocal, 8 if n == 6 else 0)
            self.assertEqual((surveyed, passed), {2:(1,0), 4:(2,0), 6:(16,8)}[n])

    def test_repeat_original_pair(self):
        r = (0, 0, 3, 2)
        p = matching(4)
        self.assertTrue(invariant_pair_test(r, p))
        for ref in (1, 3):
            for x in range(4):
                w, a, b = ref, x, p[x]
                seen = set()
                while (w, a, b) not in seen:
                    seen.add((w, a, b))
                    self.assertNotEqual(a in orbit(r, w), b in orbit(r, w))
                    w, a, b = r[w], r[a], r[b]
        self.assertFalse(orbit(r, r[1]) & {1, 3})

    def test_visibility(self):
        for n in (2, 4, 6):
            p = matching(n)
            for r in itertools.product(range(n), repeat=n):
                pairs = set().union(*polar_paths(r, p))
                delayed = any(b not in (a, p[a]) for a, b in pairs)
                opens = any(r[p[x]] not in (r[x], p[r[x]]) for x in range(n))
                self.assertEqual(delayed, opens)
                if all(a != b for a, b in pairs):
                    self.assertEqual(not delayed, compose(p, r) == compose(r, p))

    def test_retention_controls(self):
        for r, single, double, visible in [
                ((1, 0, 2, 3), False, False, True),
                ((1, 0, 3, 2, 6, 7, 5, 4), True, False, True),
                ((1, 2, 0, 4, 5, 3), True, True, False)]:
            p = matching(len(r))
            side = lambda z: z < len(r) // 2
            self.assertTrue(all(side(x) == side(r[x]) != side(p[x]) for x in p))
            self.assertEqual(single, all(r[x] not in (x, p[x]) for x in p))
            self.assertEqual(double, all(r[r[x]] not in (x, p[x]) for x in p))
            self.assertEqual(visible, any(r[p[x]] not in (r[x], p[r[x]]) for x in p))

    def test_arbitrary_maps(self):
        # No assumptions of symmetry, distinct moves, or invertibility.
        for n in range(1, 5):
            passed = 0
            for a, b in itertools.product(itertools.product(range(n), repeat=n), repeat=2):
                if not all(counts(a, b, x, 2)[2] == 3 for x in range(n)):
                    continue
                passed += 1
                for x in range(n):
                    self.assertEqual(counts(a, b, x, 8), [1,2,3,5,8,13,21,34,55])
            print(f'{n} positions: {passed} pairs pass the local count test')
        self.assertEqual(counts((0, 1), (1, 1), 0, 3), [1,2,3,2])

    def test_witness_policy(self):
        # Normalize the witness to (0, +1). The target then has four possible
        # relative positions outside the witness pair.
        inputs = list(itertools.product((1, 2), (1, -1)))
        legal = {trace(s)[-1]: s[0] for s in words(2)}
        self.assertEqual(len(legal), 3)
        trackers = []
        symmetric = []
        for actions in itertools.product('VD', repeat=4):
            rule = dict(zip(inputs, actions))
            if any(rule[z] != move for z, move in legal.items()):
                continue
            trackers.append(rule)
            if all(rule[j, s] == rule[-j % 3, -s] for j, s in inputs):
                symmetric.append(rule)
        self.assertEqual(len(trackers), 2)
        self.assertEqual(len(symmetric), 1)
        self.assertEqual({k for k, v in symmetric[0].items() if v == 'D'},
                         {(1, 1), (2, -1)})
        # At an offset of one turn the weaker tracker just repeats that offset.
        self.assertEqual({f[1, 1] for f in trackers}, {'V', 'D'})

    def test_shared_boundary(self):
        for a, b in itertools.product((0, 1), repeat=2):
            blocks = ['VVVVVV', 'DVVDVV']
            path = trace(blocks[a] + blocks[b])
            self.assertEqual((path[6], path[4]), ((0, 1), (1, 1)))
            self.assertEqual(path[7][1] != path[5][1], bool(b))
            self.assertEqual((path[12], path[10]), ((0, 1), (1, 1)))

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
