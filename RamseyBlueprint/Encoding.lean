import RamseyBlueprint.Defs

namespace RamseyBlueprint

abbrev Var := Nat

/-- Bir literal: sign = true ise pozitif (x), false ise negatif (¬x). -/
structure Lit where
  var  : Var
  sign : Bool
  deriving Repr, DecidableEq

abbrev Clause := List Lit
abbrev CNF := List Clause
abbrev Assignment := Var → Bool

def evalLit (a : Assignment) : Lit → Bool
  | ⟨v, true⟩  => a v
  | ⟨v, false⟩ => !(a v)

def evalClause (a : Assignment) : Clause → Bool
  | [] => false
  | l :: ls => evalLit a l || evalClause a ls

def evalCNF (a : Assignment) : CNF → Bool
  | [] => true
  | cl :: cls => evalClause a cl && evalCNF a cls

def Unsatisfiable (f : CNF) : Prop :=
  ∀ a : Assignment, evalCNF a f = false

theorem evalCNF_append (a : Assignment) (f₁ f₂ : CNF) :
    evalCNF a (f₁ ++ f₂) = (evalCNF a f₁ && evalCNF a f₂) := by
  induction f₁ with
  | nil => simp [evalCNF]
  | cons cl cls ih =>
    simp [evalCNF, ih, Bool.and_assoc]

/-- (u, v) kenarı için 1-indeksli (DIMACS uyumlu) benzersiz değişken numarası. -/
def edgeVar (n u v : Nat) : Var := n * u + v + 1

def getColor {n : Nat} (c : EdgeColoring n) (u v : Nat) : Bool :=
  if hu : u < n then
    if hv : v < n then c.color ⟨u, hu⟩ ⟨v, hv⟩ else false
  else false

def coloringToAssign {n : Nat} (c : EdgeColoring n) : Assignment :=
  fun var => getColor c ((var - 1) / n) ((var - 1) % n)

theorem coloringToAssign_edgeVar {n : Nat} (c : EdgeColoring n) (u v : Fin n) :
    coloringToAssign c (edgeVar n u.val v.val) = c.color u v := by
  have hn : 0 < n := Nat.lt_of_le_of_lt (Nat.zero_le u.val) u.isLt
  have hdiv : (n * u.val + v.val) / n = u.val := by
    rw [Nat.mul_add_div hn, Nat.div_eq_of_lt v.isLt, Nat.add_zero]
  have hmod : (n * u.val + v.val) % n = v.val := by
    rw [Nat.mul_add_mod, Nat.mod_eq_of_lt v.isLt]
  unfold coloringToAssign edgeVar
  rw [Nat.add_sub_cancel, hdiv, hmod]
  unfold getColor
  rw [dif_pos u.isLt, dif_pos v.isLt]

/-- Tek bir (u, v, w) üçlüsünde hem kırmızı hem mavi üçgeni yasaklayan 2 tümce. -/
def triangleClauses (n u v w : Nat) : CNF :=
  [ [⟨edgeVar n u v, false⟩, ⟨edgeVar n u w, false⟩, ⟨edgeVar n v w, false⟩],
    [⟨edgeVar n u v, true⟩,  ⟨edgeVar n u w, true⟩,  ⟨edgeVar n v w, true⟩] ]

def genW (n u v : Nat) : Nat → CNF
  | 0 => []
  | w + 1 =>
    if v < w then triangleClauses n u v w ++ genW n u v w else genW n u v w

def genV (n u : Nat) : Nat → CNF
  | 0 => []
  | v + 1 =>
    if u < v then genW n u v n ++ genV n u v else genV n u v

def genU (n : Nat) : Nat → CNF
  | 0 => []
  | u + 1 => genV n u n ++ genU n u

def ramsey33CNF (n : Nat) : CNF := genU n n

theorem evalCNF_triangleClauses {n : Nat} (c : EdgeColoring n)
    (hnoRed : ¬ ∃ u v w : Fin n, IsMonoTriangle c true u v w)
    (hnoBlue : ¬ ∃ u v w : Fin n, IsMonoTriangle c false u v w)
    (u v w : Fin n) (huv : u.val < v.val) (hvw : v.val < w.val) :
    evalCNF (coloringToAssign c) (triangleClauses n u.val v.val w.val) = true := by
  simp only [triangleClauses, evalCNF, evalClause, evalLit, coloringToAssign_edgeVar]
  cases h1 : c.color u v <;> cases h2 : c.color u w <;> cases h3 : c.color v w
  · exfalso; exact hnoBlue ⟨u, v, w, huv, hvw, h1, h2, h3⟩
  · rfl
  · rfl
  · rfl
  · rfl
  · rfl
  · rfl
  · exfalso; exact hnoRed ⟨u, v, w, huv, hvw, h1, h2, h3⟩

theorem evalCNF_genW {n : Nat} (c : EdgeColoring n)
    (hnoRed : ¬ ∃ u v w : Fin n, IsMonoTriangle c true u v w)
    (hnoBlue : ¬ ∃ u v w : Fin n, IsMonoTriangle c false u v w)
    (u v : Fin n) (huv : u.val < v.val) :
    ∀ k, k ≤ n → evalCNF (coloringToAssign c) (genW n u.val v.val k) = true
  | 0, _ => rfl
  | w + 1, hle => by
    have ih := evalCNF_genW c hnoRed hnoBlue u v huv w (Nat.le_of_succ_le hle)
    simp only [genW]
    split
    · next hvw =>
      rw [evalCNF_append, ih, Bool.and_true]
      exact evalCNF_triangleClauses c hnoRed hnoBlue u v ⟨w, hle⟩ huv hvw
    · exact ih

theorem evalCNF_genV {n : Nat} (c : EdgeColoring n)
    (hnoRed : ¬ ∃ u v w : Fin n, IsMonoTriangle c true u v w)
    (hnoBlue : ¬ ∃ u v w : Fin n, IsMonoTriangle c false u v w)
    (u : Fin n) :
    ∀ k, k ≤ n → evalCNF (coloringToAssign c) (genV n u.val k) = true
  | 0, _ => rfl
  | v + 1, hle => by
    have ih := evalCNF_genV c hnoRed hnoBlue u v (Nat.le_of_succ_le hle)
    simp only [genV]
    split
    · next huv =>
      rw [evalCNF_append, ih, Bool.and_true]
      exact evalCNF_genW c hnoRed hnoBlue u ⟨v, hle⟩ huv n (Nat.le_refl n)
    · exact ih

theorem evalCNF_genU {n : Nat} (c : EdgeColoring n)
    (hnoRed : ¬ ∃ u v w : Fin n, IsMonoTriangle c true u v w)
    (hnoBlue : ¬ ∃ u v w : Fin n, IsMonoTriangle c false u v w) :
    ∀ k, k ≤ n → evalCNF (coloringToAssign c) (genU n k) = true
  | 0, _ => rfl
  | u + 1, hle => by
    have ih := evalCNF_genU c hnoRed hnoBlue u (Nat.le_of_succ_le hle)
    simp only [genU]
    rw [evalCNF_append, ih, Bool.and_true]
    exact evalCNF_genV c hnoRed hnoBlue ⟨u, hle⟩ n (Nat.le_refl n)

/-- N2 Ana Teoremi: ramsey33CNF n sağlanamaz ise R(3, 3) ≤ n sağlanır. -/
theorem cnf_unsat_implies_ramsey33 (n : Nat)
    (hunsat : Unsatisfiable (ramsey33CNF n)) : Ramsey33UpperBound n := by
  intro c
  apply Classical.byContradiction
  intro hnot
  have hnoRed : ¬ ∃ u v w : Fin n, IsMonoTriangle c true u v w := fun h => hnot (Or.inl h)
  have hnoBlue : ¬ ∃ u v w : Fin n, IsMonoTriangle c false u v w := fun h => hnot (Or.inr h)
  have hsat : evalCNF (coloringToAssign c) (ramsey33CNF n) = true :=
    evalCNF_genU c hnoRed hnoBlue n (Nat.le_refl n)
  have hfalse : evalCNF (coloringToAssign c) (ramsey33CNF n) = false :=
    hunsat (coloringToAssign c)
  rw [hsat] at hfalse
  exact Bool.noConfusion hfalse

end RamseyBlueprint
