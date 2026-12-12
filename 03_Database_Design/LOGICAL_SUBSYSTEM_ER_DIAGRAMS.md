# Logical subsystem ER diagrams

Each view shows a subsystem and its relevant parent lookups. Repeated relations provide context for adjoining subsystems. All drawn edges are projections of the [logical schema](LOGICAL_DATABASE_SCHEMA.md), and together the views cover every FK path. Analytics follows the operational and financial facts and adds no base entity. Logical physical choices such as sign, precision and scope are in the [table definitions](../04_SQL/02_Tables).

## Charging infrastructure

```mermaid
erDiagram
    REGIONS ||..o{ STATIONS : via_region_id
    OPERATORS ||..o{ STATIONS : via_operator_id
    STATIONS ||..o{ CHARGING_PORTS : via_station_id
    CONNECTOR_TYPES ||..o{ CHARGING_PORTS : via_connector_type_id
    REGIONS {
        int region_id PK
        varchar region_code UK "AK1"
    }
    OPERATORS {
        int operator_id PK
        varchar operator_code UK "AK1"
    }
    CONNECTOR_TYPES {
        int connector_type_id PK
        varchar connector_code UK "AK1"
    }
    STATIONS {
        int station_id PK
        varchar station_code UK "AK1"
        int region_id FK
        int operator_id FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
```

## Customer and vehicle management

```mermaid
erDiagram
    VEHICLE_MODELS ||..o{ VEHICLE_MODEL_CONNECTORS : via_model_id
    CONNECTOR_TYPES ||..o{ VEHICLE_MODEL_CONNECTORS : via_connector_type_id
    VEHICLE_MODELS ||..o{ VEHICLES : via_model_id
    VEHICLES ||..o{ VEHICLE_OWNERSHIPS : via_vehicle_id
    USERS ||..o{ VEHICLE_OWNERSHIPS : via_user_id
    USERS {
        int user_id PK
        varchar user_code UK "AK1"
    }
    VEHICLE_MODELS {
        int model_id PK
        varchar model_code UK "AK1"
    }
    VEHICLE_MODEL_CONNECTORS {
        int model_id PK, FK
        int connector_type_id PK, FK
    }
    VEHICLES {
        int vehicle_id PK
        varchar vehicle_code UK "AK1"
        int model_id FK
    }
    VEHICLE_OWNERSHIPS {
        int ownership_id PK
        int vehicle_id FK, UK "AK1 tuple"
        int user_id FK
        datetime valid_from UK "AK1 tuple"
    }
    CONNECTOR_TYPES {
        int connector_type_id PK
        varchar connector_code UK "AK1"
    }
```

## Charging operations and evidence

```mermaid
erDiagram
    CHARGING_PORTS ||..o{ CHARGING_SESSIONS : via_port_id
    VEHICLE_OWNERSHIPS ||..o{ CHARGING_SESSIONS : via_ownership_id
    RESERVATIONS |o..o| CHARGING_SESSIONS : via_reservation_id
    TARIFF_VERSIONS |o..o{ CHARGING_SESSIONS : via_tariff_version_id
    FAULT_EVENTS |o..o{ CHARGING_SESSIONS : via_primary_fault_id
    CHARGING_SESSIONS ||..o{ METER_SEGMENTS : via_session_id
    CHARGING_SESSIONS ||..o{ SESSION_ENERGY_RECORDS : via_session_id
    METER_SEGMENTS |o..o{ SESSION_ENERGY_RECORDS : via_session_id_segment_no
    CHARGING_SESSIONS ||..o{ METERING_ANOMALIES : via_session_id
    SESSION_ENERGY_RECORDS |o..o{ METERING_ANOMALIES : via_session_id_reading_no
    CHARGING_SESSIONS ||..o{ SESSION_ENERGY_ASSESSMENTS : via_session_id
    SESSION_ENERGY_ASSESSMENTS ||..o{ ASSESSMENT_READINGS : via_session_id_revision
    SESSION_ENERGY_RECORDS ||..o{ ASSESSMENT_READINGS : via_session_id_reading_no
    SESSION_ENERGY_ASSESSMENTS ||..o{ ASSESSMENT_ANOMALIES : via_session_id_revision
    METERING_ANOMALIES ||..o{ ASSESSMENT_ANOMALIES : via_session_id_anomaly_no
    CHARGING_SESSIONS {
        bigint session_id PK
        int port_id FK
        int ownership_id FK
        bigint reservation_id FK, UK "nullable unique"
        int tariff_version_id FK
        bigint primary_fault_id FK
    }
    METER_SEGMENTS {
        bigint session_id PK, FK
        smallint segment_no PK
    }
    SESSION_ENERGY_RECORDS {
        bigint session_id PK, FK, UK "AK1 tuple"
        int reading_no PK
        varbinary event_token UK "AK1 tuple"
        smallint segment_no FK
    }
    METERING_ANOMALIES {
        bigint session_id PK, FK
        int anomaly_no PK
        int reading_no FK
    }
    SESSION_ENERGY_ASSESSMENTS {
        bigint session_id PK, FK
        int revision PK
    }
    ASSESSMENT_READINGS {
        bigint session_id PK, FK
        int revision PK, FK
        int reading_no PK, FK
    }
    ASSESSMENT_ANOMALIES {
        bigint session_id PK, FK
        int revision PK, FK
        int anomaly_no PK, FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
    VEHICLE_OWNERSHIPS {
        int ownership_id PK
        int vehicle_id FK, UK "AK1 tuple"
        int user_id FK
        datetime valid_from UK "AK1 tuple"
    }
    RESERVATIONS {
        bigint reservation_id PK
        int port_id FK
        int ownership_id FK
    }
    TARIFF_VERSIONS {
        int tariff_version_id PK
        int tariff_id FK, UK "AK1 tuple"
        datetime effective_from UK "AK1 tuple"
    }
    FAULT_EVENTS {
        bigint fault_id PK
        int station_id FK
        int port_id FK
    }
```

## Reservations

```mermaid
erDiagram
    CHARGING_PORTS ||..o{ RESERVATIONS : via_port_id
    VEHICLE_OWNERSHIPS ||..o{ RESERVATIONS : via_ownership_id
    CHARGING_PORTS ||..o{ CHARGING_SESSIONS : via_port_id
    VEHICLE_OWNERSHIPS ||..o{ CHARGING_SESSIONS : via_ownership_id
    RESERVATIONS |o..o| CHARGING_SESSIONS : via_reservation_id
    TARIFF_VERSIONS |o..o{ CHARGING_SESSIONS : via_tariff_version_id
    FAULT_EVENTS |o..o{ CHARGING_SESSIONS : via_primary_fault_id
    RESERVATIONS {
        bigint reservation_id PK
        int port_id FK
        int ownership_id FK
    }
    CHARGING_SESSIONS {
        bigint session_id PK
        int port_id FK
        int ownership_id FK
        bigint reservation_id FK, UK "nullable unique"
        int tariff_version_id FK
        bigint primary_fault_id FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
    VEHICLE_OWNERSHIPS {
        int ownership_id PK
        int vehicle_id FK, UK "AK1 tuple"
        int user_id FK
        datetime valid_from UK "AK1 tuple"
    }
    TARIFF_VERSIONS {
        int tariff_version_id PK
        int tariff_id FK, UK "AK1 tuple"
        datetime effective_from UK "AK1 tuple"
    }
    FAULT_EVENTS {
        bigint fault_id PK
        int station_id FK
        int port_id FK
    }
```

## Billing and payments

```mermaid
erDiagram
    OPERATORS ||..o{ TARIFFS : via_operator_id
    CONNECTOR_TYPES ||..o{ TARIFFS : via_connector_type_id
    TARIFFS ||..o{ TARIFF_VERSIONS : via_tariff_id
    SESSION_ENERGY_ASSESSMENTS ||..o| SESSION_CHARGES : via_session_id_assessment_revision
    SESSION_CHARGES ||..o{ PAYMENTS : via_charge_session_id
    PAYMENT_METHODS ||..o{ PAYMENTS : via_method_id
    PAYMENTS ||..o{ REFUNDS : via_payment_id
    TARIFFS {
        int tariff_id PK
        int operator_id FK, UK "AK1 tuple"
        int connector_type_id FK, UK "AK1 tuple"
    }
    TARIFF_VERSIONS {
        int tariff_version_id PK
        int tariff_id FK, UK "AK1 tuple"
        datetime effective_from UK "AK1 tuple"
    }
    SESSION_CHARGES {
        bigint session_id PK, FK
        int assessment_revision FK
    }
    PAYMENT_METHODS {
        int method_id PK
        varchar method_code UK "AK1"
    }
    PAYMENTS {
        bigint payment_id PK
        bigint charge_session_id FK
        int method_id FK
        varbinary attempt_key UK "AK1"
    }
    REFUNDS {
        bigint refund_id PK
        bigint payment_id FK
        varbinary refund_key UK "AK1"
    }
    OPERATORS {
        int operator_id PK
        varchar operator_code UK "AK1"
    }
    CONNECTOR_TYPES {
        int connector_type_id PK
        varchar connector_code UK "AK1"
    }
    SESSION_ENERGY_ASSESSMENTS {
        bigint session_id PK, FK
        int revision PK
    }
```

## Fault and maintenance management

```mermaid
erDiagram
    STATIONS |o..o{ FAULT_EVENTS : via_station_id
    CHARGING_PORTS |o..o{ FAULT_EVENTS : via_port_id
    STATIONS |o..o{ MAINTENANCE_TASKS : via_station_id
    CHARGING_PORTS |o..o{ MAINTENANCE_TASKS : via_port_id
    TECHNICIANS |o..o{ MAINTENANCE_TASKS : via_technician_id
    FAULT_EVENTS |o..o{ MAINTENANCE_TASKS : via_fault_id
    REGIONS ||..o{ TECHNICIANS : via_home_region_id
    FAULT_EVENTS ||..o{ FAULT_BLOCKS : via_fault_id
    FAULT_EVENTS {
        bigint fault_id PK
        int station_id FK
        int port_id FK
    }
    MAINTENANCE_TASKS {
        bigint task_id PK
        int station_id FK
        int port_id FK
        int technician_id FK
        bigint fault_id FK
    }
    TECHNICIANS {
        int technician_id PK
        varchar technician_code UK "AK1"
        int home_region_id FK
    }
    FAULT_BLOCKS {
        bigint fault_id PK, FK
        datetime block_from PK
    }
    STATIONS {
        int station_id PK
        varchar station_code UK "AK1"
        int region_id FK
        int operator_id FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
    REGIONS {
        int region_id PK
        varchar region_code UK "AK1"
    }
```

## Historical records and auditing

```mermaid
erDiagram
    STATIONS ||..o{ STATION_STATUS_HISTORY : via_station_id
    CHARGING_PORTS ||..o{ PORT_STATUS_HISTORY : via_port_id
    VEHICLES ||..o{ VEHICLE_OWNERSHIPS : via_vehicle_id
    USERS ||..o{ VEHICLE_OWNERSHIPS : via_user_id
    TARIFFS ||..o{ TARIFF_VERSIONS : via_tariff_id
    STATION_STATUS_HISTORY {
        int station_id PK, FK
        datetime effective_from PK
    }
    PORT_STATUS_HISTORY {
        int port_id PK, FK
        datetime effective_from PK
    }
    AUDIT_LOGS {
        bigint audit_id PK
        varchar actor_type
        varbinary actor_ref
        varchar target_type
        varbinary target_ref
    }
    OPERATION_REQUESTS {
        varchar operation_code PK
        varbinary request_key PK
        varbinary result_ref
    }
    VEHICLE_OWNERSHIPS {
        int ownership_id PK
        int vehicle_id FK, UK "AK1 tuple"
        int user_id FK
        datetime valid_from UK "AK1 tuple"
    }
    TARIFF_VERSIONS {
        int tariff_version_id PK
        int tariff_id FK, UK "AK1 tuple"
        datetime effective_from UK "AK1 tuple"
    }
    STATIONS {
        int station_id PK
        varchar station_code UK "AK1"
        int region_id FK
        int operator_id FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
    VEHICLES {
        int vehicle_id PK
        varchar vehicle_code UK "AK1"
        int model_id FK
    }
    USERS {
        int user_id PK
        varchar user_code UK "AK1"
    }
    TARIFFS {
        int tariff_id PK
        int operator_id FK, UK "AK1 tuple"
        int connector_type_id FK, UK "AK1 tuple"
    }
```

## Network analytics

```mermaid
erDiagram
    REGIONS ||..o{ STATIONS : via_region_id
    OPERATORS ||..o{ STATIONS : via_operator_id
    STATIONS ||..o{ CHARGING_PORTS : via_station_id
    CONNECTOR_TYPES ||..o{ CHARGING_PORTS : via_connector_type_id
    CHARGING_PORTS ||..o{ CHARGING_SESSIONS : via_port_id
    VEHICLE_OWNERSHIPS ||..o{ CHARGING_SESSIONS : via_ownership_id
    RESERVATIONS |o..o| CHARGING_SESSIONS : via_reservation_id
    TARIFF_VERSIONS |o..o{ CHARGING_SESSIONS : via_tariff_version_id
    FAULT_EVENTS |o..o{ CHARGING_SESSIONS : via_primary_fault_id
    CHARGING_SESSIONS ||..o{ SESSION_ENERGY_ASSESSMENTS : via_session_id
    SESSION_ENERGY_ASSESSMENTS ||..o| SESSION_CHARGES : via_session_id_assessment_revision
    SESSION_CHARGES ||..o{ PAYMENTS : via_charge_session_id
    PAYMENT_METHODS ||..o{ PAYMENTS : via_method_id
    PAYMENTS ||..o{ REFUNDS : via_payment_id
    STATIONS {
        int station_id PK
        varchar station_code UK "AK1"
        int region_id FK
        int operator_id FK
    }
    CHARGING_PORTS {
        int port_id PK
        int station_id FK, UK "AK1 tuple"
        varchar port_code UK "AK1 tuple"
        int connector_type_id FK
    }
    CHARGING_SESSIONS {
        bigint session_id PK
        int port_id FK
        int ownership_id FK
        bigint reservation_id FK, UK "nullable unique"
        int tariff_version_id FK
        bigint primary_fault_id FK
    }
    SESSION_ENERGY_ASSESSMENTS {
        bigint session_id PK, FK
        int revision PK
    }
    SESSION_CHARGES {
        bigint session_id PK, FK
        int assessment_revision FK
    }
    PAYMENTS {
        bigint payment_id PK
        bigint charge_session_id FK
        int method_id FK
        varbinary attempt_key UK "AK1"
    }
    REFUNDS {
        bigint refund_id PK
        bigint payment_id FK
        varbinary refund_key UK "AK1"
    }
    REGIONS {
        int region_id PK
        varchar region_code UK "AK1"
    }
    OPERATORS {
        int operator_id PK
        varchar operator_code UK "AK1"
    }
    CONNECTOR_TYPES {
        int connector_type_id PK
        varchar connector_code UK "AK1"
    }
    VEHICLE_OWNERSHIPS {
        int ownership_id PK
        int vehicle_id FK, UK "AK1 tuple"
        int user_id FK
        datetime valid_from UK "AK1 tuple"
    }
    RESERVATIONS {
        bigint reservation_id PK
        int port_id FK
        int ownership_id FK
    }
    TARIFF_VERSIONS {
        int tariff_version_id PK
        int tariff_id FK, UK "AK1 tuple"
        datetime effective_from UK "AK1 tuple"
    }
    FAULT_EVENTS {
        bigint fault_id PK
        int station_id FK
        int port_id FK
    }
    PAYMENT_METHODS {
        int method_id PK
        varchar method_code UK "AK1"
    }
```
