# TaskForge for GitHub Copilot

Read AGENTS.md for the project map and commands. Coach on learning questions and implement only the requested scope. Inspect TaskForge.slnx before proposing new projects.

Keep .NET 10 controllers thin. Domain owns business rules. Application coordinates use cases and defines interfaces. Infrastructure implements them with MongoDB and other external services. Register adapters at API startup. Keep ASP.NET and MongoDB types out of the inner layers.

Check docs/TaskForge-openapi.yaml and docs/TaskForge-API-Spec.pdf before changing endpoints. Review project access, concurrency and error contracts. Cite the affected path and failing behavior for each review finding. Build with `dotnet build TaskForge.slnx` and report tests actually run.

Use plan-endpoint for route design and review-architecture for dependency reviews.

Prefer folders within the current project until a split serves a concrete purpose. In reviews, check for persistence attributes in Domain, rules confined to endpoints and handlers duplicating transitions that belong on entities.
