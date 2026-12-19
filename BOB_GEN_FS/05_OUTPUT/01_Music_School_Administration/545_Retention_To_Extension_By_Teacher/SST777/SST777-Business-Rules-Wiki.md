# Retention to Extension Course By Teacher
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Retention to Extension Course
By Teacher** module (module S545, primary program SST777). It is written in
plain business language for functional readers; program identifiers appear
only where they are the evidence source. Every rule is traceable to the
staged source files listed in Appendix B of the Functional Specification.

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

The Retention to Extension Course By Teacher module produces up to three
spooled reports answering one question: for students whose class records fall
in a chosen range of commencement months (and optionally for one teacher and
one school base and/or one course unit), which "extension" class did the
student subsequently join in a candidate course unit. The user selects the
School Base (blank = all schools, single number, or multi-select via a
subfile), the Course Unit (blank = all, single code, or multi-select via a
subfile), an optional Teacher number, the Commencement Month From/To (YYYYMM),
the run-at date/time, and one or both reports: (1) a details report and
(2) a summary report by School Base, Teacher. On Accept, the CL wrapper
(SST777CL) submits one batch job (SST778JQ) carrying the selection, a working
member name and the report flags. The job allocates a family of working-file
members (class records, student class extracts, candidate course units,
advance lists and two report work files plus their logical-file views), opens
the class master (SGMCLS) as a query view for classes whose activity date
falls in the From..To window, calls the (not staged) class-extractor SST781
with the teacher number, then runs the extraction program SST778. SST778
builds, per selected school base / course unit, the student-class records
(retention side) whose class end date falls inside the selected teacher's
class month window, builds the candidate extension course-unit set (the
selected units, the class units attached to them, and the "advance-to" units
of the selected units), and for each retention record finds, among that
candidate set, up to three extension classes the same student started after
the retention class end date, recording each matched class's start date,
class, course unit and the class teacher of the extension class. Report 1
(details, sorted by SchoolBase/Teacher) is produced by SST779 and Report 2
(summary) by SST782 plus a second summary SST780; all four report/extraction
companion programs are not staged, so the exact printed content is Unable to
determine from source code.

## 2. How to Access This Module

- Menu name: **Retention to Extension Course By Teacher** (module S545, title
  from the program header text).
- Entered through CL wrapper SST777CL, which allocates two working members
  (school list, course-unit list), calls the panel SST777 and, on accept,
  submits the batch job.
- Screen SST777FM shows: School Base (number, blank = all; multi-select
  available), Course Unit (8-character code, blank = all; multi-select
  available), Teacher # (5 digits, blank = all teachers), Commencement Month
  From / To (YYYYMM), Report(s) Include: 1. Details report, 2. Summary report
  by School Base, Teacher, and Run at Date / Run at Time.
- Operator keys: Cmd01 = Return, Cmd02 = Multi School, Cmd04 = Multi Course
  Code, Cmd06 = Search Teacher# (displayed but no handler exists in the
  staged panel code), Cmd07 = Accept Selections.

## 3. User Stories

Short list (full text in `SST777-User-Stories.md`):

1. US-001 -- Select school base / course unit / teacher and commencement
   month range for the report
2. US-002 -- Use multi-selection subfiles for schools or course units
3. US-003 -- Schedule the report for a later run date and time
4. US-004 -- Receive the details report of retention-to-extension matches
5. US-005 -- Receive the summary report by school base and teacher

## 4. Business Rules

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
selected the panel write-protects the School Base field and the user must not
type a single number. Cmd04 opens the course-unit multi-selection subfile
(SST633) and write-protects the Course Unit field. On accept, when the
field is write-protected the panel does NOT re-write the working lists
(the subfile programs already populated them); when the field is free, the
panel writes either the single selected value or the full master (BR-001).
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

## 5. Process Flow

```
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

## 6. Validation Rules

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

## 7. Data Entities

| Entity (business term) | Staged physical file | Role in this module |
|---|---|---|
| SCHOOL (school master) | TBLSTR | Single-school validation/name; full list when blank |
| COURSE_UNIT (course unit master) | SGMCCUL1 | Single-unit validation/description; full list when blank |
| TEACHER (teacher master) | STCMST | Teacher # validation and name lookup |
| WORKING_SCHOOL_LIST | WRKDLC | Per-request selected schools (single, multi or all) |
| WORKING_COURSE_UNIT_LIST | WRKDPT | Per-request selected course units (single, multi or all) |
| CLASS_RECORD (teacher class work file) | WRKDBT | Extracted class records (SST781, not staged); report 2 source |
| STUDENT_CLASS_EXTRACT | WRKDBA | Candidate extension course units built by SST778 |
| STUDENT_DETAIL (retention match work file) | WRKSSN | Retention records with up to 3 extension matches |
| STUDENT_CLASS_L1 | SSTMTML1 | Student class records used for extension matching |
| STUDENT_CLASS_L2 | SSTMTML2 | Student class records used for the retention build |
| COURSE_UNIT_CLASS | SGMCCU | Unit lookup for retention records |
| COURSE_MASTER | SGMCCT | Course/base lookup fallback |
| COURSE_UNIT_CLASS_LIST | SGMCCV | Class units attached to a selected unit |
| CLASS_MASTER (query view) | SGMCLS | Class window (activity date in From..To) |
| CLASS_TEACHER_JOIN | SGMCLJL1 | Class teacher of extension classes |
| COURSE_UNIT_ADVANCE_TO | SGMCUA | Unit advance-to source (commented out in staged copy) |
| MENU_CONTROL | MENUCTL | Centre text; run-queue resolution (queue ref 8228) |
| MENU_PREFERENCE | MENUPRF | User's menu user number |
| SCHOOL_USER_ACCESS | *SCHUAL | Store-access check (commented out in staged copy, 24022) |
| REPORT_OUTPUT (WRKPST / WRKSCN / WRKEAN) | WRKPST, WRKSCN, WRKEAN | Report work files prepared by the job (report programs not staged) |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST777 | Panel program (selection, validation) | Available (staged) |
| SST777CL | CL entry wrapper (members, panel, submit) | Available (staged) |
| SST778 | Extraction/matching program (retention + extension) | Available (staged) |
| SST778JQ | Batch job wrapper (working files, class view, dispatch) | Available (staged) |
| SST781 | Teacher class-record extraction into WRKDBT | Not found |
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
| MENU16 | Run-queue resolution (queue ref 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM527 | Store-access check (school authorisation) | Available (staged in _SUBPROGRAMS); calls commented out in this module (24022) |

### Database Files Used

| File | Mode | Used By |
|---|---|---|
| SST777FM | Workstation | SST777 |
| TBLSTR | Keyed read / sequential read | SST777 |
| MENUCTL | Read (chain key 1) | SST777 |
| MENUPRF | Keyed read | SST777 |
| STCMST | Keyed read | SST777 |
| SGMCCUL1 | Keyed read / sequential read | SST777 |
| *SCHUAL | Keyed read (commented out, 24022) | SST777 |
| WRKDLC | Read/write (working member) | SST777 (writes), SST781 (reads) |
| WRKDPT | Read/write (working member) | SST777 (writes), SST778 (reads) |
| WRKDBT | Read/write (working member) | SST781 (writes), SST778 (reads), SST780 (source) |
| WRKDBA | Read/write (working member) | SST778 |
| WRKSSN | Read/write (working member) | SST778 (writes), SST779/SST782 (sources) |
| WRKPST, WRKSCN, WRKEAN | Working members (+L1/L3/L4 views) | SST778JQ (prepared; consumers not staged) |
| SGMCLS | Read through query view | SST778JQ (opens view), SST778 (reads) |
| SSTMTML1 | Keyed read | SST778 (extension match) |
| SSTMTML2 | Keyed read | SST778 (retention build) |
| SGMCCU | Keyed read | SST778 (unit lookup) |
| SGMCCT | Keyed read | SST778 (course fallback) |
| SGMCCV | Keyed read | SST778 (class units of selected unit) |
| SGMCLJL1 | Keyed read | SST778 (class teacher) |
| SGMCUA | Keyed read (commented out, 06083) | SST778 |

## 9. Security and Authorization

- **No panel/CL entry gate:** neither SST777 nor SST777CL performs an SGM580
  or GETUSR call; access is controlled at menu level and by IBM i object
  authority.
- **Store-access check disabled in this copy:** the per-user store/school
  access check (CHAIN *SCHUAL + CALL SGM527), added and later modified on
  24/02/2012, is commented out in the staged SST777 copy; the corresponding
  error text "You are not authorised to access this school." (ERR15) exists
  in the error table but no active code path sets it. Whether production
  builds enforce it is Unable to determine from source code.
- **Multi-select subfiles may carry their own authorisation:** SST632
  (staged) includes an SGM527 authorisation check for the schools it lists;
  the effect depends on the subfile program, which is staged and documented
  in the _SUBPROGRAMS inventory.

## 10. Error Messages

| No. | Message (exact, from SST777.RPG error table) |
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

Notes: ERR14 (12-month difference) is defined in the table but no active
code path in the staged panel sets it. ERR15's enforcing code is commented
out (24022). The batch chain has no user-visible error handling; abnormal
termination produces only the spool/job log.

## 11. Known Gaps and Business Risks

- **Four companion programs not staged:** SST781 (class extraction), SST779
  (details report), SST782 and SST780 (summary reports). The extraction
  criteria of SST781 and the printed content of all three reports are
  Unable to determine from source code.
- **SGMCUA unit-advance source disabled:** the third candidate-unit source
  (course-unit advance-to detail) is entirely commented out (06083);
  extension matches only consider the selected units, their attached class
  units and the units themselves.
- **Store-access check disabled in the staged copy (24022):** users may be
  able to select schools they should not see, depending on the production
  build; needs verification on the live system.
- **Cmd06 Search Teacher# has no handler** in the staged panel C-spec; the
  key label is shown on screen but the command does nothing in this copy.
- **ERR04 and ERR14 are table-only** messages with no active set point found
  in the staged code.
- **Working files WRKPST/WRKSCN/WRKEAN are prepared but their consumers are
  not staged;** their role can only be inferred (report work files / logical
  views).
- **Staged copy artifacts:** several lines carry tool annotation prefixes
  ("06083", "06037", "14037", "24022", "|"); a line "06037C READ WRKDPT"
  appears to carry a duplicated program name (TAYLH) in the annotation
  column. These are treated as staging artifacts.
- No on-screen confirmation that the job completed; the user sees only the
  job-queue message at submission.

## 12. Considerations for Modernisation

- Recover or rebuild SST781/SST779/SST780/SST782 so the extraction criteria
  and report layouts are documented and testable.
- Re-enable (or formally retire) the store-access check (SCHUAL + SGM527)
  and the unit-advance source (SGMCUA); document the decision.
- Replace the 12-working-file family (members + logical views) with a
  parameter object and parameterised queries.
- Replace the fixed up-to-three extension matches per retention record with a
  repeatable/child structure.
- Surface batch completion status (spool available / failed) back to the
  requesting user.
- Remove or implement the dead Cmd06 (Search Teacher#) command.

---

*End of SST777 Business Rules Wiki -- Business View v2.0, module S545.*
