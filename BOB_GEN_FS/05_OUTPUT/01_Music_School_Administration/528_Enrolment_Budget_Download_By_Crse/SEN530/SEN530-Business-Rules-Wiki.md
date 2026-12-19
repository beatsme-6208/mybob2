# Enrolment/Budget Download By Course
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the
Enrolment/Budget Download By Course module (SEN530) in plain business language. It is
intended for business stakeholders, system analysts, testers, and anyone planning migration
or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (selection screen -- report month, optional run-at date/time;
no option checkboxes) -- confirmed from local read of SEN530FM.

**Module shape:** This is the by-COURSE companion of the by-School module (SEN522). There are
NO option checkboxes. A single background job (SEN531JQ) always produces the full by-course
enrolment/budget extract for the chosen report month, writes a CSV, and e-mails it. Two
differences from the by-School module are notable: (1) the email-address gate IS enforced in
this module (users without an email address in the employee master cannot use it), and (2)
the "system month + 1" month cap is correctly implemented (the by-School module's version of
this check is defective -- see that module's documentation).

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

The Enrolment/Budget Download By Course module lets an authorised user prepare one background
job that computes per-course enrolment counts for a chosen report month, assembles a CSV
file, and e-mails the CSV to a configured recipient. The interactive part only collects and
validates the report month and an optional run-at date/time; there are no per-extract
options. The actual computation, CSV assembly, and e-mail delivery run in a single
background job (SEN531JQ).

| Property | Value |
|---|---|
| Module Name | Enrolment/Budget Download By Course |
| S No | S528 |
| Primary Program | SEN530 |
| Controller | SEN530CL |
| Batch Job Program | SEN531JQ (companion, staged) |
| Extract/Writer Program | SEN531 (companion, staged) |
| Screen File | SEN530FM |
| DDS Record Formats | SCRN1 (selection screen) |
| Month-Derivation Program | SEN532 (not staged) |
| CSV/Email Helpers | DEV567, DEV584, DEV568, SMLFTPC1 (not staged) |
| Business Area | Music School Administration |

The per-course CSV produced has the following columns (from the O-spec header in SEN531):
Course, Description, Base#, Last Mth No. Of Student, New Enrolment, Withdrawl,
Graduation/Completion, Transfer In, Transfer Out, Conversion In, Conversion Out, Number Of
Students, %, Last Yr Rpt YM Students, %, Budget No. Of Students, %.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Enrolment/
Budget Download By Course"). The exact menu option number was not confirmed from source code.

The staged entry point (SEN530CL) contains NO call to SGM580 or GETUSR. Access is therefore
enforced by the calling menu and by IBM i object authority, not by a program-level school
user check. However, the main program (SEN530) DOES enforce an email-address gate: the user
must have an email address in the employee master to be able to accept a selection (see
BR-006).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Enrolment/Budget Download By Course option |
| 4 | The selection screen (SCRN1) opens -- no school user authentication screen (the user is checked for an email address) |
| 5 | If the user has no email address in the employee master, the error "You do not have email address in employee master." is shown on every return and the selection can never be accepted |
| 6 | Enter the Report Month (YYYYMM) and optionally a run-at date/time, press Cmd07 |
| 7 | The background job SEN531JQ is submitted and a job queue notification is sent |

---

## 3. User Stories

### US-001: Open the Module from the Menu

**As a** school administration user,
**I want to** open the Enrolment/Budget Download By Course module directly from the menu,
**so that** I can prepare an enrolment/budget download without extra sign-in steps.

**Business Rules Covered:** BR-001, BR-006

---

### US-002: Choose the Report Month

**As a** school administration user,
**I want to** specify which month's enrolment/budget data to download, with the system
checking the month is real, in range, and not more than one month ahead,
**so that** I never request an impossible or empty download period.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005

---

### US-003: Schedule the Run for Later

**As a** school administration user,
**I want to** optionally give a run-at date and time, with the system checking the date and
time are valid and not in the past,
**so that** I can prepare the download in advance and have it run automatically later.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-010, BR-011

---

### US-004: Have the CSV E-Mailed to Me

**As a** school administration user,
**I want to** have the per-course enrolment/budget CSV assembled and e-mailed to a configured
recipient once the job finishes,
**so that** I receive the data without manual file handling.

**Business Rules Covered:** BR-012, BR-013, BR-014, BR-015, BR-016, BR-017, BR-018, BR-019

---

### US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background download job completes,
**so that** I know the download has finished.

**Business Rules Covered:** BR-020, BR-021, BR-022

See the User Stories document (`SEN530-User-Stories.md`) for full acceptance criteria.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication in the Staged Entry Point

**Rule:** The staged controller (SEN530CL) and main program (SEN530) contain no SGM580 school
user authentication call and no GETUSR group check. Access control is enforced by the calling
menu and by IBM i object authority.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SEN530CL can
  open the module.
- There is no minimum access level check and no school user registration requirement inside
  this module; the email-address gate (BR-006) is the only user-level check.

**Source:** SEN530CL (no SGM580/GETUSR call anywhere in the 60 lines); SEN530 (no auth calls
in F-spec or C-spec).

---

### BR-002: Report Month Is Mandatory

**Rule:** The Report Month (year-month) field must not be zero (blank) when the user tries to
accept the selection.

**Business Impact:**
- Fail: "Report month must not be blank !" is shown and the month field is highlighted.

**Source:** SEN530 lines 70-74 (WREPYM IFEQ *ZERO -> ERR,1, indicator 23, GOTO START).

---

### BR-003: Report Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is highlighted.

**Source:** SEN530 lines 75-97 (WREPYM -> XYYMM YMD, DAT507 YMD->DMY, SGM525 validity check
-> ERR,2, indicator 23).

---

### BR-004: Report Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year range
validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim and the month
  field is highlighted.

**Source:** SEN530 lines 99-107 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 23, GOTO
START; ERROR text comes back from DAT506).

---

### BR-005: Report Month Must Be At Most One Month After the System Month

**Rule:** The report month must be less than or equal to the system month plus one month. The
cap value is computed at startup: system year-month + 1, with a year-rollover adjustment (if
the month part reaches 13, 88 is added, turning e.g. 202613 into 202701).

**Business Impact:**
- The user may request the current month or the next month; any earlier month is also
  allowed (down to the DAT506 year range). A month more than one month ahead is refused.
- Fail: "Report month must be <= system month + 1 Month." is shown and the month field is
  highlighted.
- Note: unlike the by-School companion module (SEN522), where this check is defective in the
  staged source (the cap variable is never computed), this module's implementation is
  complete and works as intended.

**Source:** SEN530 lines 270-277 (Z-ADD 0 WNXTYM; WSYSYM ADD 1 WNXTYM; TTYM = WNXTYM; TTMM =
month part; WMM IFGE 13 -> ADD 88 WNXTYM -- all ACTIVE); SEN530 line 109 (WREPYM IFGT WNXTYM
-> ERR,3). ERR,3 defined at line 285.

---

### BR-006: The User Must Have an Email Address in the Employee Master

**Rule:** Before the first display, the program calls the shared email-check program (SGM670)
to test whether the user has an email address in the employee master. If the result is not
'Y', the error "You do not have email address in employee master." is placed in the error
area, and on EVERY subsequent screen return the same message is shown and the screen loops
back -- the selection can never be accepted by a user without an email address.

**Business Impact:**
- Users without an email address in the employee master CANNOT use this module at all. This
  is a hard gate (the module e-mails its output, so a reachable email is required).
- This gate is ACTIVE in this module. The by-School companion module (SEN522) has the same
  gate commented out, so the two modules differ in this respect.

**Source:** SEN530 lines 44-50 (MOVE *BLANKS QDWNYN; CALL 'SGM670' PARM(QDWNYN); IFNE 'Y' ->
MOVEL ERR,8 to ERROR -- all ACTIVE at startup) and lines 64-67 (per-return: QDWNYN IFNE 'Y'
-> MOVEL ERR,8 ERROR; GOTO START). ERR,8 defined at line 290.

---

### BR-007: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (time given, date blank): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (date given, time zero): "Invalid Run at Date entered."
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SEN530 lines 118-131 (WWRUND=0 AND WRUNTM=0 -> SKIP; WWRUND=0 with time -> ERR,4
path) and lines 187-191 (WRUNTM=0 -> ERR,6).

---

### BR-008: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The
system builds the 8-digit date from the entered day-month-year and century, then checks it
with the shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SEN530 lines 133-147 (DAT505 builds WRUNDT, IDATE validates -> ERR,4, indicator
31).

---

### BR-009: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SEN530 lines 151-159 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into ERROR,
indicator 31).

---

### BR-010: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SEN530 lines 161-183 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
-> ERR,5, indicator 31).

---

### BR-011: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is
  blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SEN530 lines 187-222 (WRUNTM range 0-235959; XMINUT = WRUNTM DIV 100 and XSECND
= copy of whole WRUNTM each checked IFGT 59 -- see the source note in section 6 below;
same-day check WRUNTM ANDLT QTIME -> ERR,6/ERR,7, indicator 32).

**Source note (time decomposition):** the staged code has no MOD (remainder) operation:
XMINUT receives `WRUNTM DIV 100` (the hour-minute part) and XSECND receives a copy of the
whole 6-digit time. Literally read, the two `IFGT 59` tests reject any run-at time other
than 000001-000059 (00:00:01-00:00:59). The intended behaviour is evident from the variable
names and message text ("hours, minutes, seconds each valid"); the identical pattern exists
in SEN522 and SEN506. Whether the staged source is a truncation of the original JDA check is
Unable to determine from source code.

---

### BR-012: A Single Background Job Produces the Whole Extract

**Rule:** The controller submits exactly one background job (SEN531JQ) for a given request.
There are no option flags: the job always performs the full by-course enrolment/budget
extract for the report month and then assembles and e-mails the CSV.

**Business Impact:**
- The user sees a single job name (SEN531JQ) in the job queue, and the output is always the
  complete by-course report for the month.

**Source:** SEN530CL lines 43-58 (SBMJOB CALL PGM(SEN531JQ) PARM(&REPYMC)); SEN531JQ line 10
(single report-month parameter, no option parameters).

---

### BR-013: Per-Run Work Members Are Created and Overridden, Then Cleaned Up

**Rule:** At the start of the job, a unique member name is obtained (MBRGET) and per-run
members are added and file-overridden for three work files: WRKDBT (shared access), SGPOST1,
and WORKFILE. In addition, a query file (WRKDB1) over WRKDBT keyed on Home Tel Number + Class
Number is opened for the writer (see BR-023). At the end, all file overrides are removed
(DLTOVR FILE(*ALL)) and the WRKDBT and SGPOST1 members are removed (ZAPMBR). The WORKFILE
member removal is currently commented out (modification 301224 "Temporary stop remove work
file WORKFILE").

**Business Impact:**
- Each run uses isolated work-file members so concurrent jobs do not overwrite each other.
- Because the WORKFILE member removal is disabled, WORKFILE members accumulate over time
  until the temporary stop is reversed -- a storage-leak risk.

**Source:** SEN531JQ lines 44-56 (MBRGET, ADDMBR + OVRDBF for WRKDBT/SGPOST1/WORKFILE,
OPNQRYF WRKDB1); lines 121-124 (DLTOVR FILE(*ALL); ZAPMBR SGPOST1; ZAPMBR WORKFILE
commented out; ZAPMBR WRKDBT).

---

### BR-014: Derived Months Are Computed by an Unstaged Program

**Rule:** Before the extract runs, the job calls SEN532 passing the report month, which
returns two derived month values (a previous month and a lower/report month). The derived
lower/report month is the month shown in the CSV title. SEN532 is not staged, so the exact
derivation of these two values is Unable to determine from source code.

**Business Impact:**
- The month label on the CSV ("YMS Enrolment Count By Course For the Month <YM>") reflects a
  derived month, not necessarily the month the user entered. The precise relationship is
  Unable to determine from source code.

**Source:** SEN531JQ line 54 (CALL SEN532 PARM(&RPYM &PRVYM &LRPYM)); SEN531 lines 51-57
(ZRPYM = WLRPYM; WTITLE = MSG,1 + ZRPYM). SEN532 not staged.

---

### BR-015: Courses With No Movement Are Skipped; A Total Row Is Written Only If Data Exists

**Rule:** The writer (SEN531) scans the per-run WRKDBT work file record by record. A record
is written as a course row only if at least one of its ten movement/measure fields is
non-zero; records where all ten are zero are skipped. The title row and column-header row are
written once before the first qualifying course row. A total row is written only if at least
one course row was written.

**Business Impact:**
- Courses with no enrolment movement for the period do not appear in the CSV.
- If no course qualifies, the CSV contains no rows and no total row (see BR-016 for the
  no-data e-mail guard).

**Source:** SEN531 lines 97-184 (READ WRKDBT loop; IF any of WITAMT/WITGST/W181MT/WAINVA/
W00AMT/W31AMT/W61AMT/W91AMT/W121MT/W151MT not 0 -> write row); lines 111-115 (first-time
writes ADDRC0 title + ADDRC2 header); lines 187-210 (IF *IN10 -> EXCPT ADDTOT).

---

### BR-016: No E-Mail Is Sent When There Is No Data

**Rule:** After the CSV and message stream files are copied, the job checks for the message
ID CPF2817 ("No records in file"). If it occurs, the job jumps to its end and skips the
e-mail delivery entirely, proceeding straight to cleanup.

**Business Impact:**
- When the extract produces no records, no e-mail is sent; the run simply ends after cleanup.

**Source:** SEN531JQ line 92 (MONMSG MSGID(CPF2817) EXEC(GOTO CMDLBL(END))).

---

### BR-017: The E-Mailed CSV Is Sent via FTP to a Configured Recipient

**Rule:** The job copies the per-run WORKFILE member to a stream file as a PC-ASCII,
LF-delimited fixed-length CSV, and copies the SGPOST1 member to a stream file as a CRLF
message file. It then looks up two target values from the menu system (option 200 for the
message target, option 214 for the attachment target) via MENU55, and calls SMLFTPC1 to FTP
the CSV attachment to the configured e-mail destination. The menu comment says "option# 200
& 201" but the code reads 0200 and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- SMLFTPC1, the MENU55 targets' meaning, and the exact e-mail mechanics are Unable to
  determine from source code (SMLFTPC1 and the target semantics are not staged).

**Source:** SEN531JQ lines 88-119 (CPYTOIMPF WORKFILE -> CSV stream file; MENU55 0200 ->
&MSGTAR; MENU55 0214 -> &ATTTAR; CALL SMLFTPC1 PARM(&MSGFIL &MSGTAR &ATTTYP &ATTFIL
&ATTTAR)).

---

### BR-018: The Course Identity Is Resolved From the Course Master

**Rule:** For each qualifying WRKDBT record, the course number (held in the WRKDBT Student
Number field, WSNUMB) is chained to the SGMCCT course master; if a matching course record
exists, its course short name (SGCSNM) and course description (SGCDSC) are placed in the CSV
"Course" and "Description" columns. The course base number is taken from the WRKDBT Class
Number field (WCLNUM) and shown in the "Base#" column. If no course match exists, the course
and description columns are left blank.

**Business Impact:**
- The human-readable course name and description in the CSV depend on the course master. A
  course number not present in the course master produces blank Course and Description
  columns (the Base# is still shown).
- Note: in this by-course module the WRKDBT fields WCLNUM and WSNUMB are repurposed to carry
  Base# and Course# respectively (their staged "debtor trx" meanings do not apply here).

**Source:** SEN531 lines 117-123 (ZGBNUM = WCLNUM; ZGCNUM = WSNUMB; CHAIN SGMCCT 91; N91:
MOVEL SGCSNM/SGCDSC to ZGCSNM/ZGCDSC); O-spec ADDRC3 (ZGCSNM at col 9, ZGCDSC at col 58,
ZGBNUMP at col 69).

---

### BR-019: Per-Course Counts and Percentages Are Computed With Divide-by-Zero Guards

**Rule:** For each course, the current "Number Of Students" is computed as: last month's
count + new enrolment - withdrawal - graduation/completion + transfer in - transfer out +
conversion in - conversion out. Three percentages are then computed against last month, last
year (same report month), and budget. Each percentage is computed only when its denominator
is non-zero (guard: IFGT 0); if the denominator is zero, the percentage stays zero.

**Business Impact:**
- A course with a zero last-month count, zero last-year count, or zero budget shows 0 in the
  corresponding percentage column rather than an error or a spurious figure.

**Source:** SEN531 lines 140-147 (ZRPACT = ZLACT + ZNWRJ - ZTRM - ZGDCM + ZTFRI - ZTFRO +
ZCOVI - ZCOVO); lines 152-167 (IFGT 0 guards for ZRPPCT/ZLYPCT/ZBGPCT); total-row guards
lines 190-207 (IFGT 0).

---

### BR-020: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SEN531JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the download job completes.

**Source:** SEN530CL line 49 and line 57 (CALL MSGJOBQ 'SEN531JQ ').

---

### BR-021: The Job Queue Name Comes from the Menu System

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. If the
  menu option value 8228 is missing or empty, the job queue resolution behaviour depends on
  MENU16 -- Unable to determine from source code.

**Source:** SEN530CL lines 36-40 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-022: Scheduled vs Immediate Submission

**Rule:** If a run-at date was entered, the job is submitted scheduled at that date and time
(SCDDATE/SCDTIME converted to character form). If no run-at date was entered, the controller
branches to an immediate submission with no schedule.

**Business Impact:**
- Scheduled runs do not start until the given date and time; the user can log off immediately
  after accepting.

**Source:** SEN530CL lines 43-48 (IF &XRUNDT *EQ 0 -> GOTO SCREEN1; else SBMJOB with
SCDDATE/SCDTIME) and lines 53-56 (SCREEN1: SBMJOB without schedule).

---

### BR-023: A Query File Over the Work File Is Opened but Not Used by the Staged Writer

**Rule:** The background job opens a query file (WRKDB1) over the per-run WRKDBT member with
a key of Home Tel Number + Class Number (WSTELH + WCLNUM) before calling the writer, and
closes it afterwards. However, the staged writer (SEN531) declares WRKDBT as a plain
sequential input file and never references the query file name in its F-spec; the query file
is therefore opened and closed but not used by any staged program in this module.

**Business Impact:**
- No observable business effect in the staged source. The query file may be a leftover from
  a keyed-read design, or it may exist to make the keyed access path available for an
  unstaged consumer -- its purpose is Unable to determine from source code.
- During job execution a temporary query file named WRKDB1 exists on the system.

**Source:** SEN531JQ lines 55-59 (OPNQRYF FILE((WRKDBT)) KEYFLD((WSTELH) (WCLNUM))
OPNID(WRKDB1); CLOF OPNID(WRKDB1) after SEN531); SEN531 line 16 (F-spec: FWRKDBT IF E
DISK -- no key, no reference to WRKDB1).

---

## 5. Process Flow

1. The user selects Enrolment/Budget Download By Course from the menu. SEN530CL calls SEN530
   with the parameters pre-initialised (month zero, no run-at date).
2. SEN530 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but not used further in the staged source), and initialises the screen title
   "School Enrolment/Budget Download By Course", the system date, the system year-month, and
   the next-month cap (system month + 1, with year rollover).
3. The email check (SGM670) runs: if the user has no email address in the employee master,
   the error message is staged for display.
4. SCRN1 is displayed. The user enters the Report Month (YYYYMM) and optionally a Run at
   Date (DD/MM/YYYY) and Run at Time (HH:MM:SS).
5. On each screen return the system validates (in order): email address present (if not,
   ERR,8 and loop); month not blank; month is a valid year-month; month within allowed year
   range; month at most one month after the system month; run-at date/time pairing; run-at
   date valid and in year range; run-at date not before today; run-at time valid and not
   already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted
     (the email failure has no field highlight); the screen is redisplayed.
6. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'KA'); SEN530CL ends without
   submitting anything.
7. **Cmd07 (Accept Selections), all validations passed:** SEN530 returns CANCOD = 'OK'.
8. SEN530CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the numeric month to character form, and submits ONE background job (SEN531JQ),
   scheduled or immediately.
9. SEN530CL sends the job queue notification (MSGJOBQ, identifier "SEN531JQ") and ends.
10. The background job SEN531JQ creates per-run work members, opens the WRKDB1 query file,
    calls SEN532 (derive months), calls SEN531 (write per-course CSV rows to WORKFILE),
    closes the query file, assembles the CSV and message stream files, and -- if data
    exists -- e-mails the CSV via SMLFTPC1. It then removes the file overrides and the
    WRKDBT/SGPOST1 work members.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Enrolment Budget Download By Course from menu] --> B[SEN530CL calls SEN530 selection screen SCRN1]
    B --> C[SGM670 checks user has email address in employee master]
    C --> D[Enter Report Month, optional Run at Date and Time]
    D --> E{Cmd01 Return pressed}
    E -- yes --> F[CANCOD = KA, controller ends, no job submitted]
    E -- no --> G{User has email address}
    G -- no --> D
    G -- yes --> H{Month valid: not blank, valid YYYYMM, in year range, at most one month ahead}
    H -- no --> D
    H -- yes --> I{Run at Date and Time valid when provided}
    I -- no --> D
    I -- yes --> J{Cmd07 Accept pressed}
    J -- no --> D
    J -- yes --> K[SEN530CL looks up job queue name from menu option 8228 via MENU16]
    K --> L{Run at Date provided}
    L -- yes --> M[SBMJOB SEN531JQ scheduled at entered date and time]
    L -- no --> N[SBMJOB SEN531JQ runs immediately on job queue]
    M --> O[MSGJOBQ notification SEN531JQ]
    N --> O
    O --> P[Batch SEN531JQ creates per-run work members WRKDBT SGPOST1 WORKFILE and opens query file WRKDB1]
    P --> Q[CALL SEN532 to derive previous and lower report months]
    Q --> R[CALL SEN531 to scan WRKDBT and write per-course CSV rows to WORKFILE]
    R --> S[DEV567 DEV584 DEV568 build CSV and message stream files]
    S --> T{Any records produced}
    T -- no --> X[CPF2817 detected, skip email, go to cleanup]
    T -- yes --> U[MENU55 option 200 and 214 give email targets]
    U --> V[SMLFTPC1 FTPs CSV attachment to configured email]
    V --> X
    X --> Y[DLTOVR all, ZAPMBR WRKDBT and SGPOST1, job ends]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Email address (every return) | User must have an email address in the employee master (SGM670) | "You do not have email address in employee master." -- no field highlight; selection can never be accepted |
| V-002 | SCRN1 | Report Month (accept) | Must not be blank (zero) | "Report month must not be blank !" -- month highlighted |
| V-003 | SCRN1 | Report Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-004 | SCRN1 | Report Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-005 | SCRN1 | Report Month | Must be at most one month after the system month | "Report month must be <= system month + 1 Month." -- month highlighted |
| V-006 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-007 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-008 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-009 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-010 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 (see BR-011 source note) | "Invalid Run at Time entered." -- time highlighted |
| V-011 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid. A user without an
email address (V-001) is stuck in the loop and can only cancel.

---

## 7. Data Entities

### User Preference

**Purpose:** One record per IBM i user profile, holding user settings including a school user
number. Chained read-only by SEN530 at startup using the logged-on user profile; the
retrieved user number is not used further in the staged source of this module. Physical
file: MENUPRF (definition not staged -- field layout inferred from the chain usage only).

| Business Field Name | Description | Rule |
|---|---|---|
| School User Number | Numeric user number (5 digits) read from the user preference record | Retrieved at startup; no further use visible in staged source |

### System Control

**Purpose:** Provides the centred system name and the screen footer text shown on SCRN1.
Accessed as a single control record, opened, chained, and closed at startup. Physical file:
MENUCTL (BIBASSRC/CTLSRC).

| Business Field Name | Description |
|---|---|
| System Name Centred | Displayed at the top of SCRN1 |
| Screen Title Footer | Displayed at the bottom of SCRN1 |

### Course Master

**Purpose:** The course master table used to resolve a course number to its short name and
description for the CSV. Chained read-only by SEN531 on the course number. Physical file:
SGMCCT ("Course Master File"; UNIQUE key SGCNUM 6,0).

| Business Field Name | Description |
|---|---|
| Course Number | Numeric course code (6 digits) used as the chain key |
| Course Short Name | 8-char course name shown in the CSV "Course" column |
| Course Description | 40-char course description shown in the CSV "Description" column |

### Enrolment Count Work File (WRKDBT)

**Purpose:** A shared work file (record format RWRKDBT, "School Debtor Trx File") used here
as a per-run scratch file holding one record per course with the enrolment movement/measure
fields. SEN531 reads it record by record to build the CSV. A per-run member is created and
overridden by SEN531JQ. Field business meanings in THIS module differ from the "debtor trx"
interpretation of the same physical fields (see BR-018 column mapping). Definition is staged
in `_SUBPROGRAMS\WRKDBT.pf`; who populates the per-run member is Unable to determine from
source code (presumed SEN532, not staged).

| Business Field (this module) | Physical Field | Description |
|---|---|---|
| Course Base Number | WCLNUM | Shown in the CSV "Base#" column |
| Course Number | WSNUMB | Chain key to the course master |
| Budget No. Of Students | WITAMT | Budget headcount for the course |
| Last Mth No. Of Student | WITGST | Last month's active student count |
| New Enrolment | WAINVA | New enrolments (total intake) |
| Withdrawl | W00AMT | Withdrawals |
| Graduation/Completion | W31AMT | Graduations/completions |
| Transfer In | W61AMT | Transfers in |
| Transfer Out | W91AMT | Transfers out |
| Conversion In | W121MT | Conversions in |
| Conversion Out | W151MT | Conversions out |
| Last Yr Rpt YM Students | W181MT | Same-month-last-year active count |

### Enrolment Output File (WORKFILE)

**Purpose:** The per-run output work file (512-byte fixed records) that SEN531 writes the
CSV rows to. A per-run member is created and overridden by SEN531JQ, then copied to a stream
file for e-mail. Definition not staged as a separate member in this folder; the output
layout is defined by the O-spec of SEN531.

| Business Field Name | Description |
|---|---|
| CSV Row | 512-byte fixed record: quoted, comma-separated columns per BR-015/BR-019 |

### Message Output File (SGPOST1)

**Purpose:** A per-run work file holding the e-mail message body. A per-run member is created
and overridden by SEN531JQ and copied to a stream file as the e-mail message. Who populates
it is Unable to determine from source code (not written by SEN531; presumably SEN532 or an
unstaged helper).

| Business Field Name | Description |
|---|---|
| Message Body | Text copied to the e-mail message stream file (CRLF delimited) |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SEN530 | Selection screen (called by SEN530CL) | Available (staged in this module folder) |
| SEN531JQ | Background download job (submitted by SEN530CL) | Available (staged in this module folder) |
| SEN531 | Per-course CSV writer (called by SEN531JQ) | Available (staged in this module folder) |
| SEN532 | Derive previous/lower report months (called by SEN531JQ) | Not found |
| DEV567 | Build/prepare CSV (called by SEN531JQ) | Not found |
| DEV584 | Retrieve e-mail/message text (called by SEN531JQ) | Not found |
| DEV568 | Build document/stream-file names (called by SEN531JQ, x2) | Not found |
| SMLFTPC1 | FTP CSV attachment to e-mail destination (called by SEN531JQ) | Not found |
| MBRGET | Get next available work-file member name (called by SEN531JQ) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add per-run member to work file (called by SEN531JQ, x3) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Remove per-run work member (called by SEN531JQ, x2; x1 commented out) | Available (staged in _SUBPROGRAMS) |
| MENU16 | Menu option value lookup (job queue name, option 8228) | Available (CTLSRC) |
| MENU55 | Menu option value lookup (e-mail targets, options 200/214) | Available (staged in _SUBPROGRAMS) |
| MSGJOBQ | Job queue completion notification | Available (CTLSRC) |
| SGM670 | Email address check (ACTIVE gate in this module) | Available (staged in _SUBPROGRAMS) |
| DATE10 | Retrieve current date with century | Available (staged in _SUBPROGRAMS) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT505 | Build 8-digit date from day-month-year + century | Available (staged in _SUBPROGRAMS) |
| IDATE | Date validity utility (run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion (SYS->YMD) | Available (staged in _SUBPROGRAMS) |
| DATGET | Retrieve system date (6-digit) | Available (staged in _SUBPROGRAMS) |
| DAT508 | Retrieve system date with century (screen date) | Available (staged in _SUBPROGRAMS) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SEN530FM | SCSRC | Workstation (display) | SCRN1 selection screen |
| MENUCTL | CTLSRC | Read (chain) | Screen header; opened, chained, closed at startup (SEN530 and SEN531) |
| MENUPRF | CTLSRC | Read (chain) | Chained on logged-on user profile; result not used further in staged source |
| SGMCCT | SCSRC (staged in _SUBPROGRAMS) | Read (chain) | Course master lookup (SEN531); key SGCNUM |
| WRKDBT | SCSRC (work file) | Read (sequential), per-run member | Per-course enrolment counts; per-run member created/overridden by SEN531JQ |
| WRKDB1 | query file (OPNQRYF) | Opened, not used by staged programs | Keyed on WSTELH + WCLNUM; see BR-023 |
| WORKFILE | SCSRC (work file) | Output, per-run member | CSV output written by SEN531; per-run member created/overridden by SEN531JQ |
| SGPOST1 | not staged | Read (CPYTOIMPF), per-run member | E-mail message body; per-run member created/overridden by SEN531JQ; populator not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in staged source -- SEN530CL contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority |
| Access level | No access level check exists in this module |
| Email gate | ACTIVE in this module -- SGM670 is called at startup and its result blocks acceptance of the screen until the user has an email address (BR-006) |
| Record locking | No locking of business records in the interactive part; the background job opens WRKDBT with SHARE(*YES) on a per-run member |
| File overrides | SEN531JQ creates per-run members and overrides WRKDBT/SGPOST1/WORKFILE and opens the WRKDB1 query file; clears all overrides (DLTOVR FILE(*ALL)) at the end |

---

## 10. Error Messages

All error messages are stored in a compile-time ERR array in SEN530 (8 elements, 60 characters
each, starting at element 1).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Report month must not be blank !" | Report Month is zero when the screen is returned | Report Month |
| ERR,2 | "Report month must be in YYYYMM format." | Report Month does not form a valid month | Report Month |
| ERR,3 | "Report month must be <= system month + 1 Month." | Report Month greater than system month + 1 | Report Month |
| ERR,4 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds checks, or already past when date is today | Run at Time |
| ERR,8 | "You do not have email address in employee master." | User has no email address in the employee master (ACTIVE gate, shown on every return) | (none) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No program-level authentication | The module relies on the calling menu and IBM i object authority for access. Any profile that can reach the menu and run SEN530CL can open the screen (the email gate then applies). | BR-001 |
| Email gate blocks users hard | Users without an email address in the employee master cannot use the module at all -- there is no workaround path in the source. If the employee master email data is incomplete, users are locked out with no self-service fix. | BR-006 |
| Month derivation unstaged | SEN532 (which derives the previous/lower report months shown on the CSV) is not staged; the exact month relationship on the output is Unable to determine from source code. | BR-014 |
| WRKDBT/SGPOST1 populators unstaged | Who fills the per-run WRKDBT and SGPOST1 members is not in the staged source (presumed SEN532 or an unstaged helper); the source data for the CSV cannot be confirmed. | BR-013, BR-015 |
| CSV/Email helpers unstaged | DEV567, DEV584, DEV568, and SMLFTPC1 are not staged; the exact CSV assembly, e-mail formatting, and FTP delivery mechanics are Unable to determine from source code. | BR-017 |
| WORKFILE members not cleaned up | The WORKFILE per-run member removal is commented out (301224 "Temporary stop"), so WORKFILE members accumulate -- a storage-leak risk until the stop is reversed. | BR-013 |
| E-mail targets resolved at runtime | The e-mail/attachment targets come from menu options 200/214 (MENU55). A misconfiguration points the e-mail at the wrong destination; target semantics are Unable to determine from source code. | BR-017 |
| Unused query file | SEN531JQ opens the WRKDB1 query file (keyed on Home Tel + Class Number) but the staged writer never uses it -- dead work each run, and a hint of a design that changed. | BR-023 |
| Time validation anomaly | As written, the minutes/seconds checks would reject most valid run-at times (see BR-011 source note). If the literal source is what runs, scheduling is severely restricted. | BR-011 |
| No user confirmation of the job | Accepting the selection immediately submits a background job that will e-mail a CSV. There is no second confirmation step. | BR-012 |
| Legacy screen TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- a stale description carried over from the original screen template. | -- |

---

## 12. Considerations for Modernisation

1. **Resolve the time-validation anomaly (BR-011).** Verify the intended behaviour of the
   minutes/seconds checks; if the original JDA check is meant, restore the remainder
   operations or replace the whole scheme with native time handling.

2. **Add a program-level authorization check.** The module currently trusts the menu and
   object authority for access (the email gate is a capability check, not an authorization
   check). A modern implementation should apply an explicit role or permission check before
   showing the selection screen.

3. **Soften or document the email gate.** Users without an email address are hard-locked-out
   with no workaround. A modern design should either let the user supply an address or
   provide a clear self-service path.

4. **Stage or document the unstaged helpers.** SEN532 (month derivation), DEV567/DEV584/
   DEV568 (CSV/message assembly), and SMLFTPC1 (e-mail/FTP) define the actual output and
   delivery. Any migration needs their full specification; today that is "Unable to
   determine from source code" from this module's staged sources.

5. **Re-enable or remove the WORKFILE member cleanup.** The 301224 temporary stop leaves
   WORKFILE members accumulating; a modern design should clean up all per-run members
   deterministically (or use a single job-local scratch area).

6. **Remove the unused query file (BR-023).** OPNQRYF creates a temporary file every run
   that no staged program uses; either wire it into the writer or delete it.

7. **Make the e-mail target explicit and validated.** Resolving recipients from menu option
   values (200/214) is invisible to users. A modern design should surface and validate the
   target in application configuration.

8. **Add a submission confirmation.** Accepting immediately queues a job that e-mails a
   file; a confirmation summary (month, scheduled start) would reduce unintended runs.

9. **Replace shared date utilities with built-ins.** The module depends on many shared date
   utilities (DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE, SGM525, DATE10). Modern
   RPG IV handles this with the DATE/TS data types and built-in functions.

10. **Fix the stale SCRN1 TEXT** ("Event performance reporting selection screen") for
    professional presentation.

---

*End of SEN530 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SEN530_Enrolment_Budget_Download_By_Crse\SEN530FM.DSPF*
*Business rules traced to local source: SEN530.RPG, SEN530CL.CLP, SEN530FM.DSPF, SEN531.RPG, SEN531JQ.CLP*
*Document standard: Business View v2 | December 2026*
