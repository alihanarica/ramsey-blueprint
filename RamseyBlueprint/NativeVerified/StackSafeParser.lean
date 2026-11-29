import RamseyBlueprint.LRATv3

namespace RamseyBlueprint.NativeVerified
open LRATv3

/-- Tail-recursive event assembly; no changes to protected LRATv3 source. -/
def parseLoop : Nat → List Nat → Proof → Option Proof
  | _, [], acc => some acc.reverse
  | 0, _ :: _, _ => none
  | fuel+1, xs, acc => do
    let (step, rest) ← parseStep xs
    parseLoop fuel rest (step :: acc)

theorem parseLoop_eq (fuel : Nat) : ∀ xs acc,
    parseLoop fuel xs acc = (parseFuel fuel xs).map (fun p => acc.reverse ++ p) := by
  induction fuel with
  | zero => intro xs acc; cases xs <;> simp [parseLoop, parseFuel]
  | succ fuel ih =>
    intro xs acc
    cases xs with
    | nil => simp [parseLoop, parseFuel]
    | cons x xs =>
      cases h : parseStep (x :: xs) with
      | none => simp [parseLoop, parseFuel, h]
      | some pair =>
        rcases pair with ⟨step, rest⟩
        simp only [parseLoop, parseFuel, h]
        dsimp only [Bind.bind, Option.bind, Pure.pure]
        rw [ih]
        cases hp : parseFuel fuel rest <;>
          simp [hp, List.reverse_cons, List.append_assoc]

def parseFast (text : String) : Option Proof := do
  let tokens ← decodeChars text.toList 0 1 []
  parseLoop tokens.length tokens []

theorem parseFast_eq (text : String) : parseFast text = parse text := by
  unfold parseFast parse
  cases h : decodeChars text.toList 0 1 [] with
  | none => rfl
  | some tokens =>
    change parseLoop tokens.length tokens [] = parseFuel tokens.length tokens
    rw [parseLoop_eq]
    cases hp : parseFuel tokens.length tokens <;> simp

def verifyStringFast (f : CNF) (text : String) : Bool :=
  match parseFast text with
  | none => false
  | some proof => LRATv3.verifyLrat f proof

/-- The compiler rewrite is theorem-backed; the logical checker is still v3.
Only importing this NativeVerified module enables this rewrite. -/
@[csimp] theorem verifyString_eq_fast : LRATv3.verifyString = verifyStringFast := by
  funext f text
  simp only [LRATv3.verifyString, verifyStringFast, parseFast_eq]
  rfl

end RamseyBlueprint.NativeVerified
