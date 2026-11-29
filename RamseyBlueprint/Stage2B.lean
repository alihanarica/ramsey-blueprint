import RamseyBlueprint.Stage2
import RamseyBlueprint.GeneralSymmetry
import RamseyBlueprint.ExternalPilotV3
import RamseyBlueprint.Ramsey34Data

namespace RamseyBlueprint

set_option maxRecDepth 100000
set_option maxHeartbeats 0

private def v2ToV3 : LRATv2.Step → LRATv3.Step
  | .add id cl hints => .add id cl hints
  | .del ids => .del ids

/-- The compact parser preserves every ID, literal, hint and deletion in the pilot. -/
theorem compact_pilot_events_match :
    LRATv3.parse externalPilotV3Text = some (externalPilotProof.map v2ToV3) := by decide

private def trieExample : LRATv3.Trie :=
  LRATv3.set (LRATv3.set .empty (LRATv3.keyBits 1) (some [⟨7,true⟩]))
    (LRATv3.keyBits 129) (some [⟨8,false⟩])

theorem trie_distinct_ids :
    LRATv3.get trieExample (LRATv3.keyBits 1) = some [⟨7,true⟩] ∧
    LRATv3.get trieExample (LRATv3.keyBits 129) = some [⟨8,false⟩] := by decide

theorem trie_delete_preserves_other :
    LRATv3.get (LRATv3.erase trieExample [1]) (LRATv3.keyBits 1) = none ∧
    LRATv3.get (LRATv3.erase trieExample [1]) (LRATv3.keyBits 129) = some [⟨8,false⟩] := by decide

theorem parser_invalid_alphabet : LRATv3.parse "!" = none := by decide

theorem parser_unterminated_varint : LRATv3.parse "g" = none := by decide

theorem parser_zero_id : LRATv3.parse "AAAA" = none := by decide

theorem parser_unknown_tag : LRATv3.parse "C" = none := by decide

theorem missing_trie_hint_rejected :
    LRATv3.verifyLrat [[⟨1,true⟩], [⟨1,false⟩]] [.del [1], .add 3 [] [1,2]] = false := by decide

end RamseyBlueprint

#print axioms RamseyBlueprint.hasMonoClique_relabel_iff
#print axioms RamseyBlueprint.ramsey_alternative_relabel_iff
#print axioms RamseyBlueprint.exists_zero_order_perm
#print axioms RamseyBlueprint.sym_zero_order_unsat_implies_ramsey
#print axioms RamseyBlueprint.LRATv3.verifier_sound
#print axioms RamseyBlueprint.LRATv3.string_verifier_sound
#print axioms RamseyBlueprint.external_pilot_v3_cert_checks
#print axioms RamseyBlueprint.external_pilot_v3_ramsey33
#print axioms RamseyBlueprint.compact_pilot_events_match
#print axioms RamseyBlueprint.trie_distinct_ids
#print axioms RamseyBlueprint.trie_delete_preserves_other
#print axioms RamseyBlueprint.parser_invalid_alphabet
#print axioms RamseyBlueprint.parser_unterminated_varint
#print axioms RamseyBlueprint.parser_zero_id
#print axioms RamseyBlueprint.parser_unknown_tag
#print axioms RamseyBlueprint.missing_trie_hint_rejected
