---
name: rust-development
description: Use for Rust implementation, Cargo workspaces, ownership or lifetime errors, feature selection, tests and Clippy diagnostics. Skip non-Rust tasks in mixed repos.
---

# Rust development

1. Locate the owning crate and workspace. Read the relevant Cargo.toml, inherited settings, rust-toolchain file, Cargo config and CI. Respect the edition, minimum supported Rust version, platform, features and lockfile policy. For a new crate choose the simplest layout that meets the brief.
2. Reproduce the smallest failing case. Read the first compiler diagnostic and trace ownership across the affected API. Prefer borrowing where it clarifies ownership. Justify new clones, shared state, allocation or dependencies with a concrete need.
3. Keep public behavior, error types and async runtime consistent with the crate. Handle expected failures explicitly. Keep unsafe code local, explain its safety invariants and test the boundary.
4. Follow project checks. In a workspace start with the affected package, for example `cargo check -p <package>` and `cargo test -p <package>`. Check formatting with `cargo fmt --check` and run the relevant Clippy target when supported. Match CI features, target and lockfile flags. Test mutually exclusive features separately.
5. Widen checks when a shared API changes. Inspect the final diff for unexpected lockfile or formatting changes. Report which targets and features ran and any gaps.
