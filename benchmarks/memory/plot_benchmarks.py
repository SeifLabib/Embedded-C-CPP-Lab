#!/usr/bin/env python3
"""Plot ESP32-P4 memcpy benchmarks from serial-monitor CSV files.

Install: python -m pip install matplotlib
Run:     python plot_benchmarks.py
See --help for custom paths, exclusions and matching symbol-size data.
"""

import argparse
import csv
import math
import re
import sys
from pathlib import Path

import matplotlib
matplotlib.use('Agg')  # Save figures without opening a GUI.
import matplotlib.pyplot as plt

ROOT = Path(__file__).resolve().parent
FLAGS = ('O0', 'Og', 'Os', 'O2')
NAMES = {
    'custom': 'Indexed byte', 'custom_ptr': 'Pointer byte',
    'custom_word': 'Word', 'custom_unrolled_byte': 'Unrolled byte',
    'custom_unrolled_word': 'Unrolled word', 'custom_simd': 'SIMD',
    'custom_simd_unrolled': 'SIMD ×4', 'custom_hybrid': 'Hybrid',
    'standard': 'Standard memcpy',
}
STYLES = ['-', '--', '-.', ':']


def label(key):
    return NAMES.get(key, key.removeprefix('custom_').replace('_', ' ').title())


def slug(value):
    return re.sub(r'[^a-zA-Z0-9_-]+', '_', value).strip('_') or 'run'


def assignment(value):
    left, sep, right = value.partition('=')
    if not sep or not left.strip() or not right.strip():
        raise argparse.ArgumentTypeError('Expected LABEL=PATH')
    return left.strip(), Path(right.strip())


def alignment(value):
    try:
        a, b = map(int, value.split(','))
        if min(a, b) < 0:
            raise ValueError
        return a, b
    except ValueError:
        raise argparse.ArgumentTypeError('Expected two nonnegative offsets, e.g. 0,0')


def read_run(path):
    """Return {(src_offset, dst_offset, size): {variant: median cycles}}."""
    with path.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        fields = reader.fieldnames or []
        required = {'size', 'src_offset', 'dst_offset', 'standard_median'}
        if not required.issubset(fields):
            raise ValueError(f'{path}: missing columns {sorted(required-set(fields))}; save the CSV header and data only')
        variants = [c[:-7] for c in fields if c.endswith('_median')]
        data = {}
        for row in reader:
            if not any(row.values()):
                continue
            try:
                if None in row:
                    raise ValueError('too many fields')
                n, src, dst = (int(row[k]) for k in ('size', 'src_offset', 'dst_offset'))
                if min(n, src, dst) < 0:
                    raise ValueError('negative size or offset')
                key = (src, dst, n)
                if key in data:
                    raise ValueError(f'duplicate measurement {key}')
                values = {}
                for variant in variants:
                    raw = row.get(variant + '_median')
                    if raw is None:
                        raise ValueError('missing CSV fields')
                    if not raw.strip():
                        continue  # Allow genuinely missing variant measurements.
                    cycles = float(raw)
                    if not math.isfinite(cycles) or cycles <= 0:
                        raise ValueError(f'invalid median for {variant}: {raw}')
                    values[variant] = cycles
                if 'standard' not in values:
                    raise ValueError('missing standard median')
                data[key] = values
            except (TypeError, ValueError) as exc:
                raise ValueError(f'{path}:{reader.line_num}: {exc}') from exc
    if not data:
        raise ValueError(f'{path}: no measurements')
    return data


def read_sizes(path):
    sizes = {}
    with path.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        if not {'variant', 'bytes'}.issubset(reader.fieldnames or []):
            raise ValueError(f'{path}: expected variant,bytes columns')
        for row in reader:
            key = row['variant'].strip()
            count = int(row['bytes'])
            if not key or count <= 0 or key in sizes:
                raise ValueError(f'{path}:{reader.line_num}: invalid or duplicate symbol size')
            sizes[key] = count
    return sizes


def metric(values, variant, n, kind):
    cycles = values[variant]
    if kind == 'cycles':
        return cycles
    if kind == 'efficiency':
        return cycles / n
    if kind == 'speedup':
        return values['standard'] / cycles  # >1 means custom is faster.
    raise ValueError(kind)


METRICS = {
    'cycles': ('Execution cost', 'Median CPU cycles per call'),
    'efficiency': ('Copy efficiency', 'Median cycles per byte'),
    'speedup': ('Speedup over standard memcpy', 'Standard / custom cycles (×)'),
}


def finish(fig, name, args):
    if args.note:
        fig.text(0.5, 0.015, args.note, ha='center', fontsize=8, wrap=True)
    fig.tight_layout(rect=(0, 0.05, 1, 0.94))
    for ext in ('png', 'svg') if args.format == 'both' else (args.format,):
        path = args.output / f'{name}.{ext}'
        fig.savefig(path, dpi=180, bbox_inches='tight')
        print(f'Wrote {path}')
    plt.close(fig)


def curves(run, data, variants, styles, args):
    """One figure per metric, one panel per measured alignment."""
    offsets = sorted({(s, d) for s, d, n in data if n > 0})
    if not offsets:
        print(f'Warning: {run} has no positive sizes for curve plots', file=sys.stderr)
        return
    # Split large alignment sweeps into readable pages.
    for page, start in enumerate(range(0, len(offsets), 6), 1):
        subset = offsets[start:start+6]
        cols = min(3, len(subset))
        rows = math.ceil(len(subset) / cols)
        for kind, (title, ylabel) in METRICS.items():
            fig, axes = plt.subplots(rows, cols, figsize=(5.2*cols, 4.0*rows), squeeze=False)
            for ax, (s, d) in zip(axes.flat, subset):
                points = sorted((n, vals) for (ss, dd, n), vals in data.items() if (ss, dd)==(s,d) and n>0)
                for v in variants:
                    xs = [n for n, vals in points if v in vals]
                    ys = [metric(vals, v, n, kind) for n, vals in points if v in vals]
                    if xs:
                        ax.plot(xs, ys, label=label(v), marker='o', markersize=3, **styles[v])
                ax.set_xscale('log', base=2)
                # Log axes keep fast and slow implementations visible together.
                ax.set_yscale('log')
                if kind == 'speedup':
                    ax.axhline(1, color='gray', linewidth=0.9, linestyle=':')
                ax.set(title=f'Source +{s}, destination +{d}', xlabel='Copy size (bytes)', ylabel=ylabel)
                ax.grid(True, which='major', alpha=.25)
            for ax in list(axes.flat)[len(subset):]:
                ax.set_visible(False)
            handles = {}
            for ax in axes.flat:
                h, l = ax.get_legend_handles_labels()
                handles.update(zip(l, h))
            if handles:
                fig.legend(handles.values(), handles.keys(), loc='upper center', bbox_to_anchor=(.5,.94), ncol=min(4,len(handles)), fontsize=8)
            fig.suptitle(f'{run}: {title}', fontsize=14)
            fig.subplots_adjust(top=.77)
            suffix = f'_page{page}' if len(offsets)>6 else ''
            # Reserve space for the shared legend in finish().
            fig.tight_layout(rect=(0,.05,1,.78))
            if args.note:
                fig.text(.5,.015,args.note,ha='center',fontsize=8,wrap=True)
            for ext in ('png','svg') if args.format=='both' else (args.format,):
                path=args.output / f'{slug(run)}_{kind}{suffix}.{ext}'
                fig.savefig(path,dpi=180,bbox_inches='tight')
                print(f'Wrote {path}')
            plt.close(fig)


def bars(groups, variants, styles, title, xlabel, filename, args):
    """Grouped bar chart; absent observations are omitted, never set to zero."""
    if not groups:
        print(f'Warning: no observations for {filename}', file=sys.stderr)
        return
    fig, ax = plt.subplots(figsize=(max(8, min(20, len(groups)*2.3)), 5.2))
    width = .82 / len(variants)
    for i, v in enumerate(variants):
        xs, ys = [], []
        for j, (_, values) in enumerate(groups):
            if v in values:
                xs.append(j + (i-(len(variants)-1)/2)*width)
                ys.append(values[v])
        if xs:
            ax.bar(xs, ys, width=width, label=label(v), color=styles[v]['color'])
    ax.set_xticks(range(len(groups)), [name for name, _ in groups], rotation=45 if len(groups)>6 else 0)
    ax.set(title=title, xlabel=xlabel, ylabel='Median CPU cycles per call', yscale='log')
    ax.grid(axis='y', alpha=.25)
    ax.legend(fontsize=8, ncol=min(3,len(variants)))
    finish(fig, filename, args)


def footprint(run, data, sizes, styles, args):
    values = data.get((*args.alignment, args.size), {})
    common = sorted(set(values) & set(sizes))
    missing = sorted(set(values)-set(sizes))
    if missing:
        print(f'Warning: {run} missing code sizes for {", ".join(missing)}', file=sys.stderr)
    if not common:
        print(f'Warning: {run} has no matching footprint observations', file=sys.stderr)
        return
    fig, ax = plt.subplots(figsize=(8.2, 5.2))
    for v in common:
        ax.scatter(sizes[v], values[v]/args.size, s=48, color=styles[v]['color'], label=label(v))
    ax.set(title=f'{run}: code size vs. efficiency ({args.size} B, offsets {args.alignment})', xlabel=f'Compiled code bytes — {args.footprint_note}', ylabel='Median cycles per byte', yscale='log')
    ax.grid(alpha=.25)
    ax.legend(fontsize=8)
    finish(fig, f'{slug(run)}_code_size', args)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--run', action='append', type=assignment, metavar='LABEL=PATH', help='Explicit input; repeat for multiple runs (default: four canonical files)')
    parser.add_argument('--exclude', action='append', default=[], metavar='LABEL:VARIANT', help='Exclude a known-invalid variant from that run; repeat as needed')
    parser.add_argument('--output', type=Path, default=ROOT/'plots')
    parser.add_argument('--size', type=int, default=4096, help='Positive byte count for comparison charts')
    parser.add_argument('--alignment', type=alignment, default=(0,0), help='Offsets for cross-run and footprint comparisons')
    parser.add_argument('--format', choices=['png','svg','both'], default='png')
    parser.add_argument('--note', default='Reported warm-buffer measurements; verify correctness and build equivalence separately.')
    parser.add_argument('--code-sizes', action='append', type=assignment, default=[], metavar='LABEL=PATH')
    parser.add_argument('--footprint-note', default='as reported; helper inclusion depends on input')
    args = parser.parse_args()
    if args.size <= 0:
        parser.error('--size must be positive')
    inputs = args.run or [(flag, ROOT/'results'/f'memcpy_{flag}_360MHz.csv') for flag in FLAGS]
    try:
        runs = {}
        used_slugs = set()
        for name, path in inputs:
            if not path.is_file() and not args.run:
                print(f'Warning: missing {path}; skipping', file=sys.stderr)
                continue
            if name in runs or slug(name) in used_slugs:
                raise ValueError(f'duplicate run label or filename: {name}')
            runs[name] = read_run(path)
            used_slugs.add(slug(name))
        if not runs:
            raise ValueError('No CSV files found. Put files in results/ or use --run LABEL=PATH.')
        for rule in args.exclude:
            name, sep, variant = rule.partition(':')
            if not sep or name not in runs or not variant or variant=='standard':
                raise ValueError(f'invalid exclusion {rule}; use a loaded LABEL:custom_variant')
            found = any(variant in values for values in runs[name].values())
            if not found:
                print(f'Warning: exclusion {rule} did not match a variant', file=sys.stderr)
            for values in runs[name].values():
                values.pop(variant, None)
        sizes_by_run = {}
        for name, path in args.code_sizes:
            if name not in runs or name in sizes_by_run:
                raise ValueError(f'unknown or duplicate code-size run {name}')
            sizes_by_run[name] = read_sizes(path)
        present = {v for data in runs.values() for vals in data.values() for v in vals}
        variants = [v for v in NAMES if v in present and v!='standard'] + sorted(present-set(NAMES)) + ['standard']
        colors = plt.rcParams['axes.prop_cycle'].by_key()['color']
        styles = {v: {'color': colors[i%len(colors)], 'linestyle': STYLES[(i//len(colors))%len(STYLES)]} for i,v in enumerate(variants)}
        args.output.mkdir(parents=True, exist_ok=True)
        for name, data in runs.items():
            local = [v for v in variants if any(v in vals for vals in data.values())]
            curves(name, data, local, styles, args)
            groups = [(f'({s},{d})', vals) for (s,d,n),vals in sorted(data.items()) if n==args.size]
            # Page large offset sweeps for legibility.
            for start in range(0,len(groups),12):
                suffix = f'_page{start//12+1}' if len(groups)>12 else ''
                bars(groups[start:start+12], local, styles, f'{name}: alignment comparison at {args.size} B', 'Source / destination offsets', f'{slug(name)}_alignment_{args.size}B{suffix}', args)
            if not groups:
                print(f'Warning: {name} has no {args.size}-byte measurement', file=sys.stderr)
            if name in sizes_by_run:
                footprint(name,data,sizes_by_run[name],styles,args)
        if len(runs)>1:
            groups = [(name, data[(*args.alignment,args.size)]) for name,data in runs.items() if (*args.alignment,args.size) in data]
            bars(groups, variants, styles, f'Cross-run comparison at {args.size} B, offsets {args.alignment}', 'Build / optimization level', f'compiler_comparison_{args.size}B',args)
    except (OSError, ValueError) as exc:
        parser.exit(2, f'Error: {exc}\n')


if __name__ == '__main__':
    main()
