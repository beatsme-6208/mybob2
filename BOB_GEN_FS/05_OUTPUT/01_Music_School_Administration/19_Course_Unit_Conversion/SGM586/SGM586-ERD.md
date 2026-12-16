# Course Unit Conversion Master Maintenance
## Entity Relationship Document (ERD)

**Module:** Course Unit Conversion Master Maintenance
**Primary Program:** SGM586CL / SGM586
**CSV S No:** 19
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The central entity is the Course Unit Conversion record (physical file: SGMCCV). Each record maps a source course unit number to a target course unit number. Both numbers are validated against the Course Unit Master (SGMCCU and its logical SGMCCUL1). The User Access entity (SCHUSR) is used for audit name resolution.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    CourseUnitConversion {
        int SourceCourseUnitNumber PK
        int TargetCourseUnitNumber PK
        date CreatedDate
        date UpdatedDate
        int UpdatedByUser
    }

    CourseUnitMaster {
        int CourseUnitNumber PK
        string ShortName
        string Description
    }

    SchoolUserAccess {
        int UserNumber PK
        string UserName
    }

    CourseUnitConversion }o--|| CourseUnitMaster : sourceUnit
    CourseUnitConversion }o--|| CourseUnitMaster : targetUnit
    SchoolUserAccess ||--o{ CourseUnitConversion : auditName
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- Course Unit Conversion with Course Unit Master and audit entities.*

---

## 3. Entity Descriptions

### 3.1 Course Unit Conversion (physical file: SGMCCV)

**Business Purpose:** Stores the progression mapping between course units. Each record defines the unit a student should move to after completing the source unit.

| Business Name | Type | Notes |
|---|---|---|
| Source Course Unit Number | 6-digit number | Part of composite primary key |
| Target Course Unit Number | 6-digit number | Part of composite primary key (the 'convert to' unit) |
| Audit fields | Date/Time/User | Created and last-updated date, time, user |

**Key:** Source Unit Number + Target Unit Number (composite)

---

### 3.2 Course Unit Master (physical file: SGMCCU, logical: SGMCCUL1)

**Business Purpose:** Provides the short name and description for a given course unit number. The logical file (SGMCCUL1) is keyed by short name and is used to resolve the unit number from the user-entered short name.

---

### 3.3 School User Access (physical file: SCHUSR)

**Business Purpose:** Resolves the last-updated user number to a full name for display on Screen 2.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| CourseUnitConversion to CourseUnitMaster (source) | Many-to-one | Each conversion maps from one course unit |
| CourseUnitConversion to CourseUnitMaster (target) | Many-to-one | Each conversion maps to one course unit |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The SGMCCV composite key (source + target) uniquely identifies each conversion pair. No UNIQUE keyword is explicitly stated in the staged source, but the tentative-write pattern relies on the CHAIN returning indicator 99 to detect duplicates. |
| F-002 | The same-unit validation (ERR,5 and ERR,6) is application-side only. No database constraint prevents a source unit from mapping to itself. |
| F-003 | The circular chain check (ERR,6) only prevents a two-step cycle (A->B->A). It does not prevent longer cycles (A->B->C->A). |
| F-004 | The copy mode (indicator 52) replicates records using READE SGMCCV on the original unit number, writing a new record for each. If the READE loop encounters an error mid-copy, partial records may be created for the new unit with no rollback mechanism visible in the source. |
| F-005 | SGMCCV audit fields include created and updated date, time, and user -- but the tentative-write sets both created and updated to the same values on initial write. Only a subsequent save via SCRN2 Cmd07 would update the update fields. |
