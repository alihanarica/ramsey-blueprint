import RamseyBlueprint.Encoding

namespace RamseyBlueprint

def negLit (l : Lit) : Lit := ⟨l.var, !l.sign⟩

theorem evalLit_negLit (a : Assignment) (l : Lit) :
    evalLit a (negLit l) = !(evalLit a l) := by
  cases l with
  | mk v s => cases s <;> simp [evalLit, negLit]

def litIn (l : Lit) : List Lit → Bool
  | [] => false
  | x :: xs => if l = x then true else litIn l xs

def allFalse (a : Assignment) (F : List Lit) : Prop :=
  ∀ l, litIn l F = true → evalLit a l = false

theorem allFalse_cons {a : Assignment} {u : Lit} {F : List Lit}
    (hu : evalLit a u = false) (hF : allFalse a F) : allFalse a (u :: F) := by
  intro l hmem
  simp only [litIn] at hmem
  split at hmem
  · next heq => rw [heq]; exact hu
  · exact hF l hmem

theorem allFalse_of_evalClause_false {a : Assignment} :
    ∀ {cl : Clause}, evalClause a cl = false → allFalse a cl
  | [], _ => fun _ h => Bool.noConfusion h
  | l :: ls, h => by
    simp only [evalClause] at h
    cases hl : evalLit a l with
    | true =>
      rw [hl] at h
      exact Bool.noConfusion h
    | false =>
      rw [hl, Bool.false_or] at h
      exact allFalse_cons hl (allFalse_of_evalClause_false h)

def reduceClause (F : List Lit) : Clause → Clause
  | [] => []
  | l :: ls =>
    match litIn l F with
    | true => reduceClause F ls
    | false => l :: reduceClause F ls

theorem evalClause_reduceClause (a : Assignment) (F : List Lit) (hF : allFalse a F) :
    ∀ cl : Clause, evalClause a (reduceClause F cl) = evalClause a cl
  | [] => rfl
  | l :: ls => by
    simp only [reduceClause, evalClause]
    cases hin : litIn l F with
    | true =>
      dsimp only
      rw [hF l hin, Bool.false_or]
      exact evalClause_reduceClause a F hF ls
    | false =>
      dsimp only
      simp only [evalClause]
      rw [evalClause_reduceClause a F hF ls]

def getClause? : CNF → Nat → Option Clause
  | [], _ => none
  | cl :: _, 0 => some cl
  | _ :: cls, i + 1 => getClause? cls i

theorem evalClause_of_getClause? {a : Assignment} :
    ∀ {f : CNF} {i : Nat} {cl : Clause},
      evalCNF a f = true → getClause? f i = some cl → evalClause a cl = true
  | [], _, _, _, hget => Option.noConfusion hget
  | c :: _, 0, cl, hsat, hget => by
    simp only [getClause?, Option.some.injEq] at hget
    simp only [evalCNF, Bool.and_eq_true] at hsat
    rw [← hget]
    exact hsat.1
  | _ :: _, _ + 1, _, hsat, hget => by
    simp only [evalCNF, Bool.and_eq_true] at hsat
    exact evalClause_of_getClause? hsat.2 hget

/-- İpucu (hint) dizisiyle Reverse Unit Propagation (RUP) adımı doğrulaması. -/
def checkRUP (f : CNF) : List Lit → List Nat → Bool
  | _, [] => false
  | F, idx :: rest =>
    match getClause? f idx with
    | none => false
    | some cl =>
      match reduceClause F cl with
      | [] => true
      | [u] => checkRUP f (negLit u :: F) rest
      | _ => false

theorem checkRUP_sound {a : Assignment} {f : CNF} (hsat : evalCNF a f = true) :
    ∀ (F : List Lit) (hints : List Nat),
      allFalse a F → checkRUP f F hints = true → False
  | _, [], _, hchk => Bool.noConfusion hchk
  | F, idx :: rest, hF, hchk => by
    simp only [checkRUP] at hchk
    cases hget : getClause? f idx with
    | none =>
      rw [hget] at hchk
      exact Bool.noConfusion hchk
    | some cl =>
      rw [hget] at hchk
      dsimp only at hchk
      have hcl : evalClause a cl = true := evalClause_of_getClause? hsat hget
      have hred : evalClause a (reduceClause F cl) = true := by
        rw [evalClause_reduceClause a F hF cl]
        exact hcl
      cases hrc : reduceClause F cl with
      | nil =>
        rw [hrc] at hred
        exact Bool.noConfusion hred
      | cons u us =>
        cases us with
        | nil =>
          rw [hrc] at hchk hred
          dsimp only at hchk
          simp only [evalClause, Bool.or_false] at hred
          have hneg : evalLit a (negLit u) = false := by
            simp [evalLit_negLit, hred]
          exact checkRUP_sound hsat (negLit u :: F) rest (allFalse_cons hneg hF) hchk
        | cons _ _ =>
          rw [hrc] at hchk
          exact Bool.noConfusion hchk

abbrev LratStep := Clause × List Nat
abbrev LratProof := List LratStep

/-- Çok adımlı LRAT-RUP sertifika doğrulayıcısı. -/
def verifyLrat (f : CNF) : LratProof → Bool
  | [] => false
  | (cl, hints) :: rest =>
    match checkRUP f cl hints with
    | false => false
    | true =>
      match cl with
      | [] => true
      | _ => verifyLrat (f ++ [cl]) rest

theorem verifyLrat_aux {a : Assignment} :
    ∀ (f : CNF) (proof : LratProof),
      evalCNF a f = true → verifyLrat f proof = true → False
  | _, [], _, h => Bool.noConfusion h
  | f, (cl, hints) :: rest, hsat, h => by
    simp only [verifyLrat] at h
    cases hrup : checkRUP f cl hints with
    | false =>
      rw [hrup] at h
      exact Bool.noConfusion h
    | true =>
      rw [hrup] at h
      dsimp only at h
      have hcl : evalClause a cl = true := by
        cases hc : evalClause a cl with
        | true => rfl
        | false =>
          exfalso
          exact checkRUP_sound hsat cl hints (allFalse_of_evalClause_false hc) hrup
      cases cl with
      | nil =>
        exact Bool.noConfusion hcl
      | cons l ls =>
        dsimp only at h
        have hsat' : evalCNF a (f ++ [l :: ls]) = true := by
          simp only [evalCNF_append, hsat, evalCNF, hcl, Bool.and_true]
        exact verifyLrat_aux (f ++ [l :: ls]) rest hsat' h

/-- N4 Ana Teoremi: Doğrulayıcı true dönerse formül kesinlikle sağlanamazdır (UNSAT). -/
theorem lrat_verifier_sound (f : CNF) (proof : LratProof)
    (h : verifyLrat f proof = true) : Unsatisfiable f := by
  intro a
  cases hsat : evalCNF a f with
  | false => rfl
  | true => exact False.elim (verifyLrat_aux f proof hsat h)

end RamseyBlueprint
