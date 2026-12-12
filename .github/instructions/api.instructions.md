---
applyTo: TaskForge.API/**/*.cs
---

# HTTP and board behavior

- Match the operation under /api/v1, including required fields, nullability and documented status codes. Map failures to RFC 7807 Problem Details. Return DTOs and exclude credentials and internal fields.
- Resolve the actor from authentication. Check project membership and operation-specific roles against the resource's actual project. Enforce archived-project restrictions even for direct API calls.
- For versioned edits, match identity, scope and expected version in one atomic MongoDB update and increment version on success. Distinguish stale versions (409) from missing or inaccessible records according to the spec.
- Emit board updates only after successful persistence through the specified event mechanism. Scope /hubs/board subscriptions to authorized projects. Verify rejected writes produce no activity or board event.
