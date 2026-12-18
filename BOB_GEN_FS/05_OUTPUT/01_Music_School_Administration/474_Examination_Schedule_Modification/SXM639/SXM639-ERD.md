# Examination Schedule Modification
## Entity Relationship Diagram (Business View)

> **Module:** Examination Schedule Modification (SXM639CL / SXM639)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC
> **Physical Files:** SXMSDH, TBLSTR, SGMEXM, SXMENR, STCMST, SXMTCH, SCHUSR, TBLFLD,
> MENUCTL (commented out: XMEAP, XMSDD)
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

Nine files are live in the SXM639 module. The central entity is the **Exam Schedule
Header** (SXMSDH): the batch record keyed by the Examination Batch#. Every other file is
a read-only reference used to resolve display data (names, descriptions, audit user
names). Two further declarations (XMEAP, XMSDD) are commented out and never accessed.
The module performs no writes.

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| Exam Schedule Header | SXMSDH | SCSRC | Batch number (SXSBCH field) | The batch record retrieved on Enter; also scanned by the Cmd02 helper path |
| School Master | TBLSTR | SCSRC (JDA Store Table) | Store number | Centre short name (default 'Licencee' on miss) |
| Exam Master | SGMEXM | SCSRC | Exam number | Exam code and name resolution |
| Examiner Master | SXMENR | SCSRC | Examiner number | Examiner real number and type per slot |
| Teacher Master | STCMST | SCSRC | Teacher number | Name source for non-'0' examiner types |
| Contract Teacher Master | SXMTCH | SCSRC | Contract teacher number | Name source for '0' examiner types |
| Schedule User | SCHUSR | SCSRC | User ID | Creation/update user names (audit trail) |
| Field Lookup | TBLFLD | MMSRC | Field name + value | Batch status description (keyed 'SXSSTS' + status) |
| System Control | MENUCTL | CTLSRC | (chain key 1) | Screen header and footer text |
| Exam Applications (commented) | XMEAP | -- | -- | Declared as comment only; never accessed |
| Schedule Detail (commented) | XMSDD | -- | -- | Declared as comment only; never accessed |

---

## 2. ERD Diagrams

> **Note:** The Mermaid source below uses business-friendly entity names in UPPER_SNAKE
> (never the physical file names). The physical file name appears only in the metadata
> block, the Entity Overview table, and the Entity Definitions headings.

---

### Figure 4 -- Core Structure: Schedule Batch Review and Name Resolution

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_HEADER {
        numeric BatchNumber PK
        numeric SchoolNumber
        numeric ScheduleYMD
        numeric StudioNumber
        numeric ExamNumber
        numeric StartTime
        numeric EndTime
        numeric TeaBreak1Start
        numeric LunchStart
        numeric TeaBreak2Start
        string ScheduleStatus
        numeric Examiner1
        numeric Examiner2
        numeric Examiner3
        numeric CreatedBy
        numeric CreatedTime
        numeric CreatedDate
        numeric UpdatedBy
        numeric UpdatedTime
        numeric UpdatedDate
    }
    SCHOOL_MASTER {
        numeric StoreNumber PK
        string StoreName
        string ShortName
    }
    EXAM_MASTER {
        numeric ExamNumber PK
        string ExamCode
        string ExamName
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
    }
    CONTRACT_TEACHER_MASTER {
        numeric ContractTeacherNumber PK
        string FamilyName
        string GivenNames
        string OtherNames
    }
    SCHEDULE_USER {
        string UserID PK
        string UserName
    }
    FIELD_LOOKUP {
        string FieldName
        string FieldValue
        string FieldDescription
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    EXAM_SCHEDULE_HEADER }o--|| SCHOOL_MASTER : "held at centre"
    EXAM_SCHEDULE_HEADER }o--|| EXAM_MASTER : "references exam"
    EXAM_SCHEDULE_HEADER }o--o{ EXAMINER_MASTER : "staffed by examiners"
    EXAM_SCHEDULE_HEADER }o--|| FIELD_LOOKUP : "status described by"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "created by user"
    EXAM_SCHEDULE_HEADER }o--|| SCHEDULE_USER : "updated by user"
    EXAMINER_MASTER ||--o| TEACHER_MASTER : "non zero type is teacher"
    EXAMINER_MASTER ||--o| CONTRACT_TEACHER_MASTER : "type zero is contract"
    SYSTEM_CONTROL ||--o{ EXAM_SCHEDULE_HEADER : "screen header for"
```

> **Rendering note:** the EXAMINER_MASTER relationships reflect this module's inverted
> type test (type '0' = contract teacher; any other type = teacher). All relationships
> are application-level read-only resolutions, not stored foreign keys.

---

## 3. Entity Definitions

Each table shows the business field name, the physical field name where provable from
this module's source, data type where provable, and a note. Fields marked "Unable to
determine from source code" are not provable from the staged sources.

---

### 3.1 Exam Schedule Header (SXMSDH)

**Purpose:** The exam schedule records. Chained on the Examination Batch# (ES#) to
retrieve the batch record; also positioned/scanned for the batch-number resolution after
the Cmd02 search. Fields below are provable from SXM639.RPG usage only.

> **Gap:** the SXMSDH file source is not staged. Full record layout: Unable to determine
> from source code.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Batch Number | ES# / SXSBCH | Numeric 8,0 (inferred) | Chain key | The keyed Examination Batch#; SXSBCH read back by the Cmd02 scans |
| School Number | SXSSTR | Numeric 3,0 (inferred) | -- | Chained to the School Master |
| Schedule Date (YMD) | SXSDTE | Numeric 8,0 (inferred) | -- | Converted to DD/MM/YYYY for display |
| Studio Number | SXSSTD | Numeric 3,0 (inferred) | -- | Displayed as-is |
| Exam Number | SXEXMN | Numeric 6,0 (inferred) | -- | Chained to the Exam Master |
| Schedule Start Time | SXSSTI | Numeric 4,0 (inferred) | -- | Display edit '  :  ' |
| Schedule End Time | SXSETI | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 1 Start / End | SXEB1S / SXEB1E | Numeric 4,0 (inferred) | -- | -- |
| Lunch Start / End | SXELCS / SXELCE | Numeric 4,0 (inferred) | -- | -- |
| Tea Break 2 Start / End | SXEB2S / SXEB2E | Numeric 4,0 (inferred) | -- | -- |
| Schedule Status | SXSSTS | Character 1 | -- | Must be 'S' for modification; described via Field Lookup |
| Examiner Slot 1 | SXEEM1 | Numeric 8,0 (inferred) | -- | Chained to the Examiner Master |
| Examiner Slot 2 | SXEEM2 | Numeric 8,0 (inferred) | -- | -- |
| Examiner Slot 3 | SXEEM3 | Numeric 8,0 (inferred) | -- | -- |
| Created By / Time / Date | SXHCID / SXHCTI / SXHCDT | Numeric (inferred) | -- | Audit trail; names from Schedule User |
| Updated By / Time / Date | SXHUID / SXHUTI / SXHUDT | Numeric (inferred) | -- | Audit trail; names from Schedule User |

---

### 3.2 School Master (TBLSTR)

**Purpose:** JDA Store Table -- register of schools/stores. Read-only. Centre short name
for display; on a chain miss the literal 'Licencee' is shown.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Store Number | STRNUM | Numeric 3,0 | PK | The schedule's school |
| Store Name | STRNAM | Character 30 | -- | Not displayed |
| Short Name | STSHRT | Character 8 | -- | Displayed as the centre name; 'Licencee' fallback |

---

### 3.3 Exam Master (SGMEXM)

**Purpose:** Exam master keyed by exam number. Read-only. Resolves the exam code and
name for display (note: this module uses SGMEXM, not the SGMEXML1 code lookup used by
the create modules).

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Exam Number | chain field | Numeric 6,0 (inferred) | PK (inferred) | From the schedule record |
| Exam Code | SXMSNM | Character (inferred) | -- | Displayed as EXAM |
| Exam Name | SXMNAM | Character (inferred) | -- | Displayed as EXMDSC |

---

### 3.4 Examiner Master (SXMENR)

**Purpose:** Register of examiners. Read-only. Chained for each of the three slots.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Examiner Number | chain field | Numeric 8,0 (inferred) | PK (inferred) | From the schedule record |
| Examiner Real Number | SXRTNU | Numeric 5,0 (inferred) | -- | Displayed as EXMN1/2/3 |
| Examiner Type | SXETTY | Character 1 | -- | '0' = contract teacher; any other type = teacher (inverted vs create modules) |

---

### 3.5 Teacher Master (STCMST) and Contract Teacher Master (SXMTCH)

**Purpose:** Name sources for examiner display, dispatched by examiner type (here type
'0' = contract teacher, else teacher -- inverted from the create modules). SST508 formats
the name from the three name parts. Missing records leave the name blank.

> **Gap:** file sources are not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Teacher Number | chain field | Numeric 5,0 (inferred) | PK (inferred) | Examiner real number chained |
| Family / Given / Other Names | STFNAM / STLNAM / STONAM | Character 12/16/16 | -- | SST508 inputs; result SNAME (40) |
| Contract teacher names | SXFNAM / SXLNAM / SXONAM | Character 12/16/16 | -- | Same pattern for type '0' examiners |

---

### 3.6 Schedule User (SCHUSR)

**Purpose:** User register. Read-only. Resolves the creation and update user IDs to
names for the audit display.

> **Gap:** file source is not staged. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User ID | chain field | Character/numeric (inferred) | PK (inferred) | Created-by / updated-by IDs |
| User Name | SCHNAM | Character (inferred) | -- | Displayed as CRENAM / UPDNAM |

---

### 3.7 Field Lookup (TBLFLD)

**Purpose:** Generic field-description lookup. Read-only. Chained with the literal field
name 'SXSSTS' plus the batch status value to resolve the status description.
Available in MMSRC per project dependency rules.

> **Gap:** file source is not staged here. Fields below are provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Field Name | FLD1 | Character 6 | PK part (inferred) | Literal 'SXSSTS' |
| Field Value | FLD2 | Character 6 | PK part (inferred) | The status character |
| Field Description | TBLDSC | Character (inferred) | -- | Displayed as STSDSC |

---

### 3.8 System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text. Chained on key 1 at
startup. Read-only. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUCTL.pf` (staged copy).

| Business Field Name | Physical Field | Type | Notes |
|---|---|---|---|
| System Name Centred | CTLCTR | Character 40 | Displayed in the screen header (row 1, col 18) |
| Screen Title | CTLSCR | Character 78 | Footer line displayed at row 21 |

---

### 3.9 Commented-Out Entities: XMEAP, XMSDD

Declared as comments only (lines 11 and 14 of the RPG source). Never accessed. Layouts:
Unable to determine from source code.

---

## 4. Relationship Descriptions

All relationships in this module are **application-enforced, read-only resolutions**.
There are no database-level foreign key constraints and no writes.

| ID | From (Business Entity) | To (Business Entity) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Exam Schedule Header | School Master | SXMSDH -> TBLSTR | Many-to-one, read-only | Confirmed | Centre short name resolved; 'Licencee' fallback on miss. |
| R-002 | Exam Schedule Header | Exam Master | SXMSDH -> SGMEXM | Many-to-one, read-only | Confirmed | Exam code/name resolved on the schedule's exam number. |
| R-003 | Exam Schedule Header | Examiner Master | SXMSDH -> SXMENR | Many-to-many via examiner slots | Confirmed | Each slot's real number and type resolved. |
| R-004 | Examiner Master | Teacher / Contract Teacher Master | SXMENR -> STCMST / SXMTCH | One-to-zero-or-one, read-only | Confirmed | Type '0' = contract teacher; other types = teacher (inverted test). |
| R-005 | Exam Schedule Header | Field Lookup | SXMSDH -> TBLFLD | Many-to-one, read-only | Confirmed | Status description resolved ('SXSSTS' + status value). |
| R-006 | Exam Schedule Header | Schedule User | SXMSDH -> SCHUSR | Many-to-one, read-only (x2) | Confirmed | Created-by and updated-by names resolved. |
| R-007 | System Control | Exam Schedule Header | MENUCTL -> screen | n/a (screen header) | Confirmed | Header/footer text only. |

---

## 5. Key Design Notes

| Note | Detail |
|---|---|
| Read-only front end | The sole input is the batch number; every schedule field is output-only; no write operations exist in the program. |
| Status gate | Only batches in status 'S' pass; all others are refused before display data is used for modification. |
| Inverted type test | Type '0' = contract teacher here (create modules treat type '1' = teacher). |
| Licencee fallback | A missing school record shows the literal 'Licencee' rather than an error. |
| Audit display | Creation/update IDs, names, dates, and times are all resolved and shown; dates converted via DAT507. |
| No authority check | Unlike the create modules, this module performs no SGM527 per-school check. |

---

## 6. Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SXMSDH and master layouts not staged | SXMSDH, SGMEXM, SXMENR, STCMST, SXMTCH, SCHUSR, TBLSTR, TBLFLD sources are absent from staging. Fields above are inferred from usage. | Migration risk -- files must be recovered or rebuilt from the live system |
| SXM558 / SXM640 not staged | The batch search and the "Accept to View Detail" action are undocumented. | The module's end-to-end modify flow is incomplete without them |
| PRGNM anomaly | SGM580 is called with 'SXM541'; authority keying cannot be confirmed from source. | Security review item |
| Examiner name defects | Slot 2 contract-teacher name moved to slot 1 field; slot 3 teacher name never moved. | Display defects; fix before migration |
| Commented-out declarations | XMEAP / XMSDD never accessed; migration can drop them. | Low risk; cleanup opportunity |

---

## Diagram File Index

| File | Section | Description |
|---|---|---|
| `diagrams/fig4_erd.jpg` | Figure 4 | Core structure: Schedule Batch Review and name resolution (to be rendered separately) |

> **To embed in Word or PowerPoint:** Insert > Pictures > from the `diagrams\` folder once
> the image has been rendered from the Mermaid source above.

---

## Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial ERD for SXM639 from staged source |
| 2.0 | December 2026 | Entity names in Mermaid diagram changed to business terms in UPPER_SNAKE per Business View v2 mandate |

---

*End of SXM639 ERD -- Business View v2.0*
*Physical field names confirmed from local reads of staged source SXM639.RPG usage; file sources for exam masters not staged*
*Document standard: Business View v2 | December 2026*