# Enrolment By Course Unit Book
## Entity Relationship Diagram (Business View)
> **Module:** Enrolment By Course Unit Book (SST720CL / SST720 / SST721JQ / SST721)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC (staged), BIBASSRC/CTLSRC (shared utilities)
> **Physical Files:** WRKDLC, WRKDPT, WRKDBT, WRKDBTL4, TBLSTR, SFCSTR, SGMCCTL1, SGMCCT, SGMCCUL2, SGMCUX, SGMCLSL3, SSTMTML2, SGMCLJ, SGMCLJL1, MENUPRF, SCHUAL (unused), MENUCTL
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
Diagram File Index
Version History

## 1. Entity Overview

| Business Entity | Physical File | Key (as used by this module) | Role in this module |
|---|---|---|---|
| Work Store Selection | WRKDLC | (member per run) Store + Store line | Per-run work file written on Accept; the stores the job processes |
| Work Course Selection | WRKDPT | (member per run) Course base | Per-run work file written on Accept; the courses the job processes |
| Work Book Detail | WRKDBT | (member per run) | Per-run detail rows, one per class x student x book month (shared definition with the debtor module) |
| Work Book Detail Source File | WRKDBTL4 | (member per run) | Source file receiving a copy of the WRKDBT member (definition Not found) |
| School | TBLSTR | School number | Read-only; existence check and the "all schools" walk |
| Licensee Store | SFCSTR | (definition Not found) | Read-only; licensee stores appended to the store selection |
| Course Control | SGMCCTL1 | Course code | Read-only; course to base/description; existence check and "all courses" walk |
| Course Base | SGMCCT | Course base number | Read-only; base must exist for a unit to be processed |
| Course Unit | SGMCCUL2 | Unit number | Read-only; units per course base |
| Unit Book Setup | SGMCUX | Unit number | Read-only; book length, book code, print flag per unit |
| Class | SGMCLSL3 | Class number (walked by unit + store) | Read-only; classes with start/end dates |
| Student Enrolment | SSTMTML2 | Student (walked by class number) | Read-only; students per class with start/end dates |
| Teacher Assignment | SGMCLJ / SGMCLJL1 | Class number | Read-only; main and additional teachers with assignment periods |
| Menu User Preference | MENUPRF | User ID | Read-only; maps running user ID to numeric user number |
| User School Access | SCHUAL | User number + School | NOT consulted in current code (lookup commented out 24/02/2012) |
| System Control | MENUCTL | Control Code (key 1) | Read-only; system name for the screen header |

## 2. ERD Diagrams

### Figure 1 -- Entity Relationship Diagram

> **Figure 1 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    WORK_STORE_SELECTION {
        numeric Store "Selected school or store number, WSTORE"
        numeric StoreLine "Store line number, WDEPT, 0 for normal schools"
    }
    WORK_COURSE_SELECTION {
        numeric CourseBase "Course base number, ASNUM"
        numeric DeptFrom "Filter, 0 means all"
        numeric SubDeptFrom "Filter, 0 means all"
        numeric ClassFrom "Filter, 0 means all"
        numeric SubClassFrom "Filter, 0 means all"
    }
    WORK_BOOK_DETAIL {
        numeric Store "Store of the row"
        numeric Class "Class number"
        numeric TeacherCount "Teachers whose assignment overlaps the window"
        numeric StudentNumber "Student identification"
        numeric StudentStart "Student start date YYYYMMDD"
        numeric StudentEnd "Student end date, 0 open-ended"
        string BookCode "Book code of the covering book month"
        numeric CourseBase "Base of the course"
        numeric UnitFrom "Unit/item year-month from"
    }
    SCHOOL {
        numeric SchoolNumber "Key"
        string SchoolName "Shown on the selection screen"
    }
    LICENSEE_STORE {
        numeric Location "Licensee location"
        numeric StoreLine "Licensee store line"
    }
    COURSE_CONTROL {
        string CourseCode "Key"
        numeric CourseBase "Base the course belongs to"
        string Description "Shown on the selection screen"
    }
    COURSE_BASE {
        numeric BaseNumber "Key"
    }
    COURSE_UNIT {
        numeric UnitNumber "Key"
        numeric Base "Course base of the unit"
    }
    UNIT_BOOK {
        numeric UnitNumber "Key"
        numeric BookMonths "Book length in months, 1 means monthly"
        string BookCode "Book code"
        string PrintFlag "Y to include the unit in the report"
    }
    CLASS {
        numeric ClassNumber "Key"
        numeric Unit "Unit of the class"
        numeric Store "School/store of the class"
        numeric StartDate "Class start YYYYMMDD"
        numeric EndDate "Class end YYYYMMDD"
    }
    STUDENT_ENROLMENT {
        numeric Class "Class of the enrolment"
        numeric Store "School of the student"
        numeric Base "Base of the student"
        numeric Start "Student start date"
        numeric End "Student end date, 0 open-ended"
        string StudentId "Student number"
    }
    TEACHER_ASSIGNMENT {
        numeric Class "Class of the assignment"
        numeric Start "Assignment start"
        numeric End "Assignment end"
    }
    MENU_USER_PREFERENCE {
        string UserID "Key, the running user ID"
        numeric UserNumber "Numeric user number for the SGM527 check"
    }
    USER_SCHOOL_ACCESS {
        numeric UserNumber "Key part 1, not consulted in current code"
        numeric School "Key part 2, not consulted in current code"
    }
    WORK_STORE_SELECTION }o--|| SCHOOL : "stores reference schools"
    WORK_STORE_SELECTION }o--o| LICENSEE_STORE : "licensee rows"
    WORK_COURSE_SELECTION }o--|| COURSE_BASE : "bases selected"
    COURSE_CONTROL }o--|| COURSE_BASE : "course of base"
    COURSE_UNIT }o--|| COURSE_BASE : "unit of base"
    UNIT_BOOK ||--|| COURSE_UNIT : "book setup of"
    CLASS }o--|| COURSE_UNIT : "class of unit"
    CLASS }o--|| SCHOOL : "class in store"
    STUDENT_ENROLMENT }o--|| CLASS : "student in class"
    TEACHER_ASSIGNMENT }o--|| CLASS : "teacher of class"
    WORK_BOOK_DETAIL }o--|| CLASS : "detail row of class"
    WORK_BOOK_DETAIL }o--|| STUDENT_ENROLMENT : "detail row of student"
    WORK_BOOK_DETAIL }o--|| UNIT_BOOK : "book code from"
    MENU_USER_PREFERENCE ||--o| USER_SCHOOL_ACCESS : "obsolete school list, unused"
```

Note: the three WORK_* entities are per-run temporary objects (one file member
each, created and removed by the module); they are shown solid because they are
the module's working data, and USER_SCHOOL_ACCESS dotted because the lookup
that would use it is commented out in the current source.

## 3. Entity Definitions

### 3.1 Work Store Selection (WRKDLC)

Per-run work file; one member per run (member name from MBRGET). Written by the
selection screen on Accept and by the multi-school sub-screen; read by SST721.
Definition staged as a shared utility; fields from usage:

| Field | Type (inferred) | Business meaning |
|---|---|---|
| WSTORE | 3-numeric | Store/school number |
| WDEPT | numeric | Store line (licensee line); 0 for normal schools |

### 3.2 Work Course Selection (WRKDPT)

Per-run work file; one member per run. Written by the selection screen on
Accept and by the multi-course sub-screen; read by SST721.

| Field | Type (inferred) | Business meaning |
|---|---|---|
| ASNUM | 3-numeric | Course base number (one row per base) |
| IDEPT / ISDEPT | numeric | Department filter, 0 = all |
| ICLAS / ISCLAS | numeric | Class/sub-class filter, 0 = all |

### 3.3 Work Book Detail (WRKDBT)

Per-run detail work file (OUTPUT); member per run, also appended to source
file WRKDBTL4. The staged definition is texted "School Debtor Trx File" -- the
file is shared with the debtor module and this module repurposes several
fields. Fields (staged definition plus usage):

| Field | Type (staged) | Business meaning in this module |
|---|---|---|
| WTRNUM | 3 0 | Store of the row |
| WCLNUM | 8 0 | Class number (staged header "Class Number") |
| WCJTCH | 5 0 | Teacher count for the class in the window |
| WSNUMB | 8 0 | Unit number (set from SGUNUM; since 25/08/2005) |
| WSMCSD | 8 0 | Student start date YYYYMMDD |
| WSMCED | 8 0 | Student end date YYYYMMDD, 0 open-ended |
| WSTELH | 20 | Book code of the covering book month (staged header "Home Tel Number") |
| WSTELF | 20 | Student number (set from SSNUMB; since 25/08/2005) |
| WITEMN | 6 0 | Unit number (set from SGUNUM) |
| WGBNUM | 3 0 | Course base number |
| WFYYMM | 6 0 | Item year-month from (set from the course base field) |
| WTYYMM | 6 0 | Item year-month to (zeroed, unused) |
| WITAMT | 9 2 | Class number (since 25/08/2005; staged header "Item Amount") |
| WITGST / WAINVA / W00AMT / W31AMT / W61AMT / W91AMT / W121MT / W151MT / W181MT | 9 2 | Zeroed by the build; not populated by this module |

### 3.4 Work Book Detail Source File (WRKDBTL4)

Source file receiving a copy of the WRKDBT member (ADDLFMBR in the job).
Definition Not found; role inferred from the call site only.

### 3.5 School (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| STRNUM | 3-numeric | Key; school number |
| STRNAM | char | School name shown on the screen |

### 3.6 Licensee Store (SFCSTR)

Definition Not found; fields inferred from usage (SFLOCN = location, SFLINO =
store line). QFLINO is set to 30 immediately before the SETLL that starts the
walk; the exact keying cannot be confirmed without the definition.

### 3.7 Course Control (SGMCCTL1)

| Field | Type | Business meaning |
|---|---|---|
| WGCSNM (course code) | 8-char | Key; the course code entered on the screen |
| SGCNUM | numeric | Course base number the course belongs to |
| SGCDSC | char | Course description shown on the screen |

### 3.8 Course Base (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| SGCNUM | numeric | Key; course base number; a unit is skipped when missing |

### 3.9 Course Unit (SGMCCUL2)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | numeric | Key; course unit number |
| SGCNUM | numeric | Course base the unit belongs to (walked by base) |

### 3.10 Unit Book Setup (SGMCUX)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | numeric | Key; course unit number |
| SGUMTH | numeric | Book length in months; 1 = monthly book |
| SGUBKC | char | Book code |
| SGURPT | 1-char | Print flag; 'Y' includes the unit in the report (added 07/2011) |

### 3.11 Class (SGMCLSL3)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Key; class number |
| SGUNUM | numeric | Unit of the class (walk key part 1) |
| STRNUM | numeric | Store of the class (walk key part 2) |
| SCLASD | numeric | Class start date YYYYMMDD |
| SCLAED | numeric | Class end date YYYYMMDD |
| SGBNUM | numeric | Base of the class |

### 3.12 Student Enrolment (SSTMTML2)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Class of the enrolment (walk key) |
| STRNUM | numeric | School of the student |
| SGBNUM | numeric | Base of the student |
| SGCNUM | numeric | Course base of the student |
| SGUNUM | numeric | Unit of the student |
| SSMCSD | numeric | Student start date YYYYMMDD |
| SSMCED | numeric | Student end date YYYYMMDD; 0 = open-ended |
| SSNUMB | char | Student number |

### 3.13 Teacher Assignment (SGMCLJ main / SGMCLJL1 additional)

| Field | Type | Business meaning |
|---|---|---|
| SCLNUM | numeric | Class of the assignment (key) |
| SCJSDT | numeric | Assignment start date |
| SCJEDT | numeric | Assignment end date |
| SCJTCH | numeric | Teacher count value added to the row |

### 3.14 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | 5-numeric (user ID from the job) | Key; identifies the user |
| MENUSR | 5-numeric | Numeric user number passed to SGM527 |

### 3.15 User School Access (SCHUAL) -- unused

Definition staged in another module folder (SST930); in this module the file
spec and the two chains that would use it are commented out (24/02/2012).
School authorisation comes from the SGM527 utility instead.

### 3.16 System Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control Code | key (record 1 chained) | Identifies the system control record |
| Control Text (CTLCTR) | character | System name shown in the screen header |

## 4. Relationship Descriptions

- WORK_STORE_SELECTION rows reference SCHOOL (normal schools) or
  LICENSEE_STORE (licensee rows); the job processes every row as a store.
- WORK_COURSE_SELECTION rows reference COURSE_BASE; each row drives the walk
  of the units of that base.
- COURSE_CONTROL references COURSE_BASE (a course belongs to a base); the
  screen uses it for the existence check and the "all courses" walk.
- COURSE_UNIT and UNIT_BOOK are keyed by the unit number; UNIT_BOOK carries
  the book setup (length, code, print flag) for its unit.
- CLASS belongs to a COURSE_UNIT (unit number) and to a SCHOOL (store);
  STUDENT_ENROLMENT and TEACHER_ASSIGNMENT hang off CLASS by class number.
- WORK_BOOK_DETAIL rows are produced from CLASS + STUDENT_ENROLMENT +
  UNIT_BOOK: one row per class x student x book month covering the report
  month.
- MENU_USER_PREFERENCE supplies the numeric user number used by the SGM527
  school-authority check; USER_SCHOOL_ACCESS is shown dotted because the
  lookup is commented out.
- All reference relationships are read-only for this module; the only writes
  are to the three per-run work files.

## 5. Key Design Notes

- The module's working data (the three WORK_* files) is fully separated from
  the reference data: the selection work files define WHAT to process, the
  reference tables define HOW to compute the detail, and the MENUPRF/SGM527
  pair defines WHO may see which schools.
- Per-run isolation is by file member (MBRGET name), not by a run-id column:
  each run gets its own members of WRKDLC/WRKDPT/WRKDBT, overridden for the
  job and removed afterwards.
- The detail file WRKDBT is shared with the debtor module; this module
  repurposes several of its fields (book code in the home-tel field, student
  number in the office-tel field, class number in the item amount field).
- The "active in the report window" test (student start on/before window end
  AND end after day 15 of the month or open-ended) is the same condition used
  both to decide whether a class is processed at all and to select the
  students that produce rows.

## 6. Known Gaps and Migration Notes

- WRKDBTL4, SFCSTR and the report files (SST722RP/SST722R2) definitions are
  Not found in staging; their structure is inferred from the call sites;
  anything not observable is "Unable to determine from source code."
- The SGM527 school-authority source data is outside the staged source (utility
  in the shared library); the table it checks is not documented here.
- The report programs SST722/SFC767 are not staged; the printed layouts cannot
  be documented.
- In a relational modernisation: a run-scoped detail table
  book_detail(run_id, store, class, student, book_code, start, end,
  teacher_count, base, unit) produced by one query; the selection work files
  become run-scoped parameter tables; the SGM527 call becomes a join to a
  user_school_authorisation table.

## Diagram File Index

| Figure | File | Status |
|---|---|---|
| ERD (Figure 1) | diagrams/fig4_erd.jpg | to be rendered separately; mermaid source in section 2 of this document |

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2, module S540 (SST720 family, 4-file batch set) |
