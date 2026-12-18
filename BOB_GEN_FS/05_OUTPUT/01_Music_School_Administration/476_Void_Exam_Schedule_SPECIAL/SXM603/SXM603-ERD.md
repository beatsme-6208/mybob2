# Void Exam Schedule (SPECIAL)
## Entity Relationship Diagram (Business View)
> **Module:** Void Exam Schedule (SPECIAL) (SXM603CL / SXM603) -- S476
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SXMSDH, SXMSDD (renamed SDDLOG), SXMEAP, SXMESJ, GMEXM, SXMECA, SXMENR, SXMTCH, STCMST, SCHUSR, TBLSTR, TBLFLD, MENUCTL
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

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Exam Schedule Batch | SXMSDH | Batch # | Read for display; updated to voided status at end of void |
| Exam Schedule Detail | SXMSDD (access path SDDLOG) | Batch # + Application # | Read + updated to voided; SDDLOG used for cross-batch scan |
| Exam Application | SXMEAP | Application # | Updated to absent status when not shared with another batch |
| Exam Session | SXMESJ | Application # + Session tie | Session times zeroed and audit-stamped for affected applications |
| Examination Master | GMEXM | Exam # | Read for exam name and description display |
| Exam Category | SXMECA | Exam # | Read for the "take all subjects" flag during checks |
| Examiner Assignment | SXMENR | Examiner entry # | Read to resolve examiner number and type for the three display lines |
| Examiner Master | SXMTCH | Examiner # | Read (type '0') to resolve examiner name |
| Teacher Master | STCMST | Teacher # | Read (other types) to resolve examiner name |
| School User | SCHUSR | User # | Read to resolve creator / updater names |
| Store Table | TBLSTR | Store # | Read for centre name |
| Field Table | TBLFLD | Field code + value | Read for schedule status description |
| Menu Control | MENUCTL | -- | Read at start (menu control) |

## 2. ERD Diagrams

### Figure 4 -- Void Exam Schedule (SPECIAL) entity relationships

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAM_SCHEDULE_BATCH ||--o{ EXAM_SCHEDULE_DETAIL : "contains"
    EXAM_SCHEDULE_DETAIL }o--|| EXAM_APPLICATION : "books"
    EXAM_APPLICATION ||--o{ EXAM_SESSION : "has"
    EXAM_SCHEDULE_DETAIL }o--o{ EXAM_SCHEDULE_DETAIL : "cross-batch scan"
    EXAM_APPLICATION }o--|| EXAMINATION_MASTER : "for exam"
    EXAM_SCHEDULE_BATCH }o--|| EXAMINATION_MASTER : "schedules"
    EXAMINATION_MASTER ||--|| EXAM_CATEGORY : "classified by"
    EXAM_SCHEDULE_BATCH ||--o{ EXAMINER_ASSIGNMENT : "assigns"
    EXAMINER_ASSIGNMENT }o--o| EXAMINER_MASTER : "type 0"
    EXAMINER_ASSIGNMENT }o--o| TEACHER_MASTER : "other type"
    EXAM_SCHEDULE_BATCH }o--|| STORE_TABLE : "held at"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_USER : "created by"
    EXAM_SCHEDULE_BATCH }o--|| SCHOOL_USER : "updated by"
    EXAM_SCHEDULE_BATCH }o--|| FIELD_TABLE : "status described by"

    EXAM_SCHEDULE_BATCH {
        string BatchNumber
        string StoreNumber
        date ScheduleDate
        string StudioNumber
        string ExamNumber
        string Status
        time StartTime
        time EndTime
        string CreatedByUser
        string UpdatedByUser
    }
    EXAM_SCHEDULE_DETAIL {
        string BatchNumber
        string ApplicationNumber
        string Status
        string UpdatedByUser
    }
    EXAM_APPLICATION {
        string ApplicationNumber
        string Status
        string UpdatedByUser
    }
    EXAM_SESSION {
        string ApplicationNumber
        string BatchTie
        string SessionTie
        date SessionStartDate
        time SessionStartTime
        date SessionEndDate
        string UpdatedByUser
    }
    EXAMINER_ASSIGNMENT {
        string ExaminerEntryNumber
        string ReturnedNumber
        string ExaminerType
    }
    EXAMINATION_MASTER {
        string ExamNumber
        string ExamName
        string ExamDescription
    }
```

## 3. Entity Definitions

### 3.1 Exam Schedule Batch (SXMSDH)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric(8) | Examination Schedule Batch # (the module's key input) |
| SXSSTR | numeric(3) | Store / centre number |
| SXSDTE | date | Schedule date |
| SXSSTD | numeric(3) | Examination studio number |
| SXEXMN | numeric(6) | Examination code |
| SXSSTS | char(1) | Batch status ('V' = voided; the module sets this at end of void) |
| SXSSTI / SXSETI | numeric(4) | Schedule start / end time |
| SXEB1S / SXEB1E | numeric(4) | Tea break 1 start / end time |
| SXELCS / SXELCE | numeric(4) | Lunch start / end time |
| SXEB2S / SXEB2E | numeric(4) | Tea break 2 start / end time |
| SXHCID / SXHCTI / SXHCDT | mixed | Created-by user #, time, date |
| SXHUID / SXHUTI / SXHUDT | mixed | Updated-by user #, time, date (set to void user on void) |

### 3.2 Exam Schedule Detail (SXMSDD, access path SDDLOG)

| Field | Type | Business meaning |
|---|---|---|
| SXSBCH | numeric(8) | Batch # the detail belongs to |
| SXDAP# | numeric | Candidate application # |
| SXDSTS | char(1) | Detail status ('V' set by this module; 'C' = completed, 'S' = scheduled) |
| SXDUDT / SXDUTI / SXDUID | mixed | Void date / time / user stamp |

SDDLOG is a renamed key access path over SXMSDD used to scan for the same application number
in other batches.

### 3.3 Exam Application (SXMEAP)

| Field | Type | Business meaning |
|---|---|---|
| SXEAP# (application #) | numeric | Candidate application # (key from the detail row) |
| SXESTS | char(1) | Application status; set to 'A' (absent) by this module |
| SXEUDT / SXEUTI / SXEUID | mixed | Absent-mark date / time / user stamp |

### 3.4 Exam Session (SXMESJ)

| Field | Type | Business meaning |
|---|---|---|
| SXSBT# | numeric | Batch tie # (zeroed when it matches the voided batch) |
| SXSTD# | numeric | Session tie # (zeroed with the batch tie) |
| SXSSDT | date | Session start date (zeroed) |
| SXSSSD | time | Session start time (zeroed) |
| SXSSED | date | Session end date (zeroed) |
| SXSUDT / SXSUTI / SXSUID | mixed | Clear date / time / user stamp |

### 3.5 Examiner Assignment (SXMENR)

| Field | Type | Business meaning |
|---|---|---|
| (entry # EN1/EN2/EN3) | numeric(8) | Examiner entry number keyed from the batch's examiner slots |
| SXRTNU | numeric(5) | Returned examiner / teacher number |
| SXETTY | char(1) | Examiner type ('0' = examiner master, otherwise teacher master) |

### 3.6 Supporting entities

- **Examination Master (GMEXM):** exam name (SXMSNM) and description (SXMNAM) for display.
- **Exam Category (SXMECA):** "take all subjects" flag (SXEASF) read during checks.
- **Examiner Master (SXMTCH) / Teacher Master (STCMST):** name components joined by SST508.
- **School User (SCHUSR):** SCHNAM resolved for creator / updater names.
- **Store Table (TBLSTR):** STSHRT resolved for the centre name.
- **Field Table (TBLFLD):** TBLDSC resolved for the status description (key = 'SXSSTS' + status).

## 4. Relationship Descriptions

- An **Exam Schedule Batch** contains many **Exam Schedule Details** (one per candidate).
- Each **Exam Schedule Detail** books one **Exam Application**; the module voids the detail and
  may mark the application absent.
- An **Exam Application** has zero or more **Exam Session** rows; the module clears the
  session times of affected applications.
- A detail's application number is scanned across **Exam Schedule Detail** (via SDDLOG) to
  detect another batch still scheduling the same application (fundamental-exam protection).
- The batch references an **Examination Master** (exam), which is classified by an **Exam
  Category**; the batch also holds up to three **Examiner Assignment** slots resolving to an
  **Examiner Master** (type '0') or a **Teacher Master** (other types).
- The batch is held at a **Store** and carries creator / updater **School User** stamps; its
  status is described by a **Field Table** entry.

## 5. Key Design Notes

- SXMSDD is opened update-capable (UF) and is written once per non-voided detail row; the
  renamed access path SDDLOG supports the cross-batch application scan without a second
  physical file.
- SXMEAP and SXMESJ are also opened UF; the module writes them only for applications not
  shared with another still-scheduled batch.
- SXMSDH is written last, after all details are processed, so the header void reflects a fully
  processed batch.
- All writes carry the current system date (CURYMD, from DAT507) and time (PTIME) plus the
  signed-on user number (INNUMB, from the CLP parameter).

## 6. Known Gaps and Migration Notes

- SXMSDDL1 is declared in the file table but no logic reference is found in the staged source.
- The physical definitions of the SX*/GM* files are not staged; field meanings are inferred
  from RPG/DSPF usage. Full layouts: "Unable to determine from source code."
- SXM542 (Cmd 03 display-only view) is not staged; its behaviour beyond the call parameters is
  "Unable to determine from source code."
- Status-code semantics ('S', 'C', 'V', 'A') are inferred from error texts and comments.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source above) |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View ERD from staged sources (S476) |