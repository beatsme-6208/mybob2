# SST867 -- New Intake Report Fr Student Class
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | To be rendered separately | Section 5 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | To be rendered separately | Section 6 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | To be rendered separately | Section 6 |
| Figure 4 | `diagrams/fig4_erd.jpg` | To be rendered separately | Section 9A |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Component Graph and Call Hierarchy](#6-component-graph-and-call-hierarchy)
7. [Input and Output Specification](#7-input-and-output-specification)
8. [Business Rules (Full)](#8-business-rules-full)
9. [User Stories (Full)](#9-user-stories-full)
9A. [Entity Relationship Diagram (Full)](#9a-entity-relationship-diagram-full)
10. [Data Files and Work Files](#10-data-files-and-work-files)
11. [Technical Observations](#11-technical-observations)
12. [Appendix A -- Dependency Availability](#12-appendix-a---dependency-availability)
13. [Appendix B -- Staged Source Files](#13-appendix-b---staged-source-files)
14. [Appendix C -- Modification History](#14-appendix-c---modification-history)

---

## 1. Executive Summary

Module S551 lets a school administration user request the "new intake" report for a
span of student start months (up to 12 months, derived from the YYYYMM difference
check). The user optionally limits scope to schools and course units (single,
multi-select, or all) and may schedule the run for a later time on the same day. On
accept, the controller stages the scope into per-run work file members and submits a
single background job (NWI_RPT) that extracts the in-scope student movement records,
enriches them with class/course master data, and produces two reports (student-level
SST870 and course-level SST871). The controller contains no authentication program
call; access is enforced by the calling menu and IBM i object authority.

## 2. Program Overview

| Item | Value |
|---|---|
| Module | S551 -- New Intake Report Fr Student Class |
| Primary program | SST867 (selection panel, OPM RPG) |
| Controller | SST867CL (OPM CL) |
| Batch wrapper | SST868JQ (OPM CL, submitted as job NWI_RPT) |
| Batch steps | SST872 (extract), SST868 (enrich), SST869 (course work file), SST871 (details report), SST870 (summary report) |
| Screen | SST867FM (SCRN1 control + SCRN2 subfile pattern is not used here; single selection screen) |
| Auth | None in staged entry point; menu + object authority |
| Creator | Janice Tay (TAYLH); last amendment 29022 (sales team/staff file access-store check) |

## 3. Functional Specification

3.1 The panel collects: school number (or multi/blank), course unit (or multi/blank),
student start month from (YYYYMM), student start month to (YYYYMM), optional run-at
date and time.

3.2 On Accept the panel validates (see Section 8), writes one scope row per in-scope
school into WRKDLC and one row per in-scope course unit into WRKDPT, and signals
accept to the controller.

3.3 The controller resolves the run queue through the menu control utility (MENU16,
queue reference 9322) and submits the batch wrapper SST868JQ as job NWI_RPT,
scheduling it with SCDDATE/SCDTIME when a run-at date/time was entered. A job-queue
notification (MSGJOBQ, key NWI_INTAKE) informs the user.

3.4 The batch wrapper derives first/last day dates from the YYYYMM values, builds an
OPNQRYF view over SSTMTM for records whose current start date falls in the span and
is not equal to the current end date, and runs SST872 (extract to WRKSST), SST868
(enrich to WRKSSN), SST869 (course work file WRKSCN), SST871 (details report on
sorted WRKSCN1) and SST870 (summary report on sorted WRKSSN1), then removes all file
overrides and zaps the per-run members.

## 4. Logical Application Structure

SST867CL (controller)
- MBRGET / ADDMBR / OVRDBF -- create and bind the per-run member
- SST867 -- selection panel (writes WRKDLC, WRKDPT)
- MENU16 -- resolve run queue
- SBMJOB SST868JQ -- submit batch
- MSGJOBQ -- notify user
- ZAPMBR -- on cancel, remove member

SST868JQ (batch)
- OVRDBF re-bind + OVRPRTF
- OPNQRYF over SSTMTM
- SST872 -> WRKSST
- SST868 -> WRKSSN
- SST869 -> WRKSCN
- SST871 (WRKSCN1) and SST870 (WRKSSN1)
- DLTOVR *ALL, ZAPMBR cleanup

SST867 (panel subroutines)
- CHKSTR -- school validation (SGM527 check commented out)
- CHKCRU -- course unit validation
- WRTDTA -- write scope rows to WRKDLC / WRKDPT
- Run-at date/time validation block (DAT505/IDATE/DAT506/DATCHG/DATE10/DATGET/DAT507/DAT508)

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST867 via controller SST867CL] --> B[Enter school, course unit, month span, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school/unit invalid| B
    D -->|month from or to invalid| B
    D -->|span over 12 months| B
    D -->|run date/time invalid| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job NWI_RPT with SCDDATE and SCDTIME]
    F -->|no| H[Submit job NWI_RPT now]
    G --> I[Notify user via MSGJOBQ NWI_INTAKE]
    H --> I
    I --> J[Batch SST868JQ: OPNQRYF view on SSTMTM start date range, start not equal end]
    J --> K[SST872 extracts to WRKSST]
    K --> L[SST868 enriches and writes WRKSSN]
    L --> M[SST869 builds WRKSCN]
    M --> N[SST871 details report on sorted WRKSCN]
    M --> O[SST870 summary report on sorted WRKSSN]
    N --> P[Cleanup: DLTOVR and ZAPMBR all work members]
    O --> P
    P --> Z
```

## 6. Component Graph and Call Hierarchy

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SST867CL[SST867CL controller] --> SST867[SST867 panel]
    SST867CL --> MENU16
    SST867CL --> SBMJOB[SBMJOB NWI_RPT]
    SST867CL --> MSGJOBQ
    SST867 --> SST632[multi-school SST632]
    SST867 --> SST633[multi-unit SST633]
    SBMJOB --> SST868JQ[SST868JQ batch]
    SST868JQ --> SST872
    SST868JQ --> SST868
    SST868JQ --> SST869
    SST868JQ --> SST871
    SST868JQ --> SST870
    SST868 --> SGMCLS[SGMCLS]
    SST868 --> SGMCCU[SGMCCU]
    SST868 --> SGMCCT[SGMCCT]
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    ROOT[SST867CL] --> P1[SST867]
    ROOT --> P2[MBRGET]
    ROOT --> P3[ADDMBR]
    ROOT --> P4[MENU16]
    ROOT --> P5[SST868JQ via SBMJOB]
    ROOT --> P6[MSGJOBQ]
    ROOT --> P7[ZAPMBR on cancel]
    P1 --> C1[SST632]
    P1 --> C2[SST633]
    P1 --> C3[DAT505 IDATE DAT506 DATCHG DATE10 DATGET DAT507 DAT508]
    P5 --> B1[SST872]
    P5 --> B2[SST868]
    P5 --> B3[SST869]
    P5 --> B4[SST871]
    P5 --> B5[SST870]
    P5 --> B6[ZAPMBR]
    B2 --> E1[SGMCLS]
    B2 --> E2[SGMCCU]
    B2 --> E3[SGMCCT]
```

## 7. Input and Output Specification

### 7.1 Selection screen (SST867)

| Field | Type | Entry | Notes |
|---|---|---|---|
| School number | 3-digit | Single, multi (Cmd02), or blank | Multi shows "Multi-selected"; blank = all stores |
| Course unit | Code | Single, multi (Cmd04), or blank | Multi shows "Multi-selected"; blank = all units |
| Student Start Month From | YYYYMM | Required | First-day-of-month form validated |
| Student Start Month To | YYYYMM | Required | Must be at least the from-month |
| Run at Date | Date | Optional | Valid date, not later than today |
| Run at Time | HHMMSS | Optional | 000000-235959; if date is today, not before current time |

Operator keys: Cmd01 Return (cancel), Cmd02 Multi School, Cmd04 Multi Course Unit,
Cmd07 Accept Selections.

### 7.2 Report output

Two reports are produced by the batch job: SST871 (course-level details) and SST870
(student-level summary). Report programs and printer files are Not found in staging;
report layout: Unable to determine from source code.

## 8. Business Rules (Full)

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job (job name NWI_RPT) that calls the
batch wrapper SST868JQ, on the job queue resolved by the menu control utility (MENU16,
queue reference 9322). A job-queue notification (MSGJOBQ, key NWI_INTAKE) is posted so
the requesting user is informed that the job has been scheduled.
Source: SST867CL.CLP (MENU16 9322, SBMJOB, MSGJOBQ 'NWI_INTAKE').

### BR-002: Student Start Month From is mandatory and must be a valid YYYYMM
The from-month is rejected when zero ("Month from must not be blank !"), when it does
not form a valid calendar date in first-day-of-month form (SGM525 check -- "Month from
must be in YYYYMM format."), or when the year is outside the accepted range (DAT506
check, validator's own error text).
Source: SST867.RPG month-from validation and error table.

### BR-003: Student Start Month To is mandatory, valid, and not before the from-month
The to-month undergoes the same three checks (blank, format, year range). In addition
the to-month must be greater than or equal to the from-month ("Month to must be >=
Month from.").
Source: SST867.RPG month-to validation and error table.

### BR-004: The month span is capped at twelve months
The difference between the two YYYYMM values is computed; when the raw difference
exceeds 12 the constant 88 is subtracted before the final comparison, and a resulting
difference of 12 or more is rejected with "Months difference must not be greater than
12 months." With valid year-month values this in practice limits the request to spans
whose raw YYYYMM difference is below the 12-month boundary (for example, a span within
a single calendar year).
Source: SST867.RPG (MDIFF SUB/IFGT 12/SUB 88/IFGE 12).

### BR-005: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year range
via DAT506) and must not be later than the current system date; the run time must be in
the range 000000-235959 with minutes and seconds each at most 59, and when the run
date is today the run time must be at or after the current system time.
Source: SST867.RPG run-at validation block.

### BR-006: School scope is single, multi, or all
The user may enter one school number, invoke the multi-school selector (Cmd02, program
SST632) to pick one or many schools, or leave the field blank. A multi-selection puts
the field into write-protected mode showing "Multi-selected". A single entered school
must exist in the store master (TBLSTR); the 29022 amendment (TAYLH) commented out the
user store-authorization check (SGM527) that the sibling panels (SST567, SST965) still
apply, so a single school is existence-checked only. A blank school expands at accept
time to ALL stores in the store master, also without an authorization filter.
Source: SST867.RPG Cmd02 handler, CHKSTR (with the SGM527/SCHUAL check commented out),
blank-school expansion, and modification history.

### BR-007: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector (Cmd04,
program SST633), or leave the field blank. A single code must exist in the course unit
listing (SGMCCUL1); a multi-selection write-protects the field showing
"Multi-selected"; a blank expands at accept time to all course units in the course unit
listing.
Source: SST867.RPG Cmd04 handler, CHKCRU, WRTDTA unit scope.

### BR-008: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it
to the scope work files WRKDLC (schools) and WRKDPT (course units), and overrides them.
On Accept the panel writes one row per in-scope school into WRKDLC and one row per
in-scope course unit into WRKDPT. The batch job re-binds the same member and removes it
on completion (ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST867CL.CLP, SST867.RPG WRTDTA, SST868JQ.CLP.

### BR-009: Only not-yet-ended student class records in the month span are extracted
The batch wrapper builds an OPNQRYF view over the student movement transaction master
(SSTMTM) selecting records whose current start date is on or after the first day of the
from-month and on or before the last day of the to-month, and whose current start date
is not equal to the current end date (records that started and ended on the same day
are excluded).
Source: SST868JQ.CLP SELCON condition and OPNQRYF.

### BR-010: Each extracted record is enriched with class, course unit and course master data
The staged extractor SST868 reads the student extract work file (WRKSST) and, for each
record, reads the student movement records for that student (logical SSTMTML1 keyed on
student number) whose start date equals the end date or starts on/after the class start
date; it then resolves the class master (SGMCLS, by class number) for the school, the
course unit master (SGMCCU, by unit number) for the unit short name, and the course
master (SGMCCT, by course number) for the course base number, sub-subject, category and
course short name. The enriched row is written to the report work file WRKSSN.
Source: SST868.RPG main loop and GETCLS subroutine.

### BR-011: The report is produced by two report programs on sorted work files
After enrichment, the batch wrapper builds a course-level work file (WRKSCN) via
SST869, opens it sorted by school, course base, course short name and commencement
month (WRKSCN1) and calls SST871 (details report) with the from/to months; it then
opens the student work file (WRKSSN) sorted by school, course base, commencement month,
course short name, unit short name, class number and student number (WRKSSN1) and calls
SST870 (summary report) with the from/to months. Both report programs and their printer
files are Not found in staging; report layout: Unable to determine from source code.
Source: SST868JQ.CLP.

### BR-012: All temporary work is cleaned up after the run
At the end of the batch job all file overrides are removed and the per-run work file
members WRKDLC, WRKDPT, WRKSST, WRKSSN and WRKSCN are deleted (ZAPMBR).
Source: SST868JQ.CLP and SST867CL.CLP.

## 9. User Stories (Full)

### US-001 -- Request the new intake report for a start-month span
As a school administration user I want to request the new intake report for a span of
student start months so that I can review the students who started classes within that
period.

Acceptance criteria:
1. Given the panel is open, when I enter a start month from and a start month to in
   YYYYMM format and press Accept, then the selections are validated and a background
   report job is submitted.
2. Given the from-month is blank, zero, not a valid YYYYMM value, or outside the
   accepted year range, when I press Accept, then I am told the from-month is invalid
   and can correct it (the screen returns with my other entries retained).
3. Given the to-month is invalid or earlier than the from-month, when I press
   Accept, then I am told the to-month must be valid and at least the from-month.
4. Given the adjusted month difference of the span is 12 or more, when I press
   Accept, then I am told the months difference must not be greater than 12 months.
5. Given valid selections, when the job is scheduled, then a notification is posted to
   me that the intake report job was scheduled (job name NWI_RPT, notification key
   NWI_INTAKE).

### US-002 -- Limit the report to selected schools and course units
As a school administration user I want to restrict the report to particular schools
and/or course units so that the report covers only the area I am responsible for.

Acceptance criteria:
1. Given I enter a single school number that exists in the store master, when I press
   Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, when I press Accept,
   then I am told the school selected does not exist.
3. Given I press the Multi School key, when I select one or many schools in the
   multi-school selector, then the school field shows "Multi-selected" and the report
   scope is the selected schools.
4. Given I leave the school field blank, when I press Accept, then the scope is all
   stores in the store master.
5. Given I enter a single course unit code that exists in the course unit listing,
   when I press Accept, then the report scope for course units is that unit only; an
   unknown code is rejected with "Course unit selected does not exist."
6. Given I press the Multi Course Unit key, when I select one or many course units,
   then the unit field shows "Multi-selected" and the scope is the selected units.
7. Given I leave the course unit field blank, when I press Accept, then the scope is
   all course units in the course unit listing.

### US-003 -- Get immediate feedback for an invalid selection
As a school administration user I want to see exactly which entry is wrong so that I
can correct it without re-entering the whole request.

Acceptance criteria:
1. Given any validation fails, when I press Accept, then the offending field is
   flagged on screen, an explanatory message is displayed at the message line, and my
   other entries remain for correction.
2. Given the month-span rule fails, when I press Accept, then both month fields are
   flagged together with the 12-month rule message.

### US-004 -- Optionally schedule the report run for a later time today
As a school administration user I want to specify a run-at date and time for the
report job so that the report is produced at a convenient time.

Acceptance criteria:
1. Given I leave both run-at fields blank, when I press Accept, then the job is
   submitted immediately.
2. Given I enter a run-at date, when I also leave the run-at time blank, then I am
   told the run-at time can only be 0 if the run-at date is blank.
3. Given I enter a run-at date that is not a valid date, outside the accepted year
   range, or later than today, then the corresponding error is shown.
4. Given I enter a run-at time outside 000000-235959, or a time that has already
   passed when the run-at date is today, then the run-at time error is shown.
5. Given a valid run-at date and time, when I press Accept, then the job is scheduled
   for that date and time.

## 9A. Entity Relationship Diagram (Full)

### 9A.1 Entity Overview

| Business entity | Physical file | Role in module |
|---|---|---|
| Store Master | TBLSTR | School validation, school name, blank-school expansion to all stores |
| Course Unit Listing | SGMCCUL1 | Course unit validation, blank-unit expansion |
| Student Movement Transaction Master | SSTMTM | Source of the intake extraction |
| Student Movement Transaction Listing | SSTMTML1 | Per-student movement records read by the enrichment step |
| Class Master | SGMCLS | School of the class |
| Course Unit Master | SGMCCU | Unit short name |
| Course Master | SGMCCT | Course base, sub-subject, category, course short name |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Student Extract | WRKSST | Per-run work member written by SST872 |
| Student Report Data | WRKSSN | Per-run work member written by SST868, read by SST870 |
| Course Report Data | WRKSCN | Per-run work member written by SST869, read by SST871 |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |
| User Authorised School | SCHUAL | Declared by the panel; the check that uses it is commented out |

### 9A.2 ERD Diagram

> **Figure 4 -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STORE_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    CLASS_MASTER ||--o{ STUDENT_MOVEMENT : "class records"
    STUDENT_MOVEMENT ||--o{ STUDENT_EXTRACT : "SST872 in month span"
    STUDENT_EXTRACT ||--o{ STUDENT_REPORT_DATA : "SST868 enriched"
    CLASS_MASTER ||--o{ STUDENT_REPORT_DATA : "school of class"
    COURSE_UNIT_MASTER ||--o{ STUDENT_REPORT_DATA : "unit short name"
    COURSE_MASTER ||--o{ STUDENT_REPORT_DATA : "course details"
    STUDENT_REPORT_DATA ||--o{ COURSE_REPORT_DATA : "SST869 course-level build"
    RUN_SCOPE_SCHOOLS ||--o{ STUDENT_EXTRACT : "filters run"
    RUN_SCOPE_UNITS ||--o{ STUDENT_EXTRACT : "filters run"
    USER_PREFERENCE ||--|| USER_AUTHORISED_SCHOOL : "user access"
    STORE_MASTER ||--o{ USER_AUTHORISED_SCHOOL : "authorised stores"
```

### 9A.3 Key Design Notes

- Per-run physical file members (MBRGET/ADDMBR/OVRDBF/ZAPMBR) isolate concurrent
  report runs; the pattern repeats across the SST intake report family.
- The extraction is an OPNQRYF view over SSTMTM; month bounds are derived from the
  YYYYMM inputs (first day of from-month to last day of to-month).
- Two report programs consume sorted views of the enriched work files.

## 10. Data Files and Work Files

| File | Type | Access | Used by |
|---|---|---|---|
| TBLSTR | PF | Read | SST867 |
| SGMCCUL1 | PF | Read | SST867 |
| MENUCTL | PF | Read (chain key 1) | SST867 |
| MENUPRF | PF | Read (chain by user id) | SST867 |
| SCHUAL | PF | Declared only (check commented out) | SST867 |
| WRKDLC | PF member | Write (panel), read (batch) | SST867 / SST868JQ |
| WRKDPT | PF member | Write (panel), read (batch) | SST867 / SST868JQ |
| SSTMTM | PF | Read via OPNQRYF | SST868JQ |
| SSTMTML1 | LF | Read | SST868 |
| SGMCLS / SGMCCU / SGMCCT | PF | Read | SST868 |
| WRKSST | PF member | Write (SST872), read (SST868) | batch |
| WRKSSN / WRKSSN1 | PF member / view | Write (SST868), read (SST870) | batch |
| WRKSCN / WRKSCN1 | PF member / view | Write (SST869), read (SST871) | batch |

## 11. Technical Observations

1. **Disabled store authorisation (29022, TAYLH).** The amendment "Include check for
   sales team/staff file for user access stores" replaced the SGM527 call with a
   SCHUAL chain, but both are commented out in the staged source. An ORPHANED
   `OUTCDA IFEQ 'Y'` conditional block remains with no preceding SGM527 call to set
   OUTCDA; the active behaviour is existence-check only, and a blank school expands
   to every store without filtering. This differs from the sibling panels SST567 and
   SST965, where the SGM527 authorisation check is still active.
2. **Duplicate and unused error entries.** The error table contains duplicate copies
   of the month-from messages (#11/#12) and a "Month from must be greater than month
   to." (#13) that is never the actual trigger -- the range check uses #18 ("Month to
   must be >= Month from."). Entries #3, #4 and #15 are defined but not raised in this
   version (no report-selection or 'X' fields; authorisation check commented out).
3. **Month-span arithmetic.** The SUB 88 adjustment before the IFGE 12 comparison
   makes the 12-month cap depend on the raw YYYYMM difference; cross-century and
   cross-decade behaviour follows directly from the arithmetic as written.
4. **Report programs absent from staging.** SST872, SST869, SST870, SST871 and their
   printer files are Not found; report layout: Unable to determine from source code.
5. **Cleanup on abnormal termination.** If the batch job abnormally terminates,
   per-run members WRKSST/WRKSSN/WRKSCN may remain (added by the batch job, zapped at
   its end). Panel-side WRKDLC/WRKDPT members are cleaned on Cancel.

## 12. Appendix A -- Dependency Availability

| Dependency | Called by | Availability |
|---|---|---|
| MBRGET | SST867CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ADDMBR | SST867CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ZAPMBR | SST867CL / SST868JQ | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST867 | SST867CL | Available (staged, same folder) |
| SST868JQ | SST867CL (SBMJOB) | Available (staged, same folder) |
| SST868 | SST868JQ | Available (staged, same folder) |
| MENU16 | SST867CL | Available (CTLSRC) |
| MSGJOBQ | SST867CL | Available (CTLSRC) |
| SST632 | SST867 | Available (staged in _SUBPROGRAMS) |
| SST633 | SST867 | Available (staged in _SUBPROGRAMS) |
| SGM525 | SST867 | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST867 (commented out) | Available (staged in _SUBPROGRAMS) |
| DAT505 / IDATE / DAT506 / DATCHG / DATE10 / DATGET / DAT507 / DAT508 | SST867 | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST872 | SST868JQ | Not found |
| SST869 | SST868JQ | Not found |
| SST870 | SST868JQ | Not found |
| SST871 | SST868JQ | Not found |

## 13. Appendix B -- Staged Source Files

| File | Path |
|---|---|
| SST867CL.CLP | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ |
| SST867.RPG | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ |
| SST867FM.DSPF | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ |
| SST868.RPG | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ |
| SST868JQ.CLP | 01_SOURCE_FILE\SST867_New_Intake_Report_Fr_Student_Class\ |

## 14. Appendix C -- Modification History

As recorded in the staged source:

| Date | By | Description |
|---|---|---|
| -- | Janice Tay (TAYLH) | Original creation (panel and batch chain) |
| 29022 | TAYLH | Include check for sales team/staff file for user access stores -- SGM527 call and SCHUAL chain commented out, leaving the store check disabled (see Technical Observations) |

---

*End of SST867 Complete Functional Specification -- Business View v2.0, module S551.*
