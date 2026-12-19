# Intake & Rejoin Report By Teacher
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Intake & Rejoin Report By Teacher module (SST792) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to the staged source code. Statements marked "Unable
to determine from source code" indicate areas where the source does not provide
sufficient evidence to make a definitive claim.

The module lets an authorised user select a commencement-month period (from / to
month), a school, a course unit, and an optional teacher, and have the report job
submitted to a background print queue. There is no report selection: both reports
always run. Unlike the sibling enrolment/dropout modules, the report is not a
month-by-month series: it counts NEW INTAKE and REJOIN students per class, in the
month in which each class actually commenced, restricted to classes that commenced
within the selected period.

**Staged source set:** SST792CL.CLP (CL controller), SST792.RPG (selection screen
program), SST792FM.DSPF (selection screen), SST793.RPG (batch aggregation program),
SST793JQ.CLP (batch job driver). The class-extraction program (SST791) and the print
programs (SST796, SST800) are not staged.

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

The Intake & Rejoin Report By Teacher module produces two report types covering new
intake and rejoin students by teacher and class. There are no report-selection boxes
on the screen: both reports are always produced.

| Report # | Business content | Print driver |
|---|---|---|
| 1 | New intake & rejoin detail per class (sorted by school, teacher, class commencement month, course name, course unit name, store, class; the print program receives the From/To months) | SST796 (not staged) |
| 2 | Summary by teacher and course (sorted by school, teacher, course number, course unit name) | SST800 (not staged) |

Report names as printed: Unable to determine from source code (print programs and
printer files not staged; no report labels exist on the selection screen).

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
- Teacher #: optional. When entered, the teacher must exist in the teacher master.
  There is no include-inactive-teacher flag in this module.
- Commencement Month From / To: six-digit YYYYMM months; both must be entered (no
  default). There is no "as at" month and no span cap in this module.
- Run at Date / Time: optional schedule date-time; when given, the report job is
  submitted to the print queue scheduled at that moment.

After the user accepts the selections (Cmd07), the controller (SST792CL) submits
the batch driver SST793JQ to the print job queue named in menu option 9322, under
job name RET_DRP. The batch driver filters the class master to classes that
COMMENCED within the period, extracts the class set (SST791, not staged), aggregates
new-intake and rejoin counts per class and teacher (SST793), and prints both reports.

| Property | Value |
|---|---|
| Module Name | Intake & Rejoin Report By Teacher |
| Primary Program | SST792 |
| Controller | SST792CL |
| Screen File | SST792FM (record format SCRN1) |
| Batch Driver | SST793JQ (submits to job queue from menu option 9322) |
| Batch Aggregation | SST793 |
| Batch Job Name | RET_DRP |
| Screen Title (as set by program) | New Intake & Rejoin Report By Teacher |
| Business Area | Music School Administration -- Student/Enrolment Reporting |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (Enrolment/reporting
area). The exact menu option number was not confirmed from source code. No
SGM580/GETUSR authorization program call exists in the staged entry point (SST792CL);
access is enforced by the calling menu and IBM i object authority, plus the in-program
user-profile and school-authorization checks described in section 9.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Intake & Rejoin Report By Teacher |
| 3 | Select the option; SST792CL obtains a work-file member name and opens the selection screen (SST792) |
| 4 | The screen resolves the signed-in user profile to an internal user number (MENUPRF) used for the school authorization checks |
| 5 | After Cmd07 (Accept Selections) with valid selections, the report job is submitted to the print queue |

---

## 3. User Stories

Short list; full stories with acceptance criteria are in SST792-User-Stories.md.

- **US-001:** Select the commencement-month period, school, course unit, and teacher
- **US-002:** Multi-select schools and course units
- **US-003:** See clear errors when my selections are invalid
- **US-004:** Submit the report job (immediately or scheduled)
- **US-005:** Receive the intake & rejoin reports by teacher and by course
- **US-006:** Know that only my authorised schools are processed
- **US-007:** Cancel my selection without side effects
- **US-008:** Batch run leaves no residue

---

## 4. Business Rules

### BR-001: No CLP-level Authorization Program Is Called

**Rule:** The staged controller (SST792CL) performs no SGM580 or GETUSR authorization
call. Access to the module is enforced by the calling menu and IBM i object authority.
The screen program resolves the signed-in user profile to an internal user number
(MENUPRF) used for the school authorization checks (SGM527), and reads the system
control record (MENUCTL) for the screen header/footer.

Source: SST792CL.CLP (no SGM580/GETUSR statements); SST792.RPG lines 42-48
(OPEN/CHAIN MENUCTL, CHAIN MENUPRF by USERID, not found -> internal user number 0).

### BR-002: A Per-Run Work-File Member Is Allocated Upfront

**Rule:** Before the screen opens, the controller obtains a unique member name
(MBRGET) and adds that member to the school-selection work file (WRKDLC) and the
course-selection work file (WRKDPT), then overrides both files to that member for the
rest of the interactive session and the batch run. The same member name is passed to
the batch job.

Source: SST792CL.CLP lines 31-35 (MBRGET, ADDMBR WRKDPT/WRKDLC, OVRDBF x2).

### BR-003: Multi-School and Multi-Course-Unit Selection Are Supported

**Rule:** Cmd02 (Multi School) opens SST632 and Cmd04 (Multi Course Unit) opens
SST633. When a multi-selection is returned, the corresponding single-entry field is
zeroed (school) or left blank (course unit), write-protected, and labelled
"Multi-selected"; when nothing was selected the field shows the default hint
"(Blank = all authorised schools)" / "(Blank = all)".

Source: SST792.RPG lines 64-78 (Cmd02 -> SST632, indicator 22, DSC,2/DSC,3),
lines 80-93 (Cmd04 -> SST633, indicator 24, DSC,1/DSC,3, UNLCK WRKDPT).

### BR-004: Single School Entered Must Exist and Be Authorised

**Rule:** When a single school number is keyed, it must exist in the school master
(TBLSTR) and the user must be authorised for it (SGM527 check on the internal user
number and the store). Failure to exist shows "School base selected does not
exist."; failure of authorization shows "You are not authorised to access this
school."

Source: SST792.RPG CHKSTR lines 406-440 (CHAINTBLSTR -> ERR,1; active SGM527 call
lines 426-430 with OUTCDA gate line 431; ERR,15 lines 433-437).

### BR-005: Single Course Unit Entered Must Exist

**Rule:** When a single course unit name is keyed, it must exist in the course unit
lookup (SGMCCUL1); on success the unit description is displayed. Failure shows
"Course unit selected does not exist."

Source: SST792.RPG CHKCRU lines 444-458 (CHAIN SGMCCUL1 -> ERR,2; SGUDSC displayed).

### BR-006: Teacher Number Is Optional and Must Exist

**Rule:** The teacher number is optional. When entered, the teacher must exist in
the teacher master (STCMST); the teacher's full name (ARR004) is displayed. When
entered, the batch counting is restricted to that teacher (see BR-017). There is no
include-inactive-teacher flag in this module.

Source: SST792.RPG lines 98-113 (CHAIN STCMST -> ERR,20; ARR004 name resolution);
screen has no inactive-flag field (SST792FM.DSPF, no such field).

### BR-007: Commencement Month From and To Are Mandatory and Validated

**Rule:** Both months must be entered (no default is set; the screen opens blank).
Each must be a valid YYYYMM calendar month (SGM525) and within the allowed year range
(DAT506, which supplies its own message).

Source: SST792.RPG lines 115-152 (From: ERR,9, SGM525 -> ERR,10, DAT506) and
lines 154-191 (To: ERR,16, SGM525 -> ERR,17, DAT506); INIT lines 462-499 (no month
defaulting).

### BR-008: Month To Must Be Greater Than or Equal to Month From

**Rule:** The To month must not precede the From month. Unlike the sibling
enrolment/dropout modules, there is NO maximum-span check in this module (the
"13 months" message is declared but never used).

Source: SST792.RPG lines 193-197 (WTOYM < WFRYM -> ERR,18); ERR,14 declared in the
message table (line 521) but no active statement references it.

### BR-009: Optional Run-at Date and Time Validate as a Past-or-Now Instant

**Rule:** Run at Date and Run at Time are optional together. When either is given:
the date must be a valid date within the allowed year range and not later than the
current date; the time must be non-zero, within 00:00:00 to 23:59:59, and not before
the current time when the date is today.

Source: SST792.RPG lines 204-310 (skip when both zero; ERR,5/6 date; ERR,7/8 time;
QTIME comparison lines 301-308).

### BR-010: There Is No Report Selection -- Both Reports Always Run

**Rule:** The screen has no report checkboxes and the controller has no report
parameters: the batch driver unconditionally produces both reports (detail SST796 and
summary SST800). The "At least one report must be selected." message is declared but
never used.

Source: SST792FM.DSPF (no report fields); SST792CL.CLP (no report parameters,
lines 37-38); SST793JQ.CLP lines 82-91 (both print calls unconditional);
SST792.RPG ERR,3/ERR,4 declared (lines 510-511) but unused by active code.

### BR-011: Accepting Writes the Selections to the Per-Run Work Files

**Rule:** On Cmd07 (Accept), the screen writes the effective selections: the school
set to WRKDLC (the single keyed school, or every school in the school master for
which SGM527 authorizes the user when the field is blank), and the course-unit set to
WRKDPT (the single keyed unit, or every unit in the lookup when the field is blank).
When a multi-selection was made, the corresponding work file is left to the
multi-select program (the screen does not rewrite it).

Source: SST792.RPG WRTDTA lines 326-402 (single school 330-337; all-authorised loop
339-361 with active SGM527 lines 347-351 and gate line 352; single unit 369-381;
full register 383-399).

### BR-012: Cmd01 (Return) Cancels and Cleans Up

**Rule:** Cmd01 (Return) returns the cancel code to the controller; the controller
zeros the per-run WRKDLC and WRKDPT members and removes all file overrides. No
report job is submitted.

Source: SST792.RPG lines 58-61 ('CANCEL  '); SST792CL.CLP lines 40-42 (GOTO END1),
lines 76-78 (ZAPMBR WRKDLC/WRKDPT, DLTOVR *ALL).

### BR-013: The Batch Job Runs Under Job Name RET_DRP in the Job Queue from Menu Option 9322

**Rule:** On accept, the controller resolves the print job queue name from control
option 9322 (MENU16) and submits SST793JQ with the month/teacher/member parameters
as job RET_DRP -- immediately, or scheduled at the run-at date/time when given -- and
then posts the job message 'NWI_RJN' (MSGJOBQ).

Source: SST792CL.CLP lines 48-52 (MENU16 9322), lines 59-66 (scheduled SBMJOB,
MSGJOBQ 'NWI_RJN'), lines 70-73 (immediate SBMJOB JOB(RET_DRP), MSGJOBQ 'NWI_RJN').

### BR-014: The Batch Class Filter Is "Classes That Commenced Within the Period"

**Rule:** The batch driver builds a query view over the class master (SGMCLS)
restricted to classes whose actual commencement date (SCLASD) falls between day 01
of the From month and day 31 of the To month. This is the module's period bound:
classes are included because they COMMENCED in the period (unlike the sibling
module's "active during the period" predicate).

Source: SST793JQ.CLP lines 53-56 (FRDATE = From*100+01, TODATE = To*100+31),
lines 60-62 (SELCON), lines 64-66 (OVRDBF SGMCLS, OPNQRYF QRYSLT, MAPFLD SCLASD).

### BR-015: New Intake Is Counted Per Class in the Class Commencement Month

**Rule:** For each extracted class, the window is the whole month of the class's
actual commencement date (day 01 to day 31). Students are read from the student class
movement file (SSTMTML2) by class. A student is counted as NEW INTAKE when their
entry transaction is New Intake (11) or Conversion (22) and their student start date
falls within that window. Students whose end date equals their start date are
skipped. An open-ended end date (zero) is normalised to 99999999.

Source: SST793.RPG STREND lines 292-305 (WSTRD = commencement month day 01,
WENDD = day 31); student loop lines 77-112 (entry-transaction filter lines 80-84;
SSMCED zero -> 99999999 lines 85-87; same-day skip lines 88-90; window test
lines 98-99; intake increment lines 102-105).

### BR-016: Rejoin Is Counted Per Class in the Class Commencement Month

**Rule:** In the same per-class pass, a student is counted as REJOIN when their entry
transaction is Rejoin (12) and their student start date falls within the class
commencement-month window. Both counts are stored in the aggregation row as
SSN001 (new intake) and SSN002 (rejoin); the remaining 34 count fields of the row
layout are zeroed and unused in this module.

Source: SST793.RPG lines 106-108 (SMTETX = 12 -> WRJNCN increment); MOVVAL lines
310-314 (SSN001 = WNWICN, SSN002 = WRJNCN); INTDTL lines 227-288 (SSN001-SSN036
zeroed).

### BR-017: The Teacher of Record Is the One Assigned on the 15th of the Class Commencement Month

**Rule:** The class is attributed to the teacher whose assignment (SGMCLJL1) covers
the 15th of the class commencement month (assignment start <= day 15 <= assignment
end, and the assignment is not zero-length). When a teacher number was requested on
screen, the assignment must be to that teacher (school scope is bypassed). When no
teacher was requested, the teacher's own school must be one of the selected
authorised schools (WRKDLC). If no qualifying assignment is found, the class's
counts are not written at all (the row is silently dropped). The aggregation row is
keyed by store, class number, and teacher.

Source: SST793.RPG GETCLS lines 132-171 (WDATE = day 15 set in STREND line 301-302;
coverage test lines 139-143; requested-teacher match lines 144-150; school-scope
test lines 151-161; ENDSUB lines 165-170); WRTSSN lines 175-223 (KEY1 = WTRNUM +
class + teacher; row written only under indicator 52, line 115).

### BR-018: Report 1 (Detail) Prints Per-Class Intake & Rejoin

**Rule:** After aggregation, the batch driver builds a sorted query view over the
aggregation file by school, teacher, class commencement month, course name, course
unit name, store, and class number, and calls the detail print program SST796,
passing the From and To months. The physical printer file and layout: Unable to
determine from source code (SST796 and its printer file are not staged; the staged
driver contains no OVRPRTF statements).

Source: SST793JQ.CLP lines 87-91 (OPNQRYF WRKSSN keys SSNSCT/SSNTCH/SSNCMM/SSNCSM/
SSNUSM/SSNSTR/SSNCLN, OPNID WRKSSN1, CALL SST796 PARM(&FRYM &TOYM)); no OVRPRTF in
staged driver.

### BR-019: Report 2 (Summary) Prints By Teacher and Course

**Rule:** The driver also builds a second sorted query view over the aggregation file
by school, teacher, course number, and course unit name, and calls the summary print
program SST800 (no parameters). The physical printer file and layout: Unable to
determine from source code (SST800 and its printer file are not staged).

Source: SST793JQ.CLP lines 82-85 (OPNQRYF WRKSSN keys SSNSCT/SSNTCH/SSNCNM/SSNUSM,
OPNID WRKSSN2, CALL SST800); no OVRPRTF in staged driver.

### BR-020: Class Extraction Is Delegated to SST791 (Not Staged)

**Rule:** The class set in the per-run class work file (WRKDBT) is produced by
program SST791, called by the driver with the teacher number, reading the per-run
school set (WRKDLC) and course set (WRKDPT) and the OPNQRYF view of the class
master. The exact WRKDBT population rules (including which fields such as the
assignment reference date are written) are Unable to determine from source code
(SST791 not staged).

Source: SST793JQ.CLP lines 69-72 (CLRPFM WRKDBT, CALL SST791 PARM(&TCHN), DLTOVR
SGMCLS, CLOF); SST791 not in staged source.

### BR-021: Batch Cleanup Removes All Per-Run Members

**Rule:** At the end of the batch job the driver removes all overrides and zeros the
per-run members: WRKSSNL2, WRKSSN, WRKDBT, WRKDLC, WRKDPT, WRKSCNL1, and WRKSCN.

Source: SST793JQ.CLP lines 93-100 (DLTOVR *ALL; ZAPMBR x7).

---

## 5. Process Flow

```mermaid
flowchart TD
    A[Selection screen opens, SST792] --> B[Cmd key or Cmd07?]
    B -->|Cmd01 Return| Z1[Return cancel code, controller zeroes members]
    B -->|Cmd02 Multi School| C1[Open SST632, field write-protected]
    B -->|Cmd04 Multi Course| C2[Open SST633, field write-protected]
    B -->|Cmd07 Accept| D[Validate selections]
    C1 --> B
    C2 --> B
    D -->|invalid| E[Show error, highlight field, re-prompt]
    E --> B
    D -->|valid| F[Write school set to WRKDLC and course set to WRKDPT]
    F --> G[Return accept code to controller SST792CL]
    G --> H[Resolve print job queue, menu option 9322]
    H --> I[SBMJOB SST793JQ as job RET_DRP, immediate or scheduled]
    I --> J[Post job message NWI_RJN]
    I --> K[Batch driver SST793JQ starts]
    K --> L[Create and override per-run members WRKDBT, WRKSSN, WRKSSNL2]
    L --> M[OPNQRYF over SGMCLS: class commenced within period]
    M --> N[CLRPFM WRKDBT, call SST791 to extract class set]
    N --> O[CLRPFM WRKSSN, call SST793]
    O --> P[Per class: count new intake and rejoin in class commencement month]
    P --> Q[Resolve teacher from 15th of class commencement month, school scope]
    Q --> R[Write or update aggregation row, counts in SSN001 and SSN002]
    R --> S[Build detail view WRKSSN1, call SST796, pass From and To months]
    S --> T[Build summary view WRKSSN2, call SST800]
    T --> U[Remove overrides, zero all per-run members]
```

---

## 6. Validation Rules

| ID | Field or Condition | What is Checked | Message on Failure |
|---|---|---|---|
| V-001 | School Base (when single value) | Must exist in the School Master (TBLSTR) | "School base selected does not exist." |
| V-002 | School Base (when single value) | User must be authorised for the school (SGM527) | "You are not authorised to access this school." |
| V-003 | Course Unit (when single value) | Must exist in the course unit lookup (SGMCCUL1) | "Course unit selected does not exist." |
| V-004 | Teacher # (when entered) | Must exist in the Teacher Master (STCMST) | "Teacher # is not valid." |
| V-005 | Commencement Month From | Must not be blank | "Commencement month start from must not be blank !" |
| V-006 | Commencement Month From | Valid YYYYMM calendar month (SGM525) | "Commencement month must be in YYYYMM format." |
| V-007 | Commencement Month From | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-008 | Commencement Month To | Must not be blank | "Commencement month to must not be blank !" |
| V-009 | Commencement Month To | Valid YYYYMM calendar month (SGM525) | "Commencement month to must be in YYYYMM format." |
| V-010 | Commencement Month To | Allowed year range (DAT506) | Message supplied by DAT506 |
| V-011 | Month To vs Month From | To must be >= From | "Commencement month to must be >=Commencement month from." |
| V-012 | Run at Date (when either given) | Valid date, allowed year range, not later than today | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-013 | Run at Time (when either given) | Non-zero, 00:00:00..23:59:59, not before now when date is today | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### Class Master (SGMCLS)
Holds classes with their actual commencement date (SCLASD). Used by the batch
driver's OPNQRYF filter to select classes that commenced within the period.
Definition staged.

### Student Class Movement (SSTMTML2)
One record per student class enrolment/exit. Fields in use: SSMCSD (student start
date), SSMCED (student end date; zero = still enrolled), SMTETX (entry transaction:
11 = New Intake, 12 = Rejoin, 22 = Conversion). Read by class number in the batch
aggregation. Definition staged (logical over SSTMTM.pf).

### Class Teacher Assignment (SGMCLJL1)
Teacher assignments per class with start/end dates. Used to find the assignment
covering the 15th of the class commencement month. Definition staged (logical over
SGMCLJ; base file not staged).

### Teacher Master (STCMST)
Teachers with names and the teacher's school. Used for screen validation/name and,
in batch, for the school-scope test. Definition NOT staged (fields inferred from
usage: STFNAM/STLNAM/STONAM, STCSTR).

### School Master (TBLSTR)
Schools with names. Used for single-school validation and the all-authorised-schools
loop. Definition staged.

### Course Unit / Course Unit Lookup (SGMCCU / SGMCCUL1)
Course units and their lookups (unit name, description, course code). Used for
screen validation and, in batch, to populate course descriptors on the aggregation
row. Definitions staged.

### Course Code (SGMCCT)
Courses with base number, sub-base, category, and name. Used in batch to populate
the aggregation row course fields. Definition staged.

### User Profile Preferences (MENUPRF)
Maps the signed-in user profile to an internal user number (0 when unknown), used
by the SGM527 authorization checks. Definition staged.

### System Control (MENUCTL)
Screen header/footer text. Read-only. Definition staged.

### School Authorization (SCHUAL)
Definition staged, but its F-spec and chain statements in the staged source are
commented out (240212 change); the effective school scope is set by SGM527 alone.

### Per-Run Work Files (WRKDLC, WRKDPT, WRKDBT, WRKSSN, WRKSSNL2, WRKSCN, WRKSCNL1)
Multi-member work files carrying the per-run selections, the class extraction, and
the aggregation rows (WRKSSN) plus its logical member (WRKSSNL2). WRKSCN/WRKSCNL1
are created and overridden by the driver and zeroed at end but are never referenced
by any staged program in between (see Known Gaps). WRKSSN/WRKSSNL2/WRKSCN/WRKSCNL1
definitions are NOT staged; WRKDLC/WRKDPT/WRKDBT definitions are staged (WRKDBT is a
shared multi-member file whose staged layout header reads "School Debtor Trx File").

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MBRGET | SST792CL | Work-file member name | Staged |
| ADDMBR | SST792CL, SST793JQ | Create work-file members | Staged |
| ADDLFMBR | SST793JQ | Create logical work-file members | Staged |
| ZAPMBR | SST792CL, SST793JQ | Zero work-file members (cleanup) | Staged |
| MENU16 | SST792CL, SST793JQ | Resolve print job queue (option 9322) | Staged |
| MSGJOBQ | SST792CL | Job message 'NWI_RJN' | Staged |
| SST632 | SST792 (Cmd02) | Multi-school selection | Staged |
| SST633 | SST792 (Cmd04) | Multi-course unit selection | Staged |
| SGM527 | SST792 (CHKSTR + WRTDTA) | School access authority (active) | Staged |
| SGM525 | SST792 | Calendar month validation | Staged |
| DAT505 | SST792 | Run-at date century handling | Staged |
| DAT506 | SST792 | Year-range validation (own message) | Staged |
| DAT507 | SST792 | Date format conversion | Staged |
| DATE10 | SST792 (INIT) | Current date with century | Staged |
| DATGET | SST792 (INIT) | Retrieve system date | Staged |
| DATCHG | SST792 (INIT) | Date conversion with century | Staged |
| IDATE | SST792 | Run-at date validity | Staged |
| ARR004 | SST792 | Teacher full name | Staged |
| SST791 | SST793JQ | Class extraction | Not found (not staged) |
| SST793 | SST793JQ | Intake/rejoin aggregation | This module |
| SST796 | SST793JQ | Detail print program | Not found (not staged) |
| SST800 | SST793JQ | Summary print program | Not found (not staged) |

### Database Files Used

| File | Used by | Access | Availability |
|---|---|---|---|
| TBLSTR | SST792 | Read (chain, sequential) | Staged |
| SGMCCUL1 | SST792 | Read (chain, sequential) | Staged |
| STCMST | SST792, SST793 | Read (chain) | Not staged |
| MENUPRF | SST792 | Read (chain) | Staged |
| MENUCTL | SST792 | Read | Staged |
| SCHUAL | SST792 | (commented-out use) | Staged |
| WRKDLC | SST792, SST793JQ, SST793 | Read-write (per-run member) | Staged |
| WRKDPT | SST792, SST793JQ | Read-write (per-run member) | Staged |
| SGMCLS | SST793JQ | Read (via OPNQRYF filter) | Staged |
| WRKDBT | SST793JQ, SST793 | Read-write (per-run member) | Staged (shared multi-member) |
| SSTMTML2 | SST793 | Read (by class) | Staged |
| SGMCLJL1 | SST793 | Read (by class) | Staged (base SGMCLJ not staged) |
| SGMCCU | SST793 | Read (chain) | Staged |
| SGMCCT | SST793 | Read (chain) | Staged |
| WRKSSN / WRKSSNL2 | SST793JQ, SST793 | Read-write (per-run member) | Not staged |
| WRKSCN / WRKSCNL1 | SST793JQ | Created/zeroed only | Not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged CLP -- no SGM580/GETUSR call; access enforced by the calling menu and IBM i object authority |
| User resolution | MENUPRF chain by user profile at startup (screen); internal user number 0 when the profile is unknown |
| Single-school authority | SGM527 (internal user number + store) in the screen validation (CHKSTR); rejection shows the "not authorised" message. Active in this module (the SCHUAL chain from the same 240212 change is commented out) |
| All-schools authority | In the screen's selection write, when no school is keyed, the School Master loop calls SGM527 per school and writes only authorised schools to WRKDLC |
| Batch school scope | A class is attributed to a teacher only when the teacher's school is in the WRKDLC school set, unless the teacher number was explicitly requested |
| Write authority | Screen program writes only to the per-run work files (WRKDLC, WRKDPT); batch programs write only to WRKDBT/WRKSSN and print |
| Failure behaviour | Cancel (Cmd01) zeroes the allocated members and removes overrides; no error screen |

---

## 10. Error Messages

Errors are handled with a compile-time message table (ERR, 20 elements, 60
characters each, shown on DSPF line 21 in red) and per-field highlight indicators.
Three display-string constants (DSC,1-3) and one title constant (TTL,1) supply the
name-field hints and the screen title. No errors are raised to the operating
system; the user corrects and retries.

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School base selected does not exist." | Single school not in TBLSTR | School (21) |
| ERR,2 | "Course unit selected does not exist." | Single course unit not in SGMCCUL1 | Course Unit (23) |
| ERR,3 | "At least one report must be selected." | Declared only; no report selection exists (vestigial) | -- |
| ERR,4 | "Please use 'X' only" | Declared only; never used in the staged source | -- |
| ERR,5 | "Invalid Run at Date entered." | Run-at date missing or invalid | Run at Date (31) |
| ERR,6 | "Run at Date cannot be before Current Date." | Run-at date in the future | Run at Date (31) |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Date/time pairing violated | Run at Time (32) |
| ERR,8 | "Invalid Run at Time entered." | Time out of range or before now | Run at Time (32) |
| ERR,9 | "Commencement month start from must not be blank !" | From month blank | From (25) |
| ERR,10 | "Commencement month must be in YYYYMM format." | SGM525 rejects From month | From (25) |
| ERR,11 | "Month as at must not be blank !" | Declared only; no As At field (vestigial) | -- |
| ERR,12 | "Month as at must be in YYYYMM format." | Declared only; vestigial | -- |
| ERR,13 | "Month as at must be greater than commencement month." | Declared only; vestigial | -- |
| ERR,14 | "Months difference must not be greater than 13 months." | Declared only; no span check exists in this module | -- |
| ERR,15 | "You are not authorised to access this school." | SGM527 rejects the single keyed school | School (21) |
| ERR,16 | "Commencement month to must not be blank !" | To month blank | To (27) |
| ERR,17 | "Commencement month to must be in YYYYMM format." | SGM525 rejects To month | To (27) |
| ERR,18 | "Commencement month to must be >=Commencement month from." | To < From | From/To (25/27) |
| ERR,19 | "Month as at must be >= commencement month to." | Declared only; vestigial | -- |
| ERR,20 | "Teacher # is not valid." | Teacher not in STCMST | Teacher (29) |

Display strings: DSC,1 "(Blank = all)" (course unit hint), DSC,2 "(Blank = all
authorised schools)" (school hint), DSC,3 "Multi-selected" (both fields). Title:
TTL,1 "New Intake & Rejoin Report By Teacher". The DAT506 year-range message is
written by DAT506 itself into the error line, not from this table.

---

## 11. Known Gaps and Business Risks

- **No span cap on the period:** unlike the sibling modules, an arbitrary
  From/To span is accepted (e.g. 200501 to 202612), which may make the batch run
  long and the detail report very large.
- **Silent drop of unattributed classes:** if no teacher assignment covering the
  15th of the class commencement month is found (or the teacher is outside the
  selected schools), the class's intake/rejoin counts are not written to any report
  row. There is no warning or exception report for this case.
- **SST791 not staged:** the exact WRKDBT population rules (including which classes
  pass through when the school/course sets are wide) cannot be documented.
- **SST796/SST800 and printer files not staged:** report layouts, page breaks, and
  delivery destinations cannot be documented; the staged driver contains no OVRPRTF
  statements at all.
- **WRKSSN/WRKSSNL2/WRKSCN/WRKSCNL2 definitions not staged:** the aggregation record
  layout is known from usage (sort keys, count fields SSN001-SSN036, and the field
  assignments in WRTSSN) but the full definitions are not. WRKSCN/WRKSCNL1 appear to
  be vestigial in this driver (created, overridden, zeroed, never used in between).
- **STCMST definition not staged:** attribute list inferred from usage.
- **Counts are per-class, not per-month:** a student who starts in the class
  commencement month is counted once; there is no month-by-month series in this
  module. Business users must not compare these numbers directly with the sibling
  enrolment/dropout monthly reports.
- **Local working fields not visible in staged copy:** fields such as WSTRD, WENDD,
  WNWICN, WRJNCN are used in SST793 but their D-spec declarations are not present in
  the staged copy (the external work-file definitions they may belong to are not
  staged either); Unable to determine from source code where they are declared.

---

## 12. Considerations for Modernisation

- Consolidate the report family: the same screen pattern (multi-select, months,
  teacher, run-at schedule) and the same batch skeleton (OPNQRYF filter, extract,
  aggregate, two print calls) repeat across modules and could share a common
  selection screen and job skeleton.
- Replace per-run physical work-file members with a transaction-scoped store keyed
  by job id; the MBRGET/ADDMBR/ZAPMBR lifecycle and the silent-drop behaviour would
  become explicit and testable.
- Surface the unattributed-class case: capture classes with no qualifying teacher
  assignment into an exception list instead of dropping the counts silently.
- Add the missing span cap (or document that long spans are intentional) and add
  report selection so users do not pay for both reports when they want one.
- Restore or remove the vestigial code (As At messages, 13-months message, report
  messages, WRKSCN/WRKSCNL1 members, the double MONMSG, the commented month loop)
  as part of the rewrite.
