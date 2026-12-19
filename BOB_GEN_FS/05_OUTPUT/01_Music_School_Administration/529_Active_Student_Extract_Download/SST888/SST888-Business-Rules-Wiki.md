# Active Student Extract And Download
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Active
Student Extract And Download module (SST888) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (selection screen -- school, course unit, report month,
two report checkboxes, optional run-at date/time) -- confirmed from local read of SST888FM.

**Module shape:** The user selects an optional single school, an optional single course unit,
the report month (pre-filled with the current system month), and at least one of two reports:
(1) Details By Course, Course Unit, School, and/or (2) Summary By Course Unit, School. There
are also multi-school (Cmd02) and multi-course-unit (Cmd04) picker screens. One background
job (SST889JQ) is submitted; it fills a per-student work file via an unstaged extractor
(SST890), and for each selected report writes a CSV and e-mails it. The summary report runs
in a second nested job program (SST889J2) with its own unstaged writer (SST115).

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

The Active Student Extract And Download module lets an authorised user prepare one background
extract of the active student population for a chosen report month, optionally filtered by
school and/or course unit, in two report shapes: a per-student detail list and a summary.
The interactive part collects and validates the selection and writes the chosen school and
course unit into per-run work-file members. The background job extracts the student data into
a per-run work file (via the unstaged SST890), builds a CSV per selected report, and e-mails
each CSV to a configured recipient.

| Property | Value |
|---|---|
| Module Name | Active Student Extract And Download |
| S No | S529 |
| Primary Program | SST888 |
| Controller | SST888CL |
| Detail Batch Job | SST889JQ (staged) |
| Summary Batch Sub-Job | SST889J2 (staged) |
| Detail Writer | SST889 (staged) |
| Screen File | SST888FM |
| DDS Record Formats | SCRN1 (selection screen) |
| Data Extractor | SST890 (not staged) |
| Summary Writer | SST115 (not staged) |
| Multi-Select Pickers | SST632 (schools), SST633 (course units) -- staged in _SUBPROGRAMS |
| CSV/Email Helpers | DEV567, DEV584, DEV568, SMLFTPC1 (not staged) |
| Business Area | Music School Administration |

The per-student detail CSV produced by SST889 has the following 26 columns (from the O-spec
header in SST889): Student#, Sch, Base, Course, CrseUnit, Level, Type, Crse Fee, Str Date,
Entry Sts, End Date, Exit Sts, BirthDate, Age, Postal, Day, StrTime, EndTime, Tchr#,
Teacher Name, Tchr JDate, Class#, No. Of Hrs, Tuition Fee, Unit Description, Sch#.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Active
Student Extract And Download"). The exact menu option number was not confirmed from source
code.

The staged entry point (SST888CL) contains NO call to SGM580 or GETUSR. The sales-team access
check that would restrict a user to their authorised schools (SGM527 over the *SCHUAL staff
file, modification 290212) is present but entirely commented out in SST888, leaving an empty
conditional -- see BR-001.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Active Student Extract And Download option |
| 4 | The selection screen (SCRN1) opens -- the Report Month is pre-filled with the current system month |
| 5 | Optionally enter a School number, or press Cmd02 (Multi School) to pick one/many stores; optionally enter a Course Unit, or press Cmd04 (Multi Course Unit) |
| 6 | Mark at least one report with X: "1. Details By Course, Course Unit, School" and/or "2. Summary By Course Unit, School" |
| 7 | Optionally give a run-at date/time; press Cmd07 |
| 8 | The background job SST889JQ is submitted and a job queue notification is sent |

---

## 3. User Stories

### US-001: Open the Module and Restrict to My Schools

**As a** school administration user,
**I want to** open the Active Student Extract And Download module from the menu and select a
school (single or multiple),
**so that** I can scope the extract to the schools I am interested in.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004

---

### US-002: Filter by Course Unit and Choose the Report Month

**As a** school administration user,
**I want to** optionally filter by a course unit (single or multiple) and choose the report
month,
**so that** the extract covers exactly the population and period I need.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009

---

### US-003: Schedule the Extract for Later

**As a** school administration user,
**I want to** optionally give a run-at date and time, with the system checking the date and
time are valid and not in the past,
**so that** I can prepare the extract in advance and have it run automatically later.

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013, BR-014, BR-022

---

### US-004: Have the Detail and/or Summary CSV E-Mailed to Me

**As a** school administration user,
**I want to** select the detail report and/or the summary report and have each CSV assembled
and e-mailed once the job finishes,
**so that** I receive the data without manual file handling.

**Business Rules Covered:** BR-015, BR-016, BR-017, BR-018, BR-019, BR-020, BR-024, BR-025, BR-026

---

### US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background extract job completes,
**so that** I know the extract has finished.

**Business Rules Covered:** BR-021, BR-022, BR-023

See the User Stories document (`SST888-User-Stories.md`) for full acceptance criteria.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication; the Sales-Team School Check Is Disabled

**Rule:** The staged controller (SST888CL) and main program (SST888) contain no SGM580 school
user authentication call and no GETUSR group check. A former check (modification 290212,
"Include check for sales team/staff file for user access stores") called SGM527 with the
user number and selected store to test the *SCHUAL staff file; in the staged source that call
and its *SCHUAL chain are commented out, leaving an empty `OUTCDA IFEQ 'Y'` test. The error
"You are not authorised to access this school." (ERR,16) is therefore not reachable in the
staged source.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SST888CL can
  extract for ANY school -- there is no school-scoping restriction in the staged source.
- The empty OUTCDA test means the initial (unknown) value of OUTCDA decides the branch;
  since the check is commented out, whether ERR,16 can ever be shown is Unable to determine
  from source code.

**Source:** SST888CL (no SGM580/GETUSR call anywhere in the 79 lines); SST888 lines 355-368
(the SGM527 call and *SCHUAL chain commented out; live `OUTCDA IFEQ 'Y'` with commented body);
ERR,16 defined in the ERR array.

---

### BR-002: A Single School, If Given, Must Exist in the Store Master

**Rule:** If the user enters a school number (and did not use the multi-school picker), the
number must exist in the TBLSTR store master; if it does, the store name is displayed next to
the field. A blank school means "all authorised schools" (the DSC,2 description).

**Business Impact:**
- Fail: "School code does not exist." is shown and the school field is highlighted.
- The validated store is written to the per-run selection work file (see BR-015).

**Source:** SST888 CHKSTR subroutine lines 337-371 (WTRNUM CHAINTBLSTR 99 -> ERR,1,
indicator 21; on match WTRNAM = STRNAM); DSC,2 text "(Blank = all authorised schools)".

---

### BR-003: Multi-School Selection via the Picker Screen

**Rule:** Pressing Cmd02 (Multi School) opens the SST632 multi-school picker and returns a
flag (MTRNUM). If multi-store is selected, the School field is write-protected, cleared, and
showing "Multi-selected"; otherwise the field returns to the single-entry mode showing
"(Blank = all authorised schools)".

**Business Impact:**
- The picker (SST632) is the only way to select more than one school; when it is used, the
  single school number on the screen is ignored (set to zero) and the extract is unfiltered
  by school at this level (the picker's own selection list is used by the unstaged extractor).
- The exact selection mechanics of SST632 are documented by its own staged source
  (_SUBPROGRAMS\SST632.rpg).

**Source:** SST888 lines 72-86 (*INKB -> CALL SST632 PARM MTRNUM; 'Y' -> WTRNUM=0, SETON 22
write-protect, MOVEL DSC,3 WTRNAM; else SETOF 22, MOVEL DSC,2, MTRNUM='N'); SST632 staged in
_SUBPROGRAMS.

---

### BR-004: A Single Course Unit, If Given, Must Exist and Must Have a Course

**Rule:** If the user enters a course unit number (and did not use the multi-course-unit
picker), the unit must exist in the course unit table (SGMCCUL1) and the unit's course number
must exist in the course master (SGMCCT). If it does, the unit description is displayed next
to the field. A blank course unit means "all" (the DSC,1 description).

**Business Impact:**
- Fail (unit missing): "Course unit does not exist." with the course-unit field highlighted.
- Fail (unit's course missing): "Course code does not exist for course unit selected." with
  the course-unit field highlighted.

**Source:** SST888 CHKCRU subroutine lines 375-399 (WGUSNM CHAINSGMCCUL1 99 -> ERR,2,
indicator 23; SGCNUM CHAINSGMCCT 91 -> ERR,17, indicator 23; on match WGUDSC = SGUDSC).

---

### BR-005: Multi Course Unit Selection via the Picker Screen

**Rule:** Pressing Cmd04 (Multi Course Unit) opens the SST633 multi-course-unit picker and
returns a flag (MCRSEU). If multi-course-unit is selected, the Course Unit field is
write-protected, cleared, and showing "Multi-selected"; otherwise the field returns to the
single-entry mode showing "(Blank = all)".

**Business Impact:**
- The picker (SST633) is the only way to select more than one course unit; the single unit
  number on the screen is ignored when the picker is used.

**Source:** SST888 lines 88-101 (*INKD -> CALL SST633 PARM MCRSEU; 'Y' -> SETON 24 write-
protect, MOVEL DSC,3 WGUDSC; else SETOF 24, MOVEL DSC,1, MCRSEU='N'); SST633 staged in
_SUBPROGRAMS.

---

### BR-006: Report Month Is Mandatory and Pre-Filled With the Current System Month

**Rule:** The Report Month field is pre-filled at startup with the current system month
(year-month). It must not be zero (blank) when the user accepts.

**Business Impact:**
- The user sees the current month by default and can edit it.
- Fail: "Report month must not be blank !" is shown and the month field is highlighted.

**Source:** SST888 INIT lines 434-440 (SYSDAT built from DATE10/DAT507; WRPYM = SYSDAT DIV
100); validation lines 106-110 (WRPYM IFEQ *ZERO -> ERR,9, indicator 25).

---

### BR-007: Report Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is
  highlighted.

**Source:** SST888 lines 111-133 (WRPYM -> TEMMM/TEMDD=01, XYYMM YMD->DMY via DAT507, SGM525
validity check -> ERR,10, indicator 25).

---

### BR-008: Report Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year range
validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim and the month
  field is highlighted.

**Source:** SST888 lines 135-143 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 25, GOTO
START; ERROR text comes back from DAT506).

---

### BR-009: At Least One Report Must Be Selected, and Only 'X' Is a Valid Mark

**Rule:** The user must mark at least one of the two reports with the letter X: "1. Details
By Course, Course Unit, School" (WREP1) and/or "2. Summary By Course Unit, School" (WREP2).
Any value other than X or blank in either box is refused.

**Business Impact:**
- Fail (neither marked): "At least one report must be selected." -- both report fields
  highlighted.
- Fail (invalid mark): "Please use 'X' only" -- the offending report field highlighted.

**Source:** SST888 lines 146-163 (WREP1/WREP2 not in X and space -> ERR,4, indicator 27/28;
both blank -> ERR,3, indicators 27 and 28).

---

### BR-010: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (date given, time zero): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (time given, date blank): "Invalid Run at Date entered."
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SST888 lines 169-180 (WWRUND=0 AND WRUNTM=0 -> GOTO SKIP; WWRUND=0 with time ->
ERR,5) and lines 238-242 (WRUNTM=0 -> ERR,7).

---

### BR-011: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The
system builds the 8-digit date from the entered day-month-year and century, then checks it
with the shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SST888 lines 182-198 (DAT505 builds WRUNDT, IDATE validates -> ERR,5, indicator
31).

---

### BR-012: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SST888 lines 202-210 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into ERROR,
indicator 31).

---

### BR-013: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SST888 lines 212-234 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
-> ERR,6, indicator 31).

---

### BR-014: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is
  blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SST888 lines 238-274 (WRUNTM range 0-235959; XMINUT = WRUNTM DIV 100 and XSECND
= copy of whole WRUNTM each checked IFGT 59 -- see the source note below; same-day check
WRUNTM ANDLT QTIME -> ERR,8, indicator 32).

**Source note (time decomposition):** the staged code has no MOD (remainder) operation:
XMINUT receives `WRUNTM DIV 100` (the hour-minute part) and XSECND receives a copy of the
whole 6-digit time. Literally read, the two `IFGT 59` tests reject any run-at time other
than 000001-000059 (00:00:01-00:00:59). The intended behaviour is evident from the variable
names and message text ("hours, minutes, seconds each valid"); the identical pattern exists
in SEN506, SEN522, and SEN530. Whether the staged source is a truncation of the original JDA
check is Unable to determine from source code.

---

### BR-015: The Selected School and Course Unit Are Written to Per-Run Work Files

**Rule:** The selection work members are created while the user is still on the screen: the
controller obtains a unique member name (MBRGET) and adds/overrides members WRKDLC (selected
store) and WRKDPT (selected course unit). On acceptance, if a single store was entered it is
written (update) to the WRKDLC member under Billing Store = the store number; if a single
course unit was entered it is resolved via the course unit table and written to the WRKDPT
member under the unit's number (with department/sub-department/class/sub-class keys zeroed).
If the user cancels, the controller removes the members (ZAPMBR) and clears the overrides.

**Business Impact:**
- The per-run selection is carried into the background job by the member name (passed as a
  parameter), so concurrent users do not interfere with each other.
- In multi-select mode the single-entry values are NOT written (the picker's own list is
  authoritative -- consumed by the unstaged extractor).

**Source:** SST888CL lines 34-38 (MBRGET, ADDMBR/OVRDBF WRKDPT + WRKDLC), 75-77 (cancel
cleanup); SST888 WRTDTA subroutine lines 292-333 (WSTORE/WRKDLC and ASNUM/WRKDPT writes);
WRKDLC/WRKDPT definitions staged in _SUBPROGRAMS.

---

### BR-016: A Single Background Job Produces Both Selected Reports

**Rule:** The controller submits exactly one background job (SST889JQ) for a given request,
passing the month, the multi-store/multi-course-unit flags, the two report flags, and the
work member name. Inside the job, the detail report (flag 1) is produced by SST889 and the
summary report (flag 2) is produced by a nested call to SST889J2, which in turn calls the
unstaged summary writer SST115.

**Business Impact:**
- The user sees a single job name (SST889JQ) in the job queue; one or two CSVs are produced
  depending on the checkboxes.

**Source:** SST888CL lines 59-73 (single SBMJOB SST889JQ with &RPYMC &MSTR &MCRSEU &REP1
&REP2 &MBR1); SST889JQ lines 69-153 (IF &REP1 = 'X' ... CALL SST889; IF &REP2 = 'X' ...
CALL SST889J2).

---

### BR-017: The Detail Extract Is Built From a Per-Run Student Work File

**Rule:** Before the detail report runs, the job calls SST890 (not staged) with the
multi-store flag, multi-course-unit flag, and report month -- presumably to extract the
active student population into the per-run WRKSSN member. The writer (SST889) then reads the
WRKSSN member record by record: the CSV header row is written once before the first record,
and one detail row is written per record. There is no zero-skip eligibility test: every
record in the work file produces a row.

**Business Impact:**
- What "active student" means (filters by report month, school, course unit, and status) is
  implemented in SST890, which is not staged -- the population definition is Unable to
  determine from source code from this module's staged sources.
- The CSV month label is the report month as entered ("Active Student By Coures,Unit,School
  For The Month <YM>" -- note the misspelling "Coures" in the source title).

**Source:** SST889JQ line 65 (CALL SST890 PARM(&MSTR &MCRSEU &RPYM)); SST889 lines 111-211
(READ WRKSSN loop; N10 -> EXCPT ADDRC1 header; per-record EXCPT ADDRC2); line 71 (WTITLE =
TTL,1 + WRPYMC); SST890 not staged.

---

### BR-018: The Summary Extract Uses a Second Writer and Its Own Work Members

**Rule:** If the summary report is selected, SST889JQ calls SST889J2 with the report month.
SST889J2 obtains its OWN unique member name (MBRGET), creates per-run SGPOST1 and WORKFILE
members, opens its own query file over WRKSSN (WRKSSN2, a different key from the detail
query file), calls the unstaged summary writer SST115, builds and e-mails its CSV, and then
cleans up its own members.

**Business Impact:**
- The summary CSV layout and the meaning of the summary key fields (including SSN002, which
  appears only in the summary sort key) are defined in SST115, which is not staged -- Unable
  to determine from source code.
- The detail and summary e-mails are separate deliveries (separate files, separate target
  lookups).

**Source:** SST889JQ lines 151-153 (IF &REP2 = 'X' CALL SST889J2 PARM(&RPYMC)); SST889J2
lines 41-117 (MBRGET &MBR2; ADDMBR/OVRDBF SGPOST1+WORKFILE; OPNQRYF WRKSSN2; CALL SST115;
CPYTOIMPF x2; MENU55; SMLFTPC1; cleanup). SST115 not staged.

---

### BR-019: No E-Mail Is Sent When There Is No Data

**Rule:** After the CSV and message stream files are copied for a report, the job checks for
the message ID CPF2817 ("No records in file"). If it occurs, that report's e-mail delivery is
skipped entirely (both the detail branch and the summary branch have the guard).

**Business Impact:**
- When a report produces no records, no e-mail is sent for that report; processing continues
  to the other report (if selected) and then to cleanup.

**Source:** SST889JQ line 114 (detail branch); SST889J2 line 86 (summary branch); both
MONMSG MSGID(CPF2817) EXEC(GOTO END of the respective program).

---

### BR-020: Each E-Mailed CSV Is Sent via FTP to a Configured Recipient

**Rule:** For each report, the job copies the per-run WORKFILE member to a stream file as a
PC-ASCII, LF-delimited fixed-length CSV, and copies the SGPOST1 member to a stream file as a
CRLF message file. It then looks up two target values from the menu system (option 200 for
the message target, option 214 for the attachment target) via MENU55, and calls SMLFTPC1 to
FTP the CSV attachment to the configured e-mail destination. The menu comment says "option#
200 & 201" but the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- SMLFTPC1, the MENU55 targets' meaning, and the exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 and the target semantics are not staged).

**Source:** SST889JQ lines 84-112 and 124-146 (detail branch); SST889J2 lines 63-84 and
93-112 (summary branch).

---

### BR-021: The Job Queue Name Comes from the Menu System (Option 9322)

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 9322 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. Note
  this option value (9322) differs from the 8228 used by the enrolment download modules. If
  the menu option value 9322 is missing or empty, the job queue resolution behaviour
  depends on MENU16 -- Unable to determine from source code.

**Source:** SST888CL lines 51-55 (CHGVAR &CTLQS VALUE(9322); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-022: Scheduled vs Immediate Submission

**Rule:** If a run-at date was entered, the job is submitted scheduled at that date and time
(SCDDATE/SCDTIME converted to character form). If no run-at date was entered, the controller
branches to an immediate submission with no schedule.

**Business Impact:**
- Scheduled runs do not start until the given date and time; the user can log off immediately
  after accepting.

**Source:** SST888CL lines 59-67 (IF &XRUNDT *EQ 0 -> GOTO SCREEN1; else SBMJOB with
SCDDATE/SCDTIME) and lines 69-73 (SCREEN1: SBMJOB without schedule).

---

### BR-023: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SST889JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SST888CL line 65 and line 72 (CALL MSGJOBQ 'SST889JQ ').

---

### BR-024: Keyed Query Files Over the Student Work File Are Opened but Not Used by the Writers

**Rule:** For the detail report, SST889JQ opens a query file (WRKSSN1) over the per-run
WRKSSN member keyed on Course + Course Unit + Store + Class Type + Class Number
(SSNCSM + SSNUSM + SSNSTR + SSNTX2 + SSNCLN) before calling SST889, and closes it
afterwards. For the summary report, SST889J2 opens WRKSSN2 keyed on the same five fields
with one additional field inserted before Class Number -- SSN002 -- so the summary key is
Course + Course Unit + Store + Class Type + SSN002 + Class Number
(SSNCSM + SSNUSM + SSNSTR + SSNTX2 + SSN002 + SSNCLN). The business meaning of the field
SSN002 is Unable to determine from source code. However, both writers declare WRKSSN as a
plain sequential input file and never reference the query file names; the query files are
therefore opened and closed but not used by any staged program in this module.

**Business Impact:**
- No observable business effect in the staged source. The sort keys indicate the INTENDED
  CSV ordering (detail: by course, unit, school, class type, class; summary: by course, unit,
  school, class type, SSN002, class); the actual staged order is the physical order of the
  WRKSSN member produced by SST890. The purpose of the query files is Unable to determine
  from source code (leftover design or an unstaged consumer).
- During job execution temporary query files named WRKSSN1/WRKSSN2 exist on the system.

**Source:** SST889JQ lines 71-74 (OPNQRYF WRKSSN1 ... CALL SST889 ... CLOF); SST889J2 lines
51-54 (OPNQRYF WRKSSN2 ... CALL SST115 ... CLOF); SST889 line 27 (F-spec: FWRKSSN IF E DISK
-- no key, no reference to WRKSSN1).

---

### BR-025: Several Detail CSV Columns Carry Dead Values in the Staged Source

**Rule:** Because several lookups were commented out over the module's life, the staged
detail writer (SST889) produces the following fixed/blank values in the 26-column detail
CSV: Crse Fee and Tuition Fee are always 0 -- the course fee table lookup (SGMCUF) that
would set them is entirely commented out and its gate indicator (68) is never set; Level is
always blank -- it is blanked on every record and the course unit level copy was commented
out; Entry Sts is always blank -- the entry status lookup was commented out (only Exit Sts
is populated from the movement table); Day, StrTime, EndTime, Tchr#, Teacher Name, and Tchr
JDate are always blank/zero -- the per-record assignments that would fill them (the day and
start/end-time copies, and the STCMST teacher-name lookup) are all commented out. The Type
and Unit Description columns are also effectively blank: their only assignment is a dangling
N99 copy of the course unit table fields (SGUTYP / SGUDSC) that runs when the BASE master
chain finds a record, but the course unit chain that would load those fields was commented
out, so the copied value is blank in practice -- see Technical Observations. The
live-valued columns are: Student#, Sch (on store match), Base (on base match), Course,
CrseUnit, Str Date, End Date, Exit Sts (on movement match), BirthDate, Age, Postal, Class#,
Sch#, and No. Of Hrs (computed).

**Business Impact:**
- A recipient of the detail CSV today receives rows in which those columns are
  predictably empty or zero. If the business still expects fees, times, or teacher names,
  the commented-out lookups must be restored.
- "No. Of Hrs" is live but is computed by truncating (end time - start time) to whole
  hours (the minutes are discarded), so it is a coarse measure.

**Source:** SST889 O-spec lines 463-574 (26 live header/detail columns); GETFEE subroutine
lines 215-277 (indicator 68 never set in live code; lookups commented out); lines 147-152
(ZCLVL blanked, level copy commented out, dangling N99 copies of SGUTYP/SGUDSC after the
SGMBSE chain); lines 163-166 (entry status commented out, exit status live); lines 127-128
(Class# and Sch# copies live); lines 203-204 and CMPHR lines 282-306 (No. Of Hrs
computation, DIV 60 H truncation); INTDTL lines 310-347 (per-record initialisation);
commented blocks lines 186-202 (day/teacher) and 222-266 (fee tables).

---

### BR-026: The Legacy *CGIRX Output File Is Still Declared

**Rule:** The detail writer still declares the legacy *CGIRX file (258-byte records) as an
output file in its F-spec, and its O-spec still emits each row to *CGIRX as well as to
WORKFILE. The background job's member management for *CGIRX (ADDMBR, OVRDBF, ZAPMBR) is
commented out, so SST889 writes to the BASE *CGIRX file (whatever member the environment
resolves) on every detail run.

**Business Impact:**
- Every detail run appends/overwrites data in the legacy *CGIRX file outside per-run member
  isolation -- a side effect that is invisible in the menu flow and a migration hazard.
- Whether the live *CGIRX O-spec is intentional is Unable to determine from source code.

**Source:** SST889 lines 37-38 (F-specs: WORKFILE OF 512 and *CGIRX OF 258), 349-350 and
463-464 (O-spec emits to both WORKFILE and *CGIRX for ADDRC1/ADDRC2); SST889JQ lines 53-54
and 158-159 (ADDMBR/OVRDBF *CGIRX and ZAPMBR *CGIRX commented out).

---

## 5. Process Flow

1. The user selects Active Student Extract And Download from the menu. SST888CL obtains a
   unique member name (MBRGET), creates and overrides per-run members WRKDLC and WRKDPT, and
   calls SST888 with the parameters pre-initialised.
2. SST888 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but only used in the commented-out sales-team check), and initialises the screen
   title "Active Student Extract And Download" and pre-fills the Report Month with the
   current system month.
3. SCRN1 is displayed. The user may: enter a School number or press Cmd02 (Multi School,
   SST632 picker); enter a Course Unit or press Cmd04 (Multi Course Unit, SST633 picker);
   edit the Report Month; mark X in one or both report boxes; optionally give a Run at Date
   and Run at Time.
4. On each screen return the system validates (in order): school exists (if entered and not
   multi); course unit exists and has a course (if entered and not multi); month not blank;
   month is a valid year-month; month within allowed year range; at least one report
   selected and only X used; run-at date/time pairing; run-at date valid and in year range;
   run-at date not before today; run-at time valid and not already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted;
     the screen is redisplayed.
5. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'CANCEL  '); SST888CL removes
   the WRKDLC/WRKDPT members and ends without submitting anything.
6. **Cmd07 (Accept Selections), all validations passed:** SST888 writes the single store to
   the WRKDLC member and the single course unit to the WRKDPT member (WRTDTA), and returns
   CANCOD = 'ACCEPT  '.
7. SST888CL looks up the target job queue name from menu option value 9322 (MENU16),
   converts the numeric month to character form, then submits ONE background job:
   - Run-at date given: SBMJOB SST889JQ scheduled at the entered date and time.
   - No run-at date: SBMJOB SST889JQ immediately.
8. SST888CL sends the job queue notification (MSGJOBQ, identifier "SST889JQ") and ends.
9. The background job SST889JQ adds/overrides per-run members SGPOST1, WORKFILE, and WRKSSN
   (shared), re-overrides WRKDPT/WRKDLC to the member created by the controller, and calls
   SST890 (not staged) to extract the active student population into WRKSSN.
10. **If the detail report is selected:** SST889JQ opens the WRKSSN1 query file (unused),
    calls SST889 (writes the header row once and one CSV row per WRKSSN record, resolving
    school short name, base name, course unit type, exit status, occupation, etc.), closes
    the query file, builds the CSV and message stream files, and -- if records exist --
    e-mails the CSV via SMLFTPC1. It then removes and deletes the WORKFILE member for this
    report.
11. **If the summary report is selected:** SST889JQ calls SST889J2, which creates its own
    per-run members, opens the WRKSSN2 query file (unused), calls SST115 (not staged),
    builds and e-mails the summary CSV, and cleans up its own members.
12. SST889JQ removes all file overrides and deletes the SGPOST1, WRKSSN, WRKDPT, and WRKDLC
    per-run members (the *CGIRX and the summary-path WORKFILE member removals are commented
    out at the END label).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Active Student Extract And Download from menu] --> B[Controller creates per-run WRKDLC and WRKDPT members and calls SST888 SCRN1]
    B --> C[Report Month pre-filled with current system month]
    C --> D[Optional School or Cmd02 Multi School, optional Course Unit or Cmd04 Multi Course Unit, report checkboxes, optional Run at Date and Time]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CANCOD = CANCEL, members removed, controller ends, no job submitted]
    E -- no --> G{School and Course Unit valid when entered}
    G -- no --> D
    G -- yes --> H{Month valid: not blank, valid YYYYMM, in year range}
    H -- no --> D
    H -- yes --> I{At least one report marked X, no other marks}
    I -- no --> D
    I -- yes --> J{Run at Date and Time valid when provided}
    J -- no --> D
    J -- yes --> K{Cmd07 Accept pressed}
    K -- no --> D
    K -- yes --> L[Selected store and course unit written to per-run work members]
    L --> M[Controller looks up job queue name from menu option 9322 via MENU16]
    M --> N{Run at Date provided}
    N -- yes --> O[SBMJOB SST889JQ scheduled at entered date and time]
    N -- no --> P[SBMJOB SST889JQ runs immediately on job queue]
    O --> Q[MSGJOBQ notification SST889JQ]
    P --> Q
    Q --> R[Batch SST889JQ creates per-run SGPOST1 WORKFILE WRKSSN members, calls SST890 to populate WRKSSN]
    R --> S{Detail report selected}
    S -- yes --> T[Open WRKSSN1 query file, CALL SST889 writes detail CSV to WORKFILE, close query file]
    T --> U[Build CSV and message stream files, email via SMLFTPC1 if data exists]
    S -- no --> V{Summary report selected}
    V -- yes --> W[CALL SST889J2, own members, WRKSSN2 query file, CALL SST115 writes summary CSV, email if data exists]
    V -- no --> Y[Cleanup]
    U --> V
    W --> Y
    Y --> Z[DLTOVR all, ZAPMBR SGPOST1 WRKSSN WRKDPT WRKDLC, job ends]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | School (accept) | Must exist in the store master (when entered and not multi-selected) | "School code does not exist." -- school highlighted |
| V-002 | SCRN1 | Course Unit (accept) | Must exist in the course unit table (when entered and not multi-selected) | "Course unit does not exist." -- course unit highlighted |
| V-003 | SCRN1 | Course Unit (accept) | The unit's course must exist in the course master | "Course code does not exist for course unit selected." -- course unit highlighted |
| V-004 | SCRN1 | Report Month (accept) | Must not be blank (zero) -- pre-filled with current month | "Report month must not be blank !" -- month highlighted |
| V-005 | SCRN1 | Report Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-006 | SCRN1 | Report Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-007 | SCRN1 | Report checkboxes | At least one report must be marked; only X or blank is a valid mark | "At least one report must be selected." / "Please use 'X' only" -- report field(s) highlighted |
| V-008 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-009 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-010 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-011 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-012 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 (see BR-014 source note) | "Invalid Run at Time entered." -- time highlighted |
| V-013 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid.

---

## 7. Data Entities

### System Control

**Purpose:** Provides the screen description texts (DSC) and the screen footer text shown on
SCRN1. Accessed as a single control record, opened, chained, and closed at startup. Physical
file: MENUCTL (BIBASSRC/CTLSRC).

| Business Field Name | Description |
|---|---|
| System Name Centred | Displayed at the top of SCRN1 |
| Screen Description 1 | "(Blank = all)" -- course unit field text when not multi-selected |
| Screen Description 2 | "(Blank = all authorised schools)" -- school field text when not multi-selected |
| Screen Description 3 | "Multi-selected" -- shown when a picker was used |
| Screen Title Footer | Displayed at the bottom of SCRN1 |

### School

**Purpose:** The store master used to validate a single school entry and to resolve the
school short name in the detail CSV. Physical file: TBLSTR (staged in _SUBPROGRAMS).

| Business Field Name | Description |
|---|---|
| Store Number | Numeric store code (3 digits) -- chain key |
| Store Name | 30-char store name shown next to the School field |
| Store Short Name | Short name shown in the detail CSV "Sch" column |

### Course Unit

**Purpose:** The course unit table used to validate a single course unit entry, display its
description, and carry level/type to the detail CSV. Physical file: SGMCCUL1 (logical file,
staged in _SUBPROGRAMS).

| Business Field Name | Description |
|---|---|
| Course Unit Number | 8-char unit code -- chain key from the screen (WGUSNM) |
| Course Number | The unit's course code (validated against the course master) |
| Unit Description | 40-char description shown next to the Course Unit field |
| Level | 2-char level (copy to the CSV is commented out -- always blank) |
| Type | 1-char class type (dangling N99 -- see BR-025/Technical Observations) |

### Course

**Purpose:** The course master used to confirm that the selected course unit's course number
exists. Physical file: SGMCCT (staged in _SUBPROGRAMS; UNIQUE key SGCNUM 6,0).

| Business Field Name | Description |
|---|---|
| Course Number | Numeric course code (6 digits) -- chain key |

### Base

**Purpose:** The base master used to resolve the base name shown in the detail CSV "Base"
column. Physical file: SGMBSE (staged in _SUBPROGRAMS).

| Business Field Name | Description |
|---|---|
| Base Number | Base code (SSNBNM in the student record) -- chain key |
| Base Name | 8-char base name shown in the CSV |

### Student Master (SSTMST)

**Purpose:** The student master, keyed by Student Number. SST889 chains it on the student
extract record's student number (WRKSSN.SSNSNM -> SSTMST.SSNUMB) to fetch the gender code
and occupation code for the detail CSV. Physical file: SSTMST (staged in _SUBPROGRAMS;
record SSTMST, key SSNUMB 8,0). Both columns were removed from the CSV output in
modification 310521 ("Remove Gender, Race, Occupation") but the fields are still fetched and
held in work fields (ZTGENC, ZSOCCU) that are no longer written to the CSV.

| Business Field Name | Physical Field | Description |
|---|---|---|
| Student Number | SSNUMB (8,0, key) | Chain key from WRKSSN.SSNSNM |
| Gender Code | SSGENC (1A) | Fetched to ZTGENC; CSV column removed (310521) |
| Occupation Code | SSOCCU (3A) | Fetched to ZSOCCU; CSV column removed (310521) |

### Staff/Teacher Master (STCMST)

**Purpose:** A master file chained, in commented-out code only, on a teacher-number field
(WRKSSN.SSNTCH) to fetch a teacher's name (STFNAM/STLNAM/STONAM, built via ARR004) and
join date (STJDAT) for the detail CSV "Teacher Name"/"Tchr JDate" columns. The chain is
commented out in the staged source, so those columns are never populated. Physical file:
STCMST (not staged). The file name's business meaning is inferred from the STxxx name
fields; whether it is a staff table or a course-teacher table is Unable to determine from
source code.

### Student Movement

**Purpose:** The movement/exit-status table chained by the exit status code to fetch the
exit status text for the detail CSV. Physical file: SSTMOV (staged in _SUBPROGRAMS).

| Business Field Name | Description |
|---|---|
| Exit Status Code | Chain key (SSNETX in the student record) |
| Movement Status | 3-char status text shown in the CSV "Exit Sts" column |

### Active Student Extract Record (WRKSSN)

**Purpose:** The per-run work file holding one record per active student, populated by the
unstaged extractor SST890 and read by the writers. Definition NOT staged -- field meanings
inferred from usage in SST889 and the OPNQRYF keys.

| Business Field (inferred) | Physical Field | Description |
|---|---|---|
| Student Number | SSNSNM | Shown in the CSV "Student#" column |
| Course | SSNCSM | CSV "Course" column; first sort key |
| Course Unit | SSNUSM | CSV "CrseUnit" column; second sort key |
| Store | SSNSTR | Chained to the store master; third sort key |
| Class Type | SSNTX2 | Detail sort key (replaces the old postal field) |
| Class Number | SSNCLN | CSV "Class#" column (live copy); last sort key |
| Store Base Number | SSNBNM | Chained to the base master |
| Age | SSN001 | CSV "Age" column |
| (unnamed field) | SSN002 | Additional summary sort key (WRKSSN2); meaning Unable to determine from source code |
| Birth Date | SSNASD | CSV "BirthDate" column |
| Course Start Date | SSNCSD | CSV "Str Date" column |
| Course End Date | SSNCED | CSV "End Date" column |
| Exit Status Code | SSNETX | Chained to the movement table |
| Postal | SSNTX1 | First 2 characters shown in the CSV "Postal" column |
| Class Start Time | SSNSTH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "StrTime" copy is commented out |
| Class End Time | SSNETH | Feeds the computed "No. Of Hrs" (CMPHR); the direct "EndTime" copy is commented out |
| Day Code | SSNDAY | (assignment to CSV commented out) |

### School Selection Work File (WRKDLC)

**Purpose:** Per-run selection work file: when a single store is chosen, its number is
written under Billing Store. Physical file: WRKDLC (staged in _SUBPROGRAMS; staged layout is
the "Delivery Charge Work File" -- repurposed here).

| Business Field Name | Physical Field | Description |
|---|---|---|
| Selected Store | WSTORE | 3-digit store number; key of the file |

### Course Unit Selection Work File (WRKDPT)

**Purpose:** Per-run selection work file: when a single course unit is chosen, its unit
number is written under ASNUM (department/sub-department/class/sub-class keys zeroed).
Physical file: WRKDPT (staged in _SUBPROGRAMS; staged layout is "Vendor/Dept/Sub Dept as
Key").

| Business Field Name | Physical Field | Description |
|---|---|---|
| Selected Unit Number | ASNUM | From the course unit table's unit number; key of the file |
| Department / Sub-Dept / Class / Sub-Class | IDEPT, ISDEPT, ICLAS, ISCLAS | Written zero |

### Extract CSV Output (WORKFILE)

**Purpose:** The per-run output work file (512-byte fixed records) that the writers emit the
CSV rows to. Definition not staged; the layout is defined by the O-spec of SST889 (detail).
The summary layout is defined by the unstaged SST115.

| Business Field Name | Description |
|---|---|
| CSV Row | 512-byte fixed record: quoted, comma-separated columns per BR-017/BR-025 |

### Download Message (SGPOST1)

**Purpose:** Per-run work file holding the e-mail message body. Who populates it is Unable to
determine from source code (not written by SST889; presumably SST890 or an unstaged helper).

| Business Field Name | Description |
|---|---|
| Message Body | Text copied to the e-mail message stream file (CRLF delimited) |

### Legacy Report File (*CGIRX)

**Purpose:** A legacy 258-byte fixed output file still declared by SST889 (F-spec + O-spec);
the writers emit every row to it in addition to WORKFILE. Member management is commented out
in the job, so the base file is written directly. Definition not staged; see BR-026.

| Business Field Name | Description |
|---|---|
| (legacy row) | 258-byte fixed record; layout per the SST889 O-spec (external relative to WORKFILE) |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SST888 | Selection screen (called by SST888CL) | Available (staged in this module folder) |
| SST889JQ | Background extract job (submitted by SST888CL) | Available (staged in this module folder) |
| SST889J2 | Summary report sub-job (called by SST889JQ) | Available (staged in this module folder) |
| SST889 | Detail CSV writer (called by SST889JQ) | Available (staged in this module folder) |
| SST890 | Populate WRKSSN with the active student population (called by SST889JQ) | Not found |
| SST115 | Summary CSV writer (called by SST889J2) | Not found |
| SST632 | Multi-school picker screen (called by SST888 on Cmd02) | Available (staged in _SUBPROGRAMS) |
| SST633 | Multi-course-unit picker screen (called by SST888 on Cmd04) | Available (staged in _SUBPROGRAMS) |
| SST891 | Former CSV preparation helper | Not found (call commented out) |
| SGM527 | Sales-team school access check | Available (staged in _SUBPROGRAMS) -- NOT called (commented out) |
| DEV567 | Build/prepare CSV (called by SST889JQ and SST889J2) | Not found |
| DEV584 | Retrieve e-mail/message text (called by SST889JQ and SST889J2) | Not found |
| DEV568 | Build document/stream-file names (called by SST889JQ and SST889J2, x2 each) | Not found |
| SMLFTPC1 | FTP CSV attachment to e-mail destination (called by SST889JQ and SST889J2) | Not found |
| SMLFTPCL | Former FTP helper | Not found (call commented out) |
| MBRGET | Get next available work-file member name | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add per-run member to work file | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Remove per-run work member | Available (staged in _SUBPROGRAMS) |
| MENU16 | Menu option value lookup (job queue name, option 9322) | Available (CTLSRC) |
| MENU55 | Menu option value lookup (e-mail targets, options 200/214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job queue completion notification | Available (CTLSRC) |
| DATE10 | Retrieve current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT505 | Build 8-digit date from day-month-year + century | Available (staged in _SUBPROGRAMS) |
| IDATE | Date validity utility (run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion (SYS->YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | Retrieve system date (6-digit) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SST888FM | SCSRC | Workstation (display) | SCRN1 selection screen |
| MENUCTL | CTLSRC | Read (chain) | Screen header/descriptions/footer |
| MENUPRF | CTLSRC | Read (chain) | Chained on logged-on user profile; result only used in the commented-out access check |
| TBLSTR | MMSRC | Read (chain) | Store master -- school validation (SST888) and short name (SST889) |
| SGMCCT | SCSRC | Read (chain) | Course master -- course existence check (SST888) |
| SGMCCUL1 | SCSRC (logical file) | Read (chain) in SST888; chain commented in SST889 | Course unit table -- unit validation (SST888); in SST889 the chain is commented out and only dangling N99 references to SGUTYP/SGUDSC remain |
| SGMBSE | SCSRC | Read (chain) | Base master -- base name (SST889) |
| SSTMST | SCSRC | Read (chain) | Student master (gender/occupation) -- chained by student number (SST889); staged in _SUBPROGRAMS |
| STCMST | not staged | Declared; chain commented out | Staff/teacher master (name, join date) -- chain commented out (SST889) |
| SGMCLS | SCSRC | Declared; used only in commented course-fee block | Course (class) table -- lookups commented out (SST889); staged in _SUBPROGRAMS |
| SSTMOV | SCSRC | Read (chain) | Movement table -- exit status (SST889) |
| SGMCUF | SCSRC | Declared; used only in commented course-fee block | Course fee table -- lookups commented out (SST889); staged in _SUBPROGRAMS |
| TBLFLD | MMSRC | Declared; used only in commented lookup | Field code table -- lookup commented out (SST889); staged in _SUBPROGRAMS |
| *SCHUAL | SCSRC | F-spec commented out (not opened) | Staff/sales-team file -- F-spec and chain both commented out (SST888) |
| WRKSSN | SCSRC (work file) | Read (sequential), per-run member | Per-student extract; populated by SST890 (not staged) |
| WRKSSN1 / WRKSSN2 | query files (OPNQRYF) | Opened, not used by staged writers | See BR-024 |
| WRKDPT / WRKDLC | SCSRC (work files) | Read/Update, per-run members | Per-run selection (store, course unit) |
| WORKFILE | SCSRC (work file) | Output, per-run member | CSV output written by SST889/SST115 |
| *CGIRX | not staged | Output (base file) | Legacy 258-byte rows still emitted by SST889; see BR-026 |
| SGPOST1 | not staged | Read (CPYTOIMPF), per-run member | E-mail message body; populator not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in staged source -- SST888CL contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority |
| Sales-team school check | Present in design (modification 290212, SGM527 over *SCHUAL) but commented out in current source -- the empty OUTCDA test remains (BR-001) |
| Record locking | No locking of business records in the interactive part; WRKDPT/WRKDLC per-run members are written by the interactive program (UNLCK used after the multi-school picker); the background job opens WRKSSN with SHARE(*YES) |
| File overrides | SST888CL creates and overrides WRKDPT/WRKDLC during the interactive run; SST889JQ adds/overrides SGPOST1/WORKFILE/WRKSSN and re-overrides WRKDPT/WRKDLC; all overrides cleared (DLTOVR FILE(*ALL)) at the end of the batch job and on cancel |

---

## 10. Error Messages

All error messages are stored in a compile-time ERR array in SST888 (18 elements, 60
characters each, starting at element 1).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "School code does not exist." | A single school number is entered that is not in the store master | School |
| ERR,2 | "Course unit does not exist." | A single course unit is entered that is not in the course unit table | Course Unit |
| ERR,3 | "At least one report must be selected." | Neither report box is marked X | Both report fields |
| ERR,4 | "Please use 'X' only" | A report box contains a value other than X or blank | Offending report field |
| ERR,5 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds checks, or already past when date is today | Run at Time |
| ERR,9 | "Report month must not be blank !" | Report Month is zero when the screen is returned | Report Month |
| ERR,10 | "Report month must be in YYYYMM format." | Report Month does not form a valid month | Report Month |
| ERR,11 | "Start time must be entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,12 | "Invalid start time entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,13 | "End time must be entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,14 | "Invalid end time entered." | Defined but never referenced in the staged C-spec | (none) |
| ERR,15 | "End time must be > start time." | Defined but never referenced in the staged C-spec | (none) |
| ERR,16 | "You are not authorised to access this school." | Defined; the SGM527 access check that would display it is commented out (BR-001) | School (per the commented code) |
| ERR,17 | "Course code does not exist for course unit selected." | The selected unit's course is not in the course master | Course Unit |
| ERR,18 | "Day code does not exist." | Defined but never referenced in the staged C-spec | (none) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No school-scoping authorization | The sales-team check (SGM527 over *SCHUAL) is commented out, so any user can extract for any school. If the business expects staff to see only their own stores, that control is NOT in force in the staged source. | BR-001 |
| Population definition unstaged | SST890 (which fills the student work file and therefore defines "active student" for the month, school, and course unit filters) is not staged. | BR-017 |
| Summary report unstaged | SST115 (the summary writer) is not staged; the summary CSV layout is undocumented. | BR-018 |
| CSV/Email helpers unstaged | DEV567, DEV584, DEV568, and SMLFTPC1 are not staged; the exact CSV assembly, e-mail formatting, and FTP delivery mechanics are Unable to determine from source code. | BR-020 |
| Dead CSV columns | Several detail CSV columns (Level, Type, Crse Fee, Tuition Fee, Entry Sts, Day, StrTime, EndTime, Tchr#, Teacher Name, Tchr JDate, Unit Description) carry blank/zero values because their lookups are commented out (BR-025). Recipients should not rely on them. | BR-025 |
| Legacy *CGIRX file written on every run | The detail writer still emits rows to the legacy *CGIRX file (member management commented out); the base file is written outside per-run isolation. | BR-026 |
| WRKSSN/SGPOST1 populators unstaged | Who fills the per-run WRKSSN and SGPOST1 members is not in the staged source (presumed SST890). | BR-017, BR-018 |
| E-mail targets resolved at runtime | The e-mail/attachment targets come from menu options 200/214 (MENU55). A misconfiguration points the e-mail at the wrong destination; target semantics are Unable to determine from source code. | BR-020 |
| Job queue resolved at runtime | The target job queue comes from menu option 9322 (MENU16). | BR-021 |
| Time validation anomaly | As written, the minutes/seconds checks would reject most valid run-at times (see BR-014 source note). | BR-014 |
| No user confirmation of the job | Accepting the selection immediately submits a background job that e-mails one or two CSVs. There is no second confirmation step. | BR-016 |
| WORKFILE member cleanup is partial | The detail branch deletes its WORKFILE member, but at the END label the WORKFILE removal is commented out; on a summary-only run the WORKFILE member created by SST889JQ is never deleted. | BR-016, BR-018 |
| Legacy screen TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- a stale description carried over from the original screen template. | -- |

---

## 12. Considerations for Modernisation

1. **Re-enable or remove the sales-team school check (BR-001).** If staff must only access
   their own stores, restore the SGM527/*SCHUAL check (or an equivalent permission model);
   otherwise remove the dead OUTCDA test and the unreachable error.

2. **Resolve the time-validation anomaly (BR-014).** Verify the intended behaviour of the
   minutes/seconds checks; if the original JDA check is meant, restore the remainder
   operations or replace the whole scheme with native time handling.

3. **Stage or document the unstaged programs.** SST890 (population definition), SST115
   (summary layout), DEV567/DEV584/DEV568 (CSV/message assembly), and SMLFTPC1 (e-mail/FTP)
   define the actual output and delivery; any migration needs their full specification.

4. **Decide the fate of the dead CSV columns (BR-025).** Either restore the commented-out
   lookups (fees, level, type, unit description, entry status, day, times, teacher) or
   remove the columns from the header row so recipients are not misled.

5. **Remove the legacy *CGIRX output (BR-026).** The F-spec, O-spec, and commented member
   management should be deleted together; writing the base file every run is a hazard.

6. **Make the query files meaningful or delete them (BR-024).** If the intended sort order
   matters, read through WRKSSN1/WRKSSN2 (or sort explicitly); otherwise delete the OPNQRYF
   work.

7. **Fix the WORKFILE member cleanup.** The summary-only path leaves the JQ-level WORKFILE
   member behind; clean up all per-run members deterministically.

8. **Surface and validate the e-mail and job-queue targets.** Resolving recipients from menu
   options (200/214) and the queue from option 9322 is invisible to users.

9. **Add a submission confirmation.** Accepting immediately queues a job that e-mails files;
   a confirmation summary (month, school/unit scope, reports, scheduled start) would reduce
   unintended runs.

10. **Replace shared date utilities with built-ins** and fix the stale SCRN1 TEXT.

---

*End of SST888 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SST888_Active_Student_Extract_Download\SST888FM.DSPF*
*Business rules traced to local source: SST888.RPG, SST888CL.CLP, SST888FM.DSPF, SST889.RPG, SST889JQ.CLP, SST889J2.CLP*
*Document standard: Business View v2 | December 2026*
