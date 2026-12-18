# Create New Exam Schedule
## Entity Relationship Diagram (Business View)

> **Module:** Create New Exam Schedule (SXM544CL / SXM544)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, SXMSDHL2, SXMSDHL3, GMSTD, XMSTD, GMBSE, SGMEXML1, TBLSTR, SXMENR, STCMST, SXMTCH, SXMIVG, GMGRD, MENUCTL, SXMEAPL2, WRKEXM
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

Sixteen files are referenced by the SXM544 module. The central entity is the **Exam
Schedule Header** (SXMSDH, accessed via record format SDHL3 and logical SXMSDHL2 for the
two scan checks). The other files are read-only reference masters used for validation and
name resolution. Two declarations (SXMEAPL2 read, WRKEXM write) belong to dead code only.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH (record format SDHL3) | SCSRC | Date (scan), exam+school+date+studio (logical) | Duplicate-schedule scan (via SXMSDHL2) and examiner clash scan (via SDHL3) |
| Exam Schedule Logical 2 | SXMSDHL2 | SCSRC | Exam number + school + YMD + studio | Duplicate-schedule SETLL/READE scan; definition not staged |
| Exam Schedule Logical 3 | SXMSDHL3 | SCSRC | (declared) | Declared on the F-spec but not referenced by any operation |
| Exam Studio Master | GMSTD | SCSRC | Studio + school | Studio validation on Enter; exam type resolution |
| Exam Studio (search copy) | XMSTD | SCSRC | Studio + school | Cmd03 studio-search existence check |
| Exam Base | GMBSE | SCSRC | Type + base number | Exam-type description (SGBSNM) resolution |
| Exam Code Lookup | SGMEXML1 | SCSRC | Exam code (8 chars) -- logical over exam master family | Exam code validation; exam number/name resolution |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number (STRNUM) | Centre validation, centre short name |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner existence, type, real number |
| Teacher Master | STCMST | SCSRC | Teacher number | Teacher examiner name and quit date |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Non-teacher examiner name |
| Examiner Invigilate Grade | SXMIVG | SCSRC | Examiner number (sequential scan) | Invigilate-grade validity window per examiner |
| Grade Master | GMGRD | SCSRC | Grade number | Resolves the exam number of a grade entry |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Application List | SXMEAPL2 | SCSRC | School + year-month | DEAD CODE: read only inside uncalled subroutine VALID |
| Exam Work File | WRKEXM | -- | (keyed output) | DEAD CODE: written only inside uncalled subroutine VALID |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Exam Schedule and Validation Masters

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric ExamNumber
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        string ScheduleStatus
        numeric StartTime
        numeric EndTime
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
    }
    EXAM_STUDIO_MASTER {
        numeric StudioNumber PK
        numeric SchoolNumber
        string StudioDescription
    }
    EXAM_BASE {
        string ExamType
        numeric BaseNumber PK
        string BaseName
    }
    EXAM_CODE_LOOKUP {
        string ExamCode PK
        numeric ExamNumber
        string ExamName
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    EXAMINER_MASTER {
        numeric ExaminerNumber PK
        numeric ExaminerRealNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
        numeric QuitDate
    }
    CONTRACT_TEACHER_MASTER {
        numeric ContractTeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    EXAMINER_INVIGILATE_GRADE {
        numeric ExaminerNumber
        numeric GradeExamNumber
        numeric ValidFromDate
        numeric ValidToDate
    }
    GRADE_MASTER {
        numeric GradeNumber PK
        numeric ExamNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER }o--|| EXAM_STUDIO_MASTER : "held in studio"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_CODE_LOOKUP : "references exam"
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--o{ EXAMINER_MASTER : "staffed by examiners"
    EXAM_STUDIO_MASTER }o--|| SCHOOL_MASTER : "located at school"
    EXAM_CODE_LOOKUP ||--|| EXAM_MASTER_VIEW : "code view over exam master"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "type 1 is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "other type is contract"
    EXAMINER_MASTER ||--o{ EXAMINER_INVIGILATE_GRADE : "has grade windows"
    EXAMINER_INVIGILATE_GRADE }o--|| GRADE_MASTER : "grade entry"
    GRADE_MASTER }o--|| EXAM_CODE_LOOKUP : "grade belongs to exam"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

> **Rendering note:** EXAM_MASTER_VIEW is a conceptual placeholder for the exam master
> family behind the SGMEXML1 code lookup; the lookup itself is not a second physical
> table. The EXAMINER_MASTER / TEACHER_MASTER and CONTRACT_TEACHER_MASTER relationships
> are application-enforced type dispatch (type '1' = teacher, all other types = contract
> teacher).

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from this
module's source, data type where provable, and a note. Fields marked "Unable to determine
from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Header (SXMSDH / SXMSDHL2 / SXMSDHL3)

**Purpose:** The exam schedule records. SXM544 performs two scans: (a) duplicate check via
logical SXMSDHL2 keyed exam number + school + YMD + studio; (b) examiner clash scan via
SXMSDH record format SDHL3 positioned at the schedule date. Rows with status 'V' are
skipped in both scans.

> **Gap:** none of these file sources are staged. The fields below are those provable
> from SXM544.RPG usage only. Full record layout: Unable to determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXEXMN (via logical key) | Numeric 6,0 (inferred) | Part of RTRSHE key | First component of the duplicate-check key |
| School Number | SXSSTR | Numeric 3,0 (inferred) | Part of RTRSHE key | Matched against the entered centre; same-school rows skipped in the clash scan |
| Schedule Date (YMD) | via logical key / RTRENR | Numeric 8,0 | Part of both keys | Converted from the keyed date via DAT507 |
| Studio Number | via logical key | Numeric 3,0 (inferred) | Part of RTRSHE key | Matched against the entered studio |
| Schedule Status | SXSSTS | Character 1 | -- | 'V' = void; void rows skipped in both scans |
| Start Time | SXSSTI | Numeric 4,0 (inferred) | -- | Overlap tests against the new schedule |
| End Time | SXSETI | Numeric 4,0 (inferred) | -- | Overlap tests against the new schedule |
| Examiner Slot 1 | SXEEM1 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 2 | SXEEM2 | Numeric (inferred) | -- | Cross-school clash test |
| Examiner Slot 3 | SXEEM3 | Numeric (inferred) | -- | Cross-school clash test |

---

### 3.2 Exam Studio Master (GMSTD; XMSTD for the search check)

**Purpose:** Register of exam studios. Read-only. GMSTD is chained on Enter (RTRSTD =
school + studio); XMSTD is chained after the Cmd03 search returns.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Studio Number | STDNO (screen) / key field | Numeric 3,0 (inferred) | PK with school (inferred) | The keyed Examination Studio |
| School Number | STRNO (screen) / key field | Numeric 3,0 (inferred) | PK with studio (inferred) | The entered centre |
| Studio Description | SXIDSC | Character (inferred) | -- | Displayed as STDDSC (Cmd03 path) |

---

### 3.3 Exam Base (GMBSE)

**Purpose:** Exam base/type register. Chained on Enter via RTRBSE (type + base + category
fields) to resolve the exam-type description shown as ITYPE.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Type | SXITYP (key field) | Character/numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Number | SBASE (key field) | Numeric (inferred) | Part of RTRBSE key | Input to the chain |
| Base Name | SGBSNM | Character (inferred) | -- | Resolved into the exam-type display field |

---

### 3.4 Exam Code Lookup (SGMEXML1)

**Purpose:** Code-keyed view over the exam master family. Chained on the keyed exam code
to validate it and resolve the exam number and name.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Code | EXAM (screen) / chain field | Character 8 | PK (inferred) | The keyed/searched Examination Code |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Stored as EXMNUM; used in both scans |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

---

### 3.5 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only. Centre validation
and short-name display.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The Examination Centre on the screen |
| Store Name | STRNAM | Character 30 | -- | Not displayed by this module |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name (CTRNAME) |

---

### 3.6 Examiner Master (SXMENR)

**Purpose:** Register of examiners. Read-only. Chained for each keyed examiner.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | EN1/EN2/EN3 (screen) / chain field | Numeric 8,0 (inferred) | PK (inferred) | The keyed examiner number |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '1' = teacher, else contract teacher; displayed as EXMNT1/2/3 |

---

### 3.7 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display, dispatched by examiner type. SST508
formats the name from the three name parts.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | EXMN1 (screen) / chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result TNAME (40) shown as examiner name |
| Quit Date | STQDAT | Numeric 8,0 (inferred) | -- | Non-zero and <= exam date blocks the schedule (ERR,30) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for non-type-1 examiners |

---

### 3.8 Examiner Invigilate Grade (SXMIVG)

**Purpose:** Per-examiner invigilate-grade validity window. Scanned sequentially per
examiner (SETLL/READE).

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | NER# / chain field | Numeric 8,0 (inferred) | Scan key | SETLL/READE per examiner |
| Grade Exam Number | SXIGNU | Numeric (inferred) | -- | Chained to the Grade Master |
| Valid From Date | SXISDT | Numeric 8,0 (inferred) | -- | Exam date must be >= this |
| Valid To Date | SXIEDT | Numeric 8,0 (inferred) | -- | Exam date must be <= this; zero treated as 99999999 (no expiry) |

---

### 3.9 Grade Master (GMGRD)

**Purpose:** Grade register. Chained from the invigilate-grade file to resolve the grade's
exam number for the match test against the scheduled exam.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Grade Number | SXIGNU (chain field) | Numeric (inferred) | PK (inferred) | Resolved from the invigilate-grade record |
| Exam Number | SXMNUM | Numeric 6,0 (inferred) | -- | Must equal the scheduled exam number |

---

### 3.10 System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Chained on key 1 at startup.
Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

### 3.11 Dead-Code Entities: Exam Application List (SXMEAPL2) and Exam Work File (WRKEXM)

**Purpose:** SXMEAPL2 is read (rows with status 'A' for the school + year-month, matched
to the exam through the Grade Master) and WRKEXM is written -- but only inside subroutine
VALID, which no code path ever calls. No live behaviour involves either file.

> **Gap:** SXMEAPL2 source is not staged; WRKEXM is an output-only work file whose
> definition is not staged. Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | Exam Studio Master | SXMSDHL2 -> GMSTD | Many-to-one, read-only | Confirmed | The schedule's studio must exist (Enter chain chains GMSTD; Cmd03 chains XMSTD). |
| R-002 | Exam Schedule Header | Exam Code Lookup | SXMSDHL2 -> SGMEXML1 | Many-to-one, read-only | Confirmed | The schedule's exam code must exist; exam number/name resolved. |
| R-003 | Exam Schedule Header | School Master | SXMSDHL2 -> TBLSTR | Many-to-one, read-only | Confirmed | The schedule's centre must exist; SGM527 authority check applied. |
| R-004 | Exam Schedule Header | Examiner Master | SDHL3 -> SXMENR | Many-to-many via examiner slots | Confirmed | Each of the three slots must reference an existing examiner; cross-school clash scan compares slot numbers against existing rows. |
| R-005 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '1' dispatches to the teacher master (quit-date check); other types to the contract teacher master. |
| R-006 | Examiner Master | Examiner Invigilate Grade | SXMENR -> SXMIVG | One-to-many, read-only | Confirmed | Each examiner may hold several grade windows; at least one must cover the exam date and exam. |
| R-007 | Examiner Invigilate Grade | Grade Master | SXMIVG -> GMGRD | Many-to-one, read-only | Confirmed | The grade entry's exam number must equal the scheduled exam number. |
| R-008 | Exam Code Lookup | Exam Master family | SGMEXML1 -> (exam master) | One-to-one (view) | Inferred | SGMEXML1 is a code-keyed view over the exam master family (file source not staged; inferred from usage). |
| R-009 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only; no data relationship. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Two-scan validation | Duplicate check uses logical SXMSDHL2 (exact key exam+school+date+studio); clash check scans SXMSDH/SDHL3 by date only and filters in-program (skip void, skip non-overlapping, skip same school). |
| Status-gated rows | Schedule rows with status 'V' (void) are ignored by both scans. Other status values are not interpreted by this module: Unable to determine from source code. |
| Time overlap logic | Three overlap conditions (new start inside existing, new end inside existing, new window contains existing) -- but NOT the inverse (existing window contains new window with equal endpoints is caught by the first two). |
| Expiry-zero convention | Invigilate-grade expiry date zero is treated as 99999999 (no expiry). |
| Type dispatch | Examiner type '1' = teacher (quit-date rule applies); any other type = contract teacher (no quit-date rule). |
| Best-effort name resolution | Examiner name resolution never errors on a missing master row -- the name is left blank. |
| No writes on live paths | The only write statement in the program (WRITE WRKEXM) sits in dead code; SXM544 itself stores nothing. Persistence is delegated to SXM553CL (not staged). |
| Dates converted at runtime | Keyed dates are displayed as DD/MM/YYYY (edit word); internal scans use YMD numerics via DAT507. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| Exam file definitions not staged | SXMSDH, SXMSDHL2, SXMSDHL3, SXMENR, SXMIVG, GMSTD, XMSTD, GMBSE, GMGRD, SGMEXML1, STCMST, SXMTCH sources are absent from staging. Full layouts and key definitions cannot be confirmed; fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| Accept chain not staged | SXM553CL (Cmd07 target) is not staged; the actual schedule creation/grouping cannot be re-implemented from staging alone. | The module's end-to-end create flow is incomplete without it |
| Search programs not staged | SXM533 (studio search) and SXM505 (exam code search) are actively called but their source is unavailable. | Their screens and logic cannot be documented or rebuilt |
| No database-level referential integrity | R-001 to R-007 are application-enforced. | Data integrity risk |
| Dead-code entities | SXMEAPL2 / WRKEXM references exist but are unreachable; migration should confirm they can be dropped. | Low risk; cleanup opportunity |
| Shared date utilities | DATE10, DAT507, SGM525, SST510 are external shared programs required for date display, conversion, and validation. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Exam Schedule Header and validation masters (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM544 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM544 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source SXM544.RPG usage; file sources for exam masters not staged*
*Document standard: Business View v2 | December 2026*