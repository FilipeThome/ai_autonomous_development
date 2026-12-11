---
applyTo: "**/*.rs"
---

# Rust

Follow `stacks/rust/AGENTS.template.md` and `.agents/skills/rust-backend/SKILL.md`.

- Keep this code in Rust.
- Expected failures return `Result`. No `unwrap` or `expect` on a value from outside the module.
- Borrow before cloning. No `unsafe` without a `// SAFETY:` comment.
- No blocking call on the async runtime and no lock held across `.await`.
- Run `cargo fmt --check`, `cargo clippy -- -D warnings`, and `cargo test`.
