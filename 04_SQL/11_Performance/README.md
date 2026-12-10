# VoltGrid benchmark execution

Run from the project root against an approved MySQL 8.0.46 target. The native CLI uses the configured developer login path. The Python files run with the standard library except for chart generation, which uses the workstation's installed Pillow package. Use the order below for a fresh reproduction. All three tiers and the final reference deployment already have complete evidence.

```powershell
python.exe -B 04_SQL/11_Performance/benchmark.py 100k
python.exe -B 04_SQL/11_Performance/restore_tier.py 10k
python.exe -B 04_SQL/11_Performance/verify_tier.py 10k
python.exe -B 04_SQL/11_Performance/benchmark.py 10k
python.exe -B 04_SQL/11_Performance/restore_tier.py 50k
python.exe -B 04_SQL/11_Performance/verify_tier.py 50k
python.exe -B 04_SQL/11_Performance/benchmark.py 50k
python.exe -B 04_SQL/11_Performance/optimize.py 10k
python.exe -B 04_SQL/11_Performance/optimize.py 50k
python.exe -B 04_SQL/11_Performance/optimize.py 100k
python.exe -B 04_SQL/11_Performance/write_probe.py I01
python.exe -B 04_SQL/11_Performance/measure_storage.py 10k
python.exe -B 04_SQL/11_Performance/measure_storage.py 50k
python.exe -B 04_SQL/11_Performance/measure_storage.py 100k
python.exe -B 04_SQL/11_Performance/consolidate.py
python.exe -B 04_SQL/11_Performance/verify_reference.py
python.exe -B 04_SQL/11_Performance/apply_final_optimization.py
python.exe -B 04_SQL/11_Performance/render_charts.py
python.exe -B 04_SQL/11_Performance/render_cross_tier.py
```

These commands record new evidence. Preserve a prior run and choose unused evidence paths before repeating it. Existing report paths are preserved by the SQL runners. The optional index experiment requires a matching completed baseline and recreates one candidate at a time as invisible. A separate scoped connection cleans up the exact candidate and checks the baseline definition inventory. The allocation diagnostic refreshes statistics separately from the timed benchmarks. Run it after timing.

For 10k and 50k, use the same driver and workload parameters after preparing isolated schemas. The restore script requires pre-provisioned empty schemas and keeps writes within the chosen benchmark schema. The current physical tiers are already populated. Because the 100k reference now has 78 indexes, exact B0 reproduction needs a separately authorized 77-index target. The supplied driver pins the approved local schema names and server identity. Any equivalent future target requires a reviewed configuration for that target. [Physical tier setup](../../07_Performance_Results/PHYSICAL_TIER_PROPOSAL.md)

Each run supplies individual timings, descriptive summaries, environment and index evidence, result hashes, exact executed SQL and separate plan diagnostics. All report comparisons refer to the native results and the same physical tier. [Baseline report](../../07_Performance_Results/PHASE_8_BASELINE_REPORT.md) [Optimization report](../../07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md)
