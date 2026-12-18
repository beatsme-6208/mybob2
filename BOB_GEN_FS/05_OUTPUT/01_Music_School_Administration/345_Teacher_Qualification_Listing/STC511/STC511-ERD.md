# Teacher Qualification Listing
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Qualification Listing (STC511CL / STC511)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** TBLSTR, SGMCCT (via SGMCCTL1), SGMEXB, MENUCTL, WRKDPT, WRKDLC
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
| School | TBLSTR | School number (STRNUM) | Read-only source of valid schools and school name display; full scan populates "all schools" (no eligibility filter) |
| Course Master | SGMCCT (accessed via keyed view SGMCCTL1) | Course number (SGCNUM); view keyed by course short name (SGCSNM) | Read-only course existence check, description display, full scan for "all courses" |
| Exam Board Master | SGMEXB | Board code (8 characters) | Read-only exam-board existence check and description display |
| Teacher Type Table | STCTTY (via TBLF04) | Type code (1 character) | Read-only validation and description for the teacher-type filter |
| Teacher Status Table | SZSTSF (via TBLF04) | Status code (1 character) | Read-only validation and description for the teacher-status filter |
| Work Course Selection | WRKDPT (multi-member work file) | Course number + 4 zero key parts + sequence (ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR) | Session-private holding of selected courses; shared private member per session |
| Work Delivery Selection | WRKDLC (multi-member work file) | Store (WSTORE) + department (WDEPT) | Session-private holding of selected schools; shared private member per session |
| System Control | MENUCTL | Record 1 (unique) | Read-only screen header: centered header text and screen name |

Note: unlike the sibling modules, this module opens no user-profile file (no MENUPRF) --
no authority lookup happens anywhere (see Known Gaps).

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolNumber
        string SchoolName
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
    }
    EXAM_BOARD_MASTER {
        string BoardCode
        string BoardDescription
    }
    TEACHER_TYPE_TABLE {
        string TypeCode
        string TypeDescription
    }
    TEACHER_STATUS_TABLE {
        string StatusCode
        string StatusDescription
    }
    WORK_COURSE_SELECTION {
        numeric SelectedCourseNumber
        numeric DepartmentKey
        numeric SubDepartmentKey
        numeric ClassKey
        numeric SubClassKey
        numeric SequenceNumber
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
    }
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)

The list of schools in the system. Relevant fields:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric | School number -- keyed on screen (up to 3 digits), written to WRKDLC |
| STRNAM | character | School name -- displayed beside the field |

Read for validation (chain) and, for the all-schools case, enumerated in sequence (READ
loop). NOTE: unlike module S344, there is no eligibility/close-date filter -- every school
in the table is written for the all-schools case. No updates.

### 3.2 Course Master (SGMCCT, via SGMCCTL1)

The master list of courses; the keyed view SGMCCTL1 re-keys it by course short name
(8-character course code). Relevant fields: SGCSNM 8A (course short name/code), SGCNUM
6 0 (course number), SGCDSC 40A (course description). Used for the single-course existence
check (chain by SGCSNM), description display, and the all-courses SETLL/READ scan.
Read-only in this module.

### 3.3 Exam Board Master (SGMEXB)

The exam boards available for qualifications (added by the 260705 amendment). Physical
definition NOT staged -- field semantics from usage:

| Field | Type | Business meaning |
|---|---|---|
| (board code key) | 8A | Chained by the entered exam board code |
| SXMDSC | character | Board description -- displayed beside the field when found |

Read-only. Blank board means all boards.

### 3.4 Teacher Type Table (STCTTY, via TBLF04)

Code table for teacher types (1-character codes). Accessed through the shared table
utilities: TBLF04 returns the description and a validity flag; TBLF03 supplies the table
default when the user presses '?'. Special value '0': combined with the screen note that
all non-YMS teachers will be printed; the non-YMS rule itself is applied inside the batch
job (not staged). Read-only.

### 3.5 Teacher Status Table (SZSTSF, via TBLF04)

Code table for teacher statuses (1-character codes); same TBLF04/TBLF03 access pattern.
Read-only.

### 3.6 Work Course Selection (WRKDPT)

Multi-member work file (MMSRC); physical definition references INVMST. This module writes
ASNUM = course number with IDEPT/ISDEPT/ICLAS/ISCLAS zero; the sequence key (INUMBR) is
zeroed at start-up. Deduplicated by CHAIN. Same session-private member as WRKDLC.

### 3.7 Work Delivery Selection (WRKDLC)

Multi-member work file (MMSRC); this module writes WSTORE = selected school number with
the department key zero, deduplicated by CHAIN. The session-private member is created by
the controller (shared member name with WRKDPT) and passed to the batch job. The school
selection flag distinguishes a selected school ('Y') from the all-schools scan ('A').

### 3.8 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | 40A | System name centered -- displayed row 1 of the screen |
| CTLSCR | 78A | Screen name -- displayed on the screen footer row |

Read once at start; no updates.

## 4. Relationship Descriptions

- SCHOOL --selection copies school code into--> WORK_DELIVERY_SELECTION:
  - Single school: one row (store key + zero department key).
  - Blank school: one row per school in the table (full scan, deduplicated). No
    eligibility or close-date filter (contrast S344).
  - Multi-select: the SST632 selection program writes the rows itself.
- COURSE_MASTER --selection copies course number into--> WORK_COURSE_SELECTION:
  - Single course: one row (course number + zero key parts).
  - Blank course: one row per course in the master (full scan, deduplicated).
  - Multi-select: the SST640 selection program writes the rows itself.
- EXAM_BOARD_MASTER, TEACHER_TYPE_TABLE, TEACHER_STATUS_TABLE: no work-file relationship;
  the type, status, and exam board travel to the batch job as scalar parameters.
- SYSTEM_CONTROL --headers the selection screen for--> WORK_DELIVERY_SELECTION: display-time
  reference only.

The batch job (STC510JQ, job QUAL_LST, not staged) reads the named work-file members and
the scalar filters (teacher type, status, teacher number, exam board, school flag) and
prints the qualification listing; its own data relationships are "Unable to determine from
source code."

## 5. Key Design Notes

- **One member name, two work files.** The controller adds the SAME member name to both
  WRKDPT and WRKDLC and overrides both files to it; on cancel both members are removed.
  The batch job receives the one member name and reads both selections.
- **The school flag distinguishes 'Y' from 'A'.** 'Y' = a specific school was selected
  (or the scan wrote rows for a selected mode); 'A' = the school field was blank and the
  all-schools full scan populated the member. The course flag is 'Y' for single or all.
- **The teacher number is an exclusive alternative scope.** When entered, all other
  filters must be empty/zero; the teacher number travels as its own parameter (not via a
  work file).
- **Automatic record locking** on both work files protects the session members while the
  screen is open.
- **No user-profile entity is involved.** MENUPRF is not opened and the declared user-ID
  field is unused -- there is no per-user data scope at all.

## 6. Known Gaps and Migration Notes

- The batch program STC510JQ (job QUAL_LST) has no staged source; which qualification
  file(s) it reads, how the type '0'/non-YMS rule is applied, and how the filters combine
  cannot be documented.
- SGMEXB's physical definition is not staged; field semantics are from usage.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions even though the
  local staging mirror lists them as saved; discrepancy recorded here.
- The teacher-name display field on the screen has no backing entity -- no teacher master
  file is opened anywhere in this module.
- WRKDPT's record layout comes from the INVMST REF clause (not part of this staging).
- Modernisation: replace the zero-padded 6-part key and row-per-course "all"
  materialisation with explicit flags; replace the shared-member work-file hand-off with a
  parameterised job or transient selection objects; add a user-profile/authority entity
  if per-user scoping is required.

## Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in Section 2 of this document) |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation from staged sources (STC511CL.CLP, STC511.RPG, STC511FM.DSPF, TBLSTR.pf, SGMCCT.pf/SGMCCTL1.lf, MENUCTL.pf, WRKDLC.pf, WRKDPT.pf) |
