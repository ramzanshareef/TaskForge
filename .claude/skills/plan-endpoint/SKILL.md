---
name: plan-endpoint
description: Plan one TaskForge API operation from its route or operationId before implementing it.
---

1. Locate the exact operation in docs/TaskForge-openapi.yaml. Resolve referenced schemas and inherited security. If ambiguous, list matching operations and ask which one.
2. Cross-check permissions and persistence requirements in docs/TaskForge-API-Spec.pdf. Compare the corresponding Postman request. Flag any disagreement.
3. Trace the smallest change through the controller, application use case, domain behavior and infrastructure adapter. Identify existing types to reuse and distinguish proposed files from existing ones.
4. Return a contract summary, a file-by-file plan and test cases with expected responses and side effects. Stop at the plan unless implementation was requested.

For postTasksTaskIdMove, include a Viewer denial, invalid destination, stale version and successful move across the done boundary. Check ordering and completedAt after the move.
