# Vigil: research and delivery dossier

**Status: implementation in progress; researched 22 October 2026.** Vigil is a professional anti-spyware product for individuals and businesses, with prevention, detection, investigation and recovery. It explains what runs on a person's device, what access it has, what it communicates with, and what evidence warrants attention. Vigil is the provisional visual identity; final product naming remains open.

**Vigil is written in Osprey.** Osprey owns evidence correlation, detection rules, policy, application state, workflows and every screen, composed with the [Osprey Native framework](ui-framework.md), the `@osprey/native` package from Nimblesite/osprey. Swift supplies only a generic SwiftUI backend and mechanical Apple capability adapters. Deterministic effect handlers make every workflow testable without a device. Expert recommendations are an external validation goal, never a claim made before an assessment.

## Decisions recorded from the brief

- Production and App Store readiness are required quality standards. Full Mac protection is planned through a Developer ID signed, hardened and notarized application where necessary privileges cannot ship through the store. Eligible native editions target actual App Store review; their capability profile must retain useful, honestly described protection. A store decision cannot silently remove required protections or imply parity with privileged Mac monitoring.
- iOS is a companion with explicitly narrower collection capabilities. Alternative distribution does not remove iOS sandbox restrictions. Android is a planned additional native backend, with independently researched collectors.
- AI is an optional extra, disabled initially. The full non-AI product works without an account, AI credits, model availability or a NIMBLESITE connection. Threat-feed updates are separate from AI.
- **NIMBLESITE.ai is the required integration when AI is enabled.** Users select the supported provider and model; a model is never silently substituted. Local production inference is not currently established by NIMBLESITE's published contract.
- **The application and its UI framework are Osprey.** Follow the build shape of Osprey's macOS storage example (static library through the C ABI, `start`/`dispatch`, opaque model, SwiftUI renderer), but with a typed framework: one centralized store, signal-driven reactivity, typed components and bindings, and typed capability effects. SwiftUI is the first backend; AppKit/UIKit supply platform integration. Flutter, a web shell and a stringly typed widget dispatcher are excluded.
- The framework is the `@osprey/native` package, used from the published Osprey release that `scripts/osprey-toolchain.sh` installs into `target/osprey`; Vigil never edits it. The compiler repository's examples are a reference model, never a build dependency.

## Documents

| Document | Owns |
| --- | --- |
| [Application and UI framework](ui-framework.md) | How Vigil uses the `@osprey/native` package: its one action union, host-held slices, protocol exports, Swift backend boundary, diagnostics, memory blocker and testing |
| [Design system](design-system.md) | Logo, Osprey semantic tokens, components, motion and verification boundaries |
| [Research and source register](research.md) | Platform/distribution feasibility, authoritative quotations, technique selection and unresolved evidence |
| [Product and security specification](specification.md) | Capability matrix, findings, collectors, actions, evidence, privacy and acceptance requirements |
| [Optional NIMBLESITE agent](ai-agent.md) | Model choice, authentication, evidence disclosure, tools, costs and AI-specific verification |
| [Implementation plan](plan.md) | Dependency-ordered milestones, ownership, tests, feasibility gates and release criteria |
| [Implementation status](implementation-status.md) | What is implemented and verified today, and what remains |
| [Model diagram](models.td) ([rendered](models.svg)) | Every application type as typeDiagram, kept equal to `src/osprey/src` by `make _models` and checked by `make _check` |

Requirement IDs are descriptive slugs; implementation and tests cite them with `Implements [ID]` and `Verifies [ID]` comments.

## First delivery

Prove the platform and memory boundaries, then deliver a read-only Mac inventory with permission visibility limits, signed-app identity, background activity, persistence and scoped file inspection. Show the evidence and collection gaps for every result. Add vulnerability matching and network observation after those foundations, then reversible network rules. Deliver the optional AI investigation alongside verified evidence, never as the detection engine.

The framework must prove itself with two consumers: Vigil's security workspace and a second application such as a storage browser. A handful of mapped controls, a polished screenshot, or a compiled application is insufficient acceptance.
