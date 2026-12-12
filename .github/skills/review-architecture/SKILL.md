---
name: review-architecture
description: Review TaskForge diffs or features for Clean Architecture violations and behavioral regressions without editing files.
---

1. Establish the requested diff or feature scope. Inspect staged and unstaged changes for a local review. Read TaskForge.slnx and the affected project references.
2. Trace a request from HTTP to storage. Check for outward dependencies, driver types in use cases, business decisions in controllers and direct adapter construction outside startup. Distinguish registration from runtime use.
3. Compare the behavior with docs/TaskForge-openapi.yaml and the API spec. Trace an unauthorized request and a failed write. Check for unintended state changes, leaked data and premature notifications.
4. Rank findings by impact. Give file and line, triggering scenario, observable consequence, smallest fix and regression test. Separate missing coverage from proven defects. If clean, state what was checked and what remains unverified.
