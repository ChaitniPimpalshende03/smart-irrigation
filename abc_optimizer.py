"""Artificial Bee Colony search for the water needed to reach the target moisture."""
import random

TARGET, MAX_LITRES = 70, 300


def optimize_irrigation(moisture, temp, rain, factor, bees=20, cycles=60, limit=10):
    def error(water):
        return abs(TARGET - (moisture + 0.5 * water / factor - 0.2 * temp + 0.8 * rain))

    def new_source():
        water = random.uniform(0, MAX_LITRES)
        return [water, error(water), 0]  # litres, error, failed trials

    sources = [new_source() for _ in range(bees)]
    best = min(sources, key=lambda s: s[1])[:2]

    def explore(i):
        nonlocal best
        water, err, trials = sources[i]
        other = random.choice(sources[:i] + sources[i + 1:])[0]
        new = min(MAX_LITRES, max(0, water + random.uniform(-1, 1) * (water - other)))
        new_err = error(new)
        sources[i] = [new, new_err, 0] if new_err < err else [water, err, trials + 1]
        if new_err < best[1]:
            best = [new, new_err]

    for _ in range(cycles):
        for i in range(bees):  # employed bees
            explore(i)
        weights = [1 / (1 + s[1]) for s in sources]
        for i in random.choices(range(bees), weights, k=bees):  # onlooker bees
            explore(i)
        for i in range(bees):  # scout bees replace exhausted sources
            if sources[i][2] > limit:
                sources[i] = new_source()

    return round(best[0], 2)
