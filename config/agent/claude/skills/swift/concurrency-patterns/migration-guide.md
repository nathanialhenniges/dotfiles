# Swift 6 strict concurrency migration

Use this guide for a planned language migration. For a single compiler error, keep the current settings and diagnose the boundary with `swift-concurrency`.

1. Identify the current compiler, language mode, strictness, default isolation and upcoming features for each target. Reproduce the current build before changing settings.
2. Start with a leaf target. In Swift 5 language mode, check the impact of complete concurrency checking using the existing build system. Avoid lowering the target's checking level.
3. Fix unsafe sharing and isolation violations at their source. Verify callers, including tests and imported code. Document any required compatibility boundary.
4. When the target is ready, switch its language mode, then build and test it and its dependents. Follow the [Swift migration guide](https://www.swift.org/migration/documentation/migrationguide/).
5. Evaluate [Swift 6.2 isolation settings](swift62-concurrency.md) separately. Preserve behavior unless changing it is an explicit migration goal.

## Check the boundary

- For shared mutable state, identify the owner. Prefer immutable values where possible. Protect mutations with an existing actor or synchronization mechanism.
- For a callback, verify its isolation contract and what data crosses the boundary. A queue label alone cannot establish actor isolation to the compiler.
- For a protocol requirement, check all conformers and callers before changing its signature or isolation. For example, a synchronous nonisolated requirement cannot assume access to main-actor state.
- For imported code, check the SDK annotations. Require evidence for any safety assertion and document the removal plan for a temporary compatibility workaround. Suppressing a warning leaves the underlying behavior unchanged.
