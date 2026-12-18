# SXM571 -- Exam Application Detail Enquiry
## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module: S450 | Menu Name: Exam Application Detail Enquiry | Program: SXM571
Built: December 2026 | Standard: Business View v2

> **Module:** Exam Application Detail Enquiry (SXM571, no CLP)
> **Physical Files:** MENUCTL, MENUPRF, SCHUALL1, TBLSTR, SGMEXML1, SXMENR, STCMST,
> SXMTCH, SXMSDH(L2), SXMSDD(L1), SXMEAP(L2), SSTMST, SXMCAN, TBLFLD

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Master | TBLSTR | School Number | Validates the entered school number |
| User School Authority | SCHUALL1 / MENUPRF | User Number + School | Default school for the user; authorisation source |
| Exam Master | SGMEXML1 | Exam Code (internal name) | Validates the exam code; yields internal exam number |
| Examiner Master | SXMENR | Examiner Id | Validates Examiner Id in mode 1 |
| Teacher Master (Student) | STCMST | Teacher # (type '1') | Validates teacher number in mode 2 |
| Teacher Master (Non-Student) | SXMTCH | Teacher # (type '0') | Validates teacher number in mode 2 |
| Exam Schedule Detail Header | SXMSDH (via SXMSDHL2) | Exam + School + Period Start | Mode 1 search driver (period window) |
| Exam Schedule Detail | SXMSDD (via SXMSDDL1) | Schedule Branch + Seq | Mode 1 detail rows; void filter |
| Exam Application | SXMEAP (via SXMEAPL2) | Application # | Mode 2 search driver; application data for both modes |
| Student Master | SSTMST | Student Number | Candidate name for type '1' |
| Non-Student / Candidate Master | SXMCAN | Candidate Number | Candidate name for other types |
| Grade | SGMGRD (via chain) | Grade Name | Grade name per application row |
| Teacher Type Table | TBLFLD (STCTTY) | Table + Value | '?' prompt for teacher type |
| System Control | MENUCTL | Key 1 | Screen header text |

All access is read-only (chain / SETLL / READE / READ).

---

## 2. Entity Definitions

### 2.1 School Master (TBLSTR)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLSTR.pf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field) | Numeric 3 | PK | Chain target for validation; error "Please eneter a valid school number." |

### 2.2 User School Authority (MENUPRF / SCHUALL1)

Sources: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf`, `SCHUALL1.lf`.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| User Profile | USERID | Character | Key | Chain on job user profile -> internal user number (zero if absent) |
| User Number | INUSR# | Numeric | -- | Passed to the school-authority check SGM527 |
| School Number | STRNUM | Numeric | -- | First school on the user's list -> default WTRNUM |

### 2.3 Exam Master (SGMEXML1)

Not staged. Chain target for the exam-code validation; on success the internal exam
number (SXMNUM) is set from the entered code (WXMSNM). Layout: Unable to determine from
source code.

### 2.4 Examiner Master (SXMENR)

Not staged. Chain target for the Examiner Id validation in mode 1; miss -> "Examiner Id
is not valid." Layout: Unable to determine from source code.

### 2.5 Teacher Masters (STCMST / SXMTCH)

STCMST staged at `01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\STCMST.pf`; SXMTCH
not staged. Chain on the teacher number; STCMST for type '1', SXMTCH for type '0'; miss
-> "Teacher # is not valid."

### 2.6 Exam Schedule Detail Header (SXMSDH, via SXMSDHL2)

Not staged. Mode 1 driver. Read positions: internal exam number + school number, then
period start date (WXSTRD = period YYYYMM01). Records with schedule date (SXSDTE) beyond
WXENDD (start + 30 days) are skipped. Examiner filter compares schedule examiner fields
(SXEEM1/2/3) against the entered Examiner Id. Layout fields: Unable to determine from
source code.

### 2.7 Exam Schedule Detail (SXMSDD, via SXMSDDL1)

Not staged. Read on schedule branch (SXSBCH); records with status 'V' (void) are skipped.
Carries the detail sequence used by the detail popup call.

### 2.8 Exam Application (SXMEAP, via SXMEAPL2)

Not staged. Mode 2 driver: positioned on school number + exam period, skipping voided
applications (SXESTS='V'), filtered by teacher number/type and internal exam number.
Also chained directly in mode 1 to attach application data (status SXESTS, attendance
SXEATT, result SXEORS, candidate number SXNUMB, application type SXTYPE, teacher
SXETCH/SXETTY) to each schedule detail.

### 2.9 Candidate Masters (SSTMST / SXMCAN)

Both staged in `_SUBPROGRAMS`. Chain on the candidate number (YXNUMB) by application
type: '1' -> Student Master, other -> Non-Student / Candidate Master. Three name parts
feed SST508 for the display name.

### 2.10 Teacher Type Table (TBLFLD, STCTTY)

Source: `01_SOURCE_FILE\_SUBPROGRAMS\TBLFLD.pf`. '?' in the teacher-type field opens the
STCTTY prompt (TBLF03); picked value validated with TBLF04; invalid -> "Teacher type is
not valid."

---

## 3. Relationship Descriptions

All relationships are application-enforced; no database-level constraints are provable
from the staged sources.

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | User | School | MENUPRF -> SCHUALL1 -> TBLSTR | Many-to-one lookup | Confirmed | User's schools validated; first school is the default |
| R-002 | User + School | Authorisation | SGM527 | Many-to-one check | Confirmed | Per-school access gate before search |
| R-003 | Exam | Exam Applications | SGMEXML1 -> SXMEAP | One-to-many | Confirmed | Internal exam number filters applications |
| R-004 | Exam Schedule Header | Exam Schedule Detail | SXMSDH -> SXMSDD | One-to-many | Confirmed | Mode 1: details read on schedule branch |
| R-005 | Exam Schedule Detail | Exam Application | SXMSDD -> SXMEAP | Many-to-one (inferred) | Confirmed | Mode 1 attaches application data per detail |
| R-006 | Teacher | Exam Applications | STCMST/SXMTCH -> SXMEAP | One-to-many | Confirmed | Mode 2: applications filtered by teacher #/type |
| R-007 | Application | Candidate | SXMEAP -> SSTMST / SXMCAN | Many-to-one | Confirmed | Name resolution by application type |
| R-008 | Application | Grade | SXMEAP -> SGMGRD | Many-to-one | Confirmed | Grade name per row; must chain in mode 2 |
| R-009 | Examiner | Schedule Header | SXMENR -> SXMSDH | One-to-many (filter) | Confirmed | Optional mode 1 examiner filter |
| R-010 | Application | Detail Popup | SXMEAP -> SXM572 | n/a (handoff) | Not determinable | SXM572 not staged |

---

## 4. Key Design Notes

- Two search drivers over the same data: mode 1 walks the schedule headers (exam-first,
  period-windowed); mode 2 walks the applications (teacher-first).
- Period window is computed as period-start + 30 days (WXSTRD / WXENDD).
- Void filtering exists at both detail level (SXMSDD, status 'V') and application level
  (SXMEAP, status 'V').
- Candidate names resolved per row through the shared name utility (SST508).
- Read-only module: no writes anywhere.

---

## 5. ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER {
        string UserProfile
        numeric UserNumber
    }
    SCHOOL {
        numeric SchoolNumber
    }
    EXAM {
        string ExamCode
        numeric InternalExamNumber
    }
    EXAMINER {
        numeric ExaminerId
    }
    TEACHER {
        numeric TeacherNumber
        string TeacherType
    }
    EXAM_SCHEDULE_DETAIL_HEADER {
        numeric ExamNumber
        numeric SchoolNumber
        date ScheduleDate
    }
    EXAM_SCHEDULE_DETAIL {
        numeric ScheduleBranch
        numeric DetailSeq
        string DetailStatus
    }
    EXAM_APPLICATION {
        numeric ApplicationNumber
        numeric SchoolNumber
        numeric ExamPeriod
        numeric CandidateNumber
        string ApplicationType
        numeric TeacherNumber
        string TeacherType
        string Status
        string AttendedFlag
        string ResultFlag
    }
    CANDIDATE_STUDENT {
        numeric StudentNumber
    }
    CANDIDATE_NON_STUDENT {
        numeric CandidateNumber
    }
    GRADE {
        string GradeName
    }
    USER ||--o{ SCHOOL : "authorised for"
    SCHOOL ||--o{ EXAM_APPLICATION : "hosts"
    EXAM ||--o{ EXAM_APPLICATION : "covers"
    EXAM ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "scheduled as"
    EXAMINER ||--o{ EXAM_SCHEDULE_DETAIL_HEADER : "invigilates filter"
    EXAM_SCHEDULE_DETAIL_HEADER ||--o{ EXAM_SCHEDULE_DETAIL : "branch"
    EXAM_SCHEDULE_DETAIL ||--o| EXAM_APPLICATION : "attaches application data"
    TEACHER ||--o{ EXAM_APPLICATION : "teaches filter"
    EXAM_APPLICATION }o--|| CANDIDATE_STUDENT : "type 1 candidate"
    EXAM_APPLICATION }o--|| CANDIDATE_NON_STUDENT : "other type candidate"
    EXAM_APPLICATION }o--|| GRADE : "graded by"
```

---

*End of SXM571 ERD.*