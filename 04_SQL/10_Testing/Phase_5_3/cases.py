"""Build traceable constraint probes from the approved table files and fixtures."""

import re
from dataclasses import dataclass
from decimal import Decimal, ROUND_HALF_UP, localcontext
from pathlib import Path

from fixtures import AFTER, BASE_ID, END, FUTURE, LATER, PRIOR, START, STARTED, fixture_rows


ROOT = Path(__file__).resolve().parents[3]
TABLE_FILES = ROOT / "04_SQL" / "02_Tables"
RULES = {
    "regions": "FR-001", "operators": "FR-001", "connector_types": "FR-001",
    "stations": "FR-001", "charging_ports": "FR-001", "users": "FR-002",
    "vehicle_models": "FR-003", "vehicle_model_connectors": "FR-003", "vehicles": "FR-003",
    "vehicle_ownerships": "FR-003", "reservations": "FR-006", "charging_sessions": "FR-004",
    "meter_segments": "FR-005", "session_energy_records": "FR-005",
    "session_energy_assessments": "FR-005", "metering_anomalies": "FR-005",
    "assessment_readings": "FR-005", "assessment_anomalies": "FR-005",
    "tariffs": "FR-007", "tariff_versions": "FR-007", "session_charges": "FR-007",
    "payment_methods": "FR-008", "payments": "FR-008", "refunds": "FR-008",
    "fault_events": "FR-009", "fault_blocks": "FR-009", "maintenance_tasks": "FR-010",
    "technicians": "FR-010", "station_status_history": "FR-012",
    "port_status_history": "FR-012", "audit_logs": "FR-012", "operation_requests": "FR-012",
}


@dataclass(frozen=True)
class ForeignKey:
    name: str
    columns: tuple
    parent: str
    parent_columns: tuple


@dataclass
class Table:
    name: str
    columns: dict
    primary: tuple
    unique: dict
    foreign: list
    checks: dict


def keys(text):
    return tuple(re.findall(r"`(\w+)`", text))


def read_schema():
    schema = {}
    for path in sorted(TABLE_FILES.glob("*.sql")):
        ddl = path.read_text(encoding="utf-8")
        name = re.search(r"CREATE TABLE `voltgrid`\.`(\w+)`", ddl)[1]
        columns = dict(re.findall(r"^    `(\w+)` (.+?)(?:,)?$", ddl, re.M))
        primary = keys(re.search(r"^    PRIMARY KEY (\(.+?\))", ddl, re.M)[1])
        unique = {n: keys(k) for n, k in re.findall(r"^    UNIQUE KEY `(\w+)` (\(.+?\))", ddl, re.M)}
        foreign = [
            ForeignKey(n, keys(k), parent, keys(parts))
            for n, k, parent, parts in re.findall(
                r"^    CONSTRAINT `(\w+)` FOREIGN KEY (\(.+?\))\s+"
                r"REFERENCES `voltgrid`\.`(\w+)` (\(.+?\)) ON DELETE RESTRICT ON UPDATE RESTRICT",
                ddl, re.M,
            )
        ]
        checks = dict(re.findall(r"^    CONSTRAINT `(\w+)` CHECK \((.+)\),?$", ddl, re.M))
        schema[name] = Table(name, columns, primary, unique, foreign, checks)
    expected = (32, 199, 43, 17, 176)
    actual = (len(schema), sum(len(t.columns) for t in schema.values()),
              sum(len(t.foreign) for t in schema.values()), sum(len(t.unique) for t in schema.values()),
              sum(len(t.checks) for t in schema.values()))
    if actual != expected:
        raise ValueError(f"Unexpected approved DDL coverage: {actual}")
    return schema


SCHEMA = read_schema()
FIXTURES = fixture_rows()
for name, table in SCHEMA.items():
    if set(table.columns) != set(FIXTURES[name]):
        raise ValueError(f"Fixture columns for {name}: {set(table.columns) ^ set(FIXTURES[name])}")


def qi(name):
    if not re.fullmatch(r"[a-zA-Z_][a-zA-Z_0-9]*", name):
        raise ValueError(f"Invalid identifier: {name}")
    return f"`{name}`"


def qualified(table):
    return f"`voltgrid`.{qi(table)}"


def literal(value):
    if value is None:
        return "NULL"
    if isinstance(value, (int, Decimal)):
        return str(value)
    if isinstance(value, bytes):
        return f"X'{value.hex()}'"
    if not isinstance(value, str) or any(c in value for c in ("\\", "\x00", "\n", "\r")):
        raise ValueError(f"Unsupported test data: {value!r}")
    return "'" + value.replace("'", "''") + "'"


def insert(table, row):
    return (f"INSERT INTO {qualified(table)} ({', '.join(map(qi, row))}) "
            f"VALUES ({', '.join(map(literal, row.values()))});")


def predicate(table, row):
    return " AND ".join(f"{qi(column)} = {literal(row[column])}" for column in SCHEMA[table].primary)


def update(table, row, mutation):
    assignments = ", ".join(f"{qi(column)} = {literal(value)}" for column, value in mutation.items())
    return f"UPDATE {qualified(table)} SET {assignments} WHERE {predicate(table, row)};"


def fixture_closure(*targets, include_targets=True):
    """Create only the canonical or explicitly supplied rows that the probe needs."""
    statements = []
    seen = {}

    def add(table, row):
        id_tuple = table, tuple(row[k] for k in SCHEMA[table].primary)
        if id_tuple in seen:
            if seen[id_tuple] != row:
                raise ValueError(f"Conflicting fixture for {id_tuple}")
            return
        for fk in SCHEMA[table].foreign:
            values = tuple(row[c] for c in fk.columns)
            if None in values:
                continue
            expected = dict(zip(fk.parent_columns, values))
            base = FIXTURES[fk.parent]
            if any(base[c] != value for c, value in expected.items()):
                # Variant parents are explicitly supplied before their children.
                if not any(name == fk.parent and all(item[c] == v for c, v in expected.items())
                           for (name, _), item in seen.items()):
                    raise ValueError(f"Unprovided parent variant for {fk.name}")
            else:
                add(fk.parent, base)
        seen[id_tuple] = row
        statements.append(insert(table, row))

    for table, row in targets:
        add(table, row)
    if not include_targets:
        statements.pop()
    return tuple(statements)


@dataclass(frozen=True)
class Case:
    id: str
    category: str
    table: str
    target: str
    rule: str
    fixture: tuple
    operation: tuple
    result: tuple = ()
    error: int = 0
    diagnostic: str = ""
    notes: str = ""
    warning: str = ""


def subject_for(table, column=""):
    row = FIXTURES[table].copy()
    if table in {"fault_events", "maintenance_tasks"} and column == "port_id":
        row.update(station_id=None, port_id=FIXTURES["charging_ports"]["port_id"])
    if table == "charging_sessions" and column == "primary_fault_id":
        row.update(primary_fault_id=FIXTURES["fault_events"]["fault_id"], session_state="interrupted")
    return row


def absent(table, column):
    return 65005 if SCHEMA[table].columns[column].startswith("SMALLINT") else BASE_ID+1000


def fk_subject(table, fk):
    row = subject_for(table, fk.columns[-1])
    if table == "charging_sessions" and fk.columns[-1] != "reservation_id":
        row["reservation_id"] = None
    if table == "maintenance_tasks" and fk.columns[-1] != "fault_id":
        row.update(fault_id=None, task_kind="preventive")
    if table == "session_energy_records" and len(fk.columns) == 1:
        row["segment_no"] = None
    if table == "metering_anomalies" and len(fk.columns) == 1:
        row["reading_no"] = None
    return row


def fk_cases():
    for table, meta in SCHEMA.items():
        for fk in meta.foreign:
            child = fk_subject(table, fk)
            column = fk.columns[-1]
            parent = FIXTURES[fk.parent]
            fixture = fixture_closure((table, child))
            parent_fixture = fixture_closure((table, child), include_targets=False)
            target = fk.name
            yield Case("FK-OK-"+target, "FK positive", table, target,
                       "Accept the referenced parent tuple.", parent_fixture, (insert(table, child),))
            missing = {**child, column: absent(table, column)}
            yield Case("FK-MISS-"+target, "FK negative", table, target,
                       "Reject the missing parent" + (" tuple with its leading component present." if len(fk.columns)>1 else "."),
                       parent_fixture, (insert(table, missing),), error=1452, diagnostic=target)
            yield Case("FK-DEL-"+target, "FK restrict delete", table, target,
                       "Reject deleting the referenced fixture parent.", fixture,
                       (f"DELETE FROM {qualified(fk.parent)} WHERE {predicate(fk.parent, parent)};",),
                       error=1451, diagnostic=target)
            parent_column = fk.parent_columns[-1]
            new_value = absent(fk.parent, parent_column)
            if fk.parent == "session_charges":
                # session_charges.session_id also references an assessment.
                session = {**FIXTURES["charging_sessions"], "session_id": new_value, "reservation_id": None}
                assessment = {**FIXTURES["session_energy_assessments"], "session_id": new_value}
                fixture += fixture_closure(("charging_sessions", session), ("session_energy_assessments", assessment))[-2:]
            yield Case("FK-UPD-"+target, "FK restrict update", table, target,
                       "Reject changing a referenced fixture key.", fixture,
                       (update(fk.parent, parent, {parent_column:new_value}),), error=1451, diagnostic=target)
            if "NOT NULL" not in meta.columns[column]:
                optional = {**child, column:None}
                if table in {"fault_events", "maintenance_tasks"} and column in {"station_id","port_id"}:
                    other = "port_id" if column == "station_id" else "station_id"
                    source = "charging_ports" if other == "port_id" else "stations"
                    optional[other] = FIXTURES[source][other]
                if table == "maintenance_tasks" and column == "technician_id":
                    optional.update(task_state="planned", started_at=None, ended_at=None)
                if table == "maintenance_tasks" and column == "fault_id":
                    optional["task_kind"] = "preventive"
                if table == "charging_sessions" and column == "tariff_version_id":
                    optional.update(session_state="initiated", started_at=None, authorized_until=None,
                                    terminal_at=None, meter_identity=None, reservation_id=None)
                yield Case("FK-NULL-"+target, "FK nullable", table, target,
                           "Accept optional FK with a NULL child component.", fixture_closure((table, optional), include_targets=False),
                           (insert(table, optional),))


def key_null_cases():
    for table, meta in SCHEMA.items():
        row = FIXTURES[table]
        setup = fixture_closure((table, row), include_targets=False)
        yield Case("BASE-"+table, "Positive fixture", table, "all physical rules",
                   "Accept a coherent row with all required parents.", setup, (insert(table, row),))
        second = row.copy()
        if meta.unique:
            alternate = next(iter(meta.unique.values()))
            for column in alternate:
                if column in meta.primary:
                    continue
                if isinstance(second[column], int) and table not in {"tariffs", "charging_sessions"}:
                    continue
                if table == "tariffs":
                    operator = {**FIXTURES["operators"], "operator_id":BASE_ID+99, "operator_code":"P53_ALT_OP"}
                    setup += (insert("operators", operator),)
                    second[column] = operator["operator_id"]
                elif table == "charging_sessions":
                    second[column] = None
                elif column in {"valid_from","effective_from"}:
                    second[column] = "2030-01-01 01:00:00.000000"
                elif isinstance(second[column], bytes):
                    second[column] += b"_ALT"
                else:
                    second[column] += "_ALT"
                break
        yield Case("PK-DUP-"+table, "PK duplicate", table, "PRIMARY",
                   "Reject duplicate primary tuple independently of secondary uniqueness.",
                   setup+(insert(table, row),), (insert(table, second),), error=1062, diagnostic="PRIMARY")
        setup = fixture_closure((table, row), include_targets=False)
        for key, cols in meta.unique.items():
            column = next(k for k in meta.primary if k not in cols)
            second = {**row, column: row[column]+10}
            yield Case("UQ-DUP-"+key, "UNIQUE duplicate", table, key,
                       "Reject duplicate secondary unique tuple with a different primary key.",
                       setup+(insert(table,row),), (insert(table,second),), error=1062, diagnostic=key)
        for column, definition in meta.columns.items():
            if "NOT NULL" in definition:
                yield Case(f"NN-{table}-{column}", "NOT NULL", table, column, "Reject explicit NULL.",
                           setup, (insert(table,{**row,column:None}),), error=1048, diagnostic=column)


COMPLEX = {
    "reservations_window": {"booked_until": START},
    "reservations_terminal": {"closed_at": None},
    "fault_events_one_target": {"station_id": None},
    "fault_events_clearance": {"cleared_at": None},
    "maintenance_tasks_one_target": {"station_id": None},
    "maintenance_tasks_planned_interval": {"planned_until": END},
    "maintenance_tasks_corrective_fault": {"fault_id": None},
    "maintenance_tasks_state_times": {"ended_at": None},
    "charging_sessions_precharge": {"session_state":"initiated", "terminal_at":None},
    "charging_sessions_charging_times": {"started_at":"2030-01-02 10:02:00.000000"},
    "charging_sessions_terminal": {"terminal_at":None},
    "charging_sessions_fault_state": {"primary_fault_id":FIXTURES["fault_events"]["fault_id"]},
    "meter_segments_reset_evidence": {"segment_no":2, "evidence_ref":None},
    "session_energy_assessments_accepted_evidence": {"reviewer_ref":None},
    "session_energy_assessments_review_order": {"reviewed_at":START},
    "session_charges_billed_kwh": {"billed_kwh":Decimal("-0.001"),"amount_cny":Decimal("0.00")},
    "session_charges_applied_rate": {"applied_rate":Decimal("-0.0001"),"amount_cny":Decimal("0.00")},
    "session_charges_billed_amount": {"amount_cny":Decimal("1.02")},
    "payments_resolution": {"resolved_at":None},
    "refunds_resolution": {"resolved_at":None},
}


def check_mutation(table, constraint, expression, row):
    name = constraint.removeprefix("ck_")
    if name in COMPLEX:
        return COMPLEX[name]
    column = name.removeprefix(table+"_")
    if column == "ordered_interval":
        left, right = keys(expression)[0], keys(expression)[-1]
        return {left:row[right]}
    if column not in row:
        raise ValueError(f"No probe for {constraint}: {expression}")
    if "REGEXP_LIKE" in expression:
        return {column:"P53-invalid"}
    if re.search(r"\b(?:CHAR_)?LENGTH\(", expression):
        return {column:b"" if isinstance(row[column],bytes) else ""}
    if expression.startswith("CAST("):
        # PAD SPACE comparisons in companion lifecycle CHECKs still see the valid
        # state. The binary status CHECK rejects the extra byte on its own.
        return {column:row[column]+" "}
    if expression.endswith("IN (0, 1)"):
        return {column:2}
    if expression.endswith(" >= 0"):
        return {column:Decimal("-0.01")}
    if expression.endswith(" > 0"):
        return {column:0}
    raise ValueError(f"No probe for {constraint}: {expression}")


def check_cases():
    for table, meta in SCHEMA.items():
        for name, expression in meta.checks.items():
            row = subject_for(table, name.removeprefix("ck_"+table+"_"))
            targets = [(table,row)]
            if name == "ck_charging_sessions_fault_state":
                targets.insert(0, ("fault_events", FIXTURES["fault_events"]))
            mutation = check_mutation(table,name,expression,row)
            notes = ""
            if any(c in fk.columns and v == 0 for c,v in mutation.items() for fk in meta.foreign):
                notes = "A zero FK value also has no legal parent under the approved positive-key checks. Require the named CHECK error rather than accepting an FK failure."
            if name == "ck_session_charges_amount_cny":
                notes = "A negative amount also disagrees with the billing formula when energy and rate are nonnegative. The amount CHECK is observed by exact name but cannot be isolated with otherwise valid operands."
            yield Case("CK-"+name, "CHECK negative", table, name, expression,
                       fixture_closure(*targets), (update(table,row,mutation),),
                       error=3819, diagnostic=name, notes=notes)


def extra_cases():
    for table in ("fault_events", "maintenance_tasks"):
        row = FIXTURES[table]
        port = FIXTURES["charging_ports"]
        key = f"ck_{table}_one_target"
        yield Case(f"BOUND-{table}-both-targets", "Target boundary", table, key,
                   "Reject both targets even when both referenced rows exist.",
                   fixture_closure(("charging_ports", port), (table, row)),
                   (update(table, row, {"port_id":port["port_id"]}),), error=3819, diagnostic=key)
    region = FIXTURES["regions"]
    for code, change, error in [
        ("MIN-ID", {"region_id":1}, 0),
        ("MAX-ID", {"region_id":4294967295}, 0),
        ("ID-OVERFLOW", {"region_id":4294967296}, 1264),
        ("ID-NEGATIVE", {"region_id":-1}, 1264),
        ("CODE-MAX", {"region_code":"A"*32}, 0),
        ("CODE-TOO-LONG", {"region_code":"A"*33}, 1406),
        ("NAME-MAX", {"name":"V"*96}, 0),
        ("NAME-TOO-LONG", {"name":"V"*97}, 1406),
    ]:
        field = next(iter(change))
        yield Case("BOUND-"+code, "Numeric/text boundary", "regions", field,
                   "Respect the declared identifier or string width.", (),
                   (insert("regions",{**region,**change}),), error=error, diagnostic=field if error else "")
    for table,column in [("regions","name"),("users","registered_at"),("reservations","booked_from")]:
        row = FIXTURES[table].copy()
        setup = fixture_closure((table,row), include_targets=False)
        row.pop(column)
        yield Case(f"MISSING-{table}-{column}", "Required field omitted", table, column,
                   "Require explicit input in strict mode when no default exists.", setup,
                   (insert(table,row),), error=1364, diagnostic=column)
    for table,column,value in [("users","eligibility","active"),("payment_methods","enabled","1"),
                               ("session_charges","rounding_code","HALF_UP_2")]:
        row = FIXTURES[table].copy()
        setup = fixture_closure((table,row), include_targets=False)
        row.pop(column)
        yield Case(f"DEFAULT-{table}-{column}", "Default", table, column, "Apply the declared default.",
                   setup, (insert(table,row),f"SELECT 'MEASURE', {qi(column)} FROM {qualified(table)} WHERE {predicate(table,row)};"), (value,))
    session = {**FIXTURES["charging_sessions"],"reservation_id":None}
    other = {**session,"session_id":session["session_id"]+11, "initiated_at":"2030-01-02 10:35:00.000000",
             "started_at":"2030-01-02 10:35:01.000000","terminal_at":"2030-01-02 10:50:00.000000",
             "authorized_until":"2030-01-02 10:50:00.000000"}
    yield Case("UQ-NULL-FULFILLMENT", "UNIQUE nullable", "charging_sessions", "uq_charging_sessions_reservation_id",
               "Permit multiple NULL fulfillment keys.", fixture_closure(("charging_sessions",session)),
               (insert("charging_sessions",other), f"SELECT 'MEASURE', COUNT(*) FROM {qualified('charging_sessions')} WHERE reservation_id IS NULL;"), ("2",))
    for table,column,value,stored,error,note in [
        ("tariff_versions","rate_cny_per_kwh","0.0000","0.0000",0,"Zero tariff is valid."),
        ("tariff_versions","rate_cny_per_kwh","999999.9999","999999.9999",0,"Maximum DECIMAL(10,4) rate."),
        ("tariff_versions","rate_cny_per_kwh","1000000.0000","",1264,"DECIMAL(10,4) overflow."),
        ("tariff_versions","rate_cny_per_kwh","0.12345","0.1235",0,"MySQL coerces extra rate scale with a diagnostic."),
        ("session_energy_records","cumulative_kwh","0.001","0.001",0,"Minimum positive kWh increment."),
        ("session_energy_records","cumulative_kwh","1.2345","1.235",0,"MySQL coerces extra kWh scale with a diagnostic."),
        ("session_energy_assessments","accepted_kwh","999999999.999","999999999.999",0,"Maximum DECIMAL(12,3) energy."),
        ("session_energy_assessments","accepted_kwh","1000000000.000","",1264,"DECIMAL(12,3) overflow."),
        ("payments","requested_amount","1.005","1.01",0,"MySQL coerces extra monetary scale with a diagnostic."),
        ("payments","requested_amount","1000000000000.00","",1264,"DECIMAL(14,2) overflow."),
    ]:
        row = FIXTURES[table]
        operation = (update(table,row,{column:Decimal(value)}),)
        warning = "1265" if "with a diagnostic" in note else ""
        if not error:
            if warning:
                operation += ("SHOW WARNINGS;",)
            operation += (f"SELECT 'MEASURE', {qi(column)} FROM {qualified(table)} WHERE {predicate(table,row)};",)
        yield Case(f"SCALE-{table}-{value.replace('.','_')}", "Precision", table, column, note,
                   fixture_closure((table,row)), operation, (stored,) if not error else (),
                   error=error, diagnostic=column if error else "", warning=warning)
    charge = FIXTURES["session_charges"]
    yield Case("BOUND-ZERO-CHARGE","Financial boundary","session_charges","ck_session_charges_billed_amount",
               "Allow zero recorded money when the exact rated amount is zero.", fixture_closure(("session_charges",charge)),
               (update("session_charges",charge,dict(applied_rate=Decimal("0.0000"),amount_cny=Decimal("0.00"))),))
    for label, changes, ok in [
        ("DURATION-MIN", {"booked_until":END}, True),
        ("DURATION-MIN-MINUS-1US", {"booked_until":"2030-01-02 10:29:59.999999"}, False),
        ("DURATION-MAX", {"booked_until":"2030-01-02 12:00:00.000000"}, True),
        ("DURATION-MAX-PLUS-1US", {"booked_until":"2030-01-02 12:00:00.000001"}, False),
        ("HORIZON-MAX", {"requested_at":"2029-12-26 10:00:00.000000"}, True),
        ("HORIZON-MAX-PLUS-1US", {"requested_at":"2029-12-26 09:59:59.999999"}, False),
        ("HORIZON-ZERO", {"requested_at":START}, True),
        ("HORIZON-NEGATIVE-1US", {"requested_at":"2030-01-02 10:00:00.000001"}, False),
    ]:
        row = FIXTURES["reservations"]
        key = "ck_reservations_window"
        yield Case("BOUND-"+label,"Temporal boundary","reservations",key,
                   "Compare booking duration and horizon at microsecond precision.",
                   fixture_closure(("reservations",row)), (update("reservations",row,changes),),
                   error=0 if ok else 3819, diagnostic="" if ok else key)


def rounding_cases():
    pairs = [
        ("ordinary","4.375","1.2345"), ("half","1.000","0.0050"),
        ("below-half","1.000","0.0049"), ("above-half","1.000","0.0051"),
        ("energy-tie","1.005","1.0000"), ("scaled-tie","0.125","0.0400"),
        ("zero-tariff","3.125","0.0000"), ("zero-energy","0.000","1.2500"),
        ("larger-energy","1234567.890","2.3456"), ("max-energy-small-rate","999999999.999","0.0001"),
    ]
    for name, energy, rate in pairs:
        with localcontext() as ctx:
            ctx.prec = 40
            product = Decimal(energy)*Decimal(rate)
            expected = product.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
        a = f"CAST({energy} AS DECIMAL(12,3))"
        b = f"CAST({rate} AS DECIMAL(10,4))"
        sql = f"SELECT 'MEASURE', {a}, {b}, {a} * {b}, ROUND({a} * {b}, 2);"
        yield Case("ROUND-"+name, "Monetary parity", "session_charges", "canonical amount formula",
                   "MySQL exact DECIMAL arithmetic agrees with Python Decimal ROUND_HALF_UP.",
                   (), (sql,), (energy,rate,format(product,".7f"),format(expected,".2f")))


def transaction_cases():
    region = FIXTURES["regions"]
    operator = FIXTURES["operators"]
    count = lambda table: f"(SELECT COUNT(*) FROM {qualified(table)} WHERE {predicate(table,FIXTURES[table])})"
    first = insert("regions",region)
    second = insert("operators",operator)
    yield Case("TX-MULTI-ROLLBACK", "Transaction", "regions/operators", "explicit rollback",
               "Both valid writes are visible in-session until rollback.", (),
               (first,second,f"SELECT 'MEASURE', {count('regions')}, {count('operators')};"),("1","1"))
    yield Case("TX-SAVEPOINT", "Transaction", "regions/operators", "rollback to savepoint",
               "Rollback to savepoint removes only later work before final rollback.", (),
               (first,"SAVEPOINT p53_boundary;",second,
                f"SELECT 'MEASURE', {count('regions')}, {count('operators')};",
                "ROLLBACK TO SAVEPOINT p53_boundary;",
                f"SELECT 'MEASURE', {count('regions')}, {count('operators')};"),("1","1","1","0"))
    yield Case("TX-STOP-ON-ERROR", "Transaction negative", "regions/operators", "PRIMARY",
               "A duplicate stops the batch after successful writes. Disconnect rolls the uncommitted fixture back.",
               (first,second), (first,), error=1062, diagnostic="PRIMARY",
               notes="Observe disconnected rollback separately from statement-level rollback semantics.")


def all_cases():
    cases = [*key_null_cases(),*fk_cases(),*check_cases(),*extra_cases(),*rounding_cases(),*transaction_cases()]
    if len({c.id for c in cases}) != len(cases):
        raise ValueError("Duplicate test ID")
    return cases
