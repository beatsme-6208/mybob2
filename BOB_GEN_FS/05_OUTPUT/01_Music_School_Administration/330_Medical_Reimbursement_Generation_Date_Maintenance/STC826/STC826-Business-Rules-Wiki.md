# Medical Reimbursement Generation Date Maintenance
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the rules, constraints, and behaviour of the Medical
Reimbursement Generation Date Maintenance module (STC826) in plain business language. It
is intended for business stakeholders, system analysts, testers, and anyone planning
migration or modernisation work.

All rules are traced directly to source code. Statements marked "Unable to determine from
source code" indicate areas where the source does not provide sufficient evidence to make
a definitive claim.

This module maintains the monthly "medical reimbursement generation table": one record
per generation month that controls when the teacher medical reimbursement batch runs,
which teachers' entitlement period it covers, which months of teaching hours are
computed, and which quit-date cutoff applies. It can ADD, CHANGE, and DELETE records and
writes an audit log entry for every change.

**DDS screen references:** SCRN1 (generation month search / browse), SCRN2 (record
detail maintenance) -- confirmed from local read of STC826FM.

No controller (CL) program exists for STC826 in the staged source; the RPG program and
its display file are the only staged artefacts.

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

The Medical Reimbursement Generation Date Maintenance module maintains the generation
table that drives the teacher medical reimbursement batch. For each generation month the
table holds:

- the generation month (year-month) and the generation day within it -- together they fix
  the run date of the reimbursement batch;
- the entitlement From/To dates -- the teachers' medical entitlement period covered by
  that batch;
- the teaching hours From/To months -- the months of teaching hours computed for the
  batch;
- a quit-date cutoff -- teachers whose quit date is on or before this date are excluded
  from the generation batch (stated on the screen itself).

The module is a single record-at-a-time maintenance program: one screen to find or browse
a generation month (SCRN1), one detail screen to add/change/delete the record (SCRN2).
Every add, change, and delete is written to the shared change log with before/after
images and the user's identity.

| Property | Value |
|---|---|
| Module Name | Medical Reimbursement Generation Date Maintenance |
| Primary Program | STC826 |
| Controller | None -- no CLP wrapper; called directly from the menu/job (see section 2) |
| Screen File | STC826FM |
| DDS Record Formats | SCRN1 (search/browse), SCRN2 (detail maintenance) |
| Primary Database File | STCMRT -- Medical Reimbursement Generation Table (keyed by generation year-month) |
| Related Files | SGMTRD (teacher payroll/royalty processing dates), SCHUSR (school user master), MENUPRF (user preference), MENUCTL (screen header), CHGLOG (change log, written via CHG001) |
| Business Area | Music School Administration -- Teacher Medical Reimbursement |
| Write Capability | Yes -- ADD / UPDATE / DELETE on STCMRT; log writes to CHGLOG via CHG001 |

---

## 2. How to Access This Module

No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority. The program accepts one entry parameter (a
5-digit numeric inner number) which is declared in the parameter list but never used
anywhere in the program body; the menu option number that launches STC826 is Unable to
determine from source code.

| Step | Action |
|---|---|
| 1 | Log in to the IBM i system with a valid user profile |
| 2 | Navigate to the menu that offers Medical Reimbursement Generation Date Maintenance (menu option Unable to determine from source code) |
| 3 | Select the option; STC826 opens directly on SCRN1 (generation month screen) with no intermediate access check visible in the staged source |
| 4 | Enter or browse a generation month, or press Cmd09 to add a new record |

---

## 3. User Stories

### US-001: Schedule a New Generation Month

**As a** payroll administration user,
**I want to** add a new generation month with its run date, entitlement period, teaching
hours months, and quit-date cutoff,
**so that** the medical reimbursement batch for that month can run with correct
parameters.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011

---

### US-002: Amend an Existing Generation Record

**As a** payroll administration user,
**I want to** correct the parameters of an existing generation month,
**so that** the batch runs with the right entitlement and teaching-hours windows.

**Business Rules Covered:** BR-003, BR-004, BR-006 to BR-011, BR-013

---

### US-003: Protect Past Generation Months

**As a** payroll administration user,
**I want to** be sure that months that have already passed cannot be amended,
**so that** completed reimbursement runs are never disturbed.

**Business Rules Covered:** BR-012

---

### US-004: Delete a Mistaken Future Generation Record

**As a** payroll administration user,
**I want to** delete a generation record for a future month that was created in error,
**so that** it does not trigger an unwanted batch run.

**Business Rules Covered:** BR-014

---

### US-005: Find an Existing Generation Month

**As a** payroll administration user,
**I want to** type a generation month, browse forward/backward through the existing
months, or use the search enquiry,
**so that** I can reach the record I need quickly.

**Business Rules Covered:** BR-003, BR-004, BR-017, BR-018

---

### US-006: Leave a Trace of Every Change

**As a** payroll administration user / auditor,
**I want to** have every add, change, and delete recorded with before/after values and
the user's identity,
**so that** I can reconstruct how a generation month's parameters evolved.

**Business Rules Covered:** BR-015, BR-016

Full stories with acceptance criteria are in `STC826-User-Stories.md`.

---

## 4. Business Rules

### BR-001: No Controller Program -- Direct Menu/Job Call

**Rule:** No CLP wrapper -- called directly from the menu/job; authorisation enforced by
the calling menu and IBM i object authority.

**Detail:** The staged source contains only STC826.RPG and STC826FM.DSPF; there is no
STC826CL. The program accepts a single numeric entry parameter (inner number, 5 digits)
that is never referenced in the program body. There is no School User (SGM580/GETUSR)
access check anywhere in the program.

Source: absence of any CLP in 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\; STC826 *ENTRY PLIST (PARM INNUMA 50, never used).

---

### BR-002: The Acting User Is Resolved From the User Preference Register

**Rule:** At start the program looks up the current IBM i user profile in the User
Preference register and stores the corresponding school user number (0 when the profile
is not found). This number is written into the audit fields of every record the user
saves.

Source: STC826 initialisation: CHAIN MENUPRF by USERID; N97 -> INUSR# = MENUSR, else INUSR# = 0; on save SMTUID/SMTCID = INUSR#.

---

### BR-003: The Generation Month Is Mandatory and Must Be a Valid Year-Month

**Rule:** On SCRN1 the generation month (YYYYMM) cannot be blank, must form a valid
calendar month (checked as the first day of that month through the shared date utilities),
and must fall within the acceptable year range enforced by the shared year-range check.

**Business Impact:**
- Fail (blank): "Generate month must be entered."
- Fail (format): "Generate month must be in YYYYMM format."
- Fail (year range): the utility's own message is placed on the message line.

Source: STC826 SCR01 validation: WMTPYM=0 -> ERR,1; month built as YYYYMM01, SGM525 -> ERR,2; DAT506 -> utility message.

---

### BR-004: An Existing Record Is Required to Open Detail From SCRN1

**Rule:** Pressing Enter on SCRN1 with a generation month opens the detail screen only if
a record exists for that month. A month without a record is rejected.

**Business Impact:**
- Fail: "Reimbursement generate rec does not exist.Pls check." (verbatim) is shown and the user stays on SCRN1.
- Pass: the detail screen (SCRN2) opens with the record loaded in change mode.

Source: STC826 SCR01: CHAIN STCMRT by WMTPYM, indicator 99 -> ERR,6; GETREC: CHAIN STCMRT, N99 -> load fields, SETOF 51.

---

### BR-005: New Records May Only Be Created For The Current Or A Future Month

**Rule:** In add mode (Cmd09), the generation month must be greater than or equal to the
current system year-month, and no record may already exist for it.

**Business Impact:**
- Fail (past month): "Generate month must be >= System month."
- Fail (duplicate): "Generate rec already exist.Pls check." (verbatim)

Source: STC826 SCR02 add-mode block (IN51): WMTPYM < WSYSYM -> ERR,21; CHAIN STCMRT, N97 -> ERR,5.

---

### BR-006: The Generation Date (Month + Day) Must Be In The Future And After The Payroll Process Date

**Rule:** The generation day is mandatory and must form a valid calendar date inside the
generation month. The resulting generation date must be strictly later than the system
date. In addition, if a payroll processing date is defined for that generation month in
the Teacher Payroll Processing Dates table, the generation date must also be strictly
later than that payroll process date (satellite teaching hours are only computed after
the teacher payroll process date, per the source comment).

**Business Impact:**
- Fail (blank day): "Day number must be entered."
- Fail (invalid day in month): "Day number must within the generate month." (verbatim)
- Fail (not after today): "Generate date  must be >  System date." (verbatim, double space)
- Fail (not after payroll date): "Generation date must be > Teacher payroll process date."

Source: STC826 SCR02: WMTPDY=0 -> ERR,3; YYYYMMDD + SGM525 -> ERR,4; XMTDAT <= WSYSDT -> ERR,22; CHAIN SGMTRD by WMTPYM -> WPDATE = payroll month*100 + payroll day (0 when no record); XMTDAT <= WPDATE -> ERR,25.

---

### BR-007: The Entitlement Start Date Must Be In A Month After The Generation Month

**Rule:** The entitlement From date is mandatory and must be a valid calendar date. Its
year-month must be strictly greater than the generation month.

**Business Impact:**
- Fail (blank): "Entitlement Start Date must be entered."
- Fail (format): "Entitlement Start Date must be valid date."
- Fail (month): "Entitlement Start Date month must be > Generation month."

Source: STC826 SCR02: VMTESD=0 -> ERR,8; SGM525 -> ERR,9; (start date / 100) <= WMTPYM -> ERR,23.

---

### BR-008: The Entitlement End Date Must Be A Valid Date Not Before The Start

**Rule:** The entitlement To date is mandatory, must be a valid calendar date, and must
be on or after the entitlement From date. No upper bound is imposed.

**Business Impact:**
- Fail (blank): "Entitlement End Date must be entered."
- Fail (format): "Entitlement End Date must be valid date."
- Fail (order): "Entitlement End Date must be > Start Date."

Source: STC826 SCR02: VMTEED=0 -> ERR,10; SGM525 -> ERR,11; end < start -> ERR,12.

---

### BR-009: The Teaching Hours Start Month Is Mandatory and Must Be a Valid Year-Month

**Rule:** The teaching-hours From month (YYYYMM) is mandatory, must form a valid calendar
month, and must fall within the acceptable year range.

**Business Impact:**
- Fail (blank): "Teacher teaching hours start month must be entered." (leading space in source)
- Fail (format): "Teacher teaching hours start month must be in YYYYMM format."

Source: STC826 SCR02: WMTHSM=0 -> ERR,13; month built as YYYYMM01, SGM525 -> ERR,14; DAT506 -> utility message.

---

### BR-010: The Teaching Hours End Month Must Be After The Start And Not After The Generation Month

**Rule:** The teaching-hours To month (YYYYMM) is mandatory, must form a valid calendar
month within the acceptable year range, must be after the teaching-hours start month, and
must not be later than the generation month.

**Business Impact:**
- Fail (blank): "Teacher teaching hours end month must be entered."
- Fail (format): "Teacher teaching hours end month must be in YYYYMM format."
- Fail (order): "Teacher teaching hours end month must be > Start month."
- Fail (range): "Teaching hours end month must be <= Generation month."

Source: STC826 SCR02: WMTHEM=0 -> ERR,15; SGM525 -> ERR,16; DAT506 -> utility message; end < start -> ERR,17; end > WMTPYM -> ERR,24.

---

### BR-011: The Quit Date Cutoff Must Be A Valid Date Not Later Than The Teaching Hours Start

**Rule:** The quit-date cutoff (DDMMYYYY) is mandatory and must be a valid calendar date.
Its year-month must be on or before the teaching-hours start month. Business meaning
(stated on the screen): teachers whose quit date is on or before the cutoff date are not
included in the generation batch.

**Business Impact:**
- Fail (blank): "Teacher quit date cutoff date must be entered."
- Fail (format): "Teacher quit date cutoff date must be valid date."
- Fail (range): "Quit date cutoff month must be <= Teaching hours start month."

Source: STC826 SCR02: VMTCTD=0 -> ERR,18; SGM525 -> ERR,19; (cutoff / 100) > WMTHSM -> ERR,20; SCRN2 on-screen note rows 13-14 (verbatim: "Note: Teachers whose quit date on/before cutoff date will not be include in the generation batch" -- sic).

---

### BR-012: Strictly Past Generation Months Are Locked Read-Only

**Rule:** When a record's generation month is earlier than the current system month, the
record opens in "no change allowed" mode: all editable fields are displayed protected,
the delete key is hidden, and any value the user enters is silently discarded -- the
program returns to the screen without saving.

**Detail:** The lock test is strict: a record for the current month is still editable and
updatable, but cannot be deleted (see BR-014).

Source: STC826 GETREC: SMTPYM < WSYSYM -> SETON 52; SCR02: IN52 GOTO SCR02 before any save; SCRN2 field attributes (52 PR on all fields); CF24 and field display conditions on indicators 51/52.

---

### BR-013: Changes Are Saved Unconditionally (No Change Detection)

**Rule:** In change mode, pressing Enter after successful validation always updates the
record -- even if nothing was changed -- refreshes the last-updated audit fields to the
current date/time/user, and writes a change log entry with before/after images.

Source: STC826 SCR02: N51N99N52 -> copy W to S fields, SMTUDT = system date, SMTUTI = time, SMTUID = user number, UPDATR STCMRT, log '*CHG  '.

---

### BR-014: Deletion Is Allowed Only For Strictly Future Months

**Rule:** Cmd24 (Delete) removes the record only when its generation month is strictly
later than the current system month. Attempts to delete a current-month or past-month
record are silently ignored (no message, no confirmation prompt). On success the message
"Medical Reimbursement rec deleted successfully." (a positive message) is displayed on
the message line and the user returns to SCRN1.

Source: STC826 SCR02 KY branch: CHAIN STCMRT; N99 DO: IF SMTPYM > WSYSYM ... DELET STCMRT ... ERR,7 ... ENDIF; GOTO SCR01; ENDDO.

---

### BR-015: Every Add, Change, and Delete Is Audit-Logged

**Rule:** Each successful add, change, or delete writes one record to the shared change
log (file CHGLOG) through the CHG001 utility. The log entry carries: the target file
name ('STCMRT'), the generation month as the log key, the program name ('STC826'), an
operation code ('*ADD  ', '*CHG  ' or '*DEL  '), and before/after images of the five
maintainable values (generation day, entitlement From, entitlement To, teaching hours
From, teaching hours To, quit-date cutoff -- concatenated as one 38-character value
string).

**Detail:** For ADD, the "before" image holds the new record's values and the "after"
image is blank (the program builds the image from the just-written record). For CHANGE,
the before image is captured before the update and the after image after. For DELETE,
the before image holds the deleted record and the after image is blank.

Source: STC826 subroutines PRPLOG (builds the value image from SMT fields) and WRTLOG (MOVEL 'STCMRT  ' LOGFIL; SMTPYM LOGKEY; 'STC826' LOGPGM; WLGFLD; CALL CHG001).

---

### BR-016: Audit Identity And Timestamps Come From The Resolved User And The System Clock

**Rule:** New records carry creation date/time and created-by; every save (add or change)
sets last-updated date/time and last-updated-by from the resolved school user number and
the system date/time. The last-updated user name displayed on the screen is resolved
from the school user master.

Source: STC826 save blocks: SMTCDT = WSYSDT, SMTCTI = TTIME, SMTCID = INUSR# (add); SMTUDT = WSYSDT, SMTUTI = TTIME, SMTUID = INUSR# (all saves); GETREC: CHAIN SCHUSR by WMTUID -> WMTUIT = SCHNAM.

---

### BR-017: Existing Months Can Be Browsed Forward and Backward on SCRN1

**Rule:** On SCRN1 the Roll-Up key steps to the next existing generation month and the
Roll-Back key steps to the previous one (wrapping from the end back to the first record).
The browsed month is placed in the Generation Month entry field and the search screen is
redisplayed; the user then presses Enter to open the detail.

Source: STC826 SCR01: indicator 88 (READ / reposition + READE) and indicator 89 (READP / SETGT *HIVAL + READP) branches, both ending WMTPYM = SMTPYM; GOTO SCR01; SCRN1 key definitions ROLLUP(88), ROLLDOWN(89 'roll backward').

---

### BR-018: Cmd03 Opens the Generation Table Search Enquiry

**Rule:** Cmd03 calls the companion enquiry program (STC827 -- Medical Reimbursement
Table Enquiry). If the user selects a month there, it is loaded into the Generation
Month field and the program jumps directly to the detail screen (GETREC) for that month;
if nothing is selected, control simply returns to SCRN1.

Source: STC826 SCR01 KC branch: CALL STC827 PARM ZMTPYM; if ZMTPYM <> 0 -> WMTPYM = ZMTPYM, GOTO GETREC.

---

### BR-019: The "To Email Address" Field Is Deactivated (Commented Out)

**Rule:** Both the program and the screen definition contain a commented-out
"email address" field (WMTEML/SMTEML) with a 18/04/17 change stamp. The field no longer
appears on screen and is no longer read or saved; if a physical field still exists on the
table it is neither displayed nor maintained by this program.

Source: STC826 lines 194, 564, 610 commented (`18047C**** MOVEL SMTEML/WMTEML`); STC826FM SCRN2 lines 153-161 commented (A* lines: 'To Email Address :' label and WMTEML 80A B 15 1 with indicator 28).

---

### BR-020: Dates And Months Are Stored as Packed Numeric and Displayed as DDMMYYYY

**Rule:** All dates (YYYYMMDD) and year-months (YYYYMM) are stored as packed numeric
values and converted to day-month-year display text by the shared date conversion
utility before display, and converted back before save.

Source: STC826 repeated CALL DAT507 (YMD->DMY for display fields VMTESD/VMTEED/VMTCTD/VMTUDT; DMY->YMD into WMTESD/WMTEED/WMTCTD before save).

---

## 5. Process Flow

1. The user selects the module from the menu; STC826 starts directly (no CLP) on SCRN1.
   The program resolves the school user number, loads the screen header, and gets the
   system date (display + year-month + date values used in validation).
2. On SCRN1 the user can:
   - **Cmd01 (Return):** exit the module.
   - **Cmd03 (Search Generate YM):** open the STC827 enquiry; a selected month loads the
     detail screen directly.
   - **Cmd09 (Add rec):** open SCRN2 in add mode with a blank record.
   - **Roll-Up / Roll-Back:** browse to the next / previous existing generation month
     (the month is placed in the entry field).
   - **Enter:** validate the month (present, valid YYYYMM, year range) and that a record
     exists; on success the detail screen (SCRN2) opens in change mode -- read-only when
     the month is strictly in the past.
   - **Cmd07 (Accept):** re-displays SCRN1 (clears the message line).
3. On SCRN2 the fields are, in order: Generation Yr/Mth (locked in change mode),
   Generation Day, Entitlement From/To, Teaching Hrs From/To (YYYYMM), Quit Date Cutoff,
   and the audit block (Last Updated By/Date/Time) shown for existing records.
4. On Enter the validation chain runs in this order: generation month (add mode only:
   >= system month, not duplicate), generation day (present, valid day in month, after
   system date, after payroll process date), entitlement From (present, valid, month
   after generation month), entitlement To (present, valid, >= From), teaching hours
   From (present, valid, year range), teaching hours To (present, valid, year range,
   after From, <= generation month), quit-date cutoff (present, valid, month on or
   before teaching hours From). Any failure displays the matching message on row 21 and
   returns to the screen.
5. In change mode for a past month, the save is skipped entirely (BR-012).
6. On success: add mode writes a new record (creation audit fields set) and logs
   '*ADD  '; change mode updates the record (last-updated audit fields refreshed) and
   logs '*CHG  '. The program returns to SCRN1.
7. Cmd24 (Delete, available only for current/future-month records in change mode): if
   the month is strictly in the future the record is deleted and logged '*DEL  ' and
   "Medical Reimbursement rec deleted successfully." is shown; otherwise nothing
   happens and the program returns to SCRN1.

### Figure Placeholder and Source

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu: Medical Reimbursement Generation Date Maintenance] --> B[STC826 starts directly, no CLP]
    B --> C[Resolve school user number; load header; get system date]
    C --> D[SCRN1: generation month screen]
    D --> E{Key}
    E -- Cmd01 --> F[Exit]
    E -- Cmd03 --> G[Search enquiry STC827]
    G -- month selected --> K
    G -- nothing --> D
    E -- Cmd09 --> H[SCRN2 in add mode, blank record]
    E -- Roll-Up or Roll-Back --> I[Browse to next or previous month]
    I --> D
    E -- Enter --> J{Month valid and record exists}
    J -- no --> L[Error message on row 20]
    L --> D
    J -- yes --> K[SCRN2 in change mode; read-only if past month]
    H --> M{Save validation chain}
    K --> M
    M -- fail --> N[Error message on row 21, stay on SCRN2]
    N --> M
    M -- fail in read-only past month --> O[Edits silently discarded, re-display SCRN2]
    O --> M
    M -- pass add --> P[Write new record; log ADD]
    M -- pass change --> Q[Update record; refresh audit; log CHG]
    P --> D
    Q --> D
    K --> R{Cmd24 Delete}
    R -- month strictly future --> S[Delete record; log DEL; success message]
    S --> D
    R -- month current or past --> T[Silently ignored]
    T --> D
```

---

## 6. Validation Rules

All SCR02 failures display the message in the ERROR field (SCRN2 row 21) and return to
SCRN2. SCR01 failures display in the ERROR field (SCRN1 row 20) and return to SCRN1.

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Generation Month (Enter) | Must not be blank | "Generate month must be entered." |
| V-002 | SCRN1 | Generation Month (Enter) | Must form a valid YYYYMM month | "Generate month must be in YYYYMM format." |
| V-003 | SCRN1 | Generation Month (Enter) | Must be within the acceptable year range (DAT506) | Utility message on the message line |
| V-004 | SCRN1 | Generation Month (Enter) | A record must exist for the month | "Reimbursement generate rec does not exist.Pls check." |
| V-005 | SCRN2 (add) | Generation Yr/Mth (Enter) | Must be >= the system year-month | "Generate month must be >= System month." |
| V-006 | SCRN2 (add) | Generation Yr/Mth (Enter) | No record may already exist | "Generate rec already exist.Pls check." |
| V-007 | SCRN2 | Generation Day (Enter) | Must not be blank | "Day number must be entered." |
| V-008 | SCRN2 | Generation Day (Enter) | Must be a valid day within the generation month | "Day number must within the generate month." |
| V-009 | SCRN2 | Generation Date (Enter) | Must be later than the system date | "Generate date  must be >  System date." |
| V-010 | SCRN2 | Generation Date (Enter) | If a payroll process date is defined for the generation month (SGMTRD), must be later than it | "Generation date must be > Teacher payroll process date." |
| V-011 | SCRN2 | Entitlement From (Enter) | Must not be blank | "Entitlement Start Date must be entered." |
| V-012 | SCRN2 | Entitlement From (Enter) | Must be a valid calendar date | "Entitlement Start Date must be valid date." |
| V-013 | SCRN2 | Entitlement From (Enter) | Its year-month must be after the generation month | "Entitlement Start Date month must be > Generation month." |
| V-014 | SCRN2 | Entitlement To (Enter) | Must not be blank | "Entitlement End Date must be entered." |
| V-015 | SCRN2 | Entitlement To (Enter) | Must be a valid calendar date | "Entitlement End Date must be valid date." |
| V-016 | SCRN2 | Entitlement To (Enter) | Must be on or after the From date | "Entitlement End Date must be > Start Date." |
| V-017 | SCRN2 | Teaching Hrs From (Enter) | Must not be blank | "Teacher teaching hours start month must be entered." |
| V-018 | SCRN2 | Teaching Hrs From (Enter) | Must be a valid YYYYMM month | "Teacher teaching hours start month must be in YYYYMM format." |
| V-019 | SCRN2 | Teaching Hrs From (Enter) | Must be within the acceptable year range (DAT506) | Utility message on the message line |
| V-020 | SCRN2 | Teaching Hrs To (Enter) | Must not be blank | "Teacher teaching hours end month must be entered." |
| V-021 | SCRN2 | Teaching Hrs To (Enter) | Must be a valid YYYYMM month | "Teacher teaching hours end month must be in YYYYMM format." |
| V-022 | SCRN2 | Teaching Hrs To (Enter) | Must be within the acceptable year range (DAT506) | Utility message on the message line |
| V-023 | SCRN2 | Teaching Hrs To (Enter) | Must be after the teaching-hours From month | "Teacher teaching hours end month must be > Start month." |
| V-024 | SCRN2 | Teaching Hrs To (Enter) | Must be on or before the generation month | "Teaching hours end month must be <= Generation month." |
| V-025 | SCRN2 | Quit Date Cutoff (Enter) | Must not be blank | "Teacher quit date cutoff date must be entered." |
| V-026 | SCRN2 | Quit Date Cutoff (Enter) | Must be a valid calendar date | "Teacher quit date cutoff date must be valid date." |
| V-027 | SCRN2 | Quit Date Cutoff (Enter) | Its year-month must be on or before the teaching-hours From month | "Quit date cutoff month must be <= Teaching hours start month." |

---

## 7. Data Entities

### Medical Reimbursement Generation Table (STCMRT)

**Purpose:** One record per generation month; the central data store of this module and
the parameter source for the medical reimbursement batch. The physical file definition
was not staged; field meanings are inferred from RPG and DDS usage.

| Business Field Name | Description | Rule |
|---|---|---|
| Generation Year-Month | YYYYMM; when the batch generation applies | File key; add requires >= system month; past months locked |
| Generation Day | Day of the month on which the batch runs | Together with the month must be a future date after the payroll process date |
| Entitlement Start Date | Start of the teachers' medical entitlement period (YYYYMMDD) | Month must be after the generation month |
| Entitlement End Date | End of the entitlement period (YYYYMMDD) | Must be on or after the start date |
| Teaching Hours Start Month | First month of teaching hours computed (YYYYMM) | Must be a valid month in the year range |
| Teaching Hours End Month | Last month of teaching hours computed (YYYYMM) | Must be after start and on or before the generation month |
| Quit Date Cutoff Date | Teachers quitting on/before this date are excluded (YYYYMMDD) | Month must be on or before the teaching-hours start month |
| Email Address (deactivated) | Was a "To Email Address" field; now commented out everywhere | Not displayed, not maintained (BR-019) |
| Last Updated Date / Time / By | Audit of the most recent save | Refreshed on every add and change |
| Created Date / Time / By | Audit of record creation | Set once, at add |

### Teacher Payroll Processing Dates (SGMTRD)

**Purpose:** One record per processing year-month holding the payroll processing day and
the royalty processing day. Used here to enforce that the generation date falls after the
payroll process date of the generation month.

| Business Field Name | Description |
|---|---|
| Processing Year-Month | YYYYMM; the lookup key for the generation month |
| Payroll Processing Day | 2-digit day; combined with the month to form the payroll process date |
| Royalty Processing Day | 2-digit day (not used by this module) |

### School User Master (SCHUSR)

**Purpose:** Register of school users (user number, user name, password, audit fields).
Chained on the last-updated user number to display the updater's name on SCRN2.

| Business Field Name | Description |
|---|---|
| User Number | 5-digit unique identifier; the chain key |
| User Name | 30-character name displayed beside the last-updated user number |

### Change Log (CHGLOG)

**Purpose:** Shared audit trail of data changes across the system. Written by this
module through the CHG001 utility with file name, key, program, operation code, and
before/after images. The physical file definition was not staged; its structure is
inferred from the CHG001 call parameters.

### User Preference (MENUPRF)

**Purpose:** Maps the IBM i user profile to the school user number used in the audit
fields.

### System Control (MENUCTL)

**Purpose:** Screen header/footer text (centred system name on both screens, screen
title line on rows 21/22).

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| STC827 | Medical Reimbursement Table Enquiry (Cmd03; returns a selected generation month) | Available (staged: STC827_Medical_Reimbursement_Gen_Date_Enquiry) |
| DAT508 | Retrieve current system date with century (screen date) | Available (staged) |
| DAT507 | Date format conversion (YMD to DMY and back) | Available (BIBASSRC/CTLSRC) |
| SGM525 | Calendar date validation (DDMMYYYY; returns 'Y' when invalid) | Available (BIBASSRC/SCSRC) |
| DAT506 | Year-range check with its own error message text | Available (staged) |
| CHG001 | Write change log record to CHGLOG | Available (BIBASSRC/CTLSRC per staged placeholder) |

### Database Files Used

| File | Library | Access Type | Notes |
|---|---|---|---|
| STCMRT | SCSRC | Update (keyed; WRITE/UPDAT/DELET) | Primary entity; keyed by generation year-month; DDS not staged |
| SGMTRD | SCSRC | Read (keyed chain) | Payroll process date check; staged DDS in _SUBPROGRAMS |
| SCHUSR | SCSRC | Read (keyed chain) | Last-updated user name; staged DDS available |
| MENUPRF | SCSRC | Read (keyed chain) | School user number resolution |
| MENUCTL | CTLSRC | Read (key 1) | Screen header text |
| CHGLOG | -- | Written via CHG001 | Audit log; DDS not staged |

---

## 9. Security and Authorization

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged source -- no CLP wrapper, no SGM580/GETUSR call; authorisation enforced by the calling menu and IBM i object authority |
| Row/record-level access | None -- any user who reaches the program can view any generation month |
| Write protection | Application-level only: past months locked read-only (BR-012); delete limited to strictly future months (BR-014) |
| Auditing | Full -- every add/change/delete logged to CHGLOG with user number, date, time, operation code, and before/after images (BR-015/BR-016) |
| Identity | IBM i profile resolved to a school user number via MENUPRF; 0 when the profile is not found (audit fields would carry 0) |

**Business risk:** because there is no program-level access check, protection of this
maintenance function depends entirely on the calling menu's authorisation and on IBM i
object authority over STC826 and STCMRT.

---

## 10. Error Messages

All error messages are stored in a compile-time array (ERR, 30 elements, 60 characters
each). All 25 defined messages are used.

| ID | Message Text | When Shown | Screen |
|---|---|---|---|
| ERR,1 | "Generate month must be entered." | Generation month blank on Enter | SCRN1 / SCRN2 (add) |
| ERR,2 | "Generate month must be in YYYYMM format." | Generation month fails calendar-month validation | SCRN1 / SCRN2 (add) |
| ERR,3 | "Day number must be entered." | Generation Day blank on Enter | SCRN2 |
| ERR,4 | "Day number must within the generate month." | Generation Day not a valid day of the month | SCRN2 |
| ERR,5 | "Generate rec already exist.Pls check." | Adding a month that already has a record | SCRN2 (add) |
| ERR,6 | "Reimbursement generate rec does not exist.Pls check." | Enter on SCRN1 with a month that has no record | SCRN1 |
| ERR,7 | "Medical Reimbursement rec deleted successfully." | Successful delete (positive message on the message line) | SCRN2 |
| ERR,8 | "Entitlement Start Date must be entered." | Entitlement From blank | SCRN2 |
| ERR,9 | "Entitlement Start Date must be valid date." | Entitlement From fails calendar validation | SCRN2 |
| ERR,10 | "Entitlement End Date must be entered." | Entitlement To blank | SCRN2 |
| ERR,11 | "Entitlement End Date must be valid date." | Entitlement To fails calendar validation | SCRN2 |
| ERR,12 | "Entitlement End Date must be > Start Date." | Entitlement To earlier than From | SCRN2 |
| ERR,13 | "Teacher teaching hours start month must be entered." | Teaching Hrs From blank (leading space in source) | SCRN2 |
| ERR,14 | "Teacher teaching hours start month must be in YYYYMM format." | Teaching Hrs From fails validation | SCRN2 |
| ERR,15 | "Teacher teaching hours end month must be entered." | Teaching Hrs To blank | SCRN2 |
| ERR,16 | "Teacher teaching hours end month must be in YYYYMM format." | Teaching Hrs To fails validation | SCRN2 |
| ERR,17 | "Teacher teaching hours end month must be > Start month." | Teaching Hrs To not after From | SCRN2 |
| ERR,18 | "Teacher quit date cutoff date must be entered." | Quit Date Cutoff blank | SCRN2 |
| ERR,19 | "Teacher quit date cutoff date must be valid date." | Quit Date Cutoff fails validation | SCRN2 |
| ERR,20 | "Quit date cutoff month must be <= Teaching hours start month." | Cutoff month after teaching-hours From month | SCRN2 |
| ERR,21 | "Generate month must be >= System month." | Adding a past generation month | SCRN2 (add) |
| ERR,22 | "Generate date  must be >  System date." | Generation date not after today (double spaces in source, verbatim) | SCRN2 |
| ERR,23 | "Entitlement Start Date month must be > Generation month." | Entitlement From month on or before generation month | SCRN2 |
| ERR,24 | "Teaching hours end month must be <= Generation month." | Teaching Hrs To after generation month | SCRN2 |
| ERR,25 | "Generation date must be > Teacher payroll process date." | Generation date not after the SGMTRD payroll process date | SCRN2 |

> **Note:** several messages contain verbatim source typos and spacing irregularities
> ("Pls check.", "must within", "Generate date  must be >  System date.", leading
> spaces on ERR,13/14/18-24). They are preserved exactly as they appear in the source.

---

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rule |
|---|---|---|
| No program-level access control | There is no CLP and no School User check; anyone who can invoke STC826 can maintain the generation table (subject to menu/object authority only). | BR-001 |
| STCMRT DDS not staged | Field list, key, and any field-level constraints are inferred from RPG/DSPF usage; the status of the physical SMTEML field on the table cannot be confirmed. | BR-019, all |
| CHGLOG DDS not staged | The change log structure is inferred from the CHG001 call parameters only. | BR-015 |
| Silent no-ops | Deleting a current/past month and saving edits on a locked past month do nothing and say nothing; users may believe a delete succeeded. | BR-012, BR-014 |
| No confirmation prompt before delete | Cmd24 deletes immediately once the month test passes. | BR-014 |
| Unconditional updates | Every Enter in change mode rewrites the record and a '*CHG' log entry even when nothing changed; audit history can accumulate noise. | BR-013 |
| ADD log image convention | For adds, the before image holds the new values and the after image is blank (inverted compared to the change convention); log analysis must treat '*ADD' accordingly. | BR-015 |
| Unresolved user yields audit 0 | If the IBM i profile is not in MENUPRF, audit fields are written with user number 0. | BR-002, BR-016 |
| Entitlement end date unbounded | No rule ties the entitlement end date to the generation month or the teaching-hours window; only the From date is anchored. | BR-008 |
| Payroll date check only when SGMTRD record exists | If no payroll processing record exists for the generation month, the generation date is only checked against today. | BR-006 |
| TBLBYR external reference not staged | The display file references *LIBL/TBLBYR (an external description file); it is not staged and no field in the staged DDS explicitly uses it. | -- |
| Menu entry unknown | The menu option that launches STC826 is Unable to determine from source code. | BR-001 |

---

## 12. Considerations for Modernisation

1. **Add a real access check.** Introduce a controller (or in-program) School User
   authority check consistent with the rest of the system; today protection depends
   purely on menu and object authority.

2. **Make deletes safe.** Add a confirmation prompt, and give explicit feedback when a
   delete is refused (current/past month) instead of silently ignoring it.

3. **Lock the current month deliberately.** Today the current month is editable but not
   deletable, while past months are locked. Confirm with the business whether the current
   month should also be locked once the batch has run.

4. **Add change detection.** Write the record and the log entry only when a value
   actually changed, to keep the audit trail meaningful.

5. **Normalise the audit log convention.** Decide on a single before/after image
   convention for add/change/delete and document it.

6. **Clean up message text.** Fix the typos and spacing in the error messages
   ("Pls check.", "must within", double spaces, leading spaces).

7. **Anchor the entitlement end date.** Consider a business rule that the entitlement
   end date must relate to the generation month, mirroring the start-date rule.

8. **Replace shared date utilities** (DAT506, DAT507, DAT508, SGM525) with native date
   handling in the target platform.

---

*End of STC826 Business Rules Wiki (Business View v2.0)*
*Screen references confirmed from local read of 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826FM.DSPF*
*Business rules traced to local source: STC826.RPG (704 lines); interfaces traced to staged STC827, SGMTRD, SCHUSR, MENUPRF, MENUCTL, CHG001 (placeholder), DAT506, DAT508, SGM525*
*Document standard: Business View v2 | December 2026*
