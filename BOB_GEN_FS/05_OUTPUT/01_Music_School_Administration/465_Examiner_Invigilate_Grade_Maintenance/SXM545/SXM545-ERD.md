# Examiner Invigilate Grade Maintenance
## Entity Relationship Diagram (Business View)

> **Module:** Examiner Invigilate Grade Maintenance (SXM545CL / SXM545C2 / SXM545)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** SXMIVG, SGMGRD, STCMST, SXMTCH, SXMENR, WRKDPT, SXMSDHL1, SXMSDD, MENUPRF, MENUCTL, SCHUSR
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

---

## 1. Entity Overview

Eleven database entities are touched. There is NO change-log file. The central entity is
the **Invigilate Grade Record** (SXMIVG -- the maintained file), keyed by Examiner Id +
Grade Number + Effective Date (KEYS1), with an optional End Date (0 = open-ended). Each
record's grade code resolves against the **Exam Grade Master** (SGMGRD via logical
SGMGRDL1), which supplies the grade number and description. The record's examiner resolves
against the **Examiner** (SXMENR), which in turn links to a **Teacher Person** (STCMST
type '1' or SXMTCH type '0'). The **Multi-Grade Basket** (WRKDPT -- a generic per-user
work member) stages grade numbers selected in Cmd06; the multi-add writes one record per
basket row. The **Invigilate Schedule** entities (header logical SXMSDHL1 + detail file
SXMSDD) guard deletion: a schedule row referencing the examiner/grade/period blocks
Cmd24. MENUPRF supplies the audit user number; SCHUSR resolves the updated-by name;
MENUCTL provides screen text.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Invigilate Grade Record | SXMIVG | SCSRC | Examiner Id + Grade Number + Effective Date | Central -- add / update / delete |
| Exam Grade Master | SGMGRD (logical SGMGRDL1) | SCSRC (definitions not staged) | Grade Number / Grade Code | Grade code -> description, grade number, master number |
| Examiner | SXMENR | SCSRC (definition not staged) | Examiner Id | Teacher number + type for name resolution |
| YMS Student-Teacher Master | STCMST | SCSRC | Teacher Number | Type '1' teacher name source (ARR004) |
| Non-YMS Teacher Master | SXMTCH | SCSRC | Teacher Number | Type '0' teacher name source (ARR004) |
| Multi-Grade Basket | WRKDPT | SCSRC (staged in _SUBPROGRAMS) | ASNUM (per-user member) | Cmd06 grade-code staging; one SXMIVG write per row |
| Invigilate Schedule Header | SXMSDHL1 | SCSRC (definition not staged) | Grade master number + effective date (KEYS2) | Delete guard: schedule end date window + examiner fields 1/2/3 |
| Invigilate Schedule Detail | SXMSDD | SCSRC (definition not staged) | Branch SXSBCH | Delete guard: detail grade (SXDGRD) match |
| Menu User Profile Master | MENUPRF | SCSRC | System user ID | MENUSR -> INUSR# audit user number |
| School User Master | SCHUSR | SCSRC | User number | Updated-by name (best effort) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header/footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Grade Records, Grades, Examiners, Schedules, Basket, Users

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    INVIGILATE_GRADE_RECORD {
        numeric ExaminerIdKey
        numeric GradeNumberKey
        numeric EffectiveDateKey
        numeric EndDate
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedBy
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedBy
    }
    EXAM_GRADE_MASTER {
        numeric GradeNumberKey
        string GradeCode
        string GradeDescription
    }
    EXAMINER {
        numeric ExaminerIdKey
        numeric TeacherNumber
        string TeacherType
    }
    YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    NON_YMS_TEACHER {
        numeric TeacherNumberKey
        string FirstName
        string LastName
        string OtherName
    }
    MULTI_GRADE_BASKET {
        numeric GradeNumber
        string DeptKeyParts
    }
    SCHEDULE_HEADER {
        numeric GradeMasterNumber
        numeric ScheduleEffectiveDate
        numeric ScheduleEndDate
        string ExaminerField1
        string ExaminerField2
        string ExaminerField3
    }
    SCHEDULE_DETAIL {
        string ScheduleBranch
        numeric DetailGrade
    }
    MENU_USER_PROFILE {
        string SystemUserID PK
        numeric MenuUserNumber
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    INVIGILATE_GRADE_RECORD }o--|| EXAM_GRADE_MASTER : "grade code resolves via"
    INVIGILATE_GRADE_RECORD }o--|| EXAMINER : "examiner"
    EXAMINER }o--o| YMS_TEACHER : "type 1 teacher"
    EXAMINER }o--o| NON_YMS_TEACHER : "type 0 teacher"
    MULTI_GRADE_BASKET ||--o{ INVIGILATE_GRADE_RECORD : "multi add writes one per row"
    SCHEDULE_HEADER ||--o{ SCHEDULE_DETAIL : "branch"
    SCHEDULE_HEADER ||--o{ INVIGILATE_GRADE_RECORD : "window blocks delete"
    SCHEDULE_DETAIL }o--o| INVIGILATE_GRADE_RECORD : "grade match blocks delete"
    INVIGILATE_GRADE_RECORD }o--o| MENU_USER_PROFILE : "audit user from"
    INVIGILATE_GRADE_RECORD }o--o| SCHOOL_USER : "updated by"
    SYSTEM_CONTROL ||--o{ INVIGILATE_GRADE_RECORD : "screen header for"
```

> **Rendering note:** INVIGILATE_GRADE_RECORD is keyed by the three-part business key
> (Examiner Id + Grade Number + Effective Date); End Date 0 means open-ended (treated as
> 99999999 in the overlap and delete-guard windows). EXAM_GRADE_MASTER is reached via its
> logical on grade code. The schedule entities' remaining fields are not provable from this
> module (definitions not staged). No change-log entity exists for this module.

---

## 3. Entity Definitions

Fields marked "Unable to determine from source code" are not provable from the staged
sources.

---

### 3.1 Invigilate Grade Record (SXMIVG)

**Purpose:** The central maintained store: one record per examiner id + grade number +
effective date. Add / update (end date + audit) / delete; the only file written or deleted
directly by this module. Opened UF (updatable), keyed.

> **Gap:** the SXMIVG file source is not staged. Fields below are provable from SXM545.RPG
> usage only; full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | SXIRNM | Numeric 8,0 | Key part 1 (KEYS1) | Must exist in SXMENR |
| Grade Number | SXIGNU | Numeric 6,0 | Key part 2 (KEYS1) | From the grade master (SXMGNU) |
| Effective Date | SXISDT | Numeric 8,0 (YMD) | Key part 3 (KEYS1) | Entered DDMMYYYY; immutable after add |
| End Date | SXIEDT | Numeric 8,0 (YMD) | -- | 0 = open-ended; changeable in change mode when indicator 52 on |
| Created Date | SXICDT | Numeric 8,0 (YMD) | -- | WSYSD at add |
| Created Time | SXICTI | Numeric 6,0 | -- | TIME at add |
| Created By | SXICID | Numeric 5,0 | -- | INUSR# at add |
| Updated Date | SXIUDT | Numeric 8,0 (YMD) | -- | WSYSD at add and every change |
| Updated Time | SXIUTI | Numeric 6,0 | -- | TIME at add and every change |
| Updated By | SXIUID | Numeric 5,0 | -- | INUSR# at add and every change; resolved to a name via SCHUSR for display |

---

### 3.2 Exam Grade Master (SGMGRD via logical SGMGRDL1)

**Purpose:** Register of exam grades. Read-only. Chained on the grade CODE (logical
SGMGRDL1, record rename GRDL1) or the grade NUMBER (SGMGRD) to resolve description, grade
number, and master number.

> **Gap:** neither definition is staged. Fields below provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Code | (chain key on SGMGRDL1) | Character 8 | PK (inferred) | WXMGNM from the screen / SXM508 |
| Grade Description | SXMGDS | Character 40 | -- | Displayed on both screens |
| Grade Number | SXMGNU | Numeric 6,0 | -- | Becomes WXIGNU (SXMIVG key part 2) |
| Grade Master Number | SXMNUM | Numeric 5,0 | -- | Displayed; part of KEYS2 (schedule scan) |

---

### 3.3 Examiner (SXMENR)

**Purpose:** Examiner master (maintained by S464/SXM540). Read-only here: chained on the
examiner id to resolve the teacher number and type for name display.

> **Gap:** definition not staged (see S464 ERD for the SXM540-side view).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Id | (chain key) | Numeric 8,0 | PK (inferred) | SXRNUM |
| Teacher Number | SXRTNU | Numeric 5,0 | -- | Joins STCMST (type '1') or SXMTCH (type '0') |
| Teacher Type | SXETTY | Character 1 | -- | '1' = YMS, '0' = non-YMS |

---

### 3.4 YMS Student-Teacher Master (STCMST) / Non-YMS Teacher Master (SXMTCH)

**Purpose:** Teacher registers. Read-only. Name parts feed ARR004 (44-char assembled name
-> WXRNAM).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Teacher Number | (chain key) | Numeric 5,0 | PK (inferred) |
| Name Parts 1-3 | STFNAM/STLNAM/STONAM or SXFNAM/SXLNAM/SXONAM | Character -- | ARR004 assembly parts |

---

### 3.5 Multi-Grade Basket (WRKDPT)

**Purpose:** Generic per-user work file ("Vendor/Dept/Sub Dept as Key", REF INVMST),
isolated per run by the CLP (MBRGET/ADDMBR/OVRDBF ... ZAPMBR). SXM545 uses ONLY the ASNUM
field as the list of grade numbers chosen in Cmd06 (SXM548). CLRFLE deletes all rows from
*LOVAL after an add and on SCRN2 Cmd01.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number (as staged: vendor no.) | ASNUM | Numeric 5,0 | Key part 1 | Read by KEYS3/KEYS5 and the multi-add write loop |
| Dept / Sub Dept / Class parts | IDEPT, ISDEPT, ICLAS, ISCLAS, INUMBR | -- | Key parts 2-6 | Not used by SXM545 |

---

### 3.6 Invigilate Schedule Header (SXMSDHL1) and Detail (SXMSDD)

**Purpose:** The invigilate schedule. Read-only here -- the delete guard. The header
logical SXMSDHL1 is scanned (SETLL/READE on KEYS2 = grade master number + effective date)
for rows whose schedule end date (SXSDTE) falls within the record's window
[WXISDT, QXIEDT] and whose examiner fields (SXEEM1/SXEEM2/SXEEM3) include the examiner id;
the detail file SXMSDD is then read (branch SXSBCH) for a grade (SXDGRD) match.

> **Gap:** neither definition is staged; fields below provable from the delete-guard usage
> only. The schedule's own maintenance module is out of this batch.

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| Grade Master Number | (KEYS2 part 1, from WXMNUM) | Numeric 5,0 | Scan key |
| Schedule Effective Date | (KEYS2 part 2, from WXISDT) | Numeric 8,0 | Scan key |
| Schedule End Date | SXSDTE | Numeric 8,0 | Must fall in [WXISDT, QXIEDT] to block delete |
| Examiner Fields 1/2/3 | SXEEM1, SXEEM2, SXEEM3 | -- | Any may equal the record's examiner id |
| Schedule Branch | SXSBCH | -- | SETLL/READE branch into SXMSDD |
| Detail Grade | SXDGRD | Numeric -- | Match against WXIGNU blocks delete |

---

### 3.7 Menu User Profile Master (MENUPRF), School User Master (SCHUSR), System Control (MENUCTL)

| Entity | Physical File | Purpose |
|---|---|---|
| Menu User Profile | MENUPRF (staged in _SUBPROGRAMS) | USERID -> MENUSR = INUSR# audit stamp |
| School User | SCHUSR (staged in _SUBPROGRAMS) | SXIUID -> SCHNAM display (best effort) |
| System Control | MENUCTL (CTLSRC) | CTLCTR / CTLSCR screen text (chain key 1) |

---

## 4. Relationship Descriptions

All relationships are **application-enforced only** -- no database-level foreign keys.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Invigilate Grade Record | Exam Grade Master | SXMIVG -> SGMGRD/SGMGRDL1 | Many-to-one, read-only | Confirmed | Grade code/number resolves description + master number; unknown code -> message 04. |
| R-002 | Invigilate Grade Record | Examiner | SXMIVG -> SXMENR | Many-to-one, read-only | Confirmed | Examiner must exist (messages 01/02); supplies teacher number/type. |
| R-003 | Examiner | YMS / Non-YMS Teacher | SXMENR -> STCMST / SXMTCH | Many-to-one, read-only, by type | Confirmed | Name resolution only (ARR004); no writes. |
| R-004 | Invigilate Grade Record | Invigilate Grade Record (self) | SXMIVG KEYS4/KEYS5 scans | Overlap guard | Confirmed | Add blocked (message 12) when an existing row for the same examiner+grade overlaps [effective, end]; open end dates count as 99999999. |
| R-005 | Multi-Grade Basket | Invigilate Grade Record | WRKDPT -> SXMIVG | One write per basket row | Confirmed | Multi-add (Cmd06/Cmd07) writes one record per ASNUM row. |
| R-006 | Invigilate Grade Record | Invigilate Schedule | SXMIVG -> SXMSDHL1/SXMSDD | Many-to-many guard, read-only | Confirmed | Delete blocked (message 13) when a schedule header window contains the record's window and an examiner field matches and a detail grade matches. |
| R-007 | Invigilate Grade Record | Menu User Profile Master | SXMIVG -> MENUPRF | Many-to-one, read-only | Confirmed | Audit user number. |
| R-008 | Invigilate Grade Record | School User Master | SXMIVG -> SCHUSR | Many-to-one, read-only, best effort | Confirmed | Updated-by name display. |
| R-009 | Invigilate Grade Record | System Control | SXMIVG -> MENUCTL | n/a (screen header) | Confirmed | Screen text; no writes. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Three-part business key | Examiner Id + Grade Number + Effective Date (KEYS1). The effective date is immutable after add; only the end date and audit change. |
| Open-ended end date | SXIEDT = 0 means open; treated as 99999999 in the overlap guard (R-004) and the delete-guard window (QXIEDT, indicator 52). |
| Overlap guard | New window [effective, end] must not intersect any existing window for the same examiner+grade -- checked on both start date and end date of existing rows (message 12). |
| Delete guard window | QXIEDT = 99999999 when the record end date is 0 or >= system date, else 0 (window collapses, delete allowed) -- the 09 Nov 2015 change; the old "less than record end date" condition is commented out. |
| Per-user work member | WRKDPT is a generic vendor/department file repurposed via a per-run member; only ASNUM is read. CLRFLE/ZAPMBR guarantee isolation. |
| Entry parameter protocol | (id, 0) = add entry from SXM540 post-add; (id, 999999) = SXM540 Cmd04 view entry via SXM545C2; (0 or 99999999, *) = blank menu start. |
| No change log | No CHG001 calls; audit limited to the record's created/updated fields; deletes unlogged. |
| Indicator polarity anomaly | Chain/READE result indicators are systematically used with Nxx conditioning where comments require the found branch -- flagged for live verification (see BR wiki preamble). |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SXMIVG / SGMGRD / SGMGRDL1 definitions not staged | Field names/types inferred from RPG usage only. | Migration risk -- recover or rebuild from the live system |
| SXMSDHL1 / SXMSDD definitions not staged | Schedule guard fields inferred from usage; the schedule's maintenance module is outside this batch. | Migration + integration risk |
| SXM543CL / SXM543 / SXM551CL / SXM548 not staged | Examiner search (x2), print, and multi-select programs absent; SXM548's WRKDPT population unprovable. | Search/multi/print completeness |
| MBRGET / ADDMBR / ZAPMBR | Library-UNKNOWN batch utilities per the dependency rule -- mark Not found until confirmed. | Deployment dependency |
| Indicator polarity anomaly | Systematic Nxx conditioning vs comments (see BR wiki preamble). | Verification required before any code change |
| Commented-out code | Line 566 (old delete-guard condition), line 583 (ENDSDH tag), 09115C markers on the QXIEDT logic -- noted per Fixed-Format rules. | Change-history fidelity |
| No database-level referential integrity | R-001/R-002/R-005/R-006/R-007/R-008 are application-enforced. | Data integrity risk |
| No change-log audit | Deletes leave no trace. | Audit completeness risk |
| Shared utilities | DAT508, DAT507, DAT506, SGM525, ARR004, TBLF04, DEV500, MENUPRF, SCHUSR, WRKDPT staged in _SUBPROGRAMS; MENUCTL (CTLSRC); SXM546 / SXM508 staged in their own folders. | Deployment dependency |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Grade Records, Grades, Examiners, Schedules, Basket, Users (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM545 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM545 ERD -- Business View v2.0*
*SXMIVG / SGMGRD / SXMSDHL1 / SXMSDD / SXMENR layouts partially inferred from SXM545.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*