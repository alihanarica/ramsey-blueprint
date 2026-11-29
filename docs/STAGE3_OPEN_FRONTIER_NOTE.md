# Frozen open-frontier note: Stages3A–3C

**Disposition:** STOP_AND_PIVOT, approved29November2026. No open Ramsey bound was improved. No new Lean module or open-frontier theorem was produced. Do not restart these searches as part of release verification.

## Targets and literature snapshot

| Target | Approved literature snapshot | Search endpoint |
|---|---|---|
| GR(4,K4,2) | 15 ≤ GR ≤17 | n15/n16 in3A–3B; n15 in3C |
| R(K3,J4,J4), J4=K4−e | 21 ≤ R ≤22 | n21 |

Here GR(r,Ks,t) is the least n such that every r-edge-coloring has a Ks using **at most t colors**; it is not Gallai–Ramsey notation. J4 is non-induced: a monochromatic K4 contains six J4 copies.

Snapshot sources: Lidický, McKinley, Pfender and Van Overberghe(2025), EJC32(4)P4.64, DOI[10.37236/13577](https://doi.org/10.37236/13577), Table1; Radziszowski, *Small Ramsey Numbers*, DS1.18(24April2026), DOI[10.37236/21](https://doi.org/10.37236/21), p68. This is a historical snapshot, **not a new November2026 exhaustive literature audit**. A fresh mathematical discovery would require another literature check; none occurred.

## What was tried

3A compared eight candidate families and piloted four. Seven endpoint instances stopped UNKNOWN at declared trace/round caps; relaxation models were never accepted as combinatorial witnesses. 3B used complete default trace-free CaDiCaL plus circulant enumeration/annealing. All three complete CNF endpoints remained UNKNOWN. Structural scans covered4^7=16384 and3^10=59049 distance-color words, not graph-isomorphism classes.

3C combined:

1. Nine color-preserving block/cyclic action classes: A1 Z5,Z3,1+Z7,1+Z14; A2 Z7,Z3,1+Z5,1+Z10,1+Z20. Seven restricted-class UNSAT reports, two Z3 UNKNOWNs. No general UNSAT conclusion.
2. Weighted breakout/tabu, two-edge color swaps, and additional alternating four-cycle swaps. Two-edge swaps preserve global color counts, not all vertex-color degrees; the four-cycle moves preserve the latter. True unweighted violations rank the saved models. Five distinct canonical matrices per target had costs A1 `[3,5,7,7,7]`, A2 `[6,6,6,6,7]`; no pairwise nonisomorphism claim.
3. SAT-LNS on full CNFs with all non-free edges fixed by units:216 A1 trials(175 local UNSAT,41 UNKNOWN) and948 A2 trials(946 local UNSAT,2 UNKNOWN). Total1164 trials,1121 local UNSAT,43 UNKNOWN, **0 SAT**. Every saved trial formula hash was replayed from base+units.

## Near-miss summaries, not witnesses

| Best matrix | Violations | Edge-color histogram | Root color degrees | Forbidden examples |
|---|---:|---|---|---|
| A1 n15 | 3 two-color-or-fewer K4s | `[27,25,27,26]` | `[4,4,3,3]` | 0-based vertex sets `{0,1,5,8}`, `{1,3,8,13}`, `{4,7,9,14}` |
| A2 n21 | 6 red triangles; J4 counts `[0,0]` | `[62,84,64]` | `[6,8,6]` | Has red triangles; therefore not a Ramsey avoidance coloring |

All positive-cost matrices fail the independent direct semantic checker. They establish no lower bound. The best raw costs stayed3/6 through3C. Low violation count does not imply small Hamming distance to a valid coloring or eventual success with more time.

## Budget and engineering qualifications

3B conservative charge1097.513/1200s;3C1010.901/1200s, each3C target below600s.3B/3C raw LRAT output0bytes. Two pre-search3C Python bootstraps failed due a module-name collision; their exit codes could not be recovered and were left null. A persistent parent then recorded all1175 actual search child exit codes. In44 A1 LNS trials, covering all active violations required26/30/32/36 edges rather than nominal25; actual/nominal widths were separately reported. A2 had no such mismatch. No failures or parameter deviations were turned into mathematical claims.

This public note intentionally omits thousands of historical intermediate logs and matrices. It is an engineering/discovery summary, not a certificate for the open frontiers. The v1.0 acceptance gates cover only the classical approved proof core. Publication of that core, or a new problem-family choice, is a separate human decision; no new search is authorized by running the release verifier.
