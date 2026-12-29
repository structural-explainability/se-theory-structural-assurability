# Changelog

<!-- markdownlint-disable MD024 -->

All notable changes to this project will be documented in this file.

The format is based on **[Keep a Changelog](https://keepachangelog.com/en/1.1.0/)**
and this project adheres to **[Semantic Versioning](https://semver.org/spec/v2.0.0.html)**.

---

## [Unreleased]

### Fixed

- The Python package file is named `__init__.py`. It was `__init__,py`.

---

## [0.6.0] - 2026-12-29

### Added

- Leanguish pages on the documentation site, one for each Lean file,
  updated after every push.
- Introduction and recommended starting points for the Leanguish pages,
  in `reference/leanguish.toml`.

### Changed

- Updated `mathlib-mini` to v0.3.0. Its set-builder notation is now scoped, so
  a file that writes `{ x | p x }` needs `open scoped MathlibMini`. Files in
  this theory that use it now say so.
- Updated Lean to v4.37.1 in the library and `lint/`, with Batteries v4.37.0
  in `lint/`. Batteries has no v4.37.1 tag.
- The lint driver imports `Batteries.Linter` in place of the deprecated
  `Batteries.Tactic.Lint`, and no longer has a `module` header, which hid
  theorem proofs from the linters. The list of linters is unchanged. One of
  them, `unusedHavesSuffices`, finds nothing at present, because Batteries has
  turned its test off.
- Updated the shared project files with `pup-up`.

---

## [0.5.0] - 2026-12-22

### Added

- **Settlement at an observation** (`SE.StructuralAssurability.Layer30_Core.Settlement`):
  `agreeAt`, `realizable`, `settledAt`, `decidedTrueAt`, `decidedFalseAt`, and
  `undeterminedAt`, separating agreement (vacuous at an observation no admissible
  world produces) from realizability. `claimResolvedBy` is shown to be agreement at
  every observation, settlement at every realizable observation, and settlement at
  whatever observation an admissible world produces; it holds vacuously, with nothing
  settled, when no world is admissible. Agreement fails exactly where a
  resolution-failure witness sits; at a realizable observation exactly one of decided
  true, decided false, or undetermined applies. Under `ResolutionTransfer`, abstract
  agreement and settlement at the image of a concrete observation transfer, and
  concrete realizability gives abstract realizability; explicit counterexamples show
  neither converse holds. Existing definitions are unchanged. Tests in
  `SETest.StructuralAssurability.Layer30_Core.Settlement`, including a derivation of
  `claimResolvedBy_transfer` from the new results.
- **Deployment settlement example** (`SE.StructuralAssurability.Layer90_Examples.DeploymentSettlement`):
  the partial labeling surface settles the claim at (correct, correct) without
  resolving it, leaves it undetermined at (correct, incorrect), and agrees vacuously
  at a reading it never produces. Under one world-space assumption the reading
  (correct, incorrect) is unrealizable, so the observation is incompatible with the
  declared model (world space and surface together; attribution to the one assumption
  needs the surface's observation conditions); under another it decides the claim
  true while a world violating the assumption produces the same reading and fails
  the claim. Beside each positive resolution result of the deployment-shift example,
  `surfaceC_full_coverage_nonvacuous` and `surfaceC_partial_representative_nonvacuous`
  state that an admissible world exists and the claim is settled at every realizable
  observation.
- **Precinct settlement example** (`SE.StructuralAssurability.Layer90_Examples.PrecinctSettlement`):
  `surfaceB_resolved_honest_known_nonvacuous` and `surfaceC_resolved_trusted_check_nonvacuous`
  state that each assumed world space has an admissible world, every observation of the
  surface is realizable, and the claim is settled at each. `PrecinctVintage.lean` is unchanged.
- **Refinery scenario `assumption_at_observation`**: 9 tasks on
  `obtained_labels.problem`. One of the first 7 did not match its recorded prediction
  (propagation reported `inconsistent` where `consistent` was predicted, because a
  fully decided error predicate is reported during propagation); the mismatch is
  recorded in the scenario, and two tasks added afterwards, predicted before their own
  run, were observed as predicted. These are observations of Refinery 0.3.0 on this
  encoding and these scenarios, not a general claim about propagation.
- **Refinery models** (`src/se_theory_structural_assurability/models/refinery/`):
  the deployment-shift example as partial models, with unobserved case
  correctness unknown and access to one case withheld; a retrospective reading
  (labels already obtained) paired with a prospective one (a labeling being
  planned). Checked by se-formal-model-kit-java 0.2.0 or later; needs Java 25
  or later.
  - **Theoretical finding:** a surface that does not resolve the claim
    (`claimResolvedBy` fails) can still settle it at some observations; the
    retrospective question needs an observation-relative notion the Lean
    theory does not define. A world-space assumption can also change which
    single observation resolves the claim (an argument, not a new Lean theorem).
  - **Computational evidence:** 27 tasks pass, with expected outcomes written
    before the first run; 24 of the first 25 matched, and one solution count
    (2 predicted, 1 observed, because the generator counts symmetric witnesses
    once) is recorded in the scenario. Every cited deployment-shift resolution
    theorem is reproduced. Bounded evidence on three cases.
  - **Consequence:** open questions for review on observation-relative
    resolution, locating a failure, cumulative budgets, and the warrant of
    world-space assumptions; no Lean definition changed.
- `ci-formal-models.yml`: checks the formal model scenarios (here, Refinery)
  on push and pull request, with se-formal-model-kit-java's latest release.
  Copied unchanged from the other SE theory repositories.

### Changed

- Standing rules moved from `DOUBTS.md` (Register 3, entries marked
  STANDING RULES) to a new Standing Rules section of `DECISIONS.md`,
  following the SE Research Doubts Standard: doubts record open questions,
  decisions record standing rules. Entries are renumbered `SR-001` onward;
  their text is unchanged, with Concern, Current Knowledge, and Standing Rules
  headed Context, Basis, and Rules. `DOUBTS.md` Register 3 now points to
  `DECISIONS.md`.
- Updated with `uvx pup-up@latest`

---

## [0.4.1] - 2026-10-30

### Updated

- Updated the Lean toolchain (see `lean-toolchain`).
- `rel.ps1`: added `lake clean`, a `leanchecker` kernel re-check, an axiom
  audit (`propext`, `Classical.choice`, `Quot.sound` only),
  `CITATION.cff` validation, and Markdown lint.
- `ci-lean.yml`: added the same checks plus SE manifest validation, and
  cancellation of superseded runs on the same branch.
- moved out lint/
- replaced Mathlib with MathlibMini
- minor documentation updates
- partial uvx pup-up of supporting files
- clarifications
- Updated license notice.
- Added headers to Lean files.
- Removed type check from linter due to false positives

---

## [0.3.1] - 2026-09-29

### Added

Finite-model adversarial experiments in Python, under
`src/se_theory_structural_assurability/`:

- `framework.py` - `Channel`, `resolved`, `witnesses`: primitives mirroring
  the Lean theory's `claimResolvedBy` and `ResolutionFailureWitness` for
  small, explicitly constructed worlds.
- `scenarios.py` - self-contained finite scenarios testing candidate
  structural distinctions before formalization.
- `run_experiment.py` - runs the current scenarios and prints resolution
  results and witnesses.
- `test_experiment.py` - automated tests asserting the specific results
  the experiments have established so far.

These are exploratory tools, not part of the Lean theory;
see the README's Authority section and the new
"Adversarial Experiments (Python)" section.

### Changed

None. No Lean file, public theorem, or reference artifact is touched by
this release.

---

## [0.3.0] - 2026-09-29

### Changed

- Updated `rel.ps1` to remove an unused reference-snapshot function
  and check staged changes for whitespace errors.
- Added dimension-locked, profile-grounded separating constructions
  for observability, evidence coverage, traceability, and
  reconstructability.

  These constructions prevent cross-dimension attribution through
  their respective difference relations.

  The original generic `SeparatingConstruction` remains unchanged
  and continues to permit arbitrary caller-supplied difference relations.
  Its unrestricted use does not establish that a difference genuinely
  belongs to the declared structural dimension.

### Added

- Registered ten dimension-specific theorems in the theory-reference
  registry, bringing the declared public surface to 90 symbols:
  15 predicates, 40 theorems, and 35 types.
- Regenerated the theorem registry and reference catalog.

The four dimension-specific separating constructions follow the same
pattern:
a dimension-locked, profile-grounded `<dim>Difference` relation,
an isolation theorem proving it can only ever witness its own dimension,
a smart constructor producing a `SeparatingConstruction`, and
a theorem composing that with the existing (unmodified) `separatingConstruction_establishes_relevance`.

- `SE/StructuralAssurability/Layer60_Theorems/ObservabilitySeparatingConstruction.lean`
  - `observabilityDifference`, `observabilityDifference_only_observability`
  - `SeparatingConstruction.ofObservability`
  - `observability_assuranceRelevant_of_profile_difference`
- `SE/StructuralAssurability/Layer60_Theorems/CoverageSeparatingConstruction.lean`
  - `coverageDifference`, `coverageDifference_only_evidenceCoverage`
  - `coverageControlledDifference` - a stronger, controlled variant requiring
    the two systems to differ in coverage of exactly one named element and
    agree on every other, `coverageControlledDifference_only_evidenceCoverage`
  - `coverageControlledDifference_imp_coverageDifference` - the controlled
    form implies the general one; the converse is not claimed
  - `SeparatingConstruction.ofCoverage`
  - `evidenceCoverage_assuranceRelevant_of_profile_difference`
- `SE/StructuralAssurability/Layer60_Theorems/TraceabilitySeparatingConstruction.lean`
  - `traceabilityDifference` (fixed at one evidence item), `traceabilityDifference_only_traceability`
  - `SeparatingConstruction.ofTraceability`
  - `traceability_assuranceRelevant_of_profile_difference`
  - Modeling limitation documented in-file: a traceability-profile
    difference does not establish that the attributed origin, actor, event,
    or relationship is authentic; integrity is a separate, unaddressed
    precondition.
- `SE/StructuralAssurability/Layer60_Theorems/ReconstructabilitySeparatingConstruction.lean`
  - `reconstructabilityDifference`, `reconstructabilityDifference_only_reconstructability`
  - `SeparatingConstruction.ofReconstructability`
  - `reconstructability_assuranceRelevant_of_profile_difference`
  - Modeling limitation documented in-file: a reconstructability-profile
    difference does not establish that the underlying historical records
    are authentic, complete, unaltered, or sufficient.

None of the four establishes a difference in `AssurabilityModel.profile`
(evidentiary capability) or in claim resolution; `notEquivalent` remains an
independent, caller-supplied obligation in every smart constructor.

Regression tests verifying the new dimension-specific constructions,
demonstrating the remaining unrestricted behavior of the generic
`SeparatingConstruction` interface alongside each new construction's
rejection of cross-dimension misuse:

- `ObservabilitySeparatingConstructionRegression.lean`
- `FourDimensionSeparatingConstructionRegression.lean`
  (all four together, including cross-checks between them)

### Excluded from this release

Independence, integrity, and controllability are not addressed.
Independence and integrity require connecting observation mechanisms
to admissibility and trust assumptions,
which `AssurabilityModel`/`ComparativeContext` has no current way to express. Controllability requires modeling evaluator interventions and resource constraints
as a family of observation models, not a single one.

---

## [0.2.0] - 2026-09-28

### Added

- Added `ApproximationTransfer.lean` with two-sided transfer of claim-resolution results between abstract and concrete observation models.
- Formalized failure transfer, positive resolution transfer, and witness-level realization under explicit admissibility, claim-preservation, and observation assumptions.
- Added counterexamples demonstrating why observation-preservation assumptions matter.
- Added `PrecinctVintage.lean`, a finite-world example comparing bare snapshots, self-reported vintage labels, and independent reference checks.
- Added `DeploymentShift.lean`, a finite-world example comparing offline metrics, drift monitoring, and labeled production observations.
- Demonstrated witness-level transfer to richer concrete models in both examples.
- Added documentation for approximation transfer, precinct-vintage resolution,
  deployment-shift resolution, and the assumptions and limitations of each.

Completed reference registration for the public equivalence-relation laws for
evidence-capability equivalence and Structural Assurability equivalence:

- evidenceCapabilityEquivalent_refl
- evidenceCapabilityEquivalent_symm
- evidenceCapabilityEquivalent_trans
- assurabilityEquivalent_refl
- assurabilityEquivalent_symm
- assurabilityEquivalent_trans

### Changed

- Expanded Layer 30 and Layer 90 documentation to describe approximation transfer, claim-relative resolution, and the new examples.
- Documented outstanding assumptions concerning observation faithfulness, witness realizability, reference authority, verification correctness, and sample representativeness.
- Clarified that the finite-world results do not establish properties of actual operational systems.
- Replaced Lean `show` tactics with `change` where required by the style linter.
- Added missing documentation strings required by `docBlame`.

### Fixed

- Aligned repo title with the `Formal Theory: Structural Assurability`
  naming convention.
- Corrected repository-organization documentation to match the committed tree.
- Corrected the release procedure for updating prek hooks and GitHub Actions.
- Removed local Lean API documentation generation from the recurring release
  procedure; Lean API documentation is built by GitHub Actions from the committed `docbuild` configuration.
- Removed references to repository surfaces that are not present.

### Removed

Removed unused empty Lean source placeholders:

- SE/StructuralAssurability/Layer30_Core/StructuralAssurability.lean
- SE/StructuralAssurability/Layer40_Order/EvidenceOrder.lean
- SE/StructuralAssurability/Layer50_Properties/Coverage.lean
- SE/StructuralAssurability/Layer60_Theorems/Composition.lean
- SE/StructuralAssurability/Layer60_Theorems/Equivalence.lean
- SE/StructuralAssurability/Layer60_Theorems/Impossibility.lean
- SE/StructuralAssurability/Layer60_Theorems/Monotonicity.lean
- SE/StructuralAssurability/Layer90_Examples/BlackBox.lean
- SE/StructuralAssurability/Layer90_Examples/InstrumentedAgent.lean
- SE/StructuralAssurability/Layer90_Examples/Minimal.lean
- SE/StructuralAssurability/Layer90_Examples/PrivilegedEvaluator.lean

---

## [0.1.0] - 2026-09-27

### Added

- Initial Structural Assurability Lean 4 formalization.
- Layered formal theory architecture with intentionally open extension points:
  - Layer 10: Foundation
  - Layer 20: Semantics
  - Layer 30: Core
  - Layer 40: Order
  - Layer 50: Candidate Structural Properties
  - Layer 60: Theorems
  - Layers 70-80: reserved for future theory
  - Layer 90: Representative Examples
- Foundational formal objects for:
  - admissible world spaces
  - assurance claims
  - evidence sets
  - evaluator conditions
  - comparative assurance contexts
  - system-specific assurance contexts
- Semantic models separating:
  - observation
  - evidence accessibility
  - resource feasibility
  - practically obtainable evidence
  - claim-material evidence
  - evidentiary sufficiency
  - observational indistinguishability
  - claim disagreement
- Core claim-relative Structural Assurability model based on:
  - evidentiary capability maps
  - claim-material capability sets
  - Structural Assurability profiles
  - explicit assurance models holding access, resource, materiality, and
    capability semantics fixed
- Formal claim-resolution criterion over admissible possible worlds.
- Resolution-failure witnesses establishing that a claim cannot be resolved
  when admissible worlds:
  - disagree on claim truth
  - remain observationally indistinguishable
- Evidence-capability preorder with proofs of:
  - reflexivity
  - transitivity
- Comparative Structural Assurability relations for:
  - equivalence
  - non-strict dominance
  - strict dominance
  - incomparability
- Proof that Structural Assurability equivalence is characterized by mutual
  comparative dominance.
- Proof that strict comparative dominance excludes Structural Assurability
  equivalence.
- Proof that incomparable systems cannot be Structural Assurability-equivalent.
- Formal representations of the current seven candidate structural properties:
  - observability
  - controllability
  - traceability
  - reconstructability
  - independence
  - evidence integrity
  - evidence coverage
- Extensional structural-property profiles that avoid imposing unsupported
  numerical scales.
- Separate controllability models for:
  - establishable evaluation conditions
  - performable interventions
- Explicit independence modes for:
  - independent generation
  - independent preservation
  - independent corroboration
- Explicit evidence-integrity threat classes for:
  - alteration
  - fabrication
  - suppression
  - substitution
  - corruption
- Separating-construction formalization for demonstrating that a candidate
  structural dimension contributes to Structural Assurability in at least
  one assurance context.
- Formal access-expansion relation and proof that expanded access cannot
  reduce obtainable evidence when resources are held fixed.
- Formal resource-expansion relation and proof that expanded resources cannot
  reduce obtainable evidence when access conditions are held fixed.
- Claim-material evidence monotonicity under evidence-set inclusion.
- Explicit capability-monotonicity condition rather than assuming that
  additional evidence always produces additional evidentiary capability.
- Conservative-extension witnesses establishing strict comparative Structural
  Assurability when an architecture:
  - preserves all existing claim-material evidentiary capabilities
  - adds at least one additional capability
- Representative architecture examples covering:
  - opaque service architectures
  - instrumented agent architectures
  - assurability-oriented architectures
  - internal-visibility architectures
  - independent-evidence architectures
- Formal representative cases demonstrating:
  - strict comparative dominance for an unauthorized consequential-action
    assurance context
  - Structural Assurability equivalence for an externally resolvable
    output-property claim
  - Structural Assurability incomparability between internal visibility and
    independently generated evidence
  - failure of claim resolution when an opaque observation surface collapses
    claim-disagreeing possible worlds
- Public Lean module surface through `SE.lean` and layered
  `SE.StructuralAssurability` aggregators.
- Parallel `SETest` module hierarchy with smoke tests across all implemented
  layers.
- Intentional distinction between:
  - API definitions whose implementations remain encapsulated
  - transparent mathematical definitions whose bodies are part of the public
    theory
- Lean documentation and module comments recording the logical scope and
  limits of each theory layer.
- Initial repository metadata, release infrastructure, documentation
  configuration, and reference-validation support.

---

## Notes on versioning and releases

- We use **SemVer**:
  - **MAJOR** - breaking changes
  - **MINOR** - backward-compatible additions
  - **PATCH** - fixes, documentation, tooling
- Versions are driven by git tags.
- Tag `vX.Y.Z` to release.
- During `0.x` development, breaking formal-surface changes
  may occur in a **MINOR** release.

## Release Procedure (Required)

Follow these steps exactly when creating a new release.

### One-Time Zenodo Authorization

1. Sign in to Zenodo.
2. Open your profile menu in the upper-right.
3. Select My account / Settings / GitHub.
4. In GitHub Repositories / Click **Sync now**.
5. Find structural-explainability/ this repo.
6. Turn on the repository toggle/slider.
7. Refresh the page and confirm it appears as enabled.
8. Zenodo will ingest future GitHub Releases from this repo.

### Task 1. Update release metadata (manual edits)

1.1. CHANGELOG.md: add section, move unreleased entries, update links
1.2. CITATION.cff: update version and date-released
1.3. lakefile.toml: update version
1.4. pyproject.toml: update version (near top of the file)

### Task 2. Set Up and Validate

Recommended on Windows. Keep tools updated and check Markdown (requires extra tooling).

```shell
git update-git-for-windows
uv self update
uvx pup-clean@latest
uvx pup-clean@latest --delete
npx markdownlint-cli2 --fix
```

Required. Update GitHub Actions and
pin all action references to specific vx.y.z SHAs.
Then audit the resulting GitHub configuration
for security findings.
Informational/ignored and some suppressed are fine.

```shell
uvx gha-tools@latest autoupdate --pin=all -s specific --write .github/workflows
uvx zizmor@latest .github/
```

Always last. Get situated for release.
If Mac/linux, use `bash sit.sh`.

```shell
./rel.ps1
./sit.ps1
uvx cffconvert --validate
uvx --with packaging validate-pyproject pyproject.toml
uvx se-manifest-schema validate-manifest --strict
```

Review all generated and modified files before committing.

### Task 3. Commit and Push

```shell
git add -A
git commit -m "Prep X.Y.Z"
git push -u origin main
```

Verify that all required GitHub Actions complete successfully,
including the combined Zensical and Lean API documentation deployment.

### Task 4. Tag and Push the Release

After the required GitHub Actions succeed:

```shell
git tag vX.Y.Z -m "X.Y.Z"
git push origin vX.Y.Z
```

## Only As Needed (delete a tag)

```shell
git tag -d vX.Y.Z
git push origin :refs/tags/vX.Y.Z
```

## Links

[Unreleased]: https://github.com/structural-explainability/se-theory-structural-assurability/compare/v0.6.0...HEAD
[0.6.0]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.6.0
[0.5.0]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.5.0
[0.4.1]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.4.1
[0.3.1]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.3.1
[0.3.0]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.3.0
[0.2.0]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.2.0
[0.1.0]: https://github.com/structural-explainability/se-theory-structural-assurability/releases/tag/v0.1.0

<!-- markdownlint-enable MD024 -->
