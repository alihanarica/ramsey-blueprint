#!/usr/bin/env python3
"""TCB-external reverse dependency slicing with stable IDs and last-use deletion.
Input AND output must pass the independent Python RUP boundary checker.
The Lean kernel remains the authority for accepted theorems.
"""
import argparse,json,time
from pathlib import Path
from general_sat import read_lrat,check_lrat


def read_dimacs(path):
    result=[];current=[];header=None
    for line in path.open():
        fields=line.split()
        if not fields or fields[0]=='c':continue
        if fields[0]=='p':
            if header is not None or len(fields)!=4 or fields[1]!='cnf':raise ValueError('bad header')
            header=tuple(map(int,fields[2:]));continue
        if header is None:raise ValueError('missing header')
        for literal in map(int,fields):
            if literal:
                if abs(literal)>header[0]:raise ValueError('variable beyond DIMACS header')
                current.append(literal)
            else:result.append(current);current=[]
    if header is None or current or len(result)!=header[1]:raise ValueError('incomplete DIMACS')
    return result


def trim(clauses,source,destination):
    start=time.perf_counter();before=check_lrat(clauses,source)
    db={i:cl for i,cl in enumerate(clauses,1)};adds={}
    # Keep only the actually consumed prefix of each RUP hint sequence.
    for step in read_lrat(source,len(clauses)):
        if step[0]=='del':
            for i in step[1]:del db[i]
        else:
            _,ident,cl,hints=step
            false=set(cl);used=[]
            for h in hints:
                used.append(h);remaining=[l for l in db[h] if l not in false]
                if not remaining:break
                assert len(remaining)==1
                false.add(-remaining[0])
            else:raise ValueError('no RUP conflict')
            adds[ident]=(cl,used);db[ident]=cl
    final=max(adds)
    if adds[final][0]:raise ValueError('no final empty clause')
    needed=set();todo=[final]
    while todo:
        ident=todo.pop()
        if ident in needed:continue
        needed.add(ident)
        if ident in adds:todo.extend(adds[ident][1])
    retained=sorted(i for i in adds if i in needed)
    last_use={}
    for ident in retained:
        for h in adds[ident][1]:last_use[h]=ident
    deaths={}
    for ident,use in last_use.items():deaths.setdefault(use,[]).append(ident)
    lines=[];unused=sorted(set(range(1,len(clauses)+1))-needed)
    if unused:lines.append(f'{len(clauses)} d '+ ' '.join(map(str,unused))+' 0')
    pending=[]
    for ident in retained:
        cl,hints=adds[ident]
        lines.append(str(ident)+' '+' '.join(map(str,cl))+(' ' if cl else '')+'0 '+
                     ' '.join(map(str,hints))+' 0')
        pending.extend(deaths.get(ident,[]))
        # Batch retired IDs to avoid bloating ASCII with a deletion header per step.
        if len(pending)>=32 and ident!=final:
            lines.append(f'{ident} d '+' '.join(map(str,sorted(pending)))+' 0')
            pending=[]
    destination.write_text('\n'.join(lines)+'\n')
    after=check_lrat(clauses,destination)
    return {'raw':dict(before,bytes=source.stat().st_size),
            'trimmed':dict(after,bytes=destination.stat().st_size),
            'wall_seconds':time.perf_counter()-start,'final_id':final,
            'ids_renumbered':False,'method':'reverse used-hint dependency DFS; last-use deletion batched at 32 retired IDs'}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('input',type=Path);ap.add_argument('output',type=Path)
    ap.add_argument('--dimacs',type=Path,required=True);ap.add_argument('--metrics',type=Path)
    a=ap.parse_args();r=trim(read_dimacs(a.dimacs),a.input,a.output)
    if a.metrics:a.metrics.write_text(json.dumps(r,indent=2)+'\n')
    print(json.dumps(r,indent=2))


if __name__=='__main__':main()
