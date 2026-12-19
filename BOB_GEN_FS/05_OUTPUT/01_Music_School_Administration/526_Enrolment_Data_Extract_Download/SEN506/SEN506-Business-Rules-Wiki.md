# Enrolment Data Extract & Download
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Enrolment Data
Extract & Download module (SEN506) in plain business language. It is intended for business
stakeholders, system analysts, testers, and anyone planning migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

**DDS screen references:** SCRN1 (selection screen -- extract month, run-at date/time, four
option checkboxes) -- confirmed from local read of SEN506FM.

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

The Enrolment Data Extract & Download module lets an authorised user prepare one background
job that extracts enrolment data from the Music School Administration system for download by
other systems. The user picks a report month (year-month), optionally schedules the run for a
later date and time, and marks which of four extract types to include. The interactive part
only collects and validates the selection; the actual extraction runs in a single background
job that performs all selected extracts in sequence.

| Property | Value |
|---|---|
| Module Name | Enrolment Data Extract & Download |
| S No | S526 |
| Primary Program | SEN506 |
| Controller | SEN506CL |
| Batch Job Program | SEN506JQ (companion, staged) |
| Screen File | SEN506FM |
| DDS Record Formats | SCRN1 (selection screen) |
| Extract Programs | SEN507C1, SEN507C2, SEN507C3, SEN507C4, SST910JQ (not staged) |
| Business Area | Music School Administration |

The four extract options, as labelled on the selection screen:

| Option | Screen Label | Extract Program(s) Called |
|---|---|---|
| Option 1 | Enrolment Data By School, Course, Level | SEN507C1 |
| Option 2 | Enrolment Data By School, Course, Class Type | SEN507C2 |
| Option 3 | Download Dropout Count | SEN507C3 then SEN507C4 |
| Option 4 | Enrolment Data By School, Course, Day (Extract from Student Class) | SST910JQ |

---

## 2. How to Access This Module

This module is accessed from the Music School Administration menu (menu name: "Enrolment
Data Extract & Download"). The exact menu option number was not confirmed from source code.

The staged entry point (SEN506CL) contains NO call to SGM580 or GETUSR. Access is therefore
enforced by the calling menu and by IBM i object authority, not by a program-level school
user check. No user-level gate exists inside SEN506 itself.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Music School Administration menu |
| 3 | Select the Enrolment Data Extract & Download option |
| 4 | The selection screen (SCRN1) opens directly -- no authentication screen or message |
| 5 | Enter the extract month, optionally a run-at date/time, mark at least one option, press Cmd07 |
| 6 | The background job SEN506JQ is submitted and a job queue notification is sent |

---

## 3. User Stories

### US-001: Open the Module from the Menu

**As a** school administration user,
**I want to** open the Enrolment Data Extract & Download module directly from the menu,
**so that** I can prepare a data extract without extra sign-in steps.

**Business Rules Covered:** BR-001

---

### US-002: Choose the Report Month

**As a** school administration user,
**I want to** specify which month's enrolment data to extract, with the system checking the
month is real, in range, and not in the future,
**so that** I never request an impossible or empty extract period.

**Business Rules Covered:** BR-002, BR-003, BR-004, BR-005

---

### US-003: Select Which Extracts to Run

**As a** school administration user,
**I want to** mark any combination of the four extract types (by school/course/level, by
school/course/class type, dropout count, by school/course/day) or cancel the run,
**so that** the background job produces exactly the data I need and nothing else.

**Business Rules Covered:** BR-006, BR-012, BR-016, BR-017

---

### US-004: Schedule the Run for Later

**As a** school administration user,
**I want to** optionally give a run-at date and time, with the system checking the date and
time are valid and not in the past,
**so that** I can prepare the extract in advance and have it run automatically later.

**Business Rules Covered:** BR-007, BR-008, BR-009, BR-010, BR-011, BR-013, BR-014

---

### US-005: Be Notified When the Job Finishes

**As a** school administration user,
**I want to** receive a job queue message when the background extract job completes,
**so that** I know the extract has finished and where to find the output.

**Business Rules Covered:** BR-015

See the User Stories document (`SEN506-User-Stories.md`) for full acceptance criteria.

---

## 4. Business Rules

### BR-001: No Program-Level Authentication in the Staged Entry Point

**Rule:** The staged controller (SEN506CL) and main program (SEN506) contain no SGM580
school user authentication call and no GETUSR group check. Access control is enforced by the
calling menu and by IBM i object authority.

**Business Impact:**
- Any user profile who can reach the menu option and has execute authority on SEN506CL can
  use the module.
- There is no minimum access level check and no school user registration requirement inside
  this module.

**Source:** SEN506CL (no SGM580/GETUSR call anywhere in the 69 lines); SEN506 (no auth
calls in F-spec or C-spec).

---

### BR-002: Extract Month Is Mandatory

**Rule:** The Extract Month (year-month) field must not be zero (blank) when the user tries
to accept the selection.

**Business Impact:**
- Fail: "Report month must not be blank !" is shown and the month field is highlighted. The
  user must enter a month before the selection can be accepted.

**Source:** SEN506 lines 73-77 (WREPYM IFEQ *ZERO -> ERR,1, indicator 23, GOTO START).

---

### BR-003: Extract Month Must Be a Valid Year-Month

**Rule:** The entered month must represent a real calendar month in year-month format. The
system builds a full date (first day of the month) and validates it with the shared date
validity check.

**Business Impact:**
- Fail: "Report month must be in YYYYMM format." is shown and the month field is highlighted.

**Source:** SEN506 lines 78-100 (WREPYM -> XYYMM YMD, DAT507 YMD->DMY, SGM525 validity
check -> ERR,2, indicator 23).

---

### BR-004: Extract Month Must Be Within the Allowed Year Range

**Rule:** The entered month must fall within the year range accepted by the shared year
range validator (DAT506). If it fails, the validator's own error message is displayed.

**Business Impact:**
- Fail: The error message produced by the shared validator is shown verbatim on the screen
  (up to 34 characters) and the month field is highlighted.

**Source:** SEN506 lines 101-110 (CALL DAT506 with ZYYMM; ERRFDT 'Y' -> indicator 23,
GOTO START; ERROR text comes back from DAT506).

---

### BR-005: Extract Month Cannot Be in the Future

**Rule:** The extract month must be less than or equal to the current system year-month.
Extracting data for a future month is refused.

**Business Impact:**
- Fail: "Report month must be <= system month." is shown and the month field is highlighted.

**Source:** SEN506 lines 111-116 (WREPYM IFGT WSYSYM -> ERR,3, indicator 23).

---

### BR-006: At Least One Extract Option Must Be Selected

**Rule:** The user must mark at least one of the four extract options with "X". Accepting
the selection with no options marked is refused.

**Business Impact:**
- Fail: "At least one options must be selected." is shown and all three visible option
  indicator positions are highlighted.

**Source:** SEN506 lines 118-128 (WOPT1..WOPT4 all ANDNE 'X' -> indicators 24/25/26,
ERR,8).

---

### BR-007: Run-at Date and Run-at Time Are Pairs

**Rule:** The Run at Date and Run at Time fields are both optional, but if one is given the
other must be given too. A run-at time with a blank run-at date, or a run-at date with a zero
run-at time, is refused.

**Business Impact:**
- Fail (time given, date blank): "Run at Time can only be 0 if the Run at Date is blank."
- Fail (date given, time zero): "Invalid Run at Date entered." (the zero-time condition is
  part of the date validation path)
- Both fields blank: the job runs immediately (no scheduling).

**Source:** SEN506 lines 130-146 (WWRUND=0 AND WRUNTM=0 -> SKIP; WWRUND=0 with time ->
ERR,4 path) and lines 200-206 (WRUNTM=0 -> ERR,6).

---

### BR-008: Run-at Date Must Be a Valid Calendar Date

**Rule:** The entered run-at date (DD/MM/YYYY) must expand to a real calendar date. The
system builds the 8-digit date from the entered day-month-year and century, then checks it
with the shared date validity utility.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is shown and the date field is highlighted.

**Source:** SEN506 lines 147-162 (DAT505 builds WRUNDT, IDATE validates -> ERR,4,
indicator 31).

---

### BR-009: Run-at Date Must Be Within the Allowed Year Range

**Rule:** The run-at date must fall within the year range accepted by the shared year range
validator (DAT506).

**Business Impact:**
- Fail: The validator's error message is displayed verbatim and the date field is
  highlighted.

**Source:** SEN506 lines 164-174 (CALL DAT506 with WWRUND; XERROR 'Y' -> ERRMSG into
ERROR, indicator 31).

---

### BR-010: Run-at Date Cannot Be Before the Current Date

**Rule:** The run-at date must not be earlier than today. A scheduled run in the past is
refused.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is shown and the date field is
  highlighted.

**Source:** SEN506 lines 176-198 (SCHCEN/SCHDAT from DATCHG; comparison against XCENT/XDATE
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

**Source:** SEN506 lines 200-237 (WRUNTM range 0-235959; XMINUT and XSECND each <= 59;
same-day check WRUNTM ANDLT QTIME -> ERR,6/ERR,7, indicator 32).

---

### BR-012: All Selected Extracts Run in ONE Background Job

**Rule:** Regardless of how many extract options are marked, the controller submits exactly
one background job (SEN506JQ). The job performs each selected extract in sequence. This is a
deliberate design change: the original system submitted one job per extract.

**Business Impact:**
- The user always sees a single job name (SEN506JQ) in the job queue for a given request,
  no matter how many options were selected.

**Source:** SEN506CL lines 53-66 (single SBMJOB CALL PGM(SEN506JQ)); SEN506CL modification
note 061205 "Amend program to submit one job for all extraction instead of one for each
extract".

---

### BR-013: The Job Queue Name Comes from the Menu System, Not from the Source

**Rule:** The background job is submitted to a job queue whose name is looked up at runtime
from the menu system using option value 8228 (via the MENU16 utility). The queue name is not
hardcoded in this module.

**Business Impact:**
- Changing the target job queue is a menu configuration change, not a source change. If the
  menu option value 8228 is missing or empty, the job queue resolution behaviour depends on
  MENU16 -- Unable to determine from source code (MENU16 is a shared utility; its handling
  of a missing value is outside the staged source of this module).

**Source:** SEN506CL lines 46-50 (CHGVAR &CTLQS VALUE(8228); CALL MENU16; &RUNQ = &CTLQAL).

---

### BR-014: Scheduled Runs Use the Entered Date and Time

**Rule:** If a run-at date was entered, the background job is submitted with that date and
time as its scheduled start (SCDDATE/SCDTIME, converted from the numeric entry to
DDMMYYYY/HHMMSS character form). If no date was entered, the job is submitted immediately
with no schedule.

**Business Impact:**
- Scheduled runs will not start until the given date and time; the user can log off
  immediately after accepting.

**Source:** SEN506CL lines 53-66 (IF &XRUNDT *NE 0 -> SBMJOB ... SCDDATE(&XSCHDT)
SCDTIME(&XSCHTM); IF &XRUNDT *EQ 0 -> SBMJOB without schedule).

---

### BR-015: A Job Queue Message Announces Completion

**Rule:** After submitting the background job, the controller sends a job queue notification
message identifying the job as "SEN506" via the shared message utility (MSGJOBQ).

**Business Impact:**
- The user receives a notification on their job queue when the extract job completes.

**Source:** SEN506CL line 67 (CALL PGM(MSGJOBQ) PARM('SEN506    ')).

---

### BR-016: Option-to-Extract Mapping in the Background Job

**Rule:** Inside the background job, each option the user marked triggers its extract
program, in this fixed order: Option 1 (SEN507C1 with extract code 1), Option 2 (SEN507C2
with extract code 2), Option 3 (SEN507C3 with extract code 3, then SEN507C4 with extract
code 4), Option 4 (SST910JQ). Only marked options run. The extract programs receive the
report month as a parameter.

**Business Impact:**
- Dropout Count (Option 3) is actually two extract programs run back-to-back.
- The detailed behaviour of each extract (which fields, which files, output format) is
  Unable to determine from source code -- SEN507C1, SEN507C2, SEN507C3, SEN507C4 and
  SST910JQ are not staged.

**Source:** SEN506JQ lines 23-41.

---

### BR-017: Enrolment Files Are Opened Shared During Extraction

**Rule:** Before running any extract, the background job overrides two enrolment files
(SENENR and SFEENR) to allow shared access, and removes all file overrides when it finishes.
The file definitions are not staged, so the business content of these files is Unable to
determine from source code.

**Business Impact:**
- The shared-access override suggests the extract programs expect concurrent access to these
  files; removing the overrides at the end prevents the setting leaking to other jobs.

**Source:** SEN506JQ line 20-21 (OVRDBF SENENR / SFEENR SHARE(*YES)) and line 43 (DLTOVR
FILE(*ALL)).

---

### BR-018: The Email Address Gate Is Present but Disabled in Current Source

**Rule:** A modification (stamp 03124) added a check that the user has an email address in
the employee master before allowing a download; the call to the email check program (SGM670)
and the associated error handling are now commented out, leaving an empty test. The error
message "You do not have email address in employee master." (ERR,9) is defined but can no
longer be displayed.

**Business Impact:**
- In the current source, users without an email address in the employee master CAN submit
  extracts. If the business still expects this gate, it is not enforced by this module.

**Source:** SEN506 lines 47-53 and 67-70 (SGM670 call and ERR,9 handling commented out
with column-7 `|`); ERR,9 defined at line 297.

---

## 5. Process Flow

1. The user selects Enrolment Data Extract & Download from the menu. SEN506CL calls SEN506
   with the selection parameters pre-initialised (month zero, options blank, no run-at date).
2. SEN506 opens the MENUCTL system control record for the screen header, chains the user
   preference record (MENUPRF) for the logged-on user profile (the resulting user number is
   retrieved but not used further in the staged source), and initialises the screen title
   "Student Enrolment Extract & Download", the system date, and the system year-month.
3. SCRN1 is displayed. The user enters the Extract Month (YYYYMM), optionally a Run at Date
   (DD/MM/YYYY) and Run at Time (HH:MM:SS), and marks one or more extract options with "X".
4. On each screen return the system validates (in order): month not blank; month is a valid
   year-month; month within allowed year range; month not after the system month; at least
   one option marked; run-at date/time pairing; run-at date valid and in year range; run-at
   date not before today; run-at time valid and not already past when today.
   - Any failure: the relevant error message is shown and the offending field highlighted;
     the screen is redisplayed.
5. **Cmd01 (Return):** the selection is abandoned (CANCOD = 'KA'); SEN506CL ends without
   submitting anything.
6. **Cmd07 (Accept Selections), all validations passed:** SEN506 returns CANCOD = 'OK'.
7. SEN506CL looks up the target job queue name from menu option value 8228 (MENU16),
   converts the numeric month to character form, then submits ONE background job:
   - Run-at date given: SBMJOB SEN506JQ scheduled at the entered date and time.
   - No run-at date: SBMJOB SEN506JQ immediately.
8. SEN506CL sends the job queue notification (MSGJOBQ, identifier "SEN506") and ends.
9. The background job SEN506JQ opens the two enrolment files shared, then runs the extract
   program(s) for each marked option in fixed order (Option 1, 2, 3a+3b, 4), each receiving
   the report month, and removes all file overrides on completion.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[User selects Enrolment Data Extract and Download from menu] --> B[SEN506CL calls SEN506 selection screen SCRN1]
    B --> C[Enter Extract Month, optional Run at Date and Time, mark options X]
    C --> D{Cmd01 Return pressed}
    D -- yes --> E[CANCOD = KA, controller ends, no job submitted]
    D -- no --> F{Month valid: not blank, valid YYYYMM, in year range, not after system month}
    F -- no --> C
    F -- yes --> G{At least one option marked}
    G -- no --> C
    G -- yes --> H{Run at Date and Time valid when provided}
    H -- no --> C
    H -- yes --> I{Cmd07 Accept pressed}
    I -- no --> C
    I -- yes --> J[SEN506CL looks up job queue name from menu option 8228 via MENU16]
    J --> K{Run at Date provided}
    K -- yes --> L[SBMJOB SEN506JQ scheduled at entered date and time]
    K -- no --> M[SBMJOB SEN506JQ runs immediately on job queue]
    L --> N[MSGJOBQ notification SEN506]
    M --> N
    N --> O[Batch SEN506JQ opens SENENR and SFEENR with SHARE override]
    O --> P{Option 1 marked}
    P -- yes --> Q[CALL SEN507C1 with extract code 1]
    P -- no --> R{Option 2 marked}
    Q --> R
    R -- yes --> S[CALL SEN507C2 with extract code 2]
    R -- no --> T{Option 3 marked}
    S --> T
    T -- yes --> U[CALL SEN507C3 with extract code 3 then SEN507C4 with extract code 4]
    T -- no --> V{Option 4 marked}
    U --> V
    V -- yes --> W[CALL SST910JQ with report month]
    V -- no --> X[DLTOVR all file overrides, job ends]
    W --> X
```

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Extract Month (accept) | Must not be blank (zero) | "Report month must not be blank !" -- month highlighted |
| V-002 | SCRN1 | Extract Month | Must form a valid calendar month (YYYYMM) | "Report month must be in YYYYMM format." -- month highlighted |
| V-003 | SCRN1 | Extract Month | Must be within the allowed year range (shared validator) | Validator's own message shown -- month highlighted |
| V-004 | SCRN1 | Extract Month | Must not be after the current system month | "Report month must be <= system month." -- month highlighted |
| V-005 | SCRN1 | Options 1-4 | At least one option must be marked "X" | "At least one options must be selected." -- option positions highlighted |
| V-006 | SCRN1 | Run at Date / Time pairing | Time given with blank date, or date given with zero time | "Invalid Run at Date entered." / "Run at Time can only be 0 if the Run at Date is blank." |
| V-007 | SCRN1 | Run at Date | Must be a valid calendar date (shared date check) | "Invalid Run at Date entered." -- date highlighted |
| V-008 | SCRN1 | Run at Date | Must be within the allowed year range | Shared validator's message shown -- date highlighted |
| V-009 | SCRN1 | Run at Date | Must not be before the current date | "Run at Date cannot be before Current Date." -- date highlighted |
| V-010 | SCRN1 | Run at Time | Must be 000001-235959 with minutes and seconds each 00-59 | "Invalid Run at Time entered." -- time highlighted |
| V-011 | SCRN1 | Run at Time (same day) | If run-at date is today, time must be after the current system time | "Invalid Run at Time entered." -- time highlighted |

All validations run on every screen return; the screen is redisplayed with highlights until
the user either cancels (Cmd01) or presses Cmd07 with everything valid.

---

## 7. Data Entities

### User Preference

**Purpose:** One record per IBM i user profile, holding user settings including a school
user number. Chained read-only by SEN506 at startup using the logged-on user profile; the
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

### Enrolment Extract Source Files (SENENR, SFEENR)

**Purpose:** Two enrolment-related files opened with a shared-access override by the
background job before the extracts run. Their definitions are not staged; the business
content of both files is Unable to determine from source code.

| Business Field Name | Description |
|---|---|
| (not available) | File definitions SENENR and SFEENR not found in staged source |

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SEN506 | Selection screen (called by SEN506CL) | Available (staged in this module folder) |
| SEN506JQ | Background extract job (submitted by SEN506CL) | Available (staged in this module folder) |
| SEN507C1 | Extract option 1 (called by SEN506JQ) | Not found |
| SEN507C2 | Extract option 2 (called by SEN506JQ) | Not found |
| SEN507C3 | Extract option 3, part 1 (called by SEN506JQ) | Not found |
| SEN507C4 | Extract option 3, part 2 (called by SEN506JQ) | Not found |
| SST910JQ | Extract option 4 (called by SEN506JQ) | Not found |
| MENU16 | Menu option value lookup (job queue name, option 8228) | Available (CTLSRC) |
| MSGJOBQ | Job queue completion notification | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| SGM525 | Date validity check (DDMMYYYY) | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year range validation | Available (staged in _SUBPROGRAMS) |
| DAT505 | Build 8-digit date from day-month-year + century | Available (CTLSRC) |
| IDATE | Date validity utility (used for run-at date) | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion (SYS->YMD) | Available (CTLSRC) |
| DATGET | Retrieve system date (6-digit) | Available (CTLSRC) |
| DAT508 | Retrieve system date with century (screen date) | Available (staged in _SUBPROGRAMS) |
| SGM670 | Email address check -- call commented out in current source | Not applicable (call disabled) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| SEN506FM | SCSRC | Workstation (display) | SCRN1 selection screen |
| MENUCTL | CTLSRC | Read (chain) | Screen header; opened, chained, closed at startup |
| MENUPRF | CTLSRC | Read (chain) | Chained on logged-on user profile; result not used further in staged source |
| SENENR | Not staged | Shared override in SEN506JQ | Definition not found -- content Unable to determine from source code |
| SFEENR | Not staged | Shared override in SEN506JQ | Definition not found -- content Unable to determine from source code |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in staged source -- SEN506CL contains no SGM580 or GETUSR call. Access is enforced by the calling menu and IBM i object authority |
| Access level | No access level check exists in this module |
| Record locking | No locking of business records -- the module only displays a selection screen and submits a job |
| File overrides | SEN506JQ overrides SENENR and SFEENR to SHARE(*YES) for the duration of the job and clears all overrides at the end |
| Email gate | Present in design (modification 03124) but disabled in current source -- see BR-018 |

---

## 10. Error Messages

All error messages are stored in a compile-time ERR array in SEN506 (9 elements, 60 characters
each, starting at element 1).

| ID | Message Text | When Shown | Field Highlighted |
|---|---|---|---|
| ERR,1 | "Report month must not be blank !" | Extract Month is zero when the screen is returned | Extract Month |
| ERR,2 | "Report month must be in YYYYMM format." | Extract Month does not form a valid month | Extract Month |
| ERR,3 | "Report month must be <= system month." | Extract Month is after the current system month | Extract Month |
| ERR,4 | "Invalid Run at Date entered." | Run at Date missing when time given, or date not a valid calendar date | Run at Date |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is earlier than today | Run at Date |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Time is zero while a Run at Date was given | Run at Time |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, minutes/seconds above 59, or already past when date is today | Run at Time |
| ERR,8 | "At least one options must be selected." | No extract option is marked "X" | Option indicators |
| ERR,9 | "You do not have email address in employee master." | Defined but UNREACHABLE -- the SGM670 check that would display it is commented out | (none) |

> **Note:** ERR,8 contains a grammatical error ("one options"). This is preserved verbatim
> as it appears in the source code.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No program-level authentication | The module relies entirely on the calling menu and IBM i object authority. Any profile that can reach the menu and run SEN506CL can submit extract jobs, including scheduled ones. | BR-001 |
| Email gate disabled | A former business rule (users must have an email address to download data) is no longer enforced because the check call was commented out. If the rule is still required, it is silently not applied. | BR-018 |
| Extract programs not staged | SEN507C1-C4 and SST910JQ are not in the staged source. What exactly each extract contains, where the output goes, and how errors are handled inside the extracts are all Unable to determine from source code. | BR-016, BR-017 |
| SENENR / SFEENR definitions not staged | The two files the background job opens in shared mode are not staged; their content and keys cannot be documented. | BR-017 |
| Job queue name resolved at runtime | The target job queue is a menu configuration value (8228). A misconfiguration points all extract jobs at the wrong queue (or fails, depending on MENU16 behaviour -- Unable to determine from source code). | BR-013 |
| No user confirmation of the job | Accepting the selection immediately submits a potentially long-running background job (up to five extract programs). There is no second confirmation step. | BR-012 |
| User preference chain result unused | MENUPRF is chained and a user number is retrieved, but the staged source never uses it. It may be a leftover from a previous design; its purpose is Unable to determine from source code. | -- |
| Grammatical error in ERR,8 | "At least one options must be selected." -- "one options" should be "one option". Cosmetic defect, preserved verbatim. | BR-006 |
| Legacy screen TEXT | The DDS-level TEXT of SCRN1 still reads "Event performance reporting selection screen" -- a stale description carried over from the original screen template. | -- |

---

## 12. Considerations for Modernisation

1. **Add a program-level authorization check.** The module currently trusts the menu and
   object authority. A modern implementation should apply an explicit role or permission
   check (for example the school user authentication used by other modules) before showing
   the selection screen.

2. **Decide the status of the email-address gate.** The disabled SGM670 check (ERR,9) should
   either be re-enabled if the business still requires it, or the dead message and empty
   conditional should be removed so the source reflects actual behaviour.

3. **Stage or document the extract programs.** SEN507C1-C4 and SST910JQ define the actual
   data being extracted. Any migration needs their full specification; today it is
   "Unable to determine from source code" from this module's staged sources.

4. **Make the job queue explicit.** Resolving the target job queue from a menu option value
   (8228) is invisible to users. A modern design should either show the target queue on the
   screen or manage it in application configuration with validation.

5. **Add a submission confirmation.** Accepting immediately submits up to five extract
   programs as one job. A confirmation summary (month, options, scheduled start) would
   reduce the risk of unintended long-running jobs.

6. **Replace shared date utilities with built-ins.** The module depends on seven shared date
   utilities (DATGET, DATCHG, DAT505, DAT506, DAT507, DAT508, IDATE) and SGM525. Modern
   RPG IV handles all of this with the DATE/TS data types and built-in functions.

7. **Add a job status check-back.** The only feedback after submission is the MSGJOBQ
   notification. A modern interface could track the job state (queued, running, ended,
   failed) and surface extract output locations.

8. **Fix the ERR,8 grammar and the stale SCRN1 TEXT** for professional presentation.

---

*End of SEN506 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\SEN506_Enrolment_Data_Extract_Download\SEN506FM.DSPF*
*Business rules traced to local source: SEN506.RPG, SEN506CL.CLP, SEN506JQ.CLP*
*Document standard: Business View v2 | December 2026*
