# Multi-agent work and context handoffs

Use multiple agents when tasks are independent and parallel work will save time. Keep one lead agent responsible for scope, integration, verification, and the final handoff.

## Split work safely

- Give each agent a bounded task, repository path, and files or behavior in scope.
- Prefer independent reviews, research, or isolated file groups. Do not assign concurrent edits to the same files or shared external state.
- The lead checks repository instructions and `git status` before editing, preserves existing changes, and reviews every agent's result before integrating it.
- Do not delegate publication, deployment, account changes, destructive cleanup, or other owner-controlled actions without explicit authorization.

## Keep context durable

- Treat chat history as temporary. Record lasting project decisions in the closest relevant `AGENTS.md`, README, or focused document.
- Before ending or deleting a session, capture only information that is still useful: current state, files or commits changed, verification performed, unresolved work, and one next action.
- Do not copy secrets, credentials, or large transcript excerpts into project guidance.
- Do not create a handoff document for a completed task unless it adds durable project knowledge.

## Handoff format

Use a short handoff with these fields:

```text
Goal:
Repository / branch / worktree:
Completed:
Changed files or commits:
Verification:
Open items / blocker:
Next action:
```

Mark work as planned, in progress, verified, or blocked. A test, CI result, deployment, and hands-on product check are separate kinds of evidence; report only what was actually observed.
