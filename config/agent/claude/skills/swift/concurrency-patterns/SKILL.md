---
name: concurrency-patterns
description: Examples for designing structured task groups, cooperative cancellation, actor reentrancy or callback bridges in Swift. For a specific compiler diagnostic use swift-concurrency.
allowed-tools: [Read, Glob, Grep]
---

# Swift concurrency examples

Use the project's compiler version and isolation settings. Read one relevant example before deciding whether it applies.

| Question | Reference |
| --- | --- |
| Fixed or dynamic parallelism, cancellation, view tasks | [Structured concurrency](structured-concurrency.md) |
| Actor state across suspension points | [Actor isolation](actors-and-isolation.md) |
| Delegate or completion handler bridge | [Continuations](continuations-bridging.md) |
| Staged Swift 6 migration | [Migration](migration-guide.md) |
| Explicit Swift 6.2 feature adoption | [Isolation settings](swift62-concurrency.md) |

Keep tasks scoped to their owner's lifetime. Check cancellation, thrown errors and state changes across each suspension. Resume each checked continuation exactly once. Test the relevant failure path as well as success.
