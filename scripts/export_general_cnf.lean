import RamseyBlueprint.GeneralEncoding

open RamseyBlueprint

/-- Diagnostic runtime exporter; proof acceptance still happens in Lean's kernel. -/
def main (args : List String) : IO Unit := do
  match args.map String.toNat? with
  | [some s, some t, some n] =>
    let formula := generalRamseyCNF s t n
    let maximum := formula.foldl (fun acc cl => cl.foldl (fun m lit => max m lit.var) acc) 0
    IO.println s!"p cnf {maximum} {formula.length}"
    for cl in formula do
      let terms := cl.map (fun lit => (if lit.sign then "" else "-") ++ toString lit.var)
      IO.println (String.intercalate " " terms ++ " 0")
  | _ => throw (IO.userError "usage: export_general_cnf.lean s t n")
