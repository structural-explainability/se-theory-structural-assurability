/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.StructuralAssurability.Layer30_Core.Settlement
public import SE.StructuralAssurability.Layer90_Examples.DeploymentShift
import all SE.StructuralAssurability.Layer90_Examples.DeploymentShift

namespace SE.StructuralAssurability.DeploymentShift

/-!
# Deployment shift: settlement at the observation obtained

The partial labeling surface `surfaceC true true false` labels deployment
cases 0 and 1 and leaves case 2 unlabeled. It does not resolve the claim
(`surfaceC_partial_unresolved`). This file shows, on the same finite model,
what can still be concluded at a particular observation:

* labels reading (correct, correct): the claim is decided true there, so it is
  settled at an observation of a surface that does not resolve it (R1.4);
* labels reading (correct, incorrect): the claim is undetermined there,
  with a witness on each side;
* an observation the surface never produces (a label on case 2): agreement
  holds vacuously and nothing is settled;
* under the assumption that case 1 behaves like case 0, the reading
  (correct, incorrect) has no admissible world: the observation is
  incompatible with the declared model, that is, the world space together
  with the surface;
* under the assumption that case 2 behaves like case 0, the same reading
  decides the claim true, while a world violating the assumption produces
  that reading and fails the claim: the observation cannot reveal the
  violation.

The last two results separate an observation incompatible with the declared
model from an assumption whose violation the observation cannot reveal.
Neither establishes whether an assumption is warranted.

Incompatibility is with the joint model. In section 3 the world space states
only the one assumption, so within the model the incompatibility falls on it;
attributing it to that assumption in an actual evaluation also requires the
observation conditions the surface encodes (labels reveal correctness exactly;
cases 0 and 1 are the ones labeled).

Violations are studied against the ambient space `allWorlds`: a world that
violates an assumption does not belong to the restricted space by definition.

Section 5 states, beside each positive resolution result of the
deployment-shift example, that some admissible world exists and that the claim
is settled at every realizable observation, so neither result is vacuous.
-/

/-- The partial labeling surface: cases 0 and 1 labeled, case 2 not. -/
public abbrev partialSurface :
    ObservationModel AWorld (Option Bool × Option Bool × Option Bool) :=
  surfaceC true true false

/-- Labels read case 0 correct and case 1 correct. -/
public def oBothCorrect : Option Bool × Option Bool × Option Bool :=
  (some true, some true, none)

/-- Labels read case 0 correct and case 1 incorrect. -/
public def oMixed : Option Bool × Option Bool × Option Bool :=
  (some true, some false, none)

/-- A reading with a label on case 2, which the partial surface never produces. -/
public def oThirdLabel : Option Bool × Option Bool × Option Bool :=
  (some true, some true, some true)

/-- Labeled case 1 behaves, as to correctness, like labeled case 0. -/
public abbrev MatchedLabeled (w : AWorld) : Prop := w.c1 = w.c0

/-- Worlds in which labeled case 1 behaves like labeled case 0. -/
public abbrev matchedSpace : WorldSpace AWorld where
  admissible := fun w => MatchedLabeled w

/-- What the partial surface reveals. -/
private theorem partialSurface_observe_eq_iff {w : AWorld} {a b : Bool}
    {z : Option Bool} :
    partialSurface.observe w = (some a, some b, z) ↔
      w.c0 = a ∧ w.c1 = b ∧ z = none := by
  change (some w.c0, some w.c1, (none : Option Bool)) = (some a, some b, z) ↔ _
  simp only [Prod.mk.injEq, Option.some.injEq]
  exact ⟨fun ⟨h0, h1, h2⟩ => ⟨h0, h1, h2.symm⟩, fun ⟨h0, h1, h2⟩ => ⟨h0, h1, h2.symm⟩⟩

/-! ## 1. Settled at an observation, not resolved -/

/-- Labels reading (correct, correct) decide the claim true. -/
public theorem decidedTrueAt_bothCorrect :
    decidedTrueAt allWorlds partialSurface deployClaim oBothCorrect := by
  refine ⟨⟨wGood, trivial, rfl⟩, fun w _ h => ?_⟩
  obtain ⟨h0, h1, _⟩ := partialSurface_observe_eq_iff.1 h
  change 2 ≤ numCorrect w
  unfold numCorrect
  rw [h0, h1]
  cases w.c2 <;> decide

/--
R1.4 witness: the claim is settled at (correct, correct), yet the surface
does not resolve it.
-/
public theorem settledAt_bothCorrect_and_not_resolved :
    settledAt allWorlds partialSurface deployClaim oBothCorrect ∧
    ¬ claimResolvedBy allWorlds partialSurface deployClaim :=
  ⟨decidedTrueAt_bothCorrect.settledAt,
    surfaceC_partial_unresolved⟩

/-- Labels reading (correct, incorrect) leave the claim undetermined. -/
public theorem undeterminedAt_mixed :
    undeterminedAt allWorlds partialSurface deployClaim oMixed :=
  ⟨⟨wSampleMixedPass, trivial, rfl, by
      change 2 ≤ numCorrect wSampleMixedPass
      decide⟩,
    ⟨wSampleMixedFail, trivial, rfl, by
      change ¬ 2 ≤ numCorrect wSampleMixedFail
      decide⟩⟩

/-! ## 2. Vacuous agreement -/

/--
A label on case 2 is never produced by the partial surface: agreement there
holds vacuously and the claim is not settled.
-/
public theorem agreeAt_thirdLabel_vacuous :
    agreeAt allWorlds partialSurface deployClaim oThirdLabel ∧
    ¬ realizable allWorlds partialSurface oThirdLabel ∧
    ¬ settledAt allWorlds partialSurface deployClaim oThirdLabel := by
  have hnr : ¬ realizable allWorlds partialSurface oThirdLabel := by
    rintro ⟨w, _, h⟩
    obtain ⟨_, _, h2⟩ := partialSurface_observe_eq_iff.1 h
    nomatch h2
  exact ⟨agreeAt_of_not_realizable hnr, hnr, not_settledAt_of_not_realizable hnr⟩

/-! ## 3. An observation incompatible with the declared model -/

/--
Under `MatchedLabeled`, no admissible world reads (correct, incorrect).
Agreement there is vacuous, and the world `wSampleMixedPass`, which produces
that reading, is not admissible. The reading is incompatible with
`matchedSpace` together with `partialSurface`; it identifies `MatchedLabeled`
as responsible only given the surface's observation conditions.
-/
public theorem matched_mixed_unrealizable :
    ¬ realizable matchedSpace partialSurface oMixed ∧
    agreeAt matchedSpace partialSurface deployClaim oMixed ∧
    partialSurface.observe wSampleMixedPass = oMixed ∧
    ¬ matchedSpace.admissible wSampleMixedPass := by
  have hnr : ¬ realizable matchedSpace partialSurface oMixed := by
    rintro ⟨w, hw, h⟩
    obtain ⟨h0, h1, _⟩ := partialSurface_observe_eq_iff.1 h
    have hw' : w.c1 = w.c0 := hw
    rw [h0, h1] at hw'
    exact Bool.noConfusion hw'
  refine ⟨hnr, agreeAt_of_not_realizable hnr, rfl, ?_⟩
  exact not_admissible_of_not_realizable_observe
    (show ¬ realizable matchedSpace partialSurface (partialSurface.observe wSampleMixedPass)
      from hnr)

/-! ## 4. An assumption whose violation the observation cannot reveal -/

/--
Under `StrataRepresentative`, labels reading (correct, incorrect) decide the
claim true. The world `wSampleMixedFail` produces the same reading, fails the
claim, and violates the assumption: the conclusion rests on the assumption,
and this observation cannot reveal its failure.
-/
public theorem strata_mixed_decided_true_actual_may_fail :
    decidedTrueAt strataRepresentativeSpace partialSurface deployClaim oMixed ∧
    partialSurface.observe wSampleMixedFail = oMixed ∧
    ¬ deployClaim wSampleMixedFail ∧
    ¬ strataRepresentativeSpace.admissible wSampleMixedFail := by
  refine ⟨⟨⟨wSampleMixedPass, rfl, rfl⟩, fun w hw h => ?_⟩, rfl, ?_, ?_⟩
  · obtain ⟨h0, h1, _⟩ := partialSurface_observe_eq_iff.1 h
    have hw' : w.c2 = w.c0 := hw
    change 2 ≤ numCorrect w
    unfold numCorrect
    rw [hw', h0, h1]
    decide
  · change ¬ 2 ≤ numCorrect wSampleMixedFail
    decide
  · intro h
    have h' : wSampleMixedFail.c2 = wSampleMixedFail.c0 := h
    exact Bool.noConfusion h'

/-! ## 5. Realizability beside the positive resolution results -/

/--
Full labeling resolves the claim non-vacuously: some world is admissible, and
the claim is settled at every realizable observation.
-/
public theorem surfaceC_full_coverage_nonvacuous :
    (∃ w, allWorlds.admissible w) ∧
    ∀ o, realizable allWorlds (surfaceC true true true) o →
      settledAt allWorlds (surfaceC true true true) deployClaim o :=
  ⟨⟨wGood, trivial⟩,
    claimResolvedBy_iff_forall_realizable_settledAt.1 surfaceC_full_coverage_resolved⟩

/--
Under `StrataRepresentative`, partial labeling resolves the claim
non-vacuously: some world is admissible, and the claim is settled at every
realizable observation.
-/
public theorem surfaceC_partial_representative_nonvacuous :
    (∃ w, strataRepresentativeSpace.admissible w) ∧
    ∀ o, realizable strataRepresentativeSpace (surfaceC true true false) o →
      settledAt strataRepresentativeSpace (surfaceC true true false) deployClaim o :=
  ⟨⟨wGood, rfl⟩,
    claimResolvedBy_iff_forall_realizable_settledAt.1
      surfaceC_partial_resolved_representative⟩

end SE.StructuralAssurability.DeploymentShift
