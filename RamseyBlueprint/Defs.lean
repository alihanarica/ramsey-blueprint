namespace RamseyBlueprint

/-- n düğümlü tam grafın iki renkli, yönsüz (simetrik) kenar renklendirmesi. -/
structure EdgeColoring (n : Nat) where
  color : Fin n → Fin n → Bool
  symm  : ∀ u v, color u v = color v u

/-- Verilen renkte (true = kırmızı, false = mavi) tek renkli üçgen (K_3). -/
def IsMonoTriangle {n : Nat} (c : EdgeColoring n) (b : Bool) (u v w : Fin n) : Prop :=
  u.val < v.val ∧ v.val < w.val ∧
  c.color u v = b ∧ c.color u w = b ∧ c.color v w = b

/-- Ana spesifikasyon: R(3, 3) ≤ n ifadesinin denetlenebilir Lean 4 karşılığı. -/
def Ramsey33UpperBound (n : Nat) : Prop :=
  ∀ c : EdgeColoring n,
    (∃ u v w : Fin n, IsMonoTriangle c true u v w) ∨
    (∃ u v w : Fin n, IsMonoTriangle c false u v w)

end RamseyBlueprint
