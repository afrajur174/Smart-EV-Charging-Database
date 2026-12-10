# Physical benchmark isolation

**Provisioned and verified on 2026-12-10 CST.** The owner supplied the successful MySQL Shell result. Read-only `SHOW GRANTS` confirmed the five exact privileges per schema under `voltgrid_dev@localhost`. Both schemas were empty before loading. The developer restored the physical archives and verified final counts, definitions and all 77 indexes. The command below is the preserved bootstrap record for an equivalent fresh setup. [10k validation](tier_restores/10k-verified.json) [50k validation](tier_restores/50k-verified.json)

The developer account has CREATE, REFERENCES, and INDEX only within the reference schema. Creating a separate test schema and extending the account's scope require administrator authority. Temporary tables cannot preserve the foreign keys, and persistent prefixed copies would add 64 tables to the reference schema and pollute its inventory. Separate schemas on this same MySQL server are sufficient. [MySQL foreign-key support](https://dev.mysql.com/doc/refman/8.0/en/create-table-foreign-keys.html)

The owner approved two isolated schemas on the existing instance. One reviewed administrator batch creates the empty schemas and adds five schema-scoped privileges to the existing developer account. The MySQL Shell runner checks the instance, administrator account and absence of schema and grant conflicts before executing the four pinned statements. It then verifies the resulting privileges. If an operation fails, stop and reconcile the actual schema and grant inventory. The batch creates no accounts and changes no settings. [Approved SQL](../04_SQL/11_Performance/01_provision_benchmark_schemas.sql) [MySQL Shell runner](../04_SQL/11_Performance/provision_benchmark_schemas.py)

After provisioning, the developer can restore the verified archives under the same physical table definitions and 77 baseline indexes on the existing server. Each benchmark FK references only its own schema. The experiment copies are substrate for SELECT work and comparative research indexes. Runtime accounts, procedures, audit views and history guards stay on the protected reference schema. Capture their relevant benchmark differences in the methodology.

## Administrator execution after approval

Run the following in PowerShell. Enter the administrator password only at the private MySQL Shell prompt and decline any password-save prompt. Confirm that the run prints `PASS`.

```powershell
mysqlsh --mysql --py --host=127.0.0.1 --port=3306 --user=root --ssl-mode=REQUIRED -p --file 'D:\Smart-EV-Charging-Database\04_SQL\11_Performance\provision_benchmark_schemas.py'
```

The developer then runs these scoped commands after verifying the new schema privileges. Restore and benchmark the tiers sequentially to avoid concurrent experiment load on the shared buffer pool.

```powershell
python.exe -B 04_SQL/11_Performance/restore_tier.py 10k
python.exe -B 04_SQL/11_Performance/verify_tier.py 10k
python.exe -B 04_SQL/11_Performance/benchmark.py 10k
python.exe -B 04_SQL/11_Performance/restore_tier.py 50k
python.exe -B 04_SQL/11_Performance/verify_tier.py 50k
python.exe -B 04_SQL/11_Performance/benchmark.py 50k
```

The restore preflights an empty namespace and compares all 77 index definitions with the 100k B0 snapshot. It then checks the equivalent constraint inventory and audits all 43 FK references for scope. A load stages the verified archive in one transaction and commits only after all 80 validators pass. An interrupted DDL stage needs an inventory check before a new attempt. Preserved schema definitions can be reconciled without touching the reference schema. A verified DML failure should leave the research tables empty after rollback.
