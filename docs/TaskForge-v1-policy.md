# TaskForge API 1.2 | Implementation decisions

These rules amend the 1.1 reference under /api/v1. They take precedence over older examples, access notes and mock screens. TaskForge-openapi.yaml defines the wire format. The final section gives acceptance scenarios for implementation.

## 1. One platform, project isolation

One deployment has one account directory and one global administration scope. There is no organization entity, tenant header or organization selector. A user may join multiple projects. This model does not promise isolated customer organizations.

Resolve each child to its stored project before authorizing. Match every supplied parent and scope filters, counts, searches, downloads, dashboard totals and SignalR groups to visible projects. Check current membership on each request and hub join. Evict revoked connections and recheck recipients before dispatch. Workers scan platform-wide but process each record in its own project.

## 2. Authorization matrix

Deny unlisted actions. Roles below are cumulative only where explicitly listed. Admin overrides are deliberately limited, superseding the broad 1.1 Admin statement. Audit all admin writes, including project overrides.

- Public endpoints cover registration, login, verification, password recovery and health. OpenAPI is public in development only. Refresh requires the refresh cookie. Logout, resend and /me operations apply only to the caller. Only global Admin can use /admin/*.
- Any eligible account may create a project. Project lists, personal task views and task search use actual memberships even for Admin. User lookup and avatars require self or a shared project, except Admin can see all users. A project filter restricts results to that project's members and requires membership.
- Owner, Manager, Member and Viewer can read project details, members, board, columns, labels, tasks, history, comments, files, dashboards and hub events. Viewer has no content writes.
- Owner, Manager and Member can create, edit, move, archive, restore and duplicate tasks, change checklists, comment and upload. Members may delete only tasks they reported. Owner and Manager may delete any task. Only a current writer who authored a comment can edit it. Writers may delete their own comments and uploads. Owner and Manager may also delete others' comments and uploads.
- Owner and Manager edit project settings and metadata, manage columns and labels and list invitations. Managers may invite, revoke, remove and change roles only for Member or Viewer targets and may grant only those roles. Owner can also manage Managers. No self role edits or self removal. Non-owners use leave.
- Owner can archive, restore, delete and transfer. Global Admin without membership may read project metadata, archive, restore, delete and perform audited recovery transfer only. Other project operations require the ordinary project role. Never fabricate membership. Return null myRole for an outside Admin.
- Missing or invalid credentials give 401. Missing, malformed, mismatched or hidden resources give 404 NOT_FOUND. A visible resource with insufficient rights gives 403 FORBIDDEN. Check visibility before returning conflicts. Archived projects allow reads, restore and project deletion only. Reject other interactive project mutations with 403 PROJECT_ARCHIVED, including acceptance and transfer. Restore before recovery. Account cleanup still applies.

## 3. Ownership and account continuity

Exactly one Owner membership must match ownerId. No role edit, invitation, leave or removal may create or remove an Owner. POST /projects/{projectId}/transfer-ownership takes userId of a different active, verified existing member. Promote that member and demote the prior Owner to Manager in one conditional write. Recheck the actor and prior owner at commit. Reject ineligible targets with 400 and stale ownership with 409 OWNER_CHANGED.

For an inaccessible Owner, Admin uses the same route with a mandatory nonblank reason recorded with actor, old and new owner, project and time. If there is no eligible successor, recover the account or explicitly delete the project. Never auto-promote. Both self and administrative deactivation fail with 409 OWNS_PROJECTS until all owned projects, including archived ones, are transferred or deleted. Never deactivate or demote the last active Admin (409 LAST_ADMIN).

## 4. Uniqueness

Trim and lowercase email before comparing or indexing, including deactivated accounts. Reject duplicates with 409 EMAIL_TAKEN. Project keys are immutable uppercase ASCII letters (2-5), globally unique across live and archived projects (409 KEY_TAKEN). Hard deletion releases the key. Use ObjectIds for durable links. Allocate increasing task numbers per project, never recycling deleted numbers within that project.

Enforce unique indexes on email, project key, (projectId, number), and separately on (projectId, trimmed lowercase name) for columns and labels. Reject name collisions with 409 NAME_TAKEN. Keep one membership per user per project and a partial unique index on (projectId, normalized email) for Pending invitations. Expire stale entries before reissuing.

## 5. Accounts and invitations

Inactive accounts cannot sign in or refresh (403 ACCOUNT_DEACTIVATED). Deactivation is soft only. Revoke sessions and pending invitations to that email, remove memberships and unassign tasks including archived tasks. Keep historical authorship. Reactivation restores no grants. PUT /me cannot change email in v1.

Active unverified users may log in and refresh. With requireEmailVerification enabled, allow only GET /me, verification, resend, logout and logout-all on authenticated routes until verified (403 EMAIL_NOT_VERIFIED elsewhere). With it disabled, ordinary access is allowed. Invitation decisions and ownership transfer targets always require verification.

Invite an email even before registration. Existing active accounts also receive an in-app notice. Reject inactive targets, existing members and pending duplicates with 409 ACCOUNT_DEACTIVATED, ALREADY_MEMBER or ALREADY_INVITED respectively. Bind to the address and, when known, account id. Never follow an email change. Revoke and reissue after an address change.

Only the matching verified recipient may accept or decline. Hide mismatches with 404. Check the seven-day expiry at request time (410 EXPIRED), regardless of the hourly sweep. Consume Pending once (409 INVITATION_CLOSED on replay). On acceptance, atomically add the invited role and mark Accepted. Reject existing membership with 409 ALREADY_MEMBER. No invitation grants project read access before acceptance.

## 6. Task and board invariants

Project and task key never change. Duplicate within the same project and column with a fresh number. Validate column, labels and relative positioning anchors in scope. Anchors must be other tasks in the destination column. Use at most one anchor. Allow up to ten distinct project labels and five distinct active Owner, Manager or Member assignees. Invalid assignments give 400 VALIDATION_FAILED. Unassign on removal, leave or downgrade to Viewer.

Project settings.enforceWip defaults to false. Owner or Manager sets it via project PUT. Null column limit means unlimited, otherwise 1-99. Count non-archived tasks per column, including done columns. When enforced, reject any net increase above capacity with 409 WIP_LIMIT, including create, duplicate, restore, move and bulk relocation on column deletion. Allow same-column reorder and exits. Enabling enforcement or lowering a limit does not evict tasks. Advisory limits never reject writes.

## 7. Atomicity and concurrency

Use a MongoDB replica set. Each command commits all database changes and durable outbox records together or rolls back. Include project plus Owner and four default columns, task counter plus insert, membership and assignment cleanup, invitation consumption, transfer, account changes, column relocation, cascades and audit records. Delete project data and attachment references together. Preserve security audit history. Queue physical file removal after commit.

Serialize competing capacity changes with a shared conditional column write in the transaction. A snapshot count alone permits overbooking. Serialize assignment against member changes and ownership against deactivation through shared project and account writes. Recheck constraints on transaction retries.

Start versions at 1. Require a positive integer body version on project PUT and task PUT, PATCH and move only. GET details return a quoted version ETag. Compare and increment atomically. Missing or invalid version gives 400. A stale write gives 409 VERSION_CONFLICT with the authorized current representation in extensions.current. Refetch or reconcile before retrying.

Other commands use current state and atomic predicates without a client version. Increment once per changed surviving project or task document, including embedded membership, checklist, archive state, assignments and persisted counters. Separate child-only writes do not bump unchanged parents. Refetch after commands that omit the new version.

## 8. HTTP defaults

Pages start at 1. Default size 20, maximum 100 except users directory 20, search and cursor feeds 50. Reject invalid ranges, unknown sort values and malformed cursors with 400. Activity is newest first and comments oldest first. Cursor tokens bind filters and last sort tuple. Notifications and audit are newest first. Search ranks by relevance. Break ties by ascending id.

OpenAPI sort enums are exhaustive. Defaults are name for project lists, displayName for admin users and directory, position for project tasks and dueDate for personal tasks. Null dates last. Minus means descending. PUT replaces the editable representation. Require all required inputs, reset omitted optional fields to defaults or null. PATCH preserves omissions and replaces arrays wholesale. Explicit null clears only nullable fields. Reject unknown, immutable and invalid inputs with 400.

Use application/problem+json with type, title, status, code, traceId and correlationId. Include errors keyed by field on validation and extensions.current on version conflicts. Use 400 for validation, 401/403/404 for access as above, 409 for state conflicts, 410 for expiry, 413/415 for upload size/type, 423 for lockout, 429 with Retry-After for throttling, 500 for unexpected errors and 503 for unavailable dependencies. Never expose internals.

## 9. Jobs and failures

All schedules use UTC. A date-only dueDate expires at 00:00 the following day. Every 15 minutes evaluate active, incomplete tasks in active projects. DueSoon applies in the final 24 hours before expiry and Overdue from expiry onward. Catch up on the current state after downtime. Recheck eligibility before sending. Enforce a unique (taskId, dueDate, recipientId, kind) record across retries and manual runs.

Publish committed outbox events every five seconds. Dispatch transactional mail promptly through this worker. The 08:00 digest is separate. Channels only wake workers. Persist pending deliveries, deduplicate by event, recipient and channel, and reuse provider idempotency keys where supported. SMTP may redeliver after ambiguous failures. Retry transient failures after 1, 5 and 30 minutes, then dead-letter and alert. Permanent failures go straight to review. Replay with the same key. Never roll back committed business data for delivery failure.

Stage GridFS uploads before publishing metadata. On storage failure return 503 STORAGE_UNAVAILABLE without visible metadata or count changes. Clean failed uploads and retry post-commit deletes. Daily 03:00 garbage collection skips active uploads and rechecks references before deletion. Clean refresh tokens at 02:00 and expire invitations hourly. Use a per-job lease for scheduled and manual runs (409 ALREADY_RUNNING). Record outcomes in jobRuns.

## Acceptance scenarios

- An outside Admin can restore a project but cannot download a file. A Viewer sees the board and gets 403 on move. A foreign task id returns 404 even with a stale version.
- Race two transfers and verify one Owner. Reject deactivating an archived project's Owner. Race accept against revoke and check that only one transition commits.
- Race two creates into one free slot. Expect one success and one WIP_LIMIT. Repeat with enforcement off and expect both to succeed.
- Fail default column creation and verify no project or key remains. Submit the same task version twice and verify the loser receives the winner's state.
- Run the notifier twice on both sides of midnight UTC. Expect one notice per kind per assignee. Fail SMTP and GridFS separately and verify committed mail work survives while incomplete uploads stay invisible.
