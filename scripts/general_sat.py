#!/usr/bin/env python3
"""General Ramsey CNF + bounded CaDiCaL text-LRAT run, no symmetry assumptions.
All original stage-1 files are read-only. Clause IDs remain 1-based and stable.
Only RUP additions are accepted: RAT/negative hints fail closed.
"""
import argparse
import shutil
import hashlib
import itertools
import json
import os
from pathlib import Path
import signal
import subprocess
import threading
import time


def edge_var(n, u, v):
    return n*u+v+1


def cnf(s, t, n):
    if min(s,t) < 2 or n < 0:
        raise ValueError('This exporter supports s,t >= 2 and n >= 0')
    return [[sign*edge_var(n,u,v) for u,v in itertools.combinations(vs,2)]
            for k,sign in ((s,-1),(t,1)) for vs in itertools.combinations(range(n),k)]


def write_dimacs(clauses, path):
    maximum = max((abs(x) for cl in clauses for x in cl),default=0)
    path.write_text(f'p cnf {maximum} {len(clauses)}\n'+
                    ''.join(' '.join(map(str,cl))+' 0\n' for cl in clauses))


def read_lrat(path, initial_count):
    """Parse exact ASCII LRAT grammar. No ID renumbering or silently dropped steps."""
    active = set(range(1,initial_count+1))
    last = initial_count
    ended = False
    for number,line in enumerate(path.open(),1):
        fields = line.split()
        if not fields or fields[0] == 'c':
            continue
        if ended:
            raise ValueError(f'line {number}: content after empty clause')
        ident = int(fields[0])
        if ident <= 0:
            raise ValueError(f'line {number}: non-positive line/clause ID')
        if len(fields) >= 2 and fields[1] == 'd':
            ids = list(map(int,fields[2:]))
            if not ids or ids[-1] != 0 or any(i <= 0 for i in ids[:-1]):
                raise ValueError(f'line {number}: malformed deletion')
            # LRAT deletion line label is not a new clause ID.
            for i in ids[:-1]:
                if i not in active:
                    raise ValueError(f'line {number}: deletion of absent clause {i}')
                active.remove(i)
            yield ('del', ids[:-1])
        else:
            nums = list(map(int,fields[1:]))
            try:
                zero = nums.index(0)
            except ValueError as e:
                raise ValueError(f'line {number}: missing clause terminator') from e
            clause, rest = nums[:zero], nums[zero+1:]
            if not rest or rest[-1] != 0 or any(h <= 0 for h in rest[:-1]):
                raise ValueError(f'line {number}: not a supported positive-hint RUP addition')
            hints = rest[:-1]
            if ident <= last or ident in active or any(h not in active for h in hints):
                raise ValueError(f'line {number}: invalid/reused ID or deleted/future hint')
            last = ident
            active.add(ident)
            yield ('add',ident,clause,hints)
            if not clause:
                ended = True
    if not ended:
        raise ValueError('no final empty clause')


def check_lrat(clauses, path):
    """Dict-based RUP checker, independent of the original list-index checker."""
    db = {i:cl for i,cl in enumerate(clauses,1)}
    added=deleted=hints_total=0
    peak_active=len(db)
    for step in read_lrat(path,len(clauses)):
        if step[0] == 'del':
            for i in step[1]: del db[i]
            deleted += len(step[1])
            continue
        _, ident, clause, hints = step
        false = set(clause)
        conflict = False
        for h in hints:
            reduced = [l for l in db[h] if l not in false]
            if not reduced:
                conflict = True
                break
            if len(reduced) != 1:
                raise ValueError(f'addition {ident}: hint {h} is not unit or conflicting')
            false.add(-reduced[0])
        if not conflict:
            raise ValueError(f'addition {ident}: no RUP conflict')
        db[ident] = clause
        added+=1; hints_total+=len(hints); peak_active=max(peak_active,len(db))
    return {'rup_additions':added,'deleted_clauses':deleted,'hint_count':hints_total,
            'peak_active_clauses':peak_active,'accepted':True}


def run_bounded(command, output, seconds, cwd=None):
    start=time.perf_counter()
    timed_out=threading.Event()
    with output.open('w') as log:
        p=subprocess.Popen(command,stdout=log,stderr=subprocess.STDOUT,start_new_session=True,cwd=cwd)
        def terminate():
            timed_out.set()
            try: os.killpg(p.pid,signal.SIGKILL)
            except ProcessLookupError: pass
        timer=threading.Timer(seconds,terminate); timer.start()
        try:
            _,status,usage=os.wait4(p.pid,0)
            p.returncode=os.waitstatus_to_exitcode(status)
        finally:
            timer.cancel()
    return {'command':command,'exit_code':p.returncode,'timeout':timed_out.is_set(),
            'wall_seconds':time.perf_counter()-start,'max_process_rss_kib':usage.ru_maxrss,
            'user_seconds':usage.ru_utime,'system_seconds':usage.ru_stime}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--s',type=int,required=True); ap.add_argument('--t',type=int,required=True)
    ap.add_argument('--n',type=int,required=True); ap.add_argument('--seconds',type=int,default=60)
    ap.add_argument('--cadical',default=shutil.which('cadical') or 'cadical')
    ap.add_argument('--out',type=Path,required=True)
    args=ap.parse_args(); args.out.mkdir(parents=True,exist_ok=True)
    name=f'r{args.s}_{args.t}_n{args.n}'
    clauses=cnf(args.s,args.t,args.n)
    dimacs=args.out/(name+'.cnf'); proof=args.out/(name+'.lrat'); log=args.out/(name+'.solver.log')
    write_dimacs(clauses,dimacs)
    command=[args.cadical,'--lrat','--no-binary','--plain','-t',str(args.seconds),str(dimacs),str(proof)]
    result=run_bounded(command,log,args.seconds+5)
    result.update({'s':args.s,'t':args.t,'n':args.n,'symmetry':'none',
                   'clauses':len(clauses),'active_variables':len({abs(x) for c in clauses for x in c}),
                   'dimacs_max_variable':max((abs(x) for c in clauses for x in c),default=0),
                   'cnf_sha256':hashlib.sha256(dimacs.read_bytes()).hexdigest(),
                   'solver_version':subprocess.check_output([args.cadical,'--version'],text=True).strip()})
    text=log.read_text()
    if result['exit_code']==10:
        assert 's SATISFIABLE' in text
        model={abs(l): l>0 for line in text.splitlines() if line.startswith('v ')
               for l in map(int,line.split()[1:]) if l}
        assert all(any(model[abs(l)] == (l>0) for l in c) for c in clauses)
        # Independent clique-level check, not merely evaluation of generated CNF.
        for k,color in ((args.s,True),(args.t,False)):
            assert not any(all(model[edge_var(args.n,u,v)] == color
                               for u,v in itertools.combinations(vs,2))
                           for vs in itertools.combinations(range(args.n),k))
        result['status']='SAT'; result['model_validated']=True
        matrix=[['-' if u==v else ('R' if model[edge_var(args.n,min(u,v),max(u,v))] else 'B')
                 for v in range(args.n)] for u in range(args.n)]
        (args.out/(name+'.model.json')).write_text(json.dumps({'matrix':matrix,'model':model},indent=2)+'\n')
    elif result['exit_code']==20:
        assert 's UNSATISFIABLE' in text
        result['status']='UNSAT'; result['lrat_bytes']=proof.stat().st_size
        start=time.perf_counter()
        result['python_lrat']=check_lrat(clauses,proof)
        result['python_lrat_seconds']=time.perf_counter()-start
    else:
        unknown = any(line.strip() in ('s UNKNOWN','c UNKNOWN') for line in text.splitlines())
        result['status']=('UNKNOWN_LIMIT' if result['timeout'] or unknown else 'ERROR')
        result['partial_lrat_bytes']=proof.stat().st_size if proof.exists() else 0
    (args.out/(name+'.metrics.json')).write_text(json.dumps(result,indent=2)+'\n')
    print(json.dumps(result,indent=2))


if __name__=='__main__': main()
