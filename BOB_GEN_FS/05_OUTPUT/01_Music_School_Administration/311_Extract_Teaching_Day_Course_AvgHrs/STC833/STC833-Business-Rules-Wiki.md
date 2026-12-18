# Extract Teaching Day/Course/AvgHrs
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes, in business language, how the Extract
Teaching Day/Course/AvgHrs module works. The module lets an authorised school
administration user define the selections (report month, school(s), course
base(s), teacher group) and optionally schedule the date/time for a background
extraction job that produces the Teaching Day/Course/Average-Hours report.

Every rule in this document is traceable to the staged source of the module
(RPG, CL and display file). Where the source cannot prove a behaviour, the
document says so explicitly.

Related deliverables:

- `STC833-User-Stories.md` -- user stories and acceptance criteria
- `STC833-ERD.md` -- entity relationship diagram (Business View)
- `STC833-Complete-Functional-Specification.md` -- full functional specification

## Table of Contents

1. System Overview
2. How to Access This Module
3. User Stories
4. Business Rules
5. Process Flow
6. Validation Rules
7. Data Entities
8. External Interfaces
9. Security and Authorization
10. Error Messages
11. Known Gaps and Business Risks
12. Considerations for Modernisation

## 1. System Overview

The module consists of a controller program and a single selection screen:

- A controller program (CL) performs the user authority check, prepares two
  temporary selection work files (one private member per user run), calls the
  selection-screen program, and -- on success -- submits the background
  extraction job to a job queue, optionally at a user-scheduled date and time.
- The selection program (RPG) presents one screen where the user enters:
  Report Month As At (YYYYMM), School Base, Course Base, Teacher Teaching
  Group, and an optional Run at Date / Run at Time. Multi-selection of schools
  is available through a subfile; multi-selection of course bases is available
  through a separate subfile.
- On acceptance, the selections are written to the temporary work files and
  the controller submits job STC834JQ. The job performs the actual extraction
  (its source is not available in staging -- see Known Gaps).

The selections are passed to the batch job in two ways: the month, school-base
flag, course-base flag and group are passed as program parameters, and the
explicitly chosen school/course-base numbers are written to temporary members
of the selection work files, which the job reads.

## 2. How to Access This Module

- The module is launched from the menu (the exact menu path is not defined in
  the staged source -- Unable to determine from source code).
- The entry point is the controller program. The screen displays the program
  identifier STC833 and the control text from the system control file.
- The user must be a School (SCH) group user with access level at least 1.

## 3. User Stories

Short list -- full stories with acceptance criteria are in
`STC833-User-Stories.md`:

1. US-001: Secure Access to the Extraction Module
2. US-002: Define the Report Selections
3. US-003: Choose Multiple Schools or Course Bases
4. US-004: Validate the Selections Before Submission
5. US-005: Schedule the Extraction Job for a Later Date and Time
6. US-006: Cancel and Clean Up the Temporary Selections

## 4. Business Rules

### BR-001: School User Authentication Required
The controller verifies the calling user against the School (SCH) user group
before anything else. If the check does not return OK, the module terminates
immediately.
Source: STC833CL.CLP lines 39-47 (CALL SGM580 PARM('SCH' ... MINLVL 1 ... 'STC833')).

### BR-002: Minimum Access Level of 1
The authority check requires a minimum access level of 1 for the program
identifier STC833.
Source: STC833CL.CLP line 33 (&MINLVL VALUE(1)), line 44.

### BR-003: Report Month Defaults to the Current Month
The Report Month As At field is pre-filled with the current system month in
YYYYMM format when the screen opens.
Source: STC833.RPG INIT subroutine, lines 473-483 (DATE10 then DAT507, WASYM = date/100).

### BR-004: Report Month Is Mandatory and Bounded
The report month must not be blank (error 6), must be a valid month in YYYYMM
format (error 7) and must not be later than the current system month (error 8).
Source: STC833.RPG lines 145-188 (SGM525 format check, DAT506 year-range check, WASYM > WSYSYM test).

### BR-005: A Blank School Base Means All Schools
If no school base is entered and no multi-selection is made, the screen shows
"Blank = all authorised schools" and the selection flag is set to N (all), so
the background job processes every school.
Source: STC833FM.DSPF DSC line 2; STC833.RPG WRTDTA lines 329-331 (24076: WTRNUM=0 -> MTRNUM='N').

### BR-006: An Entered School Base Must Exist
If a school base number is entered, it must exist in the store/school master.
Otherwise the error "School selected does not exist." is shown.
Source: STC833.RPG CHKSTR subroutine, lines 394-427 (CHAINTBLSTR, ERR,1).

### BR-007: The School Authorisation Check Is Disabled
The per-school authorisation check (SGM527) that used to prevent a user from
selecting a school they are not authorised for is commented out (revision
06032) and replaced by a fixed "authorised" result. In the current code any
level-1 user can select any school; error 10 ("You are not authorised to
access this school.") can no longer be raised.
Source: STC833.RPG CHKSTR, lines 411-424 (commented SGM527 call; OUTCDA hardcoded 'Y').

### BR-008: A Blank Course Base Means All Course Bases
If no course base is entered, the flag is set to N (all) and the batch job
processes all course bases. A legacy block that used to write one record per
course base for the "all" case is commented out.
Source: STC833.RPG WRTDTA lines 368-388 (24076 flag set; lines 372-388 commented out).

### BR-009: An Entered Course Base Must Exist
If a course base number is entered, it must exist in the course base master.
Otherwise the error "Course Base selected does not exist." is shown.
Source: STC833.RPG CHKBSE subroutine, lines 431-446 (CHAINSGMBSE, ERR,9).

### BR-010: Multi-Selection of Schools via Cmd03
Cmd03 opens the school multi-selection subfile. If one or more schools are
selected, the school field is write-protected and labelled "Multi-selected";
the chosen schools are stored for the batch job. If none are selected, the
field falls back to "all".
Source: STC833.RPG lines 85-99 (CALL SST632; indicator 22 write-protect; MOVEL DSC,3).

### BR-011: Multi-Selection of Course Bases via Cmd04
Cmd04 opens the course base multi-selection subfile with the same write-protect
and "Multi-selected" behaviour for the course base field.
Source: STC833.RPG lines 101-116 (CALL SST681; indicator 24 write-protect; MOVEL DSC,3).

### BR-012: The Teaching Group Is Validated Against a Code Table
The Group field (up to 6 characters) is validated against the STCGRP code
table partition. Entering the default character '?' substitutes the table
default value. The description is displayed next to the field.
Source: STC833.RPG lines 121-142 (TBLF03 default, TBLF04 lookup, 'STCGRP' partition).

### BR-013: Run at Date and Time Are Optional
Both the Run at Date and the Run at Time may be left blank. When the date is
blank, the job is submitted to run immediately.
Source: STC833CL.CLP lines 79-92 (XRUNDT=0 -> SCREEN1 immediate SBMJOB); STC833.RPG lines 194-197.

### BR-014: Run at Date Must Be Valid and Not in the Future
When a Run at Date is entered it must be a valid calendar date (error 2) and
must fall within the accepted year range. A date later than the current system
date is rejected (error 3). Note: the message text reads "Run at Date cannot be
before Current Date." but the code rejects dates after the current date -- see
Known Gaps.
Source: STC833.RPG lines 201-259 (IDATE, DAT506, DATCHG, SCHCEN/SCHDAT vs XCENT/XDATE).

### BR-015: Run at Time Rules
When a Run at Date is entered, the Run at Time must also be entered (a time of
0 with a date is rejected, error 4). The time must be between 00:00:00 and
23:59:59 with valid minutes and seconds (error 5). If the date is today, the
time must not be in the past.
Source: STC833.RPG lines 263-298 (WRUNTM tests, QTIME comparison).

### BR-016: Selections Are Held in a Private Temporary Member
Before the screen opens, the controller creates (or reuses) a private member
roll in each of the two selection work files and overrides the files to that
member. On acceptance, the chosen school(s) and course base(s) are written to
that member. On cancel, the members are removed (zapped) so no stale
selections remain for the next run.
Source: STC833CL.CLP lines 52-56 (MBRGET/ADDMBR/OVRDBF), lines 94-95 (ZAPMBR on CANCEL); STC833.RPG WRTDTA.

### BR-017: The Batch Job Is Submitted to the Configured Job Queue
On acceptance the controller resolves the target job queue from system option
9322 (which can be overridden per user), then submits job STC834JQ passing the
report month, school flag, course base flag, group and the private member
name. A confirmation message is posted to the user's message queue.
Source: STC833CL.CLP lines 67-92 (MENU16 9322, SBMJOB, MSGJOBQ 'STC834JQ  ').

### BR-018: Teachers Beyond Their Appointment Start Month Are Skipped
The screen carries a fixed note: "Skip rec if Teacher Letter Of Appointment
effective mth > as at mth". Teachers whose Letter of Appointment effective
month is after the report as-at month are excluded from the extraction. The
skip itself is implemented in the batch job (source not available).
Source: STC833FM.DSPF lines 104-106 (note text); STC834JQ source Not found.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes STC833CL] --> B[SGM580 authority check - SCH group level 1]
    B --> C{Check OK}
    C -- No --> Z[End of program]
    C -- Yes --> D[Create private member in selection work files]
    D --> E[Selection screen opens - month defaults to current YYYYMM]
    E --> F{Command key}
    F -- Cmd03 Multi School --> G[SST632 school multi-selection subfile]
    G --> E
    F -- Cmd04 Multi Course Base --> H[SST681 course base multi-selection subfile]
    H --> E
    F -- Cmd01 Return --> I[Cancel - zap private members - end]
    F -- Cmd07 Accept --> J{Validate month school base course base group dates}
    J -- Error --> K[Error message on screen - return to entry]
    K --> E
    J -- OK --> L[Write selections to private work file members]
    L --> M[Resolve job queue from system option 9322]
    M --> N{Run at Date entered}
    N -- No --> O[Submit STC834JQ immediately]
    N -- Yes --> P[Schedule STC834JQ at date and time]
    O --> Q[Post job message via MSGJOBQ]
    P --> Q
    Q --> Z
```

## 6. Validation Rules

| # | Field | Rule | Error shown |
|---|---|---|---|
| 1 | School Base | Entered value must exist in the school master | School selected does not exist. |
| 2 | Course Base | Entered value must exist in the course base master | Course Base selected does not exist. |
| 3 | Group | Must exist in the STCGRP code table (inactive values rejected) | (table lookup) |
| 4 | Report Month As At | Not blank; valid YYYYMM; not later than system month | errors 6 / 7 / 8 |
| 5 | Run at Date | Valid calendar date; within year range; not in the future | errors 2 / 3 |
| 6 | Run at Time | Required when a date is entered; 000000-235959; minutes and seconds valid; not in the past when date is today | errors 4 / 5 |

## 7. Data Entities

- **School/Store** (TBLSTR) -- school base number and name; used to validate
  an entered school and to look up its name.
- **Course Base** (SGMBSE) -- course base number and description; used to
  validate an entered course base.
- **User Menu Preference** (MENUPRF) -- per-user preferences including the
  education user number.
- **Course Base Selection Work File** (WRKDPT) -- temporary member holding the
  chosen course base for the batch job.
- **School Selection Work File** (WRKDLC) -- temporary member holding the
  chosen school(s) for the batch job.
- **Menu/Control Text** (MENUCTL) -- system and screen titles.
- **Code Table** (TBLFLD, partition STCGRP) -- valid teaching group codes.
- **System Option** (OPTIONS, question 9322) -- target job queue name.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School user authority check (SCH group, level 1, program STC833) | Available |
| MBRGET | Obtain next work-file member roll name | Available (CTLSRC) |
| ADDMBR | Add the roll member to each selection work file | Available (CTLSRC) |
| ZAPMBR | Remove the roll members on cancel | Available (CTLSRC) |
| STC833 (RPG) | Selection screen program | Available |
| SST632 | School multi-selection subfile (writes WRKDLC) | Available |
| SST681 | Course base multi-selection subfile | Not found |
| MENU16 | Read system option 9322 (job queue) | Available (CTLSRC) |
| MSGJOBQ | Post "job submitted" message to user queue | Available (CTLSRC) |
| STC834JQ | Background extraction job | Not found |
| DAT508 / DAT507 | System date with century / date format conversion | Available |
| DAT505 | 6-digit date to 8-digit conversion | Available (CTLSRC) |
| DAT506 | Date year-range validation | Available |
| DATCHG | Date format conversion (SYS to YMD) | Available (CTLSRC) |
| DATGET | Retrieve system date | Available (CTLSRC) |
| DATE10 | Screen system date with century | Available (CTLSRC) |
| IDATE | Validate 8-digit date | Available |
| SGM525 | Validate date format flag | Available |
| TBLF03 / TBLF04 | Code table default / lookup (STCGRP) | Available (MMSRC) |
| SGM527 | School authorisation check -- CALL commented out (06032) | Available (not called) |

### Database Files Used

| File | Open | Purpose |
|---|---|---|
| STC833FM | CF | Selection screen |
| TBLSTR | IF K | School master validation |
| SGMBSE | IF K | Course base master validation |
| MENUPRF | IF K | User preference (user number) |
| WRKDPT | UF K (A) | Course base selection work file (private member) |
| WRKDLC | UF K (A) | School selection work file (private member) |
| MENUCTL | IF | Control/screen text |

## 9. Security and Authorization

- The controller calls SGM580 with user group SCH, the user's IBM i user
  profile, minimum level 1, and program identifier STC833. Any result other
  than OK ends the program before the screen opens.
- The per-school access check (SGM527) was removed from the code by revision
  06032 (commented out with a fixed "authorised" result), so level-1 users
  may currently select any school -- see BR-007 and Known Gaps.
- The selection work files use a private member per run (MBRGET roll name) so
  concurrent users do not see each other's selections.

## 10. Error Messages

| # | Message (as in source) |
|---|---|
| 1 | School selected does not exist. |
| 2 | Invalid Run at Date entered. |
| 3 | Run at Date cannot be before Current Date. |
| 4 | Run at Time can only be 0 if the Run at Date is blank. |
| 5 | Invalid Run at Time entered. |
| 6 | Month as at must not be blank ! |
| 7 | Month as at must be in YYYYMM format. |
| 8 | Month as at must be <= system month. |
| 9 | Course Base selected does not exist. |
| 10 | You are not authorised to access this school. (unreachable -- check disabled) |

## 11. Known Gaps and Business Risks

1. **School authorisation disabled.** The SGM527 call is commented out (06032)
   and OUTCDA is hardcoded to 'Y'. Any level-1 user can select any school.
   Error 10 is unreachable.
2. **Message 3 text contradicts the logic.** The code rejects run-at dates
   AFTER the current date, but the message says "cannot be before Current
   Date."
3. **Background job source unavailable.** STC834JQ (the actual extraction) and
   SST681 (course base multi-selection) are Not found in staging. The report
   contents, the "skip Letter of Appointment after as-at month" behaviour, and
   the multi-course-base selection UI cannot be verified from source.
4. **Legacy write blocks removed.** The all-schools and all-course-bases
   expansion blocks in WRTDTA are commented out (revision 24076); a blank
   selection now simply flags "all" instead of writing one row per entity.
5. **Dead code in controller.** A commented `GOTO INTERACT` remains at CLP
   line 65.

## 12. Considerations for Modernisation

- Re-enable or replace the school authorisation check with an explicit
  role-based permission on the selection screen.
- Move the extraction to a scheduled service with proper job monitoring
  instead of CL SBMJOB to a configurable job queue.
- Consolidate the two work files and the flag parameters (Y/N/A) into a single
  structured selection request.
- Add the missing batch job source (STC834JQ) to the source library or
  decommission it, so the end-to-end behaviour is auditable.
- Correct the misleading error 3 message text.
