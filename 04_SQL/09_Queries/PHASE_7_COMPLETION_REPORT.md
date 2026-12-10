# VoltGrid Phase 7 advanced SQL and business analytics

**Complete on 2026-12-10 CST.** Forty read-only queries passed validation on the committed 100,000-session tier. The trusted native client preserved all 32 row counts and the 77 baseline integrity indexes. [Query catalog and sample outputs](ANALYTICAL_QUERY_CATALOG.md) [Execution and validation evidence](evidence/analytics_results.json)

Five queries in each of eight categories cover infrastructure, customers and vehicles, reservations, charging, energy, finance, service and cross-domain reporting. Techniques include outer and multiple joins, correlated and independent subqueries, pre-aggregated joins, CTEs, window ranking and running totals, grouped threshold filters and exact CNY reconciliation. Each query has a SQL file, business purpose, source-table list, a validation result, a sample and a full native TSV output.

The regional inventory reconciled 300 stations and 1,000 ports. The charging-to-cash funnel reconciled 100,000 initiations, 98,028 actual starts, 95,106 issued charges and 89,669 successful captures. The monthly cash rollup closed at CNY 1,805,320.14 net after successful refunds. These are results from the synthetic dataset. [Inventory output](evidence/outputs/VG07-01.tsv) [Funnel output](evidence/outputs/VG07-37.tsv) [Cash trend output](evidence/outputs/VG07-30.tsv)

The initial run identified three service queries that joined an optional direct station reference and therefore omitted port-scoped faults. The final queries resolve the station via the affected port where needed. The three corrected results pass independent reconciliation. [Initial diagnostic run](evidence/analytics_initial_validation.json)

Reproduce from the project root with `python.exe -B 04_SQL/09_Queries/run_analytics.py` on the verified reference dataset. The runner accepts the original baseline and the final authorized configuration with the metering index. The catalog run is read-only. Its per-query wall times include native client setup. The Phase 8 harness measures the formal workloads separately.

The approved restricted analyst limitation remains recorded. The 40 queries exercised the trusted developer workflow.
