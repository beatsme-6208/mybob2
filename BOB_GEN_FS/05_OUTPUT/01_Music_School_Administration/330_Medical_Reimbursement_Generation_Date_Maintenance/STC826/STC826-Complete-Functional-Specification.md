# STC826 -- Medical Reimbursement Generation Date Maintenance
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File Name | Status | Mermaid Source |
|---|---|---|---|
| Figure 1 -- Process Flow | `diagrams/fig1_process_flow.jpg` | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | `diagrams/fig2_component_graph.jpg` | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | `diagrams/fig3_call_hierarchy.jpg` | to be rendered separately | Section 19 |
| Figure 4 -- ERD | `diagrams/fig4_erd.jpg` | to be rendered separately | Section 12.7 |

---

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Lines | Staged Path |
|---|---|---|---|
| STC826.RPG | OPM RPG main program | 704 | 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826.RPG |
| STC826FM.DSPF | Display file (SCRN1 / SCRN2) | 184 | 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826FM.DSPF |

There is no controller (CL) program for STC826 in the staged source. Supporting staged
sources consulted: STC827 (companion enquiry), SGMTRD.pf, SCHUSR.pf, MENUPRF.pf
(physical/logical file definitions), CHG001 (staged placeholder, identified as
BIBASSRC/CTLSRC), DAT506, DAT508 (sub-program inventory), SGM525.

### 1.2 Scope

This document is the functional specification and logical design for the Medical
Reimbursement Generation Date Maintenance module (STC826), a green-screen maintenance
program in the Music School Administration system. It maintains the monthly medical
reimbursement generation table: one record per generation month holding the batch run
date (month + day), the teachers' entitlement period, the teaching-hours month window,
and the quit-date cutoff used to exclude teachers from the generation batch.

The module is a write-capable maintenance program: it ADDs, UPDATEs, and DELETEs records
on STCMRT and writes an audit log entry (via CHG001 to CHGLOG) for every operation. It
consists of a 704-line OPM RPG program driving one display file with two record formats
(SCRN1 search/browse, SCRN2 detail maintenance).

Out of scope: the companion enquiry program STC827 (documented only as far as its
interface allows), the medical reimbursement batch program that consumes this table
(not in staged source), and the change log reader/report programs.

---

## 2. Program Overview

### 2.1 Controller

None. No CLP wrapper -- called directly from the menu/job; authorisation enforced by the
calling menu and IBM i object authority. The program's single entry parameter (a 5-digit
numeric inner number) is declared but never referenced in the program body.

### 2.2 STC826.RPG (OPM RPG Main Program, 704 lines)

Entry parameters:

| Parameter | Size | Meaning |
|---|---|---|
| INNUMA | Numeric 5,0 | Inner number passed by the caller; declared but never used in the program body |

File open (F-specs):

| File | Access | Key | Purpose |
|---|---|---|---|
| STC826FM | Workstation (CF E) | -- | Display file (SCRN1/SCRN2) |
| MENUCTL | Disk (IF E) | key 1 | Screen header/footer text |
| MENUPRF | Disk, keyed (K) | user profile | School user number for audit |
| SCHUSR | Disk, keyed (K) | user number | Last-updated user name |
| SGMTRD | Disk, keyed (K) | processing year-month | Payroll process date check |
| STCMRT | Disk, update (UF), keyed (K), with A (commit) | generation year-month | Medical reimbursement generation table |

Program structure:

- Initialisation -- resolve school user number (MENUPRF), load header (MENUCTL), get the
  system date with century (DAT508), convert to YYYYMMDD and derive the system
  year-month (DAT507), read the time of day.
- SCR01 loop -- the search/browse screen: key dispatch (Cmd01 exit, Cmd03 search
  enquiry, Cmd09 add, Roll-Up/Roll-Back browse, Cmd07 re-display), month validation,
  existence check, then GETREC.
- GETREC block -- initialise SCRN2 variables, chain STCMRT, load the record into the
  display fields (with date conversion and user-name resolution), set add/change/
  no-change-allowed indicators, fall through to SCR02.
- SCR02 loop -- the detail maintenance screen: Cmd01 back, Cmd24 delete, the full
  validation chain, then add/update with audit and logging.
- INITS2 (subroutine) -- clear all working and file fields for the next screen pass.
- PRPLOG (subroutine) -- build the 38-character before/after value image from the file
  fields.
- WRTLOG (subroutine) -- assemble the log record (file, key, program, operation, before,
  after) and call CHG001.

Error messages: compile-time ERR array, 30 x 60 characters (25 defined, all 25 used).

### 2.3 STC826FM.DSPF (Display File, 184 lines)

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | Plain format, KEEP, BLINK, PRINT keyword | Generation month entry, browse keys, message line, command legend |
| SCRN2 | Plain format, KEEP, BLINK, PRINT keyword | Record detail maintenance, audit block, command legend, business note |

File-level attributes: DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24), REF(*LIBL/TBLBYR)
(external description reference -- see Section 23).

Key definitions:
- SCRN1: CF01, ROLLUP(88), ROLLDOWN(89 'roll backward'), CF03, CF07, CF09.
- SCRN2: CF01; CF07 (condition ON52 -- see Section 14.2); CF24 (condition N51N52 --
  change mode for an editable record).

---

## 3. Functional Specification

### 3.1 Initialisation

1. The school user number is resolved: the current IBM i user profile is chained to
   MENUPRF; if found the school user number is stored, otherwise 0.
2. The screen header (CTLCTR) is loaded from MENUCTL key 1.
3. The current system date with century is retrieved (DAT508) into the screen date
   field; it is converted to YYYYMMDD (DAT507) and the system year-month (YYYYMM) is
   derived by division. These values drive every date/month validation in the module.
4. The time of day is read into the time display field.

### 3.2 Search / Browse Screen (SCRN1)

The screen shows the generation month entry (YYYYMM) and the system date/time. Actions:

- **Cmd01 (Return):** exit the program.
- **Cmd03 (Search Generate YM):** call the companion enquiry (STC827). If a month is
  returned, it is loaded into the entry field and the program jumps directly to the
  detail load (GETREC). If nothing is returned, the screen simply re-displays.
- **Cmd09 (Add rec):** open SCRN2 in ADD mode with a blank record (generation month
  blank, all detail fields cleared).
- **Roll-Up / Roll-Back (indicators 88/89):** browse the existing STCMRT records
  forward/backward; the browsed month is placed in the entry field and SCRN1
  re-displays (wraps at both ends of the file).
- **Cmd07 (Accept):** re-display SCRN1 (clears the message line).
- **Enter:** validate the month (present, valid YYYYMM via first-day-of-month calendar
  check, acceptable year range via the shared check) and that a record exists; on
  success load the record and open SCRN2 in change mode.

### 3.3 Detail Screen (SCRN2) -- Display and Modes

The detail screen shows: Generation Yr/Mth (protected in change mode), Generation Day,
Entitlement From/To (DDMMYYYY), Teaching Hrs From/To (YYYYMM), Quit Date Cutoff
(DDMMYYYY), the on-screen business note about the quit-date cutoff, and (for existing
records) the audit block: Last Updated By (number + resolved name) and Last Updated
Date/Time.

Three modes, indicated by program indicators 51 (add) and 52 (no change allowed):

| Mode | 51 | 52 | Field display | Save on Enter | Delete key |
|---|---|---|---|---|---|
| Add | ON | OFF | all fields editable (underlined teal) | yes (after validation) | not displayed |
| Change (current/future month) | OFF | OFF | generation month protected, other fields editable | yes (unconditional after validation) | displayed (red) |
| No change allowed (past month) | OFF | ON | all fields protected | no -- edits silently discarded | not displayed |

The no-change-allowed flag is set when the record's generation month is strictly
earlier than the system month.

### 3.4 Detail Screen -- Validation Chain (in execution order)

Add mode only:
1. Generation month must be present (ERR,1), a valid YYYYMM (ERR,2), within the
   acceptable year range (DAT506 message), >= the system month (ERR,21), and not
   already present in the table (ERR,5).

All modes (add and change):
2. Generation Day: present (ERR,3), a valid day of the generation month (ERR,4), the
   resulting generation date after the system date (ERR,22), and after the payroll
   process date of the generation month when one is defined in SGMTRD (ERR,25).
3. Entitlement From: present (ERR,8), valid date (ERR,9), its year-month after the
   generation month (ERR,23).
4. Entitlement To: present (ERR,10), valid date (ERR,11), on or after the From date
   (ERR,12).
5. Teaching Hrs From: present (ERR,13), valid YYYYMM (ERR,14), acceptable year range
   (DAT506 message).
6. Teaching Hrs To: present (ERR,15), valid YYYYMM (ERR,16), acceptable year range
   (DAT506 message), after the From month (ERR,17), on or before the generation month
   (ERR,24).
7. Quit Date Cutoff: present (ERR,18), valid date (ERR,19), its year-month on or before
   the teaching-hours From month (ERR,20).

Any failure displays the message on the message line (row 21) and returns to the
detail screen. In no-change-allowed mode the save step is skipped entirely.

### 3.5 Save (Add or Change)

- **Change mode:** the before-image is captured (PRPLOG); the edited values are copied
  into the file record; the last-updated date/time/by are set to the system date, the
  time of day, and the resolved school user number; the record is updated; the
  after-image is captured; a change log entry (operation '*CHG  ') is written via
  CHG001.
- **Add mode:** the new record is populated (generation month, all detail values,
  creation date/time/by, and last-updated date/time/by); it is written to STCMRT; a
  change log entry (operation '*ADD  ') is written. For adds the "before" image holds
  the new record's values and the "after" image is blank.
- After a save the SCRN2 variables are cleared (INITS2) and the program returns to
  SCRN1.

### 3.6 Delete (Cmd24)

Available on the detail screen for change-mode records. The record is chained on the
generation month; only when the month is strictly later than the system month is the
record deleted: the before-image is captured, the record is deleted from STCMRT, a
change log entry (operation '*DEL  ') is written, and the positive message "Medical
Reimbursement rec deleted successfully." is displayed on the message line. For
current-month or past-month records the delete is silently ignored (the delete key is
not even displayed in those modes). The program returns to SCRN1.

### 3.7 Audit Logging (CHG001 / CHGLOG)

Every successful add, change, or delete writes one record to the shared change log:

| Log Field | Value |
|---|---|
| File name | 'STCMRT  ' (space-padded to 10 characters) |
| Log key | The generation year-month (15-character field) |
| Program name | 'STC826' |
| Operation code | '*ADD  ' / '*CHG  ' / '*DEL  ' |
| Before image (40) | Concatenation of: generation day (2), entitlement From (8), entitlement To (8), teaching hours From (6), teaching hours To (6), quit cutoff (8) -- 38 characters |
| After image (40) | Same layout; captured after the update for changes; blank for adds and deletes |

---

## 4. Logical Application Structure

```
Menu / job
  |  PARM(inner number, unused)
  v
STC826 (OPM RPG)
  |-- Initialisation
  |     user number (MENUPRF), header (MENUCTL),
  |     system date (DAT508 + DAT507), time
  |-- SCR01 loop (search/browse)
  |     key dispatch: Cmd01 / Cmd03 STC827 / Cmd09 add /
  |                   Roll-Up / Roll-Back browse / Cmd07
  |     month validation: SGM525, DAT506
  |     existence check: CHAIN STCMRT
  |-- GETREC (load record for SCRN2)
  |     INITS2, CHAIN STCMRT, DAT507 conversions,
  |     SCHUSR name lookup, mode indicators 51/52
  |-- SCR02 loop (detail)
  |     Cmd01 back / Cmd24 delete (past-month guard)
  |     validation chain: SGM525, DAT506, SGMTRD payroll date
  |     save: UPDATR/WRITER STCMRT + audit fields
  |-- INITS2 (subroutine): clear working/file fields
  |-- PRPLOG (subroutine): build before/after image
  |-- WRTLOG (subroutine): CALL CHG001 -> CHGLOG
```

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu (or a job) calls STC826 directly -- there is no CL controller. The program
resolves the acting school user number, loads the screen header, and obtains the system
date and time. It displays SCRN1, the generation month screen.

On SCRN1 the user types a generation month and presses Enter: the month must be
present, a valid YYYYMM, within the acceptable year range, and already present in the
table; failures show the matching message on row 20. On success the record is chained,
loaded into SCRN2 display fields (dates converted to DDMMYYYY, updater name resolved
from the school user master), and the mode is set: change mode normally, or
no-change-allowed (all fields protected) when the record's month is strictly in the
past.

Alternatively the user can browse existing months with the Roll-Up / Roll-Back keys
(the month lands in the entry field), open the STC827 search enquiry with Cmd03 (a
selection jumps straight to the detail), or start a new record with Cmd09.

On SCRN2, Enter runs the validation chain (generation month rules in add mode, then
generation day, entitlement period, teaching-hours window, quit-date cutoff -- see 3.4).
In no-change-allowed mode the save is skipped and the screen re-displays. Otherwise a
new record is written (add mode) or the existing record is updated with refreshed audit
fields (change mode); in both cases a change log entry with before/after images is
written, and the program returns to SCRN1.

Cmd24 deletes the record only when its month is strictly in the future; the success
message is displayed on the message line and a delete log entry is written. Cmd01 on
SCRN2 returns to SCRN1; Cmd01 on SCRN1 exits the program.

### 5.2 Process Flow Diagram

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
    M -- read-only past month --> O[Edits silently discarded, re-display SCRN2]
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

## 6. Decision Logic

| ID | Decision | Where | True Branch | False Branch |
|---|---|---|---|---|
| D-001 | User profile found in MENUPRF | Initialisation | Store school user number | Store 0 |
| D-002 | Cmd01 on SCRN1 | SCR01 | End program | Continue |
| D-003 | Cmd03 on SCRN1 | SCR01 | Call STC827; if a month returned, load it and jump to detail | Re-display SCRN1 |
| D-004 | Cmd09 on SCRN1 | SCR01 | Clear SCRN2 fields, set add mode, open SCRN2 | Continue |
| D-005 | Roll-Up (indicator 88) | SCR01 | Read next record (reposition to first at end-of-file), place its month in the entry field, re-display SCRN1 | Continue |
| D-006 | Roll-Back (indicator 89) | SCR01 | Read previous record (wrap to last at start-of-file), place its month in the entry field, re-display SCRN1 | Continue |
| D-007 | Generation month is zero (SCRN1 Enter) | SCR01 | ERR,1 | Continue validation |
| D-008 | First-day-of-month date valid (SGM525) | SCR01 | Continue | ERR,2 |
| D-009 | Year range check passes (DAT506) | SCR01 | Continue | Utility message, stay on SCRN1 |
| D-010 | Record exists for the month (chain) | SCR01 | Load record, open SCRN2 (change mode) | ERR,6 |
| D-011 | Cmd07 on SCRN1 | SCR01 | Re-display SCRN1 (clear message) | Continue |
| D-012 | Record month earlier than system month (GETREC) | GETREC | Set no-change-allowed mode (indicator 52) | Normal change mode |
| D-013 | Cmd01 on SCRN2 | SCR02 | Return to SCRN1 | Continue |
| D-014 | Cmd24 on SCRN2 and record exists | SCR02 | Proceed to delete test | Return to SCRN1 |
| D-015 | Record month strictly later than system month | SCR02 delete | Capture before-image, delete, log DELETE, success message, return to SCRN1 | Return to SCRN1 silently (no delete) |
| D-016 | Add mode active | SCR02 | Run the add-mode month rules (>= system month, no duplicate) | Skip to day validation |
| D-017 | Generation month zero / invalid / year range / < system month / duplicate | SCR02 add | ERR,1 / ERR,2 / DAT506 message / ERR,21 / ERR,5 | Continue |
| D-018 | Generation day zero | SCR02 | ERR,3 | Continue |
| D-019 | Generation day valid in month (SGM525) | SCR02 | Continue | ERR,4 |
| D-020 | Generation date after system date | SCR02 | Continue | ERR,22 |
| D-021 | Payroll record exists for the generation month (SGMTRD) | SCR02 | Compute payroll process date (month*100 + day) | Payroll process date = 0 (check passes) |
| D-022 | Generation date after payroll process date | SCR02 | Continue | ERR,25 |
| D-023 | Entitlement From zero / invalid | SCR02 | ERR,8 / ERR,9 | Continue |
| D-024 | Entitlement From month after generation month | SCR02 | Continue | ERR,23 |
| D-025 | Entitlement To zero / invalid | SCR02 | ERR,10 / ERR,11 | Continue |
| D-026 | Entitlement To on or after From | SCR02 | Continue | ERR,12 |
| D-027 | Teaching Hrs From zero / invalid / year range | SCR02 | ERR,13 / ERR,14 / DAT506 message | Continue |
| D-028 | Teaching Hrs To zero / invalid / year range | SCR02 | ERR,15 / ERR,16 / DAT506 message | Continue |
| D-029 | Teaching Hrs To after From | SCR02 | Continue | ERR,17 |
| D-030 | Teaching Hrs To on or before generation month | SCR02 | Continue | ERR,24 |
| D-031 | Quit cutoff zero / invalid | SCR02 | ERR,18 / ERR,19 | Continue |
| D-032 | Quit cutoff month on or before teaching-hours From month | SCR02 | Continue | ERR,20 |
| D-033 | Cmd07 on SCRN2 | SCR02 | Re-display SCRN2 | Continue |
| D-034 | No-change-allowed mode (indicator 52) after validation | SCR02 | Skip save, re-display SCRN2 | Proceed to save |
| D-035 | Change mode with record loaded | SCR02 save | Capture before-image, copy values, set audit, update, capture after-image, log CHANGE | (add mode branch) |
| D-036 | Add mode | SCR02 save | Populate new record, write, log ADD | (change mode branch) |

---

## 7. State Transitions

The module has three screen states plus per-record maintenance modes:

| State / Mode | Entered When | Left When |
|---|---|---|
| SCRN1 (search/browse) | Program start, after every save/delete, after browse/search actions | Cmd01 (exit), Enter (open SCRN2), Cmd09 (open SCRN2 add) |
| SCRN2 add mode (indicator 51) | Cmd09 on SCRN1 | Valid Enter (write + return to SCRN1) or Cmd01 (back to SCRN1) |
| SCRN2 change mode (indicators 51, 52 OFF) | SCRN1 Enter with an existing current/future-month record | Valid Enter (update + return), Cmd24 (delete + return), Cmd01 (back) |
| SCRN2 no-change-allowed mode (indicator 52) | SCRN1 Enter with an existing past-month record | Enter (re-display, no save) or Cmd01 (back) |

Record lifecycle (application-enforced): created (add, current/future month only) ->
changed (current/future month; past months immutable) -> deleted (strictly future
months only). Every transition writes a change log entry.

---

## 8. Business Rules

The complete business rule set, as documented in `STC826-Business-Rules-Wiki.md`
(Business View v2):

### BR-001: No Controller Program -- Direct Menu/Job Call

**Rule:** No CLP wrapper -- called directly from the menu/job; authorisation enforced by
the calling menu and IBM i object authority.

**Detail:** The staged source contains only STC826.RPG and STC826FM.DSPF; there is no
STC826CL. The program accepts a single numeric entry parameter (inner number, 5 digits)
that is never referenced in the program body. There is no School User (SGM580/GETUSR)
access check anywhere in the program.

Source: absence of any CLP in the staged module folder; STC826 *ENTRY PLIST (PARM INNUMA 50, never used).

### BR-002: The Acting User Is Resolved From the User Preference Register

**Rule:** At start the program looks up the current IBM i user profile in the User
Preference register and stores the corresponding school user number (0 when the profile
is not found). This number is written into the audit fields of every record the user
saves.

Source: STC826 initialisation: CHAIN MENUPRF by USERID; N97 -> INUSR# = MENUSR, else INUSR# = 0; on save SMTUID/SMTCID = INUSR#.

### BR-003: The Generation Month Is Mandatory and Must Be a Valid Year-Month

**Rule:** On SCRN1 the generation month (YYYYMM) cannot be blank, must form a valid
calendar month (checked as the first day of that month through the shared date utilities),
and must fall within the acceptable year range enforced by the shared year-range check.

**Business Impact:**
- Fail (blank): "Generate month must be entered."
- Fail (format): "Generate month must be in YYYYMM format."
- Fail (year range): the utility's own message is placed on the message line.

Source: STC826 SCR01 validation: WMTPYM=0 -> ERR,1; month built as YYYYMM01, SGM525 -> ERR,2; DAT506 -> utility message.

### BR-004: An Existing Record Is Required to Open Detail From SCRN1

**Rule:** Pressing Enter on SCRN1 with a generation month opens the detail screen only if
a record exists for that month. A month without a record is rejected.

**Business Impact:**
- Fail: "Reimbursement generate rec does not exist.Pls check." (verbatim) is shown and the user stays on SCRN1.
- Pass: the detail screen (SCRN2) opens with the record loaded in change mode.

Source: STC826 SCR01: CHAIN STCMRT by WMTPYM, indicator 99 -> ERR,6; GETREC: CHAIN STCMRT, N99 -> load fields, SETOF 51.

### BR-005: New Records May Only Be Created For The Current Or A Future Month

**Rule:** In add mode (Cmd09), the generation month must be greater than or equal to the
current system year-month, and no record may already exist for it.

**Business Impact:**
- Fail (past month): "Generate month must be >= System month."
- Fail (duplicate): "Generate rec already exist.Pls check." (verbatim)

Source: STC826 SCR02 add-mode block (IN51): WMTPYM < WSYSYM -> ERR,21; CHAIN STCMRT, N97 -> ERR,5.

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

### BR-007: The Entitlement Start Date Must Be In A Month After The Generation Month

**Rule:** The entitlement From date is mandatory and must be a valid calendar date. Its
year-month must be strictly greater than the generation month.

**Business Impact:**
- Fail (blank): "Entitlement Start Date must be entered."
- Fail (format): "Entitlement Start Date must be valid date."
- Fail (month): "Entitlement Start Date month must be > Generation month."

Source: STC826 SCR02: VMTESD=0 -> ERR,8; SGM525 -> ERR,9; (start date / 100) <= WMTPYM -> ERR,23.

### BR-008: The Entitlement End Date Must Be A Valid Date Not Before The Start

**Rule:** The entitlement To date is mandatory, must be a valid calendar date, and must
be on or after the entitlement From date. No upper bound is imposed.

**Business Impact:**
- Fail (blank): "Entitlement End Date must be entered."
- Fail (format): "Entitlement End Date must be valid date."
- Fail (order): "Entitlement End Date must be > Start Date."

Source: STC826 SCR02: VMTEED=0 -> ERR,10; SGM525 -> ERR,11; end < start -> ERR,12.

### BR-009: The Teaching Hours Start Month Is Mandatory and Must Be a Valid Year-Month

**Rule:** The teaching-hours From month (YYYYMM) is mandatory, must form a valid calendar
month, and must fall within the acceptable year range.

**Business Impact:**
- Fail (blank): "Teacher teaching hours start month must be entered." (leading space in source)
- Fail (format): "Teacher teaching hours start month must be in YYYYMM format."

Source: STC826 SCR02: WMTHSM=0 -> ERR,13; month built as YYYYMM01, SGM525 -> ERR,14; DAT506 -> utility message.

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

### BR-011: The Quit Date Cutoff Must Be A Valid Date Not Later Than The Teaching Hours Start

**Rule:** The quit-date cutoff (DDMMYYYY) is mandatory and must be a valid calendar date.
Its year-month must be on or before the teaching-hours start month. Business meaning
(stated on the screen): teachers whose quit date is on or before the cutoff date are not
included in the generation batch.

**Business Impact:**
- Fail (blank): "Teacher quit date cutoff date must be entered."
- Fail (format): "Teacher quit date cutoff date must be valid date."
- Fail (range): "Quit date cutoff month must be <= Teaching hours start month."

Source: STC826 SCR02: VMTCTD=0 -> ERR,18; SGM525 -> ERR,19; (cutoff / 100) > WMTHSM -> ERR,20; SCRN2 on-screen note rows 13-14 (verbatim, sic).

### BR-012: Strictly Past Generation Months Are Locked Read-Only

**Rule:** When a record's generation month is earlier than the current system month, the
record opens in "no change allowed" mode: all editable fields are displayed protected,
the delete key is hidden, and any value the user enters is silently discarded -- the
program returns to the screen without saving.

**Detail:** The lock test is strict: a record for the current month is still editable and
updatable, but cannot be deleted (see BR-014).

Source: STC826 GETREC: SMTPYM < WSYSYM -> SETON 52; SCR02: IN52 GOTO SCR02 before any save; SCRN2 field attributes (52 PR on all fields); CF24 and field display conditions on indicators 51/52.

### BR-013: Changes Are Saved Unconditionally (No Change Detection)

**Rule:** In change mode, pressing Enter after successful validation always updates the
record -- even if nothing was changed -- refreshes the last-updated audit fields to the
current date/time/user, and writes a change log entry with before/after images.

Source: STC826 SCR02: N51N99N52 -> copy W to S fields, SMTUDT = system date, SMTUTI = time, SMTUID = user number, UPDATR STCMRT, log '*CHG  '.

### BR-014: Deletion Is Allowed Only For Strictly Future Months

**Rule:** Cmd24 (Delete) removes the record only when its generation month is strictly
later than the current system month. Attempts to delete a current-month or past-month
record are silently ignored (no message, no confirmation prompt). On success the message
"Medical Reimbursement rec deleted successfully." (a positive message) is displayed on
the message line and the user returns to SCRN1.

Source: STC826 SCR02 KY branch: CHAIN STCMRT; N99 DO: IF SMTPYM > WSYSYM ... DELET STCMRT ... ERR,7 ... ENDIF; GOTO SCR01; ENDDO.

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

### BR-016: Audit Identity And Timestamps Come From The Resolved User And The System Clock

**Rule:** New records carry creation date/time and created-by; every save (add or change)
sets last-updated date/time and last-updated-by from the resolved school user number and
the system date/time. The last-updated user name displayed on the screen is resolved
from the school user master.

Source: STC826 save blocks: SMTCDT = WSYSDT, SMTCTI = TTIME, SMTCID = INUSR# (add); SMTUDT = WSYSDT, SMTUTI = TTIME, SMTUID = INUSR# (all saves); GETREC: CHAIN SCHUSR by WMTUID -> WMTUIT = SCHNAM.

### BR-017: Existing Months Can Be Browsed Forward and Backward on SCRN1

**Rule:** On SCRN1 the Roll-Up key steps to the next existing generation month and the
Roll-Back key steps to the previous one (wrapping from the end back to the first record).
The browsed month is placed in the Generation Month entry field and the search screen is
redisplayed; the user then presses Enter to open the detail.

Source: STC826 SCR01: indicator 88 (READ / reposition + READE) and indicator 89 (READP / SETGT *HIVAL + READP) branches, both ending WMTPYM = SMTPYM; GOTO SCR01; SCRN1 key definitions ROLLUP(88), ROLLDOWN(89 'roll backward').

### BR-018: Cmd03 Opens the Generation Table Search Enquiry

**Rule:** Cmd03 calls the companion enquiry program (STC827 -- Medical Reimbursement
Table Enquiry). If the user selects a month there, it is loaded into the Generation
Month field and the program jumps directly to the detail screen (GETREC) for that month;
if nothing is selected, control simply returns to SCRN1.

Source: STC826 SCR01 KC branch: CALL STC827 PARM ZMTPYM; if ZMTPYM <> 0 -> WMTPYM = ZMTPYM, GOTO GETREC.

### BR-019: The "To Email Address" Field Is Deactivated (Commented Out)

**Rule:** Both the program and the screen definition contain a commented-out
"email address" field (WMTEML/SMTEML) with a 18/04/17 change stamp. The field no longer
appears on screen and is no longer read or saved; if a physical field still exists on the
table it is neither displayed nor maintained by this program.

Source: STC826 lines 194, 564, 610 commented; STC826FM SCRN2 lines 153-161 commented (A* lines: 'To Email Address :' label and WMTEML 80A B 15 1 with indicator 28).

### BR-020: Dates And Months Are Stored as Packed Numeric and Displayed as DDMMYYYY

**Rule:** All dates (YYYYMMDD) and year-months (YYYYMM) are stored as packed numeric
values and converted to day-month-year display text by the shared date conversion
utility before display, and converted back before save.

Source: STC826 repeated CALL DAT507 (YMD->DMY for display fields VMTESD/VMTEED/VMTCTD/VMTUDT; DMY->YMD into WMTESD/WMTEED/WMTCTD before save).

---

## 9. User Stories

The complete user story set, as documented in `STC826-User-Stories.md`:

### US-001: Schedule a New Generation Month

**As a** payroll administration user,
**I want to** add a new generation month with its run date, entitlement period, teaching
hours months, and quit-date cutoff,
**so that** the medical reimbursement batch for that month has correct parameters to run
with.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I press Cmd09 (Add rec) on the search screen: the detail screen opens with a blank record and the Generation Yr/Mth field editable.
- Given I enter a generation month that is earlier than the current month and press Enter: the message "Generate month must be >= System month." is shown.
- Given I enter a generation month that already has a record and press Enter: the message "Generate rec already exist.Pls check." (verbatim) is shown.
- Given I leave the Generation Day blank: "Day number must be entered." is shown.
- Given I enter a day that does not exist in the generation month (for example 31 in February): "Day number must within the generate month." (verbatim) is shown.
- Given the generation date (month + day) is on or before today: "Generate date  must be >  System date." (verbatim) is shown.
- Given a payroll process date is defined for the generation month and the generation date is on or before it: "Generation date must be > Teacher payroll process date." is shown.
- Given I enter the entitlement From/To dates: the From month must be after the generation month and the To date must be on or after the From date, otherwise the matching message is shown.
- Given I enter the teaching-hours From/To months: both must be valid year-months, To must be after From, and To must not be later than the generation month.
- Given I enter the quit-date cutoff: it must be a valid date and its month must be on or before the teaching-hours From month.
- Given all fields are valid and I press Enter: the new record is created, the creation/last-updated audit fields carry my user number and the current date and time, an ADD entry is written to the change log, and I return to the search screen.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011

---

### US-002: Amend an Existing Generation Record

**As a** payroll administration user,
**I want to** open an existing generation month and correct its parameters,
**so that** the batch runs with the right entitlement and teaching-hours windows.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I enter a valid existing generation month on the search screen and press Enter: the detail screen opens with the record loaded; the Generation Yr/Mth is protected (not editable) and all other fields are editable.
- Given I change one or more fields and press Enter with all fields valid: the record is updated, the last-updated by/date/time are refreshed to my user number and the current date and time, a CHANGE entry with before/after images is written to the change log, and I return to the search screen.
- Given I press Enter without changing anything: the record is still re-saved and a CHANGE log entry is still written (the system does not detect "no change").
- Given the last-updated user of the record is a registered school user: their user number and name are shown in the audit block (rows 18-19).
- Given any field fails a validation rule (the same rules as adding): the matching message is shown on the message line and nothing is saved.

**Business Rules Covered:** BR-003, BR-004, BR-006 to BR-011, BR-013, BR-016

---

### US-003: Be Sure Past Generation Months Cannot Be Amended

**As a** payroll administration user,
**I want to** see that a generation month that has already passed opens read-only and
cannot be saved over or deleted,
**so that** completed reimbursement runs are never disturbed.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I open a record whose generation month is earlier than the current month: every field (Generation Day, Entitlement From/To, Teaching Hrs From/To, Quit Date Cutoff) is displayed protected (not editable); the delete key is hidden.
- Given I change nothing and press Enter: the screen simply re-displays; no update is written and no log entry is created.
- Given the record is for the current month: it is still fully editable (and updatable), but it cannot be deleted.

**Business Rules Covered:** BR-012, BR-014

---

### US-004: Delete a Mistaken Future Generation Record

**As a** payroll administration user,
**I want to** delete a generation record for a future month that was created in error,
**so that** it does not trigger an unwanted batch run.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**
- Given I open a record whose generation month is strictly in the future and press Cmd24: the record is deleted immediately (no confirmation prompt), a DELETE entry with the record's values is written to the change log, the message "Medical Reimbursement rec deleted successfully." (a positive message, shown on the red message line) is displayed, and I return to the search screen.
- Given I open a record for the current month and press Cmd24: nothing is deleted and no message is shown; the delete key is not even displayed for such records.
- Given I open a record for a past month: the delete key is not displayed at all (the record is read-only).

**Business Rules Covered:** BR-014, BR-015

---

### US-005: Find an Existing Generation Month Quickly

**As a** payroll administration user,
**I want to** type a generation month, browse forward and backward through the existing
months, or use the search enquiry,
**so that** I can reach the record I need without remembering every month on file.

**Priority:** P1 -- Should Have | **Confidence:** High

**Acceptance Criteria:**
- Given I type a generation month that exists and press Enter: the detail screen opens directly.
- Given I type a generation month that does not exist and press Enter: the message "Reimbursement generate rec does not exist.Pls check." (verbatim) is shown.
- Given I press the Roll-Up key on the search screen: the next existing generation month is placed in the Generation Month field and the search screen re-displays (at the end of the list it wraps back to the first record).
- Given I press the Roll-Back key: the previous existing month is placed in the field (at the start of the list it wraps back to the last record).
- Given I press Cmd03 (Search Generate YM): the companion generation table enquiry opens; if I select a month there, the detail screen opens for that month; if I select nothing, I return to the search screen.
- Given I press Cmd07 (Accept) on the search screen: the screen re-displays and any message on the message line is cleared.

**Business Rules Covered:** BR-003, BR-004, BR-017, BR-018

---

### US-006: Have Every Change Traced in the Audit Log

**As a** payroll administration user and auditor,
**I want to** have every add, change, and delete recorded with the acting user, the
date and time, the operation, and the before/after values,
**so that** I can reconstruct how a generation month's parameters evolved and who
changed them.

**Priority:** P0 -- Must Have | **Confidence:** High

**Acceptance Criteria:**
- Given I add a record: a log entry is written identifying the table, the generation month, the program, the operation 'ADD', and the record's values.
- Given I change a record: a log entry is written with the operation 'CHANGE', the before values (as they were before my save) and the after values (as saved).
- Given I delete a record: a log entry is written with the operation 'DELETE' and the deleted record's values.
- Given I open a record: the last-updated user number and name, and the last-updated date and time, are shown on screen.
- Note for auditors: for ADD entries the "before" image carries the new record's values and the "after" image is blank (the opposite of the change convention); log analysis must treat ADD entries accordingly.

**Business Rules Covered:** BR-015, BR-016, BR-002

---

## 10. Validation Rules

SCRN1 failures display in the ERROR field (row 20); SCRN2 failures in the ERROR field
(row 21). Both return the user to the screen that raised the error.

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

## 11. Business Objects

| Business Object | Description | Source of Truth in This Module |
|---|---|---|
| Generation Month Record | The parameters for one medical reimbursement batch run: run date, entitlement period, teaching-hours window, quit-date cutoff, audit fields | STCMRT |
| Payroll Process Date | The date on which teacher payroll is processed for a given processing month; the generation date must fall after it | SGMTRD |
| School User | A registered school user (number + name); the identity recorded in the audit fields | SCHUSR / MENUPRF |
| Change Log Entry | The audit record of one add/change/delete: file, key, program, operation, before/after images | CHGLOG (via CHG001) |
| System Date Context | The system date, system year-month, and time-of-day that drive all date/month validation and the audit timestamps | System clock (DAT508/DAT507) |

---

## 12. Database Analysis

### 12.1 STCMRT (Medical Reimbursement Generation Table) -- primary file

- Access: update (UF), keyed, with A (commit) control; WRITE/UPDAT/DELET.
- Key: generation year-month (SMTPYM, 6,0) -- confirmed by chained/SETLL/SETGT usage.
- Fields used (names/types from RPG usage and the SCRN2 display fields, which share
  names with the file record): SMTPDY (2,0), SMTESD (8,0), SMTEED (8,0), SMTHSM (6,0),
  SMTHEM (6,0), SMTCTD (8,0), SMTEML (deactivated), SMTUDT (8,0), SMTUTI (6,0), SMTUID
  (5,0), SMTCDT (8,0), SMTCTI (6,0), SMTCID (5,0).
- Business role: the only file this module writes; all maintenance and audit behaviour
  centres on it.
- DDS not staged.

### 12.2 SGMTRD (Teacher Payroll Processing Dates)

- Access: keyed chain, read-only. Staged DDS: `01_SOURCE_FILE\_SUBPROGRAMS\SGMTRD.pf`.
- Fields used: SGMYMN (6,0, key = processing year-month), SGMPRD (2,0 payroll
  processing day). The payroll process date is computed as month*100 + day.
- Role: the generation date must be after this date for the generation month; when no
  record exists for the month the check is skipped (date treated as zero).

### 12.3 SCHUSR (School User Master)

- Access: keyed chain, read-only. Staged DDS:
  `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SCHUSR.pf` (UNIQUE, keyed on
  SCHNUM).
- Fields used: SCHNUM (5,0, key = the record's last-updated user number), SCHNAM (30A,
  displayed as the updater name).

### 12.4 MENUPRF (User Preference)

- Access: keyed chain, read-only. Staged DDS:
  `01_SOURCE_FILE\SGM534_Opening_Hours_Administration\MENUPRF.pf`.
- Fields used: user profile (10A, key = IBM i profile), MENUSR (5,0 school user number).
- Role: resolves the acting user for the audit fields; 0 when not found.

### 12.5 MENUCTL (System Control)

- Access: keyed read (key 1). Library: BIBASSRC/CTLSRC.
- Fields used: CTLCTR (40A, centred system name, row 1 both screens), CTLSCR (78A,
  screen title, SCRN1 row 21 / SCRN2 row 22).

### 12.6 CHGLOG (Change Log)

- Access: written indirectly through the CHG001 utility (STC826 does not open the file).
- Structure inferred from the CHG001 call: file name (10), key (15), program (10),
  operation (6), before image (40), after image (40).
- DDS not staged.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    MEDICAL_REIMBURSEMENT_GEN_TABLE {
        num GenerationYearMonth PK
        num GenerationDay
        num EntitlementStartDate
        num EntitlementEndDate
        num TeachingHoursStartMonth
        num TeachingHoursEndMonth
        num QuitDateCutoffDate
        num EmailAddress "deactivated, commented out"
        num LastUpdatedDate
        num LastUpdatedTime
        num LastUpdatedBy FK
        num CreatedDate
        num CreatedTime
        num CreatedBy FK
    }
    TEACHER_PAYROLL_PROCESS_DATES {
        num ProcessingYearMonth PK
        num PayrollProcessingDay
        num RoyaltyProcessingDay
    }
    SCHOOL_USER {
        num UserNumber PK
        string UserName
    }
    CHANGE_LOG {
        string FileName
        string LogKey
        string ProgramName
        string OperationCode
        string BeforeImage
        string AfterImage
    }
    USER_PREFERENCE {
        string UserProfile PK
        num SchoolUserNumber
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    MEDICAL_REIMBURSEMENT_GEN_TABLE }o--o| TEACHER_PAYROLL_PROCESS_DATES : "generation date must fall after payroll process date"
    MEDICAL_REIMBURSEMENT_GEN_TABLE }o--|| SCHOOL_USER : "created by / last updated by"
    MEDICAL_REIMBURSEMENT_GEN_TABLE ||--o{ CHANGE_LOG : "changes logged by program STC826"
    USER_PREFERENCE }o--o| MEDICAL_REIMBURSEMENT_GEN_TABLE : "school user number written to audit fields"
    SYSTEM_CONTROL ||--|| SCREEN_HEADER : "header and footer text"
```

> **Rendering note:** SCREEN_HEADER is the screen display itself (a logical element, not
> a physical file). Entity names are UPPER_SNAKE business terms per the Business View v2
> mandate; physical file names appear in the tables above.

---

## 13. Data Flow

```
User (green screen)
  |  generation month (entry/browse/search), detail fields, keys
  v
SCRN1 (STC826FM)
  |
  v
STC826 SCR01 loop
  |-- reads: MENUCTL (header), MENUPRF (school user number)
  |-- validates: SGM525 (month format), DAT506 (year range)
  |-- exists: CHAIN STCMRT
  |-- Cmd03: STC827 returns a month
  v
GETREC -> SCRN2
  |-- reads: CHAIN STCMRT (record), DAT507 (date display conversion),
  |          SCHUSR (updater name)
  v
SCRN2 (detail)
  |  edited fields + Enter
  v
STC826 SCR02 loop
  |-- validates: SGM525 (dates/months), DAT506 (year range),
  |              CHAIN SGMTRD (payroll process date)
  |-- mode guard: no-change-allowed (past month) -> no write
  |-- save: UPDATR / WRITER STCMRT (audit fields from user + clock)
  |-- delete: DELET STCMRT (future months only)
  |-- PRPLOG: before/after value image
  |-- WRTLOG: CALL CHG001 -> CHGLOG (file, key, program, op, images)
  v
STCMRT (updated) + CHGLOG (log entry) -- the only two write targets
```

Data lifetimes: SCRN2 working fields are cleared by INITS2 before every screen pass;
the file fields (SMT*) carry the chained record and are the source of the log images;
audit timestamps are always taken fresh at save time.

---

## 14. User Interface Analysis

### 14.1 SCRN1 (Search / Browse)

| Row/Col | Item | Type | Business Meaning |
|---|---|---|---|
| 1,3 | 'STC826-1' | Display | Module identifier (white) |
| 1,18 | CTLCTR (MENUCTL) | Display RI | Centred system name |
| 1,65 / 1,71 | 'Date:' + SCDATE | Display HI yellow, DDMMYYYY | System date with century |
| 2,18 | ' Medical Reimbursement Generation - Table ' | Display RI | Screen title |
| 2,65 / 2,71 | 'Time:' + TIME | Display HI yellow | Current time |
| 8,18 | 'Generation Month :' | Prompt | Label |
| 8,37 | WMTPYM (6,0) | Input (EDTCDE(4)) | Generation month YYYYMM; red protected when indicator 21 |
| 8,45 | '(YYYYMM)' | Display | Format hint |
| 20,12 | ERROR (60A) | Display HI red | Message line |
| 21,3 | CTLSCR (MENUCTL) | Display white | Screen title line |
| 22,3 | 'Cmd 01 = Return' | Display white | Key legend |
| 22,34 | 'Cmd 07 = Accept' | Display pink | Key legend |
| 22,63 | 'Cmd 09 = Add rec' | Display white | Key legend |
| 23,3 | 'Cmd 03 = Search Generate YM' | Display white | Key legend |
| 23,63 | 'Roll keys to Page' | Display green | Browse hint |

Key definitions: CF01 (Return), ROLLUP(88), ROLLDOWN(89 'roll backward'), CF03, CF07
(Accept -- re-display), CF09 (Add rec). KEEP, BLINK, PRINT keyword present.

### 14.2 SCRN2 (Detail Maintenance)

| Row/Col | Item | Type | Business Meaning | Display behaviour |
|---|---|---|---|---|
| 1,3 | 'STC826-2' | Display | Module identifier | White |
| 1,18 | CTLCTR | Display RI | Centred system name | -- |
| 1,65-71 | 'Date:' + SCDATE | Display HI yellow | System date | -- |
| 2,18-71 | Title + 'Time:' + TIME | Display | Screen title / time | -- |
| 5,8 / 5,29 | 'Generation Yr/Mth.:' + WMTPYM (6,0) | Input | Generation month | Editable (underlined teal) in add mode; protected pink in change mode; red when indicator 21 |
| 6,8 / 6,29 | 'Generation Day....:' + WMTPDY (2,0) | Input | Generation day | Editable unless no-change-allowed (then protected red); red when indicator 22 |
| 8,8 / 8,29 | 'Entitlement From..:' + VMTESD (8,0) | Input, DDMMYYYY | Entitlement start date | Editable unless locked; red when indicator 23 |
| 8,41-45 | 'To' + VMTEED (8,0) | Input, DDMMYYYY | Entitlement end date | Editable unless locked; red when indicator 24 |
| 10,8 / 10,29 | 'Teaching Hrs From.:' + WMTHSM (6,0) | Input (EDTCDE(4)) | Teaching hours start month YYYYMM | Editable unless locked; red when indicator 25 |
| 10,41-54 | 'To' + WMTHEM (6,0) + '(YYYYMM)' | Input | Teaching hours end month YYYYMM | Editable unless locked; red when indicator 26 |
| 12,8 / 12,29 | 'Quit Date Cutoff..:' + VMTCTD (8,0) | Input, DDMMYYYY | Quit date cutoff | Editable unless locked; red when indicator 27 |
| 13,8-14,30 | Note text | Display | Business rule statement (verbatim, sic): "Note: Teachers whose quit date on/before cutoff date will not be include in the generation batch" | -- |
| 18,8-28 / 18,40 | 'Last Updated By..:' + WMTUID (5,0) + WMTUIT (30A) | Display | Last-updated user number (pink) and resolved name (blue) | Shown for existing records (indicator 51 OFF) |
| 19,8-28 / 19,40 | 'Last Updated Date:' + VMTUDT (8,0) + WMTUTI (6,0) | Display | Last-updated date (DDMMYYYY, blue) and time (HH:MM:SS, blue) | Shown for existing records |
| 21,9 | ERROR (60A) | Display HI red | Message line | -- |
| 22,2 | CTLSCR (MENUCTL) | Display white | Screen title line | -- |
| 23,2 | 'Cmd 01 = Return' | Display white | Key legend | -- |
| 23,32 | 'Cmd 07 = Accept' | Display | Key legend -- displayed under condition ON52 (no-change-allowed mode); see Technical Observations 23.2 | -- |
| 23,65 | 'Cmd 24 = Delete' | Display red | Key legend | Shown for editable records (N51N52) |

Key definitions: CF01 (Return to SCRN1); CF07 (condition ON52); CF24 (Delete; condition
N51N52 = change mode for an editable record). KEEP, BLINK, PRINT keyword present.

Commented-out (A*) at rows 14-15: 'To Email Address :' label and WMTEML (80A, input,
indicator 28) -- the deactivated email field (BR-019).

---

## 15. Reports

There is no dedicated printer file or report program in this module. Both display file
formats carry the PRINT keyword, so the current screen can be sent to the display
file's print facility; no formatted business report is produced by this module. The
companion enquiry STC827 provides the list view of the table.

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called From | Purpose | Availability |
|---|---|---|---|
| STC827 | STC826 (Cmd03) | Medical Reimbursement Table Enquiry; returns the selected generation month | Available (staged: STC827_Medical_Reimbursement_Gen_Date_Enquiry) |
| DAT508 | STC826 | Retrieve current system date with century (screen date) | Available (staged) |
| DAT507 | STC826 | Date format conversion (YMD to DMY and back) | Available (BIBASSRC/CTLSRC) |
| SGM525 | STC826 | Calendar date validation (DDMMYYYY; returns 'Y' when invalid) | Available (BIBASSRC/SCSRC) |
| DAT506 | STC826 | Year-range check; writes its own error message text when the year is out of range | Available (staged) |
| CHG001 | STC826 (WRTLOG) | Write a change log record to CHGLOG | Available (BIBASSRC/CTLSRC per staged placeholder) |

### 16.2 Display Files

| Display File | Record Formats | Role |
|---|---|---|
| STC826FM | SCRN1 (search/browse), SCRN2 (detail) | The only workstation file; both formats KEEP/BLINK/PRINT |

---

## 17. Error Handling

- **Message storage:** compile-time ERR array (30 x 60 characters); 25 messages
  defined, all 25 used (ERR,1..ERR,25).
- **Display:** a failed validation copies the applicable message into the ERROR field
  (SCRN1 row 20 / SCRN2 row 21, red, highlighted) and returns to the same screen. The
  failing field is additionally highlighted red/protected by the matching display
  indicator (21 = generation month, 22 = generation day, 23 = entitlement From, 24 =
  entitlement To, 25 = teaching hrs From, 26 = teaching hrs To, 27 = quit cutoff).
- **Utility-supplied messages:** the DAT506 year-range check writes its own message
  text into the message buffer (passed as a parameter) instead of using an ERR entry.
- **Positive messages on the error line:** the delete success message (ERR,7) is shown
  on the same red message line as errors.
- **Silent failure modes:** delete refused for current/past months (no message); save
  refused in no-change-allowed mode (no message); Cmd07/Cmd03-no-selection simply
  re-display.
- **File error handling:** the F-spec carries the ERR keyword (1 30 60) and the
  display file opens with E (error handling); the specific routing of runtime file
  errors is Unable to determine from source code (no explicit file-error indicators are
  coded in the calculation specs).
- **Commit control:** STCMRT is opened with A; explicit commit control statements are
  absent from the staged source, so commit timing follows the default OPM behaviour.

---

## 18. Security

| Aspect | Implementation |
|---|---|
| Entry gate | None in the staged source -- No CLP wrapper -- called directly from the menu/job; authorisation enforced by the calling menu and IBM i object authority |
| Access level / role check | None in the program (no SGM580/GETUSR) |
| Record-level access | None -- any user who reaches the program can view any generation month |
| Write protection | Application-level: past months locked read-only (BR-012); deletes limited to strictly future months (BR-014); adds limited to current/future months (BR-005) |
| Auditing | Full -- every add/change/delete logged to CHGLOG with user number, date, time, operation code, and before/after images (BR-015/BR-016) |
| Identity | IBM i profile resolved to a school user number via MENUPRF; 0 when not found (audit fields would carry 0) |
| Passwords | None handled (SCHUSR.password is not referenced) |

**Business risk:** protection of this write-capable maintenance function depends
entirely on the calling menu's authorisation and IBM i object authority over STC826 and
STCMRT.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu / batch job] --> PGM[STC826 - RPG main program, no CLP]
    PGM --> S827[STC827 - generation table enquiry]
    PGM --> D508[DAT508 - current date]
    PGM --> D507[DAT507 - date conversion]
    PGM --> S525[SGM525 - date validation]
    PGM --> D506[DAT506 - year range check]
    PGM --> C001[CHG001 - change log writer]
    C001 --> CLOG[CHGLOG - change log file, DDS not staged]
```

| Level | Program | Called By | Called Into |
|---|---|---|---|
| 0 | Menu / job | -- | STC826 (directly; no CLP) |
| 1 | STC826 | Menu / job | STC827, DAT508, DAT507, SGM525, DAT506, CHG001 |
| 2 | STC827, DAT508, DAT507, SGM525, DAT506, CHG001 | STC826 | CHG001 writes CHGLOG; the others' own callees were not traced in this batch |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    PGM[STC826 - RPG main program] --> DSPF[STC826FM - display file SCRN1/SCRN2]
    PGM --> F1[STCMRT - generation table, write]
    PGM --> F2[SGMTRD - payroll processing dates, read]
    PGM --> F3[SCHUSR - school user master, read]
    PGM --> F4[MENUPRF - user preference, read]
    PGM --> F5[MENUCTL - system control, read]
    PGM --> C001[CHG001 - change log utility]
    C001 --> F6[CHGLOG - change log, write]
    PGM --> P1[STC827 - generation table enquiry]
    PGM --> U1[DAT508 / DAT507 / DAT506 - date utilities]
    PGM --> U2[SGM525 - date validation]
```

---

## 21. Logical Architecture

| Layer | Components | Responsibility |
|---|---|---|
| Presentation | STC826FM (SCRN1/SCRN2) | Green-screen maintenance: month entry/browse, detail fields, audit block, legends |
| Control | (none) | No CLP; the menu/job is the only entry point |
| Application | STC826 (SCR01 loop, GETREC, SCR02 loop, INITS2, PRPLOG, WRTLOG) | Validation, mode management, add/update/delete, audit images |
| Shared services | STC827 (companion enquiry); SGM525, DAT506, DAT507, DAT508 (date utilities); CHG001 (change log writer) | Search, date handling, audit logging |
| Data | STCMRT (write), SGMTRD/SCHUSR/MENUPRF (read), MENUCTL (read), CHGLOG (write via CHG001) | Business and audit data |
| Downstream consumer | The medical reimbursement batch program | Consumes STCMRT; not in staged source (behaviour Unable to determine from source code) |

---

## 22. Diagram Index

| Figure | Name | Section in This Document | Also Referenced In |
|---|---|---|---|
| Figure 1 | Process Flow | Section 5.2 | STC826-Business-Rules-Wiki.md section 5 |
| Figure 2 | Component Dependency | Section 20 | -- |
| Figure 3 | Call Hierarchy | Section 19 | -- |
| Figure 4 | ERD | Section 12.7 | STC826-ERD.md section 2 |

All figures are provided as mermaid source in this document; rendered images will be
created separately in `diagrams\` and are not part of this md-only batch.

---

## 23. Technical Observations

### 23.1 Code Complexity

- The program is a conventional OPM record maintenance program: initialisation, two
  screen loops (SCR01, SCR02), one record-load block (GETREC), and three subroutines
  (INITS2, PRPLOG, WRTLOG). Complexity is concentrated in the long sequential
  validation chain in the SCR02 loop (13 validation groups, each with up to three
  sub-checks).
- The validation chain is duplicated in part between SCRN1 (month check + existence)
  and SCRN2 add mode (month rules + duplicate check); the duplicate-month check runs in
  a different indicator (97 on SCRN2 vs 99 on SCRN1).

### 23.2 Notable Patterns

- **Indicator-driven mode machine:** two indicators (51 = add, 52 = no change allowed)
  drive both the display attributes of every field and the save logic; the same
  indicators gate the CF07/CF24 key availability.
- **Unconditional update:** there is no comparison of new vs old values; every valid
  Enter in change mode rewrites the record, refreshes the audit stamp, and appends a
  CHANGE log entry.
- **Asymmetric ADD log convention:** for adds the before-image holds the new record's
  values and the after-image is blank -- the inverse of the change/delete convention.
  Any log-replay tool must special-case '*ADD'.
- **Positive message on the error line:** the delete success text is stored in the ERR
  array and displayed on the red message line.
- **Silent guards:** the delete month test and the no-change-allowed guard refuse
  actions without any user feedback.
- **Dead entry parameter:** INNUMA is declared in the PLIST but never referenced.
- **Cmd07 legend on SCRN2:** the 'Cmd 07 = Accept' legend text and the CF07 key carry
  the ON52 condition, i.e. they are visible in no-change-allowed mode exactly where the
  screen is read-only; in add mode and normal change mode the legend/key are not
  displayed, and Enter performs the accept/save. This is a display-condition quirk with
  no functional consequence (there is no K7 branch in the SCR02 loop).

### 23.3 Missing Documentation

- STCMRT DDS: not staged; the physical layout (including whether the SMTEML column
  still exists) is inferred from RPG/DSPF usage.
- CHGLOG DDS: not staged; the log layout is inferred from the CHG001 call parameters.
- Menu option number that launches STC826: Unable to determine from source code.
- Downstream batch program that consumes STCMRT: not in staged source; how the table is
  read at run time is Unable to determine from source code.
- TBLBYR: the display file references *LIBL/TBLBYR (an external description file); it
  is not staged and no field in the staged DDS explicitly references it; its purpose is
  Unable to determine from source code.
- DAT506 internals: staged, but its acceptable year range boundaries are set inside the
  utility and are not restated here.

### 23.4 Commented-out / Removed Code

- **Deactivated email field (18/04/17 stamp).** STC826 lines 194, 564, and 610 carry
  commented assignments to the email field (WMTEML/SMTEML) prefixed with the 18047C
  change marker; STC826FM SCRN2 lines 153-161 carry the matching commented screen block
  (the 'To Email Address :' label at row 14 and the 80-character input field WMTEML at
  row 15 with indicator 28). The field was removed from the screen and from read/save
  processing on 18/04/2017 (the program's creation date is 18/04/2017, so the comment
  stamp matches the rewrite that introduced the module).
- **No other commented-out logic blocks** were observed in the staged STC826 source.
- **DDS history lines:** the display file carries change-stamp comments (2017/04/19-20
  TAYLH; QPGMR) and an older 91/05/17 VINCENT stamp on SCRN2.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Library | Access | Availability |
|---|---|---|---|
| STC826FM | SCSRC | Workstation (read/write display) | Available (staged with this module) |
| STCMRT | SCSRC | Update (WRITE/UPDAT/DELET, keyed) | Not found (DDS not staged; used via staged RPG) |
| SGMTRD | SCSRC | Read (keyed chain) | Available (staged DDS: _SUBPROGRAMS) |
| SCHUSR | SCSRC | Read (keyed chain) | Available (staged DDS: SGM534 / fee folders) |
| MENUPRF | SCSRC | Read (keyed chain) | Available (staged DDS: SGM534 folder) |
| MENUCTL | CTLSRC | Read (key 1) | Available (CTLSRC per dependency rule) |
| CHGLOG | -- | Written via CHG001 | Not found (DDS not staged) |
| TBLBYR | -- | External description reference (REF(*LIBL/TBLBYR)) | Not found (not staged) |

### A.2 Programs

| Program | Library / Mark | Role |
|---|---|---|
| STC826 | Available (this module) | Main program |
| STC827 | Available (staged folder) | Generation table enquiry (Cmd03) |
| DAT508 | Available (staged) | Current system date |
| DAT507 | Available (BIBASSRC/CTLSRC) | Date conversion |
| SGM525 | Available (BIBASSRC/SCSRC) | Date validation |
| DAT506 | Available (staged) | Year-range check |
| CHG001 | Available (BIBASSRC/CTLSRC per staged placeholder) | Change log writer |

### A.3 Display Files

| File | Availability |
|---|---|
| STC826FM | Available (staged with this module) |

### A.4 Printer Files

None. (Both display formats carry the PRINT keyword for ad-hoc printing only.)

### A.5 Summary

- 8 files referenced (3 available staged DDS: STC826FM, SGMTRD, SCHUSR, plus MENUPRF;
  3 not staged: STCMRT, CHGLOG, TBLBYR).
- 7 programs involved (all available; STC826 plus 6 callees).
- 1 display file, 0 printer files.

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| STC826.RPG | 704 | 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826.RPG |
| STC826FM.DSPF | 184 | 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\STC826FM.DSPF |

Full text of both files is in the staged source folder listed above. Per the md-only
batch instructions, no source reprints are embedded in this document.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View prompt (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) as applied by S301_S350_DOC_BUILD_INSTRUCTIONS.md section 3.4 (22-section backbone + section 9 User Stories; mermaid-only diagrams; md-only output) |

---

## Appendix D: Program Call Matrix

### D.1 STC826.RPG

| CALL Target | Purpose | Where Staged |
|---|---|---|
| DAT508 | System date with century (initialisation, screen date) | Available (staged) |
| DAT507 | Date format conversion (multiple points) | Available (BIBASSRC/CTLSRC) |
| STC827 | Generation table search enquiry (Cmd03) | Available (staged folder) |
| SGM525 | Calendar date validation (month-as-date, day, entitlement dates, cutoff, teaching-hours months) | Available (BIBASSRC/SCSRC) |
| DAT506 | Year-range check (generation month, teaching-hours months) | Available (staged) |
| CHG001 | Change log write (ADD/CHANGE/DELETE) | Available (BIBASSRC/CTLSRC per staged placeholder) |

---

*End of STC826 Complete Functional Specification -- Business View v2.0*
*Source basis: local staged source in 01_SOURCE_FILE\STC826_Medical_Reimbursement_Gen_Date_Maintenance\ (STC826.RPG, STC826FM.DSPF) plus staged supporting sources (STC827, SGMTRD.pf, SCHUSR.pf, MENUPRF.pf, CHG001 placeholder, DAT506, DAT508, SGM525)*
*No CLP exists for STC826 in staged source; STCMRT, CHGLOG, and TBLBYR DDS not staged -- inferred structures flagged where used*
*Document standard: Business View v2 | December 2026*
