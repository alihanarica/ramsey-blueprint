import RamseyBlueprint.PureKernel.R34Formula
import RamseyBlueprint.SubCNF
import RamseyBlueprint.LRATv3
import RamseyBlueprint.PureKernel.R34Leaf_7

namespace RamseyBlueprint.PureKernel

set_option maxRecDepth 100000
set_option maxHeartbeats 0

def r34Leaf8Formula : CNF := [[⟨53, true⟩],
[⟨44, true⟩],
[⟨33, false⟩],
[⟨62, false⟩]] ++ r34Formula

def r34Leaf8Basis : CNF := [[⟨53, true⟩],
[⟨44, true⟩],
[⟨33, false⟩],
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
[⟨2, false⟩, ⟨8, false⟩, ⟨17, false⟩],
[⟨3, false⟩, ⟨4, false⟩, ⟨22, false⟩],
[⟨3, false⟩, ⟨5, false⟩, ⟨23, false⟩],
[⟨3, false⟩, ⟨6, false⟩, ⟨24, false⟩],
[⟨3, false⟩, ⟨7, false⟩, ⟨25, false⟩],
[⟨3, false⟩, ⟨8, false⟩, ⟨26, false⟩],
[⟨4, false⟩, ⟨5, false⟩, ⟨32, false⟩],
[⟨4, false⟩, ⟨7, false⟩, ⟨34, false⟩],
[⟨4, false⟩, ⟨8, false⟩, ⟨35, false⟩],
[⟨5, false⟩, ⟨6, false⟩, ⟨42, false⟩],
[⟨5, false⟩, ⟨7, false⟩, ⟨43, false⟩],
[⟨5, false⟩, ⟨8, false⟩, ⟨44, false⟩],
[⟨14, false⟩, ⟨16, false⟩, ⟨43, false⟩],
[⟨14, false⟩, ⟨17, false⟩, ⟨44, false⟩],
[⟨14, false⟩, ⟨18, false⟩, ⟨45, false⟩],
[⟨15, false⟩, ⟨16, false⟩, ⟨52, false⟩],
[⟨15, false⟩, ⟨17, false⟩, ⟨53, false⟩],
[⟨15, false⟩, ⟨18, false⟩, ⟨54, false⟩],
[⟨16, false⟩, ⟨18, false⟩, ⟨63, false⟩],
[⟨23, false⟩, ⟨25, false⟩, ⟨43, false⟩],
[⟨23, false⟩, ⟨26, false⟩, ⟨44, false⟩],
[⟨23, false⟩, ⟨27, false⟩, ⟨45, false⟩],
[⟨24, false⟩, ⟨25, false⟩, ⟨52, false⟩],
[⟨24, false⟩, ⟨26, false⟩, ⟨53, false⟩],
[⟨24, false⟩, ⟨27, false⟩, ⟨54, false⟩],
[⟨25, false⟩, ⟨27, false⟩, ⟨63, false⟩],
[⟨32, false⟩, ⟨34, false⟩, ⟨43, false⟩],
[⟨32, false⟩, ⟨35, false⟩, ⟨44, false⟩],
[⟨32, false⟩, ⟨36, false⟩, ⟨45, false⟩],
[⟨34, false⟩, ⟨36, false⟩, ⟨63, false⟩],
[⟨42, false⟩, ⟨44, false⟩, ⟨53, false⟩],
[⟨43, false⟩, ⟨45, false⟩, ⟨63, false⟩],
[⟨44, false⟩, ⟨45, false⟩, ⟨72, false⟩],
[⟨52, false⟩, ⟨54, false⟩, ⟨63, false⟩],
[⟨53, false⟩, ⟨54, false⟩, ⟨72, false⟩],
[⟨2, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨72, true⟩],
[⟨3, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨26, true⟩, ⟨27, true⟩, ⟨72, true⟩],
[⟨4, true⟩, ⟨5, true⟩, ⟨6, true⟩, ⟨32, true⟩, ⟨33, true⟩, ⟨42, true⟩],
[⟨4, true⟩, ⟨6, true⟩, ⟨9, true⟩, ⟨33, true⟩, ⟨36, true⟩, ⟨54, true⟩],
[⟨4, true⟩, ⟨7, true⟩, ⟨8, true⟩, ⟨34, true⟩, ⟨35, true⟩, ⟨62, true⟩],
[⟨4, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨7, true⟩, ⟨42, true⟩, ⟨43, true⟩, ⟨52, true⟩],
[⟨5, true⟩, ⟨6, true⟩, ⟨9, true⟩, ⟨42, true⟩, ⟨45, true⟩, ⟨54, true⟩],
[⟨7, true⟩, ⟨8, true⟩, ⟨9, true⟩, ⟨62, true⟩, ⟨63, true⟩, ⟨72, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨14, true⟩, ⟨22, true⟩, ⟨23, true⟩, ⟨32, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨15, true⟩, ⟨22, true⟩, ⟨24, true⟩, ⟨33, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨16, true⟩, ⟨22, true⟩, ⟨25, true⟩, ⟨34, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨17, true⟩, ⟨22, true⟩, ⟨26, true⟩, ⟨35, true⟩],
[⟨12, true⟩, ⟨13, true⟩, ⟨18, true⟩, ⟨22, true⟩, ⟨27, true⟩, ⟨36, true⟩],
[⟨12, true⟩, ⟨14, true⟩, ⟨16, true⟩, ⟨23, true⟩, ⟨25, true⟩, ⟨43, true⟩],
[⟨12, true⟩, ⟨14, true⟩, ⟨18, true⟩, ⟨23, true⟩, ⟨27, true⟩, ⟨45, true⟩],
[⟨12, true⟩, ⟨16, true⟩, ⟨17, true⟩, ⟨25, true⟩, ⟨26, true⟩, ⟨62, true⟩],
[⟨12, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨26, true⟩, ⟨27, true⟩, ⟨72, true⟩],
[⟨13, true⟩, ⟨14, true⟩, ⟨15, true⟩, ⟨32, true⟩, ⟨33, true⟩, ⟨42, true⟩],
[⟨13, true⟩, ⟨14, true⟩, ⟨16, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨13, true⟩, ⟨14, true⟩, ⟨18, true⟩, ⟨32, true⟩, ⟨36, true⟩, ⟨45, true⟩],
[⟨13, true⟩, ⟨15, true⟩, ⟨16, true⟩, ⟨33, true⟩, ⟨34, true⟩, ⟨52, true⟩],
[⟨13, true⟩, ⟨15, true⟩, ⟨18, true⟩, ⟨33, true⟩, ⟨36, true⟩, ⟨54, true⟩],
[⟨13, true⟩, ⟨16, true⟩, ⟨17, true⟩, ⟨34, true⟩, ⟨35, true⟩, ⟨62, true⟩],
[⟨13, true⟩, ⟨17, true⟩, ⟨18, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨24, true⟩, ⟨32, true⟩, ⟨33, true⟩, ⟨42, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨25, true⟩, ⟨32, true⟩, ⟨34, true⟩, ⟨43, true⟩],
[⟨22, true⟩, ⟨23, true⟩, ⟨27, true⟩, ⟨32, true⟩, ⟨36, true⟩, ⟨45, true⟩],
[⟨22, true⟩, ⟨24, true⟩, ⟨25, true⟩, ⟨33, true⟩, ⟨34, true⟩, ⟨52, true⟩],
[⟨22, true⟩, ⟨24, true⟩, ⟨27, true⟩, ⟨33, true⟩, ⟨36, true⟩, ⟨54, true⟩],
[⟨22, true⟩, ⟨25, true⟩, ⟨26, true⟩, ⟨34, true⟩, ⟨35, true⟩, ⟨62, true⟩],
[⟨22, true⟩, ⟨26, true⟩, ⟨27, true⟩, ⟨35, true⟩, ⟨36, true⟩, ⟨72, true⟩]]

def r34Leaf8Proof : LRATv3.Proof := [.add 84 [⟨8, false⟩] [1,2,3,4,10,9,8,7,6,5,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28],
.add 85 [⟨5, true⟩, ⟨72, false⟩] [1,2,3,4,8,9,10,11,47,49,51,59],
.add 86 [⟨5, false⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,14,18,19,23,28,11,47,61],
.add 87 [⟨5, false⟩] [1,2,3,4,7,6,5,12,13,14,18,19,23,28,11,47,61],
.add 88 [⟨54, true⟩, ⟨23, true⟩, ⟨32, true⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,61,14,8,9,10,11,30,59,31,49,60,48,58,77,39,40,64,68,32,69,74,46,78],
.add 89 [⟨23, true⟩, ⟨32, true⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,61,14,8,9,10,11,30,77,40,64,85,60,88,41,50,58,29,48,68,69,34,73,46,79],
.add 90 [⟨43, false⟩, ⟨14, false⟩, ⟨23, false⟩, ⟨12, true⟩] [1,2,3,4,29,30,36,37,47,68],
.add 91 [⟨14, false⟩, ⟨23, false⟩, ⟨12, true⟩] [1,2,3,4,30,37,47,84,11,87,8,9,85,60,90,58,50,59,31,38,52,53,69],
.add 92 [⟨52, false⟩, ⟨32, true⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,84,11,86,8,9,85,60,50,59,48,88,37,38,91,70,32,33,64,68,39,69,71,46,81],
.add 93 [⟨32, true⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,84,11,86,8,9,85,60,89,37,91,70,33,64,92,58,36,48,59,34,68,69,41,72,46,80],
.add 94 [⟨43, false⟩, ⟨23, false⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,19,8,9,10,11,36,37,47,85,60,48,59,50,90,93,43,44,63,35,64,33,62,41,65,82],
.add 95 [⟨23, false⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,19,8,9,10,11,37,47,85,60,91,93,44,64,33,62,94,58,39,50,59,38,45,65,35,63,83],
.del [7,10,14,15,16,19,21,22,24,25,26,27,28,36,37,49,51,52,53,61,65,68,69,71,72,77,78,79,88,89,90,91,92],
.add 96 [⟨52, false⟩, ⟨17, false⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,17,11,18,30,33,47,62,20,9,39,40,70,23,44,82,43,85,60,46,50,59,74,35,66,38,83],
.add 97 [⟨17, false⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,17,11,18,30,33,47,62,20,9,40,70,23,44,85,60,95,96,58,43,48,59,41,67,35,63,73],
.add 98 [⟨52, true⟩, ⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,84,11,86,8,9,58,85,60,48,59,93,43,44,94,97,64,40,62,34,75,29,67,42,76,80],
.add 99 [⟨4, false⟩] [1,2,3,4,6,5,12,13,18,47,84,11,86,8,9,85,60,93,44,95,97,64,40,62,98,32,50,59,45,48,75,76,31,66,42,81],
.del [5,6,12,13,17,18,20,23,29,30,31,32,33,34,35,38,39,40,41,42,45,48,58,59,62,63,64,66,67,70,73,74,75,76,80,81,82,83,86,93,94,95,96,97,98],
.add 100 [] [1,2,3,4,47,84,11,87,8,9,85,60,99,54,44,56,43,46,55,50,57]]

theorem r34Leaf8BasisIncluded : subCNFCheck r34Leaf8Basis r34Leaf8Formula = true := by decide

theorem r34Leaf8Checks : Unsatisfiable r34Leaf8Basis :=
  LRATv3.verifier_sound _ r34Leaf8Proof (by decide)

theorem r34Leaf8Unsat : Unsatisfiable r34Leaf8Formula :=
  unsat_of_subCNF _ _ r34Leaf8BasisIncluded r34Leaf8Checks

end RamseyBlueprint.PureKernel
