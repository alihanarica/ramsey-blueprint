import RamseyBlueprint.Encoding

namespace RamseyBlueprint

/-- Tüm kenar renklerini tersine çeviren Z_2 simetri dönüşümü. -/
def flipAssign (a : Assignment) : Assignment :=
  fun v => !(a v)

/-- (0, 1) kenarını kırmızıya (true) sabitleyen simetri kırma birim tümcesi. -/
def symBreakCNF (n : Nat) : CNF :=
  [ [⟨edgeVar n 0 1, true⟩] ]

theorem evalCNF_triangleClauses_flip (a : Assignment) (n u v w : Nat) :
    evalCNF (flipAssign a) (triangleClauses n u v w) =
    evalCNF a (triangleClauses n u v w) := by
  simp only [triangleClauses, evalCNF, evalClause, evalLit, flipAssign,
             Bool.not_not, Bool.or_false, Bool.and_true]
  exact Bool.and_comm _ _

theorem evalCNF_genW_flip (a : Assignment) (n u v : Nat) :
    ∀ k, evalCNF (flipAssign a) (genW n u v k) = evalCNF a (genW n u v k)
  | 0 => rfl
  | w + 1 => by
    simp only [genW]
    by_cases hvw : v < w
    · simp only [if_pos hvw, evalCNF_append, evalCNF_triangleClauses_flip,
                 evalCNF_genW_flip a n u v w]
    · simp only [if_neg hvw, evalCNF_genW_flip a n u v w]

theorem evalCNF_genV_flip (a : Assignment) (n u : Nat) :
    ∀ k, evalCNF (flipAssign a) (genV n u k) = evalCNF a (genV n u k)
  | 0 => rfl
  | v + 1 => by
    simp only [genV]
    by_cases huv : u < v
    · simp only [if_pos huv, evalCNF_append, evalCNF_genW_flip,
                 evalCNF_genV_flip a n u v]
    · simp only [if_neg huv, evalCNF_genV_flip a n u v]

theorem evalCNF_genU_flip (a : Assignment) (n : Nat) :
    ∀ k, evalCNF (flipAssign a) (genU n k) = evalCNF a (genU n k)
  | 0 => rfl
  | u + 1 => by
    simp only [genU, evalCNF_append, evalCNF_genV_flip, evalCNF_genU_flip a n u]

theorem evalCNF_ramsey33_flip (a : Assignment) (n : Nat) :
    evalCNF (flipAssign a) (ramsey33CNF n) = evalCNF a (ramsey33CNF n) :=
  evalCNF_genU_flip a n n

/-- N3 Ana Teoremi: Simetri kırma kısıtı eklenmiş formül UNSAT ise temel formül de UNSAT'tır. -/
theorem sym_break_equisat (n : Nat)
    (hunsat : Unsatisfiable (symBreakCNF n ++ ramsey33CNF n)) :
    Unsatisfiable (ramsey33CNF n) := by
  intro a
  cases hv : a (edgeVar n 0 1) with
  | true =>
    have h := hunsat a
    rw [evalCNF_append] at h
    simp only [symBreakCNF, evalCNF, evalClause, evalLit, hv,
               Bool.or_false, Bool.and_true, Bool.true_and] at h
    exact h
  | false =>
    have h := hunsat (flipAssign a)
    rw [evalCNF_append, evalCNF_ramsey33_flip] at h
    simp only [symBreakCNF, evalCNF, evalClause, evalLit, flipAssign, hv,
               Bool.not_false, Bool.or_false, Bool.and_true, Bool.true_and] at h
    exact h

end RamseyBlueprint
