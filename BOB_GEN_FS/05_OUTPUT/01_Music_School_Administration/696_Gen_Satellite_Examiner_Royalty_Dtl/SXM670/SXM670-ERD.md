# Gen Satellite Examiner/Royalty Dtl

## Entity Relationship Diagram (Business View)

> **Module:** Gen Satellite Examiner/Royalty Dtl (SXM670CL / SXM670)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SXMSDHL2 (logical), SXMSDD, SGMEXML1 (logical), SFCSTR, TBLSTX, SXMEAP, SXMEPR, MENUCTL, OPTIONX (via staged DAT506); SXM670FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| SATELLITE_EXAM_SCHEDULE_HEADER | SXMSDHL2 (logical, base file not staged) | Exam number (SETLL with the resolved exam number) | The rows being listed: exam status, exam date, school, batch, examination |
| SATELLITE_EXAM_SCHEDULE_DETAIL | SXMSDD (definition not staged) | Batch (SETLL/READ with the batch number) | Per-candidate rows of a batch; detail status and application number feed the candidate count |
| EXAM_CODE_MASTER | SGMEXML1 (logical, base file not staged) | Exam code (CHAIN with the keyed 8-character code) | Exam code, exam number and exam name lookups |
| SATELLITE_SCHOOL | SFCSTR (definition not staged) | School code (CHAIN with the header's school) | School identifier / school display on the list row |
| STAGING_FLAG | TBLSTX (definition not staged) | Table name + table value (6 + 6 characters; chained with the school code) | School flag that excludes flagged schools from the list |
| EXAM_APPLICATION | SXMEAP (definition not staged) | Application number (CHAIN with the detail's application number) | Application status of each counted candidate |
| SATELLITE_EXAMINER | SXMEPR (definition not staged) | School identifier + school + batch (SETLL/READ with the three-part key) | Examiner status 'V' gate per batch |
| MENU_CONTROL | MENUCTL (Available, CTLSRC) | Record 1 (chained without a visible key field) | Header caption at entry |
| YEAR_RANGE_OPTION | OPTIONX (definition not staged; used only inside the staged DAT506) | Keys '9911' and '9912' | From/to year for the exam period year-range check |
| USER | (resolved by SGM580; no physical file in this module) | User ID | Signed-in user; entry access gate only |

Note: this module writes no data file itself. Every business file is
opened for input only; the examiner/royalty detail writing is delegated to
SXM649 (not staged), so the written entity and its fields are "Unable to
determine from source code."

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_CODE_MASTER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER : "exam number"
    SATELLITE_EXAM_SCHEDULE_HEADER ||--o{ SATELLITE_EXAM_SCHEDULE_DETAIL : "batch"
    SATELLITE_EXAM_SCHEDULE_HEADER }|--|| SATELLITE_SCHOOL : "school code"
    SATELLITE_EXAM_SCHEDULE_DETAIL }o--o| EXAM_APPLICATION : "application number"
    SATELLITE_EXAMINER }o--|| SATELLITE_SCHOOL : "school identifier and school code"
    SATELLITE_EXAMINER }o--o| SATELLITE_EXAM_SCHEDULE_HEADER : "batch"
    STAGING_FLAG }o--o| SATELLITE_SCHOOL : "school code as table value, inferred"
    USER ||--o| MENU_CONTROL : "control record chained at entry"
    USER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER : "selects and generates via the module"

    SATELLITE_EXAM_SCHEDULE_HEADER {
        string EXAM_NO PK
        string EXAM_STATUS
        string EXAM_DATE
        string SCHOOL_CODE
        string BATCH_NO
        string EXAMINATION
    }

    SATELLITE_EXAM_SCHEDULE_DETAIL {
        string BATCH_NO PK
        string DETAIL_STATUS
        string APPLICATION_NO
    }

    EXAM_CODE_MASTER {
        string EXAM_CODE PK
        string EXAM_NO
        string EXAM_NAME
    }

    SATELLITE_SCHOOL {
        string SCHOOL_CODE PK
        string SCHOOL_IDENTIFIER
        string SCHOOL_DISPLAY
        string FID
    }

    STAGING_FLAG {
        string TABLE_NAME PK
        string TABLE_VALUE PK
        string SCHOOL_FLAG
    }

    EXAM_APPLICATION {
        string APPLICATION_NO PK
        string APPLICATION_STATUS
    }

    SATELLITE_EXAMINER {
        string SCHOOL_IDENTIFIER PK
        string SCHOOL_CODE PK
        string BATCH_NO PK
        string EXAMINER_STATUS
    }

    MENU_CONTROL {
        string CONTROL_KEY PK
        string CONTROL_CAPTION
        string SCREEN_CAPTION
    }

    YEAR_RANGE_OPTION {
        string OPTION_KEY PK
        string YEAR_VALUE
    }
```

## 3. Entity Definitions

Field names and attributes below are as used by SXM670 (and the staged
DAT506); the physical/logical file definitions of the business files are
not staged, so lengths and key structures are inferred and marked as such.

### 3.1 SATELLITE_EXAM_SCHEDULE_HEADER (SXMSDHL2)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| exam number | numeric (length not staged) | SETLL search key for the whole list load (the resolved exam number from the exam code master) |
| exam status (SXSSTS) | 1 character | Only 'C' rows are listed; other statuses skipped |
| exam date (SXSDTE) | 8-digit year-month-day (the program converts it YMD to DMY for display with the staged DAT507, proving the 8-digit YMD storage) | Its first six digits (year-month) must equal the keyed exam period for the row to be listed |
| school code (SXSSTR) | 3 characters (inferred) | Joined to the staging flag table and to the satellite school master |
| batch (SXSBCH) | 8-digit numeric (inferred) | The list row's batch; search key into the schedule detail and into the examiner file |
| examination (SXEXMN) | 6-digit numeric (inferred) | Shown on the row; passed to the detail and generation programs |

### 3.2 SATELLITE_EXAM_SCHEDULE_DETAIL (SXMSDD)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| batch | numeric (length not staged) | SETLL/READ search key (the header's batch) |
| detail status (SXDSTS) | 1 character | Only 'C' details are candidates for the count |
| application number (SXDAP#) | numeric (length not staged) | CHAIN key into EXAM_APPLICATION |

### 3.3 EXAM_CODE_MASTER (SGMEXML1)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| exam code | 8 characters (the keyed field is 8A) | CHAIN key (Cmd 03 and validation) |
| exam number (SXMNUM) | numeric (length not staged) | Copied into the list-load search key |
| exam name (SXMNAM) | character, at least 40 characters (copied by length into the 40-character name display) | Shown in the exam name display |

### 3.4 SATELLITE_SCHOOL (SFCSTR)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| school code | 3 characters (inferred from the 3-character header field chained against it) | CHAIN key |
| school display (SFLOSN) | 8 characters (copied by length into the 8-character row field) | The row's school value |
| school identifier (SFLOCN) | 3 characters (inferred) | First part of the examiner file key |
| FID (SFLINO) | 3 characters (inferred) | First part of the generation call and the examiner file key |

### 3.5 STAGING_FLAG (TBLSTX)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| table name (TBLNAM) | 6 characters | First key part (a key set of table name + table value is built at start-up but the chain in this program is made directly on the school code) |
| table value (TBLVAL) | 6 characters | Second key part |
| school flag (STBSCI) | 1 character | 'Y' excludes the school's rows from the list |

### 3.6 EXAM_APPLICATION (SXMEAP)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| application number | numeric (length not staged) | CHAIN key (the detail's application number) |
| application status (SXESTS) | 1 character | Only 'C' applications are counted |

### 3.7 SATELLITE_EXAMINER (SXMEPR)

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| school identifier (FID) | 3 characters (inferred) | First part of the three-part key |
| school code | 3 characters (inferred) | Second part of the key |
| batch | 8-digit numeric (inferred) | Third part of the key |
| examiner status (SXPSTS) | 1 character | The row is listed only when at least one record with 'V' exists |

### 3.8 MENU_CONTROL (MENUCTL)

Available (CTLSRC; staged copy in _SUBPROGRAMS).

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| control key | numeric | Record 1 chained at start-up (miss untested) |
| control caption (CTLCTR) | character | Header caption, row 1 col 20 |
| screen caption (CTLSCR) | character | Command-panel caption, row 22 col 2 |

### 3.9 YEAR_RANGE_OPTION (OPTIONX)

Definition not staged; used only inside the staged DAT506.

| Field | Inferred attribute | Observed use / value |
|---|---|---|
| option key | character | Keys '9911' (from year) and '9912' (to year); a missing key falls back to a compile-time default year |
| year value | 4 characters | From / to year bound of the period year-range check |

### 3.10 USER

Resolved by SGM580 (Available, CTLSRC; staged copy in _SUBPROGRAMS). The
controller passes the signed-on profile, user group 'SCH', minimum level 1
and program 'SXM670'; SGM580 consults the school user files (MENUPRF,
SCHUSR, SCHUAL, SCHPAL per the staged SGM580 source) and returns the
cancel code. The interactive program receives no user parameters.

## 4. Relationship Descriptions

1. **EXAM_CODE_MASTER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER** -- one exam
   code (and its exam number) can own many satellite schedule headers; the
   list load is a SETLL on the header logical file by the resolved exam
   number.
2. **SATELLITE_EXAM_SCHEDULE_HEADER ||--o{
   SATELLITE_EXAM_SCHEDULE_DETAIL** -- one batch (one header row) owns many
   candidate detail rows; the candidate count is a SETLL/READ over the
   details of the batch.
3. **SATELLITE_EXAM_SCHEDULE_HEADER }|--|| SATELLITE_SCHOOL** -- each
   header carries a school code that chains to the satellite school
   master; the school display, school identifier and FID come from that
   master (blank display when the chain misses).
4. **SATELLITE_EXAM_SCHEDULE_DETAIL }o--o| EXAM_APPLICATION** -- each
   detail row references one exam application by application number; the
   count only includes details whose application status is 'C'.
5. **SATELLITE_EXAMINER }o--|| SATELLITE_SCHOOL and }o--o|
   SATELLITE_EXAM_SCHEDULE_HEADER** -- examiner records are keyed by
   (school identifier, school, batch), i.e. they reference both the school
   and the header's batch; at least one 'V' examiner record is required
   before a row is listed.
6. **STAGING_FLAG }o--o| SATELLITE_SCHOOL (inferred)** -- the staging
   table is chained with the school code; a row with the school flag 'Y'
   marks a school to be excluded from the list. The table-name
   partitioning of TBLSTX is generic (many tables live in one file), so
   the exact partition name used for schools is "Unable to determine from
   source code."
7. **USER ||--o| MENU_CONTROL** -- the control record is chained once at
   entry for the captions.
8. **USER ||--o{ SATELLITE_EXAM_SCHEDULE_HEADER (via the module)** -- the
   user selects rows; the actual writing is delegated to SXM649 (not
   staged), so no write relationship of this module to any entity is
   provable.

## 5. Key Design Notes

1. **Read-only selection shell.** Every business file F-spec is input-only
   (IF ... DISK). The module's only writes are to its display file. The
   write side of the "generation" is entirely in SXM649.
2. **Date storage convention.** The header exam date is stored as an
   8-digit year-month-day value; the program reads its first six digits
   (year-month) for the period filter and converts the full value to
   day-month-year for the row display. The layout subfields are named in
   two-digit-year style but are used as four-digit-year values.
3. **Status-gated visibility.** A row appears only after four independent
   status gates: header status 'C', period match, at least one 'V'
   examiner, and at least one detail 'C' with application 'C'. Any gate
   failing silently drops the row (no on-screen explanation).
4. **Three-part examiner key.** The examiner file is keyed by (school
   identifier, school, batch); the school identifier and FID both come
   from the satellite school master, so a school that does not resolve in
   SFCSTR can never satisfy the examiner gate (its identifier fields are
   blank).
5. **Display capacity.** The subfile is 12 rows (11 visible + control
   line); the loader has no page loop and the scroll keys are not wired,
   so at most the first 12 qualifying rows are usable on screen.

## 6. Known Gaps and Migration Notes

- All business file definitions (SXMSDHL2 and its base, SXMSDD, SGMEXML1
  and its base, SFCSTR, TBLSTX, SXMEAP, SXMEPR) are not staged: field
  lengths, additional fields, and full key structures are inferred from
  usage only.
- The target entity (or entities) written by SXM649 is "Unable to
  determine from source code." Cross-module observation: the sibling
  reports S697 (SXM678) and S698 (SXM669), staged in the same batch, read
  the examiner royalty detail file SXMEPRL1, which is consistent with
  SXM649 being the writer of that detail data, but this is not provable
  from staged source.
- The TBLSTX partition name used for the school flag is "Unable to
  determine from source code" (the program chains on the school code
  directly; a generic key set is built but never used).
- On migration: replace the indicator-polarity convention of the master
  lookups (see Business Rules Wiki, Known Gaps row 2) with explicit
  found/not-found handling, and add paging or a batch engine for the list
  load.

## 7. Diagram File Index

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 2 |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 (Business View) | 2026-12-21 | Generated for S696 from staged sources (SXM670CL_Gen_Satellite_ExaminerRoyalty_Dtl); ASCII only, no rendered images; mermaid fenced block for the ERD. |

---

*Document standard: Business View v2 | Source session: December 2026*
