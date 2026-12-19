# SST777 -- Retention to Extension Course By Teacher
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 9A |

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

The Retention to Extension Course By Teacher module (S545, primary program
SST777) produces up to three spooled reports answering: for students whose
class records fall in a chosen range of commencement months (optionally for
one teacher, one school base and/or one course unit), which extension class
did the student subsequently join in a candidate course unit. The panel
(SST777) collects School Base (blank = all, single, or multi-select), Course
Unit (blank = all, single, or multi-select), optional Teacher #, Commencement
Month From/To (YYYYMM, To defaults to the current month and must be >= From),
two report flags (details; summary by School Base, Teacher) and an optional
run-at date/time. On Accept, the CL wrapper (SST777CL) submits one batch job
(SST778JQ). The job allocates a family of working-file members (plus four
logical views), opens the class master (SGMCLS) as a query view for the
From..To activity-date window, calls the class extractor SST781 (not staged)
with the teacher number, then runs the extraction program SST778. SST778
builds, per selected teacher class, retention records (student class records
whose end date falls inside the class's month window) in WRKSSN, builds the
candidate extension course-unit set in WRKDBA (selected units, their attached
class units, the units themselves; the SGMCUA advance-to source is commented
out), and for each retention record finds up to three extension classes --
same student, class starting after the retention class end date, class's unit
in the candidate set -- recording each match's start date, class, unit and
class teacher. Report 1 (details, sorted by SchoolBase/Teacher#) is printed
by SST779; Report 2 (summary) by SST782 plus SST780. All four companion
programs (SST781, SST779, SST782, SST780) are not staged, so the class
extraction criteria and all printed report content are Unable to determine
from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SST777CL.CLP | 81 | CL entry wrapper: working members, panel, submit batch job |
| SST777.RPG | 537 | Panel program: selection, validation, working-list writes |
| SST777FM.DSPF | 133 | Selection screen (record format SCRN1) |
| SST778.RPG | 345 | Extraction/matching program: retention records + extension matches |
| SST778JQ.CLP | 138 | Batch job wrapper: working files, class query view, dispatch |

### 1.2 Scope

In scope: the interactive-to-batch chain (SST777CL, SST777, SST778JQ,
SST778). Out of scope: SST781 (class extraction), SST779 / SST782 / SST780
(reports) -- all not staged.

## 2. Program Overview

### 2.1 SST777CL.CLP (entry wrapper)

Declares the selection parameters (From/To months, teacher, report flags,
run-at date/time, cancel code). Allocates one working member (MBRGET), adds
it to WRKDPT and WRKDLC, and overrides both files to the member. Calls the
panel SST777 with the full parameter list. On CANCEL the wrapper deletes both
members (ZAPMBR). Otherwise it resolves the batch run queue (MENU16, option
value 8228), converts the selections to character, and submits job SST778JQ
with the selections and the working member name -- scheduled with
SCDDATE/SCDTIME when a run-at date is present, immediately otherwise --
announcing it with MSGJOBQ 'SST778JQ'. A commented-out GOTO INTERACT label
remains in the wrapper. At the end all overrides are removed.

### 2.2 SST777.RPG (panel program)

Opens and chains MENUCTL (chain key 1) for the centre text; chains MENUPRF by
user id for the menu user number (INUSR#). INIT initialises the fields,
titles and the current system date, and defaults the Commencement Month To to
the current system year-month. Screen loop on SCRN1:

- Cmd01 (*INKA) returns CANCEL.
- Cmd02 (*INKB) calls the school multi-select subfile SST632; when it returns
  Y (schools selected) the School Base field is write-protected (indicator
  22) and the multi-select name shown; otherwise the field is free and a
  single number (or blank) is used.
- Cmd04 (*INKD) calls the course-unit multi-select subfile SST633 with the
  same pattern (indicator 24). WRKDPT is then unlocked.
- Validation: CHKSTR (single school must exist in TBLSTR -> ERR01; the
  24022 store-access check is commented out), CHKCRU (single unit must exist
  in SGMCCUL1 -> ERR02), teacher # (must exist in STCMST -> ERR16; name built
  by ARR004), From month (non-zero ERR09, YYYYMM via DAT507/SGM525 ERR10,
  year range DAT506), To month (ERR11/ERR12, DAT506), To >= From (ERR13),
  at least one report flag (ERR03), and the run-at date/time pair
  (ERR05-ERR08, standard pattern; future dates allowed, past rejected).
- Cmd07 sets the KG path: EXSR WRTDTA, returns ACCEPT.

WRTDTA: if the School Base field is not write-protected -- and a single
number was entered, one record (WSTORE = school number) is written to WRKDLC;
if the field is blank, every TBLSTR school is written (the 24022 SGM527
authorisation filtering of this loop is commented out). The same pattern for
WRKDPT: single unit or all SGMCCUL1 units (ASNUM = unit number, department
and class fields zeroed).

### 2.3 SST777FM.DSPF (screen)

24x80 screen (record format SCRN1). DDS text reads "Event performance
reporting selection screen" (legacy description). Fields: centre text,
Date/Time (system date with century, screen system date), title
"Retention to Extension Course By Teacher", School Base (3-digit number + 40
name), Course Unit (8-char code + 40 description), Teacher # (5-digit + 40
name), Commencement Month From / To (YYYYMM), Report(s) Include: 1. Details
report, 2. Summary report by School Base, Teacher (X flags), Run at Date
(DD/MM/YYYY), Run at Time (HH:MM:SS), error line (row 21), command line
(Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Code, Cmd06 Search
Teacher#, Cmd07 Accept Selections).

### 2.4 SST778JQ.CLP (batch job wrapper)

Receives From/To months, teacher number, report flags and the working member
name. Resolves the run queue (MENU16, 8228). Adds the member to WRKDBT,
WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN and overrides all of them (WRKSSN and
WRKEAN SHARE *YES), plus WRKDLC/WRKDPT/WRKDBA already in scope. Creates four
logical-file views over the working members: WRKDBTL3 (over WRKDBT),
WRKPSTL1 (over WRKPST), WRKSCNL1 (over WRKSCN), WRKEANL4 (over WRKEAN), each
shared. Converts the selections to numeric (CPF0818 monitored) and computes
FRDATE = FRYM*100+01 (1st of From month) and ENDATE = TOYM*100+31 (31st of To
month). Overrides SGMCLS shared and opens it as a query view on SCLASD
between FRDATE and ENDATE. Clears WRKDBT, WRKDBA, WRKSSN, calls SST781 with
the teacher number (extracts the selected teacher's class records into
WRKDBT, reading the working school list and course-unit list -- SST781 not
staged), removes the SGMCLS override, closes the view and calls SST778.
Report 1 (flag REP1 = X): opens WRKSSN sorted by school, teacher,
commencement month, course unit, school base, class (OPNID WRKSSN1) and calls
SST779 with the From/To months. Report 2 (flag REP2 = X): clears WRKDBT,
opens WRKSSN sorted by school, teacher, commencement month, course number,
course unit, school base, class (WRKSSN2) and calls SST782; then shares
WRKDBT, opens it sorted by base, teacher, From month, To month, item,
school, class, student (WRKDBT2) and calls SST780 with the From/To months.
END: removes all overrides and deletes every working member.

### 2.5 SST778.RPG (extraction/matching program)

History header: created 02/02/2006; 06/03/07 added "Adv To Course unit" as
an extension candidate; 14/03/07 removed the student exit-status filter
(exit statuses 21-24 no longer required); 08/06/2011 recompile for a new
StudentType field in WRKDBT; 06/08/2013 added the SGMCUA unit-advance source
and a TFR/TRM skip (both later commented out in this copy).

Files: SSTMTML1 (keyed), SSTMTML2 (keyed, renamed W-prefixed fields),
SGMCCU, SGMCCT, SGMCCV, SGMCLS (opened through the job's query view),
SGMCLJL1, WRKDPT, WRKDBT, WRKSSN (update), WRKDBA (update); SGMCUA is
declared but its use is commented out.

Processing:

1. INTDTL initialises the WRKSSN output fields.
2. All existing WRKSSN records are deleted.
3. For each WRKDBT record (extracted teacher class): STREND computes the
   window WSTRD = class end date + 1 and WENDD = last day of the class end
   month (day 31). Teacher fields (school, month, day, teacher) are copied to
   the output record. SSTMTML2 is SETLL/READ by class number (WCLNUM); for
   each student class record: records with identical start and end dates are
   skipped; (the exit-status filter was removed 14/03/2007) and records whose
   class end date falls inside [WSTRD, WENDD] are written to WRKSSN with the
   school, class, commencement month (start date / 100), end dates, student
   number, exit status/reason and class number; the course unit is resolved
   via CHAINSGMCCU (unit number/code/description) with a fallback chain by
   course number in SGMCCT (base, sub-base, category, course description).
   INTDTL resets the fields after each write.
4. Candidate unit set (WRKDBA): for each selected unit in WRKDPT -- (a)
   every class unit attached to it in SGMCCV is written (WCLNUM = attached
   unit, WSNUMB = parent unit); (b) the selected unit itself is written
   (06037, "advance to"); (c) the SGMCUA unit-advance-to records for the
   selected unit would be written, but this whole loop is commented out
   (06083).
5. Extension matching: for each WRKSSN retention record ((a TFR/TRM skip was
   commented out, 06083)), SSTMTML1 is SETLL/READ by the student number;
   each of the student's class records where start and end differ and the
   start date is after the retention record's class end date is examined:
   it is skipped if the same class is already recorded on the retention
   record, or its class number does not resolve in SGMCLS, or the class's
   course unit is not in WRKDBA. Otherwise, up to three matches are stored:
   start date (SSMCSD/10), class number, course unit, and the class teacher
   looked up from SGMCLJL1 (the assignment whose period covers the class
   start date; zero if none). If any match was found the record is updated
   in WRKSSN.

### 2.6 Not staged (companion programs)

- SST781 -- extracts the selected teacher's class records into WRKDBT (reads
  WRKDLC/WRKDPT; called with the teacher number). Not staged; criteria are
  Unable to determine from source code.
- SST779 -- details report (Report 1) from WRKSSN1, parameters From/To.
- SST782 -- summary report part 1 from WRKSSN2.
- SST780 -- summary report part 2 from WRKDBT2, parameters From/To.
  All three report programs are not staged; printed content is Unable to
  determine from source code.

## 3. Functional Specification

### 3.1 Selection screen

School Base (number, blank = all, or multi-select), Course Unit (code,
blank = all, or multi-select), Teacher # (blank = all teachers), Commencement
Month From / To (YYYYMM; To defaults to the current month), report checkboxes
(1. Details report, 2. Summary report by School Base, Teacher), Run at Date /
Run at Time (optional). Error messages appear on the message line with the
screen re-displayed.

### 3.2 Validation

On Accept, in order: CHKSTR (single school exists -> ERR01), CHKCRU (single
unit exists -> ERR02), teacher exists (ERR16), From month non-zero (ERR09) /
valid YYYYMM (ERR10) / year range (DAT506), To month non-zero (ERR11) /
valid YYYYMM (ERR12) / year range (DAT506), To >= From (ERR13), at least one
report flag (ERR03), run-at date/time (ERR05-ERR08). On success the panel
writes the working lists (if not already filled by multi-select) and returns
ACCEPT.

### 3.3 Batch job and reports

The job opens the SGMCLS query view (activity date in From..To), clears the
working files, extracts the teacher's class records (SST781), runs the
extraction/matching program SST778 (retention records in WRKSSN; candidate
units in WRKDBA; up to three extension matches with class teacher per
retention record), then prints: Report 1 (details, SST779, sorted by
SchoolBase/Teacher) if flagged; Report 2 (SST782 from WRKSSN2 and SST780 from
WRKDBT2) if flagged. All working members are deleted at the end. No
on-screen completion confirmation exists.

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SST777CL | CL program | Entry point; working members; job submission |
| SST777 | RPG panel | Selection, validation, working-list writes |
| SST632 / SST633 | RPG subfiles (staged in _SUBPROGRAMS) | School / course-unit multi-selection |
| SST778JQ | CL job wrapper | Working files, class query view, dispatch |
| SST781 | RPG (Not found) | Teacher class-record extraction |
| SST778 | RPG extraction program | Retention records, candidate units, extension matching |
| SST779 / SST782 / SST780 | RPG (Not found) | Details / summary reports |
| WRKDLC, WRKDPT | Working files | Per-request school / unit selections |
| WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN | Working files | Extraction and report work files (+L3/L1/L1/L4 logical views) |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the menu. The CL wrapper allocates the working member and
opens the panel. The user enters or multi-selects the School Base, Course
Unit and Teacher, sets the Commencement Month From/To, ticks at least one
report and optionally a run-at date/time, then Accepts (Cmd07). The panel
validates; on failure the error is shown and the screen re-displays. On
success the working lists are written (if not already filled by the
subfiles) and the wrapper submits SST778JQ (immediate or scheduled),
announcing it. The job allocates the working-file family, opens the SGMCLS
query view for the month window, extracts the teacher's class records
(SST781), runs SST778 (retention records, candidate units, extension
matches), then prints the requested reports (SST779 and/or SST782 + SST780).
The job deletes all working members. If the user pressed Return, the working
members are deleted and nothing is submitted.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
  A[User selects menu Retention to Extension Course By Teacher] --> B[CL wrapper allocates working member, opens panel SST777]
  B --> C[Panel shows School Base, Course Unit, Teacher number, Commencement Month From/To, report flags, run at date/time]
  C --> D{Multi select Cmd02 or Cmd04}
  D -->|Yes| E[Subfile SST632 or SST633 fills working list, field write protected]
  D -->|No| F[Single value or blank]
  E --> G{User accepts Cmd07}
  F --> G
  G -->|Cmd01 Return| H[Cancel: CLP deletes working members, done]
  G -->|No| C
  G -->|Yes| I[Validate school, course unit, teacher, months, report flags, run at date/time]
  I -->|invalid| J[Show error, re-display]
  J --> C
  I -->|valid| K[Write selected schools and course units to working lists if not multi selected]
  K --> L[Submit batch job SST778JQ immediate or scheduled]
  L --> M[Job allocates working file family, opens SGMCLS query view for From/To months]
  M --> N[CLRPFM, SST781 extracts teacher class records to WRKDBT - not staged]
  N --> O[SST778 builds retention records in WRKSSN, candidate units in WRKDBA, finds up to 3 extension matches per record with class teacher]
  O --> P{Details report flagged}
  P -->|Yes| Q[SST779 prints details report - not staged]
  P -->|No| R{Summary report flagged}
  Q --> R
  R -->|Yes| S[SST782 and SST780 print summary reports - not staged]
  R -->|No| T[End]
  Q --> T
  S --> T
  T --> U[Delete all working members, spool reports]
```

## 6. Decision Logic

| ID | Decision | Outcomes |
|---|---|---|
| D-01 | Panel command key | Return = cancel (members deleted); Cmd02/Cmd04 = subfile; Cmd07 = validate and submit |
| D-02 | Multi-select subfile returned selections | Field write-protected; subfile's working list used |
| D-03 | Single school entered and not in TBLSTR | ERR01 |
| D-04 | Single unit entered and not in SGMCCUL1 | ERR02 |
| D-05 | Teacher entered and not in STCMST | ERR16 |
| D-06 | From / To month validity and ordering | ERR09-ERR13, DAT506 text |
| D-07 | No report flag set | ERR03 |
| D-08 | Run-at date/time validation | Both zero = skip; otherwise ERR05-ERR08 |
| D-09 | CL wrapper: run-at date non-zero | Yes = scheduled submission; No = immediate |
| D-10 | WRKDBT record: student class record end date inside [class end+1, month end] | Yes = retention record written; No = skipped |
| D-11 | Student class record with identical start and end dates | Skipped |
| D-12 | Student's other class: start after retention class end, class resolves, unit in candidate set | Match (up to 3 kept); otherwise skipped |
| D-13 | Details flag / Summary flag | SST779 / SST782 + SST780 dispatched accordingly |

## 7. State Transitions

| State | Trigger | Next state |
|---|---|---|
| Panel open | Cmd01 | Panel returns CANCEL; members deleted; no job |
| Panel open, valid input | Cmd07 | Working lists written; ACCEPT; job submitted |
| Panel open, invalid input | Cmd07 | Error shown; panel re-displays |
| Job in queue | Job runs | View opened, extraction, matching, reports; members deleted |
| SST778: class loop | Next student class record outside window | Next WRKDBT record |
| SST778: matching loop | Third match stored or no more candidate classes | Record updated (if any match); next retention record |
| Job: reports done | Both flags processed | Working members deleted; job ends |

## 8. Business Rules

### BR-001: Blank selections mean "all"
The School Base, Course Unit and Teacher # fields are optional. A blank
school base means all schools (the panel writes every school master record
into the working school list at accept time); a blank course unit means all
course units (every course unit master record is written into the working
course-unit list); a blank teacher means all teachers (the batch job passes
teacher 0 to the extractor).
Source: SST777.RPG (WRTDTA loops over TBLSTR and SGMCCUL1 when the single
values are blank/zero); SST778JQ.CLP (passes &TCHN, 0 default).

### BR-002: Multi-select via subfiles write-protects the single-value field
Cmd02 opens the school multi-selection subfile (SST632); if any school was
selected the panel write-protects the School Base field. Cmd04 opens the
course-unit multi-selection subfile (SST633) and write-protects the Course
Unit field. On accept, when the field is write-protected the panel does NOT
re-write the working lists (the subfile programs already populated them);
when the field is free, the panel writes either the single selected value or
the full master (BR-001).
Source: SST777.RPG (KB/KD command handling, indicator 22/24, WRTDTA
*IN22/*IN24 branches); SST632/SST633 staged in _SUBPROGRAMS.

### BR-003: Single School Base must exist
When a single school base number is entered (field not write-protected), it
must exist in the school master (TBLSTR); otherwise "School Base selected does
not exist." (ERR01). On success the school name is displayed. Since
24/02/2012 (24022), an entered school number no longer triggers the
per-user store-access check (that SGM527 check is commented out in the
staged copy), so the ERR15 message text exists but its enforcing code is
disabled in this copy.
Source: SST777.RPG (CHKSTR, 24022 annotations); error table line 1.

### BR-004: Single Course Unit must exist
When a single course unit code is entered, it must exist in the course unit
master (SGMCCUL1); otherwise "Course unit selected does not exist." (ERR02).
On success the unit description is displayed.
Source: SST777.RPG (CHKCRU); error table line 2.

### BR-005: Teacher # must exist in the teacher master
When a teacher number is entered, it must exist in the teacher master
(STCMST); otherwise "Teacher # is not valid." (ERR16). On success the
teacher's full name is built from first/last/other names via the name
utility (ARR004) and displayed.
Source: SST777.RPG (CHAINSTCMST, CALL ARR004); error table line 16.

### BR-006: Commencement Month From/To are mandatory, ordered, valid YYYYMM
Both months are required ("Commencement month start from must not be blank !"
ERR09, "Commencement month to must not be blank !" ERR11), each must be a
valid year-month (SGM525 format -> ERR10/ERR12; DAT506 year range -> its own
text), and To must be greater than or equal to From ("Commencement month to
must be >=Commencement month from." ERR13). To is pre-filled with the current
system year-month at initialisation.
Source: SST777.RPG (WFRYM/WTOYM validation, INIT WTOYM = SYSDAT/100); error
table lines 9-13.

### BR-007: At least one report must be selected, using X only
At least one of the two report flags must be set; otherwise "At least one
report must be selected." (ERR03). The flags must be entered as the letter X
("Please use 'X' only" ERR04 is defined in the error table).
Source: SST777.RPG (WREP1/WREP2 check); error table lines 3-4.

### BR-008: Run at Date must be valid and not in the past
The run-at date is optional. When entered it must be a valid calendar date
(DAT505 + IDATE; failure gives "Invalid Run at Date entered." ERR05), within
the allowed year range (DAT506), and not earlier than the current date
("Run at Date cannot be before Current Date." ERR06). A blank date with a
non-zero time also fails with ERR05. Scheduling a later (future) date is
allowed.
Source: SST777.RPG (run-at date validation, ERR,5/ERR,6); error table lines
5-6.

### BR-009: Run at Time rules
When a run-at date is entered, the time must be non-zero ("Run at Time can
only be 0 if the Run at Date is blank." ERR07) and a valid HH:MM:SS value
not earlier than the current time on the same day ("Invalid Run at Time
entered." ERR08, including minutes/seconds above 59). When the date is blank,
the time must be zero (non-zero gives ERR05).
Source: SST777.RPG (run-at time validation, ERR,7/ERR,8); error table lines
7-8.

### BR-010: One batch job per accepted request
On Accept the CL wrapper submits a single job named SST778JQ carrying the
From/To months, teacher number, report flags and working member name. The
run queue comes from the menu control utility (MENU16, option value 8228); if
a run-at date is non-zero the job is scheduled with SCDDATE/SCDTIME,
otherwise it runs immediately. The submission is announced with a job queue
message (MSGJOBQ).
Source: SST777CL.CLP (MENU16 8228, SBMJOB SST778JQ, SCREEN1 branch, MSGJOBQ).

### BR-011: Working members are allocated by the CL wrapper and the job
The CL wrapper allocates one working member (MBRGET) and adds it to the
school-list file (WRKDLC) and course-unit-list file (WRKDPT), overriding
both. On Cancel the wrapper deletes both members. The batch job adds the same
member name to the working files for class records (WRKDBT), student-class
extract (WRKDBA), the student-class detail work file (WRKSSN), two report
work files (WRKPST, WRKSCN) and one more (WRKEAN), and creates four
logical-file views over the working members (WRKDBTL3, WRKPSTL1, WRKSCNL1,
WRKEANL4) before processing; at the end the job deletes all of them.
Source: SST777CL.CLP (MBRGET/ADDMBR/OVRDBF, END1); SST778JQ.CLP (ADDMBR x6,
ADDLFMBR x4, OVRDBF list, END ZAPMBR list).

### BR-012: Class master window is the From..To months
The batch job opens the class master (SGMCLS) as a query view keeping only
classes whose class activity date (SCLASD) falls between the 1st of the From
month and the 31st of the To month.
Source: SST778JQ.CLP (FRDATE = FRYM*100+01, ENDATE = TOYM*100+31, OPNQRYF
QRYSLT on SCLASD).

### BR-013: Teacher class records are extracted first by a companion program
The job clears the class-record work file, student-class work file and
student-detail work file, then calls SST781 with the teacher number to
extract the relevant class master records into the work file (reading the
working school list and course-unit list). SST781 is not staged; the exact
extraction criteria are Unable to determine from source code.
Source: SST778JQ.CLP (CLRPFM x3, CALL SST781 PARM(&TCHN)).

### BR-014: Retention records are student class records ending inside the selected teacher's class window
For each extracted class record (one per selected teacher class), SST778
computes a window: the day after that class's end date (WSMCED+1) up to the
last day of the class's end month (day 31). It then reads the student class
master (SSTMTML2) for that class and writes a retention record into the
detail work file (WRKSSN) for each student class record whose class end date
falls inside that window. Student class records where the class start and end
dates are identical are skipped. (A former exit-status filter requiring
specific exit codes was removed on 14/03/2007.)
Source: SST778.RPG (STREND, SSMCED IFGE WSTRD ANDLE WENDD, 14037 comment).

### BR-015: Each retention record carries the course, unit and class context
The retention record holds the school, class, commencement month (from the
student class start date), the class end dates, the student number, the exit
status, exit reason and class number; the course unit comes from a lookup of
the student class's course-unit field in the course unit class master
(SGMCCU). When that lookup fails, the course is looked up by course number in
the course master (SGMCCT) to obtain the base, sub-base, category and course
description.
Source: SST778.RPG (WRITERWRKSSN build, CHAINSGMCCU / CHAINSGMCCT fallback).

### BR-016: Candidate extension units are built from the selected course units
SST778 builds the candidate extension course-unit set (WRKDBA) from three
sources: for every selected course unit, the class units attached to it in
the course-unit class-list master (SGMCCV); the selected unit itself as an
"advance to" unit (added 06/03/2007); and a third source -- the course-unit
advance-to detail (SGMCUA) -- which is entirely commented out in the staged
copy (06/08/2013 change), so its contribution is not active in this copy.
Source: SST778.RPG (the three WRKDPT loops; 06037 and 06083 annotations).

### BR-017: Extension match = same student, class starting after the retention class end, in a candidate unit
For each retention record, SST778 reads the same student's class records from
the student class master L1 (SSTMTML1) and considers those where the class
start and end dates differ and the class start date is after the retention
record's class end date. A candidate class is matched only if its class
number can be resolved (SGMCLS) and the class's course unit is present in the
candidate set (WRKDBA). Classes already present on the retention record, or
whose unit already matched, are skipped. Up to three matches are recorded per
retention record, each with the extension class start date (divided by 10),
the extension class number and the extension course unit.
Source: SST778.RPG (final WRKSSN loop, SSMCSD ANDGT SSNCED, CHAINSGMCLS,
CSECVN CHAINWRKDBA, WCOUNT 1-3 storage, UPDATRWRKSSN).

### BR-018: Each matched extension class carries its class teacher
For every matched extension class, SST778 looks up the class-teacher join
file (SGMCLJL1) and takes the teacher whose assignment period covers the
extension class start date; that teacher number is stored alongside the match
(zero if no covering assignment is found).
Source: SST778.RPG (SETLLSGMCLJL1 loop on SSMCCL, SCJSDT/SCJEDT window,
QCJTCH).

### BR-019: Report 1 -- details report (when flagged)
If the details-report flag is set, the job re-opens the student detail work
file sorted by school, teacher, commencement month, course unit, school base
and class number, and calls SST779 with the From/To months to print the
details report (sorted by SchoolBase/Teacher#). SST779 is not staged; the
printed content is Unable to determine from source code.
Source: SST778JQ.CLP (REP1 branch, OPNQRYF WRKSSN1, CALL SST779).

### BR-020: Report 2 -- summary reports (when flagged)
If the summary flag is set, the job re-opens the detail work file sorted by
school, teacher, commencement month, course number, course unit, school base
and class, and calls SST782; then re-opens the class-record work file (shared)
sorted by base, teacher, From month, To month, item, school, class and
student, and calls SST780 with the From/To months. Both SST782 and SST780 are
not staged; the printed content is Unable to determine from source code.
Source: SST778JQ.CLP (REP2 branch, OPNQRYF WRKSSN2 / WRKDBT2, CALL SST782 /
SST780).

## 9. User Stories

### Epic 1: Build the selection

#### US-001 | Select school base, course unit, teacher and commencement month range

As a school administration user,
I want to restrict the report to particular schools, course units, teachers
and a range of commencement months,
So that I see retention-to-extension results only for the population I am
interested in.

Acceptance Criteria:
- Blank School Base means all schools; a single number must exist in the
  school master ("School Base selected does not exist." ERR01).
- Blank Course Unit means all course units; a single code must exist in the
  course unit master ("Course unit selected does not exist." ERR02).
- A Teacher #, when entered, must exist in the teacher master ("Teacher # is
  not valid." ERR16) and the teacher's full name is displayed.
- Commencement Month From and To are mandatory (ERR09, ERR11), must be valid
  YYYYMM (ERR10, ERR12) and To must be greater than or equal to From
  (ERR13). To defaults to the current system year-month.
- At least one report must be selected (ERR03).

#### US-002 | Use multi-selection subfiles for schools or course units

As a school administration user,
I want to pick many schools or many course units from a subfile,
So that I do not have to run the report once per value.

Acceptance Criteria:
- Cmd02 opens the school multi-selection subfile; Cmd04 opens the course unit
  multi-selection subfile (BR-002).
- After a multi-selection, the corresponding field is write-protected and the
  subfile's working list is used as-is on accept.
- Multi-select and single value are mutually exclusive for each field.

#### US-003 | Schedule the report for a later run date and time

As a school administration user,
I want to enter a run-at date and time,
So that the report job runs when I schedule it rather than immediately.

Acceptance Criteria:
- Run at Date and Run at Time are both optional. When a date is entered it
  must be a valid calendar date and not earlier than the current date (ERR05,
  ERR06) and the time must be a valid HH:MM:SS, non-zero, and not earlier
  than the current time on the same day (ERR07, ERR08).
- When a valid run-at date/time is present the CL wrapper schedules the job
  with SCDDATE/SCDTIME; otherwise the job runs immediately (BR-010).

### Epic 2: Batch submission and output

#### US-004 | Receive the details report of retention-to-extension matches

As a school administration user,
I want a details report listing, per student, the retention class record and
the extension class(es) the student subsequently joined,
So that I can see at individual level how students moved on.

Acceptance Criteria:
- The class master is limited to classes with an activity date between the
  1st of the From month and the 31st of the To month (BR-012).
- Teacher class records are extracted by SST781 (not staged); the exact
  extraction criteria are Unable to determine from source code (BR-013).
- A retention record is written per student class record whose class end date
  falls inside the selected teacher class's month window; same-day
  start/end class records are skipped (BR-014, BR-015).
- For each retention record, up to three extension matches are found: the
  same student, a class starting after the retention class end date, in a
  candidate course unit (selected units, their attached class units, and the
  units themselves); each match records the extension class start date, class
  number, course unit and class teacher (BR-016, BR-017, BR-018).
- The details report (sorted by SchoolBase/Teacher#) is printed by SST779
  (not staged); its exact printed content is Unable to determine from source
  code (BR-019).

#### US-005 | Receive the summary report by school base and teacher

As a school administration user,
I want a summary of retention-to-extension results grouped by school base and
teacher,
So that I can compare teachers' course-unit continuation performance.

Acceptance Criteria:
- The summary is produced only when the second report flag is set.
- It is printed by SST782 (from the student detail work file, sorted by
  school, teacher, commencement month, course number, course unit, school
  base, class) and SST780 (from the class-record work file, sorted by base,
  teacher, months, item, school, class, student). Both programs are not
  staged; the printed content is Unable to determine from source code
  (BR-020).
- Both reports, when requested, are produced in the same batch job.

## 9A. Embedded ERD (Business View)

> **Note:** The Mermaid source below uses business-friendly entity names in
> UPPER_SNAKE (never the physical file names). Physical file names appear only
> in the metadata block, the Entity Overview table, and the Entity Definitions
> headings.

### 9A.0 Entity Overview

| Business Entity | Physical File | Library | Key | Role in this module |
|---|---|---|---|---|
| School Master | TBLSTR | SCSRC | School number (inferred) | Single-school validation; full list when blank |
| Course Unit Master | SGMCCUL1 | SCSRC | Unit code (inferred) | Single-unit validation; full list when blank |
| Teacher Master | STCMST | SCSRC | Teacher number (inferred) | Teacher validation and name |
| Working School List | WRKDLC | SCSRC (working) | School number | Per-request selected schools |
| Working Course Unit List | WRKDPT | SCSRC (working) | Unit code | Per-request selected course units |
| Class Record Work File | WRKDBT | SCSRC (working) | (see SST781) | Selected teacher's class records; report 2 source |
| Candidate Unit Work File | WRKDBA | SCSRC (working) | Unit code + class number (inferred) | Candidate extension course units |
| Student Detail Work File | WRKSSN | SCSRC (working) | Student number (inferred) | Retention records with up to 3 extension matches |
| Student Class Master L1 | SSTMTML1 | SCSRC | Student number (inferred) | Extension-matching source |
| Student Class Master L2 | SSTMTML2 | SCSRC | Class number (inferred) | Retention-build source |
| Course Unit Class Master | SGMCCU | SCSRC | Unit code (inferred) | Unit lookup for retention records |
| Course Master | SGMCCT | SCSRC | Course number (inferred) | Course/base fallback lookup |
| Course Unit Class List | SGMCCV | SCSRC | Unit code (inferred) | Class units attached to a selected unit |
| Class Master | SGMCLS | SCSRC | Class number (inferred) | Class window (query view on activity date) |
| Class Teacher Join | SGMCLJL1 | SCSRC | Class number (inferred) | Teacher of extension classes |
| Course Unit Advance To | SGMCUA | SCSRC | Unit code (inferred) | Advance-to source (commented out, 06083) |
| System Control | MENUCTL | CTLSRC | Chain key 1 | Centre text; run-queue resolution (queue ref 8228) |
| Menu Preference | MENUPRF | SCSRC | User id (inferred) | User's menu user number |
| School User Access | *SCHUAL | SCSRC | User + school (inferred) | Store-access check (commented out, 24022) |

### Figure 4 -- Core Structure: Selection, Working Files, Masters, and Retention/Extension Matching

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_MASTER {
        numeric SchoolNumber PK
        string SchoolName
    }
    COURSE_UNIT_MASTER {
        string UnitCode PK
        string UnitDescription
    }
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string TeacherName
    }
    WORKING_SCHOOL_LIST {
        numeric SchoolNumber
    }
    WORKING_COURSE_UNIT_LIST {
        string UnitCode
    }
    CLASS_RECORD_WORK {
        numeric School
        numeric Teacher
        string Unit
        numeric Class
        numeric StartDate
        numeric EndDate
    }
    CANDIDATE_UNIT_WORK {
        string UnitCode
        numeric ClassNumber
    }
    STUDENT_DETAIL_WORK {
        numeric StudentNumber
        numeric School
        numeric Class
        numeric CommencementMonth
        numeric RetentionEndDate
        string UnitCode
        numeric Extension1StartDate
        numeric Extension1Class
        string Extension1Unit
        numeric Extension1Teacher
        string ExtensionMatches2and3
    }
    STUDENT_CLASS_L2 {
        numeric StudentNumber
        numeric Class
        numeric StartDate
        numeric EndDate
        string ExitStatus
    }
    STUDENT_CLASS_L1 {
        numeric StudentNumber PK
        numeric Class
        numeric StartDate
        numeric EndDate
    }
    CLASS_MASTER {
        numeric ClassNumber PK
        string UnitCode
        numeric ActivityDate
    }
    CLASS_TEACHER_JOIN {
        numeric ClassNumber
        numeric Teacher
        numeric AssignmentStart
        numeric AssignmentEnd
    }
    WORKING_SCHOOL_LIST }o--|| SCHOOL_MASTER : "selected school"
    WORKING_COURSE_UNIT_LIST }o--|| COURSE_UNIT_MASTER : "selected unit"
    CLASS_RECORD_WORK }o--|| SCHOOL_MASTER : "class school"
    CLASS_RECORD_WORK }o--|| TEACHER_MASTER : "class teacher"
    STUDENT_CLASS_L2 }o--|| CLASS_MASTER : "student class"
    STUDENT_DETAIL_WORK }o--|| STUDENT_CLASS_L2 : "retention record"
    STUDENT_DETAIL_WORK }o--o{ CANDIDATE_UNIT_WORK : "candidate units"
    STUDENT_DETAIL_WORK }o--o{ STUDENT_CLASS_L1 : "extension matches"
    STUDENT_CLASS_L1 }o--|| CLASS_MASTER : "extension class"
    CANDIDATE_UNIT_WORK }o--|| COURSE_UNIT_MASTER : "candidate unit"
    CLASS_TEACHER_JOIN }o--|| CLASS_MASTER : "class assignment"
    CLASS_TEACHER_JOIN }o--|| TEACHER_MASTER : "assigned teacher"
```

> **Rendering note:** relationships are application-level reads inside SST778
> (extraction program); join keys are inferred from RPG chain/read usage
> because the file definitions are not staged.

### 9A.1 School Master (TBLSTR) and Teacher Master (STCMST)

**Purpose:** TBLSTR validates a single entered school base (and is read
sequentially to fill the working list when the field is blank). STCMST
validates an entered teacher number; the teacher name is built by ARR004 from
the name fields.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| School Number | (key field, inferred) | Numeric 3 (inferred) | PK (inferred) | CHAINTBLSTR in CHKSTR; SETLLTBLSTR in WRTDTA |
| School Name | STRNAM (inferred) | Character (inferred) | -- | Displayed on the panel |
| Teacher Number | (key field, inferred) | Numeric 5 (inferred) | PK (inferred) | CHAINSTCMST |
| Teacher Names | STFNAM / STLNAM / STONAM (inferred) | Character (inferred) | -- | ARR004 builds the display name |

### 9A.2 Course Unit Master (SGMCCUL1)

**Purpose:** Validates a single entered course unit code and is read
sequentially to fill the working course-unit list when the field is blank.

> **Gap:** file source not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Unit Code | SGUSNM (inferred) | Character 8 (inferred) | PK (inferred) | CHAINSGMCCUL1 in CHKCRU |
| Unit Number | SGUNUM (inferred) | Numeric (inferred) | -- | Carried into WRKDPT (ASNUM) |
| Unit Description | SGUDSC (inferred) | Character 40 (inferred) | -- | Displayed on the panel |

### 9A.3 Working Lists (WRKDLC and WRKDPT)

**Purpose:** Per-request working-file members. WRKDLC carries the selected
schools (one record per school, WSTORE = school number); WRKDPT carries the
selected course units (ASNUM = unit number, with department/class fields
zeroed for the "all" case). Written by SST777 or by the multi-select
subfiles; read by SST781 (not staged) and SST778.

> **Gap:** file sources not staged; SST781 (reader) not staged.

### 9A.4 Class Record Work File (WRKDBT)

**Purpose:** The selected teacher's class records, extracted by SST781
(not staged). Each record carries the school (WTRNUM), unit (WITEMN), class
(WCLNUM), student (WSNUMB), course/unit details (WSTELH, WGBNUM, WCJTCH), and
the class month window (WFYYMM, WTYYMM, WSMCSD, WSMCED). SST778 reads it to
drive the retention build; the job also opens it sorted (WRKDBT2) for SST780.

> **Gap:** file source not staged; extraction program SST781 not staged.

### 9A.5 Candidate Unit Work File (WRKDBA)

**Purpose:** The candidate extension course-unit set built by SST778. Entries
are (class number, unit number) pairs from: the class units attached to each
selected unit (SGMCCV) and the selected units themselves (SGMCCU, 06037). The
third source (SGMCUA unit advance-to) is commented out (06083). Matched via
the key (QGUNCX, QGUNUM).

> **Gap:** file source not staged.

### 9A.6 Student Detail Work File (WRKSSN)

**Purpose:** The retention records with extension matches. One record per
student class record satisfying BR-014, carrying: school (SSNSTR), class
(SSNCLN), commencement month (SSNCMM), end date (SSNASD), base (SSNBNM),
sub-base (SSNSBS), category (SSNCAT), unit number (SSNUNM), unit description
(SSNUSM), course number/description (SSNCNM, SSNCSM), base group (SSNSCT),
student number (SSNSNM), retention start/end (SSNCSD/SSNCED), exit status
(SSNETX), exit reason (SSNRSN), teacher fields (SSNSSD/SSNSTH/SSNDAY/SSNTCH),
and up to three extension matches:
(1) start date SSN001, class SSN002, unit SSN003, teacher SSN004;
(2) SSN005-SSN008; (3) SSN009-SSN012.

> **Gap:** file source not staged (field names above are as used by SST778).

### 9A.7 Student Class Masters (SSTMTML1 and SSTMTML2)

**Purpose:** The two keyed views of student class records. SSTMTML2 (keyed by
class number, fields W-prefixed in SST778) is the retention-build source:
each student's class record in a selected class is examined for the end-date
window. SSTMTML1 (keyed by student number, SSM-prefixed) is the
extension-matching source: the same student's other class records are
examined for classes starting after the retention class end.

> **Gap:** file sources not staged.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Student Number | SSNUMB (inferred) | Numeric (inferred) | SSTMTML1 key | Matched across the two files |
| Class Number | SSMCCL (inferred) | Numeric (inferred) | SSTMTML2 key | SETLLWCLNUM |
| Class Start / End | SSMCSD / SSMCED (inferred) | Numeric 6 YYMMDD (inferred) | -- | Window and ordering tests |
| Unit Number | SSMCCL-related unit field (inferred) | Character (inferred) | -- | CHAINSGMCCU lookup |
| Course Number | (inferred) | Character (inferred) | -- | Fallback lookup |
| Exit Status / Reason | SMTETX / SMTXTX / SMTRSN (inferred) | Numeric (inferred) | -- | Carried on the retention record; former exit filter removed 14/03/2007 |

### 9A.8 Class Master (SGMCLS) and Course Lookup Files

**Purpose:** SGMCLS is opened by the job as a query view restricted to the
From..To activity-date window; SST778 chains it by class number to confirm an
extension class exists and to get its unit. SGMCCU resolves a unit code to
its course/unit details on the retention record. SGMCCT is the fallback
course lookup (by course number) for base, sub-base, category and course
description. SGMCCV lists the class units attached to a selected course unit.
SGMCLJL1 maps a class to its teacher over an assignment period.

> **Gap:** file sources not staged. Fields provable from usage only.

| Business Field Name | Physical Field | Type | Key | Notes |
|---|---|---|---|---|
| Class Number | (inferred) | Numeric (inferred) | PK (inferred) | CHAINSGMCLS |
| Activity Date | SCLASD (inferred) | Numeric 6 YYMMDD (inferred) | Query filter | Between FRDATE and ENDATE |
| Unit Code | SGUNUM (inferred) | Character (inferred) | -- | Carried on the retention record |
| Base / Sub-base / Category | SGBNUM / SGBSBS / SGBCAT (inferred) | Numeric (inferred) | -- | From SGMCCT fallback |
| Class Teacher | SCJTCH (inferred) | Numeric 5 (inferred) | -- | From SGMCLJL1 |
| Assignment Period | SCJSDT / SCJEDT (inferred) | Numeric 6 (inferred) | -- | Must cover the extension class start date |

### 9A.9 Relationship Descriptions

All relationships are application-enforced only (no database referential
integrity).

| ID | From | To | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | Working School List | School Master | WRKDLC -> TBLSTR | Many-to-one, read-only | Confirmed | Panel writes selected (or all) schools; SST781 (not staged) reads them. |
| R-002 | Working Course Unit List | Course Unit Master | WRKDPT -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Panel writes selected (or all) units; SST778 reads them for the candidate set. |
| R-003 | Class Record Work | School Master / Teacher Master | WRKDBT -> TBLSTR / STCMST | Many-to-one, read-only | Confirmed | Each extracted class record carries its school and teacher. |
| R-004 | Student Class L2 | Class Master | SSTMTML2 -> SGMCLS | Many-to-one, read-only | Confirmed | Retention build reads student class records per selected class; SGMCLS confirms the class and its unit. |
| R-005 | Student Detail Work | Student Class L2 | WRKSSN -> SSTMTML2 | One-to-one (source record) | Confirmed | One retention record per qualifying student class record. |
| R-006 | Student Detail Work | Candidate Unit Work | WRKSSN -> WRKDBA | Match filter | Confirmed | An extension class is matched only when its unit is in the candidate set (CSECVN CHAINWRKDBA). |
| R-007 | Student Detail Work | Student Class L1 | WRKSSN -> SSTMTML1 | One-to-many (up to 3 kept) | Confirmed | Extension matches: same student, class start after retention class end. |
| R-008 | Student Class L1 | Class Master | SSTMTML1 -> SGMCLS | Many-to-one, read-only | Confirmed | Extension class existence and unit resolution. |
| R-009 | Class Teacher Join | Class Master / Teacher Master | SGMCLJL1 -> SGMCLS / STCMST | Many-to-one, read-only | Confirmed | Teacher of the extension class where the assignment period covers the class start date. |
| R-010 | Candidate Unit Work | Course Unit Master | WRKDBA -> SGMCCUL1 | Many-to-one, read-only | Confirmed | Candidate set built from selected units (SGMCCV class units + SGMCU chain). |

### 9A.10 Key Design Notes

| Note | Detail |
|---|---|
| Working-file family | One member name is added to 8 working files plus 4 logical views (WRKDBTL3, WRKPSTL1, WRKSCNL1, WRKEANL4) by the batch job; the CL wrapper adds it to WRKDLC/WRKDPT first. |
| Blank = all | Blank school, unit and teacher all expand to the full master population at panel accept time. |
| Query view window | The class master window (1st of From month to 31st of To month) is enforced with OPNQRYF on SCLASD. |
| Fixed 3-match limit | At most three extension matches are stored per retention record (fixed field pairs SSN001-SSN012). |
| Report dispatch | The job dispatches up to three report programs (SST779, SST782, SST780) based on the two flags; all are not staged. |
| Staging artifacts | 06037 (advance-to unit added), 06083 (SGMCUA source and TFR/TRM skip commented out), 14037 (exit-status filter removed), 24022 (store-access check commented out) annotations mark the evolution of the staged copy. |

## 10. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Single School Base, when entered, must exist in the school master | ERR01, screen re-displayed |
| V-02 | Single Course Unit, when entered, must exist in the course unit master | ERR02, screen re-displayed |
| V-03 | Teacher #, when entered, must exist in the teacher master | ERR16, screen re-displayed |
| V-04 | Commencement Month From must not be blank | ERR09, screen re-displayed |
| V-05 | Commencement Month From must be a valid YYYYMM year-month (format and year range) | ERR10 (or DAT506 text), screen re-displayed |
| V-06 | Commencement Month To must not be blank | ERR11, screen re-displayed |
| V-07 | Commencement Month To must be a valid YYYYMM year-month (format and year range) | ERR12 (or DAT506 text), screen re-displayed |
| V-08 | Commencement Month To must be greater than or equal to From | ERR13, screen re-displayed |
| V-09 | At least one report flag must be set | ERR03, screen re-displayed |
| V-10 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR05, screen re-displayed |
| V-11 | Run at Date must not be earlier than the current date | ERR06, screen re-displayed |
| V-12 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR07, screen re-displayed |
| V-13 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR08, screen re-displayed |

## 11. Business Objects

| Business object | Carried by | Life cycle |
|---|---|---|
| Report request (selection, months, flags, run-at) | Panel screen fields + CLP parameters | Created on screen entry; consumed on Accept |
| Working school / unit lists | WRKDLC / WRKDPT members | Allocated by the CL wrapper; written by the panel or subfiles; deleted by the wrapper (cancel) or the job (accept) |
| Class query view | SGMCLS (OPNQRYF) | Opened and closed by the batch job |
| Class record extract | WRKDBT member | Written by SST781; read by SST778 and SST780; deleted by the job |
| Candidate unit set | WRKDBA member | Written by SST778; read by SST778; deleted by the job |
| Retention matches | WRKSSN member | Written/updated by SST778; read by SST779/SST782; deleted by the job |
| Report work files | WRKPST / WRKSCN / WRKEAN (+L views) | Prepared by the job; consumers not staged; deleted by the job |

## 12. Database Analysis

### 12.1 SST777FM (display file)
Workstation file for the panel; record format SCRN1.

### 12.2 TBLSTR (school master)
Keyed read (single school) and sequential read (all schools when blank).
File definition not staged.

### 12.3 SGMCCUL1 (course unit master)
Keyed read (single unit) and sequential read (all units when blank). File
definition not staged.

### 12.4 STCMST (teacher master)
Keyed read (teacher validation). File definition not staged.

### 12.5 *SCHUAL (school user access)
Keyed read -- commented out in the staged copy (24022). File definition not
staged.

### 12.6 WRKDLC / 12.7 WRKDPT (working selection files)
Per-request members written by the panel (or multi-select subfiles). File
definitions not staged.

### 12.8 WRKDBT (class record work file)
Written by SST781 (not staged); read by SST778; opened sorted (WRKDBT2, and
view WRKDBTL3) for SST780. File definition not staged.

### 12.9 WRKDBA (candidate unit work file)
Written and read by SST778. File definition not staged.

### 12.10 WRKSSN (student detail work file)
Written/updated by SST778; opened sorted (WRKSSN1/2, and view WRKSCNL1) for
SST779/SST782. File definition not staged.

### 12.11 WRKPST / WRKSCN / WRKEAN (report work files + views)
Prepared by the batch job (members + logical views WRKPSTL1, WRKSCNL1,
WRKEANL4); consumers not staged. File definitions not staged.

### 12.12 SSTMTML1 / 12.13 SSTMTML2 (student class masters)
Keyed reads: L1 by student number (extension matching), L2 by class number
(retention build). File definitions not staged.

### 12.14 SGMCCU / 12.15 SGMCCT / 12.16 SGMCCV (course lookups)
Keyed reads: unit code (SGMCCU), course number (SGMCCT), unit (SGMCCV). File
definitions not staged.

### 12.17 SGMCLS (class master)
Read through the job's query view (activity-date window). File definition not
staged.

### 12.18 SGMCLJL1 (class teacher join)
Keyed read by class number (teacher of extension classes). File definition
not staged.

### 12.19 SGMCUA (course unit advance-to)
Declared but commented out (06083). File definition not staged.

### 12.20 MENUCTL (system control) / 12.21 MENUPRF (menu preference)
Chained at panel startup (centre text, run-queue reference 8228, menu user
number). MENUCTL Available (CTLSRC); MENUPRF definition not staged.

### 12.22 ERD Diagram

See the Figure 4 mermaid block in Section 9A (rendered image
`diagrams/fig4_erd.jpg`, to be rendered separately).

## 13. Data Flow

```mermaid
flowchart TD
  A[Panel input: School Base, Course Unit, Teacher, From/To months, report flags, run at date/time] --> B[Validation ERR01 to ERR16]
  B -->|valid| C[Working lists WRKDLC / WRKDPT written]
  C --> D[CL wrapper submits SST778JQ]
  D --> E[Job: working file family, SGMCLS query view for From/To window]
  E --> F[SST781 extracts teacher class records to WRKDBT - not staged]
  F --> G[SST778]
  C --> G
  G --> H[WRKSSN retention records per teacher class window]
  G --> I[WRKDBA candidate extension units]
  G --> J[Extension matches up to 3 per record, with class teacher from SGMCLJL1]
  J --> H
  H --> K[WRKSSN1 sorted view]
  K --> L[SST779 details report - not staged]
  H --> M[WRKSSN2 sorted view]
  M --> N[SST782 summary part 1 - not staged]
  F --> O[WRKDBT2 sorted view]
  O --> P[SST780 summary part 2 - not staged]
```

## 14. User Interface Analysis

### Screen: Selection (record format SCRN1)

| Field (business) | Position | Attributes | Notes |
|---|---|---|---|
| System centre text | Row 1 | 40 chars, read-only | From system control |
| Date / Time | Rows 1-2, right | Read-only | Screen system date (with century), system time |
| Title | Row 2 | Read-only | "Retention to Extension Course By Teacher" |
| School Base | Row 4 | 3 digits (Z) + 40 name | Input (single) or write-protected (multi); blank = all |
| Course Unit | Row 6 | 8 chars + 40 description | Input (single) or write-protected (multi); blank = all |
| Teacher # | Row 8 | 5 digits + 40 name | Optional; blank = all teachers |
| Commencement Month From | Row 10 | 6 digits YYYYMM | Mandatory |
| Commencement Month To | Row 10 | 6 digits YYYYMM | Mandatory; defaults to current month |
| Report(s) Include | Rows 13-14 | X flags | 1. Details report; 2. Summary report by School Base, Teacher |
| Run at Date | Row 18 | DD/MM/YYYY | Optional; default zero |
| Run at Time | Row 19 | HH:MM:SS | Optional; zero when date blank |
| Error message | Row 21 | 60 chars, read-only | ERR01-ERR16 text |
| Command line | Rows 23-24 | Read-only | Cmd01 Return, Cmd02 Multi School, Cmd04 Multi Course Code, Cmd06 Search Teacher# (no handler), Cmd07 Accept Selections |

## 15. Reports

| Report | Producer | Source (sorted) | Content |
|---|---|---|---|
| Details report (Report 1) | SST779 (Not found) | WRKSSN1 (school, teacher, commencement month, course unit, school base, class) | Sorted by SchoolBase/Teacher#; printed content Unable to determine from source code |
| Summary report (Report 2, part 1) | SST782 (Not found) | WRKSSN2 (school, teacher, commencement month, course number, course unit, school base, class) | Sorted by Sch/CrseUnit/CommMth/Tch/Class per the job comment; printed content Unable to determine from source code |
| Summary report (Report 2, part 2) | SST780 (Not found) | WRKDBT2 (base, teacher, From month, To month, item, school, class, student) | Printed content Unable to determine from source code |

No printer file definitions are staged for this module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Purpose | Availability |
|---|---|---|
| SST777 | Panel program (selection, validation) | Available (staged) |
| SST777CL | CL entry wrapper | Available (staged) |
| SST778 | Extraction/matching program | Available (staged) |
| SST778JQ | Batch job wrapper | Available (staged) |
| SST781 | Teacher class-record extraction | Not found |
| SST779 | Report 1: details report | Not found |
| SST782 | Report 2: summary part 1 | Not found |
| SST780 | Report 2: summary part 2 | Not found |
| SST632 | School multi-selection subfile | Available (staged in _SUBPROGRAMS) |
| SST633 | Course unit multi-selection subfile | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full-name build | Available (FASRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATCHG | Date format change | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |
| DAT507 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM525 | Year-month format validator | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| MBRGET | Working-file member allocation | Not found |
| ADDMBR | Working-file member creation | Not found |
| ZAPMBR | Working-file member deletion | Not found |
| ADDLFMBR | Working-file logical view creation | Not found |
| MENU16 | Run-queue resolution (option 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM527 | Store-access check | Available (staged in _SUBPROGRAMS); calls commented out in this module (24022) |

### 16.2 Display Files

| Display file | Used by | Formats |
|---|---|---|
| SST777FM | SST777 | SCRN1 |

### 16.3 Printer Files

None staged for this module (report programs not staged).

## 17. Error Handling

Error messages (exact, from the SST777.RPG error table) are shown on the
screen message line with the screen re-displayed; none of them aborts the
program:

| No. | Message |
|---|---|
| 01 | School Base selected does not exist. |
| 02 | Course unit selected does not exist. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Commencement month start from must not be blank ! |
| 10 | Commencement month from must be in YYYYMM format. |
| 11 | Commencement month to must not be blank ! |
| 12 | Commencement month to must be in YYYYMM format. |
| 13 | Commencement month to must be >=Commencement month from. |
| 14 | Months difference must not be greater than 12 months. |
| 15 | You are not authorised to access this school. |
| 16 | Teacher # is not valid. |

Notes: ERR14 (12-month difference) is defined in the table but no active code
path in the staged panel sets it. ERR15's enforcing code is commented out
(24022). The batch chain has no user-visible error handling; abnormal
termination produces only the spool/job log.

## 18. Security

- **No panel/CL entry gate:** neither SST777 nor SST777CL performs an SGM580
  or GETUSR call; access is controlled at menu level and by IBM i object
  authority.
- **Store-access check disabled in the staged copy (24022):** the per-user
  school access check (CHAIN *SCHUAL + CALL SGM527) is commented out in both
  the single-school validation (CHKSTR) and the all-schools loop (WRTDTA);
  the ERR15 message exists but no active path sets it. Whether production
  builds enforce it is Unable to determine from source code.
- **Multi-select subfiles:** SST632 (staged) includes an SGM527
  authorisation check for the schools it lists.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
  A[Menu system] --> B[SST777CL]
  B --> C[MBRGET / ADDMBR / ZAPMBR working members]
  B --> D[SST777 panel]
  D --> E[SST632 school multi select]
  D --> F[SST633 course unit multi select]
  D --> G[ARR004, SGM525, DAT506, DAT505, IDATE, DATCHG, DAT507, DATGET, DATE10]
  B --> H[MENU16]
  B --> I[SBMJOB job SST778JQ]
  I --> J[MSGJOBQ]
  I --> K[SST778JQ]
  K --> L[ADDMBR / ADDLFMBR / ZAPMBR working file family]
  K --> M[SST781 class extraction - not staged]
  K --> N[SST778 extraction and matching]
  N --> O[SSTMTML1 / SSTMTML2 / SGMCCU / SGMCCT / SGMCCV / SGMCLS / SGMCLJL1]
  K --> P[SST779 details report - not staged]
  K --> Q[SST782 summary part 1 - not staged]
  K --> R[SST780 summary part 2 - not staged]
```

| Level | Program | Called by |
|---|---|---|
| 0 | SST777CL | Menu |
| 1 | MBRGET, ADDMBR, ZAPMBR, SST777, MENU16, MSGJOBQ | SST777CL |
| 1 | SST778JQ (batch job) | SBMJOB from SST777CL |
| 2 | SST632, SST633, ARR004, SGM525, DAT506, DAT505, IDATE, DATCHG, DAT507, DATGET, DATE10 | SST777 |
| 2 | ADDMBR, ADDLFMBR, ZAPMBR, SST781, SST778, SST779, SST782, SST780 | SST778JQ |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
  A[SST777CL wrapper] --> B[SST777 panel]
  A --> C[Working members WRKDLC / WRKDPT]
  B --> D[SST632 / SST633 subfiles]
  B --> E[Masters: TBLSTR / SGMCCUL1 / STCMST]
  A --> F[MENU16 + MSGJOBQ job submission]
  F --> G[SST778JQ job wrapper]
  G --> H[Working file family WRKDBT / WRKDBA / WRKSSN / WRKPST / WRKSCN / WRKEAN plus views]
  G --> I[SGMCLS query view, From/To window]
  G --> J[SST781 - not staged]
  J --> K[WRKDBT teacher class records]
  G --> L[SST778]
  K --> L
  C --> L
  L --> M[SSTMTML1 / SSTMTML2 / SGMCCU / SGMCCT / SGMCCV / SGMCLS / SGMCLJL1]
  L --> N[WRKSSN retention matches]
  L --> O[WRKDBA candidate units]
  N --> P[SST779 - not staged]
  N --> Q[SST782 - not staged]
  K --> R[SST780 - not staged]
```

## 21. Logical Architecture

Interactive tier: CL wrapper (SST777CL) + panel (SST777) on the user
workstation, collecting the selection and writing the working school and
course-unit lists; multi-select subfiles (SST632/SST633) share the same
working files. Batch tier: scheduled/immediate job (SST778JQ) that allocates
the working-file family, opens the class master through an activity-date
query view, extracts the teacher's class records (SST781), runs the
extraction/matching program (SST778) which builds the retention records and
the extension matches, and dispatches the report programs (SST779, SST782,
SST780). The interactive and batch tiers communicate strictly through the
CLP parameters and the shared working-file member.

## 22. Diagram Index

| Figure | Topic | Section |
|---|---|---|
| 1 | Process flow | 5.2 |
| 2 | Component dependency | 20 |
| 3 | Call hierarchy | 19 |
| 4 | ERD | 9A |
| 5 | Data flow (inline) | 13 |

## 23. Technical Observations

### 23.1 Code Complexity
- The panel is moderate: two subfile integrations, two working-list write
  paths (single vs all), 16 error messages.
- SST778 is logic-heavy: a per-class window computation, dual-file student
  class processing, a candidate-set build from three sources, and a nested
  extension-match loop with a fixed three-match storage area and a
  teacher-per-match lookup.

### 23.2 Notable Patterns
- One working member name shared across 8 working files plus 4 logical-file
  views, allocated by the CL wrapper (2 files) and the job (6 + 4).
- OPNQRYF query view on the class master as the report window (SCLASD
  between 1st of From and 31st of To month).
- Fixed three-match storage (SSN001-SSN012) for extension classes per
  retention record.
- Run queue 8228 via MENU16 (same pattern as S543/S544).
- Blank = all expansion performed at panel accept time rather than in the
  batch stage.

### 23.3 Missing Documentation
- SST781, SST779, SST782 and SST780 are not staged; the class extraction
  criteria and all report layouts are Unable to determine from source code.
- All database file definitions used (TBLSTR, SGMCCUL1, STCMST, SGMCCU,
  SGMCCT, SGMCCV, SGMCLS, SGMCLJL1, SSTMTML1/2, working files) are not
  staged; fields are documented from usage only.
- The WRKPST/WRKSCN/WRKEAN working files and their L1/L3/L4 views are
  prepared by the job but their consumers are not staged.

### 23.4 Commented-out / removed code
- **SGMCUA unit-advance source (SST778.RPG, 06083):** the whole loop that
  would add course-unit advance-to records to WRKDBA is commented out.
- **TFR/TRM skip (SST778.RPG, 06083):** the skip of retention records whose
  exit status is TFR/TRM (25/26) is commented out.
- **Exit-status filter (SST778.RPG, 14037):** the former requirement that the
  student exit status be 21/22/23/24 is removed (commented out).
- **Store-access check (SST777.RPG, 24022):** both CHAIN *SCHUAL + CALL
  SGM527 blocks (single school in CHKSTR, and the all-schools loop in
  WRTDTA) are commented out; the *SCHUAL F-spec is dash-prefixed.
- **GOTO INTERACT (SST777CL.CLP):** commented-out jump to a non-existent
  interactive label.
- **Staged copy artifacts:** annotation prefixes ("06037", "06083", "14037",
  "24022", "|", "06037C" with a duplicated program name) are treated as
  staging artifacts.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Mode | Used by | Availability |
|---|---|---|---|
| SST777FM | Workstation | SST777 | Available (staged) |
| TBLSTR | Keyed/sequential read | SST777 | Not found (definition not staged) |
| SGMCCUL1 | Keyed/sequential read | SST777 | Not found (definition not staged) |
| STCMST | Keyed read | SST777 | Not found (definition not staged) |
| *SCHUAL | Keyed read (commented out, 24022) | SST777 | Not found (definition not staged) |
| WRKDLC | Read/write (working member) | SST777, SST781 (not staged) | Not found (definition not staged) |
| WRKDPT | Read/write (working member) | SST777, SST778 | Not found (definition not staged) |
| WRKDBT | Read/write (working member) | SST781 (writes), SST778, SST780 | Not found (definition not staged) |
| WRKDBA | Read/write (working member) | SST778 | Not found (definition not staged) |
| WRKSSN | Read/write (working member) | SST778, SST779/SST782 | Not found (definition not staged) |
| WRKPST / WRKSCN / WRKEAN (+L views) | Working members | SST778JQ (consumers not staged) | Not found (definition not staged) |
| SSTMTML1 | Keyed read | SST778 | Not found (definition not staged) |
| SSTMTML2 | Keyed read | SST778 | Not found (definition not staged) |
| SGMCCU | Keyed read | SST778 | Not found (definition not staged) |
| SGMCCT | Keyed read | SST778 | Not found (definition not staged) |
| SGMCCV | Keyed read | SST778 | Not found (definition not staged) |
| SGMCLS | Read through query view | SST778JQ (opens), SST778 | Not found (definition not staged) |
| SGMCLJL1 | Keyed read | SST778 | Not found (definition not staged) |
| SGMCUA | Keyed read (commented out, 06083) | SST778 | Not found (definition not staged) |
| MENUCTL | Read (chain key 1) | SST777 | Available (CTLSRC) |
| MENUPRF | Read (chain) | SST777 | Not found (definition not staged) |

### A.2 Programs

| Program | Availability |
|---|---|
| SST777 / SST777CL / SST778 / SST778JQ | Available (staged) |
| SST781, SST779, SST782, SST780 | Not found |
| SST632, SST633 | Available (staged in _SUBPROGRAMS) |
| ARR004 | Available (FASRC) |
| DAT505, DAT506 | Available (staged in _SUBPROGRAMS) |
| IDATE, SGM525, SGM527 | Available (staged in _SUBPROGRAMS) |
| DATCHG, DATGET, DATE10, DAT507 | Available (CTLSRC) |
| MENU16, MSGJOBQ | Available (CTLSRC) |
| MBRGET, ADDMBR, ZAPMBR, ADDLFMBR | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SST777FM | Available (staged) |

### A.4 Printer Files

| File | Availability |
|---|---|
| (none staged) | -- |

### A.5 Summary

21 database files (1 available definition: SST777FM, plus MENUCTL available
in CTLSRC; 19 not staged), 25 program references (19 available, 8 not found:
SST781, SST779, SST782, SST780, MBRGET, ADDMBR, ZAPMBR, ADDLFMBR), 1 display
file, 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SST777CL.CLP | 81 | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\SST777CL.CLP |
| SST777.RPG | 537 | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\SST777.RPG |
| SST777FM.DSPF | 133 | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\SST777FM.DSPF |
| SST778.RPG | 345 | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\SST778.RPG |
| SST778JQ.CLP | 138 | 01_SOURCE_FILE\SST777_Retention_To_Extension_By_Teacher\SST778JQ.CLP |

Full text in the staged source folder; not reproduced here.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | December 2026 | Initial FS for SST777 (module S545) from staged source |
| 2.0 | December 2026 | Business View v2: embedded BR (sec 8), US (sec 9), full ERD (sec 9A); UPPER_SNAKE erDiagram entities; ASCII only |

## Appendix D: Program Call Matrix

### SST777CL.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MBRGET | Allocate working member name | Not found |
| CALL | ADDMBR (x2) | Create members in WRKDPT and WRKDLC | Not found |
| CALL | SST777 | Run the panel | Staged (this folder) |
| CALL | ZAPMBR (x2) | Delete members on cancel | Not found |
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| SBMJOB | SST778JQ | Submit job (immediate or scheduled) | Staged (this folder) |
| CALL | MSGJOBQ | Announce job 'SST778JQ' | CTLSRC |

### SST777.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | SST632 | School multi-selection subfile | _SUBPROGRAMS |
| CALL | SST633 | Course unit multi-selection subfile | _SUBPROGRAMS |
| CALL | ARR004 | Build teacher full name | FASRC |
| CALL | DATGET | System date | CTLSRC |
| CALL | DATCHG (x2) | Date format change (SYS to YMD) | CTLSRC |
| CALL | DATE10 | Screen date with century | CTLSRC |
| CALL | DAT507 (x3) | DMY/YMD conversions (From, To, screen date) | CTLSRC |
| CALL | SGM525 (x2) | Year-month format check (From, To) | _SUBPROGRAMS |
| CALL | DAT506 (x3) | Year-range check (From, To, run-at date) | _SUBPROGRAMS |
| CALL | DAT505 | Run-at date conversion | _SUBPROGRAMS |
| CALL | IDATE | Run-at date calendar check | _SUBPROGRAMS |

### SST778.RPG

| CALL | Target | Purpose | Where staged |
|---|---|---|---|
| (none) | -- | The extraction program performs file operations only | -- |

### SST778JQ.CLP

| CALL / command | Target | Purpose | Where staged |
|---|---|---|---|
| CALL | MENU16 | Resolve run queue (option 8228) | CTLSRC |
| CALL | ADDMBR (x6) | Create members in WRKDBT/WRKDBA/WRKSSN/WRKPST/WRKSCN/WRKEAN | Not found |
| CALL | ADDLFMBR (x4) | Create logical views WRKDBTL3/WRKPSTL1/WRKSCNL1/WRKEANL4 | Not found |
| CALL | SST781 | Extract teacher class records into WRKDBT | Not found |
| CALL | SST778 | Run the extraction/matching program | Staged (this folder) |
| CALL | SST779 | Print details report (flag 1) | Not found |
| CALL | SST782 | Print summary report part 1 (flag 2) | Not found |
| CALL | SST780 | Print summary report part 2 (flag 2) | Not found |
| CALL | ZAPMBR (x12) | Delete all working members | Not found |

---

*End of SST777 Complete Functional Specification -- Business View v2.0, module S545.*
