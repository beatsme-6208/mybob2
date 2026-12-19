# Dropout Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Dropout
Report module (SST972) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation
work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user select a termination-month period (from / to month),
a school, a course unit, and up to four dropout reports, and have the report job
submitted to a background print queue. The batch driver extracts the relevant classes,
extracts the student termination (dropout) records for the period, and prints the
selected reports.

**Staged source set:** SST972CL.CLP (CL controller), SST972.RPG (selection screen
program), SST972FM.DSPF (selection screen), SST973.RPG (batch class-extraction
program), SST973JQ.CLP (batch job driver). The termination-record extractor (SST974)
and the print programs (SST975, SST976, SST977, SST978, SST981) are not staged.

---

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

---

## 1. System Overview

The Dropout Report module produces four report types covering student terminations
(dropouts) by termination month:

| Report # | Name (as shown on screen) | Print driver(s) |
|---|---|---|
| 1 | Dropout By Course Unit + Summary By Unit, Reason | SST975 (detail) and SST976 (summary) |
| 2 | Dropout By Teacher #, Course Unit | SST977 |
| 3 | Dropout By Teacher # (Page break by Teacher #) | SST978 |
| 4 | Dropout By Reason Code | SST981 (added 200717) |

Selection model:

- School: a single school number may be keyed, or Cmd02 opens the multi-school
  selection program (SST632); when blank, the batch job includes ALL schools the
  signed-in user is authorised for (SGM527 check).
- Course Unit: a single course unit name may be keyed, or Cmd04 opens the multi-course
  unit selection program (SST633); when blank, the batch job derives the course set
  from the user's course authorisation (SCHUCT) and the course base tables.
- Termination Month From / To: six-digit YYYYMM months; both default to the current
  month. There is no "as at" month in this module.
- Run at Date / Time: optional schedule date-time; when given, the report job is
  submitted to the print queue scheduled at that moment.

After the user accepts the selections (Cmd07), the controller (SST972CL) submits the
batch driver SST973JQ to the print job queue named in menu option 9322, under job name
SST973JQ. The batch driver extracts the class set (SST973), the termination records
(SST974, not staged), and prints the selected reports.

| Property | Value |
|---|---|
| Module Name | Dropout Report |
| Primary Program | SST972 |
| Controller | SST972CL |
| Screen File | SST972FM (record format SCRN1) |
| Batch Driver | SST973JQ (submits to job queue from menu option 9322) |
| Batch Extraction | SST973 (classes), SST974 (termination records, not staged) |
| Batch Job Name | SST973JQ |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Enrolment/reporting
area). The exact menu option number was not confirmed from source code. No
SGM580/GETUSR authorization program call exists in the staged entry point (SST972CL);
access is enforced by the calling menu and IBM i object authority, plus the in-program
user-profile and school-authorization checks described in section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Dropout Report |
| 3 | Select the option; SST972CL obtains a work-file member name and opens the selection screen (SST972) |
| 4 | The screen resolves the signed-in user profile to an internal user number (MENUPRF) used for school/course authorization checks |
| 5 | After Cmd07 (Accept Selections) with valid selections, the report job is submitted to the print queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST972-User-Stories.md.

- **US-001:** Select the termination-month period, school, course unit, and reports
- **US-002:** Multi-select schools and course units
- **US-003:** See clear errors when selections are invalid
- **US-004:** Submit the report job immediately or schedule it
- **US-005:** Receive the four dropout reports in the print queue
- **US-006:** Know that only my authorised data is processed
- **US-007:** Cancel my selection without side effects
- **US-008:** Batch run leaves no residue

---

## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST972CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school and course authorization checks, and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST972CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST972.RPG lines 46-52
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT and WRKSCN plus two logical members over WRKSCN (WRKSCNL1,
WRKSCNL2). On cancel (Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members;
on any exit, all file overrides are removed. The batch driver zeroes all six of its
members at the end.

Source: SST972CL.CLP lines 38-42, 84-87; SST973JQ.CLP lines 42-49, 105-111.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single-value field is cleared (school number
zeroed, name blanked) and shown as write-protected with the "Multi-selected" label
(DSC,3); the selections are held by those programs in the per-run work files. If the
user returns without a multi-selection, the screen keeps a single school number /
single course unit name (or blank = all). The multi-select flags (MTRNUM/MCRSEU) are
returned to the controller and passed on to the batch driver.

Source: SST972.RPG lines 68-97 (Cmd02/Cmd04 handlers; MTRNUM/MCRSEU set to 'Y' or
'N'; SETON 22/24 write-protect); SST972CL.CLP lines 44-47, 70-80.

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is entered (not multi-selected), it must exist
in the School Master (TBLSTR); the school name is then displayed. If it does not
exist, "School selected does not exist." is shown and the field is highlighted.
When it exists, the user must also be authorised for the school: the school
authorization check SGM527 (internal user number + store number) returns 'Y' (OK) or
'N' (not authorised); a rejection shows "You are not authorised to access this
school." and highlights the field. When no school is keyed, the label reads "(Blank
= all authorised schools)" and the batch job includes every school the user is
authorised for.

Source: SST972.RPG subroutine CHKSTR lines 382-413 (WTRNUM CHAIN TBLSTR; not found ->
ERR,1, indicator 21; found -> name + CALL SGM527, OUTCDA 'Y' -> OK, else ERR,15);
DSC texts lines 493-495.

### BR-005: Single Course Unit Entered Must Exist and Have a Course Code

**Rule:** When a single course unit is entered (not multi-selected), it must exist in
the course unit lookup (SGMCCUL1 keyed by the 8-character course unit name); the
description is then displayed. If it does not exist, "Course unit selected does not
exist." is shown. When it exists, its course code (SGCNUM) must also exist in the
Course Code master (SGMCCT); otherwise "Course code does not exist for course unit
selected." is shown and the field is highlighted. When blank, the label reads
"(Blank = all)" and the batch job derives the course set from the user's course
authorisation.

Source: SST972.RPG subroutine CHKCRU lines 417-443 (WGUSNM CHAIN SGMCCUL1; not found
-> ERR,2, indicator 23; found -> WGUDSC = SGUDSC, SGCNUM CHAIN SGMCCT; not found ->
ERR,18).

### BR-006: Termination Month From Is Mandatory and Validated

**Rule:** The Termination Month From field (YYYYMM) must not be blank. Its first day
is converted to a full date and validated as a real calendar month (SGM525: "Month
From must be in YYYYMM format.") and as a year inside the allowed range (DAT506: its
own message). Failures highlight the From field.

Source: SST972.RPG lines 102-139 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 YMD->DMY; SGM525
-> ERR,10; DAT506 -> indicator 25).

### BR-007: Termination Month To Is Mandatory, Validated, and Must Be Greater Than From

**Rule:** The Termination Month To field (YYYYMM) must not be blank, must be a valid
calendar month in the allowed year range (same utilities as From), and must be
greater than the From month ("Month To must be greater than Month From.").

Source: SST972.RPG lines 141-184 (WTOYM IFEQ *ZERO -> ERR,11; SGM525 -> ERR,12;
DAT506; WTOYM IFLT WFRYM -> ERR,13).

### BR-008: The Period Spans at Most 12 Months

**Rule:** The difference between the To and From months (normalised for year rollover
by subtracting 88 whenever the raw difference exceeds 88) must not be greater than
11; otherwise "Months difference must not be greater than 12 months." is shown. The
largest valid period is therefore 12 months inclusive (for example, January to
December of the same year, difference 11).

Source: SST972.RPG lines 186-194 (WMDIFF = WTOYM - WFRYM; DOWGT 88: WMDIFF = WMDIFF -
88; WMDIFF IFGT 11 -> ERR,14, indicators 25/26).

### BR-009: Both Months Default to the Current Month

**Rule:** At initialisation, both the From and To termination months are set to the
current month (the system date converted to YYYYMM).

Source: SST972.RPG subroutine INIT lines 477-486 (DATE10 -> SCDATE; DAT507 DMY->YMD
-> SYSDAT; WFRYM = SYSDAT / 100; WTOYM = WFRYM).

### BR-010: At Least One Report Must Be Selected and 'X' Is the Valid Mark

**Rule:** Report checkboxes 1-4 each accept only 'X' (selected) or blank. At least
one must be 'X'; otherwise "At least one report must be selected." is shown and the
report boxes are highlighted (indicators 27/28; indicators 29/30 are also set but are
not mapped to any field in the staged display file -- see section 11). The declared
message "Please use 'X' only" (ERR,4) is not placed on the error line in the staged
source.

Source: SST972.RPG lines 197-209 (WREP1..WREP4 all ANDNE 'X' -> SETON 2728, SETON
2930, ERROR = ERR,3); ERR array lines 499-500.

### BR-011: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit)
are both optional but must be given together. When given: the date must be a valid
system date (DAT505 century handling, IDATE format check, DAT506 year-range check)
and must not be later than the current system date; the time must be non-zero, within
00:00:00..23:59:59, with minutes and seconds not above 59; and if the date is today,
the time must not be earlier than the current system time.

Source: SST972.RPG lines 216-321 (run date/time validation block, tag SKIP,
indicators 31/32).

### BR-012: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections),
the program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set: the single keyed school is inserted into WRKDLC (chain
update -- written when the key is not already present). Course set: the single keyed
course unit (resolved to its course unit number) is inserted into WRKDPT the same
way. When a multi-selection was made, the corresponding work file already holds the
set chosen in SST632/SST633. The controller then proceeds only on "ACCEPT".

Source: SST972.RPG lines 324-329 (KG -> EXSR WRTDTA, CANCOD 'ACCEPT', GOTO END) and
WRTDTA lines 338-378 (WSTORE CHAIN WRKDLC / WRITER; SGUNUM CHAIN WRKDPT / WRITER);
SST972CL.CLP line 49 (IF &CANCOD = 'CANCEL' THEN GOTO END1).

### BR-013: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code "CANCEL" and
returns to the controller, which zeroes the WRKDLC and WRKDPT members allocated for
the run, removes all file overrides, and ends without submitting any job.

Source: SST972.RPG lines 62-65 (KA -> CANCOD 'CANCEL', GOTO END); SST972CL.CLP lines
49-51, 84-87 (END1: ZAPMBR x2; END: DLTOVR *ALL).

### BR-014: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain the
print job queue name, then submits SBMJOB CALL SST973JQ under job name SST973JQ. When
a Run at Date/Time was entered, the job is scheduled with that date/time
(SCDDATE/SCDTIME); otherwise it is submitted immediately. A message is raised for the
job via MSGJOBQ with the job name 'SST973JQ'.

Source: SST972CL.CLP lines 57-61 (CTLQS 9322, MENU16), 67-76 (schedule branch),
78-82 (SCREEN1 immediate branch), 74/81 (MSGJOBQ).

### BR-015: The Batch Driver Extracts the Class Set (SST973)

**Rule:** In batch, SST973JQ creates the per-run members (WRKDBT, WRKSCN, plus the
logical members WRKSCNL1/WRKSCNL2 over WRKSCN) and overrides them. It then clears
WRKDBT and calls SST973, which:
- deletes any remaining WRKDBT records;
- resolves the signed-in user to an internal user number (MENUPRF);
- when no single/multi school selection was made (MTRNUM = 'N'), loops the School
  Master and inserts into WRKDLC every school for which SGM527 authorises the user;
- when no single/multi course unit selection was made (MCRSEU = 'N'), reads the
  user's course authorisation record (SCHUCT keyed by user + course base): if its
  subscription flag (SUSBSL) is 'A' (all) or 'S', loops the Course Base table
  (SGMBSE); for flag 'S' a base that appears in the user's course table (SCHCPD) is
  skipped; for each remaining base, loops the course control table (SGMCCTL3 by base)
  and the course unit lookup (SGMCCUL2 by course number) and inserts every course
  unit number into WRKDPT;
- loops the school set (WRKDLC) and, for each school, reads the class listing
  (SGMCLSL1 keyed by store); each class whose course unit number is found in the
  course set (WRKDPT) is written to WRKDBT with the store number, class number, the
  class actual start date (stored in the WSMCSD field), and the course unit number
  (stored in the WITEMN field).

The exact business meaning of the SCHUCT subscription flags ('A'/'S') and of SCHCPD
is Unable to determine from source code (file definitions not staged); the behaviour
described is what the staged code does.

Source: SST973JQ.CLP lines 42-49, 61-62; SST973.RPG lines 45-50 (delete), 54-56
(user), 62-80 (all-authorised-schools loop), 86-124 (course set derivation),
126-144 (class extraction), 151-158 (INTDTL).

### BR-016: Termination Records Are Extracted by the Period (SST974, not staged)

**Rule:** After the class extraction, the driver clears WRKSCN and calls SST974 with
the From and To months to extract the student termination (dropout) records into
WRKSCN. The extraction detail (which movement records qualify as a termination, and
how they relate to the WRKDBT class set) is Unable to determine from source code
(SST974 not staged). The record fields proven by the report sort keys are: course
base number (SCNBNM), course name (SCNCSM), course unit name (SCNUSM), and exit
reason (SCNRSN).

Source: SST973JQ.CLP lines 64-69 (CLRPFM WRKSCN; CALL SST974 PARM(&FRYM &TOYM));
OPNQRYF key fields lines 78-79, 99-100.

### BR-017: Report 1 Prints Dropout Detail and Summary by Course Unit

**Rule:** When report 1 is selected, the batch driver first runs print program SST975
(dropout report by course unit, commencement month, school), then creates a sorted
view of the termination work file ordered by course base number, course name, course
unit name, and exit reason, and runs print program SST976 (dropout summary by course
unit). The exact layouts are Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 74-82 (REP1 block: CALL SST975; OPNQRYF KEYFLD(SCNBNM)
(SCNCSM)(SCNUSM)(SCNRSN); CALL SST976).

### BR-018: Reports 2 and 3 Print Dropout by Teacher

**Rule:** When report 2 is selected, print program SST977 produces the dropout report
by teacher number, course unit, school, commencement month, and class number. When
report 3 is selected, print program SST978 produces the same family of report with a
page break per teacher. Layouts: Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 87-89 (REP2: CALL SST977) and 93-95 (REP3: CALL SST978).

### BR-019: Report 4 Prints Dropout by Reason Code

**Rule:** When report 4 is selected (report added by the 200717 change, 20/7/2017),
the driver creates a sorted view of the termination work file ordered by exit reason,
course base number, course name, and course unit name, and runs print program SST981.
Layout: Unable to determine from source code (not staged).

Source: SST973JQ.CLP lines 97-103 (REP4 block: OPNQRYF KEYFLD(SCNRSN)(SCNBNM)(SCNCSM)
(SCNUSM); CALL SST981); change header SST972.RPG line 9 and SST972CL.CLP line 8.

### BR-020: Class and Termination Extraction Runs Regardless of Report Mix

**Rule:** In the staged driver, the extraction calls (SST973 and SST974) are NOT
gated by the report checkboxes: a commented-out block shows they were once wrapped in
"IF (REP1 = 'X') OR (REP2 = 'X')". As staged, both extractions run for any report
selection, including a report 3 or 4 only run.

Source: SST973JQ.CLP lines 57-58 and 70 (commented-out IF/ENDDO) vs lines 61-66
(active unconditional extraction calls).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver, all file overrides are removed and the
members in WRKSCNL1, WRKSCNL2, WRKSCN, WRKDBT, WRKDLC, and WRKDPT are zeroed
(ZAPMBR).

Source: SST973JQ.CLP lines 105-111 (END: DLTOVR *ALL; ZAPMBR x6).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Dropout Report] --> B[SST972CL: obtain member name, create WRKDPT/WRKLC members, override, call SST972]
    B --> C[SST972: resolve user number, default From and To to current month, open SCRN1]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within 12 months?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections to WRKDLC and WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST973JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST973JQ immediately, job name SST973JQ]
    P --> R[SST973JQ: create batch members, call SST973 to build school/course/class sets]
    Q --> R
    R --> S[SST974: extract termination records for From..To into WRKSCN]
    S --> T{Report 1 selected?}
    T -- yes --> U[Print SST975 detail plus SST976 summary sorted by base, course, unit, reason]
    T -- no --> V{Report 2 selected?}
    U --> V
    V -- yes --> W[Print SST977 by teacher, course unit, school, comm month, class]
    V -- no --> X{Report 3 selected?}
    W --> X
    X -- yes --> Y[Print SST978 by teacher with page break per teacher]
    X -- no --> Z{Report 4 selected?}
    Y --> Z
    Z -- yes --> AA[Print SST981 sorted by reason, base, course, unit]
    Z -- no --> AB[Cleanup: remove overrides, zero all six work members]
    AA --> AB
```

Narrative:

1. The user selects the module; the controller allocates per-run work-file members and
   opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, termination months, report checkboxes, optional schedule
   date-time). Every Enter re-runs the full validation chain.
3. Cmd07 (Accept) writes the selection sets to WRKDLC/WRKDPT and returns ACCEPT; the
   controller submits the batch driver to the print job queue (optionally scheduled).
4. In batch, the driver builds the school/course/class sets (SST973), extracts the
   termination records (SST974), prints the selected reports, and cleans up all
   members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School (when single value) | Must exist in the School Master | "School selected does not exist." |
| V-002 | SCRN1 | School (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | SCRN1 | Course Unit (when single value) | Must exist in the course unit lookup | "Course unit selected does not exist." |
| V-004 | SCRN1 | Course Unit (when single value) | Its course code must exist in the Course Code master | "Course code does not exist for course unit selected." |
| V-005 | SCRN1 | Termination Month From | Must not be blank | "Month From must not be blank." |
| V-006 | SCRN1 | Termination Month From | Valid YYYYMM calendar month (SGM525) | "Month From must be in YYYYMM format." |
| V-007 | SCRN1 | Termination Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | SCRN1 | Termination Month To | Must not be blank | "Month To must not be blank." |
| V-009 | SCRN1 | Termination Month To | Valid YYYYMM calendar month (SGM525) | "Month To must be in YYYYMM format." |
| V-010 | SCRN1 | Termination Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | SCRN1 | Month To vs Month From | To must be > From | "Month To must be greater than Month From." |
| V-012 | SCRN1 | To - From | Normalised difference must not be greater than 11 | "Months difference must not be greater than 12 months." |
| V-013 | SCRN1 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." |
| V-014 | SCRN1 | Run at Date (when either given) | Valid date, allowed year range, not in future | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-015 | SCRN1 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now if date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### School Master (TBLSTR)

**Purpose:** Register of schools/stores (store number STRNUM, name STRNAM). Read to
validate a single keyed school, and looped in batch to build the all-authorised-
schools set. Staged definition available (TBLSTR.pf).

### Course Unit Lookup (SGMCCUL1)

**Purpose:** Lookup keyed by the 8-character course unit name; used to validate the
keyed course unit and resolve description (SGUDSC) and course code (SGCNUM) and
course unit number (SGUNUM). Staged definition available (SGMCCUL1.lf).

### Course Code (SGMCCT)

**Purpose:** Register of course codes; the keyed course unit's course code must exist
here. Staged definition available (SGMCCT.pf).

### User Course Authorisation (SCHUCT)

**Purpose:** Per-user course authorisation record (keyed by user + course base)
carrying a subscription flag (SUSBSL) that drives the all-course-unit derivation in
batch. Business meaning of the flags ('A'/'S'): Unable to determine from source code
(file definition not staged).

### User Course Table (SCHCPD)

**Purpose:** Per-user course base table; in batch, for subscription flag 'S' users, a
course base present here is excluded from the course set. Definition not staged;
exact contents Unable to determine from source code.

### Course Base (SGMBSE)

**Purpose:** Register of course bases; looped in batch when no course unit selection
was made. Staged definition available (SGMBSE.pf).

### Course Control (SGMCCTL3)

**Purpose:** Course control table keyed by course base number; looped in batch to
enumerate the courses of each included base. Definition not staged.

### Course Unit Listing (SGMCCUL2)

**Purpose:** Course unit lookup keyed by course number; looped in batch to enumerate
the course units of each course. Staged definition available (SGMCCUL2.lf).

### Class Listing (SGMCLSL1)

**Purpose:** Class listing keyed by store number; read per school in batch to obtain
class number (SCLNUM), actual start date (SCLASD), and course unit number (SGUNUM)
for the class set. Staged definition available (SGMCLSL1.lf).

### User Profile Preferences (MENUPRF)

**Purpose:** Maps the signed-in user profile to an internal user number (MENUSR);
used for the school and course authorization checks. Staged definition available
(MENUPRF.pf).

### System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text; read-only. Staged
definition available (MENUCTL.pf).

### Per-Run Work Files (WRKDLC, WRKDPT, WRKDBT, WRKSCN, WRKSCNL1, WRKSCNL2)

**Purpose:** Transient per-run storage. WRKDLC: selected (or derived) schools.
WRKDPT: selected (or derived) course units. WRKDBT: extracted class set (store,
class number, class actual start date, course unit number). WRKSCN: termination
records for the period (fields proven by usage: SCNBNM course base number, SCNCSM
course name, SCNUSM course unit name, SCNRSN exit reason). WRKSCNL1/WRKSCNL2:
logical views over WRKSCN. Staged definitions: WRKDLC.pf, WRKDPT.pf, WRKDBT.pf are
staged in _SUBPROGRAMS (the staged WRKDBT definition carries the header text "School
Debtor Trx File" -- a shared multi-member work file reused across modules). WRKSCN
and its logical definitions are not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain next work-file member name (controller) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create work-file member (controller and batch driver) | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add logical work-file member (batch driver) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero a work-file member (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST972 | Selection screen program | This module |
| MENU16 | Look up job queue name from control option (9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Message about the submitted job | Available (staged in _SUBPROGRAMS) |
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Current date with century (screen) | Available (staged in _SUBPROGRAMS) |
| DATGET | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date century handling for run date | Available (staged in _SUBPROGRAMS) |
| IDATE | Date validity check for run date | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check (screen + batch) | Available (staged in _SUBPROGRAMS) |
| SST973JQ | Batch job driver | This module |
| SST973 | School/course/class set extraction (batch driver) | This module |
| SST974 | Termination record extraction (batch driver) | Not found |
| SST975 | Report 1 detail print program | Not found |
| SST976 | Report 1 summary print program | Not found |
| SST977 | Report 2 print program | Not found |
| SST978 | Report 3 print program | Not found |
| SST981 | Report 4 print program | Not found |

IBM i commands used (not programs): CTLQS, SBMJOB, OVRDBF, CLRPFM, OPNQRYF, CLOF,
DLTOVR, MONMSG.

### Database Files Used

| File | Access Type | Availability |
|---|---|---|
| TBLSTR | Read | Available (staged in _SUBPROGRAMS\TBLSTR.pf) |
| SGMCCT | Read | Available (staged in _SUBPROGRAMS\SGMCCT.pf) |
| SGMCCUL1 | Read | Available (staged in _SUBPROGRAMS\SGMCCUL1.lf) |
| MENUPRF | Read | Available (staged in _SUBPROGRAMS\MENUPRF.pf) |
| MENUCTL | Read | Available (staged in _SUBPROGRAMS\MENUCTL.pf) |
| SCHUCT | Read (batch) | Not found (definition not staged) |
| SCHCPD | Read (batch) | Not found (definition not staged) |
| SGMBSE | Read (batch) | Available (staged in _SUBPROGRAMS\SGMBSE.pf) |
| SGMCCTL3 | Read (batch) | Not found (definition not staged) |
| SGMCCUL2 | Read (batch) | Available (staged in _SUBPROGRAMS\SGMCCUL2.lf) |
| SGMCLSL1 | Read (batch) | Available (staged in _SUBPROGRAMS\SGMCLSL1.lf) |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS, .pf) |
| WRKDBT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS\WRKDBT.pf; shared multi-member file) |
| WRKSCN / WRKSCNL1 / WRKSCNL2 | Read-write (per-run member) | Not found (definitions not staged) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen and batch extraction); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation; rejection shows ERR,15 |
| All-schools authority | In batch, SST973 loops the School Master and inserts only schools for which SGM527 returns 'Y' |
| Course scope | When no course unit is selected, the batch course set is derived from the user's SCHUCT record (subscription flag 'A'/'S') with SCHCPD exclusions for 'S'; exact business meaning Unable to determine from source code |
| Write authority | Screen program writes only to the per-run work files WRKDLC/WRKDPT; batch programs write only to WRKDBT/WRKSCN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members; no error screen |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 18 elements, 60 characters
each, DSPF line 21 red).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School selected does not exist." | Single school number not in School Master |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in course unit lookup |
| ERR,3 | "At least one report must be selected." | No report checkbox marked 'X' |
| ERR,4 | "Please use 'X' only" | Declared but never placed on the error line in the staged source |
| ERR,5 | "Invalid Run at Date entered." | Run at Date missing or invalid |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date in the future |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time zero with a date entered |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range or before now |
| ERR,9 | "Month From must not be blank." | From month blank |
| ERR,10 | "Month From must be in YYYYMM format." | SGM525 rejects From month |
| ERR,11 | "Month To must not be blank." | To month blank |
| ERR,12 | "Month To must be in YYYYMM format." | SGM525 rejects To month |
| ERR,13 | "Month To must be greater than Month From." | To <= From |
| ERR,14 | "Months difference must not be greater than 12 months." | Normalised (To - From) > 11 |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school |
| ERR,16 | "You are not authorised to access this course unit." | Declared, but no active code path uses it |
| ERR,17 | "You are not authorised to access course base." | Declared, but no active code path uses it |
| ERR,18 | "Course code does not exist for course unit selected." | Keyed course unit's course code not in Course Code master |

The DAT506 year-range message is written by DAT506 itself into the error line, not
from this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Print programs not staged | SST975, SST976, SST977, SST978, SST981 are not in staging; exact report columns and layout cannot be documented. | BR-017..BR-019 |
| Termination extractor not staged | SST974 (which records count as a termination and how the period is applied) is not staged; behaviour documented only from the call signature. | BR-016 |
| Course authorisation tables not staged | SCHUCT, SCHCPD, SGMCCTL3 definitions are not staged; the business meaning of the subscription flags ('A'/'S') and of SCHCPD exclusions is not provable. | BR-015 |
| Unused error messages | ERR,4, ERR,16, ERR,17 are declared but never used by active code (course-authorization messages appear to be vestigial). | BR-010, section 10 |
| Indicators 29/30 set but unmapped | The report-selection error sets indicators 29 and 30, which are not mapped to any field in the staged display file. | BR-010 |
| Extraction always runs | The class and termination extractions run even when only report 3 or 4 is selected (the report gate is commented out); wasted work but no data risk. | BR-020 |
| Work file definitions partially staged | WRKSCN/WRKSCNL1/WRKSCNL2 layouts are inferred from the report sort keys only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File". | BR-015, BR-016 |
| Hardcoded job name | The batch job always runs as SST973JQ regardless of report mix. | BR-014 |
| Redundant job-queue lookup in batch | The batch driver re-resolves the job queue (MENU16 9322) although the job is already running in that queue; the result is not used for submission. | BR-014, BR-020 |

---

## 12. Considerations for Modernisation

1. **Recover or rebuild the print chain.** SST974, SST975, SST976, SST977, SST978,
   SST981 and their printer files must be located or rewritten before any migration
   can guarantee the same report output.
2. **Document the course authorisation model.** The SCHUCT/SCHCPD/SGMBSE/SGMCCTL3/
   SGMCCUL2 derivation of the "all course units" set is opaque; capture the business
   intent (subscription types 'A'/'S', base exclusions) explicitly.
3. **Replace multi-member work files with per-job temp data** to remove the
   MBRGET/ADDMBR/ADDLFMBR/ZAPMBR lifecycle complexity.
4. **Gate the extractions by the selected reports** (or confirm the current
   always-extract behaviour is intended).
5. **Remove unused error messages and indicators** (ERR,4/16/17; indicators 29/30)
   or re-wire the course-authorization checks that they suggest.
6. **Replace the shared date utilities** (DATE10, DAT505, DAT506, DAT507, DATCHG,
   DATGET, SGM525, IDATE) with native IBM i date handling.
7. **Re-enable SGM527-style scoping at the menu level** if school-level authorization
   is a compliance requirement beyond the current in-batch filtering.

---

*End of SST972 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST972_Dropout_Report\SST972FM.DSPF*
*Business rules traced to local staged source: SST972CL.CLP, SST972.RPG, SST972FM.DSPF, SST973.RPG, SST973JQ.CLP*
*Document standard: Business View v2 | December 2026*
