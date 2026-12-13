# VoltGrid project specification

**Design, Implementation and Performance Optimization of a Smart EV Charging Network Management Database Based on MySQL**

Database Fundamentals and Systems · [FETH AYOUB and SOYKOT AFRAJUR RAHMAN](../CONTRIBUTORS.md)

## What the database must answer

- Who can reserve a port, and what happens if two drivers request it at the same time?
- Which vehicle, ownership period, meter readings and price explain a particular charge?
- How much revenue was issued, collected and refunded?
- Which stations need maintenance, and how do faults affect charging?
- Which queries benefit from an index as the number of sessions grows?

## Design decisions

We use MySQL 8.0 with InnoDB. The [32 tables](../03_Database_Design/LOGICAL_DATABASE_SCHEMA.md) separate equipment, customers, reservations, charging, metering, billing and maintenance. Ownership and tariff histories let us explain an earlier session after the vehicle changes hands or the price changes.

A session keeps the tariff version effective when charging starts. Energy and money use decimal arithmetic. Each session can have one issued charge, several payment attempts and refunds against a successful payment. The project models these operations with synthetic records. It does not contact a payment provider.

## How we evaluate it

The [requirements map](../03_Database_Design/REQUIREMENTS_TRACEABILITY.md) connects business rules to tests. We check constraints on an empty schema, run two customers against the same port and reconcile the loaded data. We compare query plans and timings at 10,000, 50,000 and 100,000 sessions. [Results](../VERIFICATION.md) · [Course SQL file](../04_SQL/12_Export/README.md)
