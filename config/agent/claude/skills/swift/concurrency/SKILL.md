---
name: swift-concurrency-updates
description: Use for an explicit Swift 6.2 or newer migration involving default actor isolation, nonisolated async execution or isolated conformances. Skip routine diagnostics and older compilers.
allowed-tools: [Read, Glob, Grep]
---

# Swift 6.2 concurrency settings

Read [the settings guide](../concurrency-patterns/swift62-concurrency.md) and the target's effective build settings. Compare the current behavior with the proposed one. Check callers in other modules and the oldest supported compiler before adopting a change.

For a local actor or Sendable diagnostic, use `swift-concurrency` and preserve the project's current isolation policy.
