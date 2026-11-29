import RamseyBlueprint.Symmetry
import RamseyBlueprint.LRAT

namespace RamseyBlueprint

/-- Otomatik üretilmiş LRAT-RUP sertifikası (10 adım, n = 6). -/
def r33Proof : LratProof := [
  ([⟨3, true⟩, ⟨4, true⟩, ⟨5, true⟩], [0, 26, 30, 7, 32]),
  ([⟨3, true⟩, ⟨4, true⟩, ⟨6, true⟩], [0, 24, 28, 5, 32]),
  ([⟨3, true⟩, ⟨4, true⟩], [0, 32, 41, 35, 42, 21, 10, 33]),
  ([⟨3, true⟩, ⟨5, true⟩, ⟨6, true⟩], [0, 22, 28, 3, 30]),
  ([⟨3, true⟩, ⟨5, true⟩], [0, 30, 41, 37, 44, 23, 12, 33]),
  ([⟨3, true⟩], [0, 43, 37, 45, 25, 14, 35]),
  ([⟨4, true⟩, ⟨5, true⟩, ⟨6, true⟩], [0, 22, 24, 1, 26]),
  ([⟨4, true⟩, ⟨5, true⟩], [0, 26, 41, 39, 47, 27, 16, 33]),
  ([⟨4, true⟩], [0, 43, 39, 48, 29, 18, 35]),
  ([], [0, 46, 39, 49, 31, 20, 37])
]

/-- N5: Sertifikanın saf Lean 4 çekirdeğinde (by decide) doğrulanması. -/
theorem cert_checks : Unsatisfiable (symBreakCNF 6 ++ ramsey33CNF 6) :=
  lrat_verifier_sound (symBreakCNF 6 ++ ramsey33CNF 6) r33Proof (by decide)

end RamseyBlueprint
