# Exam Schedule Details Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** Exam Schedule Details Enquiry (SXM541CL / SXM541)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSDH, TBLSTR, SGMEXM, SXMENR, SXMTCH, STCMST, SCHUSR, TBLFLD, MENUCTL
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

Nine database files are accessed by the SXM541 module. The central entity is the
**Examination Schedule Batch Header** record set (SXMSDH), keyed by batch number. All
other files are read-only reference lookups that resolve names and descriptions for the
displayed detail.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Examination Schedule Batch Header | SXMSDH | SCSRC | Batch number (8-digit) -- keyed logical | Central -- chained by the entered batch number; also read sequentially for Roll-Up/Roll-Down stepping |
| Centre Table | TBLSTR | -- (staged in _SUBPROGRAMS) | Centre/store number | Centre short name resolution; 'Licencee' literal fallback when not found |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam short code and exam name resolution |
| Examiner Register | SXMENR | SCSRC | Examiner number | Examiner number/type resolution per examiner line |
| Teacher/Examiner Master | SXMTCH | SCSRC | Number | External examiner name source (type '0') |
| Staff Master | STCMST | SCSRC | Number | Internal staff name source (type not '0') |
| School User File | SCHUSR | -- (staged in _SUBPROGRAMS) | User id | Create/update user name resolution |
| Field Description Table | TBLFLD | MMSRC | Field id + value | Batch status description resolution |
| System Control | MENUCTL | CTLSRC | (chain on key 1) | Screen header and footer text |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Schedule Batch Header and Reference Files

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHEDULE_BATCH {
        numeric BatchNumber PK
        numeric CentreNumber
        numeric ScheduleDate
        numeric StudioNumber
        numeric ExamNumber FK
        numeric ScheduleStartTime
        numeric ScheduleEndTime
        numeric TeaBreak1Start
        numeric TeaBreak1End
        numeric LunchStart
        numeric LunchEnd
        numeric TeaBreak2Start
        numeric TeaBreak2End
        string BatchStatus
        numeric Examiner1Number FK
        numeric Examiner2Number FK
        numeric Examiner3Number FK
        numeric CreatedBy
        numeric CreatedDate
        numeric CreatedTime
        numeric UpdatedBy
        numeric UpdatedDate
        numeric UpdatedTime
    }
    CENTRE {
        numeric CentreNumber PK
        string CentreShortName
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamShortCode
        string ExamName
    }
    EXAMINER_REGISTER {
        numeric ExaminerNumber PK
        numeric RegisterNumber
        string ExaminerType
    }
    TEACHER_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    STAFF_MASTER {
        numeric Number PK
        string FirstName
        string LastName
        string OtherName
    }
    SCHOOL_USER {
        numeric UserId PK
        string UserName
    }
    FIELD_DESCRIPTION {
        string FieldId
        string FieldValue
        string Description
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    SCHEDULE_BATCH }o--|| CENTRE : "held at centre"
    SCHEDULE_BATCH }o--|| EXAM_MASTER : "for exam"
    SCHEDULE_BATCH }o--o| EXAMINER_REGISTER : "examiner 1-3"
    EXAMINER_REGISTER }o--o| TEACHER_MASTER : "external name src"
    EXAMINER_REGISTER }o--o| STAFF_MASTER : "internal name src"
    SCHEDULE_BATCH }o--o| SCHOOL_USER : "created/updated by"
    FIELD_DESCRIPTION }o--|| SCHEDULE_BATCH : "status description for"
    SYSTEM_CONTROL ||--o{ SCHEDULE_BATCH : "screen header for"
```

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Examination Schedule Batch Header (SXMSDH)

**Purpose:** One record per examination schedule batch. Read-only in this module;
chained by batch number for detail load and read sequentially (with SETLL/SETGT
repositioning) for Roll-Up/Roll-Down stepping.

> **Gap:** the SXMSDH file source is not staged. The fields below are those provable
> from SXM541.RPG usage and the display file only. Full record layout: Unable to
> determine from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | SXSBCH | Numeric 8 | PK (inferred) | SETLL/chain key; displayed as "Examination Batch#" |
| Centre Number | SXSSTR | Numeric 3 (inferred) | -- | Chained against the Centre Table |
| Schedule Date | SXSDTE | Numeric 8 | -- | YMD; converted to DMY for display via DAT507 |
| Studio Number | SXSSTD | Numeric 3 (inferred) | -- | Displayed as "Examination Studio" |
| Exam Number | SXEXMN | Numeric 6 (inferred) | FK | Chained against the Exam Master |
| Schedule Start Time | SXSSTS | Numeric 4 (inferred) | -- | HHMM; colon-edited for display |
| Schedule End Time | SXSETI | Numeric 4 (inferred) | -- | HHMM |
| Tea Break 1 Start / End | SXEB1S / SXEB1E | Numeric 4 (inferred) | -- | HHMM |
| Lunch Start / End | SXELCS / SXELCE | Numeric 4 (inferred) | -- | HHMM |
| Tea Break 2 Start / End | SXEB2S / SXEB2E | Numeric 4 (inferred) | -- | HHMM |
| Batch Status | (status field moved to SCHSTS) | Character 1 | -- | The staged source uses the same field name here as for the schedule start time (line 189 vs 181); exact physical field: Unable to determine from source code |
| Examiner 1/2/3 Number | SXEEM1 / SXEEM2 / SXEEM3 | Numeric 8 (inferred) | FK | One per examiner line |
| Create User Id | (creator id field) | Numeric 5 (inferred) | -- | Chained against the School User File |
| Create Date / Time | (creator date/time fields) | Numeric 8 / 6 | -- | Date converted YMD -> DMY via DAT507 |
| Update User Id | (updater id field) | Numeric 5 (inferred) | -- | Chained against the School User File |
| Update Date / Time | (updater date/time fields) | Numeric 8 / 6 | -- | Date converted YMD -> DMY via DAT507 |

---

### 3.2 Centre Table (TBLSTR)

**Purpose:** Store/centre register. Read-only; chained by centre number to resolve the
centre short name. Staged at `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Centre/Store Number | (store number key) | Numeric 3 (inferred) | PK (inferred) | Chain key = batch header centre number |
| Centre Short Name | STSHRT | Character 8 | -- | Displayed as centre name; fallback literal 'Licencee' when record missing |

---

### 3.3 Exam Master (SGMEXM)

**Purpose:** Register of exams. Read-only; chained by exam number (best effort).

> **Gap:** the SGMEXM file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | SXEXMN (header side) / chain key | Numeric 6 | PK (inferred) | Chain key |
| Exam Short Code | SXMSNM | Character 8 | -- | Displayed as "Examination Code" |
| Exam Name | SXMNAM | Character 40 (inferred) | -- | Displayed as exam description |

---

### 3.4 Examiner Register (SXMENR)

**Purpose:** Examiner reference file. Read-only; chained by examiner number for each of
the three examiner lines (best effort).

> **Gap:** the SXMENR file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | (chain key) | Numeric | PK (inferred) | = header examiner number (SXEEM1/2/3) |
| Register Number | SXRTNU | Numeric 5 (inferred) | -- | Displayed as examiner number |
| Examiner Type | SXETTY | Character 1 | -- | '0' = external (teacher/examiner master); otherwise internal (staff master) |

---

### 3.5 Teacher/Examiner Master (SXMTCH)

**Purpose:** External examiner name source. Read-only; chained by number when examiner
type is '0'.

> **Gap:** the SXMTCH file source is not staged. Fields below are provable from usage.
> The program header notes the address fields were widened from 30 to 40 characters on
> 18-Feb-2011.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Number | (chain key) | Numeric | PK (inferred) | Chain key = examiner number |
| First / Last / Other Name | SXFNAM / SXLNAM / SXONAM | Character (inferred) | -- | Fed to SST508 to build the 40-char display name |

---

### 3.6 Staff Master (STCMST)

**Purpose:** Internal staff name source. Read-only; chained by number when examiner type
is not '0'.

> **Gap:** the STCMST file source is not staged. Fields below are provable from usage.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Number | (chain key) | Numeric | PK (inferred) | Chain key = examiner number |
| First / Last / Other Name | STFNAM / STLNAM / STONAM | Character (inferred) | -- | Fed to SST508 to build the 40-char display name |

---

### 3.7 School User File (SCHUSR)

**Purpose:** User-name directory. Read-only; chained by user id to resolve the display
name behind the create and update user ids. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged copy).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Id | (chain key) | Numeric 5 (inferred) | PK (inferred) | = header creator/updater id |
| User Name | SCHNAM | Character 40 (inferred) | -- | Displayed next to the audit trail |

---

### 3.8 Field Description Table (TBLFLD)

**Purpose:** Shared field-description table. Read-only; chained by field identifier plus
value to resolve the batch status description. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf` (staged copy; keyed logical TBLFLDL1 also
staged).

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Id | FLD1 (key part) | Character 6 | PK part (inferred) | Literal 'SXSSTS' in this module |
| Field Value | FLD2 (key part) | Character 6 | PK part (inferred) | The batch status character |
| Description | TBLDSC | Character 35 (inferred) | -- | Displayed next to the status code; blank when not found |

---

### 3.9 System Control (MENUCTL)

**Purpose:** Provides the centred system name and screen footer title shown on the
screen. Accessed as a single control record (chain on key 1). Read-only. Source:
`01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header row 1 |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no
database-level foreign key constraints on any of these files.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Examination Schedule Batch Header | Centre Table | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | Centre number chains the centre table for the short name; missing record shows the literal 'Licencee'. |
| R-002 | Examination Schedule Batch Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only, best effort | Confirmed | Exam number resolves exam short code and name; missing record leaves both blank. |
| R-003 | Examination Schedule Batch Header | Examiner Register | SXMSDH -> SXMENR | Many-to-one x3, read-only, best effort | Confirmed | Each of the three examiner numbers chains the examiner register for number/type. |
| R-004 | Examiner Register | Teacher/Examiner Master | SXMENR -> SXMTCH | Many-to-one, read-only, best effort | Confirmed | Examiner type '0' chains the teacher/examiner master; SST508 builds the display name. |
| R-005 | Examiner Register | Staff Master | SXMENR -> STCMST | Many-to-one, read-only, best effort | Confirmed | Examiner type not '0' chains the staff master; SST508 builds the display name. |
| R-006 | Examination Schedule Batch Header | School User File | SXMSDH -> SCHUSR | Many-to-one x2, read-only, best effort | Confirmed | Create and update user ids resolve display names. |
| R-007 | Field Description Table | Examination Schedule Batch Header | TBLFLD -> SXMSDH | One-to-one lookup | Confirmed | Field id 'SXSSTS' + status character resolves the status description. |
| R-008 | Examination Schedule Batch Header | System Control | SXMSDH -> MENUCTL | n/a (screen header) | Confirmed | Header/footer text read once at startup. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Single-record enquiry | No subfile: one batch number in, one full detail form out. |
| Dual-role batch file access | Chain by number for detail load; positioned sequential reads (SETLL/READ for Roll-Up, SETGT/READP for Roll-Down) for stepping, with wrap-around only on Roll-Down. |
| 'Licencee' literal fallback | Centre not found in TBLSTR shows hard-coded 'Licencee' (2011 modification per program header). |
| Three-fold examiner resolution | Each examiner line repeats the same pattern: register lookup, then master lookup by type, then SST508 name assembly. |
| Best-effort lookups | Every reference lookup (exam, examiner masters, user names, status description) blanks the field on miss -- no error branching except the two ERR messages. |
| Dates converted at runtime | Stored YMD dates converted to DMY by DAT507 for display; times stay numeric with colon edit words. |
| Commented-out files | XMEAP and XMSDD file declarations are commented out in the staged source -- not live dependencies. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SXMSDH file definition not staged | The central entity's physical/logical source is absent from staging. Full layout, key definition, and record length cannot be confirmed. | Migration risk -- file must be recovered or rebuilt from the live system |
| SGMEXM / SXMENR / SXMTCH / STCMST not staged | Reference file layouts inferred from usage only. | Migration risk |
| Status field naming ambiguity | The staged source uses one field name for both the start-time move (line 181) and the status move (line 189); the physical status field cannot be confirmed. | Verify against live record layout |
| Cmd07/SXM542 branch | The display-only branch calls SXM542 (not staged) and its entry indicator (KG) is never set in the staged source. | Confirm reachability on live system before migration |
| No database-level referential integrity | R-001 to R-007 are application-enforced. | Data integrity risk |
| Shared utilities | SGM580, SST508, DATE10, DAT507 are external shared programs required for authority, names, and dates. | Deployment dependency on utility library |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Schedule Batch Header and reference files (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM541 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM541 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged sources: TBLSTR.pf, SCHUSR.pf, TBLFLD.pf; SXMSDH/SGMEXM/SXMENR/SXMTCH/STCMST layouts partially inferred from SXM541.RPG (file sources not staged)*
*Document standard: Business View v2 | December 2026*