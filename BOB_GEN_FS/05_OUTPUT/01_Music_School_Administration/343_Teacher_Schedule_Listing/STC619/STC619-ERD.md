# Teacher Schedule Listing
## Entity Relationship Diagram (Business View)

> **Module:** Teacher Schedule Listing (STC619CL / STC619)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC
> **Physical Files:** TBLSTR, STCMST, MENUCTL, MENUPRF, WRKDLC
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
| School | TBLSTR | School code (STRNUM) | Read-only source of valid schools; full scan populates the "all schools" selection |
| Teacher Master | STCMST | Teacher number (STCNUM) | Read-only verification of the teacher found by the name search; teacher name displayed |
| Work Delivery Selection | WRKDLC (multi-member work file) | Store (WSTORE) + department (WDEPT) | Session-private holding of the selected schools; private member per session; passed by member name to the batch job |
| System Control | MENUCTL | Record 1 (unique) | Read-only screen header: centered header text and screen name |
| Menu Prerequisite | MENUPRF | Menu prefix (MENPRF) | Read-only menu definition/prerequisite lookup at start-up |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL {
        numeric SchoolCode
        string SchoolName
    }
    TEACHER_MASTER {
        numeric TeacherNumber
        string TeacherFirstName
        string TeacherMiddleName
        string TeacherLastName
        string TeacherName
    }
    WORK_DELIVERY_SELECTION {
        numeric StoreKey
        numeric DepartmentKey
    }
    SYSTEM_CONTROL {
        string CenteredHeaderText
        string ScreenName
        string SystemName
        string ShortName
    }
    MENU_PREREQUISITE {
        string MenuPrefix
        string MenuDefinition
        string JobDescription
    }
    SCHOOL ||--o| WORK_DELIVERY_SELECTION : "selection copies school code into"
    SYSTEM_CONTROL ||--|| WORK_DELIVERY_SELECTION : "headers the selection screen for"
```

The Teacher Master appears in this module without a file-level relationship: the found
teacher number is verified by a keyed read of STCMST and then carried to the batch job as
a **parameter** (it is not written to the work file). The batch program (not staged) is
what scopes its data by that teacher number.

## 3. Entity Definitions

### 3.1 School (TBLSTR)

The list of schools in the system. The module reads it to validate a single school code
and, for the "all schools" case, to enumerate every school into the work file. Relevant
fields:

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | numeric | School code -- keyed on screen, written to WRKDLC |
| (name fields) | character | School name -- displayed context for the school field |

The staged TBLSTR definition (shared staging, 99 lines) holds the full school table
layout; fields beyond the code/name are not referenced by this module.

### 3.2 Teacher Master (STCMST)

The master list of teachers (shared staging). Relevant fields:

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | 5 0 | Teacher number -- the value carried to the batch job |
| STFNAM | 12A | Teacher first name |
| STLNAM | 16A | Teacher last name |
| STONAM | 16A | Teacher other (middle) name |

Read once per found teacher (chained by STCNUM after the STC501 search); the composed
name is shown beside the teacher field. No updates.

### 3.3 Work Delivery Selection (WRKDLC)

A multi-member work file (MMSRC) shared by several selection modules; each session gets
its own member. Key parts:

| Field | Type | Business meaning |
|---|---|---|
| WSTORE | 3 0 | Store (school) key -- the selected school |
| WDEPT | 3 0 | Department key -- zero for school-only selections |
| (charge fields) | numeric | Additional work-file payload fields from the physical definition |

This module writes one row per selected school (WSTORE = school code, remaining key parts
zero), deduplicated by chaining the work file before each write.

### 3.4 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | 40A | System name (left-aligned header) |
| CTLCTR | 40A | System name centered -- displayed on the screen |
| CTLSHT | 10A | Short name |
| CTLSCR | 78A | Screen name -- displayed on the screen |
| CTLUS1 - CTLUS5 | 10A each | Fast-path user 01-05 assignments (not used by this module) |

Read at program start; no updates.

### 3.5 Menu Prerequisite (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | 10A | Menu prefix (key) |
| MENDEF | 6A | Menu definition |
| MENJBD | 10A | Job description |
| MENPRQ | 10A | Prerequisite menu |
| MENUJQ | 10A | Job queue |
| MENCMP | 3S 0 | Comparison value |
| MENUSR | 5 0 | User number |

Chained at start-up for menu context; no updates.

## 4. Relationship Descriptions

- SCHOOL --selection copies school code into--> WORK_DELIVERY_SELECTION:
  - Single school: one row (school code + zero department key).
  - Blank school: one row per school in the table (full scan, deduplicated by key).
  - Multi-select: the SST632 selection program writes the rows itself.
- SYSTEM_CONTROL --headers the selection screen for--> WORK_DELIVERY_SELECTION: display-time
  reference only (centered header and screen name shown while the selection is made).
- TEACHER_MASTER: read-only verification of the searched teacher; the teacher number is
  handed to the batch job as a parameter, not via the work file.

The batch job (STC618JQ, not staged) reads the named work-file member and prints the
corresponding schedules for the report month and (optionally) the teacher; its own data
relationships are "Unable to determine from source code."

## 5. Key Design Notes

- **Session isolation via multi-member work file.** The controller allocates a member name
  (MBRGET), adds it (ADDMBR), and overrides the file (OVRDBF) before opening the screen;
  the member name travels with the batch call, so concurrent users cannot interfere.
- **Schools in the work file, teacher as a parameter.** The school scope is materialised
  into WRKDLC; the teacher scope is a scalar parameter. Two different hand-off mechanisms
  for the two scope dimensions.
- **Automatic record locking** on the work file protects the session member while the
  screen is open.
- **Authorised-schools entity (SCHUAL) is dormant.** The 02032 change referenced a
  per-user authorised-schools file, but its F-spec and all associated code are commented
  out; it is not part of the effective data model.

## 6. Known Gaps and Migration Notes

- The batch program STC618JQ has no staged source; which schedule file(s) it reads, how it
  applies the report-month/teacher/school scope, and the report layout cannot be
  documented.
- MBRGET/ADDMBR/ZAPMBR (member management utilities) are marked "Not found" per the batch
  instructions even though the local staging mirror lists them as saved; the discrepancy
  is recorded here for follow-up.
- WRKDLC's remaining payload fields come from the physical definition; their meaning in
  this module's writes is zero-filling only.
- Modernisation: replace the school-row materialisation for "all schools" with an explicit
  flag; replace the work-file hand-off with a parameterised job or a transient selection
  object; re-enable or remove the dormant SCHUAL authorisation path.

## Diagram File Index

| Figure | File name | Status |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in Section 2 of this document) |

## Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2 documentation from staged sources (STC619CL.CLP, STC619.RPG, STC619FM.DSPF, TBLSTR.pf, STCMST.pf, WRKDLC.pf, MENUCTL.pf, MENUPRF.pf) |
