# Teacher Medical Reimbursement List
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Teacher
Medical Reimbursement List module (STC806) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

This module is a **report-selection and batch-submission** screen only. The interactive
program (STC806) validates the user's report selections and schedule, then hands them to the
CL controller (STC806CL), which submits the actual report job (STC807JQ) to a background
job queue. The interactive program itself does NOT read or write any medical reimbursement
data file.

**DDS screen reference:** SCRN1 (report selection) -- confirmed from local read of
01_SOURCE_FILE\STC806_Teacher_Medical_Reimbursement_Listing\STC806FM.dspf.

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

The Teacher Medical Reimbursement List module lets an authorised user choose which teacher
medical reimbursement reports to run for a given report month, optionally schedule the run
at a future date and time, and submit the reports to run as a background batch job. The
user is not blocked waiting for the reports to complete.

Four report types can be selected (one or more must be selected):

| # | Report | Selection flag |
|---|---|---|
| 1 | Medical Reimbursement List 1 | WREP1 |
| 2 | Medical Reimbursement List 2 | WREP2 |
| 3 | Medical Reimbursement Deletion List | WREP3 |
| 4 | Medical Reimbursement Change List | WREP4 |

The actual report content and the data files behind it are produced by the batch job
program **STC807JQ**, which is submitted by the CL controller. The source for STC807JQ was
NOT staged for this batch, so the exact report layout and the data files it reads are
**Unable to determine from source code.**

| Property | Value |
|---|---|
| Module Name | Teacher Medical Reimbursement List |
| Primary Program | STC806 |
| Controller | STC806CL |
| Screen File | STC806FM |
| DDS Record Formats | SCRN1 (report selection) |
| Batch Job Program | STC807JQ (submitted by STC806CL -- NOT staged) |
| Interactive Data Files | MENUCTL (screen header), MENUPRF (user number) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
exact menu option number was not confirmed from source code.

The CL controller (STC806CL) does **not** call the school-user authority gate (SGM580). Access
is therefore enforced by the calling menu and by IBM i object authority, not by a School User
register check inside this module (see Section 9).

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the Teacher menu |
| 3 | Select the Teacher Medical Reimbursement List option |
| 4 | The report selection screen (SCRN1) opens |

---

## 3. User Stories

- **US-001: Select Reports and Submit to Batch** -- choose report type(s) and month, then submit the run.
- **US-002: Schedule the Report for a Future Run** -- run the report later at a specific date and time.
- **US-003: Validate the Selections Before Submission** -- the system rejects invalid month, missing reports, or invalid schedule.

Full stories, acceptance criteria, and user-interface notes are in the
`STC806-User-Stories.md` document.

---

## 4. Business Rules

### BR-001: At Least One Report Must Be Selected

**Rule:** At least one of the four report types must be marked (with the letter "X") before
the run can be accepted. If all four are blank, the selection is rejected.

**Business Impact:**
- Fail: Error "At least one report must be selected." is shown on SCRN1.

Source: STC806.RPG -- WREP1/WREP2/WREP3/WREP4 all-NE 'X' check -> ERR,3.

### BR-002: Report Month Is Mandatory

**Rule:** The Report Year/Month field must be entered and cannot be blank (zero).

**Business Impact:**
- Fail: Error "Report month must not be blank !" is shown on SCRN1.

Source: STC806.RPG -- WREPYM IFEQ *ZERO -> ERR,9.

### BR-003: Report Month Must Be a Valid YYYYMM Value

**Rule:** The report month is validated as a real calendar month. It is converted to a
first-of-month date and checked as a valid DD/MM/YYYY date and within an acceptable year
range.

**Business Impact:**
- Fail: Error "Report month must be in YYYYMM format." (or the year-range message supplied by the date utility) is shown on SCRN1.

Source: STC806.RPG -- WREPYM -> date build -> SGM525 (format) and DAT506 (year range).

### BR-004: Report Month Cannot Be in the Future

**Rule:** The report month must be less than or equal to the current system month. A
report month later than the current month is rejected.

**Business Impact:**
- Fail: Error "Report month must be <= system month." is shown on SCRN1.

Source: STC806.RPG -- WREPYM IFGT WSYSYM -> ERR,11.

### BR-005: Schedule (Run at Date/Time) Is Optional

**Rule:** If both the Run at Date and Run at Time are left blank (zero), the report is
submitted to run immediately. If a run date is supplied, a run time must also be supplied
and both must pass validation.

Source: STC806.RPG -- WWRUND=0 and WRUNTM=0 -> GOTO SKIP (skip schedule validation).

### BR-006: Run at Date Must Be a Valid Calendar Date

**Rule:** When a Run at Date is entered it must be a valid date and within an acceptable
year range, and it cannot be in the past (before the current date).

**Business Impact:**
- Fail: "Invalid Run at Date entered." (ERR,5) or "Run at Date cannot be before Current Date." (ERR,6).

Source: STC806.RPG -- IDATE / DAT506 / century-vs-system-date comparisons -> ERR,5, ERR,6.

### BR-007: Run at Time Must Be a Valid Time

**Rule:** When a Run at Date is entered, the Run at Time cannot be zero, must be a valid
HHMMSS value (hours 0-23, minutes 0-59, seconds 0-59). If the run date is today, the run
time must also be later than the current time of day.

**Business Impact:**
- Fail: "Run at Time can only be 0 if the Run at Date is blank." (ERR,7) or "Invalid Run at Time entered." (ERR,8).

Source: STC806.RPG -- WRUNTM range checks and QTIME comparison -> ERR,7, ERR,8.

### BR-008: Report Runs as a Background Batch Job

**Rule:** On acceptance, the CL controller submits the report job (STC807JQ) to a background
job queue and returns to the menu immediately. The user does not wait for the reports to
finish.

**Business Impact:**
- The user can continue working immediately after accepting. The job name is STC807JQ and it runs on the job queue resolved from system option 8228.

Source: STC806CL.CLP -- SBMJOB CMD(CALL PGM(STC807JQ)...) JOBQ(&RUNQ); MENU16 option 8228.

### BR-009: Job Queue Is Resolved from a System Option

**Rule:** The target job queue for the batch report is not hardcoded. It is looked up from
system control option number 8228 via the shared option-lookup utility (MENU16). If the
option is not configured, the job queue defaults to the current job's job queue (empty value).

Source: STC806CL.CLP -- CHGVAR &CTLQS 8228; CALL MENU16; CHGVAR &RUNQ &CTLQAL.

### BR-010: No School-User Authority Check in the Controller

**Rule:** STC806CL does not call SGM580 (or any other school-user authority gate). The
module relies on the calling menu and IBM i object authority to restrict who can reach it.

Source: STC806CL.CLP -- no SGM580 call; CALL STC806 only.

### BR-011: The Interactive Program Does Not Touch Medical Reimbursement Data

**Rule:** STC806 (RPG) only reads the screen control file (MENUCTL) for header text and the
user profile file (MENUPRF) to obtain the internal user number. It performs no reads or
writes against any medical reimbursement table. All data extraction is done by the
unstaged batch program STC807JQ.

Source: STC806.RPG F-spec -- only STC806FM, MENUCTL, MENUPRF; no medical file.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC806CL starts] --> B[CALL STC806 report selection screen]
    B --> C{Cmd 01 Return?}
    C -- Yes --> D[Set CANCEL and exit CLP]
    C -- No --> E[Validate report month and report selection]
    E --> F{Report month valid and not future?}
    F -- No --> G[Show error on SCRN1 and re-display]
    G --> E
    F -- Yes --> H{At least one report selected?}
    H -- No --> G
    H -- Yes --> I{Run date and time entered?}
    I -- No --> J[Submit STC807JQ to run now]
    I -- Yes --> K[Validate run date and time]
    K --> L{Schedule valid?}
    L -- No --> G
    L -- Yes --> M[Submit STC807JQ scheduled at date and time]
    J --> N[Look up job queue from option 8228]
    M --> N
    N --> O[CALL MSGJOBQ to confirm submission]
    O --> P[CLP ends, return to menu]
```

1. The user selects the Teacher Medical Reimbursement List option. STC806CL calls STC806.
2. SCRN1 opens with the system name, current date/time, an empty report month, four blank
   report checkboxes, and blank schedule date/time fields.
3. The user enters a report month (YYYYMM) and marks one or more reports with "X".
4. Optionally the user enters a Run at Date and Run at Time to schedule a future run.
5. **Cmd01 (Return):** the CLP exits with CANCEL and no job is submitted.
6. **Cmd07 (Accept):**
   - The report month is validated (present, valid YYYYMM, not in the future).
   - At least one report must be marked.
   - If a schedule date/time is entered, it is validated (valid date, not in the past,
     valid time, and for a same-day run the time must be in the future).
   - On success, STC806 returns ACCEPT to the CLP.
7. The CLP looks up the job queue from system option 8228 (MENU16) and submits STC807JQ to
   that job queue (immediately, or at the scheduled date/time).
8. The CLP calls MSGJOBQ to notify the user that the job was submitted, then ends.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Report Yr/Month | Must not be blank | "Report month must not be blank !" |
| V-002 | SCRN1 | Report Yr/Month | Must be a valid YYYYMM month | "Report month must be in YYYYMM format." |
| V-003 | SCRN1 | Report Yr/Month | Must be <= current system month | "Report month must be <= system month." |
| V-004 | SCRN1 | Report selections | At least one of the four reports marked "X" | "At least one report must be selected." |
| V-005 | SCRN1 | Run at Date | Valid calendar date; not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-006 | SCRN1 | Run at Time | Must be a valid HHMMSS; if run date is today, must be after now | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

---

## 7. Data Entities

### System Control (MENUCTL)

**Purpose:** Supplies the centred system name and the screen footer title shown on SCRN1.
Read-only.

| Business Field Name | Description |
|---|---|
| System Name Centred | Shown at the top of SCRN1 (row 1) |
| Screen Title | Shown in the SCRN1 footer (row 22) |

### User Profile (MENUPRF)

**Purpose:** Chained by the IBM i user id to obtain the internal staff/user number (INUSR#).
If the user is not found, the number defaults to zero. Read-only for this module.

| Business Field Name | Description |
|---|---|
| Internal User Number | Resolved from the logged-in IBM i user id; zero if not found |

### Medical Reimbursement Report Source Data (batch only)

**Purpose:** The data behind the four reports is read by the batch job STC807JQ, which is
not staged. The specific source files are **Unable to determine from source code.**

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC807JQ | Batch report job (submitted by STC806CL) | Not found (not staged) |
| MENU16 | Look up job queue name from system option 8228 | Available (CTLSRC) |
| MSGJOBQ | Notify user that the job was submitted | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD<->DMY) | Available (CTLSRC) |
| SGM525 | Validate a DD/MM/YYYY date | Available (staged) |
| DAT506 | Validate a date's year range | Available (staged) |
| DAT505 | Convert a 6-digit DDMMYY date to 8-digit | Available (staged) |
| IDATE | Validate a date | Available (staged) |
| DATCHG | Date format conversion (SYS/YMD) | Available (CTLSRC) |
| DATGET | Retrieve the system date | Available (CTLSRC) |
| DAT508 | Retrieve system date with century | Available (staged) |

### Database Files Used

| File | Access Type | Notes |
|---|---|---|
| MENUCTL | Read | Screen header (system name, footer) |
| MENUPRF | Read | Resolve internal user number |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None inside the module -- STC806CL does NOT call SGM580 |
| Access control | Relies on the calling menu option and IBM i object authority (see BR-010) |
| Record locking | Not applicable -- no medical data file is opened by the interactive program |
| Batch submission | The report runs as a separate batch job (STC807JQ) on a job queue resolved from option 8228 |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 15 elements, 60 characters
each). Only the first 11 are defined; the rest are blank.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | (blank) | -- |
| ERR,2 | (blank) | -- |
| ERR,3 | "At least one report must be selected." | No report marked on Cmd07 |
| ERR,4 | "Please use 'X' only" | (defined; not triggered by a live check in the staged RPG) |
| ERR,5 | "Invalid Run at Date entered." | Run at Date fails IDATE / DAT506 validation |
| ERR,6 | "Run at Date cannot be before Current Date." | Run at Date is in the past |
| ERR,7 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Date entered but Run at Time is zero |
| ERR,8 | "Invalid Run at Time entered." | Run at Time out of range, or same-day time already passed |
| ERR,9 | "Report month must not be blank !" | Report month is blank on Cmd07 |
| ERR,10 | "Report month must be in YYYYMM format." | Report month fails SGM525 date validation |
| ERR,11 | "Report month must be <= system month." | Report month is in the future |

All messages are shown in the error field on SCRN1 (row 21).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Batch report program not staged | STC807JQ (the program that actually produces the four reports and reads the medical data) was not staged. Its report layout, data sources, and logic are Unable to determine from source code. | BR-008 |
| No in-module authority check | STC806CL does not call SGM580. Access depends on the menu and object authority. If the menu is misconfigured, the control is not enforced here. | BR-010 |
| Job queue depends on option 8228 | If system option 8228 is not configured to a valid job queue, the batch submission may target the default (possibly interactive) queue. | BR-009 |
| Undefined error messages | ERR,1, ERR,2, ERR,4 and ERR,12-15 are declared but blank/unused; a future change could rely on undefined slots. | Section 10 |
| Date handling via shared utilities | Month, date, and time validation depend on several shared CTLSRC/staged date utilities (DAT505/506/507/508, SGM525, IDATE, DATCHG, DATGET). Migration must preserve all of them. | BR-003, BR-006, BR-007 |

---

## 12. Considerations for Modernisation

1. **Stage or re-scope the batch job.** STC807JQ is the heart of this module and is not
   available in this batch. It must be located and documented before the module can be fully
   migrated; its report layouts and data sources are currently unknown.

2. **Add an explicit authority gate.** Consider calling a School User / role check in the
   controller so access is enforced at the module level, not only by the menu.

3. **Make the job queue explicit.** Rather than resolving the job queue from a hidden option
   (8228), surface the target queue or use a documented, centrally managed batch queue.

4. **Replace shared date utilities with native date types.** The heavy use of DAT505/506/507/
   508, SGM525, IDATE, DATCHG and DATGET can be replaced by IBM i built-in date functions in
   a modern RPG IV implementation.

5. **Clean up unused error slots.** Remove or document the blank/unused error array entries
   to avoid accidental reliance on undefined messages.

---

*End of STC806 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC806_Teacher_Medical_Reimbursement_Listing\STC806FM.dspf*
*Business rules traced to local source: STC806.RPG, STC806CL.CLP*
*Document standard: Business View v2 | December 2026*
