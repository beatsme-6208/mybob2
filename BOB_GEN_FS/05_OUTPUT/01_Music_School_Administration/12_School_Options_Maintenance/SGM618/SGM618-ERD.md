# School OPTIONS Maintenance (O&M)
## Entity Relationship Document (ERD)

**Module:** School OPTIONS Maintenance for Operations and Management
**Primary Program:** SGM618CL / SGM618
**CSV S No:** 12
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Overview

The central entity is the System Options record. This module reads and updates option records scoped to the 'SCH' system code. The access control is layered: SGM580 for general school authentication, SCHUALL1 for user-level lookup, and SCHPAL for the program-specific minimum access level. MENUPRF maps the IBM i user ID to a numeric user number. All changes are recorded in the audit log via CHG001.

---

## 2. Entity Relationship Diagram

```mermaid
erDiagram
    SystemOptions {
        string SystemCode PK
        int OptionCode PK
        string StringValue
        decimal NumericValue
        string Description
        date LastChangedDate
    }

    SchoolProgramAccessLevel {
        string ProgramName PK
        int MinimumAccessLevel
    }

    SchoolUserAccessLevel {
        int UserNumber PK
        int AccessLevel
        string SchoolGroup
    }

    MenuUserProfile {
        string UserID PK
        int NumericUserNumber
    }

    AuditLog {
        string FileName PK
        string RecordKey PK
        string FieldName PK
        string ProgramName
        string ValueBefore
        string ValueAfter
    }

    ScreenHeaderControl {
        int ControlKey PK
        string SchoolName
        string ScreenFooter
    }

    SystemOptions ||--o{ AuditLog : "changes are logged"
    SchoolProgramAccessLevel ||--o{ SystemOptions : "controls who can edit"
    SchoolUserAccessLevel ||--o{ SchoolProgramAccessLevel : "user level checked against"
    MenuUserProfile ||--o{ SchoolUserAccessLevel : "resolves user number"
    ScreenHeaderControl ||--o{ SystemOptions : "provides header text"
```

**Diagram 4 -- ERD:**

![Entity Relationship Diagram](diagrams/fig4_erd.jpg)

*Figure 4: ERD -- System Options with related access control and audit entities.*

---

## 3. Entity Descriptions

### 3.1 System Options (physical file: OPTIONS)

**Business Purpose:** Stores configurable system parameters. Only options with system code 'SCH' are exposed by this module.

| Business Name | Type | Notes |
|---|---|---|
| System Code | 3 characters | Partitioning key (this module uses 'SCH') |
| Option Code | 4-digit number | Secondary key; identifies the specific parameter |
| String Value | 1 character | Used for Y/N flag options (e.g., 8251) |
| Numeric Value | Decimal 10,3 | Used for numeric options (e.g., 8258, 8282-8285, 8202, 8237, 8238) |
| Description | 60 characters | Human-readable description of what the option controls |
| Last Changed Date | 8-digit date | Date the option was last modified |

**Key:** System Code + Option Code

---

### 3.2 School Program Access Level (physical file: SCHPAL)

**Business Purpose:** Defines the minimum access level a school user must have to open a specific program.

| Business Name | Type | Notes |
|---|---|---|
| Program Name | 8 characters | Key; e.g., 'SGM618' |
| Minimum Access Level | Number | A user whose level is below this value cannot access the program |

---

### 3.3 School User Access Level (physical file: SCHUAL / logical: SCHUALL1)

**Business Purpose:** Stores the access level assigned to each school user.

| Business Name | Type | Notes |
|---|---|---|
| User Number | Number | Key |
| Access Level | Number | Compared against the minimum from SCHPAL |

---

### 3.4 Menu User Profile (physical file: MENUPRF)

**Business Purpose:** Maps the IBM i user ID (character) to a numeric user number used in SCHUALL1.

---

### 3.5 Audit Log (via CHG001)

**Business Purpose:** Records before-and-after values for every changed option field. Entries are keyed by file name, record key, field name, and program name.

---

## 4. Relationships Summary

| Relationship | Type | Description |
|---|---|---|
| SystemOptions to AuditLog | One-to-many | Each update generates one or more audit entries |
| SchoolProgramAccessLevel to SystemOptions | Access gate | SCHPAL entry for 'SGM618' controls who can reach OPTIONS |
| SchoolUserAccessLevel to SchoolProgramAccessLevel | Comparison | User's level from SCHUALL1 must meet SCHPAL minimum |

---

## 5. Database Design Findings

| # | Finding |
|---|---|
| F-001 | The OPTIONS file is a general-purpose key-value store; there is no formal foreign key between SCHPAL and OPTIONS. The scope restriction (SCH) is enforced application-side only. |
| F-002 | SCHPAL default: if no entry exists for 'SGM618', YCHPCL defaults to 9. Any user with level <= 8 is blocked. Level 9 is effectively a lock-out value and should be handled carefully in deployment. |
| F-003 | The option code list is a hard-coded compile-time array (16 entries). Extending to new option codes requires a source change, not a data change. |
| F-004 | The numeric value field (CTLQNV) is defined as 10,3 (3 decimal places) even for whole-number options like 8258 (backward months). The decimal portion is never used for month-limit options but is stored regardless. |
