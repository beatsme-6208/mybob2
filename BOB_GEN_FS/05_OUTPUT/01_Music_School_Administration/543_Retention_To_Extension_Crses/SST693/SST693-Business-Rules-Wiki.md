# Student Retention to Extension Courses
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Student Retention to Extension
Courses** module (module S543, primary program SST693). It is written in plain
business language for functional readers; program identifiers appear only where
they are the evidence source. Every rule is traceable to the staged source files
listed in Appendix B of the Functional Specification.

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

The Student Retention to Extension Courses module lets a school administration
user measure how many students, after completing a class in a Commencement Month,
go on to take an "extension" (advancement) course class by a later Student End
Month. The user enters a Commencement Month (YYYYMM), a Student End Month
(YYYYMM, defaults to the current system year-month and must be later, within 12
months), optionally a single School (or multi-select), a single Course Unit (or
multi-select), and optionally a Teacher number. The user selects which of four
reports to produce (mark with X): (1) Details report, (2) Summary report by
school and teachers, (3) Summary report by teacher, (4) Summary report by course
unit to school. On Accept, one batch job (SST694JQ) is submitted (possibly
scheduled for a later date/time). The batch job extracts the class master records
commencing in the Commencement Month (the shared extractor SST627 also expands
blank selections to "all schools / all authorised course units"), then a second
stage program (SST694) finds, for each such class, the students whose enrolment in
that class ended in the Student End Month, looks up the students' subsequent class
records, and records up to three "advancement" matches (next class, next course
unit, next teacher) per student where the next course unit is related to the
original selection. The four report programs themselves are not staged (see Known
Gaps).

## 2. How to Access This Module

- Menu name: **Student Retention to Extension Courses** (module S543; screen title
  text "Student Retention to Extension Courses").
- The module is entered through CL wrapper SST693CL, which allocates working-file
  members, overrides them, calls panel program SST693, and submits/cleans up on
  exit.
- Screen SST693FM shows: School (3 digits, blank = all authorised schools), Course
  Unit (8 alphanumeric, blank = all), Teacher # (5 digits, blank = all teachers,
  name shown after a valid entry), Commencement Month (YYYYMM, no default),
  Student End Month (YYYYMM, defaults to the current system year-month), four
  report selection flags (each an X field), Run at Date (DD/MM/YYYY), Run at Time
  (HH:MM:SS).
- Operator keys: Cmd01 = Return, Cmd02 = Multi School (sub-screen SST632),
  Cmd04 = Multi Course Unit (sub-screen SST633), Cmd06 = Search Teacher # (no
  handler visible in the staged RPG, see Known Gaps), Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SST693-User-Stories.md`):

1. US-001 -- Request retention-to-extension reports for a period with scope
2. US-002 -- Multi-select schools or course units
3. US-003 -- Restrict the reports to one teacher
4. US-004 -- Choose which of the four reports to produce
5. US-005 -- Schedule the reports for a later run date and time
6. US-006 -- Receive the reports as a batch job without tying up the workstation

## 4. Business Rules

### BR-001: Commencement Month is mandatory and must be a valid year-month
The field is user-entered (no default). A zero/blank value stops processing with
"Commencement month start from must not be blank !" (ERR09). A value that is not a
valid year-month is rejected with "Commencement month must be in YYYYMM format."
(ERR10); the shared year-range validator (DAT506) can reject it with its own text.
Source: SST693.RPG (WFRYM validation, ERR,9/ERR,10 moves, CALL SGM525/DAT506);
error table lines 593-594.

### BR-002: Student End Month is mandatory, must be a valid year-month, and defaults to the current system year-month
The field is pre-filled with the current system year-month (DATE10 + DAT507 in
INIT: system date DMY-to-YMD, divided by 100). A zero/blank value gives "Student
end month must not be blank !" (ERR11); a bad format gives "Student end month
must be in YYYYMM format." (ERR12); the year-range validator (DAT506) can reject
it with its own text.
Source: SST693.RPG (WENYM validation, INIT default); error table lines 595-596.

### BR-003: Student End Month must be later than the Commencement Month
A Student End Month that is not greater than the Commencement Month is rejected
with "Student end month must be > commencement month." (ERR13).
Source: SST693.RPG (WENYM IFLT WFRYM check); error table line 597.

### BR-004: The period must not exceed 12 months
The month difference (Student End Month minus Commencement Month, reduced by whole
88-month cycles) must not be greater than 12; otherwise "Months difference must
not be greater than 12 months." (ERR14).
Source: SST693.RPG (WMDIFF SUB/DOWGT 88/IFGT 12 block); error table line 598.

### BR-005: At least one report must be selected
If none of the four report flags is X, processing stops with "At least one report
must be selected." (ERR03).
Source: SST693.RPG (WREP1..WREP4 all-not-X check); error table line 587.

### BR-006: The entered school must exist; blank means all schools
When a single school is entered it is checked against the school master (TBLSTR);
a school that does not exist is rejected with "School selected does not exist."
(ERR01) and its name is not displayed. A blank school means all authorised
schools (expanded by the shared batch extractor, see BR-012).
Source: SST693.RPG (CHKSTR); error table line 585; SST627.RPG (all-schools loop,
shared extractor staged in the S542 folder).

### BR-007: The entered course unit must exist; blank means all course units
When a single course unit is entered it is matched against the course unit master
(SGMCCUL1) by course unit number; a course unit that does not exist is rejected
with "Course unit selected does not exist." (ERR02) and its description is not
displayed. A blank course unit means all (see BR-012 for the batch expansion).
Source: SST693.RPG (CHKCRU); error table line 586; SST627.RPG (all-course-units
loop).

### BR-008: The selected course unit must not carry a course code on the blocked list
When a course unit exists, the course code derived from it is looked up in the
course control table (SGMCCT); if a record is found the selection is rejected with
"Course code does not exist for course unit selected." (ERR18). (The business
meaning of the SGMCCT table is not documented in the staged source.)
Source: SST693.RPG (CHKCRU, SGCNUM CHAINSGMCCT 91 -> ERR,18); error table line 602.

### BR-009: Base access to the selected course unit is checked
For users who are not on the school user control list (SCHUCT) and whose
subscription level is not A, the user must have base access to the course unit's
base -- otherwise "You are not authorised to access this course unit." (ERR19) is
shown. Users found on SCHUCT with subscription level A skip this check.
Source: SST693.RPG (INIT SCHUCT chain, indicator 51 from SUSBSL; CHKCRU KEYS2
CHAINSCHCPD -> ERR,19); error table line 603.

### BR-010: Teacher # must be valid when entered; blank means all teachers
The Teacher number is optional. When entered (non-zero) it is chained against the
teacher master (STCMST); a teacher that does not exist is rejected with "Teacher
# is not valid." (ERR16) and the teacher name field is blanked. When valid, the
shared name-assembly utility (ARR004) fills the teacher name display (first,
last, other name parts). In the batch stage, when a teacher was entered, only
classes whose schedule carries that teacher are processed (other classes are
skipped).
Source: SST693.RPG (WTCNUM CHAINSTCMST -> ERR,16; CALL ARR004); error table line
600; SST694.RPG (SCJTCH ANDNE WTCHN skip).

### BR-011: School-level authorisation (ERR15) is defined but its check is commented out
The error table carries "You are not authorised to access this school." (ERR15)
and the 220212 change added a sales-team/staff access check, but the SGM527 call
and the SCHUAL chain that would raise ERR15 are commented out in the staged
source (both in the panel CHKSTR and in the shared batch all-schools loop), while
the active OUTCDA gate is never set. The live enforcement cannot be traced from
the staged files (see Known Gaps).
Source: SST693.RPG / SST627.RPG (commented SGM527/OUTCDA blocks); error table
line 599.

### BR-012: Batch expansion of "all schools" and "all course units" (shared extractor)
In the batch job, when the school flag is N (blank school at the panel), the
shared extractor (SST627, staged with the S542 module) loops the school master
(TBLSTR) and writes every school that passes the authorisation-flag gate (see
BR-011) to the working school list. When the course unit flag is N (blank course
unit), the extractor builds the working course-unit list from the user's
authorised bases (SCHUCT subscription level A or S; base loop; SCHCPD skip for
level S; courses by base; course units by course). Full logic is documented in
the S542 Business Rules Wiki (BR-013).
Source: SST694JQ.CLP (CALL SST627 PARM(&MTRNUM &MCRSEU)); SST627.RPG.

### BR-013: Classes are extracted by commencement date in the Commencement Month
The batch job converts the Commencement Month to its first day (YYYYMM*100+01)
and its 31st (YYYYMM*100+31) and opens the class master (SGMCLS) through a query
file that keeps only classes whose commencement date falls inside that window;
the extractor then copies the matching classes (school, class number,
commencement date, course unit) into the working class list for the selected
scope. Note: the window is built from the Commencement Month only (the Student
End Month is not part of this window; see BR-014 and the Technical note in the
Functional Specification).
Source: SST694JQ.CLP (FRDATE/ENDATE from &FRYM, OPNQRYF on SGMCLS); SST627.RPG.

### BR-014: Student records ending in the Student End Month are collected per extracted class
The second-stage program (SST694) converts the Student End Month to its first day
and 31st. For each extracted class it reads the student class records for that
class and keeps records whose class end date falls inside the Student End Month
window (records with an empty end date are skipped). Each kept record becomes a
working row carrying: school number, the completed class number, its commencement
month, its commencement and end dates, the course unit (number, name, code) of
the class, the student's base details (base, subscription, category, school,
course name) from the course control table when available, and the student
number.
Source: SST694.RPG (STREND window; SSTMTML2 loop, SSMCED *GE WSTRD *AND *LE
WENDD; WRITERWRKSSN).

### BR-015: The teacher of the completed class is recorded, filtered when a teacher was requested
For each extracted class, the class schedule file (SGMCLJL1) is searched for a
schedule entry covering the Student End Month window; the first match provides
the class's start date, start time, day of week and teacher number for the
working row. If a Teacher number was entered at the panel and the found teacher
differs from it, the class is skipped entirely (no students collected for it).
Source: SST694.RPG (SGMCLJL1 loop, SCJEDT/SCJSDT window test, WTCHN filter).

### BR-016: Up to three advancement matches are recorded per retained student
For each collected student, the program reads all of that student's class
records (SSTMTML1) whose class start date is after the end date of the completed
class. A record is counted as an "advancement match" when: the next class exists
in the class master (SGMCLS); the next course unit is not the same as the
completed one; and the pair (original course unit, next course unit) is found in
the course-unit-advance lookup file (WRKDBA). Up to the first three matches are
stored on the student's working row (next commencement month, next class, next
course unit, and the teacher of the next class from its schedule). A student
with no match keeps zero advancement fields.
Source: SST694.RPG (SSTMTML1 loop, SSMCSD ANDGT SSNCED, SGMCLS chain, CSECVN
CHAINWRKDBA, SSN001-SSN012 storage, UPDATRWRKSSN).

### BR-017: The course-unit-advance lookup is built from the selected course units
Before matching, the program builds the advance lookup file (WRKDBA) from the
working course-unit list: for every selected course unit it adds every
course-unit conversion/advance record found in the advance-conversion file
(SGMCCV) addressed by the course unit, plus the course unit itself (from the
course unit master SGMCCU). A commented-out block (06083) would additionally have
added records from a course-unit-advance detail file (SGMCUA); that source is
present as a file spec but the loop is commented out, so the contribution of
SGMCUA is Unable to determine from source code (see Known Gaps).
Source: SST694.RPG (WRKDPT loops, SGMCCV/SGMCCU reads into WRKDBA, commented
SGMCUA block).

### BR-018: One batch job per accepted request
On Accept the CL wrapper submits a single job named SST694JQ carrying the
selection flags, the period, the teacher and the working member name; if a run-at
date was entered the job is scheduled with SCDDATE/SCDTIME, otherwise it runs
immediately. The run queue comes from the menu control utility (MENU16, option
value 8228) and the submission is announced with a job queue message (MSGJOBQ,
job 'SST694JQ' or 'SST694').
Source: SST693CL.CLP (MENU16 8228, SBMJOB SST694JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-019: The selected reports are produced in a fixed sequence
Within the batch job, after both extraction stages: if report 1 is selected, the
student working file is opened sorted by school, course unit, commencement month,
teacher and class, and the details report program (SST695) runs; if report 2, 3
or 4 is selected, a summary build program (SST697) runs first (with the student
file opened sorted by school, course unit, commencement month, teacher, class and
course unit), and then report 2 (SST696, summary by school/teachers), report 3
(SST698, summary by teacher) or report 4 (SST699, summary by course unit to
school) prints, each with its own sorted view of the working class list. The
report programs themselves are not staged; their internal logic is Unable to
determine from source code.
Source: SST694JQ.CLP (REP1/REP2/REP3/REP4 IF blocks, OPNQRYF views, CALLs).

### BR-020: Entry authorisation via SGM580 for users on the school user control list
At panel initialisation the user's menu user number is looked up in the school
user control file (SCHUCT). If the user is on the list, the shared school-user
authority program (SGM580) is called with user group 'SCH', minimum level 9 and
program name 'SST693', after which the panel exits without displaying the screen.
Users not on the list proceed to the screen (with the base-access rule of BR-009
applying when their subscription level is not A). The business intent of the
SCHUCT gate (why the panel exits after SGM580 for listed users) is Unable to
determine from source code.
Source: SST693.RPG (INIT: CHAINSCHUCT, CALL SGM580 PARM 'SCH'/9/'SST693', GOTO END).

### BR-021: Working members are created and released at both ends
The CL wrapper allocates the member (MBRGET) and adds it to the working
course-unit and school lists (ADDMBR); the batch job additionally creates members
(and LF members) for the working class list, advance lookup, student list and
post-processing files. On cancel the panel path deletes the two list members; the
batch job always deletes all eight members and removes overrides on completion.
Source: SST693CL.CLP (MBRGET/ADDMBR/ZAPMBR); SST694JQ.CLP (ADDMBR/ADDLFMBR/
ZAPMBR x8).

## 5. Process Flow

```
flowchart TD
  A[User selects menu Student Retention to Extension Courses] --> B[CL wrapper allocates working file members]
  B --> C[Panel entry authorisation check SCHUCT and SGM580]
  C --> D[Panel shows school, course unit, teacher, months, report flags]
  D --> E{User accepts Cmd07}
  E -->|Cmd01 Return| F[CL wrapper releases members]
  E -->|No| D
  E -->|Yes| G[Validate school ERR01, course unit ERR02/ERR18/ERR19, teacher ERR16]
  G -->|invalid| H[Show error, re-display]
  H --> D
  G -->|valid| I[Validate months ERR09 to ERR14 and report selection ERR03]
  I -->|invalid| H
  I -->|valid| J[Validate run at date/time ERR05 to ERR08]
  J -->|invalid| H
  J -->|valid| K[Write single selections to working lists]
  K --> L[Submit batch job SST694JQ immediate or scheduled]
  L --> M[Batch job opens class master windowed on commencement month]
  M --> N[Shared extractor expands all schools and all course units, loads class records]
  N --> O[Second stage collects students ending in end month, records teacher]
  O --> P[Build course unit advance lookup, match up to 3 advancement records per student]
  P --> Q[Run selected report programs in fixed sequence]
  Q --> R[Release all working members, spool reports]
```

## 6. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course unit must exist in the course unit master | ERR02, screen re-displayed |
| V-03 | Entered Teacher # must exist in the teacher master (when non-zero) | ERR16, screen re-displayed |
| V-04 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR05, screen re-displayed |
| V-05 | Run at Date must not be earlier than the current date | ERR06, screen re-displayed |
| V-06 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR07, screen re-displayed |
| V-07 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR08, screen re-displayed |
| V-08 | Commencement Month must not be blank/zero | ERR09, screen re-displayed |
| V-09 | Commencement Month must be a valid YYYYMM year-month (format and year range) | ERR10, screen re-displayed |
| V-10 | Student End Month must not be blank/zero | ERR11, screen re-displayed |
| V-11 | Student End Month must be a valid YYYYMM year-month (format and year range) | ERR12, screen re-displayed |
| V-12 | Student End Month must be greater than the Commencement Month | ERR13, screen re-displayed |
| V-13 | Month difference must not exceed 12 months (within an 88-month window) | ERR14, screen re-displayed |
| V-14 | At least one of the four report flags must be X | ERR03, screen re-displayed |
| V-15 | Selected course unit's course code must not be found on the SGMCCT list | ERR18, screen re-displayed |
| V-16 | User must have base access to the course unit's base (unless SCHUCT level A) | ERR19, screen re-displayed |
| V-17 | User must be authorised to access the selected school(s) | ERR15 (defined in error table; upstream check commented in staged source) |

## 7. Data Entities

| Entity (business term) | Staged physical file | Role in this module |
|---|---|---|
| SCHOOL (school master) | TBLSTR | School existence check; all-schools loop source |
| COURSE_UNIT (course unit master) | SGMCCUL1 | Course unit existence check (panel) |
| COURSE_UNIT_MASTER2 (course unit master used by batch) | SGMCCU | Second-stage enrichment and self-match in the advance lookup |
| COURSE_CONTROL (course control table) | SGMCCT | Blocked-list check on selected course unit's course code (ERR18); base detail enrichment in second stage |
| COURSE_BY_BASE (course master by base) | SGMCCTL3 | Batch all-course-unit expansion (shared extractor) |
| BASE (base master) | SGMBSE | Batch all-course-unit expansion (shared extractor) |
| TEACHER (teacher master) | STCMST | Teacher # existence check and name assembly |
| CLASS_MASTER (class master) | SGMCLS | Date-windowed source of extracted classes; existence check for next classes |
| CLASS_SCHEDULE (class schedule/joining list) | SGMCLJL1 | Teacher, start date/time and day of week of a class |
| STUDENT_CLASS_RECORDS (student class master lists) | SSTMTML1 / SSTMTML2 | SSTMTML2: students per class (ended in end month); SSTMTML1: class records per student (advancement search) |
| COURSE_UNIT_CONVERSION (advance/conversion detail) | SGMCCV | Advance lookup: course units each selected unit converts to |
| COURSE_UNIT_ADVANCE (advance detail, commented) | SGMCUA | File spec present, contribution loop commented out |
| SCHOOL_USER_CONTROL | SCHUCT | Entry authorisation gate and subscription level (A/S) |
| BASE_ACCESS (school base permission) | SCHCPD | Per-base user access check (ERR19) |
| WORKING_COURSE_UNIT_LIST | WRKDPT | Carries selected course units from panel to batch job; drives advance lookup build |
| WORKING_SCHOOL_LIST | WRKDLC | Carries selected schools from panel to batch job |
| WORKING_CLASS_LIST | WRKDBT | Extracted class records (shared extractor SST627) |
| WORKING_ADVANCE_LOOKUP | WRKDBA | Pairs (original course unit, candidate next course unit) for advancement matching |
| WORKING_STUDENT_LIST | WRKSSN | Retained students with teacher and up to 3 advancement matches |
| WORKING_POST_FILES | WRKPST (+ LF WRKPSTL1), WRKDBTL3 | Created/overridden by the batch job for the report programs |
| MENU_CONTROL | MENUCTL | Screen text; run-queue resolution (queue ref 8228) |
| MENU_PREFERENCE | MENUPRF | User's menu user number |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST693 | Panel program (validation, selection, authorisation gate) | Available (staged) |
| SST693CL | CL entry wrapper (members, submit, cleanup) | Available (staged) |
| SST694 | Second-stage batch extractor (students, advance lookup, matches) | Available (staged) |
| SST694JQ | Batch job wrapper (windows, working members, report dispatch) | Available (staged) |
| SST627 | Shared first-stage extractor (expand selections, load WRKDBT) | Available (staged in the S542 module folder) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course-unit selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST695 | Report 1 print: Details report | Not found |
| SST697 | Summary build (reports 2/3/4) | Not found |
| SST696 | Report 2 print: Summary by school, teachers | Not found |
| SST698 | Report 3 print: Summary by teacher | Not found |
| SST699 | Report 4 print: Summary by course unit to school | Not found |
| SGM580 | School user authority check (panel entry) | Available (SCSRC) |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS); call commented out in staged source |
| ARR004 | Teacher name assembly (panel display) | Available (staged in _SUBPROGRAMS, FASRC) |
| MBRGET / ADDMBR / ZAPMBR / ADDLFMBR | Working-file member allocation / release | Not found |
| MENU16 | Run-queue resolution for the batch job (queue ref 8228) | Available (CTLSRC) |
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
| SST693FM | Workstation | SST693 |
| TBLSTR | Keyed read | SST693, SST627 |
| SGMCCUL1 | Keyed read | SST693 |
| SGMCCT | Keyed read | SST693, SST694 |
| STCMST | Keyed read | SST693 |
| SCHCPD | Keyed read | SST693, SST627 |
| SCHUCT | Keyed read | SST693, SST627 |
| MENUCTL | Read | SST693 |
| MENUPRF | Read | SST693, SST627 |
| WRKDLC | Update / read (working member) | SST693, SST627, SST694JQ |
| WRKDPT | Update / read (working member) | SST693, SST627, SST694 |
| SGMCLS | Read through query file; keyed read | SST627 (query window), SST694 (next-class existence) |
| SGMCLJL1 | Keyed read (class number) | SST694 |
| SSTMTML1 | Keyed read (student number) | SST694 |
| SSTMTML2 | Keyed read (class number) | SST694 |
| SGMCCU | Keyed read (course unit) | SST694 |
| SGMCCV | Keyed read (course unit) | SST694 |
| SGMCUA | (spec present, usage commented) | SST694 (commented) |
| WRKDBT | Read / clear (working member) | SST627, SST694, SST694JQ |
| WRKDBA | Update / read (working member) | SST694 |
| WRKSSN | Update / read (working member) | SST694, SST694JQ |
| WRKPST / WRKPSTL1 / WRKDBTL3 | Working member (+ LF members) | SST694JQ (for report programs) |
| SCHUAL | (spec present, usage commented) | SST693, SST627 (commented) |
| SGMBSE / SGMCCTL3 / SGMCCUL2 | Read | SST627 (shared expansion) |

## 9. Security and Authorization

- **Entry gate:** at panel initialisation the user's menu user number is chained
  on SCHUCT. Listed users trigger the SGM580 school-user authority check (user
  group 'SCH', minimum level 9, program 'SST693') and then the panel exits;
  unlisted users proceed (see BR-020). The business intent of the SCHUCT gate is
  Unable to determine from source code.
- **Base access:** for unlisted users whose subscription level is not A, the
  selected course unit's base must be held (SCHCPD), else ERR19.
- **School authorisation (ERR15):** the SGM527/SCHUAL check (220212 change) is
  commented out in the panel and in the shared batch extractor, while the active
  OUTCDA gate is never set; whether users are really restricted to authorised
  schools cannot be determined from the staged files.
- The CL wrapper performs no SGM580/GETUSR call. The batch chain performs no
  further re-check beyond the shared extractor's authorisation-driven
  all-course-unit expansion.

## 10. Error Messages

| No. | Message (exact, from SST693.RPG error table) |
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
| 11 | Student end month must not be blank ! |
| 12 | Student end month must be in YYYYMM format. |
| 13 | Student end month must be > commencement month. |
| 14 | Months difference must not be greater than 12 months. |
| 15 | You are not authorised to access this school. |
| 16 | Teacher # is not valid. |
| 17 | You are not authorised to access course base. |
| 18 | Course code does not exist for course unit selected. |
| 19 | You are not authorised to access this course unit. |

ERR04 ("Please use 'X' only"), ERR15 and ERR17 are defined in the error table but
are not referenced by the staged code paths documented here (ERR15's trigger is
commented out).

## 11. Known Gaps and Business Risks

- **Report programs not staged:** SST695, SST696, SST697, SST698 and SST699 are
  called by SST694JQ but are not in the staged source; the content, layout and
  calculations of all four reports are Unable to determine from source code (only
  the report titles from the screen and the CLP comments are known).
- **SGMCUA contribution dead:** the file spec for SGMCUA (course-unit advance
  detail, added 06083) is present but its WRKDBA population loop is commented out;
  whether the advance lookup should include those records is Unable to determine
  from source code.
- **SCHUCT entry gate unclear:** users found on SCHUCT are passed to SGM580 and
  then the panel exits; why (and what SGM580 returns in the success case) is
  Unable to determine from source code.
- **School authorisation gate untraceable (ERR15):** the SGM527 call is commented
  out while the OUTCDA gate is active and the flag is never set.
- **Cmd06 Search Teacher #:** the screen displays "Cmd 06 = Search Teacher#"
  (CF06) but no corresponding command handler is visible in the staged SST693
  C-spec; the teacher name is only shown as a side effect of a successful teacher
  chain during Accept validation. The live behaviour of Cmd06 is Unable to
  determine from source code.
- **Window built from Commencement Month only:** the class extraction window in
  SST694JQ uses the first and 31st day of the Commencement Month (both derived
  from &FRYM); whether this is intentional (classes commencing in that month,
  whose students then end by the Student End Month) is the only consistent
  reading of the source, but the intent is not documented.
- File layouts (DDS) for the master and working files are not staged; field names
  and roles rest on RPG usage only.

## 12. Considerations for Modernisation

- Re-activate or replace the commented SGM527/SCHUAL school-authorisation check
  so ERR15 is enforced deterministically (or remove the dead gate and message).
- Decide and document whether the SGMCUA advance records should feed the lookup
  (re-activate or delete the commented block).
- Implement or remove the Cmd06 Search Teacher # function.
- Document the intended meaning of the two-month window (commencement month for
  class extraction vs student end month for completion) in the report
  specification.
- Replace the per-request working-file members and the OPNQRYF query-file pattern
  with a transaction-scoped parameter object and parameterised queries.
- Surface batch completion status (spool available / failed) back to the
  requesting user; the submission is fire-and-forget.
- Recover or rebuild the missing report program sources (SST695-699) for
  migration.

---

*End of SST693 Business Rules Wiki -- Business View v2.0, module S543.*
