/-
Copyright (c) 2026 Denise M. Case. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Denise M. Case
-/
module -- shake: keep-all

public import SE.StructuralAssurability.Layer30_Core.Capability
public import SE.StructuralAssurability.Layer30_Core.ApproximationTransfer
public import SE.StructuralAssurability.Layer30_Core.Assurability
public import SE.StructuralAssurability.Layer30_Core.Bounds
public import SE.StructuralAssurability.Layer30_Core.Settlement

/-!
# Layer 30: Core

Core Structural Assurability objects.

This layer formalizes:

- evidentiary capability as `Γ_C(E)`;
- the system capability set corresponding to `G_q(S)`;
- a fixed model of access, resources, materiality, and capability semantics;
- Structural Assurability as a claim-relative capability profile;
- a resolution bound based on admissible indistinguishable worlds;
- two-sided transfer of claim-resolution results between abstract and
  concrete observation models under explicit assumptions;
- witness-level transfer of resolution impossibility; and
- settlement of a claim at one observation, separating agreement from
  realizability, and its relation to uniform resolution.

No scalar assurability score is introduced.
-/
