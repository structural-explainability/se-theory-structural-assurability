# Decisions

This file records durable design decisions for the Structural Assurability
formalization. Current repository organization and usage belong in `README.md`.

## Theory Structure

- Theory is organized by dependency layer:
  - 10 Foundation
  - 20 Semantics
  - 30 Core
  - 40 Order
  - 50 Candidate Structural Properties
  - 60 General Theorems
  - 90 Representative Examples
- Layers 70 and 80 are intentionally unassigned to preserve room for future theory.
- Lower layers must not depend on higher layers.
- Example modules explicitly import the lower-level theory they directly use rather
  than relying on accidental transitive imports.

## Formal Objects

- `public def` is used when an API name should be public but its implementation
  should remain encapsulated.
- `public abbrev` is used for mathematical definitions whose bodies are part of
  the public theory and are intentionally unfoldable by downstream proofs.

## Assurability Model

- Structural Assurability is claim-relative and context-relative.
- Assurability is represented through sets of claim-material evidentiary
  capabilities, not a universal scalar score.
- Obtainable evidence, claim-material evidence, evidentiary capability, and
  downstream evidentiary sufficiency remain distinct concepts.
- Comparative assurability permits equivalence, dominance, strict dominance,
  and incomparability.

## Structural Properties

- Observability, controllability, traceability, reconstructability,
  independence, integrity, and evidence coverage are candidate structural
  properties.
- The candidate set is provisional.
- The theory does not assume the properties are complete, independent,
  universally necessary, jointly sufficient, or universally monotone in
  assurability.
- Contribution is established through separating constructions.

## Dimension-Specific Separating Constructions

- The generic `SeparatingConstruction` interface remains unrestricted.
- Dimension-specific constructions ground structural differences in
  the corresponding property models and prevent cross-dimension attribution.
- Structural-property differences and capability-profile non-equivalence
  are separate obligations.
- Dimension-specific constructions do not independently establish
  claim resolution.
- Independence, integrity, and controllability remain open for
  further formal development.

## Examples

Representative examples exercise the theory.
They demonstrate that different assurance contexts can yield:

- strict comparative dominance
- assurability equivalence
- assurability incomparability
- claim-resolution failure through observational indistinguishability

The examples do not establish a general ranking of architectures.

---

<!-- markdownlint-disable MD024 -->

## Standing Rules

Standing rules are continuing safeguards against misinterpretation
or overclaiming.
They are addressed by documentation practice rather than by additional proofs.
Unresolved scientific questions and potential weaknesses
are recorded in [DOUBTS.md](./DOUBTS.md).

### SR-001. Property Differences, Capability Differences, and Claim Resolution

#### Research criterion

Scientific Adequacy

#### Context

A reader might read a structural-property difference as a difference in assurability, or in claim resolution.

#### Basis

None of the four dimension-specific constructions establishes a difference in `AssurabilityModel.profile` or in claim resolution.
`notEquivalent` remains a caller-supplied obligation in each.
A traceability-profile difference does not establish that the attributed origin, actor, event, or relationship is authentic.
A reconstructability-profile difference does not establish that the underlying records are authentic, complete, unaltered, or sufficient.

#### Rules

1. Treat structural-property difference, capability-profile non-equivalence, and claim resolution as separate obligations.
2. Do not read traceability or reconstructability differences as establishing authenticity or integrity.

### SR-002. Generic Separating Construction

#### Research criterion

Scientific Adequacy

#### Context

The generic `SeparatingConstruction` permits any caller-supplied difference relation.

#### Basis

Its unrestricted use does not establish that a difference belongs to the declared structural dimension.
The dimension-specific constructions prove they can only witness their own dimension.

See [DECISIONS.md](DECISIONS.md#dimension-specific-separating-constructions).

#### Rules

1. Use a dimension-specific construction when attributing a difference to a dimension.

### SR-003. Examples and Experiments

#### Research criterion

Scientific Adequacy

#### Context

A reader might read the examples as ranking architectures, or experiment results as theorems.

#### Basis

The examples do not establish a general ranking of architectures.
The Python experiments are not part of the Lean theory.
A result that survives there is a candidate for formalization, not a proof.

See [DECISIONS.md](DECISIONS.md#examples).

#### Rules

1. Do not cite the examples as ranking architectures.
2. Treat experiment results as candidates for formalization.

<!-- markdownlint-enable MD024 -->
