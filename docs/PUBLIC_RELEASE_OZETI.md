# Public release summary / Dışa açık yayın özeti

## Verified classical bounds

This release packages already-approved Lean 4.16.0 sources, not new proofs or new Ramsey records.

- `RamseyBlueprint.ramsey33_le_6`: R(3,3) ≤ 6; axioms `propext`, `Classical.choice`, `Quot.sound`.
- `RamseyBlueprint.ramsey34_le_9`: R(3,4) ≤ 9; exactly the same three axioms.
- `RamseyBlueprint.NativeVerified.ramsey44_le_18`: R(4,4) ≤ 18; those three **plus `Lean.ofReduceBool`**.

Pure R34 uses a complete binary CubeCover, 11 leaves at depth3–4, 236 RUP additions total, at most27 per leaf. Literal formula equality and basis-clause membership are proved in the kernel. `cubeTree_unsat_sound` itself is axiom-free. The tree uses10 different edge decisions across its paths; it is not a fixed four-variable16-cube partition.

The native branch has a proved stack-safe parser compiler rewrite. This does not turn `native_decide` into kernel reduction. Independent CakeML `cake_lpr` checks provide a separate operational cross-check, **not a Lean proof discharging the native axiom**.

## Independent external gate

Pinned `cake_lpr` commit: `033aad53d1733bd4b8ca41cf6f1b5fb5d84f8de2`. The released compiler-output checksum manifest is checked by the reference installer. The entire HOL4/CakeML development is not rebuilt. Binary hashes are recorded per build/platform rather than pretending all platforms produce identical binaries.

Two main certificate pairs plus11 leaf-basis pairs are present. A positive needs exit0 **and exact stdout line** `s VERIFIED UNSAT`. The existing SAT negative control must be rejected semantically, even though this checker can exit0 on rejection. An earlier C checker build failed that historical negative qualification; it is not included or used. No new C-source audit is claimed by v1.0.

## Reproducibility and scope

`python3 scripts/verify_release.py` verifies release hashes, copies immutable members to a fresh temporary tree, enforces Linux Landlock access restrictions, and rebuilds Main/Stage2B/PureKernel/NativeVerified.Ramsey44. Pure and native axiom gates are separate. Main CNFs are re-exported with approved Lean programs and compared byte-for-byte; R44 compact native data are bound to the external trace token-for-token.

No previous project ZIP, workspace layout, SAT search, third-party Python package or LaTeX installation is needed. Installed Lean and checker binaries are prerequisites. See README for the explicit weaker non-Landlock mode and reference installers. All accepted Lean sources and lake configuration retain the approved SHA-256 values in `SOURCE_PROVENANCE.json`.

## Türkçe kapanış

İki saf sonuç ile native sonuç farklı güven tabanlarına sahiptir. Üçü de **klasik sonuçların doğrulanmış yeniden elde edilmesidir**. Aşama3A–3C yeni açık sınır üretmedi; iki açık cephe donduruldu. Bu sürümde yeni teorem veya SAT araması yoktur. Yalnız mevcut kabul edilmiş kanıtlar ve13 bağımsız sertifika yeniden doğrulanır.

Historical performance is not a fresh benchmark: the earlier pure R34 target took141,768s/934,21MiB after prerequisites, native R44 took16,213s/355,38MiB. Fresh release timings are recorded by each verifier invocation and must not be substituted for equal-cache cross-method comparisons. RSS is a maximum individual-process high-water value, not a simultaneous process-tree sum.
