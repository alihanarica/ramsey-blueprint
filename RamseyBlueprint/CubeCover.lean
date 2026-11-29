import RamseyBlueprint.Encoding

namespace RamseyBlueprint

/-- Every internal node covers both Boolean values, with no external coverage oracle. -/
inductive CubeTree where
  | leaf
  | split (v : Var) (positive negative : CubeTree)
  deriving Repr

def CubeTree.LeavesUnsat (f : CNF) : CubeTree → Prop
  | .leaf => Unsatisfiable f
  | .split v positive negative =>
      LeavesUnsat ([⟨v,true⟩] :: f) positive ∧
      LeavesUnsat ([⟨v,false⟩] :: f) negative

theorem cube_branch_exhaustive (a : Assignment) (v : Var) :
    evalClause a [⟨v,true⟩] = true ∨ evalClause a [⟨v,false⟩] = true := by
  cases h : a v <;> simp [evalClause, evalLit, h]

theorem cube_branch_disjoint (a : Assignment) (v : Var) :
    ¬ (evalClause a [⟨v,true⟩] = true ∧ evalClause a [⟨v,false⟩] = true) := by
  cases h : a v <;> simp [evalClause, evalLit, h]

theorem cube_split_unsat (f : CNF) (v : Var)
    (positive : Unsatisfiable ([⟨v,true⟩] :: f))
    (negative : Unsatisfiable ([⟨v,false⟩] :: f)) : Unsatisfiable f := by
  intro a
  cases h : a v with
  | false => simpa [evalCNF, evalClause, evalLit, h] using negative a
  | true => simpa [evalCNF, evalClause, evalLit, h] using positive a

/-- A recursive exhaustive and disjoint Boolean decision tree recombines soundly.
No SAT solver, variable-freshness condition, or trusted external cube list is used. -/
theorem cubeTree_unsat_sound (tree : CubeTree) :
    ∀ f : CNF, tree.LeavesUnsat f → Unsatisfiable f := by
  induction tree with
  | leaf => intro f h; exact h
  | split v positive negative ihp ihn =>
    intro f h
    exact cube_split_unsat f v (ihp _ h.1) (ihn _ h.2)

end RamseyBlueprint
