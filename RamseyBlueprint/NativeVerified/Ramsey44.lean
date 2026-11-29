import RamseyBlueprint.NativeVerified.Ramsey44Data
import RamseyBlueprint.NativeVerified.StackSafeParser
import RamseyBlueprint.GeneralSymmetry

/-! Explicitly segregated native evaluation lane. Never import this module from
Stage2B or PureKernel. The certificate passed pinned cake_lpr; this is
operational cross-validation, NOT removal of Lean.ofReduceBool from the TCB.
The earlier C lrat-check build failed a SAT negative control and is not a gate. -/
namespace RamseyBlueprint.NativeVerified

set_option maxRecDepth 100000
set_option maxHeartbeats 0

theorem ramsey44_cert_checks :
    Unsatisfiable (symZeroOrderCNF 18 ++ generalRamseyCNF 4 4 18) :=
  LRATv3.string_verifier_sound _ ramsey44Text (by native_decide)

theorem ramsey44_le_18 : RamseyUpperBound 4 4 18 :=
  sym_zero_order_unsat_implies_ramsey 4 4 18 ramsey44_cert_checks

end RamseyBlueprint.NativeVerified

#print axioms RamseyBlueprint.NativeVerified.ramsey44_cert_checks
#print axioms RamseyBlueprint.NativeVerified.ramsey44_le_18
