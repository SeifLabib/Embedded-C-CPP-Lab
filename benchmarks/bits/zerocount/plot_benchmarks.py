#!/usr/bin/env python3
"""Check and plot the ESP32-P4 zero-count benchmarks (Python 3.10+, Matplotlib).

Timing data: results/zerocount_{O0,Og,Os,O2}_360MHz.csv
Optional symbol data: code_sizes_O2.csv beside this script, or --code-sizes PATH.
The popcount CSV schema is preserved. For example, 32,ctz_debruijn,44
means a 44-byte function for 32-bit CTZ. Lookup data is accounted for separately.
"""
import argparse
import csv
import itertools
import math
from pathlib import Path
from statistics import median

ROOT = Path(__file__).resolve().parent
LEVELS = ("O0", "Og", "Os", "O2")
WIDTHS = (8, 16, 32, 64)
OPS = ("clz", "ctz")
DISTS = ("single", "dense", "random_exact")
HEADER = "bits,operation,zero_count,distribution,algorithm,min,median,max".split(",")
LABEL = {"shift": "Shift", "lut": "LUT", "debruijn": "De Bruijn",
         "builtin": "Builtin", "naive": "Naive", "binary": "Binary",
         "popcount": "Popcount", "tie": "Tie"}
COLORS = {"shift": "#1366AA", "lut": "#007C6D", "debruijn": "#7742A9",
          "builtin": "#C1511D", "naive": "#6B7A8D", "binary": "#AF3266",
          "popcount": "#987209", "tie": "#A6AFB9"}
INK, MUTED, GRID = "#152944", "#465E74", "#D7E1EB"


def algorithms(bits):
    return ("naive", "shift", "binary", "lut", "builtin", "popcount") + (
        ("debruijn",) if bits == 32 else ())


def expected_keys():
    for b, op in itertools.product(WIDTHS, OPS):
        for z, dist, alg in itertools.product(range(b + 1), DISTS, algorithms(b)):
            yield b, op, z, dist, alg
        for alg in algorithms(b) + ("baseline",):
            yield b, op, -1, "uniform_random", alg


def load(path):
    missing = set(expected_keys())
    values, spread = {}, []
    with path.open(encoding="utf-8-sig", newline="") as stream:
        rows = csv.reader(stream)
        if next(rows, None) != HEADER:
            raise ValueError(f"{path}: expected {','.join(HEADER)}")
        for i, row in enumerate(rows, 2):
            try:
                b, op, z, dist, alg, low, mid, high = row
                key = (int(b), op, int(z), dist, alg)
                lo, m, hi = map(float, (low, mid, high))
            except ValueError as error:
                raise ValueError(f"{path}:{i}: malformed record") from error
            if key not in missing:
                raise ValueError(f"{path}:{i}: duplicate or unexpected {key}")
            if not (0 < lo <= m <= hi and math.isfinite(hi)):
                raise ValueError(f"{path}:{i}: invalid timing order or value")
            missing.remove(key)
            values[key] = m
            spread.append((hi - lo) / m)
    if missing:
        raise ValueError(f"{path}: {len(missing)} missing records, including {min(missing)}")
    wins = sum(values[32, op, z, dist, "debruijn"] < values[32, op, z, dist, "builtin"]
               for op, z, dist in itertools.product(OPS, range(32), DISTS))
    print(f"{path.name}: {len(values):,} valid rows | median spread {median(spread):.3%}"
          f" | 32-bit De Bruijn beats builtin on {wins}/192 nonzero controlled cases")
    return values


# These are data bytes, separate from the function sizes reported by nm.
# CLZ and CTZ have individual byte LUTs and share one De Bruijn table.
TABLE_BYTES = {"lut": 256, "debruijn": 32}


def load_sizes(path):
    """Return {(width, operation, algorithm): code_bytes} for the -O2 build."""
    required = {(b, op, a) for b in WIDTHS for op in OPS for a in algorithms(b)}
    allowed = required | {(b, op, "baseline") for b in WIDTHS for op in OPS}
    sizes = {}
    with path.open(encoding="utf-8-sig", newline="") as stream:
        rows = csv.reader(stream, strict=True)
        header = [s.strip().lower() for s in next(rows, [])]
        columns = {"bits", "algorithm", "bytes"}
        if len(set(header)) != len(header) or set(header) not in (columns, columns | {"operation"}):
            raise ValueError(f"{path}: expected bits,algorithm,bytes or bits,operation,algorithm,bytes")
        for fields in rows:
            if not fields or not any(f.strip() for f in fields):
                continue
            try:
                row = dict(zip(header, (s.strip().lower() for s in fields), strict=True))
                name = row["algorithm"]
                op = row.get("operation", "")
                if name.startswith(("clz_", "ctz_")):
                    prefix, name = name.split("_", 1)
                    if op and op != prefix:
                        raise ValueError("operation conflicts with the algorithm prefix")
                    op = prefix
                if op not in OPS:
                    raise ValueError("use clz_ or ctz_ in the algorithm name, e.g. clz_shift")
                key = int(row["bits"]), op, name
                size = int(row["bytes"])
                if key not in allowed:
                    raise ValueError(f"unknown function {key}")
                if size <= 0 or key in sizes:
                    raise ValueError(f"nonpositive or duplicate function size for {key}")
                sizes[key] = size
            except ValueError as exc:
                raise ValueError(f"{path}:{rows.line_num}: {exc}") from exc

    missing = required - sizes.keys()
    if missing:
        raise ValueError(f"{path}: {len(missing)} missing function sizes, including {min(missing)}")
    print(f"{path.name}: {len(required)} function sizes, {len(sizes) - len(required)} baselines")
    return sizes


def fastest(data, bits, op, count, distribution):
    times = {a: data[bits, op, count, distribution, a] for a in algorithms(bits)}
    best = min(times.values())
    winners = [a for a, cycles in times.items() if cycles == best]
    return (winners[0] if len(winners) == 1 else "tie"), best


def title(fig, text, subtitle):
    fig.text(.055, .94, text, size=21, weight="bold", color=INK, va="top")
    fig.text(.055, .868, subtitle, size=11.5, color=MUTED, va="top")


def save(fig, path):
    fig.savefig(path, dpi=165, facecolor="white")
    plt.close(fig)
    print(f"Wrote {path.name}")


def uniform(data, out):
    fig = plt.figure(figsize=(12, 7.2))
    title(fig, "Fastest implementation on uniform random inputs",
          "ESP32-P4  /  360 MHz     •     Median cycles per call, including benchmark overhead")
    ax = fig.add_axes([.055, .09, .89, .67])
    ax.set(xlim=(-.8, 4), ylim=(8, -.5))
    ax.axis("off")
    for j, level in enumerate(LEVELS):
        ax.text(j + .5, -.25, "-" + level, weight="bold", ha="center", color=INK, size=13)
    for i, (op, bits) in enumerate(itertools.product(OPS, WIDTHS)):
        ax.text(-.76, i + .5, f"{op.upper()}   {bits} bit", va="center", color=INK,
                weight="bold", size=11.5)
        for j, level in enumerate(LEVELS):
            winner, cycles = fastest(data[level], bits, op, -1, "uniform_random")
            color = COLORS[winner]
            ax.add_patch(Rectangle((j+.015, i+.05), .97, .90, color=color, alpha=.09, lw=0))
            ax.text(j+.07, i+.5, LABEL[winner], color=color, va="center", weight="bold", size=11.5)
            ax.text(j+.93, i+.5, f"{cycles:.2f}", color=INK, ha="right", va="center", size=12)
    ax.axhline(4, color="#9CB1C2", lw=1)
    fig.text(.055, .044, "Each cell compares algorithms within one build. Only 32-bit inputs include De Bruijn.",
             color=MUTED, size=10)
    save(fig, out / "uniform_random.png")


def crossovers(data, out, dist):
    fig, panels = plt.subplots(2, 2, figsize=(13, 7.6))
    title(fig, "Which implementation wins as the zero count grows?",
          f"ESP32-P4  /  360 MHz     •     {dist.replace('_', ' ').capitalize()} inputs, lowest median at each count")
    fig.subplots_adjust(left=.08, right=.97, top=.714, bottom=.126, hspace=.62, wspace=.19)
    used = set()
    for ax, (bits, op) in zip(panels.flat, itertools.product((32, 64), OPS)):
        ax.set_title(f"{bits}-bit {op.upper()}", loc="left", color=INK, size=13, weight="bold", pad=9)
        for i, level in enumerate(LEVELS):
            results = [fastest(data[level], bits, op, z, dist)[0] for z in range(bits)]
            used.update(results)
            start = 0
            for alg, positions in itertools.groupby(results):
                length = len(list(positions))
                ax.add_patch(Rectangle((start-.5, i-.405), length, .81, color=COLORS[alg], lw=0))
                if length >= bits*.165:
                    ax.text(start + (length-1)/2, i, f"{start}–{start+length-1}", ha="center",
                            va="center", color="white", size=10.5, weight="bold")
                start += length
        ax.set_xlim(-.5, bits-.5)
        ax.set_ylim(3.5, -.5)
        ax.set_xticks([*range(0, bits, bits//8), bits-1])
        ax.set_yticks(range(4), ["-"+level for level in LEVELS])
        ax.set_xlabel("Leading zeros" if op == "clz" else "Trailing zeros", color=MUTED)
    keys = [a for a in COLORS if a in used]
    fig.legend([Patch(color=COLORS[a]) for a in keys], [LABEL[a] for a in keys],
               loc="center left", bbox_to_anchor=(.048, .791), ncol=len(keys), frameon=False)
    fig.text(.055, .031, "Each strip covers counts 0 to width − 1. Labels mark inclusive ranges. The all-zero input is excluded.",
             size=10, color=MUTED)
    save(fig, out / f"crossovers_{dist}.png")


def curves(data, out, level, dist):
    fig, axes = plt.subplots(2, 2, figsize=(13, 8.2))
    title(fig, f"Zero-count cost at -{level}",
          f"ESP32-P4  /  360 MHz     •     {dist.replace('_', ' ').capitalize()} inputs, median cycles per call on a logarithmic scale")
    fig.subplots_adjust(left=.083, right=.966, top=.71, bottom=.12, wspace=.21, hspace=.51)
    for ax, (bits, op) in zip(axes.flat, itertools.product((32, 64), OPS)):
        ax.set_title(f"{bits}-bit {op.upper()}", loc="left", color=INK, weight="bold", pad=8)
        ax.set_yscale("log", base=2)
        ax.yaxis.set_major_formatter(StrMethodFormatter("{x:g}"))
        for alg in algorithms(bits):
            values = [data[level][bits, op, z, dist, alg] for z in range(bits)]
            ax.plot(range(bits), values, color=COLORS[alg], label=LABEL[alg], lw=2.0)
        ax.set_xticks([*range(0, bits, bits//8), bits-1])
        ax.set_xlim(0, bits-1)
        ax.grid(color=GRID, linewidth=.7)
        ax.set_ylabel("Cycles / call")
        ax.set_xlabel("Leading zeros" if op == "clz" else "Trailing zeros")
    fig.legend(*axes[0, 0].get_legend_handles_labels(), loc="center left",
               bbox_to_anchor=(.048, .785), ncol=7, frameon=False, columnspacing=1.4)
    fig.text(.055, .03, "Nonzero inputs only. Vertical spacing represents a ratio of costs. Baselines are recorded separately.",
             color=MUTED, size=10)
    save(fig, out / f"{level}_cycles_{dist}.png")


def code_size(sizes, out):
    """Grouped bars show just the linked function bodies, with a shared byte scale."""
    fig, axes = plt.subplots(2, 2, figsize=(13, 10))
    title(fig, "Function sizes at -O2",
          "ESP32-P4     •     Linked symbol bytes, excluding lookup data and external helpers")
    fig.subplots_adjust(left=.115, right=.955, top=.775, bottom=.115, hspace=.37, wspace=.35)
    limit = max(value for (bits, op, alg), value in sizes.items() if alg != "baseline")
    palette = {"clz": "#1366AA", "ctz": "#00816B"}
    fig.legend(handles=[Patch(color=color, label=op.upper()) for op, color in palette.items()],
               loc="center left", bbox_to_anchor=(.047, .82), frameon=False, ncol=2)
    for ax, bits in zip(axes.flat, WIDTHS):
        names = algorithms(bits)
        ax.set_title(f"{bits}-bit input", loc="left", size=13, color=INK, weight="bold")
        for op, offset in (("clz", -.19), ("ctz", .19)):
            bars = ax.barh([i + offset for i in range(len(names))],
                           [sizes[bits, op, a] for a in names], .32, color=palette[op])
            ax.bar_label(bars, padding=4, fontsize=9, color=INK)
        ax.set_yticks(range(len(names)), [LABEL[a] for a in names])
        ax.set_ylim(len(names) - .5, -.5)
        ax.set_xlim(0, limit * 1.16)
        ax.grid(axis="x", color=GRID, lw=.7)
        ax.set_xlabel("Function bytes")
    fig.text(.055, .035, "Each direction has a 256-byte LUT. The two 32-bit De Bruijn functions share one 32-byte table.",
             color=MUTED, size=10.5)
    save(fig, out / "O2_code_size.png")


def size_vs_cycles(sizes, timing, out):
    """Each panel matches symbol size to the same width, operation and timing variant."""
    fig, axes = plt.subplots(4, 2, figsize=(13, 13.6))
    fig.text(.07, .964, "Code footprint and speed at -O2", color=INK, weight="bold", size=21, va="top")
    fig.text(.07, .923, "Uniform random inputs at 360 MHz     •     Lower left means smaller and faster. Both axes use a log scale.",
             color=MUTED, size=11.5)
    names = algorithms(32)
    markers = dict(zip(names, ("o", "s", "D", "^", "v", "P", "X")))
    handles = [Line2D([], [], marker=markers[a], color=COLORS[a], ls="", markersize=8,
                      label=LABEL[a]) for a in names]
    fig.legend(handles=handles, loc="center left", bbox_to_anchor=(.061, .89),
               frameon=False, ncol=len(names), handletextpad=.35, columnspacing=1.6)
    fig.subplots_adjust(left=.09, right=.96, top=.84, bottom=.095, hspace=.54, wspace=.23)
    xs = [n + TABLE_BYTES.get(a, 0) for (_, _, a), n in sizes.items() if a != "baseline"]
    x_low = min(n for (_, _, a), n in sizes.items() if a != "baseline")
    for i, bits in enumerate(WIDTHS):
        ys = [timing[bits, op, -1, "uniform_random", a] for op in OPS for a in algorithms(bits)]
        for ax, op in zip(axes[i], OPS):
            ax.set_title(f"{bits}-bit {op.upper()}", loc="left", color=INK, weight="bold")
            ax.set_xscale("log", base=2)
            ax.set_yscale("log", base=2)
            ax.set(xlim=(x_low / 1.2, max(xs) * 1.12), ylim=(min(ys) / 1.15, max(ys) * 1.18))
            for axis, lo, hi in [(ax.xaxis, *ax.get_xlim()), (ax.yaxis, *ax.get_ylim())]:
                powers = range(math.floor(math.log2(lo)), math.floor(math.log2(hi)) + 1)
                factors = (1, 1.5) if hi / lo < 5 else (1,)
                ticks = [2**k * f for k in powers for f in factors if lo <= 2**k * f <= hi]
                axis.set_ticks(ticks, labels=[f"{t:g}" for t in ticks])
            ax.grid(color=GRID, lw=.7)
            ax.set_ylabel("Median cycles / call")
            if bits == 64:
                ax.set_xlabel("Bytes")
            for a in algorithms(bits):
                x = sizes[bits, op, a]
                y = timing[bits, op, -1, "uniform_random", a]
                if a in TABLE_BYTES:
                    total = x + TABLE_BYTES[a]
                    ax.plot([x, total], [y, y], color=COLORS[a], lw=1.2, ls=":", zorder=1)
                    ax.scatter(total, y, marker=markers[a], s=110, facecolors="white",
                               edgecolors=COLORS[a], linewidths=1.5, zorder=3)
                ax.scatter(x, y, marker=markers[a], s=76, color=COLORS[a],
                           edgecolors="white", linewidths=.6, zorder=4)
    fig.text(.07, .037, "Filled markers show function bytes. Open markers include a 256-byte LUT or the shared 32-byte De Bruijn table.",
             color=MUTED, size=10)
    fig.text(.07, .021, "Helper code is excluded from symbol sizes. The timings include calls to helpers and the benchmark loop.",
             color=MUTED, size=10)
    save(fig, out / "O2_code_size_vs_cycles.png")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--results", "--input-dir", type=Path, default=ROOT / "results")
    parser.add_argument("--plots", "--output", type=Path, default=ROOT / "plots")
    parser.add_argument("--check-only", action="store_true", help="Validate inputs without plotting")
    parser.add_argument("--distribution", choices=DISTS, default="random_exact")
    parser.add_argument("--code-sizes", type=Path, metavar="CSV",
                        help="Symbol CSV, defaults to code_sizes_O2.csv beside the script when present")
    parser.add_argument("--sizes-only", action="store_true",
                        help="Plot just sizes, plus speed if the -O2 timings are available")
    args = parser.parse_args()
    try:
        size_file = args.code_sizes or ROOT / "code_sizes_O2.csv"
        required = args.code_sizes is not None or args.sizes_only
        sizes = load_sizes(size_file) if required or size_file.exists() else None
        if sizes is None:
            print("No code_sizes_O2.csv beside the script. Generating timing results only.")
        datasets = {}
        for level in LEVELS:
            path = args.results / f"zerocount_{level}_360MHz.csv"
            if args.sizes_only and (level != "O2" or not path.exists()):
                continue
            datasets[level] = load(path)
    except (OSError, ValueError, csv.Error) as exc:
        parser.error(str(exc))

    if not args.check_only:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        from matplotlib.lines import Line2D
        from matplotlib.patches import Patch, Rectangle
        from matplotlib.ticker import StrMethodFormatter
        plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10.5,
                             "axes.spines.top": False, "axes.spines.right": False,
                             "axes.spines.left": False, "axes.spines.bottom": False,
                             "axes.labelcolor": MUTED, "axes.axisbelow": True,
                             "xtick.color": MUTED, "ytick.color": MUTED,
                             "xtick.major.size": 0, "ytick.major.size": 0, "text.color": INK})
        args.plots.mkdir(parents=True, exist_ok=True)
        if not args.sizes_only:
            uniform(datasets, args.plots)
            crossovers(datasets, args.plots, args.distribution)
            for flag in LEVELS:
                curves(datasets, args.plots, flag, args.distribution)
        if sizes:
            code_size(sizes, args.plots)
            if "O2" in datasets:
                size_vs_cycles(sizes, datasets["O2"], args.plots)
