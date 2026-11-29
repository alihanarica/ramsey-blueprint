import RamseyBlueprint.PureKernel.R34Formula
import RamseyBlueprint.SubCNF
import RamseyBlueprint.LRATv3
import RamseyBlueprint.PureKernel.R34Leaf_5

namespace RamseyBlueprint.PureKernel

set_option maxRecDepth 100000
set_option maxHeartbeats 0

def r34Leaf6Formula : CNF := [[⟨16, true⟩],
[⟨33, true⟩],
[⟨62, false⟩]] ++ r34Formula

def r34Leaf6Basis : CNF := [[⟨16, true⟩],
[⟨33, true⟩],
[⟨62, false⟩],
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
[⟨2, false⟩, ⟨6, false⟩, ⟨15, false⟩],
[⟨2, false⟩, ⟨7, false⟩, ⟨16, false⟩],
[⟨3, false⟩, ⟨4, false⟩, ⟨22, false⟩],
[⟨3, false⟩, ⟨5, false⟩, ⟨23, false⟩],
[⟨3, false⟩, ⟨6, false⟩, ⟨24, false⟩],
[⟨4, false⟩, ⟨5, false⟩, ⟨32, false⟩],
[⟨4, false⟩, ⟨6, false⟩, ⟨33, false⟩],
[⟨13, false⟩, ⟨16, false⟩, ⟨34, false⟩],
[⟨14, false⟩, ⟨16, false⟩, ⟨43, false⟩],
[⟨14, false⟩, ⟨17, false⟩, ⟨44, false⟩],
[⟨15, false⟩, ⟨16, false⟩, ⟨52, false⟩],
[⟨15, false⟩, ⟨17, false⟩, ⟨53, false⟩],
[⟨16, false⟩, ⟨18, false⟩, ⟨63, false⟩],
[⟨17, false⟩, ⟨18, false⟩, ⟨72, false⟩],
[⟨23, false⟩, ⟨24, false⟩, ⟨42, false⟩],
[⟨23, false⟩, ⟨25, false⟩, ⟨43, false⟩],
[⟨23, false⟩, ⟨26, false⟩, ⟨44, false⟩],
[⟨23, false⟩, ⟨27, false⟩, ⟨45, false⟩],
[⟨24, false⟩, ⟨25, false⟩, ⟨52, false⟩],
[⟨24, false⟩, ⟨26, false⟩, ⟨53, false⟩],
[⟨24, false⟩, ⟨27, false⟩, ⟨54, false⟩],
[⟨25, false⟩, ⟨27, false⟩, ⟨63, false⟩],
[⟨26, false⟩, ⟨27, false⟩, ⟨72, false⟩],
[⟨32, false⟩, ⟨33, false⟩, ⟨42, false⟩],
[⟨32, false⟩, ⟨34, false⟩, ⟨43, false⟩],
[⟨32, false⟩, ⟨35, false⟩, ⟨44, false⟩],
[⟨32, false⟩, ⟨36, false⟩, ⟨45, false⟩],
[⟨33, false⟩, ⟨34, false⟩, ⟨52, false⟩],
[⟨33, false⟩, ⟨35, false⟩, ⟨53, false⟩],
[⟨33, false⟩, ⟨36, false⟩, ⟨54, false⟩],
[⟨34, false⟩, ⟨36, false⟩, ⟨63, false⟩],
[⟨35, false⟩, ⟨36, false⟩, ⟨72, false⟩],
[⟨42, false⟩, ⟨43, false⟩, ⟨52, false⟩],
[⟨42, false⟩, ⟨44, false⟩, ⟨53, false⟩],
[⟨42, false⟩, ⟨45, false⟩, ⟨54, false⟩],
[⟨43, false⟩, ⟨45, false⟩, ⟨63, false⟩],
[⟨44, false⟩, ⟨45, false⟩, ⟨72, false⟩],
[⟨52, false⟩, ⟨54, false⟩, ⟨63, false⟩],
[⟨53, false⟩, ⟨54, false⟩, ⟨72, false⟩],
[⟨2, true⟩, ⟨5, true⟩, ⟨6, true⟩, ⟨14, true⟩, ⟨15, true⟩, ⟨42, true⟩],
[⟨2, true⟩, ⟨6, true⟩, ⟨9, true⟩, ⟨15, true⟩, ⟨18, true⟩, ⟨54, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨7, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨8, true⟩, ⟨32, true⟩, ⟨35, true⟩, ⟨44, true⟩],
[⟨4, true⟩, ⟨7, true⟩, ⟨8, true⟩, ⟨34, true⟩, ⟨35, true⟩, ⟨62, true⟩],
[⟨4, true⟩, ⟨7, true⟩, ⟨9, true⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨63, true⟩],
[⟨4, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨7, true⟩, ⟨42, true⟩, ⟨43, true⟩, ⟨52, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨8, true⟩, ⟨42, true⟩, ⟨44, true⟩, ⟨53, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨9, true⟩, ⟨42, true⟩, ⟨45, true⟩, ⟨54, true⟩],
[⟨5, true⟩, ⟨7, true⟩, ⟨8, true⟩, ⟨43, true⟩, ⟨44, true⟩, ⟨62, true⟩],
[⟨5, true⟩, ⟨7, true⟩, ⟨9, true⟩, ⟨43, true⟩, ⟨45, true⟩, ⟨63, true⟩],
[⟨5, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨44, true⟩, ⟨45, true⟩, ⟨72, true⟩],
[⟨6, true⟩, ⟨7, true⟩, ⟨8, true⟩, ⟨52, true⟩, ⟨53, true⟩, ⟨62, true⟩],
[⟨6, true⟩, ⟨7, true⟩, ⟨9, true⟩, ⟨52, true⟩, ⟨54, true⟩, ⟨63, true⟩],
[⟨6, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨53, true⟩, ⟨54, true⟩, ⟨72, true⟩],
[⟨7, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨62, true⟩, ⟨63, true⟩, ⟨72, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨14, true⟩, ⟨22, true⟩, ⟨23, true⟩, ⟨32, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨17, true⟩, ⟨22, true⟩, ⟨26, true⟩, ⟨35, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨18, true⟩, ⟨22, true⟩, ⟨27, true⟩, ⟨36, true⟩],
[⟨12, true⟩, ⟨14, true⟩, ⟨15, true⟩, ⟨23, true⟩, ⟨24, true⟩, ⟨42, true⟩],
[⟨12, true⟩, ⟨15, true⟩, ⟨17, true⟩, ⟨24, true⟩, ⟨26, true⟩, ⟨53, true⟩],
[⟨12, true⟩, ⟨15, true⟩, ⟨18, true⟩, ⟨24, true⟩, ⟨27, true⟩, ⟨54, true⟩],
[⟨13, true⟩, ⟨14, true⟩, ⟨17, true⟩, ⟨32, true⟩, ⟨35, true⟩, ⟨44, true⟩],
[⟨13, true⟩, ⟨14, true⟩, ⟨18, true⟩, ⟨32, true⟩, ⟨36, true⟩, ⟨45, true⟩],
[⟨13, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨25, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨22, true⟩, ⟨25, true⟩, ⟨26, true⟩, ⟨34, true⟩, ⟨35, true⟩, ⟨62, true⟩],
[⟨22, true⟩, ⟨25, true⟩, ⟨27, true⟩, ⟨34, true⟩, ⟨36, true⟩, ⟨63, true⟩]]

def r34Leaf6Proof : LRATv3.Proof := [.add 82 [⟨9, false⟩, ⟨72, false⟩] [1,2,3,10,9,8,7,6,5,4,11,12,13,14,15],
.add 83 [⟨6, false⟩] [1,2,3,7,6,5,4,11,12,13,14,15,9,10,16,17,18,19,20],
.add 84 [⟨5, false⟩, ⟨4, false⟩] [1,2,3,5,4,11,12,13,15,9,10,16,17,19,20,70],
.add 85 [⟨43, true⟩, ⟨54, false⟩, ⟨72, false⟩] [1,2,3,43,52,82,83,8,9,66,24,41,51,58,5,4,11,12,16,84,63,50,64],
.add 86 [⟨32, true⟩, ⟨54, false⟩, ⟨72, false⟩] [1,2,3,43,52,82,83,8,9,66,24,41,51,58,5,4,11,12,16,84,85,22,46,61,50,70,29,30,77,27,71,74,34,81],
.add 87 [⟨23, false⟩, ⟨35, true⟩, ⟨44, false⟩, ⟨43, false⟩, ⟨22, true⟩, ⟨34, true⟩] [1,2,3,22,29,30,80],
.add 88 [⟨54, false⟩, ⟨72, false⟩] [1,2,3,43,52,82,83,8,9,66,24,41,51,58,5,4,11,12,16,84,85,22,46,61,50,86,39,87,73,32,34,72,27,71,81],
.add 89 [⟨5, false⟩] [1,2,3,6,5,4,11,12,13,15,9,10,16,17,19,20,70],
.add 90 [⟨25, false⟩, ⟨12, true⟩, ⟨63, false⟩, ⟨52, false⟩, ⟨54, true⟩] [1,2,3,24,26,32,35,41,75],
.add 91 [⟨44, false⟩, ⟨72, false⟩] [1,2,3,50,82,83,8,9,88,89,62,37,47,66,24,41,46,55,5,4,11,12,16,64,26,90,79,28,30,74,23,75,77,45,80],
.add 92 [⟨45, true⟩, ⟨34, true⟩, ⟨32, true⟩, ⟨72, false⟩] [1,2,3,82,83,8,9,86,89,62,91,63,22,46,66,42,56,5,4,11,12,16,67,26,70,28,29,76,25,75,36,77,80],
.add 93 [⟨34, true⟩, ⟨32, true⟩, ⟨72, false⟩] [1,2,3,82,83,8,9,86,89,91,63,22,92,49,67,24,46,53,61,42,56,5,11,12,16,70,29,31,76,27,72,75,33,80],
.add 94 [⟨32, true⟩, ⟨72, false⟩] [1,2,3,82,83,8,9,86,89,91,63,22,93,21,41,66,42,56,5,4,11,16,67,26,44,49,62,70,28,29,72,36,71,25,77],
.add 95 [⟨27, false⟩, ⟨72, false⟩] [1,2,3,36,82,83,8,9,88,89,91,63,22,94,37,38,61,42,57,5,4,11,12,16,62,31,40,49,67,24,71,27,73,32,80],
.add 96 [⟨72, false⟩] [1,2,3,82,83,8,9,88,89,91,63,22,94,37,38,61,42,57,5,4,11,12,16,62,40,49,67,24,95,72,27,71,33,73,29,81],
.del [6,7,13,14,15,17,18,19,20,27,28,32,36,39,45,50,52,53,56,58,61,64,67,74,76,81,82,85,86,87,88,91,92,93,94,95],
.add 97 [⟨52, false⟩, ⟨45, false⟩, ⟨34, true⟩] [1,2,3,24,83,8,9,10,89,96,69,26,49,51,54,63,68,42,47,57,5,11,12,16,90,80,30,33,73,23,75,78,40,79],
.add 98 [⟨45, false⟩, ⟨34, true⟩] [1,2,3,83,8,9,10,89,96,69,26,49,63,97,60,37,47,48,55,5,4,11,12,16,66],
.add 99 [⟨52, true⟩, ⟨34, true⟩] [1,2,3,83,8,9,10,66,42,57,5,4,11,12,16,84,96,69,26,98,65,47,60,22,62,43,72,34,35,77,78,25,73,30,80],
.add 100 [⟨34, true⟩] [1,2,3,83,8,9,10,89,96,69,26,98,65,99,24,51,54,62,37,46,47,55,5,11,12,16,68],
.add 101 [⟨45, true⟩] [1,2,3,83,8,9,10,89,96,65,69,26,100,21,41,44,66,42,47,59,5,4,11,16,60,22,38,62,70,29,30,71,25,72,34,77],
.add 102 [] [1,2,3,83,8,9,10,89,96,69,26,100,21,41,44,66,42,59,5,4,11,16,72,35,78,25,101,31,49,60,37,47,48,63]]

theorem r34Leaf6BasisIncluded : subCNFCheck r34Leaf6Basis r34Leaf6Formula = true := by decide

theorem r34Leaf6Checks : Unsatisfiable r34Leaf6Basis :=
  LRATv3.verifier_sound _ r34Leaf6Proof (by decide)

theorem r34Leaf6Unsat : Unsatisfiable r34Leaf6Formula :=
  unsat_of_subCNF _ _ r34Leaf6BasisIncluded r34Leaf6Checks

end RamseyBlueprint.PureKernel
