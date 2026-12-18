# Teacher Class List By End Month
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Class List By End Month (STC786CL / STC786)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** TBLSTR, TBLSTX, SGMCCT (via SGMCCTL1), MENUCTL, MENUPRF, WRKDLC, WRKDPT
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
| School | TBLSTR | School number (STRNUM) | Read-only source of valid schools and school name display; full scan populates "all schools" |
| School Extension | TBLSTX | School number | Read-only eligibility filter: eligible flag (STBSCI must be 'Y') and close date (STBCDT) control selectability and the all-schools scan |
| Course Master | SGMCCT (accessed via keyed view SGMCCTL1) | Course number (SGCNUM); view keyed by course short name (SGCSNM) | Read-only course existence check, description display, full scan for "all courses" |
| Work Delivery Selection | WRKDLC (multi-member work file) | Store (WSTORE) + department (WDEPT) | Session-private holding of selected schools; shared private member per session |
| Work Course Selection | WRKDPT (multi-member work file) | Course number + 4 zero key parts + sequence (ASNUM/IDEPT/ISDEPT/ICLAS/ISCLAS/INUMBR) | Session-private holding of selected courses; shared private member per session |
| System Control | MENUCTL | Record 1 (unique) | Read-only screen header: centered header text and screen name |
| Menu Prerequisite | MENUPRF | Menu prefix (MENPRF) | Read-only; chained by the signed-on user ID -- supplies the school user number (MENUSR) used for the SGM527 authority check |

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
    SCHOOL_EXTENSION {
        numeric SchoolNumber
        string EligibleFlag
        numeric CloseDate
    }
    COURSE_MASTER {
        numeric CourseNumber
        string CourseShortName
        string CourseDescription
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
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
    }
    MENU_PREREQUISITE {
        string MenuPrefix
        numeric SchoolUserNumber
    }
    SCHOOL ||--|| SCHOOL_EXTENSION : "extended by flags and close date"
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    COURSE_MASTER ||--o| WORK_COURSE_SELECTION : "selection copies course number into"
    MENU_PREREQUISITE ||--o| WORK_DELIVERY_SELECTION : "user authority scopes the selection for"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

## 3. Entity Definitions

### 3.1 School (TBLSTR)

The list of schools in the system. Relevant fields:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric | School number -- keyed on screen (WTRNUM, 3 digits), written to WRKDLC |
| STRNAM | character | School name -- displayed beside the field (REFFLD STRNAM TBLSTR) |

Read for validation (chain) and, for the all-schools case, enumerated in sequence (READ
loop). No updates.

### 3.2 School Extension (TBLSTX)

A school extension table keyed by school number (physical definition NOT staged -- field
semantics described from usage):

| Field | Type | Business meaning |
|---|---|---|
| (school number key) | numeric | Chained by the entered school number (WTRNUM) |
| STBSCI | 1A | Eligible flag -- must be 'Y' for the school to pass the key-press check and to be included in the all-schools scan |
| STBCDT | numeric (date) | School close/end date -- for the all-schools scan the school is included when STBCDT = 0 (no close date) or STBCDT >= the report month's first day (YYYYMMDD) |

Read-only in this module.

### 3.3 Course Master (SGMCCT, via SGMCCTL1)

The master list of courses; the keyed view SGMCCTL1 re-keys it by course short name
(8-character course code). Relevant fields: SGCSNM 8A (course short name/code), SGCNUM
6 0 (course number), SGCDSC 40A (course description). Used for the single-course existence
check (chain by SGCSNM), description display, and the all-courses SETLL/READ scan.
Read-only in this module.

### 3.4 Work Delivery Selection (WRKDLC)

Multi-member work file (MMSRC); this module writes WSTORE = selected school number with
the department key zero, deduplicated by CHAIN. The session-private member is created by
the controller (shared member name with WRKDPT) and passed to the batch job.

### 3.5 Work Course Selection (WRKDPT)

Multi-member work file (MMSRC); physical definition references INVMST. This module writes
ASNUM = course number with IDEPT/ISDEPT/ICLAS/ISCLAS zero (the sub-class zero is written
twice in the source; the sequence key INUMBR is left at its implicit value), deduplicated
by CHAIN. Same session-private member as WRKDLC.

### 3.6 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLCTR | 40A | System name centered -- displayed row 1 of the screen |
| CTLSCR | 78A | Screen name -- displayed row 21 of the screen |

Read once at start; no updates.

### 3.7 Menu Prerequisite (MENUPRF)

Chained by the signed-on user ID (SDS bytes 254-263). When found, the school user number
(MENUSR) is taken from the record and used for the SGM527 authority check; when not found,
the school user number is zero. Read-only.

## 4. Relationship Descriptions

- SCHOOL --extended by flags and close date--> SCHOOL_EXTENSION: every key-press school
  check chains both tables; the all-schools scan requires the extension record to carry
  STBSCI='Y' and STBCDT = 0 or >= the report month start.
- SCHOOL --selection copies school code into--> WORK_DELIVERY_SELECTION:
  - Single school: one row (store key + zero department key).
  - Blank school: one row per eligible, non-closed school in the table (full scan,
    deduplicated by key).
  - Multi-select: the SST632 selection program writes the rows itself.
- COURSE_MASTER --selection copies course number into--> WORK_COURSE_SELECTION:
  - Single course: one row (course number + zero key parts).
  - Blank course: one row per course in the master (full scan, deduplicated).
  - Multi-select: the SST640 selection program writes the rows itself.
- MENU_PREREQUISITE --user authority scopes the selection for--> WORK_DELIVERY_SELECTION:
  the MENUSR number identifies the user whose authorised stores SGM527 checks.
- SYSTEM_CONTROL --headers the selection screen for--> WORK_DELIVERY_SELECTION: display-time
  reference only.

The batch job (STC787JQ, not staged) reads the named work-file members and prints the
corresponding class lists for the report month, level, and selection flags; its own data
relationships are "Unable to determine from source code."

## 5. Key Design Notes

- **One member name, two work files.** The controller adds the SAME member name to both
  WRKDLC and WRKDPT and overrides both files to it; on cancel both members are removed.
  The batch job receives the one member name and reads both selections.
- **Selection flags travel with the job.** MTRNUM (school) and MCRSCD (course) are set to
  'Y' whenever a selection exists or was scanned, telling the batch job whether the work
  files carry a scope.
- **Two-layer school gating.** SGM527 (user authority) + TBLSTX eligibility (STBSCI) are
  both checked on every key press; the all-schools scan applies the same eligibility and
  adds the close-date test.
- **Automatic record locking** on both work files protects the session members while the
  screen is open.

## 6. Known Gaps and Migration Notes

- The batch program STC787JQ has no staged source; which class/schedule file(s) it reads
  and how it applies the month/level/flags cannot be documented.
- TBLSTX's physical definition is not staged; STBSCI/STBCDT semantics are from usage.
- MBRGET/ADDMBR/ZAPMBR are marked "Not found" per the batch instructions even though the
  local staging mirror lists them as saved; discrepancy recorded here.
- WRKDPT's record layout comes from the INVMST REF clause (not part of this staging).
- Modernisation: replace the zero-padded 6-part key and row-per-course "all" materialisation
  with explicit flags; replace the shared-member work-file hand-off with a parameterised
  job or transient selection objects.

## Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in Section 2 of this document) |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation from staged sources (STC786CL.CLP, STC786.RPG, STC786FM.DSPF, TBLSTR.pf, SGMCCT.pf/SGMCCTL1.lf, MENUCTL.pf, MENUPRF.pf, WRKDLC.pf, WRKDPT.pf) |
