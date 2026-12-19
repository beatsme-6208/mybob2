# Retention To Extension By End Mth
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Retention To Extension By End Mth module (SST820) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable
to determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

The module lets an authorised user select a class-actual-end-month period (from / to
month, YYYYMM; the To month opens defaulted to the current month), a school, a
course unit, an optional teacher, and at least one of two reports, and have the
report job submitted to a background print queue. The batch covers classes whose
ACTUAL END date falls within the selected period (the "end month" view of the
retention-to-extension report family; this module was modified from SST777 on
09/01/2007). The class extraction (SST781) and the aggregation (SST778) are shared
programs of the SST777 family and are not staged, so the counting detail itself is
not documentable from the staged source.

**Staged source set:** SST820CL.CLP (CL controller), SST820.RPG (selection screen
program), SST820FM.DSPF (selection screen), SST821JQ.CLP (batch job driver). The
batch programs SST781 (class extraction), SST778 (aggregation), SST822 (report 1
print), SST782 (report 2 part 1 print), and SST823 (report 2 part 2 print) are not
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

The Retention To Extension By End Mth module produces two report types covering
classes that ended within the selected period, by school base and teacher:

| Report # | Name (as shown on screen) | Print driver(s) |
|---|---|---|
| 1 | 1. Details report | SST822 (not staged) |
| 2 | 2. Summary report by School Base, Teacher | SST782 + SST823 (not staged) |

Selection model:

- School: a single school number may be keyed, or Cmd02 opens the multi-school
  selection program (SST632). When a single school is keyed, the user must be
  authorised for it. When blank, the label reads "(Blank = all authorised schools)"
  and the accepted selection writes every school the user is authorised for into the
  per-run school work file.
- Course Unit: a single course unit name may be keyed, or Cmd04 opens the
  multi-course (code) selection program (SST633). When blank, the label reads
  "(Blank = all)" and every course unit in the lookup is written to the per-run
  course work file.
- Teacher #: optional. When entered, the teacher must exist in the teacher master.
- Class Actual End Month From: six-digit YYYYMM; must be entered (no default).
- Class Actual End Month To: six-digit YYYYMM; opens defaulted to the current month
  (the only defaulted field of the period).
- Reports: at least one of the two report boxes must be marked 'X'; both may be
  marked.
- Run at Date / Time: optional schedule date-time; when given, the report job is
  submitted to the print queue scheduled at that moment.

After the user accepts the selections (Cmd07), the controller (SST820CL) submits
the batch driver SST821JQ to the print job queue named in menu option 8228, under
job name SST821JQ. The batch driver filters the class master to classes whose
actual end date falls within the period, clears and extracts the class/student work
sets (SST781, not staged), runs the shared aggregation (SST778, not staged), prints
the selected report(s), and cleans up all per-run members.

| Property | Value |
|---|---|
| Module Name | Retention To Extension By End Mth |
| Primary Program | SST820 |
| Controller | SST820CL |
| Screen File | SST820FM (record format SCRN1) |
| Batch Driver | SST821JQ (submits to job queue from menu option 8228) |
| Batch Extraction / Aggregation | SST781 / SST778 (shared SST777-family programs, not staged) |
| Batch Job Name | SST821JQ |
| Screen Title (as set by program) | Retention to Extension Course By End Mth |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Enrolment/reporting
area). The exact menu option number was not confirmed from source code. No
SGM580/GETUSR authorization program call exists in the staged entry point (SST820CL);
access is enforced by the calling menu and IBM i object authority, plus the in-program
user-profile and school-authorization checks described in section 9. (Control option
8228 referenced in the staged CLPs is the print-job-queue option, not the menu
access option.)

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Retention To Extension By End Mth |
| 3 | Select the option; SST820CL obtains a work-file member name and opens the selection screen (SST820) |
| 4 | The screen resolves the signed-in user profile to an internal user number (MENUPRF) used for the school authorization checks |
| 5 | After Cmd07 (Accept Selections) with valid selections, the report job is submitted to the print queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST820-User-Stories.md.

- **US-001:** Select the class end-month period, school, course unit, teacher, and reports
- **US-002:** Multi-select schools and course units
- **US-003:** See clear errors when my selections are invalid
- **US-004:** Submit the report job (immediately or scheduled)
- **US-005:** Receive the details and summary reports by school base and teacher
- **US-006:** Know that only my authorised schools are processed
- **US-007:** Cancel my selection without side effects
- **US-008:** Batch run leaves no residue

---

## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST820CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object
authority. The screen program resolves the signed-in user profile to an internal
user number (MENUPRF) used for the school authorization checks (SGM527), and reads
the system control record (MENUCTL) for the screen header/footer.

Source: SST820CL.CLP (no SGM580/GETUSR statements); SST820.RPG lines 44-50
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a unique member name
(MBRGET) and adds that member to the school-selection work file (WRKDLC) and the
course-selection work file (WRKDPT), then overrides both files to that member for
the rest of the interactive session and the batch run. The same member name is
passed to the batch job.

Source: SST820CL.CLP lines 33-37 (MBRGET, ADDMBR WRKDPT/WRKDLC, OVRDBF x2).

### BR-003: Multi-School and Multi-Course Selection Are Supported

**Rule:** Cmd02 (Multi School) opens SST632 and Cmd04 (Multi Course Code) opens
SST633. When a multi-selection is returned, the corresponding single-entry field is
zeroed (school) or left blank (course unit), write-protected, and labelled
"Multi-selected"; when nothing was selected the field shows the default hint
"(Blank = all authorised schools)" / "(Blank = all)".

Source: SST820.RPG lines 66-80 (Cmd02 -> SST632, indicator 22, DSC,2/DSC,3),
lines 82-95 (Cmd04 -> SST633, indicator 24, DSC,1/DSC,3, UNLCK WRKDPT).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is keyed, it must exist in the school master
(TBLSTR) and the user must be authorised for it (SGM527 check on the internal user
number and the store). Failure to exist shows "School Base selected does not
exist."; failure of authorization shows "You are not authorised to access this
school."

Source: SST820.RPG CHKSTR lines 418-452 (CHAINTBLSTR -> ERR,1; active SGM527 call
lines 438-442 with OUTCDA gate line 443; ERR,15 lines 444-449).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit name is keyed, it must exist in the course unit
lookup (SGMCCUL1); on success the unit description is displayed. Failure shows
"Course unit selected does not exist."

Source: SST820.RPG CHKCRU lines 456-470 (CHAIN SGMCCUL1 -> ERR,2; SGUDSC displayed).

### BR-006: Teacher Number Is Optional and Must Exist

**Rule:** The teacher number is optional. When entered, the teacher must exist in
the teacher master (STCMST); the teacher's full name (ARR004) is displayed. When
entered, the teacher number is passed to the batch (the extraction program SST781
receives it; the counting effect is Unable to determine from source code, SST781 not
staged). There is no include-inactive-teacher flag in this module.

Source: SST820.RPG lines 100-115 (CHAIN STCMST -> ERR,16; ARR004 name resolution);
SST820CL.CLP lines 39-40 (teacher parameter to SST820); SST821JQ.CLP line 77
(CALL SST781 PARM(&TCHN)).

### BR-007: Class Actual End Month From Is Mandatory; To Defaults to the Current Month

**Rule:** The From month must be entered (the screen opens with it blank). The To
month is NOT defaulted to blank: on open it is set to the current month (system
date / 100). Each entered month must be a valid YYYYMM calendar month (SGM525) and
within the allowed year range (DAT506, which supplies its own message).

Source: SST820.RPG INIT lines 474-512 (line 510: SYSDAT DIV 100 WTOYM); From
validation lines 117-154 (ERR,9, SGM525 -> ERR,10, DAT506); To validation lines
156-193 (ERR,11, SGM525 -> ERR,12, DAT506).

### BR-008: End Month To Must Be Greater Than or Equal to End Month From

**Rule:** The To month must not precede the From month. There is NO maximum-span
check in this module (the "12 months" message is declared but never used).

Source: SST820.RPG lines 195-199 (WTOYM < WFRYM -> ERR,13, indicators 25/26);
ERR,14 declared (line 535) but no active statement references it.

### BR-009: At Least One Report Must Be Selected

**Rule:** The user must mark at least one of the two report boxes ('X'); both may be
marked. Neither marked shows "At least one report must be selected." and highlights
both boxes. The flags are returned to the controller and passed to the batch driver,
which guards each print section with its flag.

Source: SST820.RPG lines 202-210 (WREP1/WREP2 test, ERR,3, indicators 27/28);
SST820CL.CLP lines 39-40, 64-65; SST821JQ.CLP lines 85, 98 (IF &REP1 = 'X' / IF
&REP2 = 'X').

### BR-010: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** Run at Date and Run at Time are optional together. When either is given:
the date must be a valid date within the allowed year range and not later than the
current date; the time must be non-zero, within 00:00:00 to 23:59:59, and not before
the current time when the date is today.

Source: SST820.RPG lines 217-323 (skip when both zero; ERR,5/6 date; ERR,7/8 time;
QTIME comparison lines 314-321).

### BR-011: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** On Cmd07 (Accept), the screen writes the effective selections: the school
set to WRKDLC (the single keyed school, or every school in the school master for
which SGM527 authorizes the user when the field is blank), and the course-unit set
to WRKDPT (the single keyed unit, or every unit in the lookup when the field is
blank). When a multi-selection was made, the corresponding work file is left to the
multi-select program (the screen does not rewrite it).

Source: SST820.RPG WRTDTA lines 339-414 (single school 343-350; all-authorised loop
352-373 with active SGM527 lines 359-363 and gate line 364; single unit 381-393;
full register 395-411).

### BR-012: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Cmd01 (Return) returns the cancel code to the controller; the controller
zeros the per-run WRKDLC and WRKDPT members and removes all file overrides. No
report job is submitted.

Source: SST820.RPG lines 60-63 ('CANCEL  '); SST820CL.CLP lines 42-44 (GOTO END1),
lines 78-80 (ZAPMBR WRKDLC/WRKDPT, DLTOVR *ALL).

### BR-013: The Batch Job Runs Under Job Name SST821JQ in the Job Queue from Menu Option 8228

**Rule:** On accept, the controller resolves the print job queue name from control
option 8228 (MENU16) and submits SST821JQ with the month/teacher/report/member
parameters as job SST821JQ -- immediately, or scheduled at the run-at date/time
when given -- and then posts the job message 'SST821JQ' (MSGJOBQ).

Source: SST820CL.CLP lines 50-54 (MENU16 8228), lines 61-68 (scheduled SBMJOB,
MSGJOBQ 'SST821JQ'), lines 72-75 (immediate SBMJOB JOB(SST821JQ), MSGJOBQ
'SST821JQ').

### BR-014: The Batch Class Filter Is "Class Actual End Date Within the Period"

**Rule:** The batch driver builds a query view over the class master (SGMCLS)
restricted to classes whose actual END date (SCLAED) falls between day 01 of the
From month and day 31 of the To month. This is the module's period bound: classes
are included because they ENDED in the period.

Source: SST821JQ.CLP lines 58-61 (FRDATE = From*100+01, ENDATE = To*100+31),
lines 64-66 (SELCON on SCLAED), lines 68-70 (OVRDBF SGMCLS, OPNQRYF QRYSLT,
MAPFLD SCLASD).

### BR-015: Class and Student Extraction Is Delegated to SST781 (Not Staged)

**Rule:** Before aggregation, the driver clears the class work files (WRKDBT,
WRKDBA, WRKSSN) and calls SST781 with the teacher number. Per the staged comment,
SST781 reads the per-run school set (WRKDLC) and course set (WRKDPT) and the
OPNQRYF view of the class master, and populates the extraction work files. The
student-level extraction rows follow the staged WRKDBT layout (store, class,
teacher, student number, course base, item from/to months, course unit). The exact
population rules and the contents of the companion work files (WRKDBA, WRKPST,
WRKSCN, WRKEAN) are Unable to determine from source code (SST781 not staged).

Source: SST821JQ.CLP lines 74-77 (CLRPFM WRKDBT/WRKDBA/WRKSSN, CALL SST781
PARM(&TCHN)); 01_SOURCE_FILE\_SUBPROGRAMS\WRKDBT.pf (staged layout "School Debtor
Trx File").

### BR-016: Aggregation Is Delegated to SST778 (Not Staged)

**Rule:** After extraction, the driver calls SST778 (no parameters) to perform the
retention-to-extension aggregation into the per-run WRKSSN member (rows carry the
SSN* fields used as the report sort keys). The counting logic itself is Unable to
determine from source code (SST778 not staged; it is the shared SST777-family
aggregation).

Source: SST821JQ.CLP line 80 (CALL SST778); SST820CL.CLP line 5 (header note:
"modify from SST777").

### BR-017: Report 1 (Details) Prints the Detail Rows

**Rule:** When report 1 is marked, the driver builds a sorted query view over the
aggregation file by school (SSNSCT), teacher (SSNTCH), class commencement month
(SSNCMM), course unit name (SSNUSM), store (SSNSTR), and class (SSNCLN), and calls
the detail print program SST822, passing the From and To months. The physical
printer file and layout: Unable to determine from source code (SST822 and its
printer file are not staged; the staged driver contains no OVRPRTF statements).

Source: SST821JQ.CLP lines 85-93 (IF &REP1 = 'X': OPNQRYF WRKSSN keys, OPNID
WRKSSN1, CALL SST822 PARM(&FRYM &TOYM)); no OVRPRTF in staged driver.

### BR-018: Report 2 (Summary by School Base, Teacher) Prints in Two Parts

**Rule:** When report 2 is marked, the driver: re-clears the class work file
(WRKDBT), creates and overrides the logical members WRKDBTL3 (over WRKDBT),
WRKPSTL1 (over WRKPST), WRKSCNL1 (over WRKSCN), WRKEANL4 (over WRKEAN); builds a
sorted query view over the aggregation file by school, teacher, class commencement
month, course number (SSNCNM), course unit name, store, and class (OPNID WRKSSN2)
and calls SST782 (no parameters); then builds a second sorted query view over the
class work file WRKDBT by course base (WGBNUM), teacher (WCJTCH), item from month
(WFYYMM), item to month (WTYYMM), course unit (WITEMN), store (WTRNUM), class
(WCLNUM), and student number (WSNUMB) (OPNID WRKDBT2) and calls SST823, passing
the From and To months. The physical printer files and layouts: Unable to determine
from source code (SST782/SST823 and their printer files are not staged).

Source: SST821JQ.CLP lines 98-122 (IF &REP2 = 'X': CLRPFM WRKDBT; ADDLFMBR/OVRDBF
x4; OPNQRYF WRKSSN -> WRKSSN2 + CALL SST782; OVRDBF WRKDBT SHARE(*YES); OPNQRYF
WRKDBT -> WRKDBT2 + CALL SST823 PARM(&FRYM &TOYM)).

### BR-019: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch job the driver removes all overrides and zeros
the per-run members: WRKSSN, WRKDBTL3, WRKDBT, WRKPSTL1, WRKPST, WRKEANL4, WRKEAN,
WRKDBA, WRKDLC, WRKDPT, WRKSCNL1, and WRKSCN.

Source: SST821JQ.CLP lines 124-136 (DLTOVR *ALL; ZAPMBR x12).

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Selection screen opens, SST820] --> B[Cmd key or Cmd07?]
    B -->|Cmd01 Return| Z1[Return cancel code, controller zeroes members]
    B -->|Cmd02 Multi School| C1[Open SST632, field write-protected]
    B -->|Cmd04 Multi Course| C2[Open SST633, field write-protected]
    B -->|Cmd07 Accept| D[Validate selections]
    C1 --> B
    C2 --> B
    D -->|invalid| E[Show error, highlight field, re-prompt]
    E --> B
    D -->|valid| F[Write school set to WRKDLC and course set to WRKDPT]
    F --> G[Return accept code plus report flags to controller SST820CL]
    G --> H[Resolve print job queue, menu option 8228]
    H --> I[SBMJOB SST821JQ as job SST821JQ, immediate or scheduled]
    I --> J[Post job message SST821JQ]
    I --> K[Batch driver SST821JQ starts]
    K --> L[Create and override per-run members WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN]
    L --> M[OPNQRYF over SGMCLS: class actual end date within period]
    M --> N[Clear WRKDBT, WRKDBA, WRKSSN; call SST781 to extract class and student sets]
    N --> O[Call SST778 to aggregate into WRKSSN]
    O --> P{Report 1 marked X?}
    P -- yes --> Q[Build detail view WRKSSN1, call SST822, pass From and To months]
    P -- no --> S{Report 2 marked X?}
    Q --> S
    S -- yes --> R[Create logical members, build views WRKSSN2 and WRKDBT2, call SST782 then SST823]
    S -- no --> U[Remove overrides, zero all twelve per-run members]
    R --> U
```

---

## 6. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (when single value) | Must exist in the School Master (TBLSTR) | "School Base selected does not exist." |
| V-002 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-005 | Class Actual End Month From | Must not be blank | "Class actual end month from must not be blank !" |
| V-006 | Class Actual End Month From | Valid YYYYMM calendar month (SGM525) | "Class actul end month from must be in YYYYMM format." |
| V-007 | Class Actual End Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Class Actual End Month To (defaults to current month) | Must not be blank | "Class actual end month to must not be blank !" |
| V-009 | Class Actual End Month To | Valid YYYYMM calendar month (SGM525) | "Class actual end month to must be in YYYYMM format." |
| V-010 | Class Actual End Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | End Month To vs End Month From | To must be >= From (no span cap in this module) | "Actual end month to must be >=Actual end month from." |
| V-012 | Report boxes | At least one must be 'X' | "At least one report must be selected." |
| V-013 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-014 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### Class Master (SGMCLS)
Holds classes with their actual commencement date (SCLASD) and actual end date
(SCLAED). Used by the batch driver's OPNQRYF filter to select classes whose actual
end date falls within the period. Definition staged.

### School Master (TBLSTR)
Schools with names. Used for single-school validation and the all-authorised-schools
loop. Definition staged.

### Course Unit Lookup (SGMCCUL1)
Course units keyed by 8-character unit name, with description. Used for screen
validation and the all-units write. Definition staged.

### Teacher Master (STCMST)
Teachers with names. Used for screen validation/name. Definition NOT staged (fields
inferred from usage: STFNAM/STLNAM/STONAM).

### User Profile Preferences (MENUPRF)
Maps the signed-in user profile to an internal user number (0 when unknown), used
by the SGM527 authorization checks. Definition staged.

### System Control (MENUCTL)
Screen header/footer text. Read-only. Definition staged.

### School Authorization (SCHUAL)
Definition staged, but its F-spec and chain statements in the staged source are
commented out (280212 change); the effective school scope is set by SGM527 alone.

### Per-Run Work Files (WRKDLC, WRKDPT, WRKDBT, WRKDBA, WRKSSN, WRKPST, WRKSCN, WRKEAN)
Multi-member work files carrying the per-run selections (WRKDLC/WRKDPT), the
class/student extraction (WRKDBT, WRKDBA), the aggregation rows (WRKSSN), and two
further sets (WRKPST, WRKSCN, WRKEAN) whose purpose is Unable to determine from
source code (produced/consumed by the not-staged SST781/SST778). Four logical
members (WRKDBTL3, WRKPSTL1, WRKSCNL1, WRKEANL4) and three query views
(WRKSSN1, WRKSSN2, WRKDBT2) are created by the driver for the print programs. Only
WRKDLC, WRKDPT, and WRKDBT definitions are staged (WRKDBT is a shared multi-member
file whose staged layout is exactly the student-level layout used in this module).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST820CL | Work-file member name | Staged |
| ADDMBR | SST820CL, SST821JQ | Create work-file members | Staged |
| ADDLFMBR | SST821JQ | Create logical work-file members | Staged |
| ZAPMBR | SST820CL, SST821JQ | Zero work-file members (cleanup) | Staged |
| MENU16 | SST820CL, SST821JQ | Resolve print job queue (option 8228) | Staged |
| MSGJOBQ | SST820CL | Job message 'SST821JQ' | Staged |
| SST632 | SST820 (Cmd02) | Multi-school selection | Staged |
| SST633 | SST820 (Cmd04) | Multi-course selection | Staged |
| SGM527 | SST820 (CHKSTR + WRTDTA) | School access authority (active) | Staged |
| SGM525 | SST820 | Calendar month validation | Staged |
| DAT505 | SST820 | Run-at date century handling | Staged |
| DAT506 | SST820 | Year-range validation (own message) | Staged |
| DAT507 | SST820 | Date format conversion | Staged |
| DATE10 | SST820 (INIT) | Current date with century | Staged |
| DATGET | SST820 (INIT) | Retrieve system date | Staged |
| DATCHG | SST820 (INIT) | Date conversion with century | Staged |
| IDATE | SST820 | Run-at date validity | Staged |
| ARR004 | SST820 | Teacher full name | Staged |
| SST781 | SST821JQ | Class/student extraction (shared SST777 family) | Not found (not staged) |
| SST778 | SST821JQ | Aggregation (shared SST777 family) | Not found (not staged) |
| SST822 | SST821JQ | Report 1 (details) print program | Not found (not staged) |
| SST782 | SST821JQ | Report 2 part 1 print program | Not found (not staged) |
| SST823 | SST821JQ | Report 2 part 2 print program | Not found (not staged) |

### Database Files Used

| File | Used by | Access | Availability |
|---|---|---|---|
| TBLSTR | SST820 | Read (chain, sequential) | Staged |
| SGMCCUL1 | SST820 | Read (chain, sequential) | Staged |
| STCMST | SST820 | Read (chain) | Not staged |
| MENUPRF | SST820 | Read (chain) | Staged |
| MENUCTL | SST820 | Read | Staged |
| SCHUAL | SST820 | (commented-out use) | Staged |
| WRKDLC | SST820, SST821JQ | Read-write (per-run member) | Staged |
| WRKDPT | SST820, SST821JQ | Read-write (per-run member) | Staged |
| SGMCLS | SST821JQ | Read (via OPNQRYF filter) | Staged |
| WRKDBT | SST821JQ (and not-staged SST781/SST823) | Read-write (per-run member) | Staged (shared multi-member) |
| WRKDBA | SST821JQ (and not-staged programs) | Read-write (per-run member) | Not staged |
| WRKSSN | SST821JQ (and not-staged SST778/SST822/SST782) | Read-write (per-run member) | Not staged |
| WRKPST | SST821JQ (and not-staged programs) | Read-write (per-run member) | Not staged |
| WRKSCN | SST821JQ (and not-staged programs) | Read-write (per-run member) | Not staged |
| WRKEAN | SST821JQ (and not-staged programs) | Read-write (per-run member) | Not staged |
| WRKDBTL3 / WRKPSTL1 / WRKSCNL1 / WRKEANL4 | SST821JQ (logical members) | Read (per-run member, logical) | Not staged |
| WRKSSN1 / WRKSSN2 / WRKDBT2 | SST821JQ (OPNQRYF query views) | Read | Created at run time |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows the "not authorised" message. Active in this module (the SCHUAL chain from the 280212 change is commented out) |
| All-schools authority | In the screen's selection write, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | The batch works from the per-run school set (WRKDLC) built on screen; further scope rules live in the not-staged extraction program |
| Write authority | Screen program writes only to the per-run work files (WRKDLC, WRKDPT); batch programs write only to the per-run work files and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 10. Error Messages

Errors are handled with a compile-time message table (ERR, 17 elements, 60
characters each, shown on DSPF line 21 blinking high-intensity) and per-field
highlight indicators. Four display-string constants (DSC,1-4) and one title
constant (TTL,1) supply the name-field hints and the screen title. No errors are
raised to the operating system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School Base selected does not exist." | Single school not in TBLSTR | School (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | Course Unit (23) |
| ERR,3 | "At least one report must be selected." | No report box marked 'X' | Report boxes (27/28) |
| ERR,4 | "Please use 'X' only" | Declared only; never placed on the error line in the staged source | -- |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | Run at Date (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | Run at Date (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | Run at Time (32) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | Run at Time (32) |
| ERR,9 | "Class actual end month from must not be blank !" | From month blank | From (25) |
| ERR,10 | "Class actul end month from must be in YYYYMM format." (typo "actul" in staged source) | SGM525 rejects From month | From (25) |
| ERR,11 | "Class actual end month to must not be blank !" | To month blank | To (26) |
| ERR,12 | "Class actual end month to must be in YYYYMM format." | SGM525 rejects To month | To (26) |
| ERR,13 | "Actual end month to must be >=Actual end month from." | To < From | From/To (25/26) |
| ERR,14 | "Months difference must not be greater than 12 months." | Declared only; no span check exists in this module | -- |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | School (21) |
| ERR,16 | "Teacher # is not valid." | Teacher not in STCMST | Teacher (30) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields), DSC,4
"(Blank = all teachers)" (declared; no teacher-hint field exists on the staged
screen). Title: TTL,1 "Retention to Extension Course By End Mth". The DAT506
year-range message is written by DAT506 itself into the error line, not from this
table.

---

## 11. Known Gaps and Business Risks

- **Core counting not documentable:** the extraction (SST781) and aggregation
  (SST778) programs are not staged; the retention-to-extension counting rules, and
  the roles of the WRKDBA/WRKPST/WRKSCN/WRKEAN work files, are Unable to determine
  from source code. Only the driver's skeleton (members, filter, sort keys, print
  calls, cleanup) is proven.
- **SST822/SST782/SST823 and printer files not staged:** report layouts, page
  breaks, and delivery destinations cannot be documented; the staged driver
  contains no OVRPRTF statements at all.
- **STCMST definition not staged:** attribute list inferred from usage.
- **No span cap on the period:** an arbitrary From/To span is accepted (the To
  month defaults to the current month, but a much earlier From month is accepted
  without limit).
- **Shared job name and shared batch programs:** the job name SST821JQ and the
  batch programs SST781/SST778 are shared with the SST777 family; a change to the
  shared programs affects this module and its siblings simultaneously.
- **Cmd06 (Search Teacher#) is declared on the screen (CF06) but has no handler in
  the staged RPG source** -- the key is a dead button in the staged code.
- **DSPF TEXT mismatch:** the record TEXT reads "Event performance reporting
  selection screen" (carried over); the displayed title is program-set.

---

## 12. Considerations for Modernisation

- Stage or re-document the shared SST777-family batch programs (SST781/SST778 and
  their work files) so the counting rules of this module are verifiable.
- Consolidate the report family: the same screen pattern (multi-select, end months,
  teacher, run-at schedule, two report boxes) and the same batch skeleton (OPNQRYF
  filter, extract, aggregate, flag-guarded print calls) repeat across modules and
  could share a common selection screen and job skeleton.
- Replace per-run physical work-file members with a transaction-scoped store keyed
  by job id; the MBRGET/ADDMBR/ADDLFMBR/ZAPMBR lifecycle would become explicit and
  testable.
- Implement or remove the Cmd06 "Search Teacher#" function (currently a dead
  button).
- Add the missing span cap (or document that long spans are intentional), fix the
  "actul" typo in the From-month format message, and remove the vestigial
  (Blank = all teachers) hint and the unused 12-month message.
