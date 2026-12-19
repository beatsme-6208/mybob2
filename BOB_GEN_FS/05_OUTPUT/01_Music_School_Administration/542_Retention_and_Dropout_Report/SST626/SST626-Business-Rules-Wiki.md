# Retention and Dropout Report
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Retention and Dropout Report** module
(module S542, primary program SST626). It is written in plain business language for
functional readers; program identifiers appear only where they are the evidence source.
Every rule is traceable to the staged source files listed in Appendix B of the
Functional Specification.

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

The Retention and Dropout Report module lets a school administration user request
retention and dropout statistics for a period defined by a Start From Commencement
Month and a Report Month As At (both year-month; the As-At month must be later and the
gap must not exceed 12 months). The user may restrict the report to one school (or
multi-select schools) and to one course unit (or multi-select course units); a blank
selection means "all". The user selects which of five reports to produce (mark with
X): (1) Active Students Count By Course Unit, (2) Active Students Count By Course
Unit (Termly), (3) Active Students Count By Teacher Number, (4) Dropout By Course Unit
(Last 3 months), (5) Dropout By Teacher Number (Last 3 months). On Accept, the
selection is stored in working files and one batch job (RET_RPT) is submitted
(possibly scheduled for a later date/time). The batch job expands the selections
(blank = all), extracts the class master records for the period into a working file,
and then runs the selected report programs. The report programs themselves are not in
the staged source (see Known Gaps).

## 2. How to Access This Module

- Menu name: **Retention and Dropout Report** (module S542; screen title "School
  Retention Report").
- The module is entered through CL wrapper SST626CL, which allocates working-file
  members, overrides them, calls panel program SST626, and submits/cleans up on exit.
- Screen SST626FM shows: School (3 digits), Course Unit (8 alphanumeric), Start From
  Commencement Month (YYYYMM), Report Month As At (YYYYMM, defaults to the current
  system year-month), five report selection flags (each an X field), Run at Date
  (DD/MM/YYYY), Run at Time (HH:MM:SS).
- Operator keys: Cmd01 = Return, Cmd02 = Multi School (sub-screen SST632),
  Cmd04 = Multi Course Unit (sub-screen SST633), Cmd07 = Accept Selections.
- Screen descriptions confirm the "blank = all" semantics: "(Blank = all)" for course
  unit and "(Blank = all authorised schools)" for school.

## 3. User Stories

Short list (full text in `SST626-User-Stories.md`):

1. US-001 -- Request retention/dropout reports for a period with school and course unit scope
2. US-002 -- Multi-select schools or course units
3. US-003 -- Choose which of the five reports to produce
4. US-004 -- Schedule the reports for a later run date and time
5. US-005 -- Receive the reports as a batch job without tying up the workstation

## 4. Business Rules

### BR-001: Start From Commencement Month is mandatory and must be a valid year-month
The field is user-entered (no default). A blank value stops processing with
"Commencement month start from must not be blank !" (ERR09). A value that is not a
valid year-month is rejected with "Commencement month must be in YYYYMM format."
(ERR10); the shared year-range validator (DAT506) can reject it with its own text.
Source: SST626.RPG (WFRYM validation, ERR,9/ERR,10 moves, CALL SGM525/DAT506); error
table lines 577-578.

### BR-002: Report Month As At is mandatory, must be a valid year-month, and defaults to the current system year-month
The field is pre-filled with the current system year-month (DATE10 + DAT507 in INIT).
A blank value gives "Month as at must not be blank !" (ERR11); a bad format gives
"Month as at must be in YYYYMM format." (ERR12); the year-range validator (DAT506) can
reject it with its own text.
Source: SST626.RPG (WASYM validation, INIT default); error table lines 579-580.

### BR-003: Month As At must be later than the commencement month
A Month As At that is not greater than the commencement month is rejected with
"Month as at must be greater than commencement month." (ERR13).
Source: SST626.RPG (WASYM IFLT WFRYM check); error table line 581.

### BR-004: The period must not exceed 12 months
The month difference (As-At minus commencement, reduced by whole 88-month cycles) must
not be greater than 12; otherwise "Months difference must not be greater than 12
months." (ERR14).
Source: SST626.RPG (WMDIFF SUB/DOWGT 88/IFGT 12 block); error table line 582.

### BR-005: At least one report must be selected
If none of the five report flags is X, processing stops with "At least one report must
be selected." (ERR03). Flags must be X or blank.
Source: SST626.RPG (WREP1..WREP5 all-not-X check); error table line 571.

### BR-006: The entered school must exist; blank means all schools
When a single school is entered it is checked against the school master (TBLSTR); a
school that does not exist is rejected with "School selected does not exist." (ERR01).
A blank school means all authorised schools (expanded by the batch extractor, see
BR-013).
Source: SST626.RPG (CHKSTR); error table line 569; SST627.RPG (all-schools loop).

### BR-007: The entered course unit must exist; blank means all course units
When a single course unit is entered it is matched against the course unit master
(SGMCCUL1) by course unit number; a course unit that does not exist is rejected with
"Course unit selected does not exist." (ERR02). A blank course unit means all
(see BR-013 for the batch expansion).
Source: SST626.RPG (CHKCRU); error table line 570; SST627.RPG (all-course-units loop).

### BR-008: The selected course unit must not carry a course code on the blocked list
When a course unit exists, the course code derived from it is looked up in the course
control table (SGMCCT); if a record is found the selection is rejected with "Course
code does not exist for course unit selected." (ERR18). (The business meaning of the
SGMCCT table is not documented in the staged source.)
Source: SST626.RPG (CHKCRU, SGCNUM CHAINSGMCCT 91 -> ERR,18); error table line 586.

### BR-009: Base access to the selected course unit is checked
For users who are not on the school user control list (SCHUCT) and whose subscription
level is not A, the user must have base access to the course unit's base -- otherwise
"You are not authorised to access this course unit." (ERR16) is shown. Users found on
SCHUCT with subscription level A skip this check.
Source: SST626.RPG (INIT SCHUCT chain, indicator 51 from SUSBSL; CHKCRU KEYS2
CHAINSCHCPD -> ERR,16); error table line 584.

### BR-010: School-level authorisation (ERR15) is defined but its check is commented out
The error table carries "You are not authorised to access this school." (ERR15) and the
220212 change added a sales-team/staff access check, but the SGM527 call and the SCHUAL
chain that would raise ERR15 are commented out in the staged source (both in the panel
CHKSTR and in the batch all-schools loop), while the active OUTCDA gate is never set.
The live enforcement cannot be traced from the staged files (see Known Gaps).
Source: SST626.RPG / SST627.RPG (commented SGM527/OUTCDA blocks); error table line 583.

### BR-011: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date (DAT505 +
IDATE; failure gives "Invalid Run at Date entered." ERR05), checked by the year-range
validator (DAT506), converted (DATCHG) and compared with the current date -- a run-at
date earlier than the current date is rejected with "Run at Date cannot be before
Current Date." (ERR06). A blank run-at date with a non-zero run-at time also fails
with ERR05. Scheduling a later (future) date is allowed.
Source: SST626.RPG (run-at date validation, ERR,5/ERR,6); error table lines 573-574.

### BR-012: Run at Time rules
When a run-at date is entered, the time must be non-zero (zero time gives "Run at Time
can only be 0 if the Run at Date is blank." ERR07); the time is range-checked as
HHMMSS (ERR08 "Invalid Run at Time entered.", including minutes/seconds above 59) and
a time earlier than the current time on the same day is rejected with ERR08. When the
run-at date is blank, the time must be zero (a non-zero time fails with ERR05).
Source: SST626.RPG (run-at time validation, ERR,7/ERR,8); error table lines 575-576.

### BR-013: Batch expansion of "all schools" and "all course units"
In the batch job, when the school flag is N (blank school at the panel), the extractor
loops the school master (TBLSTR) and writes every school that passes the
authorisation-flag gate (see BR-010) to the working school list. When the course unit
flag is N (blank course unit), the extractor builds the working course-unit list from
the user's authorised bases: it reads the user's school user control record
(subscription level A or S), loops the bases, skips bases the user does not hold
(subscription S requires a base access record in SCHCPD; major base number non-zero is
required), and writes one working row per course unit found under those bases'
courses.
Source: SST627.RPG (MTRNUM 'N' TBLSTR loop; MCRSCD 'N' SCHUCT/SGMBSE/SCHCPD/SGMCCTL3/
SGMCCUL2 loops).

### BR-014: The report period is applied as a class commencement date window
The batch wrapper converts the commencement month to its first day
(YYYYMM*100+01) and the As-At month to its 31st (YYYYMM*100+31) and opens the class
master (SGMCLS) through a query file that keeps only classes whose commencement date
falls inside that window.
Source: SST627JQ.CLP (FRDATE/ASDATE, OPNQRYF on SGMCLS, SCLASD *GE/*LE).

### BR-015: Class records are extracted to a working file for the selected scope
The extractor reads the (date-windowed) class master and writes one working record per
class whose course unit is on the working course-unit list and whose school is on the
working school list (school number, class number, commencement date, course unit
number).
Source: SST627.RPG (SGMCLS read loop, WRKDPT/WRKDLC chains, WRITERWRKDBT).

### BR-016: One batch job per accepted request
On Accept the CL wrapper submits a single job named RET_RPT carrying the period, the
selection flags and the working member name; if a run-at date was entered the job is
scheduled with SCDDATE/SCDTIME, otherwise it runs immediately. The run queue comes
from the menu control utility (MENU16, option value 9322) and the submission is
announced with a job queue message (MSGJOBQ, job 'Ret_Rpt').
Source: SST626CL.CLP (MENU16 9322, SBMJOB RET_RPT, SCDDATE/SCDTIME, MSGJOBQ).

### BR-017: The selected reports are produced in a fixed sequence
Within the batch job: if report 1 or 2 is selected, a first extraction (SST635) runs
and then report 1 (SST634, by course unit, commencement month, school) or report 2
(SST748, termly variant); if report 3 is selected, SST637 then SST636 run (by teacher
number, course unit, school); if report 4 or 5 is selected, a second extraction
(SST629, student class records for the As-At period) runs and then report 4 (SST630,
by course unit, commencement month, school) or report 5 (SST631, by teacher number,
course unit, school, commencement month, class number). The report programs themselves
are not staged; their internal logic is Unable to determine from source code.
Source: SST627JQ.CLP (REP1..REP5 IF blocks and CALLs).

### BR-018: Entry authorisation via SGM580 for users on the school user control list
At panel initialisation the user's menu user number is looked up in the school user
control file (SCHUCT). If the user is on the list, the shared school-user authority
program (SGM580) is called with program name 'SST626', user group 'SCH' and minimum
level 9, after which the panel exits without displaying the screen. Users not on the
list proceed to the screen (with the base-access rule of BR-009 applying when their
subscription level is not A). The business intent of the SCHUCT gate (why the panel
exits after SGM580 for listed users) is Unable to determine from source code.
Source: SST626.RPG (INIT: CHAINSCHUCT, CALL SGM580 PARM 'SCH'/9/'SST626', GOTO END).

### BR-019: Working members are created and released at both ends
The CL wrapper allocates the member (MBRGET) and adds it to the working course-unit
and school lists (ADDMBR); the batch job additionally creates members (and LF members)
for the working class, scan and scan-list files. On cancel the panel path deletes the
two list members; the batch job always deletes all six members and removes overrides
on completion.
Source: SST626CL.CLP (MBRGET/ADDMBR/ZAPMBR); SST627JQ.CLP (ADDMBR/ADDLFMBR/ZAPMBR).

## 5. Process Flow

```
flowchart TD
  A[User selects menu Retention and Dropout Report] --> B[CL wrapper allocates working file members]
  B --> C[Panel entry authorisation check SCHUCT and SGM580]
  C --> D[Panel shows school, course unit, months, report flags]
  D --> E{User accepts Cmd07}
  E -->|Cmd01 Return| F[CL wrapper releases members]
  E -->|No| D
  E -->|Yes| G[Validate school ERR01, course unit ERR02/ERR16/ERR18]
  G -->|invalid| H[Show error, re-display]
  H --> D
  G -->|valid| I[Validate months ERR09 to ERR14 and report selection ERR03]
  I -->|invalid| H
  I -->|valid| J[Validate run at date/time ERR05 to ERR08]
  J -->|invalid| H
  J -->|valid| K[Write single school and course unit selections to working lists]
  K --> L[Submit batch job RET_RPT immediate or scheduled]
  L --> M[Batch job builds date window on class master]
  M --> N[Extractor expands all schools and all course units]
  N --> O[Extractor loads matching class records to working file]
  O --> P[Run selected report programs in fixed sequence]
  P --> Q[Release all working members, spool reports]
```

## 6. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course unit must exist in the course unit master | ERR02, screen re-displayed |
| V-03 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR05, screen re-displayed |
| V-04 | Run at Date must not be earlier than the current date | ERR06, screen re-displayed |
| V-05 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR07, screen re-displayed |
| V-06 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR08, screen re-displayed |
| V-07 | Start From Commencement Month must not be blank | ERR09, screen re-displayed |
| V-08 | Start From Commencement Month must be a valid YYYYMM year-month (format and year range) | ERR10, screen re-displayed |
| V-09 | Report Month As At must not be blank | ERR11, screen re-displayed |
| V-10 | Report Month As At must be a valid YYYYMM year-month (format and year range) | ERR12, screen re-displayed |
| V-11 | Month As At must be greater than the commencement month | ERR13, screen re-displayed |
| V-12 | Month difference must not exceed 12 months (within an 88-month window) | ERR14, screen re-displayed |
| V-13 | At least one of the five report flags must be X | ERR03, screen re-displayed |
| V-14 | Selected course unit's course code must not be found on the SGMCCT list | ERR18, screen re-displayed |
| V-15 | User must have base access to the course unit's base (unless SCHUCT level A) | ERR16, screen re-displayed |
| V-16 | User must be authorised to access the selected school(s) | ERR15 (defined in error table; upstream check commented in staged source) |

## 7. Data Entities

| Entity (business term) | Staged physical file | Role in this module |
|---|---|---|
| SCHOOL (school master) | TBLSTR | School existence check; all-schools loop source |
| COURSE_UNIT (course unit master) | SGMCCUL1 | Course unit existence check (panel) |
| COURSE_UNIT_ALT (course unit by course) | SGMCCUL2 | Batch all-course-unit expansion |
| COURSE_BY_BASE (course master by base) | SGMCCTL3 | Batch all-course-unit expansion |
| BASE (base master) | SGMBSE | Batch all-course-unit expansion (major base filter) |
| COURSE_CONTROL (course control table) | SGMCCT | Blocked-list check on selected course unit's course code |
| CLASS_MASTER (class master) | SGMCLS | Date-windowed source of extracted class records |
| SCHOOL_USER_CONTROL | SCHUCT | Entry authorisation gate and subscription level (A/S) |
| BASE_ACCESS (school base permission) | SCHCPD | Per-base user access check (ERR16) |
| WORKING_COURSE_UNIT_LIST | WRKDPT | Carries selected course units from panel to batch job |
| WORKING_SCHOOL_LIST | WRKDLC | Carries selected schools from panel to batch job |
| WORKING_CLASS_LIST | WRKDBT | Extracted class records for the reports |
| WORKING_SCAN_FILES | WRKSCN (+ LF WRKSCNL1/WRKSCNL2) | Working files prepared by the batch job for the report programs |
| MENU_CONTROL | MENUCTL | Screen text; run-queue resolution (queue ref 9322) |
| MENU_PREFERENCE | MENUPRF | User's menu user number |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST626 | Panel program (validation, selection, authorisation gate) | Available (staged) |
| SST626CL | CL entry wrapper (members, submit, cleanup) | Available (staged) |
| SST627 | Batch extractor (expand selections, load WRKDBT) | Available (staged) |
| SST627JQ | Batch job wrapper (date window, report dispatch) | Available (staged) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course-unit selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST635 | Report 1/2 extraction (batch) | Not found |
| SST634 | Report 1 print: Active Students Count By Course Unit, Comm. Mth, School | Not found |
| SST748 | Report 2 print: same, termly | Not found |
| SST637 | Report 3 extraction (batch) | Not found |
| SST636 | Report 3 print: Active Students Count By Teacher # | Not found |
| SST629 | Report 4/5 extraction (student class records, As-At period) | Not found |
| SST630 | Report 4 print: Dropout By Course Unit (Last 3 months) | Not found |
| SST631 | Report 5 print: Dropout By Teacher # (Last 3 months) | Not found |
| SGM580 | School user authority check (panel entry) | Available (staged family; SCSRC) |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| MBRGET / ADDMBR / ZAPMBR / ADDLFMBR | Working-file member allocation / release | Not found |
| MENU16 | Run-queue resolution for the batch job (queue ref 9322) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM525 | Date format validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat / calendar check | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format change | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD/DMY) | Available (CTLSRC) |
| DATGET | System date retrieval | Available (CTLSRC) |
| DATE10 | Screen date with century | Available (CTLSRC) |

### Database Files Used

| File | Mode | Used By |
|---|---|---|
| SST626FM | Workstation | SST626 |
| TBLSTR | Keyed read | SST626, SST627 |
| SGMCCUL1 | Keyed read | SST626 |
| SGMCCT | Keyed read | SST626 |
| SCHCPD | Keyed read | SST626, SST627 |
| SCHUCT | Keyed read | SST626, SST627 |
| MENUCTL | Read | SST626 |
| MENUPRF | Read | SST626, SST627 |
| WRKDLC | Update / read (working member) | SST626, SST627, SST627JQ |
| WRKDPT | Update / read (working member) | SST626, SST627, SST627JQ |
| SGMBSE | Read (sequential by base) | SST627 |
| SGMCCTL3 | Keyed read | SST627 |
| SGMCCUL2 | Keyed read | SST627 |
| SGMCLS | Read through query file | SST627 (opened by SST627JQ OPNQRYF) |
| WRKDBT | Update / read (working member) | SST627, SST627JQ |
| WRKSCN / WRKSCNL1 / WRKSCNL2 | Working member (+ LF members) | SST627JQ (for report programs) |
| SCHUAL | (spec present, usage commented) | SST626, SST627 (commented) |

## 9. Security and Authorization

- **Entry gate:** at panel initialisation the user's menu user number is chained on
  SCHUCT. Listed users trigger the SGM580 school-user authority check (program
  'SST626', group 'SCH', minimum level 9) and then the panel exits; unlisted users
  proceed (see BR-018). The business intent of the SCHUCT gate is Unable to determine
  from source code.
- **Base access:** for unlisted users whose subscription level is not A, the selected
  course unit's base must be held by the user (SCHCPD), else ERR16.
- **School authorisation (ERR15):** the SGM527/SCHUAL check added by the 220212 change
  is commented out in both the panel and the batch extractor, while the active OUTCDA
  gate is never set; whether users are really restricted to authorised schools cannot
  be determined from the staged files.
- The batch chain (SST627JQ, SST627, report programs) performs no further re-check
  beyond the extractor's all-course-unit expansion, which is itself driven by the
  user's SCHUCT/SCHCPD records.

## 10. Error Messages

| No. | Message (exact, from SST626.RPG error table) |
|---|---|
| 01 | School selected does not exist. |
| 02 | Course unit selected does not exist. |
| 03 | At least one report must be selected. |
| 04 | Please use 'X' only |
| 05 | Invalid Run at Date entered. |
| 06 | Run at Date cannot be before Current Date. |
| 07 | Run at Time can only be 0 if the Run at Date is blank. |
| 08 | Invalid Run at Time entered. |
| 09 | Commencement month start from must not be blank ! |
| 10 | Commencement month must be in YYYYMM format. |
| 11 | Month as at must not be blank ! |
| 12 | Month as at must be in YYYYMM format. |
| 13 | Month as at must be greater than commencement month. |
| 14 | Months difference must not be greater than 12 months. |
| 15 | You are not authorised to access this school. |
| 16 | You are not authorised to access this course unit. |
| 17 | You are not authorised to access course base. |
| 18 | Course code does not exist for course unit selected. |

ERR04 ("Please use 'X' only") and ERR17 ("You are not authorised to access course
base.") are defined in the error table but are not referenced by the staged code paths
documented here.

## 11. Known Gaps and Business Risks

- **Report programs not staged:** SST634, SST635, SST636, SST637, SST629, SST630,
  SST631 and SST748 are called by SST627JQ but are not in the staged source; the
  content, layout and calculations of all five reports are Unable to determine from
  source code (only the report titles from the screen and the CLP comments are known).
- **SCHUCT entry gate unclear:** users found on SCHUCT are passed to SGM580 and then
  the panel exits; why (and what SGM580 returns in the success case) is Unable to
  determine from source code.
- **School authorisation gate untraceable (ERR15):** the SGM527 call is commented out
  while the OUTCDA gate is active and the flag is never set; whether the all-schools
  expansion actually filters schools at present cannot be determined from the staged
  files.
- **ERR04/ERR15/ERR17 dead messages:** defined in the error table without a live
  trigger in the staged code.
- File layouts (DDS) for SGMCCUL1/2, SGMCCTL3, SGMBSE, SGMCCT, SGMCLS, SCHUCT, SCHCPD,
  WRKDBT, WRKSCN are not staged; field names and roles rest on RPG usage only.

## 12. Considerations for Modernisation

- Re-activate or replace the commented SGM527/SCHUAL school-authorisation check so
  ERR15 is enforced deterministically (or remove the dead gate and message).
- Document and rework the SCHUCT/SGM580 entry gate so its intent is explicit.
- Replace the per-request working-file members (MBRGET/ADDMBR/ZAPMBR/ADDLFMBR) and the
  OPNQRYF query-file pattern with a transaction-scoped parameter object and a
  parameterised query.
- Surface batch completion status (spool available / failed) back to the requesting
  user; the submission is fire-and-forget.
- Recover or rebuild the missing report program sources (SST634/635/636/637/629/630/
  631/748) for migration.

---

*End of SST626 Business Rules Wiki -- Business View v2.0, module S542.*
