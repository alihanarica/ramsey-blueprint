import RamseyBlueprint.ExternalPilotData

namespace RamseyBlueprint

set_option maxRecDepth 100000
set_option maxHeartbeats 0

/-- Full CaDiCaL text LRAT -> strict converter -> deletion-aware kernel checker pilot. -/
theorem external_pilot_cert_checks : Unsatisfiable (generalRamseyCNF 3 3 6) :=
  LRATv2.verifier_sound _ externalPilotProof (by decide)

theorem external_ramsey33_le_6 : RamseyUpperBound 3 3 6 :=
  general_cnf_unsat_implies_ramsey 3 3 6 external_pilot_cert_checks

end RamseyBlueprint
