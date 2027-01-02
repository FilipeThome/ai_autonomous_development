# CQRS decision rules

Command Query Responsibility Segregation splits the model that changes state from the model that answers queries. A huge system with high throughput must evaluate it. Size and throughput alone do not approve it: the architect adopts it per module, when the numbers show that one model cannot meet the target.

## When the evaluation is mandatory

Run the decision below when the requirements state any of these. Otherwise keep one model and stop here.

- The system is described as huge, large scale, or high throughput, or it has a throughput or latency target that one database node is not known to meet.
- Reads and writes on the same data need to scale separately.
- Queries join or aggregate across aggregates, or need another kind of store such as search or analytics.
- Heavy queries and transactions contend for the same rows, locks, or connections.

## Numbers the decision needs

Record these in `Requirements`, per module and at peak, with the expected growth:

- Commands per second and queries per second.
- The p99 latency target of each side.
- Data volume, and the shape of the heaviest queries.
- The staleness each query tolerates, in seconds, and the queries that tolerate none.

Measure an existing system. Estimate a new one and mark each number as an estimate. Ask the user when a missing number would change the level. "High throughput" without a number is `changes required`.

## Choose the lowest level that meets the targets

| Level | Shape | Choose when | Cost |
| --- | --- | --- | --- |
| 0. One model | Same model and store for reads and writes | The targets are met after indexes, query tuning, pagination, a cache, or a read replica | None, or the staleness of the cache or replica |
| 1. Split in code | Command handlers use the domain model; query handlers read projections straight from the same database | Read and write shapes diverge, and one database carries the load | Two models in code; reads stay consistent |
| 2. Separate read store | Events or change data capture feed materialized views in a store the read side scales alone | Level 1 cannot meet a measured or estimated target, and the queries tolerate the staleness | Eventual consistency, projection code, lag monitoring, rebuilds |
| 3. Event sourced writes | Level 2 with an event log as the source of truth | The history itself is the product (ledger, compliance replay) | Snapshots, event versioning, and erasure of personal data |

Throughput never justifies level 3 by itself.

## Adopt level 2 only when all are true

- The requirements hold the numbers above, and the decision says which target level 1 misses and why.
- The module is a bounded context with one owner for its data.
- Every query served from the read store has an accepted staleness limit. Checks that protect an invariant use the write side.
- The team can operate the projections: monitor the lag, replay, and rebuild.

If one is false, choose level 1 or 0, and name in `Rejected` the number that would reopen the decision.

## Do not use CQRS when

- The module is CRUD with the same shape for reads and writes.
- The only problem is slow reads that an index, a cache, or a replica fixes.
- The only problem is write throughput. CQRS takes reads off the write store but does not scale the writes. Evaluate partitioning, smaller aggregates, batching, or queue-based load leveling.
- Users must read their own write immediately on every screen, and no write-side read is acceptable.
- The reason is that the whole system should look the same. Each module decides alone.

## Rules once adopted

- A command changes state through one aggregate and one transaction. It returns an identifier, a version, or an error, not a view.
- A query never changes business state, and it skips the domain model.
- Level 1 needs no command bus, broker, or second database.
- At level 2, publish through the transactional outbox or change data capture. Never write to both stores from the application.
- Projections are idempotent, handle events that arrive twice or out of order, and can be rebuilt from a durable source. Name that source.
- Only the projector writes to the read store.
- Define what the user sees while a projection lags: read from the write side, wait for a version, or show a pending state.
- Measure projection lag and alert before it reaches the staleness limit.
- The read store enforces the same authorization and tenant filter as the write side, and the erasure of personal data reaches it.
- Migrate one query at a time: build the view, compare it with the old query, switch, then remove the old path.

## In the decision

Add one line per evaluated module to the lines from [SKILL.md](SKILL.md):

```text
CQRS: <module>: level <0|1|2|3>; peak <commands/s> and <queries/s>; staleness <limit>; <target the lower level misses, or why one model is enough>
```

At level 2 or 3, `Fitness` names a load test at the peak numbers, a test that replays duplicate and reordered events, and a rebuild test. At level 1, it names a check that query handlers do not write and do not depend on the domain model.

## Examples

- An order module with 200 commands/s, 20,000 queries/s over joined data, and 5 seconds of accepted staleness, where a load test shows that replicas miss the p99 target: level 2 for order queries. Payment in the same system stays at level 0.
- A back office with 50 users, described as "must scale": level 0. The numbers do not support a split.
