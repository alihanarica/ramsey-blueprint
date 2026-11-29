import RamseyBlueprint.GeneralDefs
import RamseyBlueprint.Encoding

namespace RamseyBlueprint

@[simp] theorem mem_finRange_all {n : Nat} (i : Fin n) : i ∈ List.finRange n := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
    refine Fin.cases ?_ (fun j => ?_) i
    · rw [List.finRange_succ]
      exact List.mem_cons.mpr (Or.inl rfl)
    · rw [List.finRange_succ]
      exact List.mem_cons.mpr (Or.inr (List.mem_map.mpr ⟨j, ih j, rfl⟩))

instance {k n : Nat} (f : Fin k → Fin n) : Decidable (IsStrictlyInc f) :=
  inferInstanceAs (Decidable (∀ i j : Fin k, i.val < j.val → (f i).val < (f j).val))

/-- Lexicographically ordered increasing witnesses. Filter at each recursion level. -/
def increasingWitnesses (n : Nat) : (k : Nat) → List (Fin k → Fin n)
  | 0 => [fun i => Fin.elim0 i]
  | k + 1 => (List.finRange n).flatMap fun x =>
      ((increasingWitnesses n k).map (fun f => Fin.cases x f)).filter
        (fun f => decide (IsStrictlyInc f))

theorem increasingWitnesses_sound {n k : Nat} {f : Fin k → Fin n}
    (h : f ∈ increasingWitnesses n k) : IsStrictlyInc f := by
  cases k with
  | zero => intro i; exact Fin.elim0 i
  | succ k =>
    obtain ⟨x, _, hx⟩ := List.mem_flatMap.mp h
    exact of_decide_eq_true (List.mem_filter.mp hx).2

/-- Completeness: no strictly increasing witness is omitted by the generator. -/
theorem increasingWitnesses_complete {n k : Nat} (f : Fin k → Fin n)
    (h : IsStrictlyInc f) : f ∈ increasingWitnesses n k := by
  induction k with
  | zero =>
    have heq : f = fun i => Fin.elim0 i := by funext i; exact Fin.elim0 i
    simp [increasingWitnesses, heq]
  | succ k ih =>
    have htail : IsStrictlyInc (fun i : Fin k => f i.succ) := by
      intro i j hij
      exact h i.succ j.succ (Nat.succ_lt_succ hij)
    have hm := ih (fun i : Fin k => f i.succ) htail
    have heta : Fin.cases (f 0) (fun i : Fin k => f i.succ) = f := by
      funext i
      exact Fin.cases (by rfl) (fun j => by rfl) i
    apply List.mem_flatMap.mpr
    refine ⟨f 0, by simp, ?_⟩
    apply List.mem_filter.mpr
    constructor
    · exact List.mem_map.mpr ⟨fun i : Fin k => f i.succ, hm, heta⟩
    · exact decide_eq_true h

/-- One clause forbidding a monochromatic clique on a specified witness. -/
def generalCliqueClause (n k : Nat) (b : Bool) (f : Fin k → Fin n) : Clause :=
  (List.finRange k).flatMap fun i =>
    ((List.finRange k).filter (fun j => i.val < j.val)).map
      (fun j => ⟨edgeVar n (f i).val (f j).val, !b⟩)

/-- No colour-inversion symmetry assumption, including for asymmetric s,t. -/
def generalRamseyCNF (s t n : Nat) : CNF :=
  (increasingWitnesses n s).map (generalCliqueClause n s true) ++
  (increasingWitnesses n t).map (generalCliqueClause n t false)

theorem evalClause_false_iff (a : Assignment) (cl : Clause) :
    evalClause a cl = false ↔ ∀ l ∈ cl, evalLit a l = false := by
  induction cl with
  | nil => simp [evalClause]
  | cons l ls ih => simp [evalClause, Bool.or_eq_false_iff, ih]

theorem evalCNF_true_iff (a : Assignment) (f : CNF) :
    evalCNF a f = true ↔ ∀ cl ∈ f, evalClause a cl = true := by
  induction f with
  | nil => simp [evalCNF]
  | cons cl cls ih => simp [evalCNF, Bool.and_eq_true, ih]

theorem generalCliqueClause_false {n k : Nat} (c : EdgeColoring n) (b : Bool)
    (f : Fin k → Fin n)
    (h : evalClause (coloringToAssign c) (generalCliqueClause n k b f) = false) :
    ∀ i j : Fin k, i.val < j.val → c.color (f i) (f j) = b := by
  intro i j hij
  have hm : (⟨edgeVar n (f i).val (f j).val, !b⟩ : Lit) ∈
      generalCliqueClause n k b f := by
    apply List.mem_flatMap.mpr
    refine ⟨i, by simp, ?_⟩
    exact List.mem_map.mpr ⟨j, by simp [hij], rfl⟩
  have hl := (evalClause_false_iff _ _).mp h _ hm
  cases b <;> simp_all [evalLit, coloringToAssign_edgeVar]

theorem generalCliqueClause_true_of_no_clique {n k : Nat}
    (c : EdgeColoring n) (b : Bool) (f : Fin k → Fin n)
    (hinc : IsStrictlyInc f) (hno : ¬ HasMonoClique c b k) :
    evalClause (coloringToAssign c) (generalCliqueClause n k b f) = true := by
  cases hc : evalClause (coloringToAssign c) (generalCliqueClause n k b f) with
  | true => rfl
  | false => exact False.elim (hno ⟨f, hinc, generalCliqueClause_false c b f hc⟩)

/-- General, parameter-uniform CNF-to-specification soundness bridge. -/
theorem general_cnf_unsat_implies_ramsey (s t n : Nat)
    (hunsat : Unsatisfiable (generalRamseyCNF s t n)) : RamseyUpperBound s t n := by
  intro c
  apply Classical.byContradiction
  intro hno
  have hsat : evalCNF (coloringToAssign c) (generalRamseyCNF s t n) = true := by
    apply (evalCNF_true_iff _ _).mpr
    intro cl hm
    rcases List.mem_append.mp hm with hr | hb
    · obtain ⟨f, hf, rfl⟩ := List.mem_map.mp hr
      exact generalCliqueClause_true_of_no_clique c true f (increasingWitnesses_sound hf)
        (fun h => hno (Or.inl h))
    · obtain ⟨f, hf, rfl⟩ := List.mem_map.mp hb
      exact generalCliqueClause_true_of_no_clique c false f (increasingWitnesses_sound hf)
        (fun h => hno (Or.inr h))
  have hfalse := hunsat (coloringToAssign c)
  rw [hsat] at hfalse
  exact Bool.noConfusion hfalse

end RamseyBlueprint
