# Project specification

## Project identity

| Field | Value |
| --- | --- |
| Project | VoltGrid |
| Official academic title | Design, Implementation and Performance Optimization of a Smart EV Charging Network Management Database Based on MySQL. |
| Project type | University Database Fundamentals and Systems final project |
| Objective | Develop and evaluate a relational database for managing a smart EV charging network |

## Confirmed requirements and constraints

- Use MySQL 8.0 as the target database and Python for data generation, with VS Code, SQLTools and MySQL Workbench in the declared Windows 11 environment. Use Git for version control when repository setup is authorized.
- Cover charging stations and ports, customers and EVs, charging sessions and energy monitoring, reservations, pricing and tariffs, payments, fault detection and maintenance records, and network analytics in the eventual project.
- Include normalization, advanced SQL operations, database performance benchmarking and index optimization.
- Produce an academic report exceeding 3,000 words. Confirm the course's word-count and submission rules against the supplied template before packaging.
- Phase 1 is limited to creating the requested planning structure and files. SQL execution and database changes are prohibited in this phase.

## Detailed design baseline and proposals

- Use one flat CNY per-kWh tariff version effective at actual charging start. Retain it through the session and preserve historical charges. Time-of-use pricing is excluded.
- Use synthetic data to demonstrate occupancy, utilization, energy delivered, revenue, reservation outcomes and maintenance trends. Confirm metric definitions, data volumes and target queries before generating data.
- Represent idempotent payment attempts, definitive failures, reconciliation and full or partial refunds. Preserve issued charges. Refunds lower net revenue without automatically reopening a paid charge.
- Consider views, CTEs and window functions for reporting. Assess normal forms and document any deliberate trade-offs.
- Compare the integrity-index baseline with optional indexes on fixed data. The benchmark plan includes reproducible workloads and a proposed 10% practical improvement threshold. Confirm feasibility and measurement setup before experiments.
- The [requirements map](../03_Database_Design/REQUIREMENTS_TRACEABILITY.md) records approved operating policies and remaining design choices.
