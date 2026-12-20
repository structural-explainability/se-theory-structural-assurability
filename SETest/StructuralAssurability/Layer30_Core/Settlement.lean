/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

import SE.StructuralAssurability.Layer30_Core
import SE.StructuralAssurability.Layer90_Examples.DeploymentSettlement

namespace SETest.StructuralAssurability.Layer30_Core.Settlement

open SE.StructuralAssurability

/-! ## Uniform resolution recovered from settlement -/

/--
`claimResolvedBy_transfer` follows from R1.1 and the agreement half of R1.6:
an independent route to an existing theorem.
-/
example
    {WA WC OA OC : Type}
    {spaceA : WorldSpace WA} {modelA : ObservationModel WA OA} {claimA : Claim WA}
    {spaceC : WorldSpace WC} {modelC : ObservationModel WC OC} {claimC : Claim WC}
    (T : ResolutionTransfer spaceA modelA claimA spaceC modelC claimC)
    (hA : claimResolvedBy spaceA modelA claimA) :
    claimResolvedBy spaceC modelC claimC := by
  obtain ⟨g, hg⟩ := T.observationFactors
  rw [claimResolvedBy_iff_forall_agreeAt] at hA ⊢
  exact fun o => T.agreeAt_of_abstract g hg (hA (g o))

/-! ## Two worlds, two surfaces -/

/-- The claim holds exactly in the `true` world. -/
def boolClaim : Claim Bool where
  holds := fun b => b = true

/-- A surface that reveals nothing. -/
def blind : ObservationModel Bool Unit where
  observe := fun _ => ()

/-- A surface that reveals the world. -/
def sighted : ObservationModel Bool Bool where
  observe := fun b => b

/-- The blind surface leaves the claim undetermined at its only observation. -/
example : undeterminedAt (WorldSpace.unrestricted Bool) blind boolClaim () :=
  ⟨⟨true, trivial, rfl, rfl⟩, ⟨false, trivial, rfl, Bool.false_ne_true⟩⟩

/-- So agreement fails there, and a failure witness sits there. -/
example :
    ∃ W : ResolutionFailureWitness (WorldSpace.unrestricted Bool) blind boolClaim,
      blind.observe W.left = () := by
  have h : ¬ agreeAt (WorldSpace.unrestricted Bool) blind boolClaim () :=
    not_agreeAt_iff_undeterminedAt.2
      ⟨⟨true, trivial, rfl, rfl⟩, ⟨false, trivial, rfl, Bool.false_ne_true⟩⟩
  rw [agreeAt_iff_no_witness, Classical.not_not] at h
  exact h

/-- The sighted surface settles the claim at every observation it produces. -/
example : ∀ w : Bool,
    settledAt (WorldSpace.unrestricted Bool) sighted boolClaim (sighted.observe w) := by
  have hres : claimResolvedBy (WorldSpace.unrestricted Bool) sighted boolClaim := by
    intro l r _ _ h
    change l = r at h
    subst h
    exact Iff.rfl
  exact fun w => claimResolvedBy_iff_forall_settledAt_observe.1 hres w trivial

/-! ## Vacuous agreement -/

/-- A world space admitting nothing. -/
def noWorlds : WorldSpace Bool where
  admissible := fun _ => False

/-- With no admissible world, the blind surface "resolves" the claim, and settles nothing. -/
example :
    claimResolvedBy noWorlds blind boolClaim ∧ ¬ settledAt noWorlds blind boolClaim () :=
  let h := claimResolvedBy_and_not_settledAt_of_forall_not_admissible
    (worldSpace := noWorlds) (model := blind) (claim := boolClaim) (fun _ h => h)
  ⟨h.1, h.2 ()⟩

/-! ## Deployment shift -/

open SE.StructuralAssurability.DeploymentShift in
/-- At (correct, incorrect) agreement fails, so a failure witness sits at that reading. -/
example :
    ∃ W : ResolutionFailureWitness allWorlds partialSurface deployClaim,
      partialSurface.observe W.left = oMixed := by
  have h := not_agreeAt_iff_undeterminedAt.2 undeterminedAt_mixed
  rw [agreeAt_iff_no_witness, Classical.not_not] at h
  exact h

open SE.StructuralAssurability.DeploymentShift in
/-- At (correct, correct) the claim is decided true, and so not undetermined. -/
example : ¬ undeterminedAt allWorlds partialSurface deployClaim oBothCorrect :=
  fun h => not_decidedTrueAt_and_undeterminedAt ⟨decidedTrueAt_bothCorrect, h⟩

end SETest.StructuralAssurability.Layer30_Core.Settlement
