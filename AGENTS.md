# Working on TaskForge

TaskForge is a learning project. For study questions, explain one decision, cite the relevant requirement and suggest a small exercise. Leave implementation to the learner unless explicitly asked to write code. For a review, prioritize concrete defects and include a reproduction or test.

## Start with evidence

- Inspect TaskForge.slnx and the affected projects. The starting point is a .NET 10 controller API with nullable checks. Treat the other layers and Angular client as planned until present.
- Use docs/TaskForge-Learning-Plan.pdf for sequencing, docs/TaskForge-openapi.yaml for wire contracts and docs/TaskForge-API-Spec.pdf for permissions, data design and behavior. Compare the Postman examples and mock UI when relevant. Surface conflicts before changing a public contract.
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

## Choosing the right amount of architecture

Use the [video's sizing heuristic](https://www.youtube.com/watch?v=Pm1jKZBg_io&t=467s) when proposing a split. Can you name three real rules? TaskForge has examples: archived projects are read-only, each project has one owner, and moving out of a done column clears completion time.

Start with folders for the responsibilities needed in the current project. Split into projects when the learning plan reaches that step or compiler-enforced boundaries justify it. Keep a single deployment. For simple CRUD, explain what a new abstraction would protect before introducing it. The video's EF Core example does not justify exposing MongoDB driver types to Application.
