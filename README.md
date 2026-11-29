# Ramsey Blueprint v1.0

[![verify](https://github.com/alihanarica/ramsey-blueprint/actions/workflows/verify.yml/badge.svg)](https://github.com/alihanarica/ramsey-blueprint/actions/workflows/verify.yml) [![release](https://img.shields.io/github/v/release/alihanarica/ramsey-blueprint)](https://github.com/alihanarica/ramsey-blueprint/releases) [![license: MIT](https://img.shields.io/badge/license-MIT-green.svg)](LICENSE)

A reproducible Lean 4 certificate-verification example with explicitly separated **PureKernel**, **NativeVerified**, and external **CakeML `cake_lpr`** checks.

## In plain words

When a search program says "there is no counterexample", should you believe it? Large search programs can have bugs. This project shows the alternative: the search result is turned into a **certificate**, and two independent, formally verified checkers must accept it, the Lean 4 proof kernel and the CakeML checker `cake_lpr`. One command rebuilds everything from scratch in a sandboxed copy and checks every certificate again, so nobody has to trust the original search, or the author.

**The maths, briefly.** Color every connection between n points red or blue. Ramsey's theorem says that once n is large enough, a group whose connections are all one color cannot be avoided. With 5 points you can still avoid a one-color triangle; with 6 points you cannot, however you color. That is R(3,3) = 6. This repository re-proves that bound and two larger classical ones, R(3,4) ≤ 9 and R(4,4) ≤ 18, where the case analysis is far too large to check by hand.

![R(3,3) = 6: a 5-point coloring with no one-color triangle, and a 6-point coloring that cannot avoid one](docs/images/r33-explained.svg)

![Output of scripts/verify_release.py: four clean Lean builds, axiom checks, 13 cake_lpr certificates accepted, negative control rejected, PASS](docs/images/verify-release-pass.png)

*Actual output of the one-command verifier, re-run on 29 Nov 2026 in a clean Linux x86_64 VM (Lean 4.16.0, `cake_lpr` commit 033aad5, Landlock ABI 7) before publication. The `verify` badge above repeats the same run on GitHub Actions for every change.*

## English summary

This repository re-verifies the **classical, already-known** bounds R(3,3) ≤ 6, R(3,4) ≤ 9 and R(4,4) ≤ 18. It does **not** establish a new Ramsey record. The Stage 3A–3C discovery experiments obtained **no new open bound**; the two investigated frontiers are frozen. This is a software/formal-verification release, not a claim of new Ramsey mathematics.

## Türkçe özet

Bu paket bilinen klasik R(3,3) ≤ 6 ve R(3,4) ≤ 9 sınırlarını saf Lean çekirdeğinde; R(4,4) ≤ 18 sınırını açıkça etiketlenmiş native dalında yeniden doğrular. **Yeni açık sınır elde edilmemiştir.** `cake_lpr` çapraz kontrolü, `Lean.ofReduceBool` aksiyomunu Lean içinde mantıksal olarak kaldırmaz. 3A–3C keşif kayıtları sonuçsuzdur; A1/A2 cephesi dondurulmuştur.

## Architecture and trust boundary

```text
Mathematical edge colorings / RamseyUpperBound
                  |
       proved encoding + symmetry bridges
                  |
          exact mathematical CNF
             /             \
   PureKernel               NativeVerified (separate imports)
   CubeCover tree           compact LRAT + proved stack-safe parser rewrite
   sub-CNF membership       native_decide
   kernel RUP checks        LRATv3 soundness + symmetry bridge
       |                         |
  R(3,4) <= 9               R(4,4) <= 18
  standard axioms           standard axioms + Lean.ofReduceBool

Approved external CNF/LRAT pairs ---> pinned CakeML cake_lpr
                                    13 positives + SAT negative control
                                    operational cross-check, NOT axiom removal
```

The small R(3,3) proof follows N1–N6 directly. For R(3,4), the binary CubeCover tree has **11 leaves**, depth 3–4, 236 RUP additions total. Kernel-checked basis membership prevents substituting an unrelated smaller formula. See `blueprint/src/content.tex`.

### Accepted theorem / axiom table

Names below are fully qualified. “Standard” means exactly `propext`, `Classical.choice`, `Quot.sound`.

| Result | Lean theorem and type | Axioms |
|---|---|---|
| R(3,3) ≤ 6 | `RamseyBlueprint.ramsey33_le_6 : RamseyBlueprint.Ramsey33UpperBound 6` | Standard |
| R(3,4) ≤ 9 | `RamseyBlueprint.ramsey34_le_9 : RamseyBlueprint.RamseyUpperBound 3 4 9` | Standard |
| R(4,4) ≤ 18 | `RamseyBlueprint.NativeVerified.ramsey44_le_18 : RamseyBlueprint.RamseyUpperBound 4 4 18` | Standard **plus `Lean.ofReduceBool`** |

`cubeTree_unsat_sound` is axiom-free. No accepted theorem uses `sorryAx`. NativeVerified is not imported by Main, Stage2B or PureKernel. All copied Lean modules and the two project configuration files retain their approved bytes; `SOURCE_PROVENANCE.json` records the exact hashes. The preserved lakefile has historical package version 0.1.0; **release** version is v1.0.0 in this README and CITATION.cff. It was deliberately not silently edited.

## One-command verification

Prerequisites: Linux with Landlock ABI ≥3 for enforced isolation, Python ≥3.10, installed Lean **4.16.0** / Lake, and the pinned `cake_lpr`. Lean's native compilation also needs the toolchain's normal C/compiler/linker environment. No Python package, LaTeX, SAT solver or old workspace/archive is needed to verify.

Once the tools are on PATH:

```bash
python3 scripts/verify_release.py
```

Or specify installed tools explicitly:

```bash
python3 scripts/verify_release.py --lake /path/to/lake --cake-lpr /path/to/cake_lpr
```

The verifier checks `MANIFEST.json`, makes a **new temporary copy**, sanitizes environment variables, and starts with **no `.lake`**. It applies Linux Landlock filesystem restrictions: only the temporary tree, installed toolchain/checker and system runtime are readable; the source checkout and other home/workspace files are inaccessible. Writes are confined to the temporary tree, apart from ordinary device IO. An outside-file denial probe must pass. This is filesystem isolation, **not a claim of network sandboxing or a full VM**.

It then performs:

1. Clean named `lake build` targets: Main, Stage2B, PureKernel, NativeVerified.Ramsey44.
2. Separate existing `#print axioms` probes: exact final axiom sets, no `sorryAx`, no native axiom in either pure result, and local import-closure separation.
3. **13** approved certificate pairs with `cake_lpr`: acceptance requires **exit 0 AND the exact line `s VERIFIED UNSAT`**.
4. The supplied genuinely SAT negative control with an invalid trace must be semantically rejected. Cake can exit 0 even for this rejection; exit status alone is insufficient.
5. Exact Lean DIMACS re-export equality for both main formulas, and token-for-token binding of the native R44 string to its external trace.

Logs and machine-readable results are written to `verification/`; an existing output is never overwritten. Use `--output another-directory` to repeat. A failed temporary build is retained for diagnosis. Successful temporary builds are removed. The toolchain/OS page cache is not purged; “clean” concerns project build artifacts, not a cold operating system.

On systems without Landlock, `--sandbox off` is an **explicitly weaker** mode: the fresh build still runs, but denied access to outside files is not claimed. The published validation used enforced isolation. This reference setup currently targets Linux; do not assume the released CakeML assembly is portable to every CPU/OS.

### Reference tool installation (not run by the verifier)

```bash
bash setup/install-lean.sh
bash setup/install-cake-lpr.sh
export PATH="${RAMSEY_PREFIX:-${XDG_DATA_HOME:-$HOME/.local/share}/ramsey-blueprint}/bin:$PATH"
python3 scripts/verify_release.py
```

The scripts install into a user-controlled prefix, never system directories; review them before use. In managed environments use the platform's approved installation wrapper. Optional `setup/install-cadical.sh` supplies the historical generator version; **verification never invokes CaDiCaL or conducts SAT searches**. Upstream tools are not vendored and retain their own licenses.

## What is NOT claimed / Ne iddia edilmiyor?

- No new Ramsey value, lower bound, open-problem resolution or Stage 3 theorem.
- The R44 theorem is **not** pure-kernel-only. External Cake validation does **not** discharge `Lean.ofReduceBool` logically.
- This is not a kernel proof of all 4,096 R44 cubes, nor a formalized Stage 3 symmetry/LNS result.
- The Lean checker supports the approved positive-hint RUP subset plus deletions; it is not a claim to implement every LRAT/RAT feature.
- Python checks are auxiliary and not a second formal proof assistant. A SAT-solver result alone is not accepted as a mathematical proof.
- `cake_lpr` is built from pinned released compiler output; this release does not rebuild the entire HOL4/CakeML development. Its binary/compiler/platform remain an external operational trust boundary.
- Stage 3 restricted-class and local-window UNSAT reports are not general UNSAT and are not independently certified theorems.
- Timings are single-environment observations, not portable performance guarantees.

## Contents and attribution

- `RamseyBlueprint/`: unchanged approved Lean core, including historical support and diagnostic modules; only the named targets above are the acceptance gate.
- `certificates/`: 13 approved positive CNF/LRAT pairs and **one existing** SAT negative-control pair; no partial solver traces.
- `scripts/`: standalone verifier, approved Lean CNF exporters and portable optional generation/compaction helpers. Untrusted generation is outside the proof TCB.
- `docs/`: concise trust/release summary and frozen open-frontier note.
- `setup/`: pinned reference installers. Internet is needed only for installation, not verification.
- `MANIFEST.json`: all immutable release-member SHA-256 values, excluding its own recursive hash.

Project owner and citation author: **Alihan Arıca (2026)**. Released under the MIT license (`LICENSE`); upstream tools keep their own licenses. No DOI has been assigned.

## Releases

- **v1.0.0**: the unmodified release archive (88 files, archive SHA-256 `800d4b672ff285bb852ed1078b2d6e04c938afd701b588028b131715b99fda55`).
- **v1.0.1**: adds the plain-language introduction and images to this README, the repository URL in `CITATION.cff`, and the GitHub Actions `verify` workflow; `MANIFEST.json` is updated for the two changed files. No Lean module, certificate or script changed.

Files under `docs/images/` and `.github/` are presentation and CI files outside `MANIFEST.json`; the verifier copies only manifest members into its clean build root.

If `elan` cannot reach its toolchain server in a restricted network, the official `lean-4.16.0-linux.tar.zst` from the Lean 4 GitHub release works as well: unpack it and pass `--lake /path/to/lean-4.16.0-linux/bin/lake`.
