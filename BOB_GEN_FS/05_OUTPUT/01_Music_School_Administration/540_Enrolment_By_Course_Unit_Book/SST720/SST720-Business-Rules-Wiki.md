# Enrolment By Course Unit Book
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## About This Document

This Business Rules Wiki describes, in business language, the rules that govern
the **Enrolment By Course Unit Book** module (S540). The module lets the user
select a report month and a combination of schools and courses (single entry or
multi-select sub-screens), then submits a batch job that builds a per-book-month
enrolment detail work file for the selected schools, courses, course units and
classes, which the report programs print.

The module is a selection screen plus a batch job:

| Component | Program | Role |
|---|---|---|
| Menu entry controller | SST720CL | Creates the per-run work files, runs the selection screen, submits the batch job |
| Selection screen | SST720 (SST720FM) | School / course / month / run date / run time entry with validation, multi-select |
| Batch job controller | SST721JQ | Sets up the detail work file and report overrides, calls the report programs |
| Detail build program | SST721 | Builds the per-book-month enrolment detail rows (WRKDBT) |
| Report programs | SST722, SFC767 | Print the reports from the detail work file (sources not staged) |

Unlike the S538/S539 report modules (which query a monthly summary file), this
module computes the detail directly from the class, student enrolment, course
unit and book tables. The result is one row per (class, student, book month)
whose book period covers the report month.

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

The system keeps, per school: course control (course code to course base and
description), course base, course units (a unit belongs to a base), unit book
setup (book length in months, book code, print flag), classes (belonging to a
unit and store, with start/end dates and a base), student enrolments per class
(with student start/end dates and student number), and teacher assignments per
class (with assignment periods).

This module reports on that structure for one chosen month and a chosen set of
schools and courses:

- The selection screen defaults the report month to the current system month;
  blank school and blank course mean "all"; the run date/time default to blank
  (immediate run).
- The controller creates one member of the two selection work files
  (WRKDLC = selected stores, WRKDPT = selected courses) named from the run time
  (MBRGET) and overrides the files to that member for the job.
- On "Cmd 07 = Accept Selections" the screen program fills the two work files:
  - WRKDLC gets the entered school, or (blank school) every school in the school
    table that passes the running user's school-authority check, plus the
    licensee stores; the multi-school sub-screen writes its own selections.
  - WRKDPT gets the entered course, or (blank course) every course in the course
    control table; the multi-course sub-screen writes its own selections.
- The controller submits the batch job SST721JQ to the job queue resolved for
  this option (8228), optionally scheduled to the entered date/time.
- The batch job creates and clears the detail work file (WRKDBT, member from
  the same name, also appended to source file WRKDBTL4), overrides the two
  report files to 180 columns / 12 CPI / unlimited pages, then calls SST721
  (builds the detail), SFC767 and SST722 (print the reports; sources not
  staged). When the job ends it releases the overrides and removes the four
  work file members.

For every selected store x course, SST721 walks the course units of the course
base, then the classes of the unit in the store, and for every class that has at
least one student active in the report window it writes one WRKDBT row per book
month of the class whose book period covers the report month, carrying the
book code, the student start/end dates, the teacher count and the identification
of store, base, unit and class.

## 2. How to Access This Module

- From the menu: select **Enrolment By Course Unit Book** (S540). The menu runs
  SST720CL, which displays the selection screen (SST720).
- After "Cmd 07 = Accept Selections", the work files are filled and the batch
  job (SST721JQ) is submitted to the job queue assigned to option 8228; a
  job-status message is shown for the job.
- The controller and the screen perform NO program-level user-authority check
  (no SGM580, no GETUSR call anywhere in the staged entry path). Access to the
  module is enforced by the calling menu and by IBM i object authority. The
  running user's school authorisation IS applied: a specific entered school
  must pass the SGM527 check (error 9 otherwise), and the "all schools" work
  file build includes only schools that pass the SGM527 check (see BR-006,
  BR-009).

## 3. User Stories

Short list -- full stories in `SST720-User-Stories.md`:

1. US-001 Run the enrolment by course unit book report for the current month
2. US-002 Choose a specific report month
3. US-003 Schedule the report for a later date and time
4. US-004 Select one school and one course
5. US-005 Multi-select schools and courses
6. US-006 Receive the per-book-month enrolment detail for the selection

## 4. Business Rules

### BR-001: No program-level authority check in the entry path
The controller (SST720CL) and the screen program (SST720) contain no call to an
authority program (no SGM580, no GETUSR). Access to the menu entry is enforced
by the calling menu and by IBM i object authority. School-level restriction is
applied separately (BR-006, BR-009).
Source: SST720CL.CLP (no CALL to SGM580/GETUSR); SST720.RPG likewise.

### BR-002: The selection screen defaults to the current month and "all" scope
Before the screen is first displayed, the report month field is defaulted to the
current system year-month (derived from the system date with century), the
school and course fields are blank (blank = all), the run date/time are blank
(immediate run) and the multi-select flags are 'N'.
Source: SST720.RPG INIT subroutine (lines 423-462, WRPYM = system YM at line 459); screen labels "(Blank = all)" / "(Blank = all authorised schools)" (text table lines 467-468).

### BR-003: "Return" (Cmd 01) cleans up and submits nothing
Pressing Cmd 01 ends the screen with the cancel code set; the controller then
releases all file overrides and removes (ZAP) the two selection work file
members created for the run. No job is submitted.
Source: SST720.RPG lines 62-64; SST720CL.CLP lines 36-38, 68-70.

### BR-004: Multi-select sub-screens for school and course
Cmd 02 (Multi School) runs the store multi-select sub-screen SFC766 (the earlier
sub-screen SST632 is commented out, change 30/04/2014). If stores were selected
the screen blanks the school field, write-protects it (indicator 22) and shows
the label "Multi-selected"; the sub-screen writes the selected stores directly
into the overridden selection work file. If nothing was selected the label
reverts to "(Blank = all authorised schools)". Cmd 04 (Multi Course Code) runs
the course multi-select sub-screen SST640 the same way (indicator 24, "Multi-
selected"), and unlocks the course work file afterwards.
Source: SST720.RPG lines 66-100 (SST632 call commented at line 69; SFC766 at line 70; SST640 at line 87; UNLCK WRKDPT at line 99).

### BR-005: An entered school and course must exist
A specific entered school number must exist in the school table (error 1:
"School selected does not exist."); an entered course code must exist in the
course control table (error 2: "Course code selected does not exist."). On a
valid school the school name is displayed on the screen; on a valid course the
course description is displayed.
Source: SST720.RPG CHKSTR (lines 366-401, TBLSTR chain); CHKCSE (lines 405-419, SGMCCTL1 chain).

### BR-006: A specific entered school must pass the user's school authorisation
When a specific school number is entered and validated, the screen calls the
school-authority utility (SGM527) with the running user and the school; if the
result is not 'Y' the user is rejected with error 9 ("You are not authorised to
access this school.") and must re-enter. The earlier lookup of the user's
personal school-access list (SCHUAL) that gated this check is commented out
(change 24/02/2012), so the SGM527 check now applies directly to every entered
school for every user.
Source: SST720.RPG CHKSTR (commented CHAIN SCHUAL lines 385-386; live SGM527 block lines 387-391; ERR,9 lines 392-398; SCHUAL F-spec commented at line 19).

### BR-007: The report month must be a valid month (no not-future check)
The report month is validated as: not blank (error 7); a real calendar month,
checked by building a day-01 date from it and testing the format (error 8); and
within the allowed year range (DAT506, error text returned by that utility).
Unlike the S538/S539 screens, this screen does NOT reject a month after the
current system month (the system year-month is computed but not compared).
Source: SST720.RPG lines 105-142 (ERR,7 line 106; SGM525 ERR,8 lines 125-132; DAT506 lines 134-142; WSYSM set at line 460 but unused in validation).

### BR-008: Run date and run time are validated as a pair
Both run date and run time blank: the job runs immediately (validation skipped).
If either is entered: the run date must not be blank (error 3), must be a real
calendar date (error 3, DAT505/IDATE), within the allowed year range (DAT506,
its error text), and not before the current date (error 4); the run time must
not be zero (error 5), must be within 000000-235959 with minutes and seconds no
greater than 59 (error 6), and if the run date is today the time must not be in
the past (error 6).
Source: SST720.RPG lines 144-255.

### BR-009: The selection work files are filled on Accept
On Cmd 07 (Accept Selections) the screen fills the two selection work files:
- Stores (WRKDLC): if a specific school was entered it is written as one row.
  If the school field is blank, every school in the school table is walked and
  each school that passes the running user's SGM527 school-authority check is
  written (the per-school SGM527 call is active; the SCHUAL gate around it is
  commented out, 24/02/2012). If the multi-school flag is set (sub-screen used)
  this step is skipped because the sub-screen already wrote the rows.
  In all single-entry cases, the licensee stores (SFCSTR) are then walked and
  any not already present are added (WDEPT = store line, WSTORE = location).
  The 08/03/2018 change removed the earlier restriction to licensee line numbers
  up to 5.
- Courses (WRKDPT): if a course was entered, one row is written for its course
  base (ASNUM = base number, all filter fields zero). If the course field is
  blank, every course in the course control table is walked and a row written
  for each course base not already present. If the multi-course flag is set the
  step is skipped (the sub-screen wrote the rows).
Source: SST720.RPG WRTDTA (lines 271-362; licensee block lines 306-320 with stamps 30044 and commented SFLINO filter 08038; store loop lines 284-304 with live SGM527 filter).

### BR-010: The job queue is resolved from the menu option, not hard-coded
After a valid Accept, the controller asks the menu-option utility (MENU16) for
the job queue associated with option value 8228 and submits the batch job on
that queue (SBMJOB, job name SST721JQ, parameters: month and work file member
name), adding SCDDATE/SCDTIME only when a run date was entered (the time follows
the date). A job-status message for the job is then displayed (MSGJOBQ
'SST721JQ').
Source: SST720CL.CLP lines 44-66.

### BR-011: The batch job prepares and cleans up the detail work file
The batch job re-overrides the two selection work files to the member passed by
the controller, creates a member of the detail work file (WRKDBT) under the
same name, appends a copy of that member to source file WRKDBTL4 (ADDLFMBR),
overrides both detail objects, clears the detail file (CLRPFM), overrides the
two report files (SST722RP, SST722R2) to page size "none", 180 columns, 12
characters per inch, and calls SST721, then SFC767, then SST722 with the month.
On the way out it releases all overrides (DLTOVR *ALL) and removes (ZAPMBR)
the four members (WRKDBTL4, WRKDBT, WRKDLC, WRKDPT).
Source: SST721JQ.CLP lines 23-53 (header: 11/04/2012 page width 132 to 180; 02/05/2014 franchisee batch program removed).

### BR-012: The detail build walks store x course x unit x class with three skip gates
SST721 reads the store selection, then the course selection, then the course
units of the course base (SGMCCUL2). A unit is skipped when: the course base is
not found in the course base table (SGMCCT); the unit is not found in the unit
book table (SGMCUX); or the unit's print flag (SGURPT) is not 'Y' (print flag
added 07/2011 by TeeCH -- units flagged 'N' produce no report rows). For each
class of the unit in the store (SGMCLSL3, keyed by unit + store) the class is
processed only if at least one student enrolment in the class is active in the
report window.
Source: SST721.RPG main loops (lines 90-197); skip gates (lines 99-112); active-student check (lines 119-132).

### BR-013: The report window is fixed offsets from the first day of the report month
The report window boundaries are computed arithmetically from the report
year-month: window start = day 01 of the month (+0), plus day 15 (+14), plus
day 28 (+27), and window end = day 01 + 30. These are numeric offsets on the
YYYYMMDD value, not calendar-accurate month ends (the "+30" end is approximate
for 28/29/30/31-day months). The same boundaries define "active in the report
window": a student enrolment is active when its start date is on or before the
window end AND (its end date is after day 15 of the month OR it has no end
date).
Source: SST721.RPG lines 66-76 (window computation); active condition (lines 123-128 and 165-168).

### BR-014: One detail row per book month that covers the report month
For each processed class, the class's book periods are derived from the unit
book table (SGMCUX, walked by unit number): for a monthly book (book length
SGUMTH = 1) the period starts at the class start date with the unit's book code;
for a multi-month book (SGUMTH > 1) the period runs from the class start to the
end of the class start year-month plus the book length minus one (with month
rollover handled by adding 88 to the year part), converted to the last calendar
day of that end month (DAT507/DAT505/DATE05 -1 day). Open-ended periods are
marked with the sentinel 99999999. The periods are kept in 30-position arrays
(start date, end date, book code). For each period, a WRKDBT row is written when
day 28 of the report month falls inside the period (the period must cover the
report month), carrying the book code, store, class, teacher count, student
number, student start/end dates, base, unit and item identification.
Since 25/08/2005 the row also carries the class number in the item amount field,
the student number in the student-number field and the student number in the
office-tel field (the 08/06/2011 recompile added the student type to WRKDBT).
Source: SST721.RPG CUBOOK (lines 220-317), ADDCNT (lines 205-216, overlap test lines 209-210), row fill (lines 169-182 with 25085 stamps).

### BR-015: The teacher count reflects the report window
The class teacher count on each detail row is the count of teachers whose
assignment period overlaps the report window: the main teacher file (SGMCLJ)
contributes the matching teacher (assignment start/end compared against the
window, with the open-ended-end case handled separately) and each additional
teacher record (SGMCLJL1) for the class is added.
Source: SST721.RPG lines 134-158.

### BR-016: Reports are 180-column, unlimited-page
The two report files (SST722RP, SST722R2; definitions not staged) are overridden
at job level to page size "none" (unlimited pages), 180 columns, 12 characters
per inch. The report programs SST722 and SFC767 print from the detail work file
(sources not staged; documented from the call sites only).
Source: SST721JQ.CLP OVRPRTF lines (11/04/2012 width change 132 to 180).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Enrolment By Course Unit Book S540] --> B[SST720CL controller: MBRGET work member name, ADDMBR and OVRDBF WRKDLC/WRKDPT]
    B --> C[SST720 selection screen: month defaults to system YM, school and course blank, run date/time blank]
    C --> D{User action}
    D -- Cmd 01 Return --> E[Cancel: DLTOVR all, ZAP work members, no job submitted]
    D -- Cmd 02 Multi School --> F[SFC766 store sub-screen writes WRKDLC, school field write-protected]
    D -- Cmd 04 Multi Course --> G[SST640 course sub-screen writes WRKDPT, course field write-protected]
    F --> C
    G --> C
    D -- Cmd 07 Accept Selections --> H{Validate school, course, month, run date/time}
    H -- error message --> C
    H -- valid --> I[WRTDTA: fill WRKDLC with entered or all authorised schools plus licensee stores, fill WRKDPT with entered or all courses]
    I --> J[Resolve job queue via MENU16 option 8228]
    J --> K[SBMJOB SST721JQ with month and member name, schedule date/time if entered]
    K --> L[Show job status message, screen ends]
    K --> M[Batch SST721JQ: OVRDBF selections, ADDMBR WRKDBT, ADDLFMBR WRKDBTL4, CLRPFM, OVRPRTF 2 reports to 180 columns]
    M --> N[CALL SST721: store x course x unit x class pass, skip gates, per-book-month rows to WRKDBT]
    N --> O[CALL SFC767, then CALL SST722: print reports from WRKDBT]
    O --> P[Cleanup: DLTOVR all, ZAPMBR 4 work members, job ends]
```

## 6. Validation Rules

| # | Rule | Message | Source |
|---|---|---|---|
| V-1 | An entered school must exist in the school table | 01 School selected does not exist. | SST720.RPG CHKSTR (lines 377-381) |
| V-2 | An entered course must exist in the course control table | 02 Course code selected does not exist. | SST720.RPG CHKCSE (lines 408-413) |
| V-3 | An entered school must pass the user's school-authority check (SGM527) | 09 You are not authorised to access this school. | SST720.RPG CHKSTR (lines 387-398) |
| V-4 | Report month must not be blank | 07 Report month must not be blank ! | SST720.RPG line 105-108 |
| V-5 | Report month must be a valid calendar month (day-01 date format check) | 08 Report month must be in YYYYMM format. | SST720.RPG lines 110-132 (SGM525) |
| V-6 | Report month must be within the allowed year range | text returned by DAT506 | SST720.RPG lines 134-142 (DAT506) |
| V-7 | Run at Date required and must be a real calendar date when a pair is started | 03 Invalid Run at Date entered. | SST720.RPG lines 156-178 (DAT505, IDATE) |
| V-8 | Run at Date must be within the allowed year range | text returned by DAT506 | SST720.RPG lines 182-190 (DAT506) |
| V-9 | Run at Date cannot be before the current date | 04 Run at Date cannot be before Current Date. | SST720.RPG lines 203-214 |
| V-10 | Run at Time required when the run date is entered | 05 Run at Time can only be 0 if the Run at Date is blank. | SST720.RPG lines 218-222 |
| V-11 | Run at Time must be within 000000-235959, not in the past when the date is today | 06 Invalid Run at Time entered. | SST720.RPG lines 224-253 |

## 7. Data Entities

| Business entity | Physical file | Role |
|---|---|---|
| Work store selection | WRKDLC | Per-run work file (member per job); the stores the job processes |
| Work course selection | WRKDPT | Per-run work file (member per job); the courses (bases) the job processes |
| Work book detail | WRKDBT | Per-run work file; the per-book-month enrolment detail rows (definition shared with the debtor module) |
| Work book detail source file | WRKDBTL4 | Source file receiving a copy of the WRKDBT member (definition not staged) |
| School list | TBLSTR | Read-only; school existence check and the "all schools" walk |
| Licensee store | SFCSTR | Read-only; licensee stores added to the store selection (definition not staged) |
| Course control | SGMCCTL1 | Read-only; course code to base/description, existence check, "all courses" walk |
| Course base | SGMCCT | Read-only; course base must exist for a unit to be processed |
| Course unit | SGMCCUL2 | Read-only; units per course base |
| Unit book setup | SGMCUX | Read-only; book length, book code, print flag per unit |
| Class | SGMCLSL3 | Read-only; classes per unit/store with start/end dates |
| Student enrolment | SSTMTML2 | Read-only; students per class with start/end dates |
| Teacher assignment | SGMCLJ / SGMCLJL1 | Read-only; main and additional teachers per class with periods |
| Menu user preference | MENUPRF | Read-only; maps the running user ID to the numeric user number |
| User school access list | SCHUAL | NOT consulted -- the lookup is commented out (24/02/2012); see BR-006 |
| System control | MENUCTL | Read-only; system name for the screen header |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST720CL | Menu entry controller | Available (staged in module folder) |
| SST720 | Selection screen program | Available (staged in module folder) |
| SST721JQ | Batch job controller | Available (staged in module folder) |
| SST721 | Detail build program (WRKDBT) | Available (staged in module folder) |
| SST722 | Report program (prints from WRKDBT) | Not found |
| SFC767 | Companion report program (prints from WRKDBT) | Not found |
| SFC766 | Multi-school (store) selection sub-screen (since 30/04/2014) | Not found |
| SST640 | Multi-course selection sub-screen | Available (staged, shared utility) |
| SST632 | Earlier store selection sub-screen | Available (staged, shared utility) -- call commented out 30/04/2014 |
| MBRGET | Generate the per-run work member name | Available (staged, shared utility) |
| ADDMBR | Add members to WRKDLC/WRKDPT (controller) and WRKDBT (job) | Available (staged, shared utility) |
| ADDLFMBR | Append WRKDBT member to source file WRKDBTL4 (job) | Available (staged, shared utility) |
| ZAPMBR | Remove work file members (controller cancel path; job cleanup) | Available (staged, shared utility) |
| MENU16 | Resolve job queue from menu option 8228 | Available (staged, shared utility) |
| MSGJOBQ | Display submitted-job status message | Available (staged, shared utility) |
| DATGET | System date (screen) | Available (staged, shared utility) |
| DATCHG | Date format conversion (SYS to YMD) | Available (staged, shared utility) |
| DATE10 | System date with century (header) | Available (staged, shared utility) |
| DATE05 | Date arithmetic (book period end -1 day) | Available (staged, shared utility) |
| DAT505 | Century padding / date format conversion | Available (staged, shared utility) |
| DAT506 | Date/year-range validation | Available (staged, shared utility) |
| DAT507 | Date format conversion (YMD/DMY) | Available (staged, shared utility) |
| IDATE | Calendar date validation | Available (staged, shared utility) |
| SGM525 | Calendar format validation (month entry) | Available (staged, shared utility) |
| SGM527 | School authorisation check (entered school; all-schools walk) | Available (staged, shared utility) |

### Database Files Used

| File | Access |
|---|---|
| WRKDLC | UPDATE open; written by the screen (WRTDTA) and the multi-school sub-screen; read by SST721 |
| WRKDPT | UPDATE open; written by the screen (WRTDTA) and the multi-course sub-screen; read by SST721 |
| WRKDBT | OUTPUT open (SST721); cleared and printed by the job |
| MENUCTL | CHAIN (key 1) then CLOSE (screen) |
| MENUPRF | CHAIN by user ID (screen) |
| TBLSTR | CHAIN (entered school) and sequential walk (all schools) |
| SFCSTR | SETLL + sequential walk (licensee stores) |
| SGMCCTL1 | CHAIN (entered course) and sequential walk (all courses) |
| SGMCCT | CHAIN by course base number (per unit) |
| SGMCCUL2 | SETLL/READ per course base (units) |
| SGMCUX | CHAIN per unit (book setup) and SETLL/READ in CUBOOK |
| SGMCLSL3 | SETLL/READ per unit + store (classes) |
| SSTMTML2 | SETLL/READ per class (student enrolments) |
| SGMCLJ | SETLL/READ per class (main teachers) |
| SGMCLJL1 | CHAIN per class (additional teachers) |

### Printer Files Used

| File | Report |
|---|---|
| SST722RP | Enrolment By Course Unit Book report (printed by SST722; definition Not found) -- overridden to 180 columns |
| SST722R2 | Companion report (printed by SST722; definition Not found) -- overridden to 180 columns |

## 9. Security and Authorization

- No SGM580/GETUSR or other program-level authority call exists in the staged
  entry path (BR-001). Menu and object authority gate the module.
- School-level restriction for the running user:
  - an entered school must pass SGM527 (BR-006, error 9);
  - the "all schools" work file walk includes only schools passing SGM527
    (BR-009);
  - the multi-school sub-screen (SFC766) enforces its own selection rules
    (source not staged).
- The work file members are per-run and are removed on cancel and after the job
  completes, so no selection persists between runs.
- All reference files are read-only for this module; the only writes are to the
  per-run work files, so the module produces no audit trail of its own.

## 10. Error Messages

The selection screen (SST720) defines nine error messages (text table, source
lines 463-479), shown in the screen's error line:

| # | Message (verbatim) |
|---|---|
| 01 | School selected does not exist. |
| 02 | Course code selected does not exist. |
| 03 | Invalid Run at Date entered. |
| 04 | Run at Date cannot be before Current Date. |
| 05 | Run at Time can only be 0 if the Run at Date is blank. |
| 06 | Invalid Run at Time entered. |
| 07 | Report month must not be blank ! |
| 08 | Report month must be in YYYYMM format. |
| 09 | You are not authorised to access this school. |

The batch side defines no error messages of its own; a failed validation on the
screen prevents submission, and the job-status message (MSGJOBQ) reports the
submitted job's status after Accept.

## 11. Known Gaps and Business Risks

- **Report programs not staged**: SST722, SFC767 and the two PRTF definitions
  (SST722RP, SST722R2) are not in the staging area; the actual report layouts
  are "Unable to determine from source code." The work file record they print
  (WRKDBT) is staged and fully known.
- **Licensee store file not staged**: SFCSTR (licensee stores) is not staged;
  the SETLL positioning (QFLINO = 30) and the key used are inferred from usage
  only.
- **Multi-select sub-screens not staged**: SFC766 (stores) source is not staged;
  its exact selection rules (and how it writes WRKDLC) are known only from the
  call site. SST640 (courses) is staged as a shared utility.
- **Approximate report window (BR-013)**: the window end is day 01 + 30 numeric
  days, not the calendar month end; enrolments ending in the last days of short
  months are handled by the approximation, which may include or exclude them
  inconsistently across month lengths.
- **SCHUAL commented out (BR-006)**: since 24/02/2012 the school-authority
  check is a direct per-school SGM527 call; users whose intent was "no school
  restriction" depend entirely on SGM527's behaviour.
- **No not-future month check (BR-007)**: unlike S538/S539, a future report
  month is accepted; the detail build simply finds fewer (or no) active
  students for a future window.
- **Shared work file definition**: WRKDBT's staged definition is texted "School
  Debtor Trx File" -- the work file is shared with the debtor module and its
  field business meanings were repurposed by this module (e.g. the item amount
  field carries the class number since 25/08/2005).
- **Stale screen label**: the DSPF record text still reads "Event performance
  reporting selection screen" although the screen is "Enrolment By Course Unit
  Books".
- **Call syntax quirk**: line 59 of SST720CL reads `CALL MSGJOBQ 'SST721JQ'`
  (parameter literal without the PARM() keyword); the scheduled path uses this
  form while the immediate path uses the standard `CALL PGM(MSGJOBQ) PARM(...)`
  form.

## 12. Considerations for Modernisation

- Replace the per-run work file members (WRKDLC/WRKDPT/WRKDBT/WRKDBTL4) with a
  parameterised report request (month + store list + course list + user) passed
  to one batch service; the MBRGET/ADDMBR/OVRDBF/ZAPMBR ceremony disappears.
- The multi-school and multi-course sub-screens would become multi-select fields
  on one selection form.
- The per-record SGM527 school-authority calls (entered school + all-schools
  walk) would become a pre-fetched authorised-school list per user per run.
- The calendar-approximate window (day 01 + 0/14/27/30) would be replaced with
  true calendar month boundaries.
- The shared WRKDBT work file, whose fields are repurposed per module, would
  become a dedicated, documented detail table with real column names.
