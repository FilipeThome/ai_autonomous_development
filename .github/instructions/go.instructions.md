---
applyTo: "**/*.go"
---

# Go

Follow `stacks/go/AGENTS.template.md` and `.agents/skills/go-backend/SKILL.md`.

- Keep this code in Go.
- Check every error, wrap with `%w`, and compare with `errors.Is` or `errors.As`.
- `context.Context` is the first parameter and is passed down.
- Every goroutine has an owner and an exit path. HTTP clients and servers set timeouts.
- Run `gofmt`, `go vet ./...`, and `go test -race ./...`.
