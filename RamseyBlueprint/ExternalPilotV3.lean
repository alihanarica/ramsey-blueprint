import RamseyBlueprint.ExternalPilotV3Data

namespace RamseyBlueprint

set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem external_pilot_v3_cert_checks : Unsatisfiable (generalRamseyCNF 3 3 6) :=
  LRATv3.string_verifier_sound _ externalPilotV3Text (by decide)

theorem external_pilot_v3_ramsey33 : RamseyUpperBound 3 3 6 :=
  general_cnf_unsat_implies_ramsey 3 3 6 external_pilot_v3_cert_checks

end RamseyBlueprint
