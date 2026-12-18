# Teacher No Pay Leave Application
## Entity Relationship Diagram (Business View)

> **Module:** Teacher No Pay Leave Application (STC746CL / STC746)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCMST, STCMSX, STCEMT, STCLVT, MENUCTL, WRKTML (+ WRKTMLL1), WRKREG (+ WRKREGL1, WRKREGL5)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. [Entity Overview](#1-entity-overview)
2. [ERD Diagrams](#2-erd-diagrams)
3. [Entity Definitions](#3-entity-definitions)
4. [Relationship Descriptions](#4-relationship-descriptions)
5. [Key Design Notes](#5-key-design-notes)
6. [Known Gaps and Migration Notes](#6-known-gaps-and-migration-notes)
7. [Diagram File Index](#diagram-file-index)
8. [Version History](#version-history)

---

## 1. Entity Overview

The staged entry stage (STC746) is READ-ONLY: it validates the selected
teacher against the teacher master, the teacher name file and the teacher
leave entitlement file, and reads the leave type description. The two session
working files are created and removed by the controller for the downstream
chain stages (STC747-STC750), whose file usage is not staged. Any transactional
writes performed by the chain are therefore not evidenced here -- "Unable to
determine from source code."

| Business Entity | Physical File | Key (as used) | Role in this stage |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence check (read) |
| Teacher Name Record | STCMSX | Teacher Number | Name for display, field STASNM (read) |
| Teacher Leave Entitlement | STCEMT | Teacher Number | Entitlement existence check (read) |
| Leave Type | STCLVT | Leave Type (2A) | Description for type 'LV' (read) |
| System Control | MENUCTL | positional | Screen header text (read) |
| Session Leave Calendar | WRKTML (+ WRKTMLL1) | member-qualified per session | Created/removed by controller; usage not staged |
| Session Class-Day Register | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Created/removed by controller; usage not staged |

---

## 2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear
> only in the metadata block, the Entity Overview table, and the Entity
> Definitions headings.

### Figure 4 -- Entry-Stage Read Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        number QuitDate
    }
    TEACHER_NAME_RECORD {
        number TeacherNumber PK
        string TeacherName
    }
    TEACHER_LEAVE_ENTITLEMENT {
        number TeacherNumber PK
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
    }
    TEACHER ||--o| TEACHER_NAME_RECORD : "named by"
    TEACHER ||--|> TEACHER_LEAVE_ENTITLEMENT : "must have entitlement"
    LEAVE_TYPE ||--o{ TEACHER_LEAVE_ENTITLEMENT : "categorises"
```

### Figure 4b -- Session Working Files (controller-managed)

> **Figure 4b -- ERD**
> Rendered image (to be created separately): `diagrams/fig4b_erd_session.jpg`

```mermaid
erDiagram
    SESSION_LEAVE_CALENDAR {
        string MemberKey
    }
    SESSION_CLASS_DAY_REGISTER {
        string MemberKey
    }
    USER_SESSION {
        string SessionId PK
    }
    USER_SESSION ||--o| SESSION_LEAVE_CALENDAR : "one member per session"
    USER_SESSION ||--o| SESSION_CLASS_DAY_REGISTER : "one member per session"
```

The session entities hold no staged fields; their content is written and read
by the un-staged chain stages (Unable to determine from source code).

---

## 3. Entity Definitions

Field lists below are limited to what the staged program sources prove.

### 3.1 Teacher (STCMST)

Chained by Teacher Number. Fields used by STC746: existence only. The quit
date (STQDAT) is present in the record layout but its check is commented out
at this stage (16074 "move to next prog"). A definition is staged under the
SST930 folder (`01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`).

### 3.2 Teacher Name Record (STCMSX)

Chained by Teacher Number. Fields used: STASNM (teacher name displayed on the
screen and after Cmd 02 search). Definition not staged -- layout inferred from
usage. (Header amendment 09 Oct 2013 in the sibling family records a display
name change from STCMSX to STCMST; STC746 still chains both files.)

### 3.3 Teacher Leave Entitlement (STCEMT)

Chained by Teacher Number (single-factor chain on TCHR#). Existence check
only; no fields are read. Definition not staged -- the full layout is
"Unable to determine from source code".

### 3.4 Leave Type (STCLVT)

Chained by Leave Type (2 characters). Field used: SLVDSC (description shown
beside type 'LV'). Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\STCLVT.pf`.

### 3.5 System Control (MENUCTL)

Chained at startup for the screen header text (source line: `1 CHAIN MENUCTL
99`, the family boilerplate shared with STC705/STC772). Staged DDS:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf`.

### 3.6 Session Leave Calendar (WRKTML, via WRKTMLL1) and Session Class-Day Register (WRKREG, via WRKREGL1 / WRKREGL5)

Created by the controller (MBRGET/ADDMBR/ADDLFMBR + OVRDBF) after the entry
stage succeeds, and removed at chain end (ZAPMBR x5, DLTOVR x2). STC746 itself
does not open these files; their layouts and content are defined by the
un-staged chain stages -- Unable to determine from source code. (A WRKREG.pf
exists in the staged SST930 folder but in a different business context.)

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign
keys are evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Teacher Name Record | STCMST -> STCMSX | One-to-zero-or-one | Confirmed | Name lookup after the teacher passes the existence check. |
| R-002 | Teacher | Teacher Leave Entitlement | STCMST -> STCEMT | One-to-many | Confirmed | At least one entitlement record must exist for the teacher, else ERR,06. |
| R-003 | Leave Type | (entry) | STCLVT -> entry screen | Reference | Confirmed | Description for the fixed type 'LV'. |
| R-004 | User Session | Session Leave Calendar / Class-Day Register | WRKTML / WRKREG | One-to-one (per session) | Confirmed (existence only) | Controller-created scratch members for the downstream chain; content not staged. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| The entry stage is read-only | STC746 opens no update files; all persistence (if any) happens in STC747-STC750. |
| Working files are created late | The controller creates WRKTML/WRKREG members only AFTER the entry stage returns a non-'KA' key. |
| Two teacher files are chained | STCMST (existence) and STCMSX (name); the 2013 family amendment records a display-name migration from STCMSX to STCMST, but this program still uses both. |
| Leave type is fixed | 'LV' is hard-coded and the field is output-only; STCLVT supplies only the description. |
| Cleanup asymmetry | 'KA' from the second chain stage triggers full member cleanup; 'KA' from the third/fourth stages does not (controller code as written). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Downstream stages not staged | STC747, STC748, STC749, STC750 sources absent; their file reads/writes (including any STCAPL/STCREL/STCETL writes analogous to the day-leave module) cannot be evidenced. | Migration of the full module requires retrieving these members. |
| Core file definitions missing from staging | STCEMT, STCMSX, WRKTML, WRKREG (+ logicals) are not staged. | Full field-level migration cannot be completed without retrieving them. |
| Fixed-pay rule not modelled | The 2018 header amendment's "no fixed-pay teachers" rule has no staged enforcement point. | Business rule coverage incomplete until the chain is sourced. |
| Controller quirks | Duplicate OVRDBF of WRKREG; cleanup skipped on 'KA' returns from stages 3/4. | Review during re-implementation. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 (Section 2) | Entry-stage read relationships (to be rendered separately) |
| `diagrams\fig4b_erd_session.jpg` | Figure 4b (Section 2) | Controller-managed session working files (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD (Business View v2; business-term entity names per batch mandate) |

---

*End of STC746 ERD -- Business View v2.0*
*Field usage confirmed from local reads of STC746.RPG (all 169 lines), STC746CL.CLP, STC746FM.DSPF*
*Chain stages STC747-STC750 not staged -- downstream entities Unable to determine from source code*
