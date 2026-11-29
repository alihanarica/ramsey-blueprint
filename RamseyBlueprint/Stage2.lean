import RamseyBlueprint.Main
import RamseyBlueprint.GeneralDefs
import RamseyBlueprint.GeneralEncoding
import RamseyBlueprint.LRATv2
import RamseyBlueprint.ExternalPilot

namespace RamseyBlueprint

/-- Reuse the locked pilot only through the exact approved specification bridge. -/
theorem general_ramsey33_le_6 : RamseyUpperBound 3 3 6 :=
  (ramseyUpperBound_three_three_iff 6).mpr ramsey33_le_6

/-- Stable IDs survive deletion, including removal of an original clause. -/
theorem deletion_regression :
    LRATv2.verifyLrat [[⟨1,true⟩], [⟨1,false⟩], [⟨2,true⟩]]
      [.del [3], .add 4 [] [1,2]] = true := by decide

theorem deleted_hint_rejected :
    LRATv2.verifyLrat [[⟨1,true⟩], [⟨1,false⟩], [⟨2,true⟩]]
      [.del [1], .add 4 [] [1,2]] = false := by decide

theorem non_monotone_id_rejected :
    LRATv2.verifyLrat [[⟨1,true⟩], [⟨1,false⟩]] [.add 2 [] [1,2]] = false := by decide

end RamseyBlueprint

#print axioms RamseyBlueprint.ramseyUpperBound_three_three_iff
#print axioms RamseyBlueprint.increasingWitnesses_complete
#print axioms RamseyBlueprint.general_cnf_unsat_implies_ramsey
#print axioms RamseyBlueprint.LRATv2.verifier_sound
#print axioms RamseyBlueprint.general_ramsey33_le_6
#print axioms RamseyBlueprint.deletion_regression
#print axioms RamseyBlueprint.deleted_hint_rejected
#print axioms RamseyBlueprint.non_monotone_id_rejected
#print axioms RamseyBlueprint.external_pilot_cert_checks
#print axioms RamseyBlueprint.external_ramsey33_le_6
