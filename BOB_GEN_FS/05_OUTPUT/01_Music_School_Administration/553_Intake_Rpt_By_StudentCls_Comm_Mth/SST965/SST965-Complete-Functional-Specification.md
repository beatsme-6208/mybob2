# SST965 -- Intake Rpt By StudentCls Comm.Mth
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

Module S553 lets a school administration user request the intake report by student
class commencement month: a mandatory from-month and to-month (YYYYMM, no span cap),
a choice of report form 1 and/or form 2 (at least one), a school and course-unit
scope (single, multi-select, or all, with active SGM527 store authorisation), and an
optional run-at date/time. On accept, the scope is staged into per-run work members
and job SST966JQ is submitted. The batch wrapper derives span dates, builds an
OPNQRYF view over the class master for classes whose class start date falls in the
span, extracts per class the student movements of entry types 11/12/22 (new
registered students: NWI, RJN, COV per the screen note), enriches them (SST968), and
prints on SST967RP (180 lines CPI 12, REP1) and/or SST967R2 (132 lines CPI 10, REP2)
via SST967. The controller contains no authentication program call; access is
enforced by the calling menu and IBM i object authority.

## 2. Program Overview

| Item | Value |
|---|---|
| Module | S553 -- Intake Rpt By StudentCls Comm.Mth |
| Primary program | SST965 (selection panel, OPM RPG) |
| Controller | SST965CL (OPM CL) |
| Batch wrapper | SST966JQ (OPM CL, submitted as job SST966JQ) |
| Batch steps | SST966 (extract), SST968 (enrich), SST967 (report) |
| Screen | SST965FM (note: "Only New Registered Students, NWI, RJN & COV Stud") |
| Auth | None in staged entry point; menu + object authority; SGM527 store authorisation active on the panel |
| Creator | Janice Tay (TAYLH) |

## 3. Functional Specification

3.1 The panel collects: school number (or multi/blank), course unit (or multi/blank),
commencement month from and to (YYYYMM, both required), report form inclusion (REP1,
REP2, at least one), and optional run-at date and time.

3.2 On Accept the panel validates (see Section 8), writes one scope row per in-scope
school into WRKDLC and one row per in-scope course unit into WRKDPT (single school
subject to the active SGM527 authorisation check, error 14 on failure; blank school
expands to the user's authorised stores), and signals accept to the controller.

3.3 The controller resolves the run queue through MENU16 (queue reference 9322) and
submits job SST966JQ (scheduled with SCDDATE/SCDTIME when a run-at date/time was
entered). A job-queue notification (MSGJOBQ, key SST966JQ) informs the user.

3.4 The batch wrapper derives FRDATE = FRYM * 100 + 01 and TODATE = TOYM * 100 + 31,
builds an OPNQRYF view over SGMCLS for classes whose class start date (SCLASD) is in
the span, and calls SST966, which for each class row checks the per-run scope
(course units via WRKDPT, schools via WRKDLC), performs SETLL at the class number on
SSTMTML2, and keeps student movements whose entry transaction code is 11, 12 or 22.
SST968 enriches the rows; the wrapper directs the report to SST967RP (180 lines,
CPI 12) when REP1 = 'X' and to SST967R2 (132 lines, CPI 10) when REP2 = 'X', and
calls SST967; the job then removes file overrides and zaps the per-run members.

## 4. Logical Application Structure

SST965CL (controller)
- MBRGET / ADDMBR / OVRDBF -- create and bind the per-run member
- SST965 -- selection panel (writes WRKDLC, WRKDPT)
- MENU16 -- resolve run queue
- SBMJOB job SST966JQ -- submit batch
- MSGJOBQ -- notify user (key SST966JQ)
- ZAPMBR -- on cancel, remove member

SST966JQ (batch)
- Span date derivation; OPNQRYF over SGMCLS
- OVRDBF re-bind; OVRPRTF SST967RP (REP1) / SST967R2 (REP2)
- SST966 -- per-class extraction
- SST968 -- enrichment
- SST967 -- report
- DLTOVR *ALL, ZAPMBR cleanup

SST965 (panel subroutines)
- CHKSTR -- school validation with SGM527 authorisation (active; error 14)
- CHKCRU -- course unit validation
- WRTDTA -- write scope rows to WRKDLC / WRKDPT
- Run-at date/time validation block (DAT505/IDATE/DAT506/DATCHG/DATE10/DATGET/DAT507/DAT508)
- Month validation block (SGM525/DAT506, range check error 13)

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST965 via controller SST965CL] --> B[Enter school, unit, commencement month from/to, report forms, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school or unit invalid| B
    D -->|month from or to invalid| B
    D -->|to before from| B
    D -->|no report form selected| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job SST966JQ with SCDDATE and SCDTIME]
    F -->|no| H[Submit job SST966JQ now]
    G --> I[Notify user via MSGJOBQ SST966JQ]
    H --> I
    I --> J[Batch: derive span dates, OPNQRYF on SGMCLS class start date range]
    J --> K[SST966: per class, scope check, SETLL SSTMTML2, keep entry types 11/12/22]
    K --> L[SST968 enriches rows]
    L --> M{Report forms}
    M -->|REP1| N[OVRPRTF SST967RP 180 CPI 12]
    M -->|REP2| O[OVRPRTF SST967R2 132 CPI 10]
    N --> P[SST967 prints]
    O --> P
    P --> Q[Cleanup: DLTOVR and ZAPMBR all work members]
    Q --> Z
```

## 6. Component Graph and Call Hierarchy

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SST965CL[SST965CL controller] --> SST965[SST965 panel]
    SST965CL --> MENU16
    SST965CL --> SBMJOB[SBMJOB job SST966JQ]
    SST965CL --> MSGJOBQ
    SST965 --> SST632[multi-school SST632]
    SST965 --> SST633[multi-unit SST633]
    SBMJOB --> SST966JQ[SST966JQ batch]
    SST966JQ --> SST966
    SST966JQ --> SST968
    SST966JQ --> SST967
    SST966JQ --> SGMCLS[SGMCLS via OPNQRYF]
    SST966 --> SSTMTML2[SSTMTML2]
    SST966JQ --> RP1[SST967RP printer]
    SST966JQ --> RP2[SST967R2 printer]
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    ROOT[SST965CL] --> P1[SST965]
    ROOT --> P2[MBRGET]
    ROOT --> P3[ADDMBR]
    ROOT --> P4[MENU16]
    ROOT --> P5[SST966JQ via SBMJOB]
    ROOT --> P6[MSGJOBQ]
    ROOT --> P7[ZAPMBR on cancel]
    P1 --> C1[SST632]
    P1 --> C2[SST633]
    P1 --> C3[SGM527]
    P1 --> C4[SGM525 DAT505 IDATE DAT506 DATCHG DATE10 DATGET DAT507 DAT508]
    P5 --> B1[SST966]
    P5 --> B2[SST968]
    P5 --> B3[SST967]
    P5 --> B4[ZAPMBR]
    B1 --> E1[SSTMTML2]
    B1 --> E2[WRKDLC]
    B1 --> E3[WRKDPT]
```

## 7. Input and Output Specification

### 7.1 Selection screen (SST965)

| Field | Type | Entry | Notes |
|---|---|---|---|
| School number | 3-digit | Single, multi (Cmd02), or blank | SGM527 authorisation active (error 14); blank = authorised stores |
| Course unit | Code | Single, multi (Cmd04), or blank | Blank = all units |
| Commencement Month From | YYYYMM | Required | Valid month, year range |
| Commencement Month To | YYYYMM | Required | At least the from-month; no 12-month cap |
| Report form REP1 / REP2 | 'X' flags | At least one | REP1 = SST967RP; REP2 = SST967R2 |
| Run at Date | Date | Optional | Valid date, not later than today |
| Run at Time | HHMMSS | Optional | 000000-235959; if date is today, not before current time |

Operator keys: Cmd01 Return (cancel), Cmd02 Multi School, Cmd04 Multi Course Unit,
Cmd07 Accept Selections. Screen note: "Only New Registered Students, NWI, RJN & COV
Stud".

### 7.2 Report output

The report is produced by SST967 (Not found in staging), directed to SST967RP
(180 lines, CPI 12) when REP1 = 'X' and/or SST967R2 (132 lines, CPI 10) when REP2
= 'X'. Report layout: Unable to determine from source code.

## 8. Business Rules (Full)

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job named SST966JQ that calls the
batch wrapper SST966JQ, on the job queue resolved by the menu control utility
(MENU16, queue reference 9322). A job-queue notification (MSGJOBQ, key SST966JQ) is
posted so the requesting user is informed that the job has been scheduled.
Source: SST965CL.CLP.

### BR-002: Commencement Month From and To are both mandatory
Both month fields must be non-zero on Accept; either field that fails the blank,
format (SGM525) or year-range (DAT506) checks is flagged and the panel restarts with
entries retained.
Source: SST965.RPG month validation block.

### BR-003: The to-month must be at or after the from-month
When the to-month is less than the from-month the panel rejects the selection
("Month to must be >= Month from." -- error 13). Unlike the sibling module S551
(SST867), there is NO twelve-month span cap in this module.
Source: SST965.RPG month-range check and error table.

### BR-004: At least one report form must be selected
The panel offers two report-inclusion flags (REP1, REP2). At least one must be marked
'X' ("At least one report must be selected." -- error 3); REP1 drives the SST967RP
override (180 lines, CPI 12) and REP2 drives SST967R2 (132 lines, CPI 10) in the
batch wrapper.
Source: SST965.RPG report validation; SST966JQ.CLP OVRPRTF.

### BR-005: School scope is single, multi, or all, with user store authorization
The user may enter one school number, invoke the multi-school selector (Cmd02,
SST632), or leave the field blank. A single entered school must exist in the store
master (TBLSTR) and the user must be authorised for it (SGM527; unauthorised school
is error 14 in this panel). A blank school expands at accept time to the stores the
user is authorised for. A multi-selection write-protects the field showing
"Multi-selected".
Source: SST965.RPG CHKSTR and WRTDTA.

### BR-006: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector
(Cmd04, SST633), or leave the field blank. A single code must exist in the course
unit listing (SGMCCUL1); a multi-selection write-protects the field; a blank expands
at accept time to all course units in the course unit listing.
Source: SST965.RPG CHKCRU and WRTDTA.

### BR-007: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it
to WRKDLC (schools) and WRKDPT (course units), and overrides them. On Accept the
panel writes one row per in-scope school into WRKDLC and one row per in-scope course
unit into WRKDPT. The batch job re-binds the same member and removes it on completion
(ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST965CL.CLP, SST965.RPG WRTDTA, SST966JQ.CLP.

### BR-008: Classes in the month span are selected from the class master
The batch wrapper derives the span dates as first day of the from-month (FRYM * 100
+ 01) and last day of the to-month (TOYM * 100 + 31) and builds an OPNQRYF view over
the class master (SGMCLS) selecting classes whose class start date (SCLASD) is on or
after the span start and on or before the span end.
Source: SST966JQ.CLP.

### BR-009: For each class, the in-scope student movements of the relevant entry types are extracted
For each class row in the view, SST966 checks the class against the per-run scope
(course units via WRKDPT, schools via WRKDLC), performs SETLL at the class number on
SSTMTML2 (keyed by class, student, start date), and keeps only student movement
records whose entry transaction code is one of 11, 12 or 22 (screen note: "Only New
Registered Students, NWI, RJN & COV Stud"); other records are skipped.
Source: SST966.RPG extract loop; SST965FM.DSPF note.

### BR-010: Enrichment and dual-form printing
SST968 (Not found in staging) processes the extracted rows. The batch wrapper directs
the report to SST967RP (180 lines, CPI 12) when REP1 is 'X' and to SST967R2 (132
lines, CPI 10) when REP2 is 'X', and calls the report program SST967 (Not found in
staging). Report layout: Unable to determine from source code.
Source: SST966JQ.CLP.

### BR-011: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year
range via DAT506) and must not be later than the current system date; the run time
must be in the range 000000-235959 with minutes and seconds each at most 59, and when
the run date is today the run time must be at or after the current system time.
Source: SST965.RPG run-at validation block.

## 9. User Stories (Full)

### US-001 -- Request the intake report by commencement month span
As a school administration user I want to request the intake report for student
classes commencing within a month span so that I can review new intake activity by
the month classes start.

Acceptance criteria:
1. Given the panel is open, when I enter a commencement month from and a
   commencement month to in YYYYMM format and press Accept, then the selections are
   validated and the batch job SST966JQ is submitted (notification key SST966JQ).
2. Given either month is blank, not a valid YYYYMM value, or outside the accepted
   year range, when I press Accept, then the month field is flagged with the month
   error and my other entries are retained.
3. Given the to-month is earlier than the from-month, when I press Accept, then I am
   told the to-month must be at or after the from-month (error 13).
4. Given any span (no twelve-month cap), when the months are valid, then the span is
   accepted and the batch derives first-day/last-day dates for the class start date
   selection.

### US-002 -- Choose which report form(s) to include
As a school administration user I want to choose report form 1, form 2, or both so
that I get the output layout(s) I need.

Acceptance criteria:
1. Given I mark REP1 with 'X', when I press Accept, then the batch job directs the
   report to the 180-line CPI 12 printer form (SST967RP).
2. Given I mark REP2 with 'X', when I press Accept, then the batch job directs the
   report to the 132-line CPI 10 printer form (SST967R2).
3. Given I press Accept with neither form marked, then I am told at least one report
   must be selected (error 3).

### US-003 -- Limit the report to selected schools and course units
As a school administration user I want to restrict the report to particular schools
and/or course units so that the report covers only the area I am responsible for.

Acceptance criteria:
1. Given I enter a single school number that exists and for which I am authorised,
   when I press Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, then I am told the
   school selected does not exist.
3. Given I enter a single school number for which I am not authorised, then I am told
   I am not authorised to access this school (error 14 in this panel; SGM527 active).
4. Given I press the Multi School key and select one or many schools, then the school
   field shows "Multi-selected" and the scope is the selected schools.
5. Given I leave the school field blank, then the scope is the stores I am authorised
   for.
6. Given I enter a single course unit code that exists, then the unit scope is that
   unit only; an unknown code is rejected.
7. Given I press the Multi Course Unit key and select one or many units, then the
   unit field shows "Multi-selected"; a blank unit expands to all course units.

### US-004 -- Optionally schedule the report run for a later time today
As a school administration user I want to specify a run-at date and time for the
report job so that the report is produced at a convenient time.

Acceptance criteria:
1. Given I leave both run-at fields blank, when I press Accept, then the job is
   submitted immediately.
2. Given I enter a run-at date without a run-at time, then I am told the run-at time
   can only be 0 if the run-at date is blank.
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
| Store Master | TBLSTR | School validation (existence + SGM527 authorisation), blank-school expansion |
| Course Unit Listing | SGMCCUL1 | Course unit validation, blank-unit expansion |
| Class Master | SGMCLS | Source of the class selection (SCLASD in the month span) |
| Student Movement Transaction Master | SSTMTM | Parent file; layout staged |
| Student Movement Transaction Listing | SSTMTML2 | Class-keyed access path used per class by the extract |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Class Intake Extract | Per-run work file (written by SST966) | Entry-type 11/12/22 movements per in-scope class |
| Enriched Report Data | Per-run work file (written by SST968, Not found) | Read by the SST967 report |
| Printer: Report Form 1 | SST967RP | 180 lines, CPI 12 (REP1) |
| Printer: Report Form 2 | SST967R2 | 132 lines, CPI 10 (REP2) |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |

### 9A.2 ERD Diagram

> **Figure 4 -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STORE_MASTER ||--o{ CLASS_MASTER : "hosts classes"
    CLASS_MASTER ||--o{ STUDENT_MOVEMENT_LISTING : "class-keyed movements"
    STUDENT_MOVEMENT_LISTING ||--o{ CLASS_INTAKE_EXTRACT : "SST966 entry types 11 12 22"
    CLASS_INTAKE_EXTRACT ||--o{ ENRICHED_REPORT_DATA : "SST968 enriched"
    ENRICHED_REPORT_DATA ||--o{ PRINT_OUTPUT : "SST967 via SST967RP or SST967R2"
    RUN_SCOPE_SCHOOLS ||--o{ CLASS_INTAKE_EXTRACT : "scope filter"
    RUN_SCOPE_UNITS ||--o{ CLASS_INTAKE_EXTRACT : "scope filter"
    USER_PREFERENCE ||--|| USER_PROFILE : "user number"
    USER_PROFILE ||--o{ STORE_MASTER : "authorised stores SGM527"
```

### 9A.3 Key Design Notes

- The class selection is an OPNQRYF view over SGMCLS bounded by derived
  first-day/last-day dates; no span cap.
- The per-class extraction is a SETLL + forward read of SSTMTML2 filtered to entry
  transaction codes 11/12/22.
- Two active printer forms (REP1 and REP2 both live).

## 10. Data Files and Work Files

| File | Type | Access | Used by |
|---|---|---|---|
| TBLSTR | PF | Read | SST965 |
| SGMCCUL1 | PF | Read | SST965 |
| MENUCTL | PF | Read (chain key 1) | SST965 |
| MENUPRF | PF | Read (chain by user id) | SST965 |
| WRKDLC / WRKDPT | PF members | Write (panel), read (batch) | SST965 / SST966 |
| SGMCLS | PF | Read via OPNQRYF | SST966JQ |
| SSTMTML2 | LF | Read (SETLL + forward) | SST966 |
| SSTMTM | PF | Parent of SSTMTML2 (layout staged) | -- |
| Class intake extract | PF member (name per staged usage) | Write (SST966) | batch |
| Enriched report data | PF member (name: Unable to determine from source code) | Write (SST968), read (SST967) | batch |
| SST967RP / SST967R2 | Printer | OVRPRTF (REP1 / REP2) | SST966JQ |

## 11. Technical Observations

1. **No span cap.** Unlike S551 (SUB 88 / 12-month check), SST965 has no span limit;
   wide ranges drive a full class-master view and a per-class movement scan.
2. **Error numbering differs from siblings.** The unauthorised-school error is
   numbered 14 in this panel's error table (15 in SST867's table); the month-range
   message is 13 here (18 in SST867's table). Functional behaviour is equivalent.
3. **Entry-type filter is hard-coded.** SST966 keeps entry transaction codes 11, 12
   and 22 only; the screen note maps this to "NWI, RJN & COV". The code-to-label
   mapping beyond the staged files: Unable to determine from source code.
4. **Enrichment and report programs absent from staging.** SST968 and SST967 are Not
   found; report layout: Unable to determine from source code.
5. **Active store authorisation.** The SGM527 user-store authorisation check is
   active (contrast with SST867, where it is commented out).
6. **Cleanup on abnormal termination.** If the batch job abnormally terminates,
   per-run members may remain; panel-side WRKDLC/WRKDPT members are cleaned on
   Cancel.

## 12. Appendix A -- Dependency Availability

| Dependency | Called by | Availability |
|---|---|---|
| MBRGET | SST965CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ADDMBR | SST965CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ZAPMBR | SST965CL / SST966JQ | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST965 | SST965CL | Available (staged, same folder) |
| SST966JQ | SST965CL (SBMJOB) | Available (staged, same folder) |
| SST966 | SST966JQ | Available (staged, same folder) |
| MENU16 | SST965CL | Available (CTLSRC) |
| MSGJOBQ | SST965CL | Available (CTLSRC) |
| SST632 | SST965 | Available (staged in _SUBPROGRAMS) |
| SST633 | SST965 | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST965 | Available (staged in _SUBPROGRAMS) -- active in this panel |
| SGM525 / DAT506 / DAT505 / IDATE / DATCHG / DATE10 / DATGET / DAT507 / DAT508 | SST965 | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST968 | SST966JQ | Not found |
| SST967 | SST966JQ | Not found |

## 13. Appendix B -- Staged Source Files

| File | Path |
|---|---|
| SST965CL.CLP | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ |
| SST965.RPG | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ |
| SST965FM.DSPF | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ |
| SST966.RPG | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ |
| SST966JQ.CLP | 01_SOURCE_FILE\SST965_Intake_Rpt_By_StudentCls_Comm_Mth\ |

## 14. Appendix C -- Modification History

As recorded in the staged source:

| Date | By | Description |
|---|---|---|
| -- | Janice Tay (TAYLH) | Original creation (panel and batch chain) |

(No dated amendment markers are present in the staged SST965/SST966 source beyond the
creation header; the screen carries the note "Only New Registered Students, NWI, RJN
& COV Stud".)

---

*End of SST965 Complete Functional Specification -- Business View v2.0, module S553.*
