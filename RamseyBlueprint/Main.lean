import RamseyBlueprint.Defs
import RamseyBlueprint.Encoding
import RamseyBlueprint.Symmetry
import RamseyBlueprint.LRAT
import RamseyBlueprint.Certificate

namespace RamseyBlueprint

/-- N6 Ana Teoremi: R(3, 3) ≤ 6 (Saf Lean 4 çekirdeğinde kanıtlanmış). -/
theorem ramsey33_le_6 : Ramsey33UpperBound 6 :=
  cnf_unsat_implies_ramsey33 6 (sym_break_equisat 6 cert_checks)

end RamseyBlueprint

#print axioms RamseyBlueprint.ramsey33_le_6
