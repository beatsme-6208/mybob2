# Enrolment & Dropout By Comm. Month
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Enrolment
& Dropout By Comm. Month module (SST783) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable to
determine from source code" indicate areas where the source does not provide sufficient
evidence to make a definitive claim.

The module lets an authorised user select a commencement-month period (from / to / as-at
month), a teacher, and school base(s) and course unit(s), choose up to two reports
(active & dropout count by teacher, or summary of dropout by teacher and course), and
have the report job submitted to a background print queue.

**Staged source set:** SST783CL.CLP (CL controller), SST783.RPG (selection screen
program), SST783FM.DSPF (selection screen), SST784.RPG (batch aggregation program),
SST784JQ.CLP (batch job driver). The print programs (SST785, SST786) and their printer
files (SST785RP, SST785R2, SST786RP), and the class-extraction program SST791, are not
staged.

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

The Enrolment & Dropout By Comm. Month module produces two report types that track
student activity against the COMMENCEMENT (start) month of each student's class record:

| Report # | Name (as shown on screen) | Driver |
|---|---|---|
| 1 | Active & Dropout Count By Teacher | SST785 (printer files SST785RP, SST785R2) |
| 2 | Summary Of Dropout By Teacher, Course | SST786 (printer file SST786RP) |

Selection model:

- School Base: a single school number may be keyed, or Cmd02 opens the multi-school
  selection program (SST632); when no school is keyed, the report runs for all schools
  (subject to the school authority handling described in BR-006).
- Course Unit: a single course unit name may be keyed, or Cmd04 opens the multi-course
  unit selection program (SST633); when blank, all course units are included.
- Teacher #: optional; when entered it must exist in the Teacher Master and the teacher
  name is resolved and displayed. The batch job then restricts every count to that
  teacher's classes.
- Commencement Month From / To: six-digit YYYYMM months bounding the period.
- Report Month As At: defaults to the current month; it must fall after the period and
  no more than 12 months beyond the From month.
- Run at Date / Time: optional schedule date-time; when given, the report job is
  submitted to the print queue scheduled at that moment.

After the user accepts the selections (Cmd07), the controller (SST783CL) submits the
batch driver SST784JQ to the print job queue named in menu option 9322, under job name
RET_DRP. The batch driver extracts the relevant classes (via SST791, over the filtered
class master SGMCLS where the class actual start date falls inside the From..To month
window), runs the aggregation program SST784, and then prints report 1 and/or report 2
depending on the checkboxes.

| Property | Value |
|---|---|
| Module Name | Enrolment & Dropout By Comm. Month |
| Primary Program | SST783 |
| Controller | SST783CL |
| Screen File | SST783FM (record format SCRN1) |
| Batch Driver | SST784JQ (submits to job queue from menu option 9322) |
| Batch Aggregation | SST784 |
| Primary Database Files | SGMCLS (class master), SSTMTML2 (student movement listing), SGMCLJL1 (class-teacher assignment), TBLSTR (School Master), STCMST (Teacher Master), SGMCCU/SGMCCUL1 (Course Unit), SGMCCT (Course Code) |
| Work Files | WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2 (multi-member, per run) |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Enrolment/reporting
area). The exact menu option number was not confirmed from source code. No
SGM580/GETUSR authorization program call exists in the staged entry point (SST783CL);
access is enforced by the calling menu and IBM i object authority, plus the in-program
user-profile and school handling described in section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Enrolment & Dropout By Comm. Month |
| 3 | Select the option; SST783CL obtains a work-file member name and opens the selection screen (SST783) |
| 4 | The screen resolves the signed-in user profile to an internal user number (MENUPRF) for authority-related checks |
| 5 | After Cmd07 (Accept Selections) with valid selections, the report job is submitted to the print queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST783-User-Stories.md.

- **US-001:** Select period, teacher, schools, course units, and reports
- **US-002:** Multi-select schools and course units
- **US-003:** Submit the report job (immediately or scheduled)
- **US-004:** Produce the active & dropout count by teacher (report 1)
- **US-005:** Produce the dropout summary by teacher and course (report 2)

---

## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST783CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program additionally resolves the signed-in user profile to an internal user
number (MENUPRF) used for school/course authority checks, and reads the system control
record (MENUCTL) for the screen header/footer.

Source: SST783CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST783.RPG lines 45-52
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT, WRKSSN, and WRKSSNL2 (logical over WRKSSN) for its own extraction.
On cancel (Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members; on any exit,
all file overrides are removed. The batch driver zeroes its own members at the end.

Source: SST783CL.CLP lines 52-56, 99-102; SST784JQ.CLP lines 41-48, 105-110.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single-value field is cleared and shown as
write-protected with a "Multi-selected" indication; the selections are held by those
programs in the per-run work files. If the user returns without a multi-selection, the
screen keeps a single school number / single course unit name (or blank = all).

Source: SST783.RPG lines 67-96 (Cmd02/Cmd04 handlers, DSC,3 "Multi-selected" display,
SETON 22/24 write-protect); SST632/SST633 staged in 01_SOURCE_FILE\_SUBPROGRAMS.

### BR-004: Single School Entered Must Exist

**Rule:** When a single school base number is entered (not multi-selected), it must exist
in the School Master (TBLSTR); the school name is then displayed. If it does not exist,
"School base selected does not exist." is shown and the field is highlighted. The
per-school authority sub-check (SGM527 / SCHUAL) that would reject a school the user is
not authorised for is present in the source but COMMENTED OUT (see BR-006).

Source: SST783.RPG subroutine CHKSTR lines 480-514 (WTRNUM CHAIN TBLSTR; not found ->
ERR,1, indicator 21; SGM527 block commented out with '-').

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit is entered (not multi-selected), it must exist in the
course unit lookup (SGMCCUL1 keyed by the 8-character course unit name); the display
string is then filled from the master. If it does not exist, "Course unit selected does
not exist." is shown and the field is highlighted.

Source: SST783.RPG subroutine CHKCRU lines 518-532 (WGUSNM CHAIN SGMCCUL1; not found ->
ERR,2, indicator 23; found -> WGUDSC = SGUDSC).

### BR-006: School Authority Filtering for "All Schools" Is Commented Out

**Rule:** When no school is keyed (run for all schools), the program loops the School
Master and is supposed to write only the schools the signed-in user is authorised for
(into WRKDLC). In the staged source the authority check (SCHUAL chain and SGM527 call,
added 24 Feb 2012 per the change header) is commented out; the remaining code tests an
output flag (OUTCDA = 'Y') that is no longer set by any active code, so the actual set of
schools written for an all-schools run cannot be proven from the staged source.

**Business Impact:** The effective school scope of an all-schools run in production
depends on data/initialisation behaviour that the staged source does not establish.
Unable to determine from source code.

Source: SST783.RPG subroutine WRTDTA lines 401-437 (SETLL/READ TBLSTR loop; CHAIN
SCHUAL and CALL SGM527 lines commented out; OUTCDA IFEQ 'Y' gate on the write); change
header lines 9-10 (240212 "Include check for sales team/staff file for user access
stores"); F-spec line 17 (*SCHUAL file spec commented out).

### BR-007: Teacher # Is Optional but Must Exist in the Teacher Master

**Rule:** When a teacher number is entered, it must exist in the Teacher Master
(STCMST); the teacher's full name is then resolved (ARR004) and displayed. If it does
not exist, "Teacher # is not valid." is shown and the field is highlighted. When no
teacher is entered, the reports cover all teachers.

Source: SST783.RPG lines 101-116 (WTCNUM CHAIN STCMST; not found -> ERR,20, indicator
29; found -> CALL ARR004 with STFNAM/STLNAM/STONAM into WTCNAM).

### BR-008: Commencement Month From Is Mandatory and Validated

**Rule:** The Commencement Month From field (YYYYMM) must not be blank. Its first day is
converted to a full date and validated as a real calendar month (SGM525: "must be in
YYYYMM format") and as a year inside the allowed range (DAT506: its own message).
Failures highlight the From field.

Source: SST783.RPG lines 118-155 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 YMD->DMY; SGM525 ->
ERR,10; DAT506 -> indicator 25).

### BR-009: Commencement Month To Is Mandatory, Validated, and Must Be >= From

**Rule:** The Commencement Month To field (YYYYMM) must not be blank, must be a valid
calendar month in the allowed year range (same utilities as From), and must be greater
than or equal to the From month ("Commencement month to must be >=Commencement month
from.").

Source: SST783.RPG lines 157-200 (WTOYM IFEQ *ZERO -> ERR,16; SGM525 -> ERR,17; DAT506;
WTOYM IFLT WFRYM -> ERR,18).

### BR-010: Report Month As At Is Mandatory and Bounded by the Period

**Rule:** The Report Month As At field (YYYYMM, defaulted to the current month at
initialisation) must not be blank, must be a valid calendar month in the allowed year
range, must be strictly greater than the From month, must be greater than or equal to
the To month, and the difference between As At and From must not be greater than 12
(the on-screen message reads "Months difference must not be greater than 13 months.").

Source: SST783.RPG INIT lines 566-572 (SCDATE -> SYSDAT/100 -> WASYM default);
validation lines 202-261 (WASYM checks: ERR,11/12 format, ERR,13 vs From, ERR,19 vs To,
WMDIFF > 12 -> ERR,14).

### BR-011: At Least One Report Must Be Selected and Only 'X' Is a Valid Mark

**Rule:** Report checkboxes 1 and 2 each accept only 'X' (selected) or blank. At least
one must be 'X'; otherwise "At least one report must be selected. Please use 'X' only"
is shown and both boxes are highlighted.

Source: SST783.RPG lines 264-272 (WREP1 IFNE 'X' AND WREP2 ANDNE 'X' -> SETON 28,
ERROR = ERR,3); DSPF WREP1/WREP2 fields with indicator 28 highlight.

### BR-012: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit) are
both optional but must be given together. When given: the date must be a valid system
date (DAT505 century handling, IDATE format check, DAT506 year-range check) and must not
be later than the current system date; the time must be non-zero, within 00:00:00..
23:59:59, with minutes and seconds not above 59; and if the date is today, the time
must not be earlier than the current system time. The DSPF only allows a zero Run at
Time when the Run at Date is blank (and vice versa) via its error messages 7/8.

Source: SST783.RPG lines 279-385 (run date/time validation block, tags SKIP and
indicators 31/32); DSPF WWRUND/WRUNTM indicators 31/32.

### BR-013: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections), the
program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set: the single keyed school, or (all-schools case) the looped
School Master records as described in BR-006. Course unit set: the single keyed course
unit (resolved through the course unit master), or (blank case) every record of the
course unit file. The controller then proceeds only on "ACCEPT".

Source: SST783.RPG lines 387-392 (KG DO -> EXSR WRTDTA, CANCOD 'ACCEPT', GOTO ENDPGM)
and WRTDTA lines 401-476; SST783CL.CLP line 63 (IF &CANCOD = 'CANCEL' THEN GOTO END1).

### BR-014: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code and returns to the
controller, which zeroes the WRKDLC and WRKDPT members allocated for the run, removes all
file overrides, and ends without submitting any job.

Source: SST783.RPG lines 61-64 (KA -> CANCOD 'CANCEL', GOTO ENDPGM); SST783CL.CLP lines
63-65, 100-102 (END1: ZAPMBR 'WRKDLC', ZAPMBR 'WRKDPT'; END: DLTOVR *ALL).

### BR-015: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain the
print job queue name, then submits SBMJOB CALL SST784JQ under job name RET_DRP. When a
Run at Date/Time was entered, the job is scheduled with that date/time (SCDDATE/
SCDTIME); otherwise it is submitted immediately. A message is raised for the job via
MSGJOBQ with display text "Ret_Drp".

Source: SST783CL.CLP lines 71-98 (CTLQS 9322, MENU16, SBMJOB JOB(RET_DRP) JOBQ(&RUNQ),
optional SCDDATE/SCDTIME, MSGJOBQ 'Ret_Drp  ' / 'Ret_Drp   ').

### BR-016: The Batch Driver Filters the Class Master by Commencement Month

**Rule:** In batch, SST784JQ converts the three selected months to date windows (From =
YYYYMM01, To = YYYYMM31, As At = YYYYMM31), then opens the class master (SGMCLS) with a
query restricting the CLASS ACTUAL START DATE (SCLASD) to the From..To window. Only
classes whose actual start month falls inside the selected commencement period feed the
report.

Source: SST784JQ.CLP lines 59-73 (FRDATE/TODATE/ASDATE, SELCON '(SCLASD *GE ...) *AND
(SCLASD *LE ...)', OVRDBF SGMCLS, OPNQRYF).

### BR-017: Class Master Records Are Extracted to a Per-Run Work File

**Rule:** After clearing the per-run class work file (WRKDBT), the batch driver calls
SST791 with the teacher number to extract the (already filtered) class master records
into WRKDBT, respecting the school work file (WRKDLC) and course unit work file
(WRKDPT) selections. SST791 is not staged; its exact selection behaviour is Unable to
determine from source code, though its purpose and parameters are proven by the call.

Source: SST784JQ.CLP lines 76-79 (CLRPFM WRKDBT; CALL SST791 PARM(&TCHN); DLTOVR
SGMCLS; CLOF).

### BR-018: The Aggregation Program Counts Active and Dropout per Month per Teacher/Class

**Rule:** SST784 processes each extracted class (WRKDBT) month by month from the From
month through the As At month. For each month it:
- builds an "active window" (day 1 to day 31 of that month) and a "previous-month
  dropout window" (day 1 to day 15 of the previous month);
- reads the student class movement records for the class (SSTMTML2 keyed by class
  number);
- counts a DROPOUT for a student record whose end month falls inside the previous-
  month window and whose start is not zero and is on or after the class start;
- counts an ACTIVE for a student record whose start..end span covers the active window
  (a zero end date is treated as open-ended, 99999999);
- resolves the teacher for each window from the class-teacher assignment file
  (SGMCLJL1 effective dates around the 15th of the month), with the teacher number
  filter and the school filter (WRKDLC) applied;
- stores one row per school/class/teacher, with the 15 monthly active counts in fields
  1-15 and the 15 monthly dropout counts in fields 21-35 of the work file WRKSSN.

A class whose actual end month is before the From month, or where the student record's
start equals its end, is skipped. The first (From) month has a dropout window computed
from the class's end month; classes with end month 0 (open-ended) are included.

Source: SST784.RPG lines 44-148 (main loop), 359-387 (STREND window computation), 156-195
(GETCLS), 199-236 (GETCL2), 240-288 (WRTSSN), 392-454 (MOVVAL: N-th month active ->
SSN00N, dropout -> SSN02N).

### BR-019: Report 1 Prints "Active & Dropout Count By Teacher"

**Rule:** When report 1 is selected, the batch driver creates a sorted view of the
aggregation work file (WRKSSN) ordered by school, teacher, commencement month, course
name, course unit name, store, and class number; overrides two printer files
(SST785RP, SST785R2) to 180-line pages at 12 CPI; and runs the print program SST785
passing the three selected months. The report layout itself is Unable to determine from
source code (SST785 and the PRTF members are not staged).

Source: SST784JQ.CLP lines 84-93 (REP1 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNCMM)
(SSNCSM)(SSNUSM)(SSNSTR)(SSNCLN), OVRPRTF x2 PAGESIZE(*N 180) CPI(12), CALL SST785).

### BR-020: Report 2 Prints "Summary Of Dropout By Teacher, Course"

**Rule:** When report 2 is selected, the batch driver creates a sorted view of WRKSSN
ordered by school, teacher, course base number, and course name (note: the course name
key is listed twice in the staged source -- a likely transcription of course name and
course unit name), overrides printer file SST786RP to 180 lines at 12 CPI, and runs
print program SST786 with the three months. Layout: Unable to determine from source
code (SST786/SST786RP not staged).

Source: SST784JQ.CLP lines 96-103 (REP2 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNBNM)
(SSNCSM)(SSNCSM) [duplicate key], OVRPRTF SST786RP, CALL SST786).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver (success or not), all file overrides are
removed and the members in WRKSSNL2, WRKSSN, WRKDBT, WRKDL C, and WRKDPT are zeroed
(ZAPMBR).

Source: SST784JQ.CLP lines 105-110 (END: DLTOVR *ALL; ZAPMBR x5).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Enrolment and Dropout By Comm. Month] --> B[SST783CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST783]
    B --> C[SST783: resolve user number, default As At month to current month, open SCRN1]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists, course unit exists, teacher valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within limit?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections to WRKDLC and WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST784JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST784JQ immediately, job name RET_DRP]
    P --> R[SST784JQ: create batch members, filter SGMCLS by commencement month window]
    Q --> R
    R --> S[CALL SST791 to extract classes to WRKDBT]
    S --> T[CALL SST784: count active and dropout per month per teacher/class into WRKSSN]
    T --> U{Report 1 selected?}
    U -- yes --> V[Print SST785 via SST785RP/SST785R2, 180 lines, 12 CPI]
    U -- no --> W{Report 2 selected?}
    V --> W
    W -- yes --> X[Print SST786 via SST786RP, 180 lines, 12 CPI]
    W -- no --> Y[Cleanup: remove overrides, zero all work members]
    X --> Y
```

Narrative:

1. The user selects the module; the controller allocates per-run work-file members and
   opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, teacher #, three months, report checkboxes, optional schedule
   date-time). Every Enter re-runs the full validation chain.
3. Cmd07 (Accept) writes the selection sets to the per-run school/course-unit work
   files and returns ACCEPT; the controller submits the batch driver to the print job
   queue (optionally scheduled).
4. In batch, the driver filters the class master by commencement month, extracts the
   class set (SST791), aggregates monthly active/dropout counts per teacher and class
   (SST784), prints the selected reports, and cleans up all members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School Base (when single value) | Must exist in the School Master | "School base selected does not exist." |
| V-002 | SCRN1 | Course Unit (when single value) | Must exist in the course unit lookup | "Course unit selected does not exist." |
| V-003 | SCRN1 | Teacher # (when entered) | Must exist in the Teacher Master | "Teacher # is not valid." |
| V-004 | SCRN1 | Commencement Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-005 | SCRN1 | Commencement Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-006 | SCRN1 | Commencement Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-007 | SCRN1 | Commencement Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-008 | SCRN1 | Commencement Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-009 | SCRN1 | Commencement Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-010 | SCRN1 | Month To vs Month From | To must be >= From | "Commencement month to must be >=Commencement month from." |
| V-011 | SCRN1 | Report Month As At | Must not be blank | "Month as at must not be blank !" |
| V-012 | SCRN1 | Report Month As At | Valid YYYYMM calendar month (SGM525) | "Month as at must be in YYYYMM format." |
| V-013 | SCRN1 | Report Month As At | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-014 | SCRN1 | As At vs From | As At must be > From | "Month as at must be greater than commencement month." |
| V-015 | SCRN1 | As At vs To | As At must be >= To | "Month as at must be >= commencement month to." |
| V-016 | SCRN1 | As At - From | Difference must not be greater than 12 | "Months difference must not be greater than 13 months." |
| V-017 | SCRN1 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." |
| V-018 | SCRN1 | Run at Date (when either given) | Valid date, not in future, allowed year range | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-019 | SCRN1 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now if date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### Class Master (SGMCLS)

**Purpose:** Register of classes with actual start/end dates. Read in batch behind a
query on the class actual start date (SCLASD); the class actual end date (SCLAED) is
used by the aggregation program. Staged definition available
(01_SOURCE_FILE\_SUBPROGRAMS\SGMCLS.pf): SCLNUM class number (key), STRNUM store,
SGUNUM course unit number, SCLSSD/SCLSED schedule start/end dates, SCLASD/SCLAED
actual start/end dates, SCLLST last bill month, SCTCHC fee term code, SCLMAX/SCLMIN/
SCLCUR/SCLRES/SCLACC size fields, SCLREL release-for-booking flag, SCLPEK hour status
flag, SGAGCD age group, SCLSTS class status, plus audit date/time/id fields.

### Student Class Movement Listing (SSTMTML2)

**Purpose:** Per-student class records with start month (SSMCSD), end month (SSMCED;
0 = still active), and class number; read by class number in batch. Staged definition
available: SSTMTML2.lf is a logical file over SSTMTM keyed by class (SSMCCL), student
(SSNUMB), start (SSMCSD). SSTMTM.pf (Student Movmnt Txn Master) fields: SSNUMB student
number, SSMOCL original class, SSMCCL current class, SSMCSD current start date,
SSMCED current end date, SMTETX entry txn code, SMTXTX exit txn code, SMTRSN exit
reason, SSMLPM last paid month, SSMLOG movement log number, plus audit fields.

### Class-Teacher Assignment (SGMCLJL1)

**Purpose:** Assigns teachers to classes with effective start (SCJSDT) and end
(SCJEDT) dates; read by class number in batch to attribute each month's counts to a
teacher. Staged definition available (SGMCLJL1.lf): logical over SGMCLJ keyed by
class number (SCLNUM), end date descending (SCJEDT), start date descending (SCJSDT).
Base SGMCLJ layout: Unable to determine from source code (not staged).

### School Master (TBLSTR)

**Purpose:** Register of schools/stores (store number STRNUM, name STRNAM). Read to
validate a single keyed school and to build the all-schools selection set. Staged
definition available (TBLSTR.pf).

### Teacher Master (STCMST)

**Purpose:** Register of teachers (teacher number, name parts STFNAM/STLNAM/STONAM,
school STCSTR, quit date STQDAT). Read to validate the teacher # and resolve the name.
Full layout: Unable to determine from source code (definition not staged).

### Course Unit (SGMCCU) and Course Unit Lookup (SGMCCUL1)

**Purpose:** Course unit master and its 8-character-name lookup; used to validate the
keyed course unit and, in batch, to resolve course unit name/description (SGUNUM,
SGUSNM, SGUDSC) and the course code (SGCNUM). Staged definitions available
(SGMCCU.pf, SGMCCUL1.lf).

### Course Code (SGMCCT)

**Purpose:** Register of course codes (SGCNUM) with base (SGBNUM), sub-base (SGBSBS),
category (SGBCAT), and name (SGCSNM). Read in batch for the summary rows. Staged
definition available (SGMCCT.pf).

### User Profile Preferences (MENUPRF)

**Purpose:** Maps the signed-in user profile to an internal user number (MENUSR); used
for the (largely commented-out) authority checks. Staged definition available
(MENUPRF.pf).

### System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text; read-only. Staged
definition available (MENUCTL.pf).

### Per-Run Work Files (WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2)

**Purpose:** Transient per-run storage. WRKDLC: selected schools. WRKDPT: selected
course units. WRKDBT: extracted class master set. WRKSSN: aggregated rows (keyed by
school/class/teacher) with 15 monthly active and 15 monthly dropout counts. WRKSSNL2:
logical view over WRKSSN used by the aggregation/print programs. Staged definitions:
WRKDLC.pf, WRKDPT.pf, WRKDBT.pf are staged in _SUBPROGRAMS (note: the staged WRKDBT
definition carries the header text "School Debtor Trx File" -- a shared multi-member
work file reused across modules; the record layout actually written into WRKDBT by
SST791 for this module is Unable to determine from source code). WRKSSN and WRKSSNL2
definitions are not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain next work-file member name (controller) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create work-file member (controller and batch driver) | Available (staged in _SUBPROGRAMS) |
| SST783 | Selection screen program | This module |
| MENU16 | Look up job queue name from control option (9322) | Available (staged in _SUBPROGRAMS; also in SST930 staging folder) |
| SBMJOB | Submit the batch job (CL command in controller) | IBM i command |
| MSGJOBQ | Message about the submitted job | Available (CTLSRC) |
| ZAPMBR | Zero a work-file member (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST784JQ | Batch job driver | This module |
| ADDLFMBR | Add logical-file member (batch driver) | Available (staged in _SUBPROGRAMS) |
| OPNQRYF | Create sorted query file over SGMCLS / WRKSSN (batch driver) | IBM i command |
| OVRPRTF | Override printer file layout (batch driver) | IBM i command |
| SST791 | Extract class master set into WRKDBT (batch driver) | Not found |
| SST784 | Monthly active/dropout aggregation (batch driver) | This module |
| SST785 | Report 1 print program | Not found |
| SST786 | Report 2 print program | Not found |
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full-name resolution | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATE10 | Current date with century (screen) | Available (CTLSRC) |
| DATGET | Retrieve system date | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion with century | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date century handling for run date | Available (CTLSRC, staged in _SUBPROGRAMS) |
| IDATE | Date validity check for run date | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check (COMMENTED OUT in this module) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Access Type | Availability |
|---|---|---|
| SGMCLS | Read (behind OPNQRYF date filter, batch) | Available (staged in _SUBPROGRAMS\SGMCLS.pf) |
| SSTMTML2 | Read (by class number, batch) | Available (staged in _SUBPROGRAMS\SSTMTML2.lf over SSTMTM.pf) |
| SGMCLJL1 | Read (by class number, batch) | Available (staged in _SUBPROGRAMS\SGMCLJL1.lf) |
| TBLSTR | Read | Available (staged in _SUBPROGRAMS\TBLSTR.pf) |
| STCMST | Read | Not found (definition not staged) |
| SGMCCU | Read (by course unit number, batch) | Available (staged in _SUBPROGRAMS\SGMCCU.pf) |
| SGMCCUL1 | Read | Available (staged in _SUBPROGRAMS\SGMCCUL1.lf) |
| SGMCCT | Read (by course code, batch) | Available (staged in _SUBPROGRAMS\SGMCCT.pf) |
| MENUPRF | Read | Available (staged in _SUBPROGRAMS\MENUPRF.pf) |
| MENUCTL | Read | Available (staged in _SUBPROGRAMS\MENUCTL.pf) |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS, .pf) |
| WRKDBT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS\WRKDBT.pf; shared multi-member file, see section 7 note) |
| WRKSSN / WRKSSNL2 | Read-write (per-run member) | Not found (definitions not staged) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup; internal user number 0 when the profile is unknown |
| Per-school authority | Intended check (SCHUAL file + SGM527) is present in source but commented out (240212 change); effective school scope for all-schools runs Unable to determine from source code |
| Single-school authority | Likewise commented out; only the existence check (TBLSTR) is active |
| Write authority | Screen program writes only to the per-run work files WRKDLC/WRKDPT; batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members; no error screen |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 20 elements, 60 characters
each, DSPF line 21 red).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school number not in School Master |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in course unit lookup |
| ERR,3 | "At least one report must be selected." / "Please use 'X' only" | No report checkbox marked 'X' |
| ERR,5 | "Invalid Run at Date entered." | Run at Date missing or invalid |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date in the future |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time zero with a date entered (and symmetric cases) |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range or before now |
| ERR,9 | "Commencement month start from must not be blank !" | From month blank |
| ERR,10 | "Commencement month must be in YYYYMM format." | SGM525 rejects From month |
| ERR,11 | "Month as at must not be blank !" | As At month blank |
| ERR,12 | "Month as at must be in YYYYMM format." | SGM525 rejects As At month |
| ERR,13 | "Month as at must be greater than commencement month." | As At <= From |
| ERR,14 | "Months difference must not be greater than 13 months." | As At - From > 12 |
| ERR,15 | "You are not authorised to access this school." | Declared, but its only use is in commented-out code (see BR-006) |
| ERR,16 | "Commencement month to must not be blank !" | To month blank |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From |
| ERR,19 | "Month as at must be >= commencement month to." | As At < To |
| ERR,20 | "Teacher # is not valid." | Teacher number not in Teacher Master |

The DAT506 year-range message is written by DAT506 itself into the error line, not from
this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| School authority check disabled | The per-school authority code (SCHUAL + SGM527) is commented out in this module; an all-schools run may cover schools the user should not see. The error "You are not authorised to access this school." is declared but unreachable in active code. | BR-004, BR-006 |
| Print programs not staged | SST785, SST786 and printer files SST785RP, SST785R2, SST786RP are not in staging; exact report columns and layout cannot be documented. | BR-019, BR-020 |
| Extraction program not staged | SST791 (class set extraction into WRKDBT) is not staged; how it honours the school/course/teacher work files in detail is not provable. | BR-017 |
| Work file definitions partially staged | WRKDLC/WRKDPT/WRKDBT definitions are staged, but the WRKDBT definition header ("School Debtor Trx File") suggests a shared multi-member file; the layout actually written by SST791 for this module and the WRKSSN/WRKSSNL2 layouts are inferred from field usage only. | BR-013, BR-017, BR-018 |
| Duplicate key in report 2 sort | The report 2 sorted view lists the course name key twice in the staged driver; the intended second key is probably the course unit name. Verify live behaviour. | BR-020 |
| 15-month fixed counting window | The aggregation stores exactly 15 monthly columns (1-15 active, 21-35 dropout); a period longer than 15 months cannot be represented even though validation allows up to 13 months plus as-at. | BR-018 |
| Hardcoded job name | The batch job always runs as RET_DRP regardless of report mix. | BR-015 |

---

## 12. Considerations for Modernisation

1. **Re-enable or remove the school authority check.** Either restore the SCHUAL/SGM527
   logic (and its error 15) so users only see their own schools, or explicitly
   document that all users may run all-schools reports.
2. **Recover or rebuild the print chain.** SST785, SST786, SST791, SST791's inputs, and
   the PRTF layouts must be located or rewritten before any migration can guarantee the
   same report output.
3. **Replace multi-member work files with per-job temp data** (or a single keyed file)
   to remove the MBRGET/ADDMBR/ZAPMBR lifecycle complexity.
4. **Fix the duplicate sort key** in the report 2 driver (SSNCSM listed twice).
5. **Replace the shared date utilities** (DATE10, DAT505, DAT506, DAT507, DATCHG,
   DATGET, SGM525, IDATE) with native IBM i date handling.
6. **Move the 15-month fixed count layout** to a repeating structure so any validated
   period length can be reported.

---

*End of SST783 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST783_Enrolment_Dropout_By_Comm_Month\SST783FM.DSPF*
*Business rules traced to local staged source: SST783CL.CLP, SST783.RPG, SST783FM.DSPF, SST784.RPG, SST784JQ.CLP*
*Document standard: Business View v2 | December 2026*
