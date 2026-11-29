import RamseyBlueprint.GeneralEncoding

namespace RamseyBlueprint

/-- A certificate may use a smaller basis, but every retained initial clause
must be kernel-checked as a literal member of the original formula. -/
def subCNFCheck (small large : CNF) : Bool :=
  small.all (fun cl => decide (cl ∈ large))

theorem unsat_of_subCNF (small large : CNF)
    (subset : subCNFCheck small large = true)
    (unsat : Unsatisfiable small) : Unsatisfiable large := by
  intro a
  cases hlarge : evalCNF a large with
  | false => rfl
  | true =>
    have hsmall : evalCNF a small = true := by
      apply (evalCNF_true_iff _ _).mpr
      intro cl hm
      have hin : cl ∈ large := of_decide_eq_true ((List.all_eq_true.mp subset) cl hm)
      exact (evalCNF_true_iff _ _).mp hlarge cl hin
    have h := unsat a
    rw [hsmall] at h
    exact Bool.noConfusion h

end RamseyBlueprint
