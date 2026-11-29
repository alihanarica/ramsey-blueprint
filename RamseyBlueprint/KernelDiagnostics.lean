import RamseyBlueprint.LRATv3

namespace RamseyBlueprint.KernelDiagnostics

def clauseFootprint (cl : Clause) : Nat :=
  cl.foldl (fun n l => n + 2*l.var + (if l.sign then 1 else 0)) 1

def cnfFootprint (f : CNF) : Nat := f.foldl (fun n cl => n + clauseFootprint cl) 0

def proofFootprint (p : LRATv3.Proof) : Nat :=
  p.foldl (fun n s => n + match s with
    | .add id cl hs => id + clauseFootprint cl + hs.foldl (· + ·) 0
    | .del ids => ids.foldl (· + ·) 0) 0

/-- Diagnostic only: unlike verify, a successful proper prefix returns true.
It never supplies an Unsatisfiable theorem. Inputs use literal CNF/proof data,
so this probe excludes formula generation and String parsing. -/
def runPrefix (db : LRATv3.Trie) (lastId : Nat) : LRATv3.Proof → Bool
  | [] => true
  | .del ids :: rest => runPrefix (LRATv3.erase db ids) lastId rest
  | .add id cl hs :: rest =>
    if lastId < id && LRATv3.checkRUP db cl hs then
      runPrefix (LRATv3.set db (LRATv3.keyBits id) (some cl)) id rest
    else false

end RamseyBlueprint.KernelDiagnostics
