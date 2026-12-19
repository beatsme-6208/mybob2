# Enrolment & Dropout By Active Mth
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Enrolment & Dropout By Active Mth module (SST787) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable
to determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

The module lets an authorised user select an active-month period (from / to month),
a school, a course unit, an optional teacher (with an include-inactive-teacher
flag), and up to two reports, and have the report job submitted to a background
print queue. Unlike the sibling "By Comm. Month" module, the report is bounded by
classes that were ACTIVE at any point in the period, and the dropout count for each
month is derived from terminations in the PREVIOUS month (with no dropout in the
first month).

**Staged source set:** SST787CL.CLP (CL controller), SST787.RPG (selection screen
program), SST787FM.DSPF (selection screen), SST788.RPG (batch aggregation program),
SST788JQ.CLP (batch job driver). The class-extraction program (SST791) and the print
programs (SST789, SST790) are not staged.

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

The Enrolment & Dropout By Active Mth module produces two report types covering
active (enrolment) and dropout students by active month:

| Report # | Name (as shown on screen) | Print driver(s) |
|---|---|---|
| 1 | Active & Dropout Count By Teacher | SST789 (printer files SST789RP + SST789R2) |
| 2 | Summary Of Active & Dropout By Teacher, Course | SST790 (printer file SST790RP) |

Selection model:

- School: a single school number may be keyed, or Cmd02 opens the multi-school
  selection program (SST632). When a single school is keyed, the user must be
  authorised for it. When blank, the label reads "(Blank = all authorised schools)"
  and the accepted selection writes every school the user is authorised for into the
  per-run school work file.
- Course Unit: a single course unit name may be keyed, or Cmd04 opens the
  multi-course unit selection program (SST633). When blank, the label reads
  "(Blank = all)" and every course unit in the lookup is written to the per-run
  course work file.
- Teacher #: optional. When entered, the teacher must exist; if no school was
  entered, the teacher's own school is used as the school. The Include Inactive
  Teacher flag (Y/N) controls whether teachers who have quit are counted, and must
  be 'Y' when a teacher number is entered.
- Active Month From / To: six-digit YYYYMM months; both must be entered (no
  default). There is no "as at" month in this module. The period may span at most
  a 12-month difference.
- Run at Date / Time: optional schedule date-time; when given, the report job is
  submitted to the print queue scheduled at that moment.

After the user accepts the selections (Cmd07), the controller (SST787CL) submits
the batch driver SST788JQ to the print job queue named in menu option 9322, under
job name SST788JQ. The batch driver filters the class master to classes that were
active during the period, extracts the class set (SST791, not staged), aggregates
monthly active and dropout counts per class and teacher (SST788), and prints the
selected reports.

| Property | Value |
|---|---|
| Module Name | Enrolment & Dropout By Active Mth |
| Primary Program | SST787 |
| Controller | SST787CL |
| Screen File | SST787FM (record format SCRN1) |
| Batch Driver | SST788JQ (submits to job queue from menu option 9322) |
| Batch Aggregation | SST788 |
| Batch Job Name | SST788JQ |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Enrolment/reporting
area). The exact menu option number was not confirmed from source code. No
SGM580/GETUSR authorization program call exists in the staged entry point (SST787CL);
access is enforced by the calling menu and IBM i object authority, plus the in-program
user-profile and school-authorization checks described in section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Enrolment & Dropout By Active Mth |
| 3 | Select the option; SST787CL obtains a work-file member name and opens the selection screen (SST787) |
| 4 | The screen resolves the signed-in user profile to an internal user number (MENUPRF) used for the school authorization checks |
| 5 | After Cmd07 (Accept Selections) with valid selections, the report job is submitted to the print queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST787-User-Stories.md.

- **US-001:** Select the active-month period, school, course unit, teacher, and reports
- **US-002:** Multi-select schools and course units
- **US-003:** See clear errors when my selections are invalid
- **US-004:** Submit the report job (immediately or scheduled)
- **US-005:** Receive the active & dropout reports by teacher and by course
- **US-006:** Know that only my authorised schools are processed
- **US-007:** Cancel my selection without side effects
- **US-008:** Batch run leaves no residue

---

## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST787CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school authorization checks (SGM527), and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST787CL.CLP (no RTVUSRPRF/SGM580/GETUSR statements); SST787.RPG lines 45-53
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a member name (MBRGET) and
creates members in the work files WRKDPT and WRKDLC, then overrides both files to that
member. The same member name is passed to the batch driver, which additionally creates
members in WRKDBT and WRKSSN plus a logical member over WRKSSN (WRKSSNL2). On cancel
(Cmd01 path), the controller zeroes the WRKDLC/WRKDPT members; on any exit, all file
overrides are removed. The batch driver zeroes all five of its members at the end.

Source: SST787CL.CLP lines 36-40, 83-86; SST788JQ.CLP lines 38-45, 99-104.

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens the school multi-selection program SST632; Cmd04
(Multi Course Unit) opens the course unit multi-selection program SST633. When either
returns "multi-selected" (flag 'Y'), the single school field is cleared and shown as
write-protected with the "Multi-selected" label (DSC,3); the selections are held by
those programs in the per-run work files. Unlike the sibling Dropout Report module,
the multi-select flags are NOT returned to the controller and are not passed to the
batch driver -- the batch works from the contents of the work files only.

Source: SST787.RPG lines 67-96 (Cmd02/Cmd04 handlers; MTRNUM/MCRSEU local flags;
SETON 22/24 write-protect; UNLCK WRKDPT); SST787CL.CLP line 42-45 (no MSTR/MCRSEU
parameters).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is entered (not multi-selected, not blank), it
must exist in the School Master (TBLSTR); the school name is then displayed. If it
does not exist, "School base selected does not exist." is shown and the field is
highlighted. When it exists, the user must also be authorised for the school: the
school authorization check SGM527 (internal user number + store number) returns 'Y'
(OK) or 'N' (not authorised); a rejection shows "You are not authorised to access
this school." and highlights the field. When no school is keyed, the name line shows
"(Blank = all authorised schools)" and the accepted selection writes every school the
user is authorised for (see BR-012). The per-store sales-team/staff check (SCHUAL
chain) that was part of the 240212 change is present in the source but commented out;
the SGM527 check itself is active.

Source: SST787.RPG subroutine CHKSTR lines 447-481 (WTRNUM IFEQ *ZEROS -> DSC,2 hint;
WTRNUM CHAIN TBLSTR, not found -> ERR,1, indicator 21; found -> name + CALL SGM527,
OUTCDA 'Y' -> OK, else ERR,15, indicator 21; lines 465-466 CHAIN SCHUAL commented).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit is entered (not multi-selected, not blank), it
must exist in the course unit lookup (SGMCCUL1 keyed by the 8-character course unit
name); the description is then displayed. If it does not exist, "Course unit selected
does not exist." is shown and the field is highlighted. When blank, the label reads
"(Blank = all)" and the accepted selection writes every course unit in the lookup.
Unlike the Dropout Report module, there is no course-code existence check on the
keyed unit.

Source: SST787.RPG subroutine CHKCRU lines 485-499 (WGUSNM CHAIN SGMCCUL1; not found
-> ERR,2, indicator 23; found -> WGUDSC = SGUDSC).

### BR-006: Teacher Number Is Optional, Must Exist, and Drives the School and the Inactive Flag

**Rule:** When a teacher number is entered, it must exist in the Teacher Master
(STCMST); otherwise "Teacher # is not valid." is shown and the field is highlighted.
When it exists, the teacher's full name is resolved (ARR004 from the first/last/other
name parts). If no school was entered, the teacher's own school (STCSTR) is used as
the school value. When a teacher number is entered, the Include Inactive Teacher flag
MUST be 'Y' -- "Include inactive tchr must be 'Y' if tchr# is entered." (see BR-009).
In batch, the teacher number restricts the counting to that teacher only (see BR-017).

Source: SST787.RPG lines 101-119 (WTCNUM CHAIN STCMST, not found -> ERR,20, indicator
29; found -> WTRNUM = STCSTR when WTRNUM is 0; CALL ARR004 -> WTCNAM).

### BR-007: Active Month From and To Are Mandatory and Validated

**Rule:** The Active Month From and Active Month To fields (YYYYMM) must not be
blank; they are NOT defaulted to the current month (the screen opens with both blank).
Each must be a valid calendar month (SGM525: "Commencement month must be in YYYYMM
format." / "Commencement month to must be in YYYYMM format.") and within the allowed
year range (DAT506: its own message). Failures highlight the corresponding field.

Source: SST787.RPG lines 121-197 (WFRYM IFEQ *ZERO -> ERR,9; DAT507 first-day
conversion; SGM525 -> ERR,10; DAT506; WTOYM IFEQ *ZERO -> ERR,16; SGM525 -> ERR,17;
DAT506); INIT subroutine lines 503-540 (no WFRYM/WTOYM defaulting).

### BR-008: Month To Must Be After Month From, and the Span Is Capped

**Rule:** The To month must be >= the From month ("Commencement month to must be
>=Commencement month from."). The difference between the two months (normalised for
year rollover by subtracting 88 whenever the raw difference exceeds 88) must not be
greater than 12; otherwise "Months difference must not be greater than 13 months."
is shown. The message text ("13 months") and the enforced limit (difference greater
than 12) are inconsistent -- the largest accepted difference is 12.

Source: SST787.RPG lines 199-213 (WTOYM IFLT WFRYM -> ERR,18; WMDIFF = WTOYM - WFRYM;
DOWGT 88: WMDIFF = WMDIFF - 88; WMDIFF IFGT 12 -> ERR,14).

### BR-009: Include Inactive Teacher Must Be Y/N, and Y When a Teacher Is Entered

**Rule:** The Include Inactive Teacher field accepts only 'Y' or 'N'; anything else
shows "Include inactive teacher flag must be 'Y' or 'N.'" If a teacher number IS
entered and the flag is 'N', "Include inactive tchr must be 'Y' if tchr# is
entered." is shown (an explicitly requested teacher is always included, so
excluding inactive teachers is meaningless in that case). When the flag is 'N',
batch counting skips class-teacher assignments to teachers who have a quit date in
the past (unless the teacher number was explicitly requested).

Source: SST787.RPG lines 216-228 (WTCNUM IFNE *ZERO AND WINACT ANDEQ 'N' -> ERR,22;
WINACT neither 'Y' nor 'N' -> ERR,21; indicator 26); SST788.RPG GETCLS/GETCL2 lines
219-224 / 269-274 (WINACT 'N' AND STQDAT > 0 AND STQDAT < SYSDAT -> assignment
skipped).

### BR-010: At Least One Report Must Be Selected

**Rule:** Report checkboxes 1 and 2 each accept only 'X' (selected) or blank. At
least one must be 'X'; otherwise "At least one report must be selected." is shown
and both boxes are highlighted (indicator 28). The declared message "Please use 'X'
only" (ERR,4) is not placed on the error line in the staged source.

Source: SST787.RPG lines 230-238 (WREP1 IFNE 'X' AND WREP2 ANDNE 'X' -> SETON 28,
ERROR = ERR,3); ERR array line 552.

### BR-011: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** The Run at Date (DD/MM/YYYY, 8-digit) and Run at Time (HH:MM:SS, 6-digit)
are both optional but must be given together. When given: the date must be a valid
system date (DAT505 century handling, IDATE format check, DAT506 year-range check)
and must not be later than the current system date; the time must be non-zero, within
00:00:00..23:59:59, with minutes and seconds not above 59; and if the date is today,
the time must not be earlier than the current system time.

Source: SST787.RPG lines 245-350 (run date/time validation block, tag SKIP,
indicators 31/32).

### BR-012: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** When all validations pass and the user presses Cmd07 (Accept Selections),
the program writes the selection set to the work files and returns "ACCEPT" to the
controller. School set into WRKDLC: the single keyed school (chain-update -- written
when the key is not already present); or, when no school is keyed, every school in
the School Master for which SGM527 (internal user + store) returns 'Y' is written --
the all-schools loop IS authority-filtered in this module. Course unit set into
WRKDPT: the single keyed course unit (resolved to its course unit number, with the
department/class fields zeroed); or, when blank, EVERY record of the course unit
lookup is written. When a multi-selection was made, the corresponding work file
already holds the set chosen in SST632/SST633 and is left untouched.

Source: SST787.RPG WRTDTA lines 367-443 (school branch 369-404: WTRNUM<>0 ->
chain/write; WTRNUM=0 -> SETLL/READ TBLSTR loop, CALL SGM527 per store, OUTCDA 'Y'
-> chain/write; course branch 408-442: WGUSNM<>blank -> single write; blank ->
SGMCCUL1 all-loop write); line 355-357 (KG -> EXSR WRTDTA, CANCOD 'ACCEPT').

### BR-013: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Pressing Cmd01 (Return) at any time sets the cancel code "CANCEL" and
returns to the controller, which zeroes the WRKDLC and WRKDPT members allocated for
the run, removes all file overrides, and ends without submitting any job.

Source: SST787.RPG lines 61-64 (*INKA -> CANCOD 'CANCEL', GOTO ENDPGM);
SST787CL.CLP lines 47-49, 83-86 (END1: ZAPMBR x2; END: DLTOVR *ALL).

### BR-014: The Batch Job Runs in a Named Job Queue from Menu Option 9322

**Rule:** The controller looks up menu control option 9322 (via MENU16) to obtain
the print job queue name, converts the months and teacher number to character form,
then submits SBMJOB CALL SST788JQ under job name SST788JQ. When a Run at Date/Time
was entered (run date non-zero), the job is scheduled with that date/time
(SCDDATE/SCDTIME); otherwise it is submitted immediately. A message is raised for
the job via MSGJOBQ with the job name 'SST788JQ'.

Source: SST787CL.CLP lines 55-59 (CHGVAR 9322, MENU16), 62-64 (conversions),
66-73 (schedule branch), 77-80 (SCREEN1 immediate branch), 73/80 (MSGJOBQ).

### BR-015: The Batch Class Filter Is "Class Active During the Period"

**Rule:** In batch, the driver builds the selection condition
`(SCLASD *LE <To date>) *AND (SCLAED *GE <From date>)` (To date = To month day 31,
From date = From month day 01) and opens the Class Master (SGMCLS) through a query
file on that condition. A class therefore qualifies when it actually started on or
before the end of the period AND has not ended before the start of the period -- i.e.
it was active at some point during the period. This differs from the sibling
"By Comm. Month" module, which requires the class to have STARTED inside the period.
The query view carries the class actual start date field (mapped SGMCLS/SCLASD).

Source: SST788JQ.CLP lines 55-58 (&FRDATE = FRYM*100+01, &TODATE = TOYM*100+31),
61-63 (&SELCON), 65-67 (OVRDBF SGMCLS, OPNQRYF QRYSLT MAPFLD).

### BR-016: Monthly Active and Dropout Counts per Class and Teacher

**Rule:** For each class in the extracted class set, the aggregation program counts,
for each month from the From month through the To month:

- **Active count:** a student record (from the student class movement file, read by
  class) is active in month N when the enrolment span (start date SSMCSD, end date
  SSMCED; a zero end date is treated as 99999999, i.e. still enrolled) overlaps the
  window day 1..day 31 of month N. Records where start equals end are skipped, as
  are records that start after the end of month N.
- **Dropout count (from the 2nd month of the period only):** the first month of the
  period has NO dropout count (by design, per the program header note "1st month: No
  dropout count (student trm in prev mth)"). From the 2nd month onwards, a student
  record counts as a dropout for month N when the class has not ended before month N
  (class actual end month + 1 >= month N), and the enrolment END date falls within
  day 1..day 31 of the PREVIOUS month (N-1). Records where start equals end are
  skipped, as are records that start after the end of month N.
- **Class-end special case:** when the student's end month equals the class's actual
  end month, only exit transactions 26 (TRM) and 25 (TFR) are counted as dropouts --
  other exit types are skipped. This implements the 28/04/06 change "Check for
  student Trm/Tfr out of the class for the last month (especially individual)".
- **Teacher attribution:** for each month with a non-zero count, the class-teacher
  assignment effective around the 15th of the counted month is resolved (current
  month for the active count, previous month for the dropout count); if no teacher
  is found, no row is written for that class/month at all.
- **Output row:** one row per school/class/teacher in the aggregation work file,
  with the active count placed in month column N (columns 1-15) and the dropout
  count in column N+20 (columns 21-35). The row carries the class start month and
  date, the course unit name/description, the course code fields (base number,
  sub-base, category, course name), and the teacher's school.

Source: SST788.RPG header note lines 20-24; main loop lines 80-185 (dropout pass
104-145 with N IFGE 2 gate, previous-month window, WSSNYM IFEQ WCLNYM / SMTXTX 26/25
special case; active pass 148-178); GETCLS lines 193-241, GETCL2 lines 245-291;
WRTSSN lines 295-343; MOVVAL lines 447-509; STREND lines 414-442; class-end
computation lines 84-92.

### BR-017: The Teacher Number Restricts Batch Counting to That Teacher

**Rule:** When a teacher number was entered on the screen, it is passed through the
controller and the batch driver to the aggregation program. In the teacher
attribution lookups (GETCLS for active months, GETCL2 for dropout months), an
assignment to any other teacher is ignored and only the assignment to the requested
teacher (SCJTCH = teacher number) is accepted -- the active-status and school-set
checks do not apply to an explicitly requested teacher. When no teacher number was
entered, the assignment's teacher must exist in the Teacher Master, must not be
skipped by the include-inactive-teacher rule (BR-009), and the teacher's school must
be in the school selection set (WRKDLC); otherwise the assignment is not accepted.

Source: SST788JQ.CLP lines 71, 76 (CALL SST791 PARM(&TCHN); CALL SST788 PARM(&FRYM
&TOYM &TCHN &INACT)); SST788.RPG GETCLS lines 205-231 and GETCL2 lines 257-281
(WTCHN IFNE 0 -> SCJTCH ANDEQ WTCHN -> SETON 52, LEAVE; else STCMST chain +
WINACT/STQDAT check + STCSTR CHAIN WRKDLC).

### BR-018: Report 1 Prints Active & Dropout Count By Teacher

**Rule:** When report 1 is selected, the batch driver creates a sorted view of the
aggregation work file ordered by school, teacher, class start month, course name,
course unit name, store, and class number; overrides the printer files SST789RP and
SST789R2 (180 lines, 12 CPI); and runs print program SST789 with the From and To
months. The exact layout is Unable to determine from source code (SST789 not staged).

Source: SST788JQ.CLP lines 78-87 (REP1 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNCMM)
(SSNCSM)(SSNUSM)(SSNSTR)(SSNCLN); OVRPRTF SST789RP/SST789R2; CALL SST789).

### BR-019: Report 2 Prints Summary Of Active & Dropout By Teacher, Course

**Rule:** When report 2 is selected, the batch driver creates a sorted view of the
aggregation work file ordered by school, teacher, course base number, and course
name (the course name key is listed TWICE in the staged driver -- the intended second
key is probably the course unit name), overrides the printer file SST790RP (180
lines, 12 CPI), and runs print program SST790 with the From and To months. The exact
layout is Unable to determine from source code (SST790 not staged).

Source: SST788JQ.CLP lines 90-97 (REP2 block: OPNQRYF KEYFLD(SSNSCT)(SSNTCH)(SSNBNM)
(SSNCSM)(SSNCSM); OVRPRTF SST790RP; CALL SST790).

### BR-020: Class Extraction Is Delegated to SST791 (Not Staged)

**Rule:** After the query view on the Class Master is open, the driver clears the
class work file (WRKDBT) and calls SST791 with the teacher number to extract the
class set, reading the school selection (WRKDLC) and course selection (WRKDPT) work
files (per the staged comment). The record layout of WRKDBT is proven by usage in
SST788: store (WTRNUM), class number (WCLNUM), class actual start date (WSMCSD),
class actual end date (WSMCED), course unit number (WITEMN). What SST791 writes for
an open-ended class end date is Unable to determine from source code (SST791 not
staged).

Source: SST788JQ.CLP lines 69-73 (comment "Extract Class master recs into WRKDBT
(Read WRKDLC,WRKDPT)", CLRPFM WRKDBT, CALL SST791 PARM(&TCHN), DLTOVR SGMCLS,
CLOF); SST788.RPG field usage (WSMCED line 84, WSMCSD line 318, WITEMN line 320,
WTRNUM line 314, WCLNUM lines 106/150).

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch driver, all file overrides are removed and the
members in WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, and WRKDPT are zeroed (ZAPMBR). Before
counting, any records already present in the WRKSSNL2 member are deleted so a
re-run starts clean.

Source: SST788JQ.CLP lines 99-104 (END: DLTOVR *ALL; ZAPMBR x5); SST788.RPG lines
59-64 (SETLL/READ/DELET loop over WRKSSNL2).

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: Enrolment and Dropout By Active Mth] --> B[SST787CL: obtain member name, create WRKDPT/WRKDLC members, override, call SST787]
    B --> C[SST787: resolve user number, default screen hints, open SCRN1]
    C --> D{User action}
    D -- Cmd01 Return --> E[Cancel: controller zeroes members, removes overrides, ends]
    D -- Cmd02 Multi School --> F[SST632 multi-school selection] --> C
    D -- Cmd04 Multi Course Unit --> G[SST633 multi-course selection] --> C
    D -- Enter or Cmd07 --> H{School exists and authorised, course unit exists, teacher valid?}
    H -- no --> I[Error line shown, field highlighted, redisplay] --> C
    H -- yes --> J{Months valid, ordered, span within 12, include-inactive flag valid?}
    J -- no --> I
    J -- yes --> K{At least one report marked X?}
    K -- no --> I
    K -- yes --> L{Run at date/time valid, not in future?}
    L -- no --> I
    L -- yes --> M[Write selections: schools to WRKDLC, course units to WRKDPT, return ACCEPT]
    M --> N[Controller: look up job queue via MENU16 option 9322]
    N --> O{Run at date entered?}
    O -- yes --> P[SBMJOB SST788JQ scheduled at given date/time]
    O -- no --> Q[SBMJOB SST788JQ immediately, job name SST788JQ]
    P --> R[SST788JQ: create batch members, OPNQRYF SGMCLS where class active during period]
    Q --> R
    R --> S[SST791: extract class set to WRKDBT using teacher, school and course sets]
    S --> T[SST788: per class per month count active and previous-month dropouts, attribute teacher, write WRKSSN]
    T --> U{Report 1 selected?}
    U -- yes --> V[Sort WRKSSN by school, teacher, class mth, course, unit, store, class; print SST789 via SST789RP/SST789R2]
    U -- no --> W{Report 2 selected?}
    V --> W
    W -- yes --> X[Sort WRKSSN by school, teacher, course base, course name; print SST790 via SST790RP]
    W -- no --> Y[Cleanup: remove overrides, zero all five work members]
    X --> Y
```

Narrative:

1. The user selects the module; the controller allocates per-run work-file members
   and opens the selection screen.
2. The user narrows the selection (school via Cmd02 or single value, course unit via
   Cmd04 or single value, optional teacher with include-inactive flag, active months
   From/To, report checkboxes, optional schedule date-time). Every Enter re-runs the
   full validation chain.
3. Cmd07 (Accept) writes the school set (single school, or all authorised schools)
   and the course set (single unit, or all units) to WRKDLC/WRKDPT and returns
   ACCEPT; the controller submits the batch driver to the print job queue
   (optionally scheduled).
4. In batch, the driver filters the class master to classes active during the
   period, extracts the class set (SST791), aggregates monthly active/dropout counts
   per class and teacher (SST788), prints the selected reports, and cleans up all
   members.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School Base (when single value) | Must exist in the School Master | "School base selected does not exist." |
| V-002 | SCRN1 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | SCRN1 | Course Unit (when single value) | Must exist in the course unit lookup | "Course unit selected does not exist." |
| V-004 | SCRN1 | Teacher # (when entered) | Must exist in the Teacher Master | "Teacher # is not valid." |
| V-005 | SCRN1 | Active Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-006 | SCRN1 | Active Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-007 | SCRN1 | Active Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | SCRN1 | Active Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-009 | SCRN1 | Active Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-010 | SCRN1 | Active Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | SCRN1 | Month To vs Month From | To must be >= From | "Commencement month to must be >=Commencement month from." |
| V-012 | SCRN1 | To - From | Normalised difference must not be greater than 12 | "Months difference must not be greater than 13 months." (text/behaviour mismatch) |
| V-013 | SCRN1 | Include Inactive Teacher | Must be 'Y' or 'N' | "Include inactive teacher flag must be 'Y' or 'N'." |
| V-014 | SCRN1 | Teacher # + Include Inactive | If a teacher # is entered, flag must be 'Y' | "Include inactive tchr must be 'Y' if tchr# is entered." |
| V-015 | SCRN1 | Report checkboxes | At least one must be 'X' | "At least one report must be selected." |
| V-016 | SCRN1 | Run at Date (when either given) | Valid date, allowed year range, not in future | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-017 | SCRN1 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now if date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### Class Master (SGMCLS)

**Purpose:** Register of classes. The batch filter uses the actual start date
(SCLASD <= To date) and actual end date (SCLAED >= From date) to select classes
active during the period; the extracted class set carries start/end dates into the
aggregation. Staged definition available (SGMCLS.pf).

### Student Class Movement (SSTMTML2)

**Purpose:** One record per student per class, with start date (SSMCSD), end date
(SSMCED; zero = still enrolled, treated as 99999999), entry transaction (SMTETX),
exit transaction (SMTXTX), and exit reason (SMTRSN). Read by class number in batch
for the active and dropout counting. Staged definition available (SSTMTML2.lf over
SSTMTM.pf).

### Class Teacher Assignment (SGMCLJL1)

**Purpose:** Records which teacher was assigned to a class and over what date range
(SCJSDT..SCJEDT), so each counted month is attributed to the teacher in charge
around the 15th of the month. Staged definition available (SGMCLJL1.lf).

### Teacher Master (STCMST)

**Purpose:** Register of teachers. Used for the keyed-teacher validation (screen),
name resolution (ARR004 from STFNAM/STLNAM/STONAM), the teacher's school (STCSTR)
for the school filter and auto-school-fill, and the quit date (STQDAT) for the
include-inactive-teacher rule. Definition not staged.

### School Master (TBLSTR)

**Purpose:** Register of schools/stores (STRNUM, STRNAM). Used for single-school
validation and the all-authorised-schools loop in WRTDTA. Staged definition
available (TBLSTR.pf).

### Course Unit / Course Unit Lookup (SGMCCU / SGMCCUL1)

**Purpose:** SGMCCUL1 (keyed by the 8-character course unit name) is used for
keyed-value validation and description on screen, and looped in WRTDTA for the
all-units selection set. SGMCCU (keyed by course unit number) is read in batch to
resolve the unit name (SGUSNM) and course code (SGCNUM) for the output rows. Staged
definitions available (SGMCCU.pf, SGMCCUL1.lf).

### Course Code (SGMCCT)

**Purpose:** Register of course codes; the course unit's code is read in batch to
resolve base number (SGBNUM), sub-base (SGBSBS), category (SGBCAT), and course name
(SGCSNM) for the output rows. Staged definition available (SGMCCT.pf).

### User Profile Preferences (MENUPRF)

**Purpose:** Maps the signed-in user profile to an internal user number (MENUSR)
used by the SGM527 school authorization checks. Staged definition available
(MENUPRF.pf).

### System Control (MENUCTL)

**Purpose:** Screen header (CTLCTR) and footer (CTLSCR) text; read-only. Staged
definition available (MENUCTL.pf).

### School Authorization (SCHUAL)

**Purpose:** Sales team/staff store-scope table (240212 change). The F-spec and
chain statements referencing it are COMMENTED OUT in the staged source; the
effective school scope is set by SGM527 alone. Staged definition available
(SCHUAL.pf).

### Per-Run Work Files (WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2)

**Purpose:** Transient per-run storage. WRKDLC: selected (or all-authorised)
schools. WRKDPT: selected (or all) course units (fields in use: ASNUM unit number,
IDEPT, ISDEPT, ICLAS, ISCLAS). WRKDBT: extracted class set (store WTRNUM, class
number WCLNUM, class start date WSMCSD, class end date WSMCED, course unit number
WITEMN; the 08/06/2011 change added a StudentType field). WRKSSN: one aggregation
row per school/class/teacher with 15 active-month columns (SSN001-SSN015) and 15
dropout-month columns (SSN021-SSN035). WRKSSNL2: logical view over WRKSSN used for
read/write in batch. Staged definitions: WRKDLC.pf, WRKDPT.pf, WRKDBT.pf are staged
in _SUBPROGRAMS (the staged WRKDBT definition carries the header text "School
Debtor Trx File" -- a shared multi-member work file reused across modules). WRKSSN
and WRKSSNL2 are not staged.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Obtain next work-file member name (controller) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Create work-file member (controller and batch driver) | Available (staged in _SUBPROGRAMS) |
| ADDLFMBR | Add logical work-file member (batch driver) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Zero a work-file member (cleanup) | Available (staged in _SUBPROGRAMS) |
| SST787 | Selection screen program | This module |
| MENU16 | Look up job queue name from control option (9322) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Message about the submitted job | Available (staged in _SUBPROGRAMS) |
| SST632 | Multi-school selection (Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course unit selection (Cmd04) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Calendar month validation (YYYYMM) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation (writes own message) | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD/DMY) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Current date with century (screen) | Available (staged in _SUBPROGRAMS) |
| DATGET | Retrieve system date (screen) | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion with century (screen) | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date century handling for run date (screen) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date validity check for run date (screen) | Available (staged in _SUBPROGRAMS) |
| SGM527 | School access authority check (screen, active) | Available (staged in _SUBPROGRAMS) |
| ARR004 | Teacher full name (screen) | Available (staged in _SUBPROGRAMS) |
| DAT508 | Current date with century (batch) | Available (staged in _SUBPROGRAMS) |
| SST788JQ | Batch job driver | This module |
| SST788 | Monthly active/dropout aggregation (batch driver) | This module |
| SST791 | Class extraction (batch driver) | Not found |
| SST789 | Report 1 print program | Not found |
| SST790 | Report 2 print program | Not found |

IBM i commands used (not programs): CHGVAR, MONMSG, SBMJOB, OVRDBF, CLRPFM,
OPNQRYF, OVRPRTF, CLOF, DLTOVR, GOTO/CMDLBL.

### Database Files Used

| File | Access Type | Availability |
|---|---|---|
| TBLSTR | Read (screen: validate + all-schools loop) | Available (staged in _SUBPROGRAMS\TBLSTR.pf) |
| SGMCCUL1 | Read (screen: validate + all-units loop) | Available (staged in _SUBPROGRAMS\SGMCCUL1.lf) |
| STCMST | Read (screen: teacher validate + name; batch: attribution + quit date) | Not found (definition not staged) |
| MENUPRF | Read | Available (staged in _SUBPROGRAMS\MENUPRF.pf) |
| MENUCTL | Read | Available (staged in _SUBPROGRAMS\MENUCTL.pf) |
| SCHUAL | (commented-out use) | Available (staged in _SUBPROGRAMS\SCHUAL.pf) |
| SGMCLS | Read (batch: OPNQRYF active-during-period filter) | Available (staged in _SUBPROGRAMS\SGMCLS.pf) |
| SSTMTML2 | Read (by class, batch) | Available (staged in _SUBPROGRAMS\SSTMTML2.lf over SSTMTM.pf) |
| SGMCLJL1 | Read (by class, batch) | Available (staged in _SUBPROGRAMS\SGMCLJL1.lf; base SGMCLJ not staged) |
| SGMCCU | Read (batch) | Available (staged in _SUBPROGRAMS\SGMCCU.pf) |
| SGMCCT | Read (batch) | Available (staged in _SUBPROGRAMS\SGMCCT.pf) |
| WRKDLC / WRKDPT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS, .pf) |
| WRKDBT | Read-write (per-run member) | Available (staged in _SUBPROGRAMS\WRKDBT.pf; shared multi-member file) |
| WRKSSN | Read-write (per-run member) | Not found (definition not staged) |
| WRKSSNL2 | Read-write (per-run member, logical) | Not found (definition not staged) |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows ERR,15. Active in this module (the sales-team/staff SCHUAL chain from the same 240212 change is commented out) |
| All-schools authority | In WRTDTA, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | Teacher assignments are accepted only when the teacher's school is in the WRKDLC school set (or the teacher was explicitly requested) |
| Write authority | Screen program writes only to the per-run work files WRKDLC/WRKDPT; batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members; no error screen |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, declared 25 elements,
60 characters each, DSPF line 21 red; 22 texts defined in the staged source).

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school number not in School Master |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in course unit lookup |
| ERR,3 | "At least one report must be selected." | No report checkbox marked 'X' |
| ERR,4 | "Please use 'X' only" | Declared but never placed on the error line in the staged source |
| ERR,5 | "Invalid Run at Date entered." | Run at Date missing or invalid |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date in the future |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time zero with a date entered |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range or before now |
| ERR,9 | "Commencement month start from must not be blank !" | From month blank |
| ERR,10 | "Commencement month must be in YYYYMM format." | SGM525 rejects From month |
| ERR,11 | "Month as at must not be blank !" | Declared only; the screen has no As At month field (vestigial) |
| ERR,12 | "Month as at must be in YYYYMM format." | Declared only; vestigial |
| ERR,13 | "Month as at must be greater than commencement month." | Declared only; vestigial |
| ERR,14 | "Months difference must not be greater than 13 months." | Normalised (To - From) > 12 (text/behaviour mismatch) |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school |
| ERR,16 | "Commencement month to must not be blank !" | To month blank |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From |
| ERR,19 | "Month as at must be >= commencement month to." | Declared only; vestigial |
| ERR,20 | "Teacher # is not valid." | Teacher not in STCMST |
| ERR,21 | "Include inactive teacher flag must be 'Y' or 'N'." | Flag not 'Y' or 'N' |
| ERR,22 | "Include inactive tchr must be 'Y' if tchr# is entered." | Teacher number entered with flag 'N' |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields). Title:
TTL,1 "Enrolment & Dropout By Teacher". The DAT506 year-range message is written by
DAT506 itself into the error line, not from this table.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Print programs not staged | SST789, SST790 and printer files SST789RP/SST789R2/SST790RP are not in staging; exact report columns and layout cannot be documented. | BR-018, BR-019 |
| Extraction program not staged | SST791 is not staged; the exact WRKDBT population rules (including what end date is written for an open-ended class) are not provable. | BR-020 |
| Open-ended class dropout behaviour | The dropout gate requires the class end month + 1 to be >= the counted month; what the extractor writes for a class that never ended determines whether such classes ever produce dropout counts. | BR-016, BR-020 |
| Message/behaviour mismatch | ERR,14 reads "13 months" while the enforced span limit is a difference greater than 12. | BR-008 |
| Duplicate sort key | The report 2 OPNQRYF lists the course name key twice; the intended second key is probably the course unit name. | BR-019 |
| Vestigial error messages | ERR,4/11/12/13/19 are declared but never used (the As At messages are leftovers from the sibling "By Comm. Month" module, which HAS an As At month). | BR-010, section 10 |
| Work file definitions partially staged | WRKSSN/WRKSSNL2 layouts are inferred from usage only; WRKDBT is a shared multi-member file whose staged definition is titled "School Debtor Trx File". | BR-016, BR-020 |
| Hardcoded job name | The batch job always runs as SST788JQ regardless of report mix. | BR-014 |
| Redundant job-queue lookup in batch | The batch driver re-resolves the job queue (MENU16 9322) although the job is already running in that queue; the result is not used. | BR-014 |
| First month has no dropout count | By design the From month shows 0 dropouts; a period starting mid-year cannot show dropouts that occurred in the month before the period. | BR-016 |

---

## 12. Considerations for Modernisation

1. **Recover or rebuild the print chain.** SST791, SST789, SST790 and their printer
   files must be located or rewritten before any migration can guarantee the same
   report output.
2. **Document the WRKDBT contract.** The extractor (SST791) and the aggregator
   (SST788) share an implicit layout (WTRNUM/WCLNUM/WSMCSD/WSMCED/WITEMN plus the
   2011 StudentType field); make it explicit.
3. **Replace multi-member work files with per-job temp data** to remove the
   MBRGET/ADDMBR/ADDLFMBR/ZAPMBR lifecycle complexity.
4. **Fix the message/behaviour mismatch** in the month-span validation ("13 months"
   vs enforced difference of 12) and remove the vestigial As At error texts.
5. **Replace the shared date utilities** (DATE10, DAT505, DAT506, DAT507, DAT508,
   DATCHG, DATGET, SGM525, IDATE) with native IBM i date handling.
6. **Reconcile the two span idioms** (12-month difference cap here; As At-based cap
   in the sibling module) if the reports are to be merged.
7. **Consider re-enabling the sales-team/staff (SCHUAL) scope check** if store-level
   compliance scoping beyond SGM527 is required.

---

*End of SST787 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST787_Enrolment_Dropout_By_Active_Mth\SST787FM.DSPF*
*Business rules traced to local staged source: SST787CL.CLP, SST787.RPG, SST787FM.DSPF, SST788.RPG, SST788JQ.CLP*
*Document standard: Business View v2 | December 2026*
