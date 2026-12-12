---
name: review-architecture
description: Review TaskForge diffs or features for Clean Architecture violations and behavioral regressions without editing files.
---

1. Establish the requested diff or feature scope. Inspect staged and unstaged changes for a local review. Read TaskForge.slnx and the affected project references.
2. Trace a request from HTTP to storage. Check for outward dependencies, driver types in use cases, business decisions in controllers and direct adapter construction outside startup. Distinguish registration from runtime use.
3. Compare the behavior with docs/TaskForge-openapi.yaml and the API spec. Trace an unauthorized request and a failed write. Check for unintended state changes, leaked data and premature notifications.
4. Rank findings by impact. Give file and line, triggering scenario, observable consequence, smallest fix and regression test. Separate missing coverage from proven defects. If clean, state what was checked and what remains unverified.

## Three checks from [the walkthrough](https://www.youtube.com/watch?v=Pm1jKZBg_io&t=415s)

- Could the domain compile without database packages? Find BSON mapping attributes as well as driver calls.
- Would a worker bypass a business rule by skipping the controller? Trace the same operation outside HTTP.
- Can two handlers produce conflicting state through public setters? Look for copied decisions and suggest one domain method. Exclude transport DTOs and read models from this check.
