# SST567 -- Intake Rpt By Student Cls Crt Date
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

Module S552 lets a school administration user request the intake report for student
classes created within a creation-date span. The panel also collects a student class
start date range, six entry-status selections (NEW, NWI, RJN, COV, ADV, TFR -- at
least one required), a school and course-unit scope (single, multi-select, or all,
with active SGM527 store authorisation), and an optional run-at date/time. On accept,
the scope is staged into per-run work members and a background job (SST568JQ) is
submitted; the batch step walks the creation-date-ordered student movement listing
from the from-date SETLL point, extracts to the work file, enriches (SST569), and
prints via SST570 on printer file SST570RP (180 lines, CPI 12) when REP1 = 'X'. As a
consequence of the 271117 amendment, most batch-level filters and the REP2 path are
commented out in the staged source (see Technical Observations). The controller
contains no authentication program call; access is enforced by the calling menu and
IBM i object authority.

## 2. Program Overview

| Item | Value |
|---|---|
| Module | S552 -- Intake Rpt By Student Cls Crt Date |
| Primary program | SST567 (selection panel, OPM RPG) |
| Controller | SST567CL (OPM CL) |
| Batch wrapper | SST568JQ (OPM CL, submitted via SBMJOB) |
| Batch steps | SST568 (extract), SST569 (enrich), SST570 (report) |
| Screen | SST567FM |
| Auth | None in staged entry point; menu + object authority; SGM527 store authorisation active on the panel |
| Creator | Janice Tay (TAYLH); last amendment 271117 |

## 3. Functional Specification

3.1 The panel collects: school number (or multi/blank), course unit (or multi/blank),
student class creation date from and to (DDMMYYYY on screen, converted to YMD work
dates), student class start date from and to, six entry-status flags (NEW, NWI, RJN,
COV, ADV, TFR), report inclusion (REP1, REP2), and optional run-at date and time.

3.2 On Accept the panel validates (see Section 8), writes one scope row per in-scope
school into WRKDLC and one row per in-scope course unit into WRKDPT (single school
subject to the active SGM527 authorisation check; blank school expands to the
user's authorised stores), and signals accept to the controller.

3.3 The controller resolves the run queue through MENU16 (queue reference 9322) and
submits SST568JQ (scheduled with SCDDATE/SCDTIME when a run-at date/time was
entered). A job-queue notification (MSGJOBQ, key INTAKE_RPT) informs the user.

3.4 The batch wrapper SST568JQ calls SST568, which clears the per-run extract member,
performs SETLL at the creation-date from value on the listing SSTMTML5, and reads
forward writing the selected rows (extract type flag SWTYPE) to the extract work file.
SST569 enriches the rows; when REP1 = 'X' the report is directed to SST570RP (180
lines, CPI 12) and SST570 prints; the job then removes file overrides and zaps the
per-run members.

## 4. Logical Application Structure

SST567CL (controller)
- MBRGET / ADDMBR / OVRDBF -- create and bind the per-run member
- SST567 -- selection panel (writes WRKDLC, WRKDPT)
- MENU16 -- resolve run queue
- SBMJOB SST568JQ -- submit batch
- MSGJOBQ -- notify user (key INTAKE_RPT)
- ZAPMBR -- on cancel, remove member

SST568JQ (batch)
- OVRDBF re-bind; OVRPRTF SST570RP when REP1 = 'X'
- SST568 -- creation-date extraction into the extract work file
- SST569 -- enrichment
- SST570 -- report
- DLTOVR *ALL, ZAPMBR cleanup

SST567 (panel subroutines)
- CHKSTR -- school validation with SGM527 authorisation (active)
- CHKCRU -- course unit validation
- WRTDTA -- write scope rows to WRKDLC / WRKDPT
- Run-at date/time validation block (DAT505/IDATE/DAT506/DATCHG/DATE10/DATGET/DAT507/DAT508)
- Entry-status validation (at least one, 'X' only)

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Open panel SST567 via controller SST567CL] --> B[Enter school, unit, creation date span, start date span, entry statuses, optional run date/time]
    B --> C{User command}
    C -->|Cmd01| Z[End; work member removed]
    C -->|Cmd02| M1[Multi-school selector SST632]
    C -->|Cmd04| M2[Multi course-unit selector SST633]
    M1 --> B
    M2 --> B
    C -->|Cmd07 Accept| D{Validations}
    D -->|school or unit invalid| B
    D -->|date span invalid| B
    D -->|no entry status selected| B
    D -->|valid| E[Write scope rows to WRKDLC and WRKDPT]
    E --> F{Run date supplied}
    F -->|yes| G[Schedule job with SCDDATE and SCDTIME]
    F -->|no| H[Submit job now]
    G --> I[Notify user via MSGJOBQ INTAKE_RPT]
    H --> I
    I --> J[Batch SST568JQ: SST568 reads SSTMTML5 from creation-date SETLL point]
    J --> K[SST569 enriches extract rows]
    K --> L{REP1 equals X}
    L -->|yes| M[OVRPRTF SST570RP 180 lines CPI 12]
    L -->|no| N[No report override]
    M --> O[SST570 prints report]
    N --> O
    O --> P[Cleanup: DLTOVR and ZAPMBR all work members]
    P --> Z
```

## 6. Component Graph and Call Hierarchy

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    SST567CL[SST567CL controller] --> SST567[SST567 panel]
    SST567CL --> MENU16
    SST567CL --> SBMJOB[SBMJOB batch job]
    SST567CL --> MSGJOBQ
    SST567 --> SST632[multi-school SST632]
    SST567 --> SST633[multi-unit SST633]
    SBMJOB --> SST568JQ[SST568JQ batch]
    SST568JQ --> SST568
    SST568JQ --> SST569
    SST568JQ --> SST570
    SST568 --> SSTMTML5[SSTMTML5]
    SST568JQ --> RP[SST570RP printer]
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    ROOT[SST567CL] --> P1[SST567]
    ROOT --> P2[MBRGET]
    ROOT --> P3[ADDMBR]
    ROOT --> P4[MENU16]
    ROOT --> P5[SST568JQ via SBMJOB]
    ROOT --> P6[MSGJOBQ]
    ROOT --> P7[ZAPMBR on cancel]
    P1 --> C1[SST632]
    P1 --> C2[SST633]
    P1 --> C3[SGM527]
    P1 --> C4[DAT505 IDATE DAT506 DATCHG DATE10 DATGET DAT507 DAT508]
    P5 --> B1[SST568]
    P5 --> B2[SST569]
    P5 --> B3[SST570]
    P5 --> B4[ZAPMBR]
    B1 --> E1[SSTMTML5]
```

## 7. Input and Output Specification

### 7.1 Selection screen (SST567)

| Field | Type | Entry | Notes |
|---|---|---|---|
| School number | 3-digit | Single, multi (Cmd02), or blank | SGM527 authorisation active; blank = authorised stores |
| Course unit | Code | Single, multi (Cmd04), or blank | Blank = all units |
| Creation Date From / To | DDMMYYYY | Required span | Converted to YMD work dates |
| Start Date From / To | DDMMYYYY | Secondary range | Staged for batch; batch filter commented out (271117) |
| Entry statuses NEW/NWI/RJN/COV/ADV/TFR | 'X' flags | At least one | 'X' only |
| Report Include REP1 / REP2 | 'X' flags | REP1 active | REP2 path commented out (271117) |
| Run at Date | Date | Optional | Valid date, not later than today |
| Run at Time | HHMMSS | Optional | 000000-235959; if date is today, not before current time |

Operator keys: Cmd01 Return (cancel), Cmd02 Multi School, Cmd04 Multi Course Unit,
Cmd07 Accept Selections.

### 7.2 Report output

The report is produced by SST570 (Not found in staging), directed to printer file
SST570RP (180 lines, CPI 12) when REP1 = 'X'. Report layout: Unable to determine
from source code.

## 8. Business Rules (Full)

### BR-001: The report runs as one background job on a centrally resolved run queue
On Accept the controller submits a single batch job that calls the batch wrapper
SST568JQ, on the job queue resolved by the menu control utility (MENU16, queue
reference 9322). A job-queue notification (MSGJOBQ, key INTAKE_RPT) is posted so the
requesting user is informed that the job has been scheduled.
Source: SST567CL.CLP.

### BR-002: Student class creation dates define the extraction span
The panel collects a creation date from and a creation date to (screen format
DDMMYYYY, converted to YYYYMMDD for processing). The batch extraction starts the read
of the creation-date-ordered student movement listing at the from-date (SETLL), so
the report covers classes created from that date onward. After the 271117 amendment
the creation-date upper-bound break in the batch extract is commented out.
Source: SST567.RPG date conversion; SST568.RPG SETLL WFRDT on SSTMTML5.

### BR-003: Student class start dates are collected as a secondary range
The panel also collects a student class start date from and to (DDMMYYYY). These
values are staged for the batch job; the batch-level start-date range filter is
commented out in the staged source as of 271117, so the start-date range no longer
restricts the extraction in this version.
Source: SST567.RPG; SST568.RPG commented filter block (27117C markers).

### BR-004: At least one entry status must be selected, and only 'X' is accepted
Six entry statuses are offered: NEW, NWI, RJN, COV, ADV, TFR. At least one must be
marked 'X' (error 3); any other character in a status field is rejected (error 4).
The batch-level matching of the selected statuses against the record entry
transaction code is commented out in the staged source as of 271117; in this version
the selection is collected and staged but does not filter the batch rows.
Source: SST567.RPG status validation; SST568.RPG commented SMTETX matching.

### BR-005: Report inclusion selection
The panel carries report-inclusion fields (REP1, REP2). The REP1 flag is honoured by
the batch job: when REP1 is 'X' the report is directed to printer file SST570RP (180
lines, CPI 12). The REP2 path (duplex printer file SST570R2) and the "at least one
report must be selected" check (error 21) were commented out by the 271117 amendment;
only REP1 remains active.
Source: SST567.RPG / SST567FM.DSPF; SST568JQ.CLP OVRPRTF.

### BR-006: School scope is single, multi, or all, with user store authorization
The user may enter one school number, invoke the multi-school selector (Cmd02,
SST632), or leave the field blank. A single entered school must exist in the store
master (TBLSTR) and the user must be authorised for it (SGM527). A blank school
expands at accept time to the stores the user is authorised for. A multi-selection
write-protects the field showing "Multi-selected".
Source: SST567.RPG CHKSTR and WRTDTA (SGM527 active).

### BR-007: Course unit scope is single, multi, or all
The user may enter one course unit code, invoke the multi course-unit selector
(Cmd04, SST633), or leave the field blank. A single code must exist in the course
unit listing (SGMCCUL1); a multi-selection write-protects the field; a blank expands
at accept time to all course units in the course unit listing.
Source: SST567.RPG CHKCRU and WRTDTA.

### BR-008: On accept the scope is staged into per-job work file members
Before submission the controller creates a unique work file member (MBRGET), adds it
to WRKDLC (schools) and WRKDPT (course units), and overrides them. On Accept the
panel writes one row per in-scope school into WRKDLC and one row per in-scope course
unit into WRKDPT. The batch job re-binds the same member and removes it on completion
(ZAPMBR). A Cancel (Cmd01) removes the member immediately.
Source: SST567CL.CLP, SST567.RPG WRTDTA, SST568JQ.CLP.

### BR-009: The batch extraction walks the creation-date listing from the from-date
SST568 first clears the per-run extract member, then performs SETLL at the from-date
on SSTMTML5 (keyed in creation-date order) and reads forward from that point, writing
the selected rows (extract type flag SWTYPE) to the extract work file. In the staged
source the loop-level filters (creation-date upper bound, start-date range,
entry-status match) are commented out (271117).
Source: SST568.RPG.

### BR-010: Enrichment and printing
SST569 (Not found in staging) processes the extract rows; the batch wrapper then
directs the report to SST570RP (180 lines, CPI 12) when REP1 is 'X' and calls the
report program SST570 (Not found in staging). Report layout: Unable to determine
from source code.
Source: SST568JQ.CLP.

### BR-011: Optional run date and time must be consistent and not in the future
Both run fields are either zero (immediate run) or both populated. When populated: the
run date must be a valid date (century via DAT505, calendar check via IDATE, year
range via DAT506) and must not be later than the current system date; the run time
must be in the range 000000-235959 with minutes and seconds each at most 59, and when
the run date is today the run time must be at or after the current system time.
Source: SST567.RPG run-at validation block.

## 9. User Stories (Full)

### US-001 -- Request the intake report by student class creation date span
As a school administration user I want to request the intake report for student
classes created within a date span so that I can review intake activity by the date
the student classes were created.

Acceptance criteria:
1. Given the panel is open, when I enter a creation date from and a creation date to
   and press Accept, then the selections are validated and a background report job is
   submitted (notification key INTAKE_RPT).
2. Given an invalid creation date or an inconsistent span, when I press Accept, then
   the date fields are flagged with the date error and my other entries are retained.
3. Given I also enter a student class start date from and to, when I press Accept,
   then the values are staged for the batch job (the batch-level start-date filter is
   commented out as of 271117, so the start-date range does not restrict the batch
   rows in this version).

### US-002 -- Choose which entry statuses to include
As a school administration user I want to mark which student entry statuses (NEW,
NWI, RJN, COV, ADV, TFR) the report should cover so that I can focus on the intake
types I care about.

Acceptance criteria:
1. Given I mark at least one status with 'X', when I press Accept, then the selection
   is accepted and staged.
2. Given I press Accept with no status marked, then I am told at least one entry
   status must be selected.
3. Given I enter any character other than 'X' in a status field, then I am told to
   use 'X' only.
4. Note: the batch-level matching of the selected statuses against record entry
   transaction codes is commented out (271117); the selection does not filter the
   batch rows in this version.

### US-003 -- Limit the report to selected schools and course units
As a school administration user I want to restrict the report to particular schools
and/or course units so that the report covers only the area I am responsible for.

Acceptance criteria:
1. Given I enter a single school number that exists and for which I am authorised,
   when I press Accept, then the report scope is that school only.
2. Given I enter a single school number that does not exist, then I am told the
   school selected does not exist.
3. Given I enter a single school number for which I am not authorised, then I am told
   I am not authorised to access this school (SGM527, active in this panel).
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
| Student Movement Transaction Master | SSTMTM | Parent file; layout staged |
| Student Movement Transaction Listing | SSTMTML5 | Creation-date-ordered access path used by the batch extraction |
| Run Scope: Schools | WRKDLC | Per-run work member holding the selected schools |
| Run Scope: Course Units | WRKDPT | Per-run work member holding the selected course units |
| Intake Extract | WRKSST (family pattern) | Per-run work member written by SST568 |
| Enriched Report Data | Physical name: Unable to determine from source code | Written by SST569 (Not found), read by SST570 |
| Printer: Main Report | SST570RP | 180 lines, CPI 12 (OVRPRTF when REP1 = 'X') |
| Printer: Duplex Report | SST570R2 | Referenced by the commented-out REP2 path (271117) |
| Menu Control | MENUCTL | Screen header/footer |
| User Preference | MENUPRF | Resolving the user number |

### 9A.2 ERD Diagram

> **Figure 4 -- Logical Entity Relationships**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STORE_MASTER ||--o{ RUN_SCOPE_SCHOOLS : "in-scope stores"
    COURSE_UNIT_LISTING ||--o{ RUN_SCOPE_UNITS : "in-scope units"
    STUDENT_MOVEMENT ||--o{ STUDENT_MOVEMENT_LISTING : "creation-date order"
    STUDENT_MOVEMENT_LISTING ||--o{ INTAKE_EXTRACT : "SST568 from SETLL point"
    INTAKE_EXTRACT ||--o{ ENRICHED_REPORT_DATA : "SST569 enriched"
    ENRICHED_REPORT_DATA ||--o{ PRINT_OUTPUT : "SST570 via SST570RP"
    RUN_SCOPE_SCHOOLS ||--o{ INTAKE_EXTRACT : "filters run"
    RUN_SCOPE_UNITS ||--o{ INTAKE_EXTRACT : "filters run"
    USER_PREFERENCE ||--|| USER_PROFILE : "user number"
    USER_PROFILE ||--o{ STORE_MASTER : "authorised stores SGM527"
```

### 9A.3 Key Design Notes

- The extraction is a forward walk of the creation-date listing from the from-date
  SETLL point; the upper-bound, start-date and status filters are commented out in
  the staged source (271117).
- Per-run physical file members isolate concurrent report runs.
- Only the REP1 printer override (SST570RP, 180 lines CPI 12) is active.

## 10. Data Files and Work Files

| File | Type | Access | Used by |
|---|---|---|---|
| TBLSTR | PF | Read | SST567 |
| SGMCCUL1 | PF | Read | SST567 |
| MENUCTL | PF | Read (chain key 1) | SST567 |
| MENUPRF | PF | Read (chain by user id) | SST567 |
| WRKDLC / WRKDPT | PF members | Write (panel), read (batch) | SST567 / SST568JQ |
| SSTMTML5 | LF | Read (SETLL + forward) | SST568 |
| SSTMTM | PF | Parent of SSTMTML5 (layout staged) | -- |
| Extract work file | PF member | Cleared and written (SST568) | batch |
| Enriched report data | PF member (name: Unable to determine from source code) | Write (SST569), read (SST570) | batch |
| SST570RP / SST570R2 | Printer | OVRPRTF (REP1 active; REP2 commented) | SST568JQ |

## 11. Technical Observations

1. **Batch filters disabled (271117, TAYLH).** In SST568.RPG the lines carrying the
   27117C markers show that the creation-date upper-bound break, the student class
   start-date range filter and the entry-status (SMTETX) matching were commented out.
   The loop walks the listing from the SETLL point and writes matching rows (SWTYPE)
   without those filters. The panel still collects and validates the start-date range
   and the entry statuses, so the on-screen selection and the batch behaviour no
   longer agree in this version.
2. **REP2 path disabled (271117).** The REP2 report-inclusion check and error 21
   ("At least one report must be selected.") are commented out in the panel; the
   SST570R2 duplex override is commented out in the batch wrapper. Only REP1 /
   SST570RP (180 lines, CPI 12) remains active.
3. **Active store authorisation.** Unlike the sibling panel SST867, the SGM527
   user-store authorisation check is active here (single-school entry and
   blank-school expansion).
4. **Enrichment and report programs absent from staging.** SST569 and SST570 are Not
   found; the enriched work file name and report layout: Unable to determine from
   source code.
5. **Cleanup on abnormal termination.** If the batch job abnormally terminates,
   per-run members may remain (added by the controller/batch, zapped at the end).
   Panel-side WRKDLC/WRKDPT members are cleaned on Cancel.

## 12. Appendix A -- Dependency Availability

| Dependency | Called by | Availability |
|---|---|---|
| MBRGET | SST567CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ADDMBR | SST567CL | Not found (staged copy in _SUBPROGRAMS as utility) |
| ZAPMBR | SST567CL / SST568JQ | Not found (staged copy in _SUBPROGRAMS as utility) |
| SST567 | SST567CL | Available (staged, same folder) |
| SST568JQ | SST567CL (SBMJOB) | Available (staged, same folder) |
| SST568 | SST568JQ | Available (staged, same folder) |
| MENU16 | SST567CL | Available (CTLSRC) |
| MSGJOBQ | SST567CL | Available (CTLSRC) |
| SST632 | SST567 | Available (staged in _SUBPROGRAMS) |
| SST633 | SST567 | Available (staged in _SUBPROGRAMS) |
| SGM527 | SST567 | Available (staged in _SUBPROGRAMS) -- active in this panel |
| SGM525 / DAT506 / DAT505 / IDATE / DATCHG / DATE10 / DATGET / DAT507 / DAT508 | SST567 | Available (staged _SUBPROGRAMS / CTLSRC) |
| SST569 | SST568JQ | Not found |
| SST570 | SST568JQ | Not found |

## 13. Appendix B -- Staged Source Files

| File | Path |
|---|---|
| SST567CL.CLP | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ |
| SST567.RPG | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ |
| SST567FM.DSPF | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ |
| SST568.RPG | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ |
| SST568JQ.CLP | 01_SOURCE_FILE\SST567_Intake_Rpt_By_Student_Cls_Crt_Date\ |

## 14. Appendix C -- Modification History

As recorded in the staged source:

| Date | By | Description |
|---|---|---|
| -- | Janice Tay (TAYLH) | Original creation (panel and batch chain) |
| 271117 | TAYLH | Batch-side amendment: creation-date upper bound, start-date range and entry-status filters commented out in SST568; REP2 path and "at least one report" check commented out; only REP1 / SST570RP remains active |

---

*End of SST567 Complete Functional Specification -- Business View v2.0, module S552.*
