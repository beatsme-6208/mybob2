# Teaching Fee Code Table Listing
## Entity Relationship Diagram (Business View)

> **Module:** Teaching Fee Code Table Listing (STC671CL / STC671)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** MENUCTL, SGMCCT (via SGMCCTL1), WRKDPT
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
| Course Master | SGMCCT (accessed via keyed view SGMCCTL1) | Course number (SGCNUM); view keyed by course short name (SGCSNM) | Read-only source of valid course codes; course description displayed; full scan populates "all courses" selection |
| Work Course Selection | WRKDPT (multi-member work file) | Course number + 4 zero key parts + sequence (ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR) | Session-private holding of the selected courses; private member per session; passed by member name to the batch job |
| System Control | MENUCTL | Record 1 (unique) | Read-only screen header: centered header text and screen name |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
        string CourseType
        numeric FeeTermCode
    }
    WORK_COURSE_SELECTION {
        numeric SelectedCourseNumber
        numeric DepartmentKey
        numeric SubDepartmentKey
        numeric ClassKey
        numeric SubClassKey
        numeric SequenceNumber
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    SYSTEM_CONTROL ||--|| WORK_COURSE_SELECTION : "headers the selection screen for"
```

## 3. Entity Definitions

### 3.1 Course Master (SGMCCT, via SGMCCTL1)

The module opens the keyed view SGMCCTL1 (physical file SGMCCT), keyed by course short name
(8-character course code). Fields relevant to this module:

| Field | Type | Business meaning |
|---|---|---|
| SGCSNM | 8A | Course short name -- the course code keyed on screen |
| SGCNUM | 6 0 | Course number -- copied into the work-file selection |
| SGCDSC | 40A | Course description -- displayed beside the code field |
| SGCTYP | 2A | Course type (Group / Individual context) |
| SGCFTM | 2 0 | Fee term code |

Other course master fields (course base, category, sub-category, payment type, maximum
level, MOE registration flag, royalty value, and more) exist in the file but are not
referenced by this module.

### 3.2 Work Course Selection (WRKDPT)

A multi-member work file (MMSRC) shared by several selection modules; each session gets its
own member. The physical definition references the INVMST record structure. Fields:

| Field | Type | Business meaning |
|---|---|---|
| ASNUM | R (numeric) | Selected course number (copied from SGCNUM) |
| IDEPT | R (numeric) | Department key -- zero for course-only selections |
| ISDEPT | R (numeric) | Sub-department key -- zero for course-only selections |
| ICLAS | R (numeric) | Class key -- zero for course-only selections |
| ISCLAS | R (numeric) | Sub-class key -- zero for course-only selections |
| INUMBR | R (numeric) | Sequence number -- zero in this module's writes |

All six fields form the key. This module only ever writes ASNUM plus zero key parts; other
modules of the family use the full 6-part key for course-unit selections.

### 3.3 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40A | System name (left-aligned header) |
| CTLCTR | 40A | System name centered -- displayed row 1 of the screen |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name -- displayed row 21 of the screen |
| CTLUS1 - CTLUS5 | 10A each | Fast-path user 01-05 assignments (not used by this module) |

Read once at program start; no updates.

## 4. Relationship Descriptions

- COURSE_MASTER --selection copies course number into--> WORK_COURSE_SELECTION:
  - Single course: one row (course number + zero key parts).
  - Blank course code: one row per course in the master (full scan, deduplicated by key).
  - Multi-select: the SST640 selection program writes the rows itself.
- SYSTEM_CONTROL --headers the selection screen for--> WORK_COURSE_SELECTION: display-time
  reference only (centered header and screen name shown while the selection is made).

The batch job (STC538JQ, not staged) reads the named work-file member and prints the
corresponding fee-code records; its own data relationships are "Unable to determine from
source code."

## 5. Key Design Notes

- **Session isolation via multi-member work file.** The controller allocates a member name
  (MBRGET), adds it (ADDMBR), and overrides the file (OVRDBF) before opening the screen; the
  member name travels with the batch call, so concurrent users cannot interfere.
- **The work file is generic.** WRKDPT is a shared 6-part-key work file used across the
  course-selection family; this module uses only the first key part, zero-filling the rest.
- **Write-protect on multi-select.** Once the multi-selection screen stores courses, the
  manual course-code entry is protected; the two input modes are mutually exclusive.
- **Automatic record locking** on the work file protects the session member while the screen
  is open.

## 6. Known Gaps and Migration Notes

- The batch program STC538JQ has no staged source; which fee-code file(s) it reads and how it
  applies the course-type/created-date/status filters cannot be documented.
- MBRGET/ADDMBR/ZAPMBR (member management utilities) are marked "Not found" per the batch
  instructions even though the local staging mirror lists them as saved; the discrepancy is
  recorded here for follow-up.
- WRKDPT's physical definition references INVMST (REF clause); the underlying record layout
  comes from that file, which is not part of this module's staging.
- Modernisation: replace the zero-padded 6-part key "all courses" materialisation with an
  explicit all-courses flag; replace the work-file hand-off with a parameterised job or a
  transient query.

## Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in Section 2 of this document) |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation from staged sources (STC671CL.CLP, STC671.RPG, STC671FM.DSPF, SGMCCT.pf/SGMCCTL1.lf, WRKDPT.pf, MENUCTL.pf) |
