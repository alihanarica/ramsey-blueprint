import RamseyBlueprint.PureKernel.R34Leaf_10
import RamseyBlueprint.CubeCover

namespace RamseyBlueprint.PureKernel

def r34Tree : CubeTree := (.split 62 (.split 54 (.split 45 (.split 36 .leaf .leaf) (.split 14 .leaf .leaf)) (.split 63 .leaf .leaf)) (.split 33 (.split 16 .leaf .leaf) (.split 44 (.split 53 .leaf .leaf) .leaf)))

theorem r34TreeLeaves : r34Tree.LeavesUnsat r34Formula :=
  ⟨⟨⟨⟨r34Leaf0Unsat, r34Leaf1Unsat⟩, ⟨r34Leaf2Unsat, r34Leaf3Unsat⟩⟩, ⟨r34Leaf4Unsat, r34Leaf5Unsat⟩⟩, ⟨⟨r34Leaf6Unsat, r34Leaf7Unsat⟩, ⟨⟨r34Leaf8Unsat, r34Leaf9Unsat⟩, r34Leaf10Unsat⟩⟩⟩

theorem r34Formula_unsat : Unsatisfiable r34Formula :=
  cubeTree_unsat_sound r34Tree r34Formula r34TreeLeaves

end RamseyBlueprint.PureKernel

namespace RamseyBlueprint

theorem ramsey34_le_9 : RamseyUpperBound 3 4 9 := by
  apply sym_zero_order_unsat_implies_ramsey 3 4 9
  rw [PureKernel.r34Formula_eq]
  exact PureKernel.r34Formula_unsat

end RamseyBlueprint
