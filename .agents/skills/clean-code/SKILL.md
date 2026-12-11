---
name: clean-code
description: Robert C. Martin's (Uncle Bob) practices - SOLID, Clean Code, Clean Architecture's dependency rule, component principles, and TDD - mapped to Kotlin, Java, and React. Pairs with ub-mode, which says how to sequence a change; this skill says what good code looks like. Use in every implement gate, in the architecture gate for module and component boundaries, and in review.
disable-model-invocation: true
---

# Clean code

`ub-mode` is the workflow (First Make it Work, Then Make it Right, Practice). This skill is the standard the code is held to. Both apply to every code change. The full catalog of principles with IDs, roles, and tensions (DRY, KISS, YAGNI, Law of Demeter, GRASP, CUPID, and more) is `.agents/skills/engineering-principles/SKILL.md`.

## SOLID

| Principle | Rule | Kotlin and Java | React |
| --- | --- | --- | --- |
| Single Responsibility | A module has one reason to change: one actor it serves | Split a class when two stakeholders would ask for different changes | One component renders one concern; move data fetching to a hook |
| Open/Closed | Add behavior by adding code, not by editing stable code | Sealed hierarchies, strategies injected by DI, extension functions | Composition and props; new variants as new components |
| Liskov Substitution | A subtype keeps every promise of its base type | No overrides that throw `UnsupportedOperationException` or narrow inputs | A wrapper component accepts the full props of what it wraps |
| Interface Segregation | Clients depend only on what they call | Small, client-owned ports (`LoadOrder`, `SaveOrder`) over one fat interface | Narrow props; do not pass a whole store object down |
| Dependency Inversion | Policy does not depend on detail; both depend on abstractions the policy owns | Domain owns the port, infrastructure implements it; constructor injection | Components depend on hooks or context interfaces, not on `fetch` directly |

## Clean Architecture

- **Dependency rule**: source code dependencies point inward. Entities know nothing of use cases; use cases know nothing of controllers, databases, or frameworks.
- Rings: entities (enterprise rules), use cases (application rules), interface adapters (controllers, presenters, gateways), frameworks and drivers (web, database, UI).
- Data that crosses a boundary is a simple structure owned by the inner side. Do not pass entities or JPA rows out of the core.
- **Screaming architecture**: the top-level folders say what the system does (`billing`, `orders`), not which framework it uses.
- **Humble object**: keep the hard-to-test edge (UI, controller, scheduler) so thin it needs no test.
- The framework is a detail. Keep Spring annotations and React out of business rules.
- This repository's JVM split (`domain`, `application`, `infrastructure`, `api`) is this architecture.

## Component principles

- Cohesion: **REP** (release together what is reused together), **CCP** (group what changes together for the same reason), **CRP** (do not force users to depend on what they do not use).
- Coupling: **ADP** (no cycles between modules), **SDP** (depend toward stability), **SAP** (stable modules are abstract).
- In Gradle or Maven, a cycle between modules is a blocker. In TypeScript, a cycle between feature folders is a blocker.

## Clean Code

### Names
- Reveal intent; a name that needs a comment is the wrong name.
- Classes are nouns, functions are verbs, booleans read as questions (`isActive`, `hasAccess`).
- One word per concept across the codebase; use the domain glossary.

### Functions
- Small, doing one thing at one level of abstraction.
- Few arguments; group related ones into a value object. No boolean flag arguments: split the function.
- **Command-query separation**: a function either changes state or returns a value, not both.
- No hidden side effects. A function named `check` does not save.
- Prefer exhaustive `when`/`switch` on sealed types over open conditionals.

### Comments
- Explain why, never what. Delete commented-out code and redundant comments.
- Public API documentation (KDoc, Javadoc, TSDoc) is fine where callers need it.

### Errors
- Expected failures are types (sealed results); unexpected ones are exceptions translated once at the boundary.
- Do not return or pass `null` to signal an error. In Kotlin, nullable types model absence, not failure.
- Write the failure tests first.

### Formatting and structure
- Use the formatter the repository runs (ktlint, Spotless, Prettier). Do not argue with it.
- Newspaper order: high-level first, details below. Related code stays close.
- **Law of Demeter**: talk to friends, not strangers. `order.customer.address.city` chains are a smell.

### Boundaries
- Wrap third-party APIs behind your own interface so their changes stay at one place.
- Learning tests pin how a library behaves before you depend on it.

## Tests

- **Three laws of TDD**: no production code without a failing test; only enough test to fail; only enough code to pass.
- **F.I.R.S.T.**: fast, independent, repeatable, self-validating, timely.
- One concept per test. Tests are production code: same naming and refactoring standards.
- Test behavior through the public surface, not private methods.

## Professional practice

- **Boy Scout rule**: leave the code you touch a little cleaner, inside the files your slice owns and without mixing a refactor into a behavior change in one commit.
- Say no to an estimate or shortcut that would ship broken code; say what it would take instead.
- Keep the build green. A red build is the first thing to fix.

## Smells that block the implement gate

- A function over about 30 lines or more than one level of abstraction, unless a pure data table.
- A class with two reasons to change.
- A boolean flag argument, an output argument, or a function that both mutates and returns.
- A dependency from domain to framework, or a module cycle.
- `!!`, an empty `catch`, or an ignored `Result`.
- Duplicated logic that must change together.

## Sources

*Clean Code* (2008), *The Clean Coder* (2011), *Clean Architecture* (2017), *Agile Software Development, Principles, Patterns, and Practices* (2002), and *Clean Craftsmanship* (2021), all by Robert C. Martin; *Refactoring* (Fowler); *Working Effectively with Legacy Code* (Feathers).
