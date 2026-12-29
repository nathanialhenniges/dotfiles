# Swift 6.2 isolation settings

Check the compiler used by CI, the target's language mode, SwiftPM settings and effective Xcode build settings. Check each module separately. The Swift version alone cannot tell you where a function runs.

- **Default isolation.** Inspect `SWIFT_DEFAULT_ACTOR_ISOLATION`, `-default-isolation` or `.defaultIsolation(MainActor.self)`. Without that opt-in, the compiler's default is nonisolated. Explicit annotations and other isolation inference still apply. [SE-0466](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0466-control-default-actor-isolation.md)
- **Async execution.** Check `NonisolatedNonsendingByDefault` separately. When enabled, a plain nonisolated async function inherits caller isolation by default. Earlier behavior uses the generic executor. On a supporting compiler, `@concurrent` requests the generic executor. It does not guarantee a particular thread. [SE-0461](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0461-async-function-isolation.md)
- **Isolated conformances.** Verify the compiler supports the syntax and all uses respect the required actor. A requirement used outside that actor may need a different design. [SE-0470](https://github.com/swiftlang/swift-evolution/blob/main/proposals/0470-isolated-conformances.md)

Keep a local fix local. Change build settings only as part of an intended migration. Rebuild the affected targets and exercise cancellation and UI responsiveness where relevant.
