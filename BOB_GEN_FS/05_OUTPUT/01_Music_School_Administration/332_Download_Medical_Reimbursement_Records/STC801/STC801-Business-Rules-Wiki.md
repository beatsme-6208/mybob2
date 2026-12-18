# Download Medical Reimbursement Rec
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Download
Medical Reimbursement Rec module (STC801) in plain business language. It is intended for
business stakeholders, system analysts, testers, and anyone planning migration or
modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make a
definitive claim.

This module is a **selection and batch-submission** screen. The interactive program (STC801)
validates the user's selections (which downloads to run, for which process month, and an
optional schedule) and then the CL controller (STC801CL) submits the batch job (STC801JQ)
to a background job queue. STC801JQ in turn calls four sub-batch programs, one per selected
download type. The interactive program does NOT read or write any medical reimbursement
data file.

A distinguishing requirement of this module is that the **logged-in user must have an email
address** in the employee master, because the downloads are produced for delivery by email.

**DDS screen reference:** SCRN1 (selection) -- confirmed from local read of
01_SOURCE_FILE\STC801_Download_Medical_Reimbursement_Records\STC801FM.dspf.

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

The Download Medical Reimbursement Rec module lets an authorised user choose which teacher
medical reimbursement record "downloads" to generate for a given process month, optionally
schedule the run at a future date and time, and submit the work to run as a background
batch job. The user is not blocked waiting for the work to complete.

Four download types can be selected (one or more must be selected):

| # | Download | Selection flag | Batch program |
|---|---|---|---|
| 1 | Benefit List 1 -- Existing Teachers Who Are Eligible Both Round | WOPT1 | STC811JQ |
| 2 | Benefit List 2 -- Newly Added This Round | WOPT2 | STC814JQ |
| 3 | Deletion List -- Exiting Teachers Who Are Not Eligible This Round/Resigned | WOPT3 | STC815JQ |
| 4 | Changes List -- Exiting Teachers Who Changed This Round/Newly Added | WOPT4 | STC816JQ |

The batch job STC801JQ dispatches to the relevant sub-batch program(s). None of
STC811JQ/STC814JQ/STC815JQ/STC816JQ were staged for this batch, so the exact output
(format/destination) and the data files behind each download are **Unable to determine from
source code.**

| Property | Value |
|---|---|
| Module Name | Download Medical Reimbursement Rec |
| Primary Program | STC801 |
| Controller | STC801CL |
| Screen File | STC801FM |
| DDS Record Formats | SCRN1 (selection) |
| Batch Job Program | STC801JQ (staged); dispatches to STC811JQ/STC814JQ/STC815JQ/STC816JQ (not staged) |
| Interactive Data Files | MENUCTL (screen header), MENUPRF (user number) |
| Business Area | Music School Administration -- Teacher |

---

## 2. How to Access This Module

This module is accessed from the Teacher area of the Music School Administration menu. The
exact menu option number was not confirmed from source code.

The CL controller (STC801CL) does **not** call the school-user authority gate (SGM580).
Access is enforced by the calling menu and by IBM i object authority, not by a School User
register check inside this module.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile (the profile must have an email address) |
| 2 | Navigate to the Teacher menu |
| 3 | Select the Download Medical Reimbursement Rec option |
| 4 | The selection screen (SCRN1) opens |

---

## 3. User Stories

- **US-001: Select Downloads and Submit to Batch** -- choose download type(s) and process month, then submit.
- **US-002: Schedule the Download for a Future Run** -- run the downloads later at a specific date and time.
- **US-003: Be Required to Have an Email Address** -- the module is refused if the user has no email address.
- **US-004: Validate the Selections Before Submission** -- the system rejects invalid month, missing downloads, or invalid schedule.

Full stories, acceptance criteria, and user-interface notes are in the
`STC801-User-Stories.md` document.

---

## 4. Business Rules

### BR-001: The User Must Have an Email Address

**Rule:** The logged-in user must have an email address on file in the employee master. The
module checks this at start-up and again before every acceptance; if the user has no email
address, the request is refused.

**Business Impact:**
- Fail: Error "You do not have email address in employee master." is shown on SCRN1 and the user cannot proceed.

Source: STC801.RPG -- CALL SGM670 -> QDWNYN; if QDWNYN <> 'Y' -> ERR,9.

### BR-002: At Least One Download Must Be Selected

**Rule:** At least one of the four download types must be marked (with the letter "X")
before the run can be accepted. If all four are blank, the selection is rejected.

**Business Impact:**
- Fail: Error "At least one options must be selected." is shown on SCRN1.

Source: STC801.RPG -- WOPT1/2/3/4 all-NE 'X' check -> ERR,8.

### BR-003: Process Month Is Mandatory

**Rule:** The Extract Process Month field must be entered and cannot be blank (zero).

**Business Impact:**
- Fail: Error "Process month must not be blank !" is shown on SCRN1.

Source: STC801.RPG -- WREPYM IFEQ *ZERO -> ERR,1.

### BR-004: Process Month Must Be a Valid YYYYMM Value

**Rule:** The process month is validated as a real calendar month and within an acceptable
year range.

**Business Impact:**
- Fail: Error "Process month must be in YYYYMM format." (or the year-range message supplied by the date utility) is shown on SCRN1.

Source: STC801.RPG -- WREPYM -> date build -> SGM525 (format) and DAT506 (year range).

### BR-005: Process Month Cannot Be in the Future

**Rule:** The process month must be less than or equal to the current system month.

**Business Impact:**
- Fail: Error "Process month must be <= system month." is shown on SCRN1.

Source: STC801.RPG -- WREPYM IFGT WSYSYM -> ERR,3.

### BR-006: Schedule (Run at Date/Time) Is Optional

**Rule:** If both the Run at Date and Run at Time are left blank (zero), the work is
submitted to run immediately. If a run date is supplied, a run time must also be supplied
and both must pass validation.

Source: STC801.RPG -- WWRUND=0 and WRUNTM=0 -> GOTO SKIP.

### BR-007: Run at Date Must Be a Valid Calendar Date

**Rule:** When a Run at Date is entered it must be a valid date and within an acceptable
year range, and it cannot be in the past (before the current date).

**Business Impact:**
- Fail: "Invalid Run at Date entered." (ERR,4) or "Run at Date cannot be before Current Date." (ERR,5).

Source: STC801.RPG -- IDATE / DAT506 / century-vs-system-date comparisons -> ERR,4, ERR,5.

### BR-008: Run at Time Must Be a Valid Time

**Rule:** When a Run at Date is entered, the Run at Time cannot be zero, must be a valid
HHMMSS value, and (if the run date is today) must be later than the current time of day.

**Business Impact:**
- Fail: "Run at Time can only be 0 if the Run at Date is blank." (ERR,6) or "Invalid Run at Time entered." (ERR,7).

Source: STC801.RPG -- WRUNTM range checks and QTIME comparison -> ERR,6, ERR,7.

### BR-009: Work Runs as a Background Batch Job

**Rule:** On acceptance, the CL controller submits STC801JQ to a background job queue and
returns to the menu immediately. The user does not wait for the downloads to complete.

Source: STC801CL.CLP -- SBMJOB CMD(CALL PGM(STC801JQ)...) JOBQ(&RUNQ).

### BR-010: The Batch Job Dispatches to One Sub-Program per Selected Download

**Rule:** The batch job STC801JQ examines each of the four selection flags and calls the
corresponding sub-batch program: STC811JQ (Benefit List 1), STC814JQ (Benefit List 2),
STC815JQ (Deletion List), STC816JQ (Changes List). Only the selected downloads run.

Source: STC801JQ.CLP -- IF &OPT1='X' CALL STC811JQ; IF &OPT2='X' CALL STC814JQ; etc.

### BR-011: Job Queue Is Resolved from a System Option

**Rule:** The target job queue for the batch work is looked up from system control option
number 8228 via the shared option-lookup utility (MENU16).

Source: STC801CL.CLP -- CHGVAR &CTLQS 8228; CALL MENU16.

### BR-012: No School-User Authority Check in the Controller

**Rule:** STC801CL does not call SGM580 (or any other school-user authority gate). The
module relies on the calling menu and IBM i object authority to restrict who can reach it.

Source: STC801CL.CLP -- no SGM580 call.

### BR-013: The Interactive Program Does Not Touch Medical Reimbursement Data

**Rule:** STC801 (RPG) only reads the screen control file (MENUCTL) and the user profile
file (MENUPRF), and calls SGM670 to check for an email address. It performs no reads or
writes against any medical reimbursement table. All data work is done by the batch
programs.

Source: STC801.RPG F-spec -- only STC801FM, MENUCTL, MENUPRF; no medical file.

---

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[STC801CL starts] --> B[CALL STC801 selection screen]
    B --> C[Check user has email address via SGM670]
    C --> D{Has email address?}
    D -- No --> E[Show email error on SCRN1]
    E --> B
    D -- Yes --> F{Cmd 01 Return?}
    F -- Yes --> G[Set KA and exit CLP]
    F -- No --> H[Validate process month and download selection]
    H --> I{Month valid and not future?}
    I -- No --> E2[Show error and re-display]
    E2 --> H
    I -- Yes --> J{At least one download selected?}
    J -- No --> E2
    J -- Yes --> K{Run date and time entered?}
    K -- No --> L[Submit STC801JQ to run now]
    K -- Yes --> M[Validate run date and time]
    M --> N{Schedule valid?}
    N -- No --> E2
    N -- Yes --> O[Submit STC801JQ scheduled]
    L --> P[Look up job queue from option 8228]
    O --> P
    P --> Q[CALL MSGJOBQ to confirm]
    Q --> R[CLP ends, return to menu]
```

1. The user selects the Download Medical Reimbursement Rec option. STC801CL calls STC801.
2. STC801 checks (via SGM670) whether the user has an email address. If not, an error is
   shown and the user cannot proceed.
3. SCRN1 opens with the process month, four blank download checkboxes, and blank schedule
   fields.
4. The user enters a process month (YYYYMM) and marks one or more downloads with "X", and
   optionally a schedule date/time.
5. **Cmd01 (Return):** the CLP exits (KA) and no job is submitted.
6. **Cmd07 (Accept):**
   - The email-address check is re-verified.
   - The process month is validated (present, valid YYYYMM, not in the future).
   - At least one download must be marked.
   - If a schedule date/time is entered, it is validated.
   - On success STC801 returns OK to the CLP.
7. The CLP looks up the job queue (option 8228 via MENU16) and submits STC801JQ (now or at
   the scheduled time).
8. STC801JQ dispatches to STC811JQ/STC814JQ/STC815JQ/STC816JQ for each selected download.
9. The CLP calls MSGJOBQ to notify the user and ends.

---

## 6. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | User email | User must have an email address (SGM670) | "You do not have email address in employee master." |
| V-002 | SCRN1 | Process Month | Must not be blank | "Process month must not be blank !" |
| V-003 | SCRN1 | Process Month | Must be a valid YYYYMM month | "Process month must be in YYYYMM format." |
| V-004 | SCRN1 | Process Month | Must be <= current system month | "Process month must be <= system month." |
| V-005 | SCRN1 | Download selections | At least one of the four downloads marked "X" | "At least one options must be selected." |
| V-006 | SCRN1 | Run at Date | Valid calendar date; not before current date | "Invalid Run at Date entered." / "Run at Date cannot be before Current Date." |
| V-007 | SCRN1 | Run at Time | Valid HHMMSS; if run date is today, must be after now | "Run at Time can only be 0 if the Run at Date is blank." / "Invalid Run at Time entered." |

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
Read-only for this module.

| Business Field Name | Description |
|---|---|
| Internal User Number | Resolved from the logged-in IBM i user id; zero if not found |

### Employee Master (email check only)

**Purpose:** The user's email address is checked via the SGM670 utility (which reads the
employee master). No direct read of the employee master is performed by STC801. The specific
file behind SGM670 is documented in the SGM670 source.

### Medical Reimbursement Download Source Data (batch only)

**Purpose:** The data behind the four downloads is read by the sub-batch programs
(STC811JQ/STC814JQ/STC815JQ/STC816JQ), which are not staged. The specific source files are
**Unable to determine from source code.**

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM670 | Check whether the logged-in user has an email address | Available (staged) |
| STC801JQ | Batch dispatcher (submitted by STC801CL) | Available (staged) |
| STC811JQ | Benefit List 1 download (called by STC801JQ) | Not found (not staged) |
| STC814JQ | Benefit List 2 download (called by STC801JQ) | Not found (not staged) |
| STC815JQ | Deletion List download (called by STC801JQ) | Not found (not staged) |
| STC816JQ | Changes List download (called by STC801JQ) | Not found (not staged) |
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
| Entry gate | None inside the module -- STC801CL does NOT call SGM580 |
| Access control | Relies on the calling menu option and IBM i object authority (see BR-012) |
| Email-address requirement | The user must have an email address (SGM670) to run this module |
| Record locking | Not applicable -- no medical data file is opened by the interactive program |
| Batch submission | STC801JQ runs as a separate background job on a job queue from option 8228 |

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 13 elements, 60 characters
each). Only the first 9 are defined.

| ID | Message Text | When Shown |
|---|---|---|
| ERR,1 | "Process month must not be blank !" | Process month is blank on Cmd07 |
| ERR,2 | "Process month must be in YYYYMM format." | Process month fails SGM525 date validation |
| ERR,3 | "Process month must be <= system month." | Process month is in the future |
| ERR,4 | "Invalid Run at Date entered." | Run at Date fails IDATE / DAT506 validation |
| ERR,5 | "Run at Date cannot be before Current Date." | Run at Date is in the past |
| ERR,6 | "Run at Time can only be 0 if the Run at Date is blank." | Run at Date entered but Run at Time is zero |
| ERR,7 | "Invalid Run at Time entered." | Run at Time out of range, or same-day time already passed |
| ERR,8 | "At least one options must be selected." | No download marked on Cmd07 |
| ERR,9 | "You do not have email address in employee master." | SGM670 reports the user has no email address |

> **Note:** ERR,8 contains a grammatical quirk ("one options" should read "one option").
> This is preserved verbatim as it appears in the source code and in the running system.

All messages are shown in the error field on SCRN1 (row 21).

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| Sub-batch programs not staged | STC811JQ, STC814JQ, STC815JQ and STC816JQ (the programs that actually build the four downloads and read the medical data) were not staged. Their outputs, destinations, data sources, and logic are Unable to determine from source code. | BR-010 |
| No in-module authority check | STC801CL does not call SGM580. Access depends on the menu and object authority. | BR-012 |
| Email dependency | If a user's email address is missing from the employee master, they cannot run the module at all -- even to view selections. | BR-001 |
| Job queue depends on option 8228 | If system option 8228 is not configured to a valid job queue, the submission may target the default queue. | BR-011 |
| Date handling via shared utilities | Month, date, and time validation depend on several shared date utilities. Migration must preserve all of them. | BR-004, BR-007, BR-008 |
| Undefined error messages | ERR,10-13 are declared but blank/unused. | Section 10 |

---

## 12. Considerations for Modernisation

1. **Stage or re-scope the sub-batch jobs.** STC811JQ/STC814JQ/STC815JQ/STC816JQ are the
   heart of this module and are not available in this batch. They must be located and
   documented before the module can be fully migrated.

2. **Add an explicit authority gate.** Consider a School User / role check in the controller
   so access is enforced at the module level.

3. **Relax or surface the email requirement.** Refusing the whole module when no email is
   present is blunt; consider allowing the selection to be reviewed and only blocking the
   email delivery step.

4. **Make the job queue explicit.** Surface the target queue rather than a hidden option
   value (8228).

5. **Replace shared date utilities with native date types.** The heavy use of DAT505/506/507/
   508, SGM525, IDATE, DATCHG and DATGET can be replaced by built-in date functions.

6. **Fix the grammatical error in ERR,8.** Change "At least one options must be selected."
   to "At least one option must be selected."

---

*End of STC801 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC801_Download_Medical_Reimbursement_Records\STC801FM.dspf*
*Business rules traced to local source: STC801.RPG, STC801CL.CLP, STC801JQ.CLP*
*Document standard: Business View v2 | December 2026*
