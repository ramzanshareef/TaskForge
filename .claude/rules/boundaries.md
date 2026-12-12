---
paths:
- '**/*.cs'
- '**/*.csproj'
---

# Dependency checks

- Check project references, imports and public signatures. Keep ObjectId, Bson attributes, driver filters and persistence documents inside Infrastructure. Map at the adapter boundary.
- Pass the authenticated actor and cancellation token into the use case. Keep HttpContext and IActionResult in the API. Propagate cancellation through async I/O.
- Put state transitions on domain types. For example, a task entering a done column gains completedAt and leaving clears it. Pass time explicitly for deterministic tests.
- Exercise invariants without a web host or database. Test database filters and races against an isolated MongoDB instance.
- Watch for an anemic domain. If a handler sets both column and completion time through public setters, move the transition into TaskItem. Let the handler load the authorized destination, invoke the transition and persist it. Test the transition in plain C# without mocks.
