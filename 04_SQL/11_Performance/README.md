# VoltGrid performance tests

## Try three queries in Workbench

Open [demo.sql](demo.sql) in a new SQL tab on the loaded database. Run the whole file to see which bookings led to charging, how five bills were calculated and how many sessions each date range covers. The queries share a read-only snapshot.

## Does a time index help for longer periods?

We kept the start at midnight on June 15, 2025 (UTC+8) and moved the exclusive end date. The control ignores the time index. The other query lets MySQL choose its plan. Both read the same snapshot of 100,000 sessions. We alternate the order, discard three warm-up rounds and record 30 runs per query and date range. Every run must return the same ordered rows as its control.

On MySQL 8.0.44, the optimizer used the index for all three ranges. The savings fell as the query had to read and group more meter records.

| Range | Sessions matched | Ignore index | Allow index | Lower median server time |
| --- | ---: | ---: | ---: | ---: |
| 1 day | 277 | 26.408 ms | 2.279 ms | 91.37% |
| 7 days | 1,832 | 36.822 ms | 14.447 ms | 60.77% |
| 30 days | 8,179 | 85.277 ms | 66.589 ms | 21.92% |

[Result hashes and medians](windows.csv) · [180 individual timings](windows_raw.csv)

With the 100k manifest and the visible time index in place, use a new output directory. The script saves both plans, all timings, row counts and result hashes.

```sh
python -B 04_SQL/11_Performance/selectivity.py --output ../w05-windows
```

## Why the 50k run missed the target

At 50,000 sessions, both plans started by scanning all 192,006 meter readings. MySQL estimated one row in that table. Allowing the index made little difference (111.759 to 113.349 ms). The deployment script correctly stopped because the improvement was below 10%.

For a separate diagnostic, we refreshed statistics on `charging_sessions` and `session_energy_records` with `ANALYZE TABLE`. We repeated I01 against the same 50k data. MySQL now started with the selected sessions and the median fell from 18.234 to 1.929 ms. The control plan also changed, so compare the two queries within each run. [Both pairs of execution plans](w05_50k.txt)

## Reproduce the full experiment

We used MySQL 8.0.46 for the original run and 8.0.44 for the repeat. The [baseline](../../07_Performance_Results/PHASE_8_BASELINE_REPORT.md) and [optimization results](../../07_Performance_Results/PHASE_9_OPTIMIZATION_REPORT.md) describe the original run.

1. Follow the [restore guide](../../docs/RESTORE.md) through the first 40 queries. Keep the 100k schema at 77 indexes and leave other writers disconnected. Use the native MySQL client with the same identity settings.
2. On that isolated server, prepare empty schemas `voltgrid-bench10k` and `voltgrid-bench50k` with the same character set and collation. The developer needs SELECT, INSERT, CREATE, REFERENCES and INDEX on both. The write test also uses CREATE TEMPORARY TABLES on `voltgrid`.
3. From the project root, set the three paths below. Use your full 647-case test folder and original course template. The verifier checks both files and records whether the DDL came from local tests or the original snapshot. Use a fresh results directory to keep prior measurements intact.

```powershell
$env:VOLTGRID_SCHEMA_RUN = "04_SQL/Execution_Logs/<timestamp>-phase5_3-full"
$env:VOLTGRID_TEMPLATE = "C:/path/to/original-course-template.doc"
$env:VOLTGRID_RESULTS = [IO.Path]::GetFullPath((Join-Path $PWD "../voltgrid-repeat"))
python.exe -B 05_Data/build_dataset.py 10k
python.exe -B 05_Data/build_dataset.py 50k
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
python.exe -B 04_SQL/11_Performance/verify_tier.py 10k --post-experiment
python.exe -B 04_SQL/11_Performance/verify_tier.py 50k --post-experiment
python.exe -B 04_SQL/11_Performance/consolidate.py
python.exe -B 04_SQL/11_Performance/verify_reference.py
python.exe -B 04_SQL/11_Performance/apply_final_optimization.py
```

Run each step only after the previous one succeeds. The final step checks the paired measurements before adding the time index to the 100k database. It requires at least a 10% improvement for both I01/W05 and R03/W10 at every size. Run the 40 queries again in a separate output directory to verify that the answers stayed the same.

For optional charts, run `render_charts.py` and then `render_cross_tier.py` from this folder with the same absolute results path. They require Pillow. The timing scripts use the Python standard library.
