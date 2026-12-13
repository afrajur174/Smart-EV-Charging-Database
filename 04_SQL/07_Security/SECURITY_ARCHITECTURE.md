# VoltGrid runtime security architecture

The 22 Phase 5.4 routines remain INVOKER with their current definer. Runtime roles receive execution rights on a separate allowlist of SQL SECURITY DEFINER entry points. A locked local account, `vg55_owner@localhost`, owns the entry points, analyst and auditor views, and history triggers. It receives direct, table-specific dependencies and exact routine EXECUTE. It has no DELETE, grant option or account-management privileges. Its login stays locked, and it receives no runtime role. The entry points use fixed typed SQL statements to call the existing procedures in the definer's effective security context. [Runtime role grants](040_grant_runtime_roles.sql) · [MySQL stored-object security](https://dev.mysql.com/doc/refman/8.0/en/stored-objects-security.html)

## Identity and scope

The local runtime model has one authenticated principal for each operational responsibility, plus two pilot customers and a pilot technician. The wrappers take no caller-supplied actor ID or role. The allowlisted direct login is determined with USER(). Inside a definer object CURRENT_USER() reports the definer and serves no actor-attribution purpose. The identity helper requires a named loopback connection and rejects proxy sessions. The administrator preflight checks for unexpected accounts, anonymous login paths and configured proxy mappings. Runtime accounts are named localhost accounts and require TLS. The existing CLI already negotiated TLS 1.3. [MySQL account attribution](https://dev.mysql.com/doc/refman/8.0/en/account-activity-auditing.html)

- The booking gateway maps `vg55_customer` to `VG55_CUSTOMER` and `vg55_customer_b` to `VG55_CUSTOMER_B`. It reads the login from the session. Each customer can list, create and cancel their own reservations. Only the original customer can initiate charging. The second login has exactly two procedure grants.
- The technician principal maps to `technicians.technician_code = 'VG55_TECHNICIAN'` and may act only on assigned tasks. A runtime administrator may plan and assign, and explicitly clears fault-associated return to service. Standalone verified preventive completion retains its existing behavior.
- Network and finance services use their own authenticated database principals. The gateway supplies the original procedure's approved `system` actor type and a stable database-account reference. Administrative wrappers supply `administrator` and that account's reference. The ops account cannot select manual assessment or clear faults. The finance account cannot act as an administrator for stale reconciliation.
- Each mutation gateway prefixes the binary client key with the authenticated account name. The operation and prefixed key define the stored scope. The operator start wrapper reconstructs the original pilot customer's scoped initiation key; the unchanged charging routine verifies it against the session and reservation.
- The analyst view exposes counts and rated capacity grouped by region. The auditor view exposes only the approved audit fields and renders opaque binary references in hex. Each role can select just its own view. Analytics and auditor roles have zero base-table rights.

The pilot uses fixed account bindings. The [test fixture](../10_Testing/runtime_fixture.sql) supplies the two customer codes only in the temporary test database. These accounts do not represent all 5,000 synthetic customers. Database administrators and the developer are trusted.

## Fresh installation

After installing the tables and procedures on a new dedicated instance, select `voltgrid` and run the following as administrator. Use the MySQL batch client with UTF-8 and UTC. Stop on any error.

1. Review [001](001_admin_preflight.sql) for existing accounts, proxy mappings or objects. Start with a clean instance.
2. Run [010](010_create_locked_principals.sql), [020](020_grant_definer_dependencies.sql), [030](030_create_runtime_gateways.sql) and [040](040_grant_runtime_roles.sql) in order.
3. Run [065](065_materialize_analyst_inventory.sql) and [075](075_analyst_view_role.sql). The locked owner uses a default role for its existing inventory reads. The analyst can select only the regional view. The optional procedure in 070 is separate.
4. Install both [trigger files](../05_Triggers) in filename order. Review [060](060_verify_admin_inventory.sql) with the standard developer account present. Keep all project logins locked.
5. Use the [runtime test](../../VERIFICATION.md#two-customers-one-port) for live sessions. It assigns temporary passwords and unlocks the eight logins only on its own server. It runs [090](090_lock_runtime_logins.sql) before shutdown and checks the account locks.
