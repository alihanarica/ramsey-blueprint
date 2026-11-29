import RamseyBlueprint.PureKernel.R34Formula
import RamseyBlueprint.SubCNF
import RamseyBlueprint.LRATv3
import RamseyBlueprint.PureKernel.R34Leaf_1

namespace RamseyBlueprint.PureKernel

set_option maxRecDepth 100000
set_option maxHeartbeats 0

def r34Leaf2Formula : CNF := [[⟨14, true⟩],
[⟨45, false⟩],
[⟨54, true⟩],
[⟨62, true⟩]] ++ r34Formula

def r34Leaf2Basis : CNF := [[⟨14, true⟩],
[⟨45, false⟩],
[⟨54, true⟩],
[⟨62, true⟩],
[⟨3, false⟩, ⟨2, true⟩],
[⟨4, false⟩, ⟨3, true⟩],
[⟨5, false⟩, ⟨4, true⟩],
[⟨6, false⟩, ⟨5, true⟩],
[⟨7, false⟩, ⟨6, true⟩],
[⟨8, false⟩, ⟨7, true⟩],
[⟨9, false⟩, ⟨8, true⟩],
[⟨2, false⟩, ⟨3, false⟩, ⟨12, false⟩],
[⟨2, false⟩, ⟨4, false⟩, ⟨13, false⟩],
[⟨2, false⟩, ⟨5, false⟩, ⟨14, false⟩],
[⟨3, false⟩, ⟨4, false⟩, ⟨22, false⟩],
[⟨13, false⟩, ⟨14, false⟩, ⟨32, false⟩],
[⟨14, false⟩, ⟨15, false⟩, ⟨42, false⟩],
[⟨14, false⟩, ⟨16, false⟩, ⟨43, false⟩],
[⟨14, false⟩, ⟨17, false⟩, ⟨44, false⟩],
[⟨16, false⟩, ⟨18, false⟩, ⟨63, false⟩],
[⟨17, false⟩, ⟨18, false⟩, ⟨72, false⟩],
[⟨22, false⟩, ⟨27, false⟩, ⟨36, false⟩],
[⟨23, false⟩, ⟨24, false⟩, ⟨42, false⟩],
[⟨23, false⟩, ⟨25, false⟩, ⟨43, false⟩],
[⟨23, false⟩, ⟨26, false⟩, ⟨44, false⟩],
[⟨24, false⟩, ⟨27, false⟩, ⟨54, false⟩],
[⟨25, false⟩, ⟨26, false⟩, ⟨62, false⟩],
[⟨25, false⟩, ⟨27, false⟩, ⟨63, false⟩],
[⟨26, false⟩, ⟨27, false⟩, ⟨72, false⟩],
[⟨32, false⟩, ⟨33, false⟩, ⟨42, false⟩],
[⟨32, false⟩, ⟨34, false⟩, ⟨43, false⟩],
[⟨32, false⟩, ⟨35, false⟩, ⟨44, false⟩],
[⟨33, false⟩, ⟨34, false⟩, ⟨52, false⟩],
[⟨33, false⟩, ⟨36, false⟩, ⟨54, false⟩],
[⟨34, false⟩, ⟨35, false⟩, ⟨62, false⟩],
[⟨34, false⟩, ⟨36, false⟩, ⟨63, false⟩],
[⟨35, false⟩, ⟨36, false⟩, ⟨72, false⟩],
[⟨42, false⟩, ⟨43, false⟩, ⟨52, false⟩],
[⟨42, false⟩, ⟨44, false⟩, ⟨53, false⟩],
[⟨43, false⟩, ⟨44, false⟩, ⟨62, false⟩],
[⟨52, false⟩, ⟨53, false⟩, ⟨62, false⟩],
[⟨52, false⟩, ⟨54, false⟩, ⟨63, false⟩],
[⟨53, false⟩, ⟨54, false⟩, ⟨72, false⟩],
[⟨62, false⟩, ⟨63, false⟩, ⟨72, false⟩],
[⟨2, true⟩, ⟨4, true⟩, ⟨8, true⟩, ⟨13, true⟩, ⟨17, true⟩, ⟨35, true⟩],
[⟨2, true⟩, ⟨6, true⟩, ⟨7, true⟩, ⟨15, true⟩, ⟨16, true⟩, ⟨52, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨6, true⟩, ⟨32, true⟩, ⟨33, true⟩, ⟨42, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨7, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨8, true⟩, ⟨32, true⟩, ⟨35, true⟩, ⟨44, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨9, true⟩, ⟨32, true⟩, ⟨36, true⟩, ⟨45, true⟩],
[⟨4, true⟩, ⟨6, true⟩, ⟨7, true⟩, ⟨33, true⟩, ⟨34, true⟩, ⟨52, true⟩],
[⟨4, true⟩, ⟨6, true⟩, ⟨8, true⟩, ⟨33, true⟩, ⟨35, true⟩, ⟨53, true⟩],
[⟨4, true⟩, ⟨7, true⟩, ⟨9, true⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨63, true⟩],
[⟨4, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨7, true⟩, ⟨42, true⟩, ⟨43, true⟩, ⟨52, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨8, true⟩, ⟨42, true⟩, ⟨44, true⟩, ⟨53, true⟩],
[⟨5, true⟩, ⟨7, true⟩, ⟨9, true⟩, ⟨43, true⟩, ⟨45, true⟩, ⟨63, true⟩],
[⟨5, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨44, true⟩, ⟨45, true⟩, ⟨72, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨15, true⟩, ⟨22, true⟩, ⟨24, true⟩, ⟨33, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨16, true⟩, ⟨22, true⟩, ⟨25, true⟩, ⟨34, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨17, true⟩, ⟨22, true⟩, ⟨26, true⟩, ⟨35, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨18, true⟩, ⟨22, true⟩, ⟨27, true⟩, ⟨36, true⟩],
[⟨12, true⟩, ⟨15, true⟩, ⟨16, true⟩, ⟨24, true⟩, ⟨25, true⟩, ⟨52, true⟩],
[⟨12, true⟩, ⟨15, true⟩, ⟨17, true⟩, ⟨24, true⟩, ⟨26, true⟩, ⟨53, true⟩],
[⟨12, true⟩, ⟨16, true⟩, ⟨18, true⟩, ⟨25, true⟩, ⟨27, true⟩, ⟨63, true⟩],
[⟨12, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨26, true⟩, ⟨27, true⟩, ⟨72, true⟩],
[⟨13, true⟩, ⟨15, true⟩, ⟨16, true⟩, ⟨33, true⟩, ⟨34, true⟩, ⟨52, true⟩],
[⟨13, true⟩, ⟨15, true⟩, ⟨17, true⟩, ⟨33, true⟩, ⟨35, true⟩, ⟨53, true⟩],
[⟨13, true⟩, ⟨16, true⟩, ⟨18, true⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨63, true⟩],
[⟨13, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨25, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨26, true⟩, ⟨32, true⟩, ⟨35, true⟩, ⟨44, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨27, true⟩, ⟨32, true⟩, ⟨36, true⟩, ⟨45, true⟩],
[⟨22, true⟩, ⟨24, true⟩, ⟨26, true⟩, ⟨33, true⟩, ⟨35, true⟩, ⟨53, true⟩],
[⟨32, true⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨43, true⟩, ⟨45, true⟩, ⟨63, true⟩]]

def r34Leaf2Proof : LRATv3.Proof := [.add 76 [⟨27, false⟩, ⟨36, false⟩, ⟨72, false⟩] [1,2,3,4,22,26,29,34,37,43,44,74],
.add 77 [⟨35, false⟩, ⟨44, false⟩, ⟨72, false⟩] [1,2,3,4,19,32,35,37,40,43,44,75],
.add 78 [⟨9, false⟩, ⟨72, false⟩] [1,2,3,4,11,10,9,8,7,6,5,12,13,14],
.add 79 [⟨8, false⟩] [1,2,3,4,10,9,8,7,6,5,12,13,14],
.add 80 [⟨7, true⟩, ⟨33, false⟩, ⟨32, false⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨72, false⟩] [1,2,3,4,10,11,16,30,43,44,53,6,5,12,14,8,15,56,19,32,40,55,57],
.add 81 [⟨33, false⟩, ⟨32, false⟩, ⟨72, false⟩, ⟨34, true⟩, ⟨36, true⟩] [1,2,3,4,16,30,43,44,78,79,80,9,8,7,6,5,12,14],
.add 82 [⟨5, false⟩, ⟨32, false⟩] [1,2,3,4,7,6,5,12,13,14],
.add 83 [⟨32, false⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨35, true⟩, ⟨72, false⟩] [1,2,3,4,16,43,44,78,79,81,82,8,9,52,6,5,12,15,57,18,40,56,17,38,59,23,26,60,27,61,21,62],
.add 84 [⟨4, false⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨35, true⟩, ⟨72, false⟩] [1,2,3,4,6,5,12,13,14,8,9,10,11,15,43,44,57,18,40,56,17,38,60,24,27,61,21,62,26,59,30,69],
.add 85 [⟨34, true⟩, ⟨36, true⟩, ⟨35, true⟩, ⟨72, false⟩] [1,2,3,4,43,44,78,79,83,75,18,40,84,7,8,9,49],
.add 86 [⟨4, true⟩, ⟨34, false⟩, ⟨36, true⟩, ⟨72, false⟩] [1,2,3,4,7,8,9,10,11,35,43,44,50,16,31,52,30,33,55],
.add 87 [⟨26, false⟩, ⟨52, true⟩, ⟨42, false⟩, ⟨32, true⟩, ⟨16, true⟩, ⟨12, true⟩, ⟨22, true⟩, ⟨36, true⟩, ⟨72, false⟩] [1,2,3,4,17,27,29,43,44,63,23,65,21,73],
.add 88 [⟨36, true⟩, ⟨35, true⟩, ⟨72, false⟩] [1,2,3,4,43,44,78,79,85,86,6,5,12,13,14,8,9,15,57,18,31,40,56,17,38,87,61,21,62,26,59,63,24,72],
.add 89 [⟨4, true⟩, ⟨33, true⟩, ⟨35, true⟩, ⟨53, true⟩] [1,2,3,4,7,8,9,10,11,52],
.add 90 [⟨35, true⟩, ⟨72, false⟩] [1,2,3,4,43,44,78,79,88,34,76,89,6,5,12,13,14,8,9,15,57,18,40,56,17,38,59,23,67,31,68,21,65,27,72],
.add 91 [⟨4, false⟩, ⟨72, false⟩] [1,2,3,4,6,5,12,13,14,8,9,10,11,15,43,44,57,18,40,56,17,38,90,35,37,60,24,27,67,30,69,21,64,26,73],
.add 92 [⟨72, false⟩] [1,2,3,4,43,44,78,79,90,35,37,77,91,7,8,9,50,16,53],
.add 93 [⟨4, true⟩, ⟨34, true⟩] [1,2,3,4,7,8,9,10,11,92,58,19,40,48,16,32,45,54,34,51,41,42,52],
.del [16,21,22,24,29,33,37,38,43,44,45,48,50,51,53,56,65,69,72,74,75,76,77,78,80,81,82,83,84,85,86,87,88,89,90],
.add 94 [⟨23, false⟩, ⟨3, false⟩] [1,2,3,4,5,12,14,8,9,10,11,92,58,19,25,40,57,42,55,17,23,39,64],
.add 95 [⟨25, false⟩, ⟨34, true⟩] [1,2,3,4,27,79,11,92,93,6,5,12,13,14,8,9,15,58,19,40,57,28,42,55,17,39,61,32,64,23,66,20,67,34,73],
.add 96 [⟨34, true⟩] [1,2,3,4,79,11,92,93,6,5,12,13,14,8,9,15,58,19,40,57,42,55,17,39,94,95,60,20,71,30,32,59,26,61,62,68],
.add 97 [⟨4, false⟩] [1,2,3,4,6,5,12,13,14,8,9,10,11,15,91,58,19,40,57,42,55,17,39,94,96,35,36,61,27,68,30,70,20,63,26,73],
.del [5,6,10,12,13,14,15,19,20,23,25,26,27,28,30,32,39,42,55,58,59,60,61,62,63,64,66,67,68,70,71,73,91,93,94,95],
.add 98 [] [1,2,3,4,79,11,92,96,35,97,7,8,9,54,34,36,52,41,57,18,31,40,47,17,46,49]]

theorem r34Leaf2BasisIncluded : subCNFCheck r34Leaf2Basis r34Leaf2Formula = true := by decide

theorem r34Leaf2Checks : Unsatisfiable r34Leaf2Basis :=
  LRATv3.verifier_sound _ r34Leaf2Proof (by decide)

theorem r34Leaf2Unsat : Unsatisfiable r34Leaf2Formula :=
  unsat_of_subCNF _ _ r34Leaf2BasisIncluded r34Leaf2Checks

end RamseyBlueprint.PureKernel
