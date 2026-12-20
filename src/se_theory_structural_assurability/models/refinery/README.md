# Refinery Models

Partial models for exploring the formal theory of Structural Assurability
using [Refinery](https://refinery.tools/).

The models are run and checked by
[se-formal-model-kit-java](https://github.com/structural-explainability/se-formal-model-kit-java).
This folder holds only problems, scenarios, and expected outcomes;
it contains no runner or fetch code.

## Purpose

The question: what can an evaluator legitimately establish
when only some of the underlying structure is observable?

The Lean theory answers it with `claimResolvedBy`:
an observation model resolves a claim over a world space
when every pair of admissible, indistinguishable worlds agrees on the claim,
and a `ResolutionFailureWitness` is a pair that does not.
The deployment-shift example (`SE.StructuralAssurability.DeploymentShift`)
applies this to a labeled sample of deployment cases.

Refinery works on **partial** models with four truth values
(`true`, `false`, `unknown`, `error`) and two procedures:
**propagation** derives what holds in every completion,
and **generation** searches for a consistent completion.
Here unobserved structure (the correctness of an unlabeled case)
is stated as `unknown`, and access limits decide which labels are possible.
A completion of the partial model is then a world that the evaluator's
evidence cannot tell apart from the actual one.

Incomplete information can also be studied in Alloy, by leaving relations
underconstrained. What Refinery adds is the explicit partial model:
what was observed, what was not, and what access was withheld are recorded
as `true`, `false`, and `unknown` values that propagation narrows
and generation completes.

The models take the deployment-shift example and ask two things:

1. **Retrospective** (`obtained_labels`): with the labels already obtained,
   is the claim established, and if not, which observation would separate
   the worlds that remain?
2. **Prospective** (`planned_labeling`): which labeling plans would resolve the
   claim, depending on whether access is granted and which world-space
   assumption is made?

## Getting Started

From the repository root, with **Java 25 or later**
(Refinery 0.3.0's requirement):

```shell
curl -fsSL -o se-formal-model-kit-java.jar https://github.com/structural-explainability/se-formal-model-kit-java/releases/latest/download/se-formal-model-kit-java.jar
java -jar se-formal-model-kit-java.jar check
```

`check` reads the scenarios in [scenarios/](scenarios/)
(and any under `../alloy/scenarios/`; this repository has none),
fetches the Refinery libraries into the user cache on first use,
prints the kit, Java, and Refinery versions and a results table per scenario,
and exits 1 on any failure.
Refinery support requires se-formal-model-kit-java 0.2.0 or later.

## Files

| File | Purpose |
| ---- | ------- |
| [assurance.refinery](assurance.refinery) | Shared module: cases, worlds, the claim, access and feasibility, the labeled surface, indistinguishability, and the world-space restrictions. Declares no nodes. |
| [obtained_labels.problem](obtained_labels.problem) | Retrospective: one partially observed world; c0 labeled correct, c1 labeled (reading per task), c2 inaccessible. |
| [planned_labeling.problem](planned_labeling.problem) | Prospective: two worlds, the claim true in one and false in the other; the plan and access to c2 open. |
| [scenarios/obtained_labels.toml](scenarios/obtained_labels.toml) | 11 tasks with expected outcomes. |
| [scenarios/planned_labeling.toml](scenarios/planned_labeling.toml) | 16 tasks with expected outcomes. |
| [scenarios/assumption_at_observation.toml](scenarios/assumption_at_observation.toml) | 9 tasks on `obtained_labels.problem` with a world-space assumption: an observation incompatible with the declared model, and one the assumption alone decides. |

## Interpretation

| Class or relation | Meaning | Lean |
| ----------------- | ------- | ---- |
| `Case` | A deployment case; the population is fixed and finite. | the three cases of `DeploymentShift.AWorld` |
| `World` | A possible world: which cases the classifier gets right. | `World` carrier, `DeploymentShift.AWorld` |
| `correct(w, c)` | Whether the classifier is correct on c in w. | `AWorld.c0`, `c1`, `c2` |
| `Holds(w)` | The claim: at least two of the three cases are correct. | `Claim`, `DeploymentShift.deployClaim` |
| `Accessible(c)` | The label of c is accessible under the evaluator conditions. | `EvidenceAccessModel.accessible` |
| `Feasible(c)` | The label of c is feasible under the budget. | `ResourceModel.feasible` |
| `Labeled(c)` | The surface labels c, revealing its correctness exactly; must be accessible and feasible. | `DeploymentShift.surfaceC`, `obtainableEvidence` |
| error `distinguished` | Worlds in one model may not differ on a labeled case. | `indistinguishable` |
| `Representative(x, y)` | World-space restriction: x behaves like y. | `WorldSpace`, `DeploymentShift.StrataRepresentative` |
| `WeakRepresentative(x, y, z)` | World-space restriction: x behaves like y or z. | `DeploymentShift.WeakRepresentative` |

The two problems use the same module in two ways.

- In `obtained_labels` there is one world, the actual one, and the evidence
  fixes part of it. Its completions are the worlds indistinguishable from it
  at the **obtained observation**. The claim is established there when every
  completion satisfies it, and is Undetermined there when generation finds a
  completion on each side; such a pair is a `ResolutionFailureWitness`
  restricted to one observation.
- In `planned_labeling` there are two worlds with the claim fixed true in u and
  false in v. A generated model is a plan together with a
  `ResolutionFailureWitness` for it. A plan resolves the claim over all
  admissible worlds (`claimResolvedBy`) exactly when generation with that plan
  fixed is `unsatisfiable`. With three cases there are eight worlds,
  and two World nodes reach every pair.

The claim is encoded twice, kept apart as in the sibling theory repositories:
error predicates (checked in generation) and propagation rules
(two correct labels force the claim; two incorrect labels force its failure;
for three cases these are complete).

Judgments of status are read only after consistency is observed
(`requires` on a successful generation).
A propagated `unknown` is not read as Undetermined:
Undetermined needs a generated witness on each side.

## Findings

Expected outcomes were written into the scenario files before the first run.
On the first run 24 of 25 tasks were observed as predicted.
The one mismatch was a solution count, recorded in
[scenarios/planned_labeling.toml](scenarios/planned_labeling.toml)
and discussed under Computational evidence;
two tasks were then added, predicted before their own run, and observed as predicted.
The later scenario `assumption_at_observation` (7 tasks on its first run) had one mismatch,
recorded in its scenario file and below; two tasks were then added, predicted before their own run,
and observed as predicted.
`check` exits 0 with all 36 tasks passing.

**Theoretical finding.**
The answer to "what can the evaluator establish?" depends on whether it is asked
before or after the evidence is in, and Lean currently states only the "before" form.

- `claimResolvedBy` is uniform: it asks that every observation the surface can
  produce settle the claim. Labeling c0 and c1 does not resolve the claim
  (`DeploymentShift.surfaceC_partial_unresolved`).
- Yet when the labels read c0 correct and c1 correct, every world consistent with
  that observation satisfies the claim, with c2 still unobserved.
  The evaluator can establish the claim in that evaluation,
  although the surface does not resolve it.
  When the labels read c0 correct and c1 incorrect, the claim is Undetermined at
  that observation, and the two remaining worlds differ only on c2.
- So a surface that fails `claimResolvedBy` can still settle the claim on some
  observations. The failure witnesses all sit at other observations.
  The observation-relative notion is now defined and proved in Lean
  (`SE.StructuralAssurability.Layer30_Core.Settlement`): `settledAt` separates
  agreement (`agreeAt`, vacuous at an observation no admissible world produces)
  from realizability (`realizable`), and `claimResolvedBy` is settlement at every
  realizable observation (`claimResolvedBy_iff_forall_realizable_settledAt`).
  The two readings above are `DeploymentShift.settledAt_bothCorrect_and_not_resolved`
  and `DeploymentShift.undeterminedAt_mixed`.
- The separating observation is located by generation, not by propagation:
  every failure witness of the obtainable plan differs on c2, the inaccessible
  case, but propagation leaves c2 `unknown` in both worlds.
  This repeats a theme from the sibling repositories:
  incomplete evidence can decide that resolution fails without locating where.
- World-space assumptions change which observation matters, not only whether the
  claim is resolved. Under `Representative(c2, c0)`, labeling c0 alone resolves
  the claim and labeling c1 alone does not. Lean states the two-label case
  (`DeploymentShift.surfaceC_partial_resolved_representative`); the one-label
  case is not stated, though it follows by hand (the claim reduces to c0 being correct).

**Computational evidence.**

Retrospective (`obtained_labels`):

| Question | Result | Lean |
| -------- | ------ | ---- |
| c0 correct only | claim `unknown`; 4 completions, as counted | |
| c1 reads correct | claim `true` by propagation; c2 still `unknown`; failing it `unsatisfiable` | contrast `surfaceC_partial_unresolved` |
| c1 reads incorrect | claim `unknown`; holding and failing each `success`: Undetermined at this observation; 2 completions | `not_claimResolvedBy_of_indistinguishable_disagreement` |
| then c2 read correct, or incorrect | claim `true`, or `false` | |

Prospective (`planned_labeling`):

| Plan and condition | Failure witness | Lean |
| ------------------ | --------------- | ---- |
| plan and access open | propagation decides nothing; some plan fails | |
| access to c2 denied | `Labeled(c2)` `false` by propagation | `obtainableEvidence` |
| denied; label c0, c1 | `success`: unresolved | `surfaceC_partial_unresolved` |
| same, witnesses agreeing on c2 | `unsatisfiable` both ways: every witness differs on c2 | |
| same, propagation | c2 `unknown` in both worlds: failure not located | |
| access granted; label all three | `unsatisfiable`: resolved | `surfaceC_full_coverage_resolved`, `obtainableEvidence_mono_of_accessExpansion` |
| access granted; label c0, c2 only | `success`: unresolved | |
| denied; c0, c1; `Representative(c2, c0)` | `unsatisfiable`: resolved | `surfaceC_partial_resolved_representative` |
| denied; c0, c1; `WeakRepresentative(c2, c0, c1)` | `success`: unresolved | `surfaceC_partial_unresolved_weak_representative` |
| denied; c0 only; `Representative(c2, c0)` | `unsatisfiable`: resolved | not stated in Lean |
| denied; c1 only; `Representative(c2, c0)` | `success`: unresolved | |

Every Lean example theorem cited above was reproduced.

Assumption at the observation (`assumption_at_observation`, reusing `obtained_labels.problem`):

| Assumption and reading | Result | Lean |
| ---------------------- | ------ | ---- |
| `Representative(c1, c0)`; c1 reads correct | `success`: realizable | |
| `Representative(c1, c0)`; c1 reads incorrect | `unsatisfiable`: no admissible world; the observation is incompatible with the declared model | `DeploymentShift.matched_mixed_unrealizable`, `not_admissible_of_not_realizable_observe` |
| same, propagation | `inconsistent` (**mismatch**: `consistent` predicted) | |
| `Representative(c1, c0)`; c1 not read, propagation | `consistent`; c1 stays `unknown` although every admissible completion has c1 correct | |
| `Representative(c2, c0)`; c1 reads incorrect | holding `success`, failing `unsatisfiable`: decided true under the assumption | `DeploymentShift.strata_mixed_decided_true_actual_may_fail` |
| same, propagation | `consistent`; claim and c2 stay `unknown` | |

The mismatch: propagation was predicted not to detect the empty fiber, on the reading that
error predicates are checked only in generation. Refinery reported `inconsistent`,
because every literal of the error predicate `notRepresentativeConverse` was already true
(the assumption and both readings). Two tasks added after that run, predicted before their own run,
show the other half: an error predicate whose body is not yet decided neither reports an
inconsistency nor refines an unknown value. Recorded, not corrected away.

These are observations of Refinery 0.3.0 on this encoding and these scenarios.
In them, propagation reported the incompatibility when the observed values alone made an
error predicate's body true, and generation was what decided the cases that depend on
unobserved structure. They are not a claim about propagation completeness in general,
nor a claim that generation is always necessary when unobserved values are involved:
a different encoding, with propagation rules for the assumption, could decide more.

"No admissible world" means the observation is incompatible with the declared model as a whole:
the assumption, the problem's fixed facts, and the observation conditions the module encodes
(a labeled case reveals its correctness exactly). Within this model the assumption is the only
added restriction; attributing the incompatibility to it in an actual evaluation requires
justifying the remaining conditions.

Without the assumption, the reading (correct, incorrect) is Undetermined (`obtained_labels`);
under `Representative(c2, c0)` it is decided true. The generator produces only admissible
worlds, so it cannot exhibit the world that violates the assumption, produces the same reading,
and fails the claim. Lean exhibits it (`wSampleMixedFail`): the conclusion rests on the assumption,
and this observation cannot reveal its failure.

The mismatch: for the denied plan labeling c0 and c1, two failure witnesses were
predicted by counting and one was reported. The two witnesses differ only by
exchanging c0 and c1, which play symmetric roles in that plan, and the generator
returns models with anonymous nodes, so it counts them once.
The added tasks `denied-witness-c0-correct` and `denied-witness-c0-incorrect`
each find one of the two. The prediction counted named worlds;
the generator counts up to renaming. Recorded, not corrected away.

Bounded evidence on a three-case population, not proof.

**Consequence.**
The Refinery models agree with every resolution result of the deployment-shift
example. They first showed that a claim can be settled at an observation by a
surface that does not resolve it; Lean now states this
(`DeploymentShift.settledAt_bothCorrect_and_not_resolved`, Open Questions, item 1).
That a world-space assumption can change which single observation resolves the claim
remains an argument, not a Lean theorem.

## Retrospective and Prospective Readings

Retrospectively, the evidence is in and the question is pointwise:
which worlds remain at this observation, do they agree on the claim,
and if not, where do they differ? Here the answer can be better than the
surface's guarantee (c1 reads correct) or exactly as weak (c1 reads incorrect),
and in the second case the remaining worlds differ only on the inaccessible case.

Prospectively, the evidence is not yet in, so the question is uniform:
does every observation the plan could produce settle the claim?
That is `claimResolvedBy`, and a failure witness answers it negatively.
The same module and the same definitions decide both;
what differs is whether the observation is fixed (one world, partly known)
or quantified over (two worlds, the plan fixed).

Both readings point to the same further observation, the label of c2,
and to the same two ways forward: obtain access to it (the access expansion that
turns `granted-full-plan` unsatisfiable), or adopt a world-space assumption that
makes it unnecessary (`Representative`), whose warrant the theory does not supply.

## Limitations

- Every result is for a closed population of three cases.
  `unsatisfiable` is the generator's report within the problem's scopes, not a proof.
  Lean remains authoritative.
- The offline-metric and drift fields of `DeploymentShift.AWorld` are omitted:
  surface C does not observe them and the claim does not depend on them.
  Surfaces A and B are not modeled.
- Access and feasibility are per case, as in Lean's `EvidenceAccessModel` and
  `ResourceModel`. A cumulative budget ("any two labels") is not represented,
  in these models or in Lean's `ResourceModel`.
- Generation searches for failing plans. A resolving plan is shown only plan by plan,
  as an `unsatisfiable` task; finding all resolving plans in one search
  would need a quantifier alternation that a single generation does not express.
- Solution counts are up to Refinery's state equivalence, which here identifies
  models that differ by renaming symmetric cases (see the recorded mismatch).
- The module was written from the Lean definitions and the deployment-shift example.
  A misreading shared with them would not appear as a disagreement.
- The labeled-case surface reveals correctness exactly; label noise and sampling
  error are not modeled, as in the Lean example.
- Materiality, sufficiency standards, capability profiles, and trust and
  integrity conditions are not modeled.
- Refinery's `requires` guard checks one earlier task; it does not check that a whole
  scenario's premises are jointly consistent.

## Open Questions

For review; nothing here changes a Lean definition.

1. **Observation-relative resolution: defined and proved.**
   `SE.StructuralAssurability.Layer30_Core.Settlement` defines `agreeAt`, `realizable`,
   `settledAt`, `decidedTrueAt`, `decidedFalseAt`, and `undeterminedAt`, and proves that
   `claimResolvedBy` is agreement at every observation, settlement at every realizable
   observation, and settlement at whatever observation an admissible world produces.
   Agreement is vacuous at an unrealizable observation, and resolution is vacuous over a
   world space with no admissible world. Refinery's single-world partial model corresponds to
   one observation's fiber; that correspondence is bounded evidence, not a theorem.
2. **Locating a failure.** Every failure witness of the denied plan differs on c2.
   Is "the observations on which every failure witness differs" a notion the theory
   needs, for example to say which access an evaluator should request?
   It is decided here by generation only, case by case.
3. **Cumulative budgets.** `ResourceModel.feasible` is per evidence item, so a budget
   of "two labels, any two" is not a `ResourceModel`, and `obtainableEvidence` is not
   the set of plans affordable together. Is that intended, with cumulative budgets left
   to a later layer, or should feasibility apply to evidence sets?
4. **Warrant of world-space assumptions.** `Representative(c2, c0)` both resolves the
   claim and makes c1's label unnecessary. The theory takes the world space as given;
   whether such an assumption is warranted is outside it, here as in the Lean example.
   Should a prospective evaluation record which assumptions its resolution depends on,
   in the way the deployment-shift assumption register does informally?
