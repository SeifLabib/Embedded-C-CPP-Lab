#!/usr/bin/env python3
"""Validate and plot the final ESP32-P4 population-count benchmark CSVs.
Requires Python 3.10+ and matplotlib. Run with --help for options.
"""
from __future__ import annotations
import argparse
import csv
import math
from pathlib import Path
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

FLAGS = ('O0', 'Og', 'Os', 'O2')
WIDTHS = (8, 16, 32, 64)
DISTS = ('low', 'high', 'random_exact')
ALGS = ('naive', 'shift', 'kernighan', 'lut', 'swar', 'builtin', 'swar_split')
LABELS = dict(zip(ALGS, ('Naive', 'Shift', 'Kernighan', 'LUT', 'SWAR', 'Builtin', 'Split SWAR')))
LABELS['baseline'] = 'Baseline'
COLORS = dict(zip(ALGS, ('#64748b', '#d97706', '#9333ea', '#2563eb', '#0d9488', '#dc2626', '#15803d')))
COLORS['baseline'] = '#333333'
STYLES = dict(zip(DISTS, ('-', '--', ':')))
KEYS = ('bits', 'popcount', 'distribution', 'algorithm', 'min', 'median', 'max')

def algorithms(w):
    return ALGS if w == 64 else ALGS[:-1]

def expected_keys():
    return {(w,k,d,a) for w in WIDTHS for k,d in [(k,d) for k in range(w+1) for d in DISTS]+[(-1,'uniform_random')] for a in algorithms(w)} | {(w,-1,'uniform_random','baseline') for w in WIDTHS}

def load_run(path):
    data = {}
    with path.open(encoding='utf-8-sig', newline='') as f:
        reader = csv.DictReader(f)
        if tuple(reader.fieldnames or ()) != KEYS:
            raise ValueError(f'{path}: expected header {KEYS}')
        for row in reader:
            try:
                if None in row or any(v is None for v in row.values()):
                    raise ValueError('wrong field count')
                key = (int(row['bits']), int(row['popcount']),row['distribution'],row['algorithm'])
                vals = tuple(float(row[x]) for x in KEYS[-3:])
                if key in data: raise ValueError(f'duplicate key {key}')
                if not all(math.isfinite(v) for v in vals) or not 0 < vals[0] <= vals[1] <= vals[2]:
                    raise ValueError(f'invalid timing {vals}')
                data[key] = vals
            except (ValueError, TypeError) as exc:
                raise ValueError(f'{path}:{reader.line_num}: {exc}') from exc
    expected = expected_keys()
    missing, extra = expected-data.keys(), data.keys()-expected
    if missing or extra:
        raise ValueError(f'{path}: {len(missing)} missing, {len(extra)} unexpected keys; examples: {sorted(missing)[:3]}, {sorted(extra)[:3]}')
    spread = sum((hi-lo)/med <= .05 for lo,med,hi in data.values())/len(data)
    print(f'{path.name}: {len(data):,} rows, {spread:.2%} within 5% min–max spread')
    return data

def median(data,w,k,d,a): return data[w,k,d,a][1]

def setup():
    plt.rcParams.update({'font.size':10,'axes.spines.top':False,'axes.spines.right':False,'axes.grid':True,'grid.alpha':.22,'figure.dpi':130,'savefig.dpi':160,'axes.axisbelow':True})

def save(fig,name,args):
    for fmt in ('png','svg') if args.format=='both' else (args.format,):
        path=args.output/f'{name}.{fmt}'
        fig.savefig(path,bbox_inches='tight',facecolor='white')
        print(f'Wrote {path}')
    plt.close(fig)

def title(fig,text,args):
    fig.suptitle(text + (f'\n{args.note}' if args.note else ''),fontsize=15,fontweight='bold')

def legend(fig,algs=ALGS,extra=()):
    handles=[Line2D([0],[0],color=COLORS[a],lw=2,label=LABELS[a]) for a in algs]+list(extra)
    fig.legend(handles=handles,loc='lower center',ncol=min(4,len(handles)),frameon=False)

def density(data,flag,args,speedup=False):
    fig,axs=plt.subplots(4,3,figsize=(14,13),sharex='row',layout='constrained')
    for i,w in enumerate(WIDTHS):
        for j,d in enumerate(DISTS):
            ax=axs[i,j]
            for a in algorithms(w):
                ys=[median(data,w,k,d,a) for k in range(w+1)]
                if speedup: ys=[median(data,w,k,d,'builtin')/v for k,v in enumerate(ys)]
                ax.plot(range(w+1),ys,color=COLORS[a],lw=1.7,label=LABELS[a])
            if speedup: ax.axhline(1,color='#444444',lw=.8,ls='--')
            else:
                ax.set_yscale('log'); ax.axhline(median(data,w,-1,'uniform_random','baseline'),color=COLORS['baseline'],lw=1,ls=':')
            ax.set_title(f'{w}-bit · {d.replace("_"," ")}'); ax.set_xlabel('Set bits'); ax.set_ylabel('Builtin / variant (×)' if speedup else 'Median cycles/call (log)')
    handles=[Line2D([0],[0],color=COLORS[a],lw=2,label=LABELS[a]) for a in ALGS]
    if not speedup: handles.append(Line2D([0],[0],color=COLORS['baseline'],ls=':',label='Uniform-random baseline'))
    axs[0,0].legend(handles=handles,fontsize=7,ncol=2,loc='best')
    title(fig,f'-{flag}: '+('Speedup relative to builtin' if speedup else 'Population count vs execution cycles'),args)
    save(fig,f'{flag}_'+('speedup' if speedup else 'cycles'),args)

def uniform(data,flag,args):
    fig,axs=plt.subplots(2,2,figsize=(11,7),layout='constrained')
    for w,ax in zip(WIDTHS,axs.flat):
        algs=algorithms(w)+('baseline',); ys=[median(data,w,-1,'uniform_random',a) for a in algs]
        ax.bar(range(len(algs)),ys,color=[COLORS[a] for a in algs]); ax.set_xticks(range(len(algs)),[LABELS[a] for a in algs],rotation=30,ha='right'); ax.set_yscale('log'); ax.set_ylabel('Median cycles/call (log)'); ax.set_title(f'{w}-bit')
        for i,v in enumerate(ys): ax.annotate(f'{v:.2f}',(i,v),xytext=(0,3),textcoords='offset points',ha='center',fontsize=8)
        ax.margins(y=.2)
    title(fig,f'-{flag}: Uniform-random inputs',args); save(fig,f'{flag}_uniform_random',args)

def distribution(data,flag,args):
    fig,axs=plt.subplots(4,2,figsize=(11,12),layout='constrained')
    for i,w in enumerate(WIDTHS):
        for j,a in enumerate(('shift','kernighan')):
            ax=axs[i,j]
            for d in DISTS: ax.plot(range(w+1),[median(data,w,k,d,a) for k in range(w+1)],ls=STYLES[d],label=d.replace('_',' '),lw=2)
            ax.set_title(f'{w}-bit · {LABELS[a]}'); ax.set_xlabel('Set bits'); ax.set_ylabel('Median cycles/call'); ax.legend(fontsize=8)
    title(fig,f'-{flag}: Effect of bit positions',args); save(fig,f'{flag}_distribution',args)

def crossover(data,args):
    fig,axs=plt.subplots(2,2,figsize=(11,7),layout='constrained')
    for w,ax in zip(WIDTHS,axs.flat):
        for a in algorithms(w): ax.plot(range(w+1),[median(data,w,k,'low',a) for k in range(w+1)],color=COLORS[a],label=LABELS[a])
        ax.set_xlim(0,min(w,8)); ax.set_ylim(0,max(median(data,w,0,'low','builtin'),median(data,w,-1,'uniform_random','swar'))*1.8); ax.set_title(f'{w}-bit (low bits, zoom)'); ax.set_xlabel('Set bits'); ax.set_ylabel('Median cycles/call'); ax.legend(fontsize=7,ncol=2)
    title(fig,'-O2: Sparse-input crossovers (zoomed axes)',args); save(fig,'O2_sparse_crossovers',args)

def compiler(runs,args):
    fig,axs=plt.subplots(2,2,figsize=(11,8),layout='constrained')
    for w,ax in zip(WIDTHS,axs.flat):
        for a in algorithms(w)+('baseline',): ax.plot(FLAGS,[median(runs[f],w,-1,'uniform_random',a) for f in FLAGS],marker='o',color=COLORS[a],ls=':' if a=='baseline' else '-',label=LABELS[a])
        ax.set_yscale('log'); ax.set_title(f'{w}-bit'); ax.set_ylabel('Median cycles/call (log)'); ax.legend(fontsize=7,ncol=2)
    title(fig,'Compiler optimization comparison · uniform random',args); save(fig,'compiler_comparison',args)
    fig,ax=plt.subplots(figsize=(8,4.8),layout='constrained')
    for a in ('swar','swar_split','builtin'): ax.plot(FLAGS,[median(runs[f],64,-1,'uniform_random',a) for f in FLAGS],marker='o',lw=2,color=COLORS[a],label=LABELS[a])
    ax.set_ylabel('Median cycles/call'); ax.legend(); title(fig,'64-bit SWAR: optimization-level sensitivity',args); save(fig,'compiler_swar64',args)
    fig,ax=plt.subplots(figsize=(8,5),layout='constrained')
    for a in ALGS[:-1]: ax.plot(WIDTHS,[median(runs['O2'],w,-1,'uniform_random',a) for w in WIDTHS],marker='o',color=COLORS[a],label=LABELS[a])
    ax.scatter([64],[median(runs['O2'],64,-1,'uniform_random','swar_split')],color=COLORS['swar_split'],label='Split SWAR (64 only)',s=45); ax.set_xticks(WIDTHS); ax.set_yscale('log'); ax.set_xlabel('Integer width (bits)'); ax.set_ylabel('Median cycles/call (log)'); ax.legend(); title(fig,'-O2: Scaling with integer width',args); save(fig,'O2_width_scaling',args)

def variability(runs,args):
    fig,ax=plt.subplots(figsize=(8,4.8),layout='constrained')
    for flag,data in runs.items():
        vals=sorted(100*(hi-lo)/med for lo,med,hi in data.values()); ax.plot(vals,[(i+1)/len(vals)*100 for i in range(len(vals))],label='-'+flag)
    ax.axvline(5,color='#555555',ls='--',label='5% threshold'); ax.set_xlabel('100 × (max − min) / median'); ax.set_ylabel('Cumulative share of rows (%)'); ax.legend(); title(fig,'Timing variability across benchmark configurations',args); save(fig,'measurement_spread',args)

def code_sizes(path,data,args):
    sizes={}
    with path.open(encoding='utf-8-sig',newline='') as f:
        for row in csv.DictReader(f):
            key=(int(row['bits']),row['algorithm']); val=int(row['bytes'])
            if key in sizes or val<=0: raise ValueError(f'Invalid size: {row}')
            sizes[key]=val
    expected={(w,a) for w in WIDTHS for a in algorithms(w)}
    if not expected <= sizes.keys(): raise ValueError(f'Missing code-size keys: {expected-sizes.keys()}')
    fig,axs=plt.subplots(2,2,figsize=(12,8),layout='constrained')
    for w,ax in zip(WIDTHS,axs.flat):
        for a in algorithms(w):
            x=sizes[w,a]; y=median(data,w,-1,'uniform_random',a)
            ax.scatter(x,y,color=COLORS[a],s=45,label=LABELS[a])
            offset = (4,-12) if (w == 8 and a == 'builtin') or (w == 32 and a == 'builtin') or (w == 64 and a == 'swar_split') else (4,4)
            ax.annotate(LABELS[a],(x,y),xytext=offset,textcoords='offset points',fontsize=8)
            if a=='lut': ax.plot([x,x+256],[y,y],color=COLORS[a],ls=':'); ax.scatter(x+256,y,facecolors='none',edgecolors=COLORS[a],s=55)
        ax.set_yscale('log'); ax.set_xlabel('Application symbol bytes'); ax.set_ylabel('Median cycles/call (log)'); ax.set_title(f'{w}-bit'); ax.margins(x=.15,y=.2)
    title(fig,'-O2: Code footprint vs performance\nOpen LUT marker includes 256 shared bytes; builtin ROM excluded' + ('\n' + args.footprint_note if args.footprint_note else ''),args); save(fig,'O2_code_size',args)

def main():
    root=Path(__file__).resolve().parent
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--input-dir',type=Path,default=root/'results'); p.add_argument('--output',type=Path,default=root/'plots'); p.add_argument('--format',choices=('png','svg','both'),default='png'); p.add_argument('--note',default=''); p.add_argument('--run',action='append',default=[],metavar='FLAG=PATH',help='Override a canonical CSV path; repeat as needed'); p.add_argument('--code-sizes',type=Path,help='Optional CSV: bits,algorithm,bytes; only use matching or clearly qualified measurements')
    p.add_argument('--footprint-note',default='',help='Provenance note for the optional code-size figure')
    args=p.parse_args(); paths={f:args.input_dir/f'popcount_{f}_360MHz.csv' for f in FLAGS}
    for override in args.run:
        flag,sep,path=override.partition('='); flag=flag.lstrip('-')
        if not sep or flag not in FLAGS: p.error('--run must be FLAG=PATH, with FLAG one of O0, Og, Os, O2')
        paths[flag]=Path(path)
    try:
        runs={f:load_run(path) for f,path in paths.items()}
        args.output.mkdir(parents=True,exist_ok=True); setup()
        for flag,data in runs.items():
            density(data,flag,args); density(data,flag,args,True); uniform(data,flag,args); distribution(data,flag,args)
        compiler(runs,args); crossover(runs['O2'],args); variability(runs,args)
        if args.code_sizes: code_sizes(args.code_sizes,runs['O2'],args)
    except (OSError,ValueError,KeyError) as exc: p.exit(1,f'Error: {exc}\n')

if __name__=='__main__': main()
