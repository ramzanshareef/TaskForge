# Working on TaskForge

TaskForge is a learning project. For study questions, explain one decision, cite the relevant requirement and suggest a small exercise. Leave implementation to the learner unless explicitly asked to write code. For a review, prioritize concrete defects and include a reproduction or test.

## Start with evidence

- Inspect TaskForge.slnx and the affected projects. The starting point is a .NET 10 controller API with nullable checks. Treat the other layers and Angular client as planned until present.
- Read docs/TaskForge-v1-policy.md first for v1.2 access, invariants, concurrency and job rules. It supersedes conflicting v1.1 examples. Use docs/TaskForge-Learning-Plan.pdf for sequencing, docs/TaskForge-openapi.yaml for wire contracts and docs/TaskForge-API-Spec.pdf for permissions, data design and behavior. Compare the Postman examples and mock UI when relevant. Surface conflicts before changing a public contract.
- Keep the change to one requested behavior. Avoid scaffolding future phases or adding generic repositories, mediator packages or mapping frameworks without a concrete need.

## Target dependency direction

| Project | Owns | Allowed project references |
| --- | --- | --- |
| TaskForge.Domain | Entities, state transitions and invariants | None |
| TaskForge.Application | Use cases, DTOs, validation and interfaces for external operations | Domain |
| TaskForge.Infrastructure | MongoDB, hashing, tokens and hosted workers | Application and Domain |
| TaskForge.API | Controllers, middleware, SignalR and dependency registration | Application and Infrastructure for wiring |

Keep these boundaries in code even before splitting projects. A controller calls a use case. The use case calls an interface it owns. Program.cs wires the implementation. A read-only projection can go directly through a query interface without reconstructing an entity.

## Verify

Run `dotnet build TaskForge.slnx` for .NET changes and `dotnet test TaskForge.slnx` when test projects exist. Report actual test counts and any skipped checks. Use `dotnet run --project TaskForge.API` for local HTTP checks and confirm the listening URL before using Postman. Never commit live credentials or populated token variables.
