# Teacher Leave Application (Hour)
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Leave Application (Hour) (STC705CL / STC705)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** STCAPL, STCREL, STCMST, STCEMT, STCETL, STCLVT, SCHUALL1, MENUCTL, WRKTML, WRKREG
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

Stage 1 of the module reads eight database files. The central transactional entities --
Leave Application (STCAPL) and Leave Application Detail (STCREL) -- are created in later
workflow stages (STC706-STC712, sources not staged); stage 1 only reads them for the
pending-leave guard.

| Business Entity | Physical File | Key (as used) | Role in this module |
|---|---|---|---|
| Teacher | STCMST | Teacher Number | Existence check + display name (read) |
| Leave Type | STCLVT | Leave Type (2A) | Existence / active / hourly checks + description (read) |
| Teacher Leave Entitlement Master | STCEMT | Teacher Number | Setup check -- teacher must have entitlement setup (read) |
| Leave Entitlement | STCETL | Teacher Number + Leave Type | Entitlement record check (read) |
| Leave Application | STCAPL | Application Number (logical STCAPLL1 used by teacher + type) | Pending-leave guard (read) |
| Leave Application Detail | STCREL | Application Number (+ class) | Pending-leave guard; school of relieved class (read) |
| School User | SCHUALL1 | User Number + flag 'Y' | Resolves the signed-in user's default school (read) |
| System Control | MENUCTL | positional (key 1) | Screen header text (read) |
| Session Work File A | WRKTML (+ WRKTMLL1) | member-qualified per session | Temporary data between stages 2-5 (definition not staged) |
| Session Work File B | WRKREG (+ WRKREGL1, WRKREGL5) | member-qualified per session | Temporary data between stages 2-5 (definition not staged) |

---

## 2. ERD Diagrams

> **Note:** Entity names below are business terms. Physical file names appear only in the
> metadata block, the Entity Overview table, and the Entity Definitions headings.

### Figure 4 -- Leave Application Core Relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER {
        number TeacherNumber PK
        string TeacherName
    }
    LEAVE_TYPE {
        string LeaveType PK
        string LeaveDescription
        char Status
        char UnitOfMeasure
    }
    TEACHER_LEAVE_ENTITLEMENT_MASTER {
        number TeacherNumber PK
    }
    LEAVE_ENTITLEMENT {
        number TeacherNumber PK
        string LeaveType PK
        number PeriodFromYM
        number PeriodToYM
    }
    LEAVE_APPLICATION {
        number ApplicationNumber PK
        number TeacherNumber FK
        string LeaveType FK
        number StartDate
        number EndDate
        char Status
    }
    LEAVE_APPLICATION_DETAIL {
        number ApplicationNumber PK
        string DetailStatus
        number SchoolNumber
    }
    SCHOOL_USER {
        number UserNumber PK
        number DefaultSchoolNumber
    }
    TEACHER ||--o{ LEAVE_APPLICATION : "applies for"
    LEAVE_APPLICATION ||--o{ LEAVE_APPLICATION_DETAIL : "contains"
    TEACHER ||--o| TEACHER_LEAVE_ENTITLEMENT_MASTER : "has setup"
    TEACHER ||--o{ LEAVE_ENTITLEMENT : "entitled per type"
    LEAVE_TYPE ||--o{ LEAVE_ENTITLEMENT : "categorises"
    LEAVE_TYPE ||--o{ LEAVE_APPLICATION : "classifies"
    SCHOOL_USER }o--o{ LEAVE_APPLICATION_DETAIL : "default school pending check"
```

> **Rendering note:** one figure; keep the base64-encoded URL under ~950 characters when
> rendered separately (split if necessary).

---

## 3. Entity Definitions

Field lists below are limited to what the staged program sources prove. For files whose
definitions are NOT staged (STCAPL, STCREL, STCEMT, STCETL, WRKTML, WRKREG), fields are
those referenced by STC705, STC741 and STC743 source; the full layout is "Unable to
determine from source code".

### 3.1 Teacher (STCMST)

Chained by Teacher Number. Provides existence and the three name parts used by SST508 to
build the display name.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Primary key |
| Family Name / Last Name / Other Name | Character | Name parts (STFNAM, STLNAM, STONAM) |

Complete layout: Unable to determine from source code (file definition not staged).

### 3.2 Leave Type (STCLVT)

Chained by Leave Type (2 characters).

| Field | Type | Business meaning |
|---|---|---|
| Leave Type | Character 2 | Key |
| Leave Description | Character 35 (SLVDSC) | Shown on SCRN1 |
| Status | Character 1 (SLVSTS) | 'A' = active |
| Unit of Measure | Character 1 (SLVUOM) | 'H' = hour; only unit accepted by this module |

### 3.3 Teacher Leave Entitlement Master (STCEMT)

Chained by Teacher Number only in STC705 (existence check). Fields: Unable to determine
from source code (definition not staged).

| Field | Type | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key (as chained by STC705) |

### 3.4 Leave Entitlement (STCETL)

Chained by Teacher Number + Leave Type (key list RTRCDE in STC705). Field names
referenced elsewhere in the leave family (STC743): period from/to year-month, forward
adjustment, entitlement, utilisation, pre-allocated, pending, balance.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Teacher Number | Numeric 5,0 | Key part 1 |
| Leave Type | Character 2 | Key part 2 |
| Period From Year-Month (STESYM) | Numeric 6,0 | Entitlement period start (YYYYMM) |
| Period To Year-Month (STEEYM) | Numeric 6,0 | Entitlement period end (YYYYMM) |
| Forward / Adjustment (STEDFADJ, STEADJ) | Numeric | Adjusted forward entitlement |
| Leave Entitled (STEENT) | Numeric | Entitled amount |
| Utilised (STEUTL) | Numeric | Used amount |
| Pre-allocated (STEPST) | Numeric | Pre-allocated amount |
| Update audit (STELUD/STELUT/STELUB) | -- | Last update date/time/by |

Complete layout: Unable to determine from source code (definition not staged).

### 3.5 Leave Application (STCAPL)

Header of a leave application. Read by STC705 via the logical view STCAPLL1 (positioned
by teacher number + leave type); written in later workflow stages (and by STC741 for
voiding).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key |
| Teacher Number (SAPTC#) | Numeric 5,0 | Teacher on leave |
| Leave Type (SAPLVT) | Character 2 | Leave type applied |
| Day/Hour Type Flag (SAPLDH) | Character 1 | 'D' = day type (skip day-type balance logic in STC743) |
| Start Date (SAPSDT) | Numeric 8,0 | YYYYMMDD |
| End Date (SAPEDT) | Numeric 8,0 | YYYYMMDD |
| Status (SAPSTS) | Character 1 | 'W' waiting, 'C' completed, 'V' voided (values seen in STC741/STC743) |
| Remarks (SAPRMK) | Character 80 | Free text |
| Pending Hours (SAPTHR) | Numeric | Referenced in commented-out STC741 code |
| Created By/Date/Time (SAPCSM/SAPCDT/SAPCTI) | -- | Creation audit |
| Cancel By/Date/Time (SAPCCM/SAPCCD/SAPCCT) | -- | Void audit (written by STC741) |

Complete layout: Unable to determine from source code (definition not staged).

### 3.6 Leave Application Detail (STCREL)

One detail per relieved class/line of an application. Read by STC705 (status 'W' =
pending) and updated by STC741 (void).

| Field | Type (inferred) | Business meaning |
|---|---|---|
| Application Number (SAPPNO) | Numeric 8,0 | Key part 1 (scan key) |
| Class Number | Numeric | Relieved class (second key part implied by STCRELL5 chain on app + class in STC743) |
| Status (SCRSTS) | Character 1 | 'W' waiting, 'V' voided (also 'C'/'A' referenced in commented-out STC743 code) |
| Pay Relief Status (SCRPST) | Character 1 | Set to 'V' by STC741 (270121 amendment) |
| School Number (SCCSTR) | Numeric 3,0 | School of the relieved class |
| Update/void audit (SCPUID/SCPUDT/SCPUTI, SCPVID/SCPVDT/SCPVTI) | -- | Updated by, voided by |

Complete layout: Unable to determine from source code (definition not staged).

### 3.7 School User (SCHUALL1)

Logical view used to resolve the signed-in user's default school: chain key = user number
+ 'Y'; returns the default store number (YTRNUM). Fields: Unable to determine from source
code beyond this usage.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| User Number | Numeric 5,0 | Key part 1 |
| Flag | Character 1 | 'Y' record holds the default |
| Default School Number | Numeric 3,0 | Used in the pending-leave guard |

### 3.8 System Control (MENUCTL)

Screen header (centred system name + footer title). Single control record; read at
startup. (CTLSRC utility file.)

### 3.9 Session Work Files (WRKTML, WRKREG + logicals)

Created per session by the controller with unique member names; business meaning and
layouts: Unable to determine from source code (definitions not staged). WRKREG is the
same physical file name used by an unrelated student module (SST930) in the staged
library; the STC705CL context strongly implies a teacher-relief working register, but
this is not provable from the staged source.

---

## 4. Relationship Descriptions

All relationships are **application-enforced only**; no database-level foreign keys are
evidenced.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Teacher | Leave Application | STCMST -> STCAPL | One-to-many | Confirmed (usage) | STC705 chains STCAPLL1 by teacher number + leave type; STC741 loads the teacher from the application header. |
| R-002 | Leave Application | Leave Application Detail | STCAPL -> STCREL | One-to-many | Confirmed (usage) | STC741/STC705 position STCREL by application number. |
| R-003 | Teacher | Teacher Leave Entitlement Master | STCMST -> STCEMT | One-to-one (setup) | Confirmed (usage) | STC705 chains STCEMT by teacher number as a setup gate. |
| R-004 | Teacher | Leave Entitlement | STCMST -> STCETL | One-to-many (per leave type/period) | Confirmed (usage) | STC705 chains STCETL on teacher + leave type. |
| R-005 | Leave Type | Leave Entitlement / Leave Application | STCLVT -> STCETL, STCAPL | One-to-many | Confirmed (usage) | Leave type is the second key part of STCETL and a field on STCAPL; STC705 validates the type against STCLVT. |
| R-006 | School User | Leave Application Detail | SCHUALL1 -> STCREL | Many-to-many (guard) | Inferred (usage) | The pending guard compares the detail's school (SCCSTR) with the user's default school resolved from SCHUALL1. |
| R-007 | System Control | (screens) | MENUCTL | Screen header | Confirmed | Read at program start for the header/footer text. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| No staged definitions for the core transaction files | STCAPL, STCREL, STCEMT, STCETL, WRKTML, WRKREG are referenced but their DDS definitions are not in the staged library. Entity layouts above are inferred from program usage only. |
| Pending guard uses a logical view | STC705 reads STCAPL through STCAPLL1 positioned on teacher + leave type; details are then scanned per application number. |
| Voided applications are excluded from the guard | Only detail records with status 'W' at the user's default school block a new application. |
| Work files are session-scoped by member name | The CLP creates unique members (MBRGET) and overrides the files; logical members (WRKTMLL1, WRKREGL1, WRKREGL5) are added and overridden as well, then all members are removed (ZAPMBR). |
| Read-only stage 1 | STC705 takes no update locks; all of its file opens are read. All writes happen in stages 2-5 (not staged). |
| STCMSX is the older teacher file | The sibling module STC746 still reads the older teacher file STCMSX for the display name; STC705 uses STCMST (amendment 09 Oct 2013). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Core file definitions missing from staging | STCAPL, STCREL, STCEMT, STCETL, WRKTML, WRKREG (+ logicals STCAPLL1, WRKTMLL1, WRKREGL1, WRKREGL5) are not staged. | Full field-level migration of the leave application cannot be completed without retrieving them. |
| Stage 2-5 programs missing | STC706, STC713, STC711, STC712 not staged; they own all writes into the leave application files. | The create-side of the ERD (record layouts, sequence numbers, status lifecycle) is only partially evidenced (via STC741 void code). |
| Status value set is inferred | 'W' (waiting), 'C' (completed), 'V' (voided), 'A' (approved, commented-out reference) are observed in code, not in a table definition. | A complete status lifecycle cannot be proven from staged source. |
| School scoping of the guard | The pending check only covers the user's default school. | Referential/integrity expectation gap: duplicate pending leaves at other schools are allowed. |
| WRKREG name collision | The same file name appears in the staged SST930 student module with a different business context. | Library resolution must be verified when re-implementing. |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams\fig4_erd.jpg` | Figure 4 (Section 2) | Leave application core relationships (to be rendered separately) |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial ERD (Business View v2; business-term entity names per batch mandate) |

---

*End of STC705 ERD -- Business View v2.0*
*Field usage confirmed from local reads of STC705.RPG, STC705CL.CLP, STC741.RPG, STC743.RPG*
*File definitions for STCAPL/STCREL/STCEMT/STCETL/WRKTML/WRKREG not staged -- layouts inferred from program usage*
