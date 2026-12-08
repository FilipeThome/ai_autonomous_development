# Plan: order-create

Base: feature/order-create
Tier: M

## Slice: contract
Agent: kotlin-engineer
Owns: order-api/src/main/kotlin/com/acme/order/port/**, build.gradle.kts, src/main/resources/db/migration/**
Depends: -
Goal: Add the CreateOrder port, its DTOs, the migration, and the dependency.

## Slice: order-service
Agent: kotlin-engineer
Owns: order-core/src/**
Depends: contract
Goal: Implement the CreateOrder use case behind the port.

## Slice: order-web
Agent: react-engineer
Owns: web/src/features/order/**
Depends: contract
Goal: Add the order form that calls the new endpoint.
