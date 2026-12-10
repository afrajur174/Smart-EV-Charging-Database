"""Generate linked VoltGrid records for a fictional, fixed-year network."""

from collections import defaultdict
from datetime import datetime, timedelta
from decimal import Decimal, ROUND_DOWN, ROUND_HALF_UP
from hashlib import sha256
from random import Random


MONEY = Decimal("0.01")
KWH = Decimal("0.001")
PORT_CLASSES = (2, 3, 4, 6)
HOURS = (6, 8, 10, 12, 14, 16, 18, 20, 22)


def minutes(value):
    return timedelta(minutes=value)


class Network:
    def __init__(self, config, emit):
        self.config = config
        self.emit = emit
        self.random = Random(config["seed"])
        self.start = datetime.fromisoformat(config["local_start"]) - timedelta(hours=8)
        self.end = self.start + timedelta(days=config["days"])
        self.transfer = self.start + timedelta(days=182)
        self.registered = self.start - timedelta(days=180)
        self.ports = {}
        self.regional_ports = defaultdict(list)
        self.vehicles = {}
        self.occupied_vehicle = set()
        self.occupied_port = set()
        self.capacity = {}
        self.limits = {}
        self.tariff_rates = {}
        self.technicians = []
        self.event_id = self.fault_id = self.reservation_id = self.payment_id = self.refund_id = 0

    def event(self, target, ref, action, at, actor="system", actor_ref="SIM_SYSTEM", result="OK"):
        self.event_id += 1
        key = f"SIM:{self.event_id:09}"
        digest = sha256(f"{key}|{target}|{ref}|{action}|{result}".encode()).digest()
        self.emit("audit_logs", self.event_id, actor, str(actor_ref), f"Synthetic {actor}",
                  target, str(ref), action, at, at + minutes(1), key, f"Synthetic {action.lower()}")
        self.emit("operation_requests", f"SIM_{action}", key, digest, result, str(ref), at)

    def masters(self):
        emit, rng, cfg = self.emit, self.random, self.config
        emit("operators", 1, "SIM_VG", "Fictional VoltGrid Operator")
        for i, (code, mode) in enumerate((("AC", "ac"), ("DC_A", "dc"), ("DC_B", "dc")), 1):
            emit("connector_types", i, code, mode, f"Synthetic {code}")
            emit("tariffs", i, 1, i, f"Synthetic {code} tariff")
            edges = [0, 90, 181, 273]
            for quarter, offset in enumerate(edges):
                at = self.start + timedelta(days=offset)
                end = self.start + timedelta(days=edges[quarter + 1]) if quarter < 3 else None
                rate = (Decimal("0.62") + Decimal(i - 1)*Decimal("0.27")
                        + Decimal(("0.00", "0.07", "0.14", "0.09")[quarter])).quantize(Decimal("0.0001"))
                version = 4*(i-1) + quarter + 1
                emit("tariff_versions", version, i, at, end, at - timedelta(days=3), rate)
                self.tariff_rates[version] = rate
                self.event("TARIFF", version, "TARIFF_PUBLISH", at - timedelta(days=3), "administrator", "SIM_PRICING")
        for i, code in enumerate(("WALLET", "NETWORK_CARD", "INVOICE"), 1):
            emit("payment_methods", i, code, f"Simulated {code}", 1)
        for model in range(1, 31):
            capacity = Decimal(36 + model*2)
            self.capacity[model] = capacity
            emit("vehicle_models", model, f"SIM_M{model:02}", f"Fictional EV Model {model:02}", capacity)
            main = (model-1)%3 + 1
            supported = [main] if model <= 15 else [main, main%3+1]
            for connector in supported:
                limit = Decimal(rng.choice((7, 11, 22) if connector == 1 else (50, 75, 100, 120)))
                emit("vehicle_model_connectors", model, connector, limit)
                self.limits[model, connector] = limit
        for uid in range(1, cfg["users"]+1):
            emit("users", uid, f"SIM_U{uid:05}", f"Synthetic Customer {uid:05}",
                 "deactivated" if uid > cfg["vehicles"] + cfg["transfers"] and uid%19 == 0 else "active", self.registered)
        station = port = tech = 0
        for region, spec in enumerate(cfg["regions"], 1):
            emit("regions", region, spec["code"], spec["name"])
            for size, count in zip(PORT_CLASSES, spec["classes"], strict=True):
                for _ in range(count):
                    station += 1
                    label = ("Neighborhood", "Commuter hub", "Retail site", "Express hub")[PORT_CLASSES.index(size)]
                    emit("stations", station, f"SIM_S{station:03}", region, 1, f"{label} {station:03}",
                         f"Fictional {spec['name']} zone {1+station%12}", self.registered)
                    self.history("station", station, station%4==0)
                    for n in range(size):
                        port += 1
                        connector = (station+n)%3+1
                        power = Decimal(rng.choice((7,11,22) if connector==1 else (50,60,90,120,150)))
                        emit("charging_ports", port, station, f"SIM_P{port:04}", connector, power, self.registered)
                        self.ports[port] = (station, region, connector, power)
                        self.regional_ports[region, connector].extend([port]*(1+station%4))
                        self.history("port", port, port%10<3)
            for _ in range(spec["technicians"]):
                tech += 1
                self.technicians.append((tech, region))
                emit("technicians", tech, f"SIM_T{tech:03}", region, f"Synthetic Technician {tech:03}", 1)
        for vid in range(1, cfg["vehicles"]+1):
            region = rng.choices(range(1, 6), weights=(28,24,20,15,13))[0]
            model = rng.randrange(1, 31)
            initial = 1 + (vid-1)*9//10
            successor = cfg["vehicles"] + vid if vid <= cfg["transfers"] else None
            emit("vehicles", vid, f"SIM_EV{vid:05}", model, self.registered)
            emit("vehicle_ownerships", vid, vid, initial, self.registered, self.transfer if successor else None)
            if successor:
                emit("vehicle_ownerships", cfg["vehicles"]+vid, vid, successor, self.transfer, None)
                self.event("OWNERSHIP", cfg["vehicles"]+vid, "OWNERSHIP_TRANSFER", self.transfer, "administrator", "SIM_REGISTRY")
            compatible = tuple(conn for conn in (1,2,3) if (model,conn) in self.limits)
            self.vehicles[vid] = (region, model, initial, successor, compatible)

    def history(self, kind, ident, suspended):
        table = f"{kind}_status_history"
        at = self.start + timedelta(days=(ident*17)%self.config["days"], hours=2)
        resume = at + minutes(45)
        self.emit(table, ident, self.registered, at if suspended else None, "in_service", "Synthetic commissioning")
        if suspended:
            self.emit(table, ident, at, resume, "suspended", "Synthetic off-hours service pause")
            self.emit(table, ident, resume, None, "in_service", "Synthetic service restored")
            self.event(kind.upper(), ident, "ASSET_SUSPEND", at, "administrator", "SIM_NETWORK")
            self.event(kind.upper(), ident, "ASSET_RESTORE", resume, "administrator", "SIM_NETWORK")

    def fault(self, port, detected, cleared, kind):
        self.fault_id += 1
        fault = self.fault_id
        self.emit("fault_events", fault, None, port, detected - minutes(1), detected,
                  kind, "cleared", cleared, "Simulated equipment incident")
        if kind != "nonblocking":
            self.emit("fault_blocks", fault, detected, cleared, kind)
        self.event("FAULT", fault, "FAULT_DETECT", detected)
        self.event("FAULT", fault, "FAULT_CLEAR", cleared, "administrator", "SIM_NETWORK")
        return fault

    def maintenance(self, count):
        used = set()
        for task in range(1, count+1):
            tech, region = self.technicians[(task-1)%len(self.technicians)]
            cycle = (task-1)//len(self.technicians)
            day = (tech*13+cycle*17)%self.config["days"]
            hour = 1+tech%4
            candidates = self.regional_ports[region, 1]
            offset = task*19
            while (port := candidates[offset%len(candidates)], day, hour) in used:
                offset += 1
            used.add((port, day, hour))
            planned = self.start + timedelta(days=day, hours=hour)
            corrective = task%3==0
            began = planned + minutes(2)
            ended = began + minutes(18+task%11)
            canceled = task%29==0 and not corrective
            fault = self.fault(port, planned, ended+minutes(5), "blocking") if corrective else None
            self.emit("maintenance_tasks", task, None, port, tech, fault,
                      "corrective" if corrective else "preventive", "canceled" if canceled else "completed",
                      planned, planned+minutes(45), None if canceled else began, None if canceled else ended,
                      "Synthetic postponement" if canceled else "Synthetic inspection passed")
            self.event("MAINTENANCE", task, "TASK_PLAN", planned-timedelta(days=1), "administrator", "SIM_NETWORK")
            self.event("MAINTENANCE", task, "TASK_CANCEL" if canceled else "TASK_COMPLETE",
                       planned-minutes(10) if canceled else ended, "technician", tech)

    def allocate(self):
        rng = self.random
        cfg = self.config
        for _ in range(100):
            vid = rng.randrange(1, cfg["vehicles"]+1) if rng.random()<.66 else rng.randrange(1, 1+cfg["vehicles"]//3)
            region, model, initial, successor, compatible = self.vehicles[vid]
            day = rng.randrange(cfg["days"])
            weights = (3,9,5,7,6,8,16,19,5) if region!=3 else (2,6,5,11,8,11,15,20,8)
            hour = rng.choices(HOURS, weights=weights)[0]
            slot = day*24+hour
            connector = rng.choice(compatible)
            port = rng.choice(self.regional_ports[region, connector])
            if (vid, slot) not in self.occupied_vehicle and (port, slot) not in self.occupied_port:
                self.occupied_vehicle.add((vid, slot))
                self.occupied_port.add((port, slot))
                start = self.start + timedelta(days=day, hours=hour, minutes=rng.randrange(0,15))
                changed = successor is not None and start >= self.transfer
                return (port, model, vid + cfg["vehicles"] if changed else vid,
                        successor if changed else initial, start, self.transfer if changed else self.registered)
        raise ValueError("Demand capacity exhausted for this configuration.")

    def booking(self, port, owner, customer, booked, valid_from, state, actual_start=None):
        self.reservation_id += 1
        rid = self.reservation_id
        request = max(valid_from, booked - timedelta(hours=self.random.randint(1,60)))
        end = booked + minutes(self.random.choice((60,75,90)))
        closed = {
            "fulfilled": actual_start,
            "expired": booked+minutes(15),
            "rejected": request,
            "canceled": request+(booked-request)/2
        }[state]
        self.emit("reservations", rid, port, owner, request, booked, end, state, closed, f"Synthetic {state}")
        self.event("RESERVATION", rid, "BOOK_DECISION", request, "customer", customer,
                   "REJECTED" if state=="rejected" else "OK")
        if state!="rejected":
            self.event("RESERVATION", rid, "BOOK_"+state.upper(), closed)
        return rid, end

    def session(self, sid):
        rng, emit = self.random, self.emit
        port, model, owner, customer, instant, valid_from = self.allocate()
        meter = f"SIM_METER_{port:04}"
        mode = rng.random()
        state = ("failed" if sid%2 else "canceled") if mode<.02 else "interrupted" if mode<.05 else "completed"
        began = state in ("completed","interrupted")
        init = instant - minutes(0.5)
        if init < valid_from:
            init = valid_from
        self.event("SESSION", sid, "SESSION_INIT", init, "customer", customer)
        if not began:
            end = init + minutes(2 if state=="failed" else 1)
            emit("charging_sessions", sid, port, owner, None, None, None, state, init, None, end, None, None,
                 "Synthetic startup timeout" if state=="failed" else "Synthetic startup cancellation")
            self.event("SESSION", sid, "SESSION_"+state.upper(), end)
            return
        rid = None
        allowed = instant + minutes(60)
        if rng.random()<.31:
            booked = instant - minutes(rng.randrange(0,10))
            rid, allowed = self.booking(port, owner, customer, booked, valid_from, "fulfilled", instant)
        duration = rng.choices((22,30,35,45,55,60), weights=(8,24,16,25,16,11))[0]
        if state=="interrupted":
            duration = rng.randint(17,36)
        end = min(instant+minutes(duration), allowed)
        _, _, connector, rated = self.ports[port]
        day = (instant-self.start).days
        version = 4*(connector-1) + 1 + sum(day>=edge for edge in (90,181,273))
        fault = self.fault(port, end, end+minutes(12), "critical") if state=="interrupted" else None
        emit("charging_sessions", sid, port, owner, rid, version, fault, state, init, instant, end, allowed, meter,
             "Synthetic protective stop" if fault else "Synthetic normal completion")
        self.event("SESSION", sid, "SESSION_START", instant)
        self.event("SESSION", sid, "SESSION_"+state.upper(), end)
        self.meter_and_bill(sid, model, connector, rated, meter, instant, end, version)

    def meter_and_bill(self, sid, model, connector, rated, meter, start, end, version):
        rng, emit = self.random, self.emit
        durations = list(range(15, int((end-start).total_seconds())//60, 15))
        times = [start, *(start+minutes(x) for x in durations if start+minutes(x)<end), end]
        flag = sid%100
        kind = {11:"missing_interior",31:"late_reading",53:"duplicate_conflict",79:"reset"}.get(flag)
        reviewed = kind not in ("missing_interior","reset")
        delayed = kind=="late_reading"
        method = "MANUAL_EVIDENCE" if delayed or kind=="duplicate_conflict" else "METER_DELTA"
        if kind=="missing_interior":
            absent = times.pop(1)
        else:
            absent = None
        emit("meter_segments", sid, 1, start, None)
        if kind=="reset":
            emit("meter_segments", sid, 2, times[1], f"SIM_RESET_{sid}")
        duration_hours = Decimal(int((end-start).total_seconds()))/3600
        ceiling = min(rated, self.limits[model,connector], self.capacity[model]*Decimal("0.76")/duration_hours)
        power = ceiling * Decimal(rng.randint(40,88))/100
        baseline = Decimal(rng.randrange(150,18000)).quantize(KWH)
        last = 0
        latest_receipt = end
        for i, observed in enumerate(times, 1):
            elapsed = Decimal(int((observed-start).total_seconds()))/3600
            segment = 2 if kind=="reset" and i>=2 else 1
            if segment==2:
                elapsed = Decimal(int((observed-times[1]).total_seconds()))/3600
            value = (Decimal(3) if segment==2 else baseline) + (elapsed*power).quantize(KWH, rounding=ROUND_DOWN)
            received = observed + (timedelta(hours=25) if delayed and i==2 else timedelta(seconds=rng.randrange(2,26)))
            latest_receipt = max(latest_receipt,received)
            emit("session_energy_records", sid, i, f"SIM_MR_{sid}_{i}", segment, meter, observed, received, value)
            last = value
        accepted = last-baseline if reviewed else None
        checked = latest_receipt + minutes(4)
        revision = 2 if delayed else 1
        if delayed:
            emit("session_energy_assessments", sid, 1, "under_review", end, None, end+minutes(8), None, "WAIT_LATE_EVIDENCE")
            self.event("ASSESSMENT", f"{sid}/1", "ASSESS_REVIEW", end+minutes(8))
        emit("session_energy_assessments", sid, revision, "accepted" if reviewed else "under_review",
             latest_receipt, accepted, checked, "SIM_REVIEWER" if reviewed else None, method if reviewed else "EVIDENCE_PENDING")
        if kind:
            detected = latest_receipt if delayed else max(end,latest_receipt)
            disposition = "reconciled" if reviewed else "open"
            emit("metering_anomalies", sid, 1, None if absent else 2, kind, 1, absent, detected,
                 disposition, "Synthetic evidence exception")
            emit("assessment_anomalies", sid, revision, 1, disposition, 1)
            self.event("METER", f"{sid}/1", "METER_ANOMALY", detected)
        for i in range(1,len(times)+1):
            role = "start" if i==1 else "end" if i==len(times) else "interior"
            emit("assessment_readings", sid, revision, i, role)
        self.event("METER", sid, "METER_BOUNDARIES", latest_receipt)
        self.event("ASSESSMENT", f"{sid}/{revision}", "ASSESS_ACCEPT" if reviewed else "ASSESS_REVIEW", checked)
        if not reviewed or sid%99==0:
            return
        rate = self.tariff_rates[version]
        total = (accepted*rate).quantize(MONEY, rounding=ROUND_HALF_UP)
        issued = checked+minutes(2)
        emit("session_charges", sid, revision, accepted, rate, "HALF_UP_2", total, issued)
        self.event("CHARGE", sid, "CHARGE_ISSUE", issued)
        if total>0 and sid%53!=0:
            self.finance(sid, issued, total)

    def finance(self, sid, issued, total):
        rng = self.random
        requested = issued + minutes(rng.randrange(3,1440))
        if sid%9==0:
            self.payment(sid, total, requested, "failed")
            requested += minutes(60)
        state = "reconciliation_required" if sid%41==0 else "failed" if sid%67==0 else "succeeded"
        pid, resolved = self.payment(sid, total, requested, state)
        if state=="succeeded" and sid%37==0:
            self.refund_id += 1
            amount = total if sid%5==0 else max(MONEY, (total*Decimal("0.35")).quantize(MONEY, rounding=ROUND_HALF_UP))
            request = resolved + minutes(rng.randrange(60,2880))
            success = self.refund_id%11!=0
            end = request + minutes(rng.randrange(5,40))
            status = "succeeded" if success else "failed"
            self.emit("refunds", self.refund_id, pid, f"SIM_REF_{self.refund_id}", amount,
                      status, request, end, "Synthetic service credit")
            self.event("REFUND", self.refund_id, "REFUND_REQUEST", request)
            self.event("REFUND", self.refund_id, "REFUND_OUTCOME", end, result="OK" if success else "FAILED")

    def payment(self, sid, total, requested, state):
        self.payment_id += 1
        pid = self.payment_id
        resolved = None if state=="reconciliation_required" else requested + minutes(self.random.randint(1,12))
        self.emit("payments", pid, sid, self.random.choices((1,2,3),weights=(65,28,7))[0],
                  f"SIM_PAY_{pid}", total, state, requested, resolved, f"SIM_{state.upper()}")
        self.event("PAYMENT", pid, "PAYMENT_REQUEST", requested)
        self.event("PAYMENT", pid, "PAYMENT_OUTCOME", resolved or requested+minutes(30), result=state.upper())
        return pid, resolved

    def generate(self, count, maintenance):
        self.masters()
        self.maintenance(maintenance)
        for sid in range(1,count+1):
            self.session(sid)
        for i in range(count//10):
            port, _, owner, customer, instant, valid_from = self.allocate()
            self.booking(port, owner, customer, instant, valid_from, ("expired","canceled","rejected")[i%3])
