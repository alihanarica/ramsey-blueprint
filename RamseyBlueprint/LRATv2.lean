import RamseyBlueprint.LRAT
import RamseyBlueprint.GeneralEncoding

namespace RamseyBlueprint
namespace LRATv2

/-- Stable external clause IDs. Deletion removes entries without renumbering survivors. -/
abbrev Database := List (Nat × Clause)

inductive Step where
  | add (id : Nat) (clause : Clause) (hints : List Nat)
  | del (ids : List Nat)
  deriving Repr, DecidableEq

abbrev Proof := List Step

def clauses (db : Database) : CNF := db.map Prod.snd

def erase (db : Database) (ids : List Nat) : Database :=
  db.filter (fun entry => !(ids.contains entry.1))

/-- Missing IDs map beyond the list end and are rejected by checkRUP. -/
def hintPositions (db : Database) (hints : List Nat) : List Nat :=
  hints.map (fun id => db.findIdx (fun entry => entry.1 == id))

def numberClauses : Nat → CNF → Database
  | _, [] => []
  | first, cl :: rest => (first, cl) :: numberClauses (first + 1) rest

theorem clauses_number (first : Nat) (f : CNF) : clauses (numberClauses first f) = f := by
  induction f generalizing first with
  | nil => rfl
  | cons cl rest ih =>
    change cl :: clauses (numberClauses (first+1) rest) = cl :: rest
    rw [ih]

theorem erase_preserves_sat (a : Assignment) (db : Database) (ids : List Nat)
    (h : evalCNF a (clauses db) = true) : evalCNF a (clauses (erase db ids)) = true := by
  apply (evalCNF_true_iff _ _).mpr
  intro cl hm
  obtain ⟨entry, he, hc⟩ := List.mem_map.mp hm
  apply (evalCNF_true_iff _ _).mp h cl
  exact List.mem_map.mpr ⟨entry, (List.mem_filter.mp he).1, hc⟩

/-- RUP only: no RAT support and no trust in the external solver or converter. -/
def verify (db : Database) (lastId : Nat) : Proof → Bool
  | [] => false
  | .del ids :: rest => verify (erase db ids) lastId rest
  | .add id cl hints :: rest =>
    if lastId < id then
      if checkRUP (clauses db) cl (hintPositions db hints) then
        match cl with
        | [] => true
        | _ :: _ => verify ((id, cl) :: db) id rest
      else false
    else false

theorem verify_sound_aux (a : Assignment) :
    ∀ (proof : Proof) (db : Database) (lastId : Nat),
      evalCNF a (clauses db) = true → verify db lastId proof = true → False
  | [], _, _, _, h => Bool.noConfusion h
  | .del ids :: rest, db, lastId, hsat, h =>
    verify_sound_aux a rest (erase db ids) lastId (erase_preserves_sat a db ids hsat) h
  | .add id cl hints :: rest, db, lastId, hsat, h => by
    simp only [verify] at h
    split at h
    · split at h
      · next hrup =>
        have hcl : evalClause a cl = true := by
          cases hc : evalClause a cl with
          | true => rfl
          | false =>
            exact False.elim (checkRUP_sound hsat cl (hintPositions db hints)
              (allFalse_of_evalClause_false hc) hrup)
        cases cl with
        | nil => exact Bool.noConfusion hcl
        | cons l ls =>
          apply verify_sound_aux a rest ((id, l :: ls) :: db) id _ h
          simp only [clauses, List.map_cons, evalCNF, hcl, Bool.true_and]
          exact hsat
      · exact Bool.noConfusion h
    · exact Bool.noConfusion h

def verifyLrat (f : CNF) (proof : Proof) : Bool :=
  verify (numberClauses 1 f) f.length proof

/-- Deletion-aware, stable-ID LRAT-RUP verifier soundness, entirely kernel checked. -/
theorem verifier_sound (f : CNF) (proof : Proof) (h : verifyLrat f proof = true) :
    Unsatisfiable f := by
  intro a
  cases hsat : evalCNF a f with
  | false => rfl
  | true =>
    apply False.elim
    apply verify_sound_aux a proof (numberClauses 1 f) f.length _ h
    simpa only [clauses_number] using hsat

end LRATv2
end RamseyBlueprint
