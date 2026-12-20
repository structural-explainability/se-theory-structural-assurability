/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module

public import SE.StructuralAssurability.Layer30_Core.Settlement
public import SE.StructuralAssurability.Layer90_Examples.PrecinctVintage
import all SE.StructuralAssurability.Layer90_Examples.PrecinctVintage

namespace SE.StructuralAssurability.PrecinctVintage

/-!
# Precinct vintage: realizability beside the positive resolution results

`claimResolvedBy` holds vacuously over a world space with no admissible world
(`claimResolvedBy_and_not_settledAt_of_forall_not_admissible`). This file
states, beside each positive resolution result of the precinct-vintage
example, that the assumed world space has an admissible world, that every
observation of the surface is realizable there, and that the claim is settled
at each. The resolution results are therefore not vacuous, and none of them
holds by making an observation impossible.

`PrecinctVintage.lean` is unchanged.
-/

/-- A world with every vintage `k` and a passing check. -/
private def uniform (k : Vintage) : VWorld where
  actual := k
  label := k
  reference := k
  truthAtCheck := k
  truth := k
  check := true

/-- A world whose dataset is stale while label, reference and check are honest. -/
private def honestStale : VWorld where
  actual := .v2024
  label := .v2024
  reference := .v2025
  truthAtCheck := .v2025
  truth := .v2025
  check := false

/--
Under honest labels and a known current vintage `k`, every label value is
realizable and the claim is settled at each.
-/
public theorem surfaceB_resolved_honest_known_nonvacuous (k : Vintage) :
    (∃ w, (honestKnownSpace k).admissible w) ∧
    (∀ v : Vintage, realizable (honestKnownSpace k) surfaceB v) ∧
    ∀ v : Vintage, settledAt (honestKnownSpace k) surfaceB currentClaim v := by
  have hreal : ∀ v : Vintage, realizable (honestKnownSpace k) surfaceB v := fun v =>
    ⟨{ actual := v, label := v, reference := k, truthAtCheck := k, truth := k,
       check := true }, ⟨rfl, rfl⟩, rfl⟩
  refine ⟨⟨uniform k, ⟨rfl, rfl⟩⟩, hreal, fun v => ?_⟩
  exact claimResolvedBy_iff_forall_realizable_settledAt.1
    (surfaceB_resolved_honest_known k) v (hreal v)

/--
Under reference authority, currency and verification correctness, both check
results are realizable and the claim is settled at each.
-/
public theorem surfaceC_resolved_trusted_check_nonvacuous :
    (∃ w, trustedCheckSpace.admissible w) ∧
    (∀ b : Bool, realizable trustedCheckSpace surfaceC b) ∧
    ∀ b : Bool, settledAt trustedCheckSpace surfaceC currentClaim b := by
  have hreal : ∀ b : Bool, realizable trustedCheckSpace surfaceC b := by
    intro b
    cases b
    · exact ⟨honestStale, ⟨rfl, rfl, by decide⟩, rfl⟩
    · exact ⟨uniform .v2025, ⟨rfl, rfl, by decide⟩, rfl⟩
  refine ⟨⟨uniform .v2025, ⟨rfl, rfl, by decide⟩⟩, hreal, fun b => ?_⟩
  exact claimResolvedBy_iff_forall_realizable_settledAt.1
    surfaceC_resolved_trusted_check b (hreal b)

end SE.StructuralAssurability.PrecinctVintage
