# AI assistance and verification scope

## Disclosure

This project was developed with AI assistance through Academia Co-scientist. AI tools assisted with code drafting, proof development, documentation, experiment planning, and computational verification workflows. This disclosure was also prepared with AI assistance.

AI assistance is not a substitute for human mathematical understanding, independent review, or responsibility for publication. No independent review by a human Lean subject expert is claimed here. AI systems are not listed as human authors.

## What the release establishes

The v1.0 package re-verifies already-known classical Ramsey upper bounds. It does **not** claim a new Ramsey number, an improved open bound, or a resolution of a new open problem.

The release distinguishes:

- Pure-kernel Lean results, with their exact standard axiom sets documented in the release README.
- A separately imported native-verified result using `Lean.ofReduceBool` in addition to the documented standard axioms.
- External CakeML `cake_lpr` checks as operational cross-checks, not as a logical elimination of the native axiom inside Lean.

A successful Lean check establishes the formal statement under its declared trust assumptions. It does not by itself establish novelty, the adequacy of the chosen definitions, peer-review acceptance, or suitability for mathlib. Those require separate scrutiny.

## Community participation

This is an independent project, not an accepted mathlib contribution or a Lean-community endorsement. No mathlib pull request or GitHub/Zulip discussion comment is made by this document.

Contributors must follow the current rules of each community. In particular, where LLM-written GitHub or Zulip comments are prohibited, contributors must write comments in their own words. Any proposed mathlib contribution requires genuine human understanding, appropriate expert supervision, and compliance with its standards for generality, integration, maintainability, and AI disclosure.

## Release integrity

This file is supplementary repository documentation, not a member of the immutable v1.0 release ZIP or its original manifest. It does not change the archived code, certificates, or verification evidence. Any subsequent mathematical or code changes require their own provenance and verification; the original release checks must not be presented as validating later changes.
