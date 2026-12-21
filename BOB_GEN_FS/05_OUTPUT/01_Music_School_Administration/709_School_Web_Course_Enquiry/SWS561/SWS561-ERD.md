# School Web Course Enquiry
## Entity Relationship Diagram (Business View)

> **Module:** School Web Course Enquiry (SWS561CL / SWS561)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWCH, SGMCCTL1, MENUCTL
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

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Web Course | SGMWCH | Inferred: course code leading (list is positioned by course code; full key not staged) | Read-only source of every listed row: course code, description, opening date, closing date, status, sequence number |
| Course Code Master | SGMCCTL1 | Inferred: course code (chained by the 8-character start course code) | Read-only validation of the entered start course code; supplies the course description |
| Screen Header Control | MENUCTL | Fixed control record (chained by constant) | Fills the standard screen header area once at start; not a business master |

This module updates no entity. All three files are opened read-only.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_WEB_COURSE {
        string web_course_code
        string course_description
        numeric opening_date
        numeric closing_date
        string status_code
        numeric course_sequence
    }
    COURSE_CODE_MASTER {
        string course_code
        string course_description
    }
    SCREEN_HEADER_CONTROL {
        string screen_title_header
    }
    SCHOOL_WEB_COURSE }o--|| COURSE_CODE_MASTER : "web course code refers to (inferred)"
    SCREEN_HEADER_CONTROL ..> SCHOOL_WEB_COURSE : "screen header control (chained at start)"
```

## 3. Entity Definitions

### 3.1 School Web Course (SGMWCH)

Read-only. Accessed by keyed sequential read: positioned at the start course code
(or the first record when the field is blank), then read in order to the end of the
file. Only the fields actually used by the staged program are listed; the complete
file definition is not staged.

| Field | Type | Business meaning |
|---|---|---|
| web course code | character (8 per the display copy; file definition not staged) | Identifies the web course; the list is ordered by it and can be started from any existing code |
| course description | character (40 per the display copy; file definition not staged) | Shown in the Description column of each row |
| opening date | packed numeric (8,0 per the display copy) | Schedule start date, stored as a year-month-day number; shown on screen as day/month/year |
| closing date | packed numeric (8,0 per the display copy) | Schedule end date, year-month-day number; zero means the course has no closing date (open-ended) |
| status code | character (length not staged; compared with 'A' in commented-out code only) | Stored status of the web course; not referenced by any active line of the staged program |
| course sequence number | packed numeric (6,0 per the display copy) | Sequence/number on the record; held in a hidden display field but unused by the active code |
| row opening date (hidden copy) | packed numeric (8,0), hidden | Working copy of the row's opening date; populated when the row is written so selection actions can act on the row without re-reading the file |
| row closing date (hidden copy) | packed numeric (8,0), hidden | Working copy of the row's closing date; populated when the row is written |

### 3.2 Course Code Master (SGMCCTL1)

Read-only. Chained by the start course code entered on the selection screen.

| Field | Type | Business meaning |
|---|---|---|
| course code | character (8 per use; file definition not staged) | Chained key; the entered start course code is looked up here |
| course description | character (40 per the display copy) | Shown beside the start course code field as confirmation of the chosen course |
| course number (commented-out usage only) | not determinable from source code | Appears only in commented-out lines of the staged program; no active use |

### 3.3 Screen Header Control (MENUCTL)

Read-only control file (shared utility, Available CTLSRC). Chained once at program
start to fill the screen header; the not-found case is not tested by the program.

| Field | Type | Business meaning |
|---|---|---|
| screen title header | character (length not staged) | Standard header text displayed at the top left of the screen |
| command key control | character (length not staged) | Second control field referenced by the command key legend screen area |

## 4. Relationship Descriptions

1. **School Web Course refers to Course Code Master (inferred).** Each web course
   row carries a course code, and the module validates the entered start course code
   against the course code master and displays its description. The two files are not
   explicitly keyed together in the staged source (no file definitions are staged and
   no join is coded), so the relationship is inferred from program usage: the web
   course code domain is expected to be a subset of the course master codes.
2. **Screen Header Control headers the enquiry screen (control relationship).** The
   control record is chained once at start purely to populate the screen header area.
   It is a display concern, not a business relationship, and carries no data about
   any web course.

No relationship is written by this module.

## 5. Key Design Notes

- **Numeric dates.** Both schedule dates are stored as 8-digit year-month-day
  numbers (packed 8,0) and converted to day/month-year display form by the shared
  date-conversion utility before a row is shown. A closing date of zero is a
  deliberate "no closing date" sentinel used by the Active / Inactive window test.
- **Window-based status.** The Active / Inactive filter compares the schedule window
  (opening date, closing date) against today's date; the stored status code field is
  not used by any active line of the staged program (its only reference is
  commented out).
- **Positioned sequential access.** The list uses a keyed positioning read at the
  start course code followed by an unbounded sequential read to the end of the file;
  the bounded (99-record) loop present in the source is commented out. The subfile
  holds 14 rows.
- **Read-only module.** No file is opened for update; the only data leaving the
  program is the selected course code returned to the controller variable.
- **Subfile display copies.** The subfile row carries a visible course-code copy and
  hidden opening-date / closing-date copies, all populated when the row is written, so
  that selection actions can act on the row without re-reading the file. The original
  X-selection hand-back read the file field directly; it was replaced by the row copy
  and commented out (Functional Specification section 23.3).

## 6. Known Gaps and Migration Notes

- SGMWCH and SGMCCTL1 physical file definitions are NOT staged: key layouts, field
  lengths and additional fields are inferred from program usage only. Mark: Not
  found (definitions).
- MENUCTL is a known-available shared utility file (CTLSRC); its field lengths are
  not staged with this module.
- The details enquiry opened by the I selection (SWS584) is not staged; any entities
  it reads are outside this document. Mark: Not found.
- Migration: replace the 8-digit numeric dates with native date types; define the
  Active / Inactive semantics in a stored or view-level attribute; document the
  SGMWCH key formally; re-enable or formally retire the stored status code.

## 7. Diagram File Index

| Figure | File | Mermaid source | Status |
|---|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | Section 2 of this document (erDiagram block) | to be rendered separately |

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial Business View v2 ERD for School Web Course Enquiry (S709 / SWS561), generated from staged source |
