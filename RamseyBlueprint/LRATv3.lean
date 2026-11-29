import RamseyBlueprint.LRAT
import RamseyBlueprint.GeneralEncoding

namespace RamseyBlueprint.LRATv3

/-- Structural recursion avoids well-founded proof reductions inside the checker.
The fuel id is ample; the numeric key itself is halved and stops at zero. -/
def keyBitsFuel : Nat → Nat → List Bool
  | 0, _ => []
  | fuel+1, id => if id = 0 then [] else (id % 2 == 1) :: keyBitsFuel fuel (id/2)

/-- Positive IDs are traversed in O(log id) binary digits, least significant first. -/
def keyBits (id : Nat) : List Bool := keyBitsFuel id id

inductive Trie where
  | empty
  | node (cell : Option Clause) (left right : Trie)
  deriving Repr

def cell : Trie → Option Clause
  | .empty => none
  | .node v _ _ => v

def left : Trie → Trie
  | .empty => .empty
  | .node _ l _ => l

def right : Trie → Trie
  | .empty => .empty
  | .node _ _ r => r

/-- Empty subtries are pruned, including when a deleted key has no surviving descendants. -/
def mk : Option Clause → Trie → Trie → Trie
  | none, .empty, .empty => .empty
  | v, l, r => .node v l r

def get (db : Trie) : List Bool → Option Clause
  | [] => cell db
  | false :: bs => get (left db) bs
  | true :: bs => get (right db) bs

def set (db : Trie) : List Bool → Option Clause → Trie
  | [], v => mk v (left db) (right db)
  | false :: bs, v => mk (cell db) (set (left db) bs v) (right db)
  | true :: bs, v => mk (cell db) (left db) (set (right db) bs v)

def ValueSat (a : Assignment) (v : Option Clause) : Prop :=
  ∀ cl, v = some cl → evalClause a cl = true

def Sat (a : Assignment) : Trie → Prop
  | .empty => True
  | .node v l r => ValueSat a v ∧ Sat a l ∧ Sat a r

private theorem cell_sat {a : Assignment} {db : Trie} (h : Sat a db) : ValueSat a (cell db) := by
  cases db with
  | empty => intro cl hc; exact Option.noConfusion hc
  | node v l r => exact h.1

private theorem left_sat {a : Assignment} {db : Trie} (h : Sat a db) : Sat a (left db) := by
  cases db with
  | empty => trivial
  | node v l r => exact h.2.1

private theorem right_sat {a : Assignment} {db : Trie} (h : Sat a db) : Sat a (right db) := by
  cases db with
  | empty => trivial
  | node v l r => exact h.2.2

private theorem mk_sat {a : Assignment} {v : Option Clause} {l r : Trie}
    (hv : ValueSat a v) (hl : Sat a l) (hr : Sat a r) : Sat a (mk v l r) := by
  cases v <;> cases l <;> cases r <;> simp_all [mk, Sat]

theorem set_sat {a : Assignment} (path : List Bool) {db : Trie} {v : Option Clause}
    (h : Sat a db) (hv : ValueSat a v) : Sat a (set db path v) := by
  induction path generalizing db with
  | nil => exact mk_sat hv (left_sat h) (right_sat h)
  | cons bit bs ih =>
    cases bit with
    | false => exact mk_sat (cell_sat h) (ih (left_sat h)) (right_sat h)
    | true => exact mk_sat (cell_sat h) (left_sat h) (ih (right_sat h))

theorem get_sat {a : Assignment} (path : List Bool) {db : Trie} {cl : Clause}
    (h : Sat a db) (hg : get db path = some cl) : evalClause a cl = true := by
  induction path generalizing db with
  | nil => exact cell_sat h cl hg
  | cons bit bs ih =>
    cases bit with
    | false => exact ih (left_sat h) hg
    | true => exact ih (right_sat h) hg

def checkRUP (db : Trie) : Clause → List Nat → Bool
  | _, [] => false
  | falsified, id :: rest =>
    match get db (keyBits id) with
    | none => false
    | some cl =>
      match reduceClause falsified cl with
      | [] => true
      | [u] => checkRUP db (negLit u :: falsified) rest
      | _ => false

theorem checkRUP_sound {a : Assignment} {db : Trie} (hsat : Sat a db) :
    ∀ (falsified : Clause) (hints : List Nat),
      allFalse a falsified → checkRUP db falsified hints = true → False
  | _, [], _, h => Bool.noConfusion h
  | fs, id :: rest, hfs, h => by
    simp only [checkRUP] at h
    cases hg : get db (keyBits id) with
    | none => rw [hg] at h; exact Bool.noConfusion h
    | some cl =>
      rw [hg] at h
      dsimp only at h
      have hcl : evalClause a cl = true := get_sat _ hsat hg
      have hr : evalClause a (reduceClause fs cl) = true := by
        rw [evalClause_reduceClause a fs hfs cl]; exact hcl
      cases hred : reduceClause fs cl with
      | nil => rw [hred] at hr; exact Bool.noConfusion hr
      | cons u us =>
        cases us with
        | nil =>
          rw [hred] at h hr
          dsimp only at h
          simp only [evalClause, Bool.or_false] at hr
          have hn : evalLit a (negLit u) = false := by simp [evalLit_negLit, hr]
          exact checkRUP_sound hsat (negLit u :: fs) rest (allFalse_cons hn hfs) h
        | cons _ _ => rw [hred] at h; exact Bool.noConfusion h

inductive Step where
  | add (id : Nat) (clause : Clause) (hints : List Nat)
  | del (ids : List Nat)
  deriving Repr, DecidableEq
abbrev Proof := List Step

def erase (db : Trie) : List Nat → Trie
  | [] => db
  | id :: ids => erase (set db (keyBits id) none) ids

private theorem none_sat (a : Assignment) : ValueSat a none := by
  intro cl h; exact Option.noConfusion h

private theorem some_sat {a : Assignment} {cl : Clause} (h : evalClause a cl = true) :
    ValueSat a (some cl) := by
  intro other he; cases he; exact h

theorem erase_sat {a : Assignment} (ids : List Nat) {db : Trie} (h : Sat a db) :
    Sat a (erase db ids) := by
  induction ids generalizing db with
  | nil => exact h
  | cons id ids ih => exact ih (set_sat _ h (none_sat a))

def load (db : Trie) (next : Nat) : CNF → Trie
  | [] => db
  | cl :: rest => load (set db (keyBits next) (some cl)) (next+1) rest

theorem load_sat (a : Assignment) : ∀ (f : CNF) (db : Trie) (next : Nat),
    Sat a db → evalCNF a f = true → Sat a (load db next f)
  | [], _, _, h, _ => h
  | cl :: rest, db, next, h, hf => by
    simp only [evalCNF, Bool.and_eq_true] at hf
    exact load_sat a rest _ (next+1) (set_sat _ h (some_sat hf.1)) hf.2

def verify (db : Trie) (lastId : Nat) : Proof → Bool
  | [] => false
  | .del ids :: rest => verify (erase db ids) lastId rest
  | .add id cl hints :: rest =>
    if lastId < id then
      if checkRUP db cl hints then
        match cl with
        | [] => true
        | _ :: _ => verify (set db (keyBits id) (some cl)) id rest
      else false
    else false

theorem verify_sound_aux (a : Assignment) : ∀ (proof : Proof) (db : Trie) (lastId : Nat),
    Sat a db → verify db lastId proof = true → False
  | [], _, _, _, h => Bool.noConfusion h
  | .del ids :: rest, db, lastId, hs, h =>
    verify_sound_aux a rest _ lastId (erase_sat ids hs) h
  | .add id cl hints :: rest, db, lastId, hs, h => by
    simp only [verify] at h
    split at h
    · split at h
      · next hrup =>
        have hc : evalClause a cl = true := by
          cases he : evalClause a cl with
          | true => rfl
          | false => exact False.elim (checkRUP_sound hs cl hints (allFalse_of_evalClause_false he) hrup)
        cases cl with
        | nil => exact Bool.noConfusion hc
        | cons l ls => exact verify_sound_aux a rest _ id (set_sat _ hs (some_sat hc)) h
      · exact Bool.noConfusion h
    · exact Bool.noConfusion h

def verifyLrat (f : CNF) (proof : Proof) : Bool := verify (load .empty 1 f) f.length proof

theorem verifier_sound (f : CNF) (proof : Proof) (h : verifyLrat f proof = true) :
    Unsatisfiable f := by
  intro a
  cases hs : evalCNF a f with
  | false => rfl
  | true => exact False.elim (verify_sound_aux a proof _ f.length (load_sat a f .empty 1 trivial hs) h)

/-- Base-32 little-endian varints, carried in a 64-character ASCII alphabet. -/
def digit (c : Char) : Option Nat :=
  let n := c.toNat
  if 65 ≤ n ∧ n ≤ 90 then some (n-65)
  else if 97 ≤ n ∧ n ≤ 122 then some (n-97+26)
  else if 48 ≤ n ∧ n ≤ 57 then some (n-48+52)
  else if n = 43 then some 62
  else if n = 47 then some 63 else none

def decodeChars : List Char → Nat → Nat → List Nat → Option (List Nat)
  | [], _, power, out => if power = 1 then some out.reverse else none
  | c :: cs, acc, power, out => do
    let d ← digit c
    if d < 32 then decodeChars cs 0 1 ((acc+d*power) :: out)
    else decodeChars cs (acc+(d%32)*power) (power*32) out

def takeBlock : Nat → List Nat → Option (List Nat × List Nat)
  | 0, xs => some ([], xs)
  | _+1, [] => none
  | n+1, x::xs => do
    let (taken, rest) ← takeBlock n xs
    pure (x::taken, rest)

def decodeLit (n : Nat) : Option Lit :=
  if n < 2 then none else some ⟨n/2, n%2 == 1⟩

def parseStep : List Nat → Option (Step × List Nat)
  | 0 :: id :: count :: xs => do
    if id = 0 then none else do
      let (raw, xs) ← takeBlock count xs
      let clause ← raw.mapM decodeLit
      match xs with
      | hcount :: xs =>
        let (hints, rest) ← takeBlock hcount xs
        if hints.any (· == 0) then none else pure (.add id clause hints, rest)
      | [] => none
  | 1 :: count :: xs => do
    let (ids, rest) ← takeBlock count xs
    if ids.any (· == 0) then none else pure (.del ids, rest)
  | _ => none

/-- Structural fuel is the token count, not a trusted external resource oracle. -/
def parseFuel : Nat → List Nat → Option Proof
  | _, [] => some []
  | 0, _ :: _ => none
  | fuel+1, xs => do
    let (step, rest) ← parseStep xs
    let proof ← parseFuel fuel rest
    pure (step :: proof)

/-- Total parser: invalid alphabet, truncation, tags, or zero IDs return none. -/
def parse (text : String) : Option Proof := do
  let tokens ← decodeChars text.toList 0 1 []
  parseFuel tokens.length tokens

def verifyString (f : CNF) (text : String) : Bool :=
  match parse text with
  | none => false
  | some proof => verifyLrat f proof

/-- Parser errors cannot admit a theorem; any parsed data still goes through the sound checker. -/
theorem string_verifier_sound (f : CNF) (text : String) (h : verifyString f text = true) :
    Unsatisfiable f := by
  unfold verifyString at h
  cases hp : parse text with
  | none => rw [hp] at h; exact Bool.noConfusion h
  | some proof => rw [hp] at h; exact verifier_sound f proof h

end RamseyBlueprint.LRATv3
