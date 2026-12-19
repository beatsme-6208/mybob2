# Student Cnt By Age Grp/Lvl/Cls Typ
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki describes the business rules of the **Student Cnt By Age Grp/Lvl/Cls Typ**
module (module S541, primary program SST761). It is written in plain business language
for functional readers; program identifiers appear only where they are the evidence
source. Every rule is traceable to the staged source files listed in Appendix B of the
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

The Student Cnt By Age Grp/Lvl/Cls Typ module lets a school administration user request
a count of students by age group, level, and class type, for a given report month
(year/month). The user may restrict the report to one school (or multi-select schools)
and to one course code (or multi-select course codes); a blank selection means "all".
On Accept, the selection is stored into working files and one batch job is submitted
(possibly scheduled for a later date/time). The batch job runs report program SST762,
which reads the student enrolment file for the report month and prints a report titled
"Student Count By Age Group/Level/Class Type" -- one report page per enrolment status,
with counts bucketed by age group (Children / Teenager / Adult), class type
(Individual / Group) and level (00-08, with level 09 and above rolled into 09). Results
are spooled to a printer file, not shown on screen.

## 2. How to Access This Module

- Menu name: **Student Cnt By Age Grp/Lvl/Cls Typ** (module S541).
- The module is entered through CL wrapper SST761CL, which allocates working-file
  members, overrides them, calls panel program SST761, and cleans up on exit.
- Screen SST761FM shows: Report Month (YYYYMM, defaults to the current system year-month),
  School (3 digits), Course Code (8 alphanumeric), Run at Date (DD/MM/YYYY), Run at Time
  (HH:MM:SS).
- Operator keys: Cmd01 = Return, Cmd02 = Multi School (sub-screen SST632),
  Cmd04 = Multi Course Code (sub-screen SST640), Cmd07 = Accept.
- The screen descriptions in source confirm the "blank = all" semantics:
  "(Blank = all)" for course and "(Blank = all authorised schools)" for school.

## 3. User Stories

Short list (full text in `SST761-User-Stories.md`):

1. US-001 -- Request a student count report by age group, level and class type
2. US-002 -- Multi-select schools or course codes
3. US-003 -- Schedule the report for a later run date and time
4. US-004 -- Receive the report as a batch job without tying up the workstation
5. US-005 -- Get a correct count by age group, level and class type

## 4. Business Rules

### BR-001: Report month is mandatory and must be in year-month format
The report month field is pre-filled with the current system year-month but may be
changed. A blank report month stops processing with "Report month must not be blank !"
(ERR07). An entry that is not a valid year-month is rejected with "Report month must be
in YYYYMM format." (ERR08).
Source: SST761.RPG (report-month validation, ERR,7 and ERR,8 moves); SST761.RPG error
table (lines 456-457).

### BR-002: Report month is validated by shared date utilities
After the format check, the report month is converted to a date and passed to the
shared format validator (SGM525, ERR08 on failure) and the year-range validator (DAT506,
its own error text returned on failure).
Source: SST761.RPG (CALL 'SGM525', CALL 'DAT506' in report-month validation).

### BR-003: The entered school must exist
When a single school is entered, it is checked against the school master (TBLSTR). A
school that does not exist is rejected with "School selected does not exist." (ERR01).
Source: SST761.RPG (CHK school validation); error table line 450.

### BR-004: The entered course code must exist
When a single course code is entered, it is matched against the course master
(SGMCCTL1) by course code. A course code that does not exist is rejected with
"Course code selected does not exist." (ERR02).
Source: SST761.RPG (CHK course validation); error table line 451.

### BR-005: Access to the selected school is checked
The panel carries an authorisation rule ERR09 -- "You are not authorised to access this
school." The staged source implements the gate as an active indicator check
(`OUTCDA IFEQ 'Y'`) whose upstream authorisation call (SGM527) is commented out, and the
flag variable is never set in the staged source. The intended behaviour is therefore
"the user must be authorised for the school(s) reported", but the live enforcement
mechanism cannot be traced from the staged files (see Known Gaps).
Source: SST761.RPG (commented CALL 'SGM527', active OUTCDA gate, error table line 458).

### BR-006: Run at Date must be valid and not in the past
A run-at date is optional. When entered, it is validated as a calendar date (DAT505 +
IDATE; failure gives "Invalid Run at Date entered." ERR03), checked by the year-range
validator (DAT506), converted to the standard date format (DATCHG), and compared with
the current date -- a run-at date earlier than the current date is rejected with
"Run at Date cannot be before Current Date." (ERR04). A blank run-at date with a
non-zero run-at time also fails with ERR03. Scheduling a later (future) date is
allowed -- that is the purpose of the scheduled batch submission.
Source: SST761.RPG (run-at date validation, ERR,3 and ERR,4); error table lines 452-453.

### BR-007: Run at Time rules
When a run-at date is entered, the time must be non-zero -- a zero time is rejected
with "Run at Time can only be 0 if the Run at Date is blank." (ERR05). The time is
range-checked as HHMMSS (minutes or seconds above 59 give "Invalid Run at Time
entered." ERR06) and a time earlier than the current time on the same day is rejected
with ERR06. When the run-at date is blank, the time must be zero; a non-zero time with
a blank date fails with ERR03.
Source: SST761.RPG (run-at time validation, ERR,5 and ERR,6); error table lines 454-455.

### BR-008: Blank school means all schools
When the school field is blank, the working school list is populated by looping over the
school master (TBLSTR) -- all schools are reported. (The screen description says
"all authorised schools"; the per-school authorisation filter in this loop is the
commented SGM527/OUTCDA pattern, see BR-005 and Known Gaps.)
Source: SST761.RPG (WRTDTA all-schools loop over TBLSTR).

### BR-009: Blank course means all courses
When the course code field is blank, all rows of the course master (SGMCCTL1) are
written to the working course list and every course is reported.
Source: SST761.RPG (WRTDTA all-course loop over SGMCCTL1).

### BR-010: One batch job per accepted request
On Accept the CL wrapper submits a single job (SST762JQ) carrying the report month and
the working-file member name; if a run-at date was entered the job is scheduled with
SCDDATE/SCDTIME, otherwise it runs immediately. The job name is announced with a job
queue message (MSGJOBQ, job 'SST762JQ').
Source: SST761CL.CLP (SBMJOB CALL SST762JQ, SCDDATE/SCDTIME, MSGJOBQ).

### BR-011: In the batch job the report month defaults to the current system year-month
The batch wrapper determines the system year-month from the next inventory day
(DAT508 to get the date, DAT507 to reformat to year-month-day) and uses it as the report
month only when the passed report month is blank; otherwise the entered report month
is used.
Source: SST762JQ.CLP (DAT508, DAT507, blank-parameter check, CALL SST762).

### BR-012: The report reads enrolment records for the report month only
Report program SST762 positions the student enrolment file (SENENR) on the report
year-month and reads the enrolment detail records for the schools and course codes on
the working lists.
Source: SST762.RPG (keyed read of SENENR on report year-month).

### BR-013: Only enrolment rows with an age group are counted
Enrolment rows whose age-group field (SFEAGC) is blank are skipped; the report is a
count by age group, so rows without an age group carry no bucket.
Source: SST762.RPG (SFEAGC not-blank filter).

### BR-014: In-movement rows are counted only for four active statuses; out-movement rows are all counted
Enrolment rows carry an in/out movement indicator (SFESIO). In-movement rows ('I') are
counted only for enrolment statuses NWI, RJN, ACT and COV. Out-movement rows ('O') are
counted for every status -- an earlier exclusion of statuses ADV, CMP, GRD, TFR and TRM
is commented out in source (change dated 11/10/11) and no longer applies.
Source: SST762.RPG (SFESIO filter block, commented status exclusion).

### BR-015: One report page per enrolment status
The status list driving the report is read from the status table (TBLFLD, table name
'SFESTS'); the report produces one section per status, and a counted row contributes
only when its status equals the status of the current section.
Source: SST762.RPG (TBLFLD 'SFESTS' loop, status equality filter).

### BR-016: Counts are bucketed by age group x class type x level
Each counted row increments a bucket defined by:
- Age group: C = Children, T = Teenager, any other value = Adult;
- Class type: I = Individual, G = Group;
- Level: 00 through 08, with levels 09 and above rolled into level 09.
Per course code the report shows the bucket counts and level totals for the
Children-Type, Teenager-Type and Adult-Type columns (CT / TT / AT).
Source: SST762.RPG (bucket classification and DET01 detail write, CT/TT/AT totals).

### BR-017: Report header and page structure
The report title is "Student Count By Age Group/Level/Class Type". The header line shows
"For <month name> <year>" with the month name resolved by the date-name utility
(DAT509). Detail pages break on change of school, status or course, and the report ends
with the footer line "**** END OF REPORT ****". The printer file uses an unlimited page
size of 132 columns.
Source: SST762.RPG (header/footer/BRK01/DET01 controls); SST762RP.PRTF (PAGESIZE *N 132).

## 5. Process Flow

```
flowchart TD
  A[User selects menu Student Cnt By Age Grp/Lvl/Cls Typ] --> B[CL wrapper allocates working file members]
  B --> C[Panel shows report month defaulting to current YM]
  C --> D{User accepts Cmd07}
  D -->|Cmd01 Return| E[CL wrapper removes overrides and releases members]
  D -->|No| C
  D -->|Yes| F[Validate report month]
  F -->|blank or invalid| G[Show error message ERR07/ERR08]
  G --> C
  F -->|valid| H[Validate run at date and time]
  H -->|invalid| I[Show error message ERR03 to ERR06]
  I --> C
  H -->|valid| J[Validate school ERR01 and course ERR02]
  J -->|invalid| K[Show error message]
  K --> C
  J -->|valid| L[Write school selection to working school list]
  L --> M[Write course selection to working course list]
  M --> N[Submit batch job SST762JQ immediate or scheduled]
  N --> O[Batch job resolves report month]
  O --> P[Report program reads enrolments for report month]
  P --> Q[Count rows by age group, class type, level per status]
  Q --> R[Spool report on printer file SST762RP]
```

## 6. Validation Rules

| ID | Rule | On Failure |
|---|---|---|
| V-01 | Entered school must exist in the school master | ERR01, screen re-displayed |
| V-02 | Entered course code must exist in the course master | ERR02, screen re-displayed |
| V-03 | Run at Date, when entered, must be a valid calendar date (blank date with non-zero time also fails here) | ERR03, screen re-displayed |
| V-04 | Run at Date must not be earlier than the current date | ERR04, screen re-displayed |
| V-05 | Run at Time must be non-zero when a Run at Date is entered (and zero when the date is blank) | ERR05, screen re-displayed |
| V-06 | Run at Time must be a valid HH:MM:SS value and not earlier than the current time on the same day | ERR06, screen re-displayed |
| V-07 | Report Month must not be blank | ERR07, screen re-displayed |
| V-08 | Report Month must be a valid YYYYMM year-month (format and year range) | ERR08, screen re-displayed |
| V-09 | User must be authorised to access the selected school(s) | ERR09 (gate present in error table; upstream authorisation call commented in staged source) |

## 7. Data Entities

| Entity (business term) | Staged physical file | Role in this module |
|---|---|---|
| SCHOOL (school master) | TBLSTR | School existence check; all-schools loop source |
| COURSE (course master) | SGMCCTL1 | Course code check; all-courses loop source |
| STUDENT_ENROLMENT (enrolment detail) | SENENR | Source rows counted in the report |
| ENROLMENT_STATUS (status table) | TBLFLD (table 'SFESTS') | Drives the one-page-per-status report structure |
| WORKING_COURSE_LIST | WRKDPT | Carries selected course codes from panel to batch job |
| WORKING_SCHOOL_LIST | WRKDLC | Carries selected schools from panel to batch job |
| MENU_CONTROL | MENUCTL | Run-queue resolution for the batch job (queue ref 8228) |
| REPORT_OUTPUT (printer) | SST762RP | Spooled report output, 132 columns, unlimited pages |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST761 | Panel program (validation, selection, submit) | Available (staged) |
| SST762JQ | Batch job wrapper (system YM, calls SST762) | Available (staged) |
| SST762 | Batch report program (counts and prints) | Available (staged) |
| SST632 | Multi-school selection sub-screen | Available (staged in _SUBPROGRAMS) |
| SST640 | Multi-course-code selection sub-screen | Available (staged in _SUBPROGRAMS) |
| MENU16 | Run-queue resolution for the batch job | Available (CTLSRC) |
| MSGJOBQ | Job queue announcement message | Available (CTLSRC) |
| SGM525 | Date format validator | Available (staged in _SUBPROGRAMS) |
| DAT505 | Date conversion/validator (run-at date) | Available (staged in _SUBPROGRAMS) |
| IDATE | Date reformat | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range date validator | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD) | Available (CTLSRC; staged in _SUBPROGRAMS) |
| DAT508 | Next inventory day | Available (staged in _SUBPROGRAMS) |
| DAT509 | Month-name resolution for report header | Not found |
| SGM527 | School authorisation check | Available (staged in _SUBPROGRAMS), but the call is commented out in staged source |
| MBRGET / ADDMBR / ZAPMBR | Working-file member allocation / release | Not found (library unconfirmed) |
| DATCHG | Date format change | Not found (staged file is a 3-line stub) |

### Database Files Used

| File | Mode | Used By |
|---|---|---|
| SST761FM | Workstation | SST761 |
| TBLSTR | Keyed read | SST761, SST762 |
| SGMCCTL1 | Keyed read | SST761, SST762 |
| WRKDLC | Read / write (working member) | SST761 (write), SST762 (read) |
| WRKDPT | Read / write (working member) | SST761 (write), SST762 (read) |
| SENENR | Keyed read | SST762 |
| TBLFLD | Keyed read | SST762 |
| MENUCTL | Read | SST761, SST762JQ |
| SST762RP | Printer | SST762 |

## 9. Security and Authorization

- The CL wrapper performs **no SGM580 / GETUSR call**; access control for the menu
  itself is enforced by the calling menu system and IBM i object authority.
- The panel carries a per-school authorisation rule (ERR09 "You are not authorised to
  access this school."). In the staged source the authorisation call (SGM527) is
  commented out while the indicator gate (`OUTCDA IFEQ 'Y'`) remains active, and the
  flag is never set. The intended rule -- "the user must be authorised for the schools
  reported" -- is confirmed by the error table and the screen description
  "(Blank = all authorised schools)", but the live enforcement point is not traceable
  from the staged files (Known Gaps).
- The batch chain (SST762JQ, SST762) performs no re-check of authorisation; it reports
  exactly the schools stored on the working list.

## 10. Error Messages

| No. | Message (exact, from SST761.RPG error table) |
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

## 11. Known Gaps and Business Risks

- **Authorisation gate untraceable (ERR09):** the SGM527 call is commented out in the
  staged source while the `OUTCDA IFEQ 'Y'` gate is active and OUTCDA is never set;
  whether the user is actually restricted to authorised schools at present cannot be
  determined from the staged files. If the gate is dead code, any user of the menu can
  request counts for any school (blank school = all schools).
- **Error-code reuse for ERR03:** "Invalid Run at Date entered." is also raised when
  the run-at date is blank but a non-zero time is entered (the ERR05 rule covers the
  opposite case: a non-blank date with a zero time).
- **No on-screen confirmation** that the report printed; the batch job is fire-and-forget
  (only the job queue message announces submission).
- Multi-select programs SST632 and SST640 are staged as sub-programs but are outside
  this module's source set; their selection semantics (maximum selections, validation)
  are not documented here.
- File layouts (DDS) for SENENR, SGMCCTL1, TBLSTR, WRKDPT, WRKDLC are not staged; field
  names and roles rest on RPG usage only.

## 12. Considerations for Modernisation

- Re-activate or replace the commented SGM527 school-authorisation call so ERR09 is
  enforced deterministically (or remove the dead gate and the message).
- Fix the ERR04 message wording to match the actual check (future dates rejected).
- Replace the per-request working-file members (MBRGET/ADDMBR/ZAPMBR) with a
  transaction-scoped parameter object.
- Surface batch completion status (spool available / failed) back to the requesting user.
- Consider a single on-demand report service instead of scheduled CLP + working files.

---

*End of SST761 Business Rules Wiki -- Business View v2.0, module S541.*
