import RamseyBlueprint.LRATv2

namespace RamseyBlueprint

set_option maxRecDepth 100000
set_option maxHeartbeats 0

noncomputable def externalPilotProofChunk0 : LRATv2.Proof := [
  .add 41 [⟨18, false⟩, ⟨24, false⟩, ⟨30, false⟩] [20, 18, 19, 37],
  .add 42 [⟨12, false⟩, ⟨24, false⟩, ⟨30, false⟩] [20, 15, 16, 34],
  .add 43 [⟨6, false⟩, ⟨24, false⟩, ⟨30, false⟩] [20, 9, 10, 28],
  .add 44 [⟨24, false⟩, ⟨30, false⟩] [41, 42, 33, 43, 24, 27, 1],
  .del [41],
  .add 45 [⟨12, true⟩, ⟨6, true⟩, ⟨24, true⟩] [29, 35, 24, 2],
  .add 46 [⟨18, true⟩, ⟨6, true⟩, ⟨24, true⟩] [29, 38, 27, 5],
  .add 47 [⟨6, true⟩, ⟨30, false⟩] [44, 45, 16, 46, 19, 13, 32],
  .add 48 [⟨18, false⟩, ⟨30, false⟩] [47, 10, 19, 7, 26],
  .add 49 [⟨12, false⟩, ⟨30, false⟩] [47, 10, 16, 4, 23],
  .del [42],
  .add 50 [⟨30, false⟩] [44, 48, 38, 49, 35, 33, 11],
  .add 51 [⟨18, true⟩, ⟨12, true⟩] [50, 36, 39, 33, 12],
  .add 52 [⟨24, true⟩, ⟨12, true⟩] [50, 36, 40, 35, 14],
  .del [45],
  .add 53 [⟨12, true⟩, ⟨6, false⟩] [51, 7, 52, 9, 18, 25],
  .add 54 [⟨24, false⟩, ⟨6, false⟩] [53, 4, 9, 15, 22],
  .del [43],
  .add 55 [⟨18, false⟩, ⟨6, false⟩] [53, 4, 7, 13, 21],
  .add 56 [⟨6, false⟩] [50, 54, 40, 55, 39, 38, 17],
  .add 57 [⟨5, true⟩] [56, 50, 30],
  .add 58 [⟨18, true⟩] [50, 56, 57, 39, 27, 6],
  .add 59 [⟨24, false⟩, ⟨12, false⟩] [58, 13, 15, 18, 31],
  .add 60 [⟨24, true⟩] [50, 56, 57, 40, 29, 8],
  .add 61 [⟨16, false⟩] [60, 58, 18],
  .add 62 [⟨12, false⟩] [60, 59],
  .add 63 [⟨11, true⟩] [62, 50, 36],
  .add 64 [⟨2, true⟩] [62, 56, 24],
  .add 65 [] [64, 63, 57, 3]
]

noncomputable def externalPilotProof : LRATv2.Proof :=
  externalPilotProofChunk0

end RamseyBlueprint
