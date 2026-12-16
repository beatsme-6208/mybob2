# Reason Table Maintenance
## Entity Relationship Diagram

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM503 -- Reason Table Maintenance

---

## Table of Contents

1. Overview
2. Entity Relationship Diagram
3. Entity Descriptions
4. Relationship Descriptions
5. Field Reference -- ReasonTable (SGMRSN)
6. Field Reference -- SchoolUserAccessLevel (SCHUAL)
7. Database Design Findings
8. Mermaid Diagram Source

---

## 1. Overview

SGM503 maintains a single partitioned reference table (SGMRSN) that is shared across multiple
business processes in the School Administration system. The table is partitioned by field name
(the first key component), and each partition enforces its own numeric range for reason codes.

The module accesses three database files at runtime:

- **ReasonTable (SGMRSN)** -- the primary maintenance file; holds all reason codes and descriptions.
- **SchoolUserAccessLevel (SCHUAL / SCHUALL1)** -- provides the user access level check at startup;
  users below the configured special level are placed in read-only mode.
- **SystemControl (MENUCTL)** -- provides the school name for the screen header; has no relational
  link to the other files.

The SIDVRS partition of SGMRSN is never maintained directly. Instead, it is kept in sync by the
application whenever a record is saved to any of the five source partitions (SSAJRC, SMTRSN,
SWFRSN, SWARSN, SPGWRS). This synchronisation is entirely application-level -- no database
constraint or trigger enforces it.

---

## 2. Entity Relationship Diagram

![ERD](diagrams/fig4_erd.jpg)

```mermaid
erDiagram
    ReasonTable {
        string FieldName PK
        int ReasonCode PK
        string Description
        string DefaultFlag
    }
    SchoolUserAccessLevel {
        int UserNumber PK
        int AccessLevel
        string UserName
    }
    SystemControl {
        int Key PK
        string SchoolName
        string ScreenId
    }
    ReasonTable ||--o{ ReasonTable : "SIDVRS mirrors source partitions"
    SchoolUserAccessLevel ||--o{ ReasonTable : "controls read-only access"
```

---

## 3. Entity Descriptions

| Entity | Physical File | Logical File | Description | Access in SGM503 |
|---|---|---|---|---|
| ReasonTable | SGMRSN | -- | Partitioned reason code table; first key component is the partition name (FieldName), second is the numeric reason code. Each partition has an enforced numeric range. | UPDATE / WRITE / DELETE via RPG; CHAIN + SETLL + READE for browse |
| SchoolUserAccessLevel | SCHUAL | SCHUALL1 | School user master -- stores access level per user number. Logical SCHUALL1 is keyed by user number. | CHAIN at startup only (read user access level) |
| SystemControl | MENUCTL | -- | Single-row control file that holds the school name and screen identifier for display headers. | CHAIN key=1 at startup only |

---

## 4. Relationship Descriptions

### R-001: ReasonTable Self-Reference -- SIDVRS Partition Mirrors Source Partitions

**Type:** Application-level synchronisation (not a foreign key)
**Source partitions:** SSAJRC, SMTRSN, SWFRSN, SWARSN, SPGWRS
**Target partition:** SIDVRS
**Direction:** Each save to a source partition is automatically mirrored to SIDVRS.
**Logic:**
- After saving a source-partition reason code, the program reads SGMRSN with FieldName = 'SIDVRS'
  and the same ReasonCode.
- If found: update the description in SIDVRS.
- If not found: write a new SIDVRS record.
**Enforcement:** Application-level only. No database trigger or constraint enforces this rule.
**Gap:** Delete synchronisation is incomplete. Setting the delete flag (*IN70) does NOT auto-delete
the corresponding SIDVRS record.

### R-002: SchoolUserAccessLevel to ReasonTable -- Access Level Gate

**Type:** Implicit (application-level authority check)
**Keys involved:** UserNumber (looked up at startup via SCHUALL1)
**Direction:** At startup, the user's access level is retrieved from SCHUALL1. If the level is
below the special level parameter passed by the CL controller, *IN42 is set ON and the user
cannot modify or delete any ReasonTable record.
**Enforcement:** Application-level only. No database constraint. Any SQL INSERT/UPDATE/DELETE
against SGMRSN would bypass this check.

### R-003: SystemControl (Standalone -- No Data Join)

**Type:** Reference only
**Relationship:** MENUCTL is opened, chained once (key=1), then closed at startup. It provides
the school name for the screen header. It has no data relationship to SGMRSN or SCHUAL.

---

## 5. Field Reference -- ReasonTable (SGMRSN)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| Field Name | SRSNAM | 6A | First key component -- partition name. Valid values: SMTRSN, SSAJRC, SWFRSN, SWARSN, SPGWRS, SIDVRS |
| Reason Code | SRSNUM | 3,0 | Second key component -- numeric reason code within partition range |
| Description | SRSDSC | 40A | Plain-text description of the reason |
| Default Flag | SRSDEF | 1A | Y = default reason for partition; P = protected (not deletable); blank = normal |

**Key:** SRSNAM (6A) + SRSNUM (3,0) UNIQUE

**Partition Ranges:**

| Partition (FieldName) | Range | Notes |
|---|---|---|
| SMTRSN | 1 to 49 | Music teacher reason codes |
| SSAJRC | 50 to 99 | Student adjustment reason codes |
| SWFRSN | 100 to 199 | Waiver reason codes |
| SWARSN | 201 to 299 | Warning reason codes (200 excluded March 2007) |
| SPGWRS | 401 to 599 | Programme warning (400 reserved July 2008) |
| SIDVRS | Sync only | No manual add or modify; auto-mirrored from above partitions |

---

## 6. Field Reference -- SchoolUserAccessLevel (SCHUAL / SCHUALL1)

| Business Name | Physical Field | Type | Description |
|---|---|---|---|
| User Number | (key field) | 5,0 | Primary key -- school user number |
| Access Level | SCHALN | 1,0 | Numeric access level; compared to SPELVL at startup |
| (Other fields) | -- | -- | Additional user profile fields; not used by SGM503 |

**Logical SCHUALL1:** Keyed by user number. Provides fast CHAIN lookup at startup.

---

## 7. Database Design Findings

| # | Finding | Severity | Recommendation |
|---|---|---|---|
| F-001 | The SIDVRS partition is maintained entirely by application logic. No database trigger or constraint enforces the synchronisation. If SGM503 crashes mid-save, SGMRSN can hold source-partition records with no corresponding SIDVRS entry. | Medium | Add a database trigger on SGMRSN AFTER INSERT/UPDATE to auto-sync the SIDVRS record, eliminating the application-level sync code. |
| F-002 | Delete synchronisation to SIDVRS is incomplete. When a source-partition reason code is deleted, *IN70 is set but the program does NOT delete the corresponding SIDVRS record. SIDVRS becomes an orphan for that code. | Medium | Complete the delete path: after deleting a source-partition record, attempt to CHAIN SIDVRS with the same code and delete if found. |
| F-003 | The Default Flag uniqueness check reads all SGMRSN records for a given partition to find an existing Y flag. This is a sequential scan per save. For small partitions this is acceptable, but could degrade if partitions grow beyond a few hundred records. | Low | Add a secondary index on SRSNAM + SRSDEF to support efficient lookup of the default record per partition. |
| F-004 | Cmd24 (Delete) label was removed from the DDS SCRN2 in August 2022, but the RPG delete logic is still active. A user who knows the key combination can still delete records despite no visible label. | Medium | Either remove the RPG delete code if deletion is no longer supported, or restore the DDS label to match the actual behaviour. |
| F-005 | SPGWRS code 400 is described as reserved but no CHECK constraint or range validation at the database level prevents a direct SQL INSERT of code 400. | Low | Add a CHECK constraint on SGMRSN: SRSNUM <> 400 WHERE SRSNAM = 'SPGWRS'. |
| F-006 | The SchoolUserAccessLevel check is bypassed entirely by any direct SQL or CL command run against SGMRSN. The read-only protection is application-level only. | Medium | Implement object-level authority (AUT(*EXCLUDE) on SGMRSN with explicit grants) to prevent direct manipulation outside SGM503. |

---

## 8. Mermaid Diagram Source

The ERD diagram (fig4_erd.jpg) was generated from the following Mermaid source:

```mermaid
erDiagram
    ReasonTable {
        string FieldName PK
        int ReasonCode PK
        string Description
        string DefaultFlag
    }
    SchoolUserAccessLevel {
        int UserNumber PK
        int AccessLevel
        string UserName
    }
    SystemControl {
        int Key PK
        string SchoolName
        string ScreenId
    }
    ReasonTable ||--o{ ReasonTable : "SIDVRS mirrors source partitions"
    SchoolUserAccessLevel ||--o{ ReasonTable : "controls read-only access"
```

---

*End of SGM503 ERD Document*
*Generated: December 2026*
