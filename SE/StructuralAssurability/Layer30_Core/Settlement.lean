/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.StructuralAssurability.Layer30_Core.Bounds
public import SE.StructuralAssurability.Layer30_Core.ApproximationTransfer

namespace SE.StructuralAssurability

universe uWorld uObservation uWA uWC uOA uOC

/-!
# Settlement at an observation

`claimResolvedBy` is uniform: every observation the model can produce must
settle the claim. This file states the observation-relative counterpart,
for one observation `o`, and separates two conditions that the uniform
notion leaves implicit:

* **agreement** (`agreeAt`): all admissible worlds producing `o` agree on
  the claim. It holds vacuously when no admissible world produces `o`;
* **realizability** (`realizable`): some admissible world produces `o`.

A claim is **settled at** `o` when both hold. At a realizable observation
exactly one of three judgments applies over its fiber (the admissible worlds
producing it): decided true, decided false, or undetermined. At an
unrealizable observation the fiber is empty: agreement holds vacuously and
no judgment is settled.

Results:

* `claimResolvedBy` is agreement at every observation, and settlement at
  every realizable observation;
* it is settlement at whatever observation an admissible world produces;
* settlement at one observation does not imply resolution (witnesses in
  `Layer90_Examples.DeploymentSettlement`);
* agreement at an observation fails exactly when a resolution-failure
  witness sits there;
* under `ResolutionTransfer`, abstract agreement at the image of a concrete
  observation gives concrete agreement there, and concrete realizability
  gives abstract realizability; neither converse holds (`cex_settlement_*`).

The definitions concern one observation. Sequential or adaptive observation
is not addressed.
-/

/-! ## 1. Definitions -/

/--
All admissible worlds producing observation `o` agree on the claim.

Holds vacuously when no admissible world produces `o`.
-/
@[expose] public def agreeAt
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (claim : Claim World)
    (o : Observation) :
    Prop :=
  ∀ {left right : World},
    worldSpace.admissible left →
    worldSpace.admissible right →
    model.observe left = o →
    model.observe right = o →
    (claim left ↔ claim right)

/-- Some admissible world produces observation `o`. -/
@[expose] public def realizable
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (o : Observation) :
    Prop :=
  ∃ w, worldSpace.admissible w ∧ model.observe w = o

/--
The claim is settled at `o`: the observation occurs in some admissible world,
and every admissible world producing it agrees on the claim.
-/
@[expose] public def settledAt
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (claim : Claim World)
    (o : Observation) :
    Prop :=
  realizable worldSpace model o ∧ agreeAt worldSpace model claim o

/--
The claim is decided true at `o`: `o` is realizable and the claim holds in
every admissible world producing it.
-/
@[expose] public def decidedTrueAt
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (claim : Claim World)
    (o : Observation) :
    Prop :=
  realizable worldSpace model o ∧
    ∀ w, worldSpace.admissible w → model.observe w = o → claim w

/--
The claim is decided false at `o`: `o` is realizable and the claim fails in
every admissible world producing it.
-/
@[expose] public def decidedFalseAt
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (claim : Claim World)
    (o : Observation) :
    Prop :=
  realizable worldSpace model o ∧
    ∀ w, worldSpace.admissible w → model.observe w = o → ¬ claim w

/--
The claim is undetermined at `o`: some admissible world producing `o`
satisfies the claim and some admissible world producing `o` does not.

Each side is witnessed; failure to decide is not enough.
-/
@[expose] public def undeterminedAt
    {World : Type uWorld}
    {Observation : Type uObservation}
    (worldSpace : WorldSpace World)
    (model : ObservationModel World Observation)
    (claim : Claim World)
    (o : Observation) :
    Prop :=
  (∃ w, worldSpace.admissible w ∧ model.observe w = o ∧ claim w) ∧
    (∃ w, worldSpace.admissible w ∧ model.observe w = o ∧ ¬ claim w)

variable
  {World : Type uWorld}
  {Observation : Type uObservation}
  {worldSpace : WorldSpace World}
  {model : ObservationModel World Observation}
  {claim : Claim World}

/-! ## 2. Vacuous agreement and the obtained observation -/

/-- Agreement holds vacuously at an unrealizable observation. -/
public theorem agreeAt_of_not_realizable {o : Observation}
    (h : ¬ realizable worldSpace model o) :
    agreeAt worldSpace model claim o := by
  intro l _ hl _ hlo _
  exact absurd ⟨l, hl, hlo⟩ h

/-- No claim is settled at an unrealizable observation. -/
public theorem not_settledAt_of_not_realizable {o : Observation}
    (h : ¬ realizable worldSpace model o) :
    ¬ settledAt worldSpace model claim o :=
  fun hs => h hs.1

/-- The observation an admissible world produces is realizable. -/
public theorem realizable_observe {w : World}
    (hw : worldSpace.admissible w) :
    realizable worldSpace model (model.observe w) :=
  ⟨w, hw, rfl⟩

/--
If the observation a world produces is unrealizable, that world is not
admissible. The observation is incompatible with the world space and the
observation model taken together; this result does not say which assumption
or observation condition is responsible.
-/
public theorem not_admissible_of_not_realizable_observe {w : World}
    (h : ¬ realizable worldSpace model (model.observe w)) :
    ¬ worldSpace.admissible w :=
  fun hw => h (realizable_observe hw)

/--
A claim decided true at the observation an admissible world produces holds
in that world. Admissibility of the actual world is the hypothesis that
carries the conclusion.
-/
public theorem claim_of_decidedTrueAt_observe {w : World}
    (hw : worldSpace.admissible w)
    (h : decidedTrueAt worldSpace model claim (model.observe w)) :
    claim w :=
  h.2 w hw rfl

/-- The `decidedFalseAt` counterpart of `claim_of_decidedTrueAt_observe`. -/
public theorem not_claim_of_decidedFalseAt_observe {w : World}
    (hw : worldSpace.admissible w)
    (h : decidedFalseAt worldSpace model claim (model.observe w)) :
    ¬ claim w :=
  h.2 w hw rfl

/-! ## 3. Uniform resolution from settlement -/

/-- R1.1: resolution is agreement at every observation. No realizability hypothesis. -/
public theorem claimResolvedBy_iff_forall_agreeAt :
    claimResolvedBy worldSpace model claim ↔
      ∀ o, agreeAt worldSpace model claim o := by
  constructor
  · intro h o l r hl hr hlo hro
    exact h hl hr (hlo.trans hro.symm)
  · intro h l r hl hr hlr
    exact h (model.observe l) hl hr rfl hlr.symm

/-- R1.2: resolution is settlement at every realizable observation. -/
public theorem claimResolvedBy_iff_forall_realizable_settledAt :
    claimResolvedBy worldSpace model claim ↔
      ∀ o, realizable worldSpace model o → settledAt worldSpace model claim o := by
  rw [claimResolvedBy_iff_forall_agreeAt]
  constructor
  · intro h o ho
    exact ⟨ho, h o⟩
  · intro h o l r hl hr hlo hro
    exact (h o ⟨l, hl, hlo⟩).2 hl hr hlo hro

/--
Resolution is settlement at whatever observation an admissible world
produces: the prospective guarantee is the retrospective judgment taken
over every possible actual world.
-/
public theorem claimResolvedBy_iff_forall_settledAt_observe :
    claimResolvedBy worldSpace model claim ↔
      ∀ w, worldSpace.admissible w →
        settledAt worldSpace model claim (model.observe w) := by
  rw [claimResolvedBy_iff_forall_realizable_settledAt]
  constructor
  · intro h w hw
    exact h _ (realizable_observe hw)
  · rintro h o ⟨w, hw, rfl⟩
    exact h w hw

/--
With no admissible world, resolution holds vacuously while no observation is
settled: a resolution result says something about the claim only when some
admissible world exists.
-/
public theorem claimResolvedBy_and_not_settledAt_of_forall_not_admissible
    (h : ∀ w, ¬ worldSpace.admissible w) :
    claimResolvedBy worldSpace model claim ∧
      ∀ o, ¬ settledAt worldSpace model claim o := by
  refine ⟨fun hl _ _ => absurd hl (h _), fun o hs => ?_⟩
  obtain ⟨w, hw, _⟩ := hs.1
  exact h w hw

/-! ## 4. Failure witnesses locate disagreement -/

/-- A resolution-failure witness defeats agreement at its own observation. -/
public theorem ResolutionFailureWitness.not_agreeAt
    (W : ResolutionFailureWitness worldSpace model claim) :
    ¬ agreeAt worldSpace model claim (model.observe W.left) := by
  intro h
  exact W.claimDisagrees
    (h W.leftAdmissible W.rightAdmissible rfl W.sameObservation.symm)

/--
R1.3: agreement at `o` fails exactly when some resolution-failure witness
sits at `o`.
-/
public theorem agreeAt_iff_no_witness {o : Observation} :
    agreeAt worldSpace model claim o ↔
      ¬ ∃ W : ResolutionFailureWitness worldSpace model claim,
        model.observe W.left = o := by
  constructor
  · rintro h ⟨W, rfl⟩
    exact W.not_agreeAt h
  · intro h l r hl hr hlo hro
    refine Classical.byContradiction fun hd => ?_
    let W : ResolutionFailureWitness worldSpace model claim := {
      left := l
      right := r
      leftAdmissible := hl
      rightAdmissible := hr
      sameObservation := hlo.trans hro.symm
      claimDisagrees := hd }
    exact h ⟨W, hlo⟩

/-! ## 5. Judgments at a realizable observation -/

/-- Agreement fails at `o` exactly when the claim is undetermined there. -/
public theorem not_agreeAt_iff_undeterminedAt {o : Observation} :
    ¬ agreeAt worldSpace model claim o ↔ undeterminedAt worldSpace model claim o := by
  constructor
  · intro h
    rw [agreeAt_iff_no_witness, Classical.not_not] at h
    obtain ⟨W, hW⟩ := h
    by_cases hl : claim W.left
    · have hr : ¬ claim W.right := fun hr => W.claimDisagrees ⟨fun _ => hr, fun _ => hl⟩
      exact ⟨⟨W.left, W.leftAdmissible, hW, hl⟩,
        ⟨W.right, W.rightAdmissible, W.sameObservation.symm.trans hW, hr⟩⟩
    · have hr : claim W.right :=
        Classical.byContradiction fun hr =>
          W.claimDisagrees ⟨fun h => absurd h hl, fun h => absurd h hr⟩
      exact ⟨⟨W.right, W.rightAdmissible, W.sameObservation.symm.trans hW, hr⟩,
        ⟨W.left, W.leftAdmissible, hW, hl⟩⟩
  · rintro ⟨⟨l, hl, hlo, hcl⟩, ⟨r, hr, hro, hcr⟩⟩ h
    exact hcr ((h hl hr hlo hro).1 hcl)

/-- An undetermined claim is at a realizable observation. -/
public theorem undeterminedAt.realizable {o : Observation}
    (h : undeterminedAt worldSpace model claim o) :
    realizable worldSpace model o :=
  let ⟨⟨w, hw, hwo, _⟩, _⟩ := h
  ⟨w, hw, hwo⟩

/-- A claim decided true is settled. Constructive. -/
public theorem decidedTrueAt.settledAt {o : Observation}
    (h : decidedTrueAt worldSpace model claim o) :
    settledAt worldSpace model claim o :=
  ⟨h.1, fun hl hr hlo hro => ⟨fun _ => h.2 _ hr hro, fun _ => h.2 _ hl hlo⟩⟩

/-- A claim decided false is settled. Constructive. -/
public theorem decidedFalseAt.settledAt {o : Observation}
    (h : decidedFalseAt worldSpace model claim o) :
    settledAt worldSpace model claim o :=
  ⟨h.1, fun hl hr hlo hro =>
    ⟨fun hc => absurd hc (h.2 _ hl hlo), fun hc => absurd hc (h.2 _ hr hro)⟩⟩

/-- Settlement is a decision either way. -/
public theorem settledAt_iff_decided {o : Observation} :
    settledAt worldSpace model claim o ↔
      decidedTrueAt worldSpace model claim o ∨
        decidedFalseAt worldSpace model claim o := by
  constructor
  · rintro ⟨⟨w, hw, hwo⟩, hagree⟩
    by_cases hc : claim w
    · exact Or.inl ⟨⟨w, hw, hwo⟩, fun v hv hvo => (hagree hw hv hwo hvo).1 hc⟩
    · exact Or.inr ⟨⟨w, hw, hwo⟩, fun v hv hvo hcv => hc ((hagree hw hv hwo hvo).2 hcv)⟩
  · rintro (⟨ho, h⟩ | ⟨ho, h⟩)
    · exact ⟨ho, fun hl hr hlo hro => ⟨fun _ => h _ hr hro, fun _ => h _ hl hlo⟩⟩
    · exact ⟨ho, fun hl hr hlo hro =>
        ⟨fun hc => absurd hc (h _ hl hlo), fun hc => absurd hc (h _ hr hro)⟩⟩

/--
R1.5: at a realizable observation exactly one judgment applies; at an
unrealizable one none does. This is the realizability half.
-/
public theorem realizable_iff_decided_or_undetermined {o : Observation} :
    realizable worldSpace model o ↔
      decidedTrueAt worldSpace model claim o ∨
        decidedFalseAt worldSpace model claim o ∨
          undeterminedAt worldSpace model claim o := by
  constructor
  · intro ho
    by_cases ha : agreeAt worldSpace model claim o
    · rcases settledAt_iff_decided.1 ⟨ho, ha⟩ with h | h
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr (not_agreeAt_iff_undeterminedAt.1 ha))
  · rintro (h | h | h)
    · exact h.1
    · exact h.1
    · exact h.realizable

/-- R1.5, exclusivity: decided true and decided false are incompatible. -/
public theorem not_decidedTrueAt_and_decidedFalseAt {o : Observation} :
    ¬ (decidedTrueAt worldSpace model claim o ∧ decidedFalseAt worldSpace model claim o) := by
  rintro ⟨⟨⟨w, hw, hwo⟩, ht⟩, ⟨_, hf⟩⟩
  exact hf w hw hwo (ht w hw hwo)

/-- R1.5, exclusivity: a decided claim is not undetermined. -/
public theorem not_decidedTrueAt_and_undeterminedAt {o : Observation} :
    ¬ (decidedTrueAt worldSpace model claim o ∧ undeterminedAt worldSpace model claim o) := by
  rintro ⟨⟨_, ht⟩, ⟨_, ⟨w, hw, hwo, hc⟩⟩⟩
  exact hc (ht w hw hwo)

/-- R1.5, exclusivity: a decided claim is not undetermined. -/
public theorem not_decidedFalseAt_and_undeterminedAt {o : Observation} :
    ¬ (decidedFalseAt worldSpace model claim o ∧ undeterminedAt worldSpace model claim o) := by
  rintro ⟨⟨_, hf⟩, ⟨⟨w, hw, hwo, hc⟩, _⟩⟩
  exact hf w hw hwo hc

/-! ## 6. Transfer of settlement -/

section Transfer

variable
  {WA : Type uWA} {WC : Type uWC} {OA : Type uOA} {OC : Type uOC}
  {spaceA : WorldSpace WA} {modelA : ObservationModel WA OA}
  {claimA : Claim WA}
  {spaceC : WorldSpace WC} {modelC : ObservationModel WC OC}
  {claimC : Claim WC}

/--
R1.6, agreement: under a resolution transfer with factor `g`, abstract
agreement at `g o` gives concrete agreement at `o`.
-/
public theorem ResolutionTransfer.agreeAt_of_abstract
    (T : ResolutionTransfer spaceA modelA claimA spaceC modelC claimC)
    (g : OC → OA)
    (hg : ∀ {v}, spaceC.admissible v → modelA.observe (T.cover v) = g (modelC.observe v))
    {o : OC}
    (h : agreeAt spaceA modelA claimA (g o)) :
    agreeAt spaceC modelC claimC o := by
  intro l r hl hr hlo hro
  have hA := h (T.admissible hl) (T.admissible hr)
    ((hg hl).trans (congrArg g hlo)) ((hg hr).trans (congrArg g hro))
  exact ((T.claimPreserved hl).symm.trans hA).trans (T.claimPreserved hr)

/--
R1.6, realizability: under a resolution transfer with factor `g`, a
realizable concrete observation `o` has a realizable abstract image `g o`.
-/
public theorem ResolutionTransfer.realizable_abstract
    (T : ResolutionTransfer spaceA modelA claimA spaceC modelC claimC)
    (g : OC → OA)
    (hg : ∀ {v}, spaceC.admissible v → modelA.observe (T.cover v) = g (modelC.observe v))
    {o : OC}
    (h : realizable spaceC modelC o) :
    realizable spaceA modelA (g o) := by
  obtain ⟨v, hv, rfl⟩ := h
  exact ⟨T.cover v, T.admissible hv, hg hv⟩

/--
Retrospective transfer: abstract settlement at the image of a realizable
concrete observation settles the concrete claim there. At the observation
an admissible concrete world actually produces, realizability is automatic.
-/
public theorem ResolutionTransfer.settledAt_of_abstract
    (T : ResolutionTransfer spaceA modelA claimA spaceC modelC claimC)
    (g : OC → OA)
    (hg : ∀ {v}, spaceC.admissible v → modelA.observe (T.cover v) = g (modelC.observe v))
    {o : OC}
    (ho : realizable spaceC modelC o)
    (h : settledAt spaceA modelA claimA (g o)) :
    settledAt spaceC modelC claimC o :=
  ⟨ho, T.agreeAt_of_abstract g hg h.2⟩

end Transfer

/-! ## 7. The transfer converses fail -/

/-- Abstract claim for the converse counterexample: holds exactly at `true`. -/
public def cexSettlementClaimA : Claim Bool where
  holds := fun b => b = true

/-- Concrete claim for the converse counterexample: always holds. -/
public def cexSettlementClaimC : Claim Unit where
  holds := fun _ => True

/-- Abstract observation: reveals nothing. -/
public def cexSettlementModelA : ObservationModel Bool Unit where
  observe := fun _ => ()

/-- Concrete observation: always `true`; `false` is never produced. -/
public def cexSettlementModelC : ObservationModel Unit Bool where
  observe := fun _ => true

/--
A resolution transfer covering the single concrete world by the abstract
world `true`. The abstract space has a world, `false`, that covers nothing.
-/
public def cexSettlementTransfer :
    ResolutionTransfer
      (WorldSpace.unrestricted Bool) cexSettlementModelA cexSettlementClaimA
      (WorldSpace.unrestricted Unit) cexSettlementModelC cexSettlementClaimC where
  cover := fun _ => true
  admissible := fun _ => trivial
  claimPreserved := fun _ => ⟨fun _ => trivial, fun _ => rfl⟩
  observationFactors := ⟨fun _ => (), fun _ => rfl⟩

/--
The agreement converse of R1.6 fails: the concrete claim is settled at `true`
while the abstract claim is undetermined at its image, because the abstract
world `false` is not the cover of any concrete world.
-/
public theorem cex_settlement_agreement_converse :
    settledAt (WorldSpace.unrestricted Unit) cexSettlementModelC cexSettlementClaimC true ∧
    undeterminedAt (WorldSpace.unrestricted Bool) cexSettlementModelA cexSettlementClaimA () := by
  refine ⟨⟨⟨(), trivial, rfl⟩, fun _ _ _ _ => ⟨fun _ => trivial, fun _ => trivial⟩⟩, ?_, ?_⟩
  · exact ⟨true, trivial, rfl, rfl⟩
  · exact ⟨false, trivial, rfl, Bool.false_ne_true⟩

/--
The realizability converse of R1.6 fails: the abstract image of `false` is
realizable, while `false` itself is not a concrete observation.
-/
public theorem cex_settlement_realizability_converse :
    realizable (WorldSpace.unrestricted Bool) cexSettlementModelA () ∧
    ¬ realizable (WorldSpace.unrestricted Unit) cexSettlementModelC false := by
  refine ⟨⟨true, trivial, rfl⟩, ?_⟩
  rintro ⟨_, _, h⟩
  exact Bool.noConfusion h

end SE.StructuralAssurability
