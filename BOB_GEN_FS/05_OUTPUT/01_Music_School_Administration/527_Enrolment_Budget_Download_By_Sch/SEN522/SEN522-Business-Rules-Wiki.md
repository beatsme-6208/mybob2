# Enrolment/Budget Download By Sch
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Enrolment/Budget
Download By Sch module (SEN522) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (selection screen -- report month, optional run-at date/time;
no option checkboxes) -- confirmed from local read of SEN522FM.

**Module shape:** Unlike the Enrolment Data Extract & Download module (SEN506), this module has
NO option checkboxes. A single background job (SEN523JQ) always produces the full by-school
enrolment/budget extract for the chosen report month, writes a CSV, and e-mails it.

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

The Enrolment/Budget Download By Sch module lets an authorised user prepare one background job
that computes per-school enrolment counts for a chosen report month, assembles a CSV file, and
e-mails the CSV to a configured recipient. The interactive part only collects and validates the
report month and an optional run-at date/time; there are no per-extract options. The actual
computation, CSV assembly, and e-mail delivery run in a single background job (SEN523JQ).

| Property | Value |
|---|---|
| Module Name | Enrolment/Budget Download By Sch |
| S No | S527 |
| Primary Program | SEN522 |
| Controller | SEN522CL |
| Batch Job Program | SEN523JQ (companion, staged) |
| Extract/Writer Program | SEN523 (companion, staged) |
| Screen File | SEN522FM |
| DDS Record Formats | SCRN1 (selection screen) |
| Month-Derivation Program | SEN524 (not staged) |
| CSV/Email Helpers | DEV567, DEV584, DEV568, SMLFTPC1 (not staged) |
| Business Area | Music School Administration |

The per-school CSV produced has the following columns (from the O-spec header in SEN523):
School Name, School, Last Mth No. Of Student, New Enrolment, Withdrawl, Graduation/Completion,
Transfer In, Transfer Out, Conversion In, Conversion Out, Number Of Students, %, Last Yr Rpt YM
Students, %, Budget No. Of Students, %.

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Enrolment/Budget
Download By Sch"). The exact menu option number was not confirmed from source code.

The staged entry point (SEN522CL) contains NO call to SGM580 or GETUSR. Access is therefore
enforced by the calling menu and by IBM i object authority, not by a program-level school user
check. No user-level gate exists inside SEN522 itself.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Enrolment/Budget Download By Sch option |
| 4 | The selection screen (SCRN1) opens directly -- no authentication screen or message |
| 5 | Enter the Report Month (YYYYMM) and optionally a run-at date/time, press Cmd07 |
| 6 | The background job SEN523JQ is submitted and a job queue notification is sent |

---

## 3. User Stories

### US-001: Open the Module from the Menu

**As a** school administration user,
**I want to** open the Enrolment/Budget Download By Sch module directly from the menu,
**so that** I can prepare an enrolment/budget download without extra sign-in steps.

**Business Rules Covered:** BR-001

---

### US-002: Choose the Report Month

**As a** school administration user,
**I want to** specify which month's enrolment/budget data to download, with the system
checking the month is real, in range, and not in the future,
**so that** I never request an impossible or empty download period.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005

---

### US-003: Schedule the Run for Later

**As a** school administration user,
**I want to** optionally give a run-at date and time, with the system checking the date and
time are valid and not in the past,
**so that** I can prepare the download in advance and have it run automatically later.

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-010

---

### US-004: Have the CSV E-Mailed to Me

**As a** school administration user,
**I want to** have the per-school enrolment/budget CSV assembled and e-mailed to a configured
recipient once the job finishes,
**so that** I receive the data without manual file handling.

**Business Rules Covered:** BR-011, BR-012, BR-013, BR-014

---

### US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background download job completes,
**so that** I know the download has finished.

**Business Rules Covered:** BR-015

See the User Stories document (`SEN522-User-Stories.md`) for full acceptance criteria.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication in the Staged Entry Point

**Rule:** The staged controller (SEN522CL) and main program (SEN522) contain no SGM580 school
user authentication call and no GETUSR group check. Access control is enforced by the calling
menu and by IBM i object authority.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SEN522CL can use
  the module.
- There is no minimum access level check and no school user registration requirement inside
  this module.

**Source:** SEN522CL (no SGM580/GETUSR call anywhere in the 60 lines); SEN522 (no auth calls in
F-spec or C-spec).

---

### BR-002: Report Month Is Mandatory

**Rule:** The Report Month (year-month) field must not be zero (blank) when the user tries to
accept the selection.

**Business Impact:**
- Fail: "Report month must not be blank !" is shown and the month field is highlighted.

**Source:** SEN522 lines 70-74 (WREPYM IFEQ *ZERO -> ERR,1, indicator 23, GOTO START).

---

### BR-003: Report Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is highlighted.

**Source:** SEN522 lines 75-97 (WREPYM -> XYYMM YMD, DAT507 YMD->DMY, SGM525 validity check ->
ERR,2, indicator 23).

---

### BR-004: Report Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year range
validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim and the month
  field is highlighted.

**Source:** SEN522 lines 99-107 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 23, GOTO
START; ERROR text comes back from DAT506).

---

### BR-005: Report Month Must Be At Most One Month After the System Month (DEFECTIVE IN CURRENT SOURCE)

**Rule (as intended):** The report month must be less than or equal to the system month plus
one month. This was introduced by modification 27062, which changed the earlier "less than or
equal to system month" test to a "less than or equal to system month + 1" test.

**Rule (as staged -- DEFECT):** In the staged source, the variable holding "system month + 1"
(WNXTYM) is initialised to zero and the code that would set it to the actual next-month value is
commented out. The live test is `WREPYM IFGT WNXTYM`. Because WNXTYM is always zero, ANY
non-zero report month is greater than zero and therefore FAILS this test. As staged, the module
rejects every valid month with the message "Report month must be <= system month + 1 Month."

**Business Impact:**
- In the current staged source, no report month can be accepted: the month range check fails for
  every non-zero value, so the screen loops back with ERR,3 and the background job is never
  submitted. This is a functional defect that fully blocks the module.
- If the intended behaviour ("system month + 1") is restored, the report month could be the
  current month or the next month, but no earlier-than check is present (the month may be any
  past month within the DAT506 year range).

**Source:** SEN522 line 271 (Z-ADD0 WNXTYM -- active, sets WNXTYM to 0); SEN522 lines 272-277
(WSYSYM ADD 1 WNXTYM and month-rollover logic -- ALL commented out with column-7 `|`); SEN522
line 110 (live test WREPYM IFGT WNXTYM -> ERR,3). ERR,3 defined at line 286.

---

### BR-006: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (time given, date blank): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (date given, time zero): "Invalid Run at Date entered."
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SEN522 lines 119-132 (WWRUND=0 AND WRUNTM=0 -> SKIP; WWRUND=0 with time -> ERR,4
path) and lines 188-192 (WRUNTM=0 -> ERR,6).

---

### BR-007: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The system
builds the 8-digit date from the entered day-month-year and century, then checks it with the
shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SEN522 lines 134-148 (DAT505 builds WRUNDT, IDATE validates -> ERR,4, indicator 31).

---

### BR-008: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is highlighted.

**Source:** SEN522 lines 152-160 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into ERROR,
indicator 31).

---

### BR-009: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is highlighted.

**Source:** SEN522 lines 162-184 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE ->
ERR,5, indicator 31).

---

### BR-010: Run-at Time Must Be a Valid, Not-Yet-Passed Time

**Rule:** The run-at time must be a whole value between 000001 and 235959 (hours, minutes,
seconds each valid). If the run-at date is today, the run-at time must also be later than the
current system time.

**Business Impact:**
- Fail (zero time with a date given): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (out of range, or minutes or seconds above 59, or same-day time already past):
  "Invalid Run at Time entered."

**Source:** SEN522 lines 188-223 (WRUNTM range 0-235959; XMINUT and XSECND each <= 59;
same-day check WRUNTM ANDLT QTIME -> ERR,6/ERR,7, indicator 32).

---

### BR-011: A Single Background Job Produces the Whole Extract

**Rule:** The controller submits exactly one background job (SEN523JQ) for a given request.
Unlike SEN506 there are no option flags: the job always performs the full by-school
enrolment/budget extract for the report month and then assembles and e-mails the CSV.

**Business Impact:**
- The user sees a single job name (SEN523JQ) in the job queue, and the output is always the
  complete by-school report for the month.

**Source:** SEN522CL lines 43-58 (SBMJOB CALL PGM(SEN523JQ) PARM(&REPYMC)); SEN523JQ line 10
(single report-month parameter, no option parameters).

---

### BR-012: Per-Run Work Members Are Created and Overridden, Then Cleaned Up

**Rule:** At the start of the job, a unique member name is obtained (MBRGET) and per-run
members are added and file-overridden for three work files: WRKDBT (shared access), SGPOST1,
and WORKFILE. At the end, all file overrides are removed (DLTOVR FILE(*ALL)) and the WRKDBT and
SGPOST1 members are removed (ZAPMBR). The WORKFILE member removal is currently commented out
(modification 301224 "Temporary stop remove work file WORKFILE").

**Business Impact:**
- Each run uses isolated work-file members so concurrent jobs do not overwrite each other.
- Because the WORKFILE member removal is disabled, WORKFILE members accumulate over time until
  the temporary stop is reversed -- a storage-leak risk.

**Source:** SEN523JQ lines 44-50 (MBRGET, ADDMBR + OVRDBF for WRKDBT/SGPOST1/WORKFILE); lines
118-121 (DLTOVR FILE(*ALL); ZAPMBR SGPOST1; ZAPMBR WORKFILE commented out; ZAPMBR WRKDBT).

---

### BR-013: Derived Months Are Computed by an Unstaged Program

**Rule:** Before the extract runs, the job calls SEN524 passing the report month, which returns
two derived month values (a previous month and a lower/report month). The derived lower/report
month is the month shown in the CSV title and header. SEN524 is not staged, so the exact
derivation of these two values is Unable to determine from source code.

**Business Impact:**
- The month label on the CSV ("YMS Enrolment Count For The Month <YM>") reflects a derived
  month, not necessarily the month the user entered. The precise relationship is Unable to
  determine from source code.

**Source:** SEN523JQ line 54 (CALL SEN524 PARM(&RPYM &PRVYM &LRPYM)); SEN523 lines 52-55 (ZRPYM
= WLRPYM; WTITLE = MSG,1 + ZRPYM). SEN524 not staged.

---

### BR-014: Schools With No Movement Are Skipped; A Total Row Is Written Only If Data Exists

**Rule:** The writer (SEN523) scans the per-run WRKDBT work file record by record. A record is
written as a school row only if at least one of its ten movement/measure fields is non-zero;
records where all ten are zero are skipped. The title row and column-header row are written once
before the first qualifying school row. A total row is written only if at least one school row
was written.

**Business Impact:**
- Schools with no enrolment movement for the period do not appear in the CSV.
- If no school qualifies, the CSV contains no rows and no total row (see BR-015 for the no-data
  e-mail guard).

**Source:** SEN523 lines 96-182 (SETLL/READ WRKDBT loop; IF any of WITAMT/WITGST/W181MT/WAINVA/
W00AMT/W31AMT/W61AMT/W91AMT/W121MT/W151MT not 0 -> write row); lines 111-116 (first-time writes
ADDRC0 title + ADDRC2 header); lines 185-208 (IF *IN10 -> EXCPT ADDTOT).

---

### BR-015: No E-Mail Is Sent When There Is No Data

**Rule:** After the CSV and message stream files are copied, the job checks for the message ID
CPF2817 ("No records in file"). If it occurs, the job jumps to its end and skips the e-mail
delivery entirely, proceeding straight to cleanup.

**Business Impact:**
- When the extract produces no records, no e-mail is sent; the run simply ends after cleanup.

**Source:** SEN523JQ line 89 (MONMSG MSGID(CPF2817) EXEC(GOTO CMDLBL(END))).

---

### BR-016: The E-Mailed CSV Is Sent via FTP to a Configured Recipient

**Rule:** The job copies the per-run WORKFILE member to a stream file as a PC-ASCII, LF-delimited
fixed-length CSV, and copies the SGPOST1 member to a stream file as a CRLF message file. It then
looks up two target values from the menu system (option 200 for the message target, option 214
for the attachment target) via MENU55, and calls SMLFTPC1 to FTP the CSV attachment to the
configured e-mail destination. The menu comment says "option# 200 & 201" but the code reads 0200
and 0214.

**Business Impact:**
- The e-mail recipient/targets are menu configuration values, not source constants.
- SMLFTPC1, MENU55 targets' meaning, and the exact e-mail mechanics are Unable to determine from
  source code (SMLFTPC1 and the target semantics are not staged).

**Source:** SEN523JQ lines 85-116 (CPYTOIMPF WORKFILE -> CSV stream file; MENU55 0200 -> &MSGTAR;
MENU55 0214 -> &ATTTAR; CALL SMLFTPC1 PARM(&MSGFIL &MSGTAR &ATTTYP &ATTFIL &ATTTAR)).

---

### BR-017: Per-School Counts and Percentages Are Computed With Divide-by-Zero Guards

**Rule:** For each school, the current "Number Of Students" is computed as: last month's count
+ new enrolment - withdrawal - graduation/completion + transfer in - transfer out + conversion
in - conversion out. Three percentages are then computed against last month, last year (same
report month), and budget. Each percentage is computed only when its denominator is non-zero
(modification 260424 "Chk amt b4 Div"); if the denominator is zero, the percentage stays zero.

**Business Impact:**
- A school with a zero last-month count, zero last-year count, or zero budget shows 0 in the
  corresponding percentage column rather than an error or a spurious figure.

**Source:** SEN523 lines 138-145 (ZRPACT = ZLACT + ZNWRJ - ZTRM - ZGDCM + ZTFRI - ZTFRO + ZCOVI
- ZCOVO); lines 150-165 (IFNE 0 guards for ZRPPCT/ZLYPCT/ZBGPCT, stamp 26044); total-row guards
lines 188-205 (IFGT 0).

---

### BR-018: The School Name Is Resolved From the Store Table

**Rule:** For each qualifying WRKDBT record, the school/store number (WTRNUM) is chained to the
TBLSTR store table; if a matching store record exists, its store name is placed in the CSV
"School Name" column. If no match exists, the school name column is left blank.

**Business Impact:**
- The human-readable school name in the CSV depends on the store master. A school number not
  present in the store table produces a blank name (the numeric school code is still shown).

**Source:** SEN523 lines 119-121 (MOVEL *BLANK ZTRNAM; CHAIN TBLSTR 91; N91: MOVEL STRNAM
ZTRNAM); O-spec ADDRC3 (ZTRNAM at col 31).

---

### BR-019: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SEN523JQ" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the download job completes.

**Source:** SEN522CL line 49 and line 57 (CALL MSGJOBQ 'SEN523JQ ').

---

### BR-020: The Job Queue Name Comes from the Menu System

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime from
the menu system using option value 8228 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. If the menu
  option value 8228 is missing or empty, the job queue resolution behaviour depends on MENU16 --
  Unable to determine from source code.

**Source:** SEN522CL lines 36-40 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-021: Scheduled vs Immediate Submission

**Rule:** If a run-at date was entered, the job is submitted scheduled at that date and time
(SCDDATE/SCDTIME converted to character form). If no run-at date was entered, the controller
branches to an immediate submission with no schedule.

**Business Impact:**
- Scheduled runs do not start until the given date and time; the user can log off immediately
  after accepting.

**Source:** SEN522CL lines 43-48 (IF &XRUNDT *EQ 0 -> GOTO SCREEN1; else SBMJOB with
SCDDATE/SCDTIME) and lines 53-56 (SCREEN1: SBMJOB without schedule).

---

### BR-022: The Email Address Gate Is Present but Disabled in Current Source

**Rule:** A modification (stamp 03124) added a check that the user has an email address in the
employee master before allowing a download; the call to the email check program (SGM670) and the
associated error handling are now commented out, leaving an empty test. The error message "You do
not have email address in employee master." (ERR,8) is defined but can no longer be displayed.

**Business Impact:**
- In the current source, users without an email address in the employee master CAN submit the
  download. If the business still expects this gate, it is not enforced by this module.

**Source:** SEN522 lines 44-50 and 64-67 (SGM670 call and ERR,8 handling commented out with
column-7 `|`); ERR,8 defined at line 291.

---

## 5. Process Flow

1. The user selects Enrolment/Budget Download By Sch from the menu. SEN522CL calls SEN522 with
   the parameters pre-initialised (month zero, no run-at date).
2. SEN522 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but not used further in the staged source), and initialises the screen title
   "School Enrolment/Budget Download By Sch", the system date, and the system year-month.
3. SCRN1 is displayed. The user enters the Report Month (YYYYMM) and optionally a Run at Date
   (DD/MM/YYYY) and Run at Time (HH:MM:SS).
4. On each screen return the system validates (in order): month not blank; month is a valid
   year-month; month within allowed year range; month at most one month after the system month
   (currently fails for all months -- see BR-005); run-at date/time pairing; run-at date valid
   and in year range; run-at date not before today; run-at time valid and not already past when
   today.
   - Any failure: the relevant error message is shown and the offending field highlighted; the
     screen is redisplayed.
5. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'KA'); SEN522CL ends without
   submitting anything.
6. **Cmd07 (Accept Selections), all validations passed:** SEN522 returns CANCOD = 'OK'.
7. SEN522CL looks up the target job queue name from menu option value 8228 (MENU16), converts
   the numeric month to character form, and submits ONE background job (SEN523JQ), scheduled or
   immediately.
8. SEN522CL sends the job queue notification (MSGJOBQ, identifier "SEN523JQ") and ends.
9. The background job SEN523JQ creates per-run work members, calls SEN524 (derive months),
   calls SEN523 (write per-school CSV rows to WORKFILE), assembles the CSV and message stream
   files, and -- if data exists -- e-mails the CSV via SMLFTPC1. It then removes the file
   overrides and the WRKDBT/SGPOST1 work members.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Enrolment Budget Download By Sch from menu] --> B[SEN522CL calls SEN522 selection screen SCRN1]
    B --> C[Enter Report Month, optional Run at Date and Time]
    C --> D{Cmd01 Return pressed}
    D -- yes --> E[CANCOD = KA, controller ends, no job submitted]
    D -- no --> F{Month valid: not blank, valid YYYYMM, in year range}
    F -- no --> C
    F -- yes --> G{Month <= system month + 1}
    G -- no --> C
    G -- yes --> H{Run at Date and Time valid when provided}
    H -- no --> C
    H -- yes --> I{Cmd07 Accept pressed}
    I -- no --> C
    I -- yes --> J[SEN522CL looks up job queue name from menu option 8228 via MENU16]
    J --> K{Run at Date provided}
    K -- yes --> L[SBMJOB SEN523JQ scheduled at entered date and time]
    K -- no --> M[SBMJOB SEN523JQ runs immediately on job queue]
    L --> N[MSGJOBQ notification SEN523JQ]
    M --> N
    N --> O[Batch SEN523JQ creates per-run work members WRKDBT SGPOST1 WORKFILE]
    O --> P[CALL SEN524 to derive previous and lower report months]
    P --> Q[CALL SEN523 to scan WRKDBT and write per-school CSV rows to WORKFILE]
    Q --> R[DEV567 DEV584 DEV568 build CSV and message stream files]
    R --> S{Any records produced}
    S -- no --> X[CPF2817 detected, skip email, go to cleanup]
    S -- yes --> T[MENU55 option 200 and 214 give email targets]
    T --> U[SMLFTPC1 FTPs CSV attachment to configured email]
    U --> X
    X --> Y[DLTOVR all, ZAPMBR WRKDBT and SGPOST1, job ends]
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Report Month (accept) | Must not be blank (zero) | "Report month must not be blank !" -- month highlighted |
| V-002 | SCRN1 | Report Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-003 | SCRN1 | Report Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-004 | SCRN1 | Report Month | Must be at most one month after the system month (DEFECTIVE: fails for all non-zero months) | "Report month must be <= system month + 1 Month." -- month highlighted |
| V-005 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-006 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-007 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-008 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-009 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 | "Invalid Run at Time entered." -- time highlighted |
| V-010 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until the
user either cancels (Cmd01) or presses Cmd07 with everything valid. Note V-004 currently fails
for every non-zero month (see BR-005), so the screen cannot be accepted as staged.

---

## 7. Data Entities

### User Preference

**Purpose:** One record per IBM i user profile, holding user settings including a school user
number. Chained read-only by SEN522 at startup using the logged-on user profile; the retrieved
user number is not used further in the staged source of this module. Physical file: MENUPRF
(definition not staged -- field layout inferred from the chain usage only).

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

### School (Store) Master

**Purpose:** The store/school master used to resolve a school number to its human-readable name
for the CSV. Chained read-only by SEN523 on the school number. Physical file: TBLSTR
(BIBASSRC/MMSRC, "MMS Store Table"; key STRNUM 3S).

| Business Field Name | Description |
|---|---|
| Store/School Number | Numeric school code (3 digits) used as the chain key |
| Store/School Name | Text school name (30 chars) shown in the CSV "School Name" column |

### Enrolment Count Work File (WRKDBT)

**Purpose:** A shared work file (record format RWRKDBT, "School Debtor Trx File") used here as a
per-run scratch file holding one record per school with the enrolment movement/measure fields.
SEN523 reads it record by record to build the CSV. A per-run member is created and overridden by
SEN523JQ. Field business meanings in THIS module differ from the "debtor trx" interpretation of
the same physical fields (see BR-017 column mapping). Definition is staged in
`_SUBPROGRAMS\WRKDBT.pf`; who populates the per-run member is Unable to determine from source
code (presumed SEN524, not staged).

| Business Field (this module) | Physical Field | Description |
|---|---|---|
| School Number | WTRNUM | Chain key to the store master |
| Budget No. Of Students | WITAMT | Budget headcount for the school |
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

**Purpose:** The per-run output work file (512-byte fixed records) that SEN523 writes the CSV
rows to. A per-run member is created and overridden by SEN523JQ, then copied to a stream file
for e-mail. Definition not staged as a separate member in this folder; the output layout is
defined by the O-spec of SEN523.

| Business Field Name | Description |
|---|---|
| CSV Row | 512-byte fixed record: quoted, comma-separated columns per BR-014/BR-017 |

### Message Output File (SGPOST1)

**Purpose:** A per-run work file holding the e-mail message body. A per-run member is created
and overridden by SEN523JQ and copied to a stream file as the e-mail message. Who populates it
is Unable to determine from source code (not written by SEN523; presumably SEN524 or an
unstaged helper).

| Business Field Name | Description |
|---|---|
| Message Body | Text copied to the e-mail message stream file (CRLF delimited) |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SEN522 | Selection screen (called by SEN522CL) | Available (staged in this module folder) |
| SEN523JQ | Background download job (submitted by SEN522CL) | Available (staged in this module folder) |
| SEN523 | Per-school CSV writer (called by SEN523JQ) | Available (staged in this module folder) |
| SEN524 | Derive previous/lower report months (called by SEN523JQ) | Not found |
| DEV567 | Build/prepare CSV (called by SEN523JQ) | Not found |
| DEV584 | Retrieve e-mail/message text (called by SEN523JQ) | Not found |
| DEV568 | Build document/stream-file names (called by SEN523JQ, x2) | Not found |
| SMLFTPC1 | FTP CSV attachment to e-mail destination (called by SEN523JQ) | Not found |
| MBRGET | Get next available work-file member name (called by SEN523JQ) | Available (staged in _SUBPROGRAMS) |
| ADDMBR | Add per-run member to work file (called by SEN523JQ, x3) | Available (staged in _SUBPROGRAMS) |
| ZAPMBR | Remove per-run work member (called by SEN523JQ, x2; x1 commented out) | Available (staged in _SUBPROGRAMS) |
| MENU16 | Menu option value lookup (job queue name, option 8228) | Available (CTLSRC) |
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
| DAT508 | Retrieve system date with century (screen date) | Available (staged in _SUBPROGRAMS) |
| SGM670 | Email address check -- call commented out in current source | Available (staged in _SUBPROGRAMS) -- not called (call disabled) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SEN522FM | SCSRC | Workstation (display) | SCRN1 selection screen |
| MENUCTL | CTLSRC | Read (chain) | Screen header; opened, chained, closed at startup (SEN522 and SEN523) |
| MENUPRF | CTLSRC | Read (chain) | Chained on logged-on user profile; result not used further in staged source |
| TBLSTR | MMSRC | Read (chain) | Store/school name lookup (SEN523); key STRNUM |
| WRKDBT | SCSRC (work file) | Read (SETLL/READ), per-run member | Per-school enrolment counts; per-run member created/overridden by SEN523JQ |
| WORKFILE | SCSRC (work file) | Output, per-run member | CSV output written by SEN523; per-run member created/overridden by SEN523JQ |
| SGPOST1 | not staged | Read (CPYTOIMPF), per-run member | E-mail message body; per-run member created/overridden by SEN523JQ; populator not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in staged source -- SEN522CL contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority |
| Access level | No access level check exists in this module |
| Record locking | No locking of business records in the interactive part; the background job opens WRKDBT with SHARE(*YES) on a per-run member |
| File overrides | SEN523JQ creates per-run members and overrides WRKDBT/SGPOST1/WORKFILE; clears all overrides (DLTOVR FILE(*ALL)) at the end |
| Email gate | Present in design (modification 03124) but disabled in current source -- see BR-022 |

---

## 10. Error Messages

All error messages are stored in a compile-time ERR array in SEN522 (8 elements, 60 characters
each, starting at element 1).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Report month must not be blank !" | Report Month is zero when the screen is returned | Report Month |
| ERR,2 | "Report month must be in YYYYMM format." | Report Month does not form a valid month | Report Month |
| ERR,3 | "Report month must be <= system month + 1 Month." | Report Month greater than the (always-zero) WNXTYM -- effectively every non-zero month (DEFECTIVE, see BR-005) | Report Month |
| ERR,4 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds above 59, or already past when date is today | Run at Time |
| ERR,8 | "You do not have email address in employee master." | Defined but UNREACHABLE -- the SGM670 check that would display it is commented out | (none) |

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| **Month range check is defective** | As staged, the "system month + 1" cap variable is always zero, so EVERY non-zero report month is rejected with ERR,3. The module cannot accept any month and never submits the job. This fully blocks the module until the commented-out next-month computation is restored. | BR-005 |
| No program-level authentication | The module relies entirely on the calling menu and IBM i object authority. Any profile that can reach the menu and run SEN522CL can submit download jobs, including scheduled ones. | BR-001 |
| Email gate disabled | A former business rule (users must have an email address to download data) is no longer enforced because the check call was commented out. | BR-022 |
| Month derivation unstaged | SEN524 (which derives the previous/lower report months shown on the CSV) is not staged; the exact month relationship on the output is Unable to determine from source code. | BR-013 |
| WRKDBT/SGPOST1 populators unstaged | Who fills the per-run WRKDBT and SGPOST1 members is not in the staged source (presumed SEN524 or an unstaged helper); the source data for the CSV cannot be confirmed. | BR-012, BR-014 |
| CSV/Email helpers unstaged | DEV567, DEV584, DEV568, and SMLFTPC1 are not staged; the exact CSV assembly, e-mail formatting, and FTP delivery mechanics are Unable to determine from source code. | BR-016 |
| WORKFILE members not cleaned up | The WORKFILE per-run member removal is commented out (301224 "Temporary stop"), so WORKFILE members accumulate -- a storage-leak risk until the stop is reversed. | BR-012 |
| E-mail targets resolved at runtime | The e-mail/attachment targets come from menu options 200/214 (MENU55). A misconfiguration points the e-mail at the wrong destination; target semantics are Unable to determine from source code. | BR-016 |
| No user confirmation of the job | Accepting the selection immediately submits a background job that will e-mail a CSV. There is no second confirmation step. | BR-011 |
| Legacy screen TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- a stale description carried over from the original screen template. | -- |

---

## 12. Considerations for Modernisation

1. **Fix the month range check (BR-005).** Restore the commented-out "system month + 1"
   computation for the cap variable, or replace the whole scheme with a native date comparison.
   As staged the module is unusable, so this is the top-priority defect.

2. **Add a program-level authorization check.** The module currently trusts the menu and object
   authority. A modern implementation should apply an explicit role or permission check before
   showing the selection screen.

3. **Decide the status of the email-address gate.** The disabled SGM670 check (ERR,8) should be
   re-enabled if the business still requires it, or the dead message and empty conditional
   should be removed.

4. **Stage or document the unstaged helpers.** SEN524 (month derivation), DEV567/DEV584/DEV568
   (CSV/message assembly), and SMLFTPC1 (e-mail/FTP) define the actual output and delivery. Any
   migration needs their full specification; today that is "Unable to determine from source
   code" from this module's staged sources.

5. **Re-enable or remove the WORKFILE member cleanup.** The 301224 temporary stop leaves
   WORKFILE members accumulating; a modern design should clean up all per-run members
   deterministically (or use a single job-local scratch area).

6. **Make the e-mail target explicit and validated.** Resolving recipients from menu option
   values (200/214) is invisible to users. A modern design should surface and validate the
   target in application configuration.

7. **Add a submission confirmation.** Accepting immediately queues a job that e-mails a file; a
   confirmation summary (month, scheduled start) would reduce unintended runs.

8. **Replace shared date utilities with built-ins.** The module depends on many shared date
   utilities (DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE, SGM525, DATE10). Modern
   RPG IV handles this with the DATE/TS data types and built-in functions.

9. **Fix the stale SCRN1 TEXT** ("Event performance reporting selection screen") for
   professional presentation.

---

*End of SEN522 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SEN522_Enrolment_Budget_Download_By_Sch\SEN522FM.DSPF*
*Business rules traced to local source: SEN522.RPG, SEN522CL.CLP, SEN522FM.DSPF, SEN523.RPG, SEN523JQ.CLP*
*Document standard: Business View v2 | December 2026*
