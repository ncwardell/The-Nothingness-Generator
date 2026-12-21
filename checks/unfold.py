"""Reconstruct from pair-equality answers. Words are in execution order."""


def probe(depth, same_pair):
    """Return the first period or None if the data still admit an open chain.

    same_pair(u, v) compares endpoints of words from one root, ignoring pole.
    The two probes have maximum length depth. No size is supplied.
    """
    for n in range(3, 2 * depth):
        i = (n + 2) // 2
        if same_pair('R' * i, 'P' + 'R' * (n - i)):
            return n
    return None


def locate(word, period=None):
    """With no confirmed period the coordinate is provisional."""
    position, side = 0, 1
    for action in word:
        if action == 'R':
            position += side
        elif action == 'P':
            side = -side
        else:
            raise ValueError(action)
    return (position if period is None else position % period, side)


def rebuild(period):
    """For each reconstructed site list its advance and its mate, in order."""
    if period < 3:
        raise ValueError('Recognition requires at least three pairs')
    return {(i, side): (((i + side) % period, side), (i, -side))
            for i in range(period) for side in (1, -1)}


if __name__ == '__main__':
    # A sample hiding the size, labels and transitions from probe().
    advance = (1, 2, 3, 4, 0, 9, 5, 6, 7, 8)
    mate = (5, 6, 7, 8, 9, 0, 1, 2, 3, 4)

    def visit(word):
        x = 0
        for op in word:
            x = (advance if op == 'R' else mate)[x]
        return x

    def same(u, v):
        return visit(u) in (visit(v), mate[visit(v)])

    for d in range(1, 5):
        k = probe(d, same)
        if k is None:
            print(f'Depth {d} leaves the component open or longer than {2*d-1}.')
        else:
            print(f'Depth {d} identifies period {k} and {len(rebuild(k))} sites.')
            for point, (next_point, partner) in rebuild(k).items():
                print(f'{point} advances to {next_point} and pairs with {partner}')
            break
