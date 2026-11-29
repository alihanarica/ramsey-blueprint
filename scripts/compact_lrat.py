#!/usr/bin/env python3
"""Encode positive-hint LRAT events in an ASCII base32-varint String for LRATv3.
No external decoding is trusted: Lean parses the embedded string and its sound
checker must reduce to true in the kernel. IDs and event order are preserved.
"""
import argparse,json,re,hashlib
from pathlib import Path
from general_sat import read_lrat,check_lrat
from trim_lrat import read_dimacs
ALPHABET='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'


def encode_nat(n):
    if n<0:raise ValueError('negative natural')
    result=[]
    while n>=32:result.append(ALPHABET[(n%32)+32]);n//=32
    result.append(ALPHABET[n]);return ''.join(result)


def event_tokens(steps):
    result=[]
    for step in steps:
        if step[0]=='del':result.extend([1,len(step[1]),*step[1]])
        else:
            _,i,cl,hints=step
            lits=[2*abs(l)+(l>0) for l in cl]
            result.extend([0,i,len(cl),*lits,len(hints),*hints])
    return result


def decode_tokens(text):
    result=[];acc=0;power=1
    for char in text:
        d=ALPHABET.index(char)
        if d<32:result.append(acc+d*power);acc=0;power=1
        else:acc+=(d%32)*power;power*=32
    if power!=1:raise ValueError('unterminated varint')
    return result


def write_compact(source,dimacs,destination,name):
    if not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*',name):raise ValueError('invalid Lean declaration name')
    clauses=read_dimacs(dimacs);stats=check_lrat(clauses,source)
    tokens=event_tokens(read_lrat(source,len(clauses)))
    text=''.join(map(encode_nat,tokens));assert decode_tokens(text)==tokens
    destination.write_text('import RamseyBlueprint.LRATv3\n\nnamespace RamseyBlueprint\n\n'+
                           f'def {name} : String := "{text}"\n\nend RamseyBlueprint\n')
    return {'lrat_bytes':source.stat().st_size,'compact_string_bytes':len(text),
            'lean_source_bytes':destination.stat().st_size,'natural_tokens':len(tokens),
            'compact_sha256':hashlib.sha256(text.encode()).hexdigest(),'python_rup':stats}


def main():
    ap=argparse.ArgumentParser(description=__doc__)
    ap.add_argument('lrat',type=Path);ap.add_argument('output',type=Path)
    ap.add_argument('--dimacs',type=Path,required=True);ap.add_argument('--name',required=True)
    ap.add_argument('--metrics',type=Path)
    a=ap.parse_args();r=write_compact(a.lrat,a.dimacs,a.output,a.name)
    if a.metrics:a.metrics.write_text(json.dumps(r,indent=2)+'\n')
    print(json.dumps(r,indent=2))


if __name__=='__main__':main()
