import RamseyBlueprint.Defs
import Std

namespace RamseyBlueprint

/-- Kesin artan k düğümlü alt-küme tanığı (Mathlib bağımlılığı olmadan). -/
def IsStrictlyInc {k n : Nat} (f : Fin k → Fin n) : Prop :=
  ∀ i j : Fin k, i.val < j.val → (f i).val < (f j).val

/-- Verilen tanık f üzerinde tek renkli k-klik (b renginde). -/
def IsMonoCliqueOn {n k : Nat} (c : EdgeColoring n) (b : Bool)
    (f : Fin k → Fin n) : Prop :=
  IsStrictlyInc f ∧ ∀ i j : Fin k, i.val < j.val → c.color (f i) (f j) = b

/-- n düğümlü renklendirmede b renginde k-klik bulunması. -/
def HasMonoClique {n : Nat} (c : EdgeColoring n) (b : Bool) (k : Nat) : Prop :=
  ∃ f : Fin k → Fin n, IsMonoCliqueOn c b f

/-- Genel asimetrik Ramsey üst sınırı: R(s, t) ≤ n. -/
def RamseyUpperBound (s t n : Nat) : Prop :=
  ∀ c : EdgeColoring n, HasMonoClique c true s ∨ HasMonoClique c false t

private theorem fin_three_cases (i : Fin 3) : i = 0 ∨ i = 1 ∨ i = 2 := by
  have := i.isLt
  have : i.val = 0 ∨ i.val = 1 ∨ i.val = 2 := by omega
  rcases this with h | h | h
  · exact Or.inl (Fin.ext h)
  · exact Or.inr (Or.inl (Fin.ext h))
  · exact Or.inr (Or.inr (Fin.ext h))

/-- A concrete ordered triangle is precisely an increasing 3-clique witness. -/
theorem hasMonoClique_three_iff {n : Nat} (c : EdgeColoring n) (b : Bool) :
    HasMonoClique c b 3 ↔ ∃ u v w : Fin n, IsMonoTriangle c b u v w := by
  constructor
  · rintro ⟨f, hinc, hcolor⟩
    exact ⟨f 0, f 1, f 2, hinc 0 1 (by decide), hinc 1 2 (by decide),
      hcolor 0 1 (by decide), hcolor 0 2 (by decide), hcolor 1 2 (by decide)⟩
  · rintro ⟨u, v, w, huv, hvw, huvColor, huwColor, hvwColor⟩
    let f : Fin 3 → Fin n := fun i => if i.val = 0 then u else if i.val = 1 then v else w
    refine ⟨f, ?_, ?_⟩
    · intro i j hij
      rcases fin_three_cases i with rfl | rfl | rfl <;>
        rcases fin_three_cases j with rfl | rfl | rfl <;>
        simp_all [f]
      exact Nat.lt_trans huv hvw
    · intro i j hij
      rcases fin_three_cases i with rfl | rfl | rfl <;>
        rcases fin_three_cases j with rfl | rfl | rfl <;>
        simp_all [f]

/-- Geriye dönük spesifikasyon uyumluluk kilidi: eski teorem zayıflatılmaz. -/
theorem ramseyUpperBound_three_three_iff (n : Nat) :
    RamseyUpperBound 3 3 n ↔ Ramsey33UpperBound n := by
  simp only [RamseyUpperBound, Ramsey33UpperBound, hasMonoClique_three_iff]

end RamseyBlueprint
