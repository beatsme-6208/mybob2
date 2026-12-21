# SPM823 -- School GST/GSP Summary By Wave
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this document |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also Business Rules Wiki section 5) |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.5 and section 9A |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded Business Rules Wiki)
9. User Stories (embedded User Stories)
9A. Embedded ERD (Business View)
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
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM823CL.CLP | 65 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823CL.CLP |
| SPM823.RPG | 322 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823.RPG |
| SPM823FM.DSPF | 90 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823FM.DSPF |

Referenced staged utility sources read for interface accuracy: MENU16.rpg (SST930 folder), MSGJOBQ.CLP (in _SUBPROGRAMS), DAT505.rpg, DAT506.rpg, SGM525.rpg, IDATE.rpg, DAT507.rpg, DATE10.rpg (in _SUBPROGRAMS), and the file definitions GSTGLI.pf, MENUPRF.pf, MENUCTL.pf, OPTIONS.pf (in _SUBPROGRAMS).

### 1.2 Scope

This document specifies the School GST/GSP Summary By Wave module (S No. S657): the CL controller SPM823CL, the selection program SPM823 and the display file SPM823FM. The module collects a GST transaction code (or all), a transaction date range and an optional run at date and time, validates them, and submits the summary job SPM824JQ to the job queue named by system option 8228 -- immediately or at the scheduled time. The summary job itself (SPM824JQ) is not in the staged source; everything the module does beyond submitting it is: Unable to determine from source code.

## 2. Program Overview

### 2.1 SPM823CL.CLP -- controller (65 lines)

Source header: program name SPM823CL, written 22 Sep 2004, programmer Janice Tay, "CL for SPM823". Sequence of operations:

1. Declare working variables: cancel/accept code (2 chars), run at date and time (6-digit packed), schedule date/time character forms, transaction code (2-digit packed), from and to dates (8-digit packed) and their character forms, job queue name (8 chars), and the option-lookup variables for MENU16.
2. CALL SPM823 with parameters: transaction code, date from, date to, run at date, run at time, cancel code.
3. If the cancel code is 'KA' (the user pressed Cmd 01 Return), end the program -- no option lookup, no job.
4. Read system option 8228 via MENU16; the option's alpha value (10 chars) becomes the job queue name.
5. Convert the code and the two dates to character strings.
6. If the run at date is not zero: submit the summary job with a scheduled date and time (SCDDATE/SCDTIME). Otherwise submit it immediately. The job command in both branches is: CALL PGM(SPM824JQ) PARM(code, date from, date to).
7. CALL MSGJOBQ with the job name to display the job submission notice.

No auth call is present anywhere in the controller (no SGM580, no GETUSR, no SGM527) -- see section 18.

### 2.2 SPM823.RPG -- selection program (322 lines)

Source header: program name SPM823, written 22 Sept 2004, programmer Janice Tay. Opens the display file SPM823FM (workstation) and the disk files MENUCTL, MENUPRF and GSTGLI (all read-only). The program is a single entry point with one screen loop and one initialisation subroutine (INIT). Logic order: header lookups (MENUCTL, then MENUPRF by user ID), INIT (title, system date, field clearing), then the screen loop: Cmd 01 cancel, Cmd 02 code search (GST508), the full validation chain, and Cmd 07 accept.

Column-7 audit of SPM823.RPG: 0 of 322 lines have '-' in column 7 (there is NO commented-out code); 71 lines have '*' in column 7 (documentation comments). Sequences 1-5 contain change-marker characters (for example '~', 's', '-') on several ACTIVE lines (lines 40, 59, 260, 268); with column 7 blank these are change markers, not comment markers -- verified per the fixed-format rule.

### 2.3 SPM823FM.DSPF -- selection display file (90 lines)

One record format SCRN1 on a 24 x 80 display. Fields and layout are in section 14. The record carries the PRINT keyword and control levels CF01, CF02 and CF07, but no printer file is associated with this module. The record text reads "Event performance reporting selection screen" -- a stale copy-paste label with no functional effect (the live title comes from the program).

## 3. Functional Specification

### 3.1 Controller behaviour (SPM823CL)

- The controller owns the job submission. It calls the selection program first and does nothing else until the selection program returns.
- Cancel short-circuit: if the selection program returns 'KA', the controller ends immediately; the option table is not even read.
- Job queue resolution: option 8228 is read through MENU16 (a simple chain on the OPTIONS file by option number). The option's alpha value is the target job queue name.
- Submission: one SBMJOB command shape in both branches -- CALL PGM(SPM824JQ) with the 3 character parameters (code 2 chars, date from 8 chars, date to 8 chars). The scheduled branch adds SCDDATE and SCDTIME from the run at date and time; the immediate branch has none.
- Notice: after the SBMJOB, MSGJOBQ is called with the job name ('SPM824JQ ' in the scheduled branch, 'SPM824JQ  ' in the immediate branch -- trailing-space difference only, cosmetic) to show the standard job submission notice screen.

### 3.2 Selection screen (SPM823, record SCRN1)

- Entry: chain MENUCTL with key value 1 to fetch the centered system name and the screen name (not-found is ignored); chain MENUPRF by the current user ID to read the user number (zero if no record); run INIT (title, system date with century, clear the code and date fields); display the screen.
- Field entry: GST Txn Code (2 digits, blank = all), Txn Date From (8 digits DDMMYYYY), Txn Date To (8 digits DDMMYYYY), Run at Date (8 digits DDMMYYYY), Run at Time (6 digits HHMMSS).
- Every screen pass clears the message area, resets the field-highlight indicators, re-runs the whole validation chain (section 6), and re-waits for input.
- Cmd 02 (Search Txn Code): calls GST508; a non-zero returned code is loaded into the GST Txn Code field and validation re-runs; a zero result keeps the existing value.
- Cmd 07 (Accept Selections): sets the return code to 'OK' and returns to the controller with the code and the dates (the dates have been converted to YYYYMMDD during validation).
- Cmd 01 (Return): sets the return code to 'KA' and returns.

### 3.3 Downstream job submission

The submitted job is: CALL PGM(SPM824JQ) PARM(<2-char code> <8-char date from YYYYMMDD> <8-char date to YYYYMMDD>) on the queue from option 8228. SPM824JQ is not staged: its content, output and file effects are: Unable to determine from source code.

## 4. Logical Application Structure

- CL layer: SPM823CL (one program; no subroutines; linear flow with two submission branches).
- RPG layer: SPM823 (one program; one screen; one validation chain; one BEGSR subroutine INIT). OPM fixed-format RPG (no ILE bindings).
- Utility layer: date utilities (DAT505, DAT506, DAT507, IDATE, DATCHG, DATGET, DATE10, SGM525), option lookup (MENU16), job notice (MSGJOBQ), code search (GST508).
- Batch layer: SPM824JQ, reached only through SBMJOB from the controller (Not found in staging).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects "School GST/GSP Summary By Wave" from the menu; the menu runs SPM823CL.
2. The controller calls SPM823, which builds the screen header (system name and screen name from the system control record; user number from the user preference record; current date and time from the system) and shows the selection screen with blank code and date fields.
3. The user enters the GST transaction code (or leaves it blank for all), the transaction date from and date to, and optionally a run at date and time. Cmd 02 can be used at any time to pick a code from the GST508 search screen.
4. On every screen pass the program validates: code existence and school-code range (only when a code is entered); both dates present, calendar-valid, year-in-range, from not after to; and, when a schedule was requested, the run at date (present, valid, in range, not in the past) and the run at time (present, complete, and after the current time when the date is today). Any failure shows the message and highlights the field(s); the user stays on the screen.
5. On Cmd 07 (Accept Selections), the selection program returns the code and the YYYYMMDD dates to the controller.
6. The controller reads option 8228 (job queue name) via MENU16 and submits SPM824JQ with the three parameters -- immediately when no run at date was given, or at the scheduled date and time otherwise.
7. MSGJOBQ displays the job submission notice; the module ends. If the user had pressed Cmd 01 (Return) in step 2, the controller simply ended in step 3-equivalent without reading options or submitting anything.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes SPM823CL] --> B[SPM823 opens the selection screen]
    B --> C{User action}
    C -->|Cmd 01 Return| D[Return cancel code to controller]
    D --> E[Controller ends - no job submitted]
    C -->|Cmd 02 Search Txn Code| F[Open GST508 code search screen]
    F --> G{Code selected}
    G -->|Yes| H[Load code into the GST Txn Code field]
    G -->|No| I[Keep the existing value]
    H --> J[Re-run all validations]
    I --> J
    C -->|Edit fields| J
    J --> K{All validations pass}
    K -->|No| L[Show error message and highlight field]
    L --> B
    K -->|Yes| M{Cmd 07 Accept Selections}
    M --> N[Return accepted code and dates]
    N --> O[Controller reads option 8228 for the job queue name]
    O --> P{Run at date entered}
    P -->|No| Q[Submit SPM824JQ to the job queue now]
    P -->|Yes| R[Schedule SPM824JQ at the run date and time]
    Q --> S[Show job submission notice via MSGJOBQ]
    R --> S
    S --> T[End of module]
```

## 6. Decision Logic

| # | Decision (business term) | Condition | True action | False action | Source (SPM823.RPG) |
|---|---|---|---|---|---|
| D1 | Cmd 01 pressed | key indicator for Cmd 01 equals 1 | Return cancel code 'KA', end | continue screen loop | 46-49 |
| D2 | Cmd 02 search returned a code | returned code not zero | load into GST Txn Code field | keep existing value | 55-57 |
| D3 | Code entered (not blank) | code not zero | run code checks D4-D5 | skip code checks | 62-74 |
| D4 | Code exists in GST transaction table | chain found the record | continue | error 01, highlight code | 63-68 |
| D5 | Code is a school GST code | code 60 or above | pass | error 11, highlight code | 69-73 |
| D6 | Date from entered | date from not zero | continue | error 06, highlight date from | 77-82 |
| D7 | Date from calendar-valid | SGM525 flag not error | continue | error 07, highlight date from | 90-98 |
| D8 | Date from year in range | DAT506 flag not error | continue | highlight date from, year-range message | 100-108 |
| D9 | Date to entered | date to not zero | continue | error 08, highlight date to | 111-116 |
| D10 | Date to calendar-valid | SGM525 flag not error | continue | error 09, highlight date to | 123-132 |
| D11 | Date to year in range | DAT506 flag not error | continue | highlight date to, year-range message | 133-142 |
| D12 | Date from not after date to | date to not less than date from | continue | error 10, highlight both dates | 144-149 |
| D13 | Schedule given | run at date or time not zero | run schedule checks D14-D22 | skip schedule checks | 154-159 |
| D14 | Run at date present | run at date not zero | continue | error 02, highlight run at date | 163-167 |
| D15 | Run at date calendar-valid | IDATE flag not error | continue | error 02, highlight run at date | 174-182 |
| D16 | Run at date year in range | DAT506 flag not error | continue | year-range message, highlight run at date | 187-195 |
| D17 | Run at date not in the past | century later, or same century and date not earlier than today | pass | error 03, highlight run at date | 208-219 |
| D18 | Run at time present | time not zero | continue | error 04, highlight run at time | 223-227 |
| D19 | Run at time in 00:00:00 to 23:59:59 | time not below zero and not above 235959 | continue | error 05, highlight run at time | 229-234 |
| D20 | Minutes component 00-59 | minutes not above 59 | continue | error 05, highlight run at time | 236-243 |
| D21 | Seconds component 00-59 | seconds not above 59 | continue | error 05, highlight run at time | 245-249 |
| D22 | Not earlier than now on the same day | not (same century and date as today with time below current system time) | pass | error 05, highlight run at time | 251-258 |
| D23 | Cmd 07 pressed | key indicator for Cmd 07 set | Return 'OK', end | re-wait at screen | 262-266 |

Controller decisions (SPM823CL.CLP): cancel code 'KA' -> end without job (lines 33-35); run at date zero -> immediate submission (line 51), otherwise scheduled submission (lines 52-57).

## 7. State Transitions

Selection program states:

| State | Entered by | Exits to |
|---|---|---|
| Awaiting input (screen displayed) | START pass after init | Validating (on any input or command) |
| Validating | every screen pass | Awaiting input (error shown) / Accepted (Cmd 07) / Cancelled (Cmd 01) |
| Accepted | Cmd 07 with all checks passed | (program ends, return code OK) |
| Cancelled | Cmd 01 | (program ends, return code KA) |

Controller states:

| State | Entered by | Exits to |
|---|---|---|
| Selection in progress | controller start | Selection ended (return from SPM823) |
| Cancelled | return code KA | (program ends, no job) |
| Job submitted now | return code OK and run at date zero | (notice shown, program ends) |
| Job scheduled | return code OK and run at date not zero | (notice shown, program ends) |

## 8. Business Rules


# School GST/GSP Summary By Wave
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School GST/GSP Summary By Wave** module (S No. S657) of the Yamaha Music (Asia) Music School Administration System.

- Module S No.: S657
- Menu name: School GST/GSP Summary By Wave
- Called program: SPM823CL (controller) -> SPM823 (selection program)
- Document standard: Business View v2
- Source basis: staged source only (no live AS/400 access). Where behaviour cannot be traced from staged source, this document states: "Unable to determine from source code."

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

The School GST/GSP Summary By Wave module is the selection and job-submission front end of the school GST/GSP summary report. When the user opens the module, a selection screen is presented on which the user may specify:

- a GST transaction code (blank means all school GST transaction codes),
- a transaction date from / date to range,
- an optional run at date and time (to schedule the report for later).

When the user accepts the selections, the controller submits the summary job (SPM824JQ) to the job queue named by system option 8228 -- either immediately, or at the requested run at date and time. The selection program itself performs no GST computation: it validates the selections and hands them to the downstream job. The summary job (SPM824JQ) is not present in the staged source, so the content, layout and file effects of the produced summary are: Unable to determine from source code.

The module belongs to the financial (SPM) family of the Music School Administration System and follows the family select-then-submit-job pattern: a CL controller, one selection RPG program, one display file, and a JQ batch program that does the actual reporting work.

## 2. How to Access This Module

- Menu entry: School GST/GSP Summary By Wave (S No. S657 in the module register).
- The menu calls the CL controller SPM823CL, which immediately opens the selection screen of program SPM823 (display file SPM823FM, record SCRN1).
- The screen shows the module title "School GST Summary By Wave", the system name (looked up from the system control table), the current system date and time, and the command line:
  - Cmd 01 = Return
  - Cmd 02 = Search Txn Code
  - Cmd 07 = Accept Selections
- No authentication program (SGM580, GETUSR or SGM527) is called anywhere in the staged entry point. Access is enforced by the calling menu and by IBM i object authority. This is a deviation from the family standard auth pattern and is flagged in section 9.

## 3. User Stories

Full stories (roles and acceptance criteria) are in `SPM823-User-Stories.md`. In summary:

- US-001: Open the GST/GSP summary selection screen
- US-002: Search for a GST transaction code
- US-003: Select all GST transaction codes (blank code)
- US-004: Receive immediate validation of the selections
- US-005: Schedule the summary job for a future date and time
- US-006: Submit the summary job for immediate execution
- US-007: Cancel without submitting a job
- US-008: See system context (system name, screen name, current date and time)

## 4. Business Rules

### BR-001: A blank GST transaction code means "all"
The GST transaction code field is optional; the screen labels it "(Blank For All)". If the field is left blank (zero), the existence and range checks are skipped and the summary job covers all school GST transaction codes.
Source: SPM823FM.DSPF line 89 ('(Blank For All)'); SPM823.RPG lines 62-74 (checks are guarded by the code-not-blank test).

### BR-002: An entered GST transaction code must exist in the GST transaction table
If a code is entered, it must match a record in the GST transaction table (GSTGLI); otherwise the message "GST Txn Code does not exist." is shown and the field is highlighted.
Source: SPM823.RPG lines 62-68 (chain on the GST transaction table; not-found path sets error 01).

### BR-003: Only school GST transaction codes (60 and above) are accepted
Even when a code exists in the GST transaction table, codes below 60 are rejected with "This is not School GST Txn Code.". Only codes 60-99 are valid in this module, which enforces the "School" scope of the report.
Source: SPM823.RPG lines 69-73 (code below 60 sets error 11).

### BR-004: Both transaction dates are mandatory
The transaction date from and date to fields must not be blank; each is checked with its own message ("Date from must not be blank." / "Date to must not be blank.").
Source: SPM823.RPG lines 77-82 (date from) and lines 111-116 (date to).

### BR-005: Transaction dates must be valid calendar dates in DD/MM/YYYY format
Each date is checked for calendar validity (day within the month, month 01-12, leap year handling). Invalid dates are rejected with "... must be in DDMMYYYY format."
Source: SPM823.RPG lines 90-98 and 123-132 (call to SGM525).

### BR-006: Transaction dates must fall within the system-wide valid year range
The year of each date must lie between the from and to years configured in system options 9911 and 9912. On failure the field is highlighted and the year-range message (supplied by the validation utility) is displayed.
Source: SPM823.RPG lines 100-108 and 133-142 (call to DAT506); DAT506.rpg lines 33-39 (options 9911/9912) and line 71 (message text).

### BR-007: Date from must not be after date to
The transaction date from must be on or before the transaction date to; otherwise "Date from must be <= Date To." is shown and both date fields are highlighted.
Source: SPM823.RPG lines 144-149.

### BR-008: The run at date and time are optional; blank means run now
If both the run at date and the run at time are blank, all scheduling validation is skipped and, on accept, the job is submitted immediately.
Source: SPM823.RPG lines 154-159 (skip path); SPM823CL.CLP line 51 (zero run at date takes the immediate submission branch).

### BR-009: A run at time requires a run at date
If a run at time is entered while the run at date is blank, "Invalid Run at Date entered." is shown.
Source: SPM823.RPG lines 163-167.

### BR-010: The run at date must be valid and not in the past
The run at date must be a valid calendar date, must lie within the system-wide valid year range, and must not be earlier than the current system date; otherwise "Invalid Run at Date entered." (or the year-range message) or "Run at Date cannot be before Current Date." is shown.
Source: SPM823.RPG lines 168-219 (date expansion, calendar validity, year range, comparison with the system century and date).

### BR-011: The run at time must be a complete, future time
The run at time may only be zero when the run at date is also blank ("Run at Time can only be 0 if the Run at Date is blank."). It must be a complete time between 00:00:00 and 23:59:59 with minutes and seconds no greater than 59 ("Invalid Run at Time entered."). If the run at date is today, the run at time must be later than the current system time.
Source: SPM823.RPG lines 223-258.

### BR-012: Cancelling the selections submits nothing
Pressing Cmd 01 (Return) ends the module with a cancel code. The controller detects the cancel code and exits without reading the option table and without submitting any job.
Source: SPM823.RPG lines 46-49 (cancel code set); SPM823CL.CLP lines 33-35 (cancel branch ends the program).

### BR-013: Accepting the selections submits the summary job to the configured job queue
On Cmd 07 (Accept Selections) the selection program returns the accepted code and dates. The controller looks up system option 8228 to obtain the target job queue name and submits job SPM824JQ to that queue -- immediately, or at the scheduled run at date and time.
Source: SPM823.RPG lines 262-266 (accept sets the OK code); SPM823CL.CLP lines 41-56 (option 8228 lookup; scheduled or immediate job submission).

### BR-014: The summary job receives the code and the date range in YYYYMMDD form
The controller passes to SPM824JQ the GST transaction code (00 when the field was blank, meaning all) and the transaction date from and date to converted to YYYYMMDD values.
Source: SPM823CL.CLP lines 47-56; SPM823.RPG lines 83-87 and 117-121 (date conversion of the from and to fields before accept).

### BR-015: The user's preference record is looked up but is not used for access control
At start-up the program chains the user preference file by the current user ID. If a record exists, the stored user number is read into a working variable; if not, the working variable is set to zero. The variable is not used for any further decision in the staged source, so this lookup has no observable effect on access or behaviour.
Source: SPM823.RPG lines 35-37.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu invokes SPM823CL] --> B[SPM823 opens the selection screen]
    B --> C{User action}
    C -->|Cmd 01 Return| D[Return cancel code to controller]
    D --> E[Controller ends - no job submitted]
    C -->|Cmd 02 Search Txn Code| F[Open GST508 code search screen]
    F --> G{Code selected}
    G -->|Yes| H[Load code into the GST Txn Code field]
    G -->|No| I[Keep the existing value]
    H --> J[Re-run all validations]
    I --> J
    C -->|Edit fields| J
    J --> K{All validations pass}
    K -->|No| L[Show error message and highlight field]
    L --> B
    K -->|Yes| M{Cmd 07 Accept Selections}
    M --> N[Return accepted code and dates]
    N --> O[Controller reads option 8228 for the job queue name]
    O --> P{Run at date entered}
    P -->|No| Q[Submit SPM824JQ to the job queue now]
    P -->|Yes| R[Schedule SPM824JQ at the run date and time]
    Q --> S[Show job submission notice via MSGJOBQ]
    R --> S
    S --> T[End of module]
```

## 6. Validation Rules

| # | Field | Rule | Message on failure |
|---|---|---|---|
| V1 | GST Txn Code | If not blank, the code must exist in the GST transaction table | GST Txn Code does not exist. |
| V2 | GST Txn Code | If not blank, the code must be 60 or above (a school GST code) | This is not School GST Txn Code. |
| V3 | Txn Date From | Must not be blank | Date from must not be blank. |
| V4 | Txn Date From | Must be a valid calendar date in DDMMYYYY format | Date from must be in DDMMYYYY format. |
| V5 | Txn Date From | Year must be within the system valid year range | Year-range message from the validation utility |
| V6 | Txn Date To | Must not be blank | Date to must not be blank. |
| V7 | Txn Date To | Must be a valid calendar date in DDMMYYYY format | Date to must be in DDMMYYYY format. |
| V8 | Txn Date To | Year must be within the system valid year range | Year-range message from the validation utility |
| V9 | Txn Date From / To | Date from must be on or before date to | Date from must be <= Date To. |
| V10 | Run at Date | Must be present if a run at time is entered | Invalid Run at Date entered. |
| V11 | Run at Date | Must be a valid calendar date within the valid year range | Invalid Run at Date entered. / year-range message |
| V12 | Run at Date | Must not be before the current system date | Run at Date cannot be before Current Date. |
| V13 | Run at Time | May only be zero if the run at date is blank | Run at Time can only be 0 if the Run at Date is blank. |
| V14 | Run at Time | Must be a complete time with minutes and seconds 00-59 | Invalid Run at Time entered. |
| V15 | Run at Date + Time | If the run at date is today, the time must be after the current system time | Invalid Run at Time entered. |

Validation runs on every screen pass: after any field change, after a Cmd 02 search return, and before Cmd 07 can succeed. On failure the message text is shown in the message area and the offending field(s) are highlighted; the user stays on the screen.

## 7. Data Entities

Business names, with the physical file name in parentheses:

- GST Transaction Table (GSTGLI) -- master of GST transaction codes with the journal description, the transaction wave, the GST type (input/output) and the G/L account numbers used for debit, credit and adjustment postings.
- System Option Table (OPTIONS) -- system configuration values; this module uses option 8228 (job queue name for the report) and options 9911/9912 (valid from/to year used by the year-range check).
- User Preference (MENUPRF) -- per-user default values (default menu, override output queue, override job queue, default G/L company, user number); looked up by user ID at start.
- System Control (MENUCTL) -- system name, centered system name and screen name used to build the screen header.

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM823 | SPM823CL | Selection screen and validation | Available (staged in module folder) |
| MENU16 | SPM823CL | Read system option 8228 to obtain the job queue name | Available (CTLSRC; staged copy in SST930 folder) |
| MSGJOBQ | SPM823CL | Show the job submission notice for SPM824JQ | Available (CTLSRC; staged in _SUBPROGRAMS) |
| SPM824JQ | SPM823CL (via SBMJOB) | Produce the GST/GSP summary | Not found |
| GST508 | SPM823 (Cmd 02) | Search screen for GST transaction codes; returns the selected code | Not found |
| DAT507 | SPM823 | Convert an 8-digit date between DDMMYYYY and YYYYMMDD | Available (CTLSRC) |
| SGM525 | SPM823 | Validate an 8-digit DDMMYYYY calendar date | Available (staged in _SUBPROGRAMS) |
| DAT506 | SPM823 | Validate that a date year is within the system valid year range (options 9911/9912) | Available (staged in _SUBPROGRAMS) |
| DAT505 | SPM823 | Expand a DDMMYYYY date into DDMMYY plus century (and vice versa) | Available (CTLSRC) |
| IDATE | SPM823 | Validate a 6-digit calendar date | Available (staged in _SUBPROGRAMS) |
| DATCHG | SPM823 | Convert the system date between SYS and YMD formats | Not found (staged as a 3-line placeholder) |
| DATGET | SPM823 | Retrieve the current system date | Not found (staged as a 3-line placeholder) |
| DATE10 | SPM823 | Return the current system date with century (DDMMYYYY) | Available (CTLSRC) |

Indirect calls observed in staged utility source: MENU13 (called by MSGJOBQ) -- Not found; DATGET, DATCHG and DAT505 (called by DATE10).

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM823FM | SPM823 | Selection display file (record SCRN1) | Available (staged in module folder) |
| MENUCTL | SPM823 | System name and screen name for the header | Available (staged in _SUBPROGRAMS; definition partial) |
| MENUPRF | SPM823 | User preference lookup by user ID | Available (staged in _SUBPROGRAMS) |
| GSTGLI | SPM823 | GST transaction table (code existence and school-code check) | Available (staged in _SUBPROGRAMS) |
| OPTIONS | MENU16, DAT506 | Option 8228 job queue; options 9911/9912 year range | Available (staged in _SUBPROGRAMS) |
| MSGJOBFM | MSGJOBQ | Display file for the job notice | Not found |

## 9. Security and Authorization

- The CL controller SPM823CL performs NO auth call: no SGM580, no GETUSR, no SGM527. This was verified against the full staged CL source (65 lines).
- Access is therefore enforced by the calling menu (menu-level program access control) and by IBM i object authority on the program and its files.
- Deviation flag: most SPM-family controllers in this system call an auth program (typically SGM580 with the program name) before opening the screen. SPM823CL does not. This is documented as an observed deviation, not as an error.
- The user ID is read from the system descriptor string (SDS) and used only for the informational user preference lookup (BR-015).

## 10. Error Messages

| No. | Text (as in source) | Trigger |
|---|---|---|
| Title | School GST Summary By Wave | Screen title |
| 01 | GST Txn Code does not exist. | Entered code not in the GST transaction table |
| 02 | Invalid Run at Date entered. | Run at date blank while a run at time is present; or run at date not a valid calendar date |
| 03 | Run at Date cannot be before Current Date. | Run at date earlier than the system date |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run at time zero while a run at date is present |
| 05 | Invalid Run at Time entered. | Run at time out of range, minutes or seconds above 59, or earlier than the current time on the same day |
| 06 | Date from must not be blank. | Txn date from blank |
| 07 | Date from must be in DDMMYYYY format. | Txn date from not a valid calendar date |
| 08 | Date to must not be blank. | Txn date to blank |
| 09 | Date to must be in DDMMYYYY format. | Txn date to not a valid calendar date |
| 10 | Date from must be <= Date To. | Date from after date to |
| 11 | This is not School GST Txn Code. | Entered code below 60 |

The year-range message for V5/V8/V11 is carried in the 34-character text "Year MUST be within [9911] and [9912]." supplied by DAT506.

## 11. Known Gaps and Business Risks

- SPM824JQ (the summary job) is Not found. The produced summary -- its content, its grouping by wave, its layout and any file updates -- is: Unable to determine from source code. The module's own source only proves that the job is submitted with the code and the date range.
- GST508 (the Cmd 02 code search) is Not found. Only its interface (returns a 2-digit code, zero if nothing was selected) is provable; the search screen layout is: Unable to determine from source code.
- DATGET and DATCHG are staged as 3-line placeholder stubs; their internal behaviour is: Unable to determine from source code. Only the interfaces used by this module (system date retrieval; SYS-to-YMD date conversion) are described, from the call sites.
- No auth call in the controller (see section 9). Any user with menu access and object authority can submit the summary job.
- The display file record text reads "Event performance reporting selection screen" -- a stale label copied from another module. The live screen title comes from the program ("School GST Summary By Wave"). No functional impact.
- The selection program clears the transaction code, date from and date to fields at initialisation even though the controller passes values in; in practice the screen always starts blank (the parameters exist primarily for the return path). Observed quirk, no functional impact found.
- The menu name says "GST/GSP", but the selection validates only against the GST transaction table (GSTGLI) and only codes 60 and above; how GSP items are covered by the downstream job is: Unable to determine from source code.

## 12. Considerations for Modernisation

- Re-introduce a standard auth call (or make an explicit menu-only enforcement decision) in the controller to align with the SPM family pattern.
- Consolidate the many small date utilities (DAT505, DAT506, DAT507, IDATE, DATCHG, DATE10, SGM525) into one date library with clear contracts; several overlap in behaviour.
- Replace the free-text option-based job queue lookup (option 8228) with a named, documented configuration item.
- The select-then-submit-job pattern can be replaced by a web service call to a reporting service, keeping the same validation rules (fully defined in section 6).
- Recover or re-document SPM824JQ and GST508 from the production system; without them the module can only be documented as a job-submission front end.
- Remove dead code: the end-of-loop of the Cmd 02 search loop is unreachable (the loop body always jumps back to the screen), and the user number working variable set at start is never used.

## 9. User Stories

# School GST/GSP Summary By Wave
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the School GST/GSP Summary By Wave module (S No. S657), written in plain business language. Every acceptance criterion is traceable to the staged source (SPM823CL.CLP, SPM823.RPG, SPM823FM.DSPF). Where a behaviour depends on a program that is not staged, the story states: Unable to determine from source code.

## Metadata

| Item | Value |
|---|---|
| Module | S657 -- School GST/GSP Summary By Wave |
| Primary program | SPM823 (selection) |
| Controller | SPM823CL |
| Menu | School GST/GSP Summary By Wave |
| Access level | No in-program auth; menu + IBM i object authority (deviation, see Functional Specification section 18) |
| Source files | SPM823CL.CLP (65 lines), SPM823.RPG (322 lines), SPM823FM.DSPF (90 lines) |
| Document standard | Business View v2 |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Selecting the summary parameters | US-001, US-002, US-003 |
| Epic 2: Validation of the selections | US-004 |
| Epic 3: Submitting the summary job | US-005, US-006, US-007 |
| Epic 4: System context on the screen | US-008 |

## How to Access This Module

Open the menu "School GST/GSP Summary By Wave". The controller SPM823CL opens the selection screen of SPM823. Commands: Cmd 01 = Return, Cmd 02 = Search Txn Code, Cmd 07 = Accept Selections.

## Epic 1: Selecting the summary parameters

### US-001 | Open the GST/GSP summary selection screen
As a school finance user, I want to open a selection screen that asks for a GST transaction code, a transaction date range and an optional run at date and time, so that I can request the school GST/GSP summary.

Acceptance criteria:
- The screen title reads "School GST Summary By Wave". (SPM823.RPG line 310)
- The screen shows the system name, the screen name, the current system date and time, the program ID and the command line (Cmd 01 / Cmd 02 / Cmd 07). (SPM823FM.DSPF lines 20-49)
- The GST Txn Code field is labelled "(Blank For All)" and starts blank. (SPM823FM.DSPF lines 39-48; SPM823.RPG lines 296-298)
- The date fields are prompted in DD/MM/YYYY format and the time field in HH:MM:SS format. (SPM823FM.DSPF lines 65-77)

### US-002 | Search for a GST transaction code
As a school finance user, I want to search for GST transaction codes from the selection screen, so that I do not have to type the code from memory.

Acceptance criteria:
- Pressing Cmd 02 (Search Txn Code) opens the GST transaction code search program (GST508). (SPM823.RPG lines 52-54)
- If the search returns a non-zero code, it is loaded into the GST Txn Code field and the screen re-validates. (SPM823.RPG lines 55-58)
- If the search returns no code (zero), the existing field value is kept. (SPM823.RPG lines 55-57)
- The layout of the search screen itself: Unable to determine from source code (GST508 is not staged).

### US-003 | Select all GST transaction codes
As a school finance user, I want to leave the GST Txn Code field blank, so that the summary covers all school GST transaction codes.

Acceptance criteria:
- A blank (zero) transaction code passes validation without the existence and range checks. (SPM823.RPG lines 62-74)
- On accept, the code is passed to the summary job as 00. (SPM823CL.CLP lines 47-56)

## Epic 2: Validation of the selections

### US-004 | Receive immediate validation of my selections
As a school finance user, I want my entries validated immediately with a clear message and a highlighted field, so that I do not submit a job with bad parameters.

Acceptance criteria (each maps to a business rule in the Business Rules Wiki):
- A non-blank code that is not in the GST transaction table is rejected: "GST Txn Code does not exist." (BR-002)
- A non-blank code below 60 is rejected: "This is not School GST Txn Code." (BR-003)
- Blank dates are rejected: "Date from must not be blank." / "Date to must not be blank." (BR-004)
- Non-calendar dates are rejected: "... must be in DDMMYYYY format." (BR-005)
- Out-of-range years are rejected with the year-range message and a highlighted field. (BR-006)
- A date from after the date to is rejected: "Date from must be <= Date To." (BR-007)
- Schedule entries are validated per BR-008 to BR-011.
- Validation runs on every screen pass, and Cmd 07 only succeeds when all checks pass. (SPM823.RPG lines 40-44, 262-266)

## Epic 3: Submitting the summary job

### US-005 | Schedule the summary job for a future date and time
As a school finance user, I want to set a run at date and time, so that the summary runs automatically later without me having to re-open the module.

Acceptance criteria:
- A valid future run at date and time is accepted. (BR-010, BR-011)
- On accept, the controller schedules job SPM824JQ on the configured job queue at the entered date and time. (SPM823CL.CLP lines 51-57)
- A past run at date is rejected: "Run at Date cannot be before Current Date." (BR-010)
- A run at time earlier than the current time on the same day is rejected: "Invalid Run at Time entered." (BR-011)

### US-006 | Submit the summary job for immediate execution
As a school finance user, I want to accept the selections without a run at date and time, so that the summary job starts now.

Acceptance criteria:
- With the run at date and time blank, all schedule validation is skipped. (SPM823.RPG lines 154-159)
- On accept, the controller submits SPM824JQ to the job queue named by system option 8228 immediately. (SPM823CL.CLP lines 41-45, 61-63)
- A job submission notice is displayed via MSGJOBQ. (SPM823CL.CLP lines 57, 63)
- The content of the produced summary: Unable to determine from source code (SPM824JQ is not staged).

### US-007 | Cancel without submitting a job
As a school finance user, I want to press Return to cancel, so that no job is submitted by mistake.

Acceptance criteria:
- Cmd 01 (Return) returns the cancel code 'KA' to the controller. (SPM823.RPG lines 46-49)
- The controller exits without submitting any job and without reading the option table. (SPM823CL.CLP lines 33-35)

## Epic 4: System context on the screen

### US-008 | See system context on the screen
As a school finance user, I want the screen to show which system I am in and the current date and time, so that I can confirm I am working in the right environment.

Acceptance criteria:
- The centered system name and the screen name come from the system control record (chained with key value 1); if the record is missing, the header areas are simply empty. (SPM823.RPG lines 31-33)
- The current system date (with century) and the current time are shown top right. (SPM823.RPG lines 274-307; SPM823FM.DSPF lines 24-31)
- The user preference record is looked up by user ID; the module behaviour does not depend on it. (BR-015)

## Known Gaps and Business Risks

- SPM824JQ and GST508 are Not found: the report content and the search screen layout are: Unable to determine from source code.
- No in-program auth (deviation from the SPM family pattern); see Business Rules Wiki section 9.
- DATGET and DATCHG are placeholder stubs in staging; only their call-site interfaces are documented.

## Considerations for Modernisation

- Add standard auth or an explicit access decision (see Business Rules Wiki section 12).
- Expose selection and job submission through a web service with the same validation rules.
- Consolidate the many small date utility programs into one date library.

## 9A. Embedded ERD (Business View)

# School GST/GSP Summary By Wave
## Entity Relationship Diagram (Business View)
> **Module:** School GST/GSP Summary By Wave (SPM823CL / SPM823)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPM823FM, MENUCTL, MENUPRF, GSTGLI, OPTIONS
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| GST Transaction | GSTGLI | GSTTCD (GST transaction code) | Read to validate that an entered code exists and is a school code (60 and above); carries the GST transaction wave used by the downstream summary |
| System Option | OPTIONS | Option number (CTLQS#) | Read by MENU16 (option 8228 = job queue name) and by DAT506 (options 9911/9912 = valid from/to year) |
| User Preference | MENUPRF | User ID (MENPRF) | Chained by user ID at start; the user number is read into a working variable (informational) |
| System Control | MENUCTL | Not determinable from the staged definition (file is chained with key value 1) | Supplies the centered system name and the screen name for the screen header |

Note: SPM823FM is a display file (not a database entity) and is documented in the Functional Specification section 14.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    GST_TRANSACTION {
        string GSTTransactionCode PK
        string JournalDescription
        string GSTTransactionWave
        string GSTTypeInputOutput
        string DebitMajorAccount
        string DebitMinorAccount
        string DebitStore
        string CreditMajorAccount
        string CreditMinorAccount
        string CreditStore
        string AdjustmentDebitMajor
        string AdjustmentDebitMinor
        string AdjustmentDebitStore
        string AdjustmentCreditMajor
        string AdjustmentCreditMinor
        string AdjustmentCreditStore
        string PrintGSTReportFlag
    }
    SYSTEM_OPTION {
        string OptionNumber PK
        string Description
        string OptionStatus
        string NumericValue
        string EditCode
        string AlphaValue
        string DateAdded
        string DateChanged
    }
    USER_PREFERENCE {
        string UserId PK
        string DefaultMenu
        string DefaultJobDescription
        string OverrideOutputQueue
        string OverrideJobQueue
        string DefaultGLCompany
        string UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName PK
        string CenteredSystemName
        string ShortName
        string ScreenName
        string FastpathUser01
        string FastpathUser02
    }
```

The four entities are independent lookup tables; see section 4 for the logical (non-keyed) associations.

## 3. Entity Definitions

### 3.1 GST Transaction (GSTGLI)

Key: GST transaction code. Staged definition header: "GST TRANSACTION FILE FOR G/L INTERFACE" (created 22 February 1994).

| Field | Type | Business meaning |
|---|---|---|
| GSTTCD | Numeric 2 0 | GST transaction code (key) |
| GSTTDS | Char 30 | Journal description of the transaction |
| GSTBCH | Numeric 2 0 | GST transaction wave |
| GSTTIO | Char 1 | GST type: I = input, O = output |
| GSTDMJ | Numeric 4 0 | GST debit major account |
| GSTDMI | Numeric 3 0 | GST debit minor account |
| GSTDSR | Numeric 3 0 | GST debit store number |
| GSTCMJ | Numeric 4 0 | GST credit major account |
| GSTCMI | Numeric 3 0 | GST credit minor account |
| GSTCSR | Numeric 3 0 | GST credit store number |
| GSTADM | Numeric 4 0 | GST adjustment debit major account |
| GSTADN | Numeric 3 0 | GST adjustment debit minor account |
| GSTADS | Numeric 3 0 | GST adjustment debit store |
| GSTACM | Numeric 4 0 | GST adjustment credit major account |
| GSTACN | Numeric 3 0 | GST adjustment credit minor account |
| GSTACS | Numeric 3 0 | GST adjustment credit store |
| GSTPRN | Char 1 | Print GST report Y/N |

### 3.2 System Option (OPTIONS)

Key: option number.

| Field | Type | Business meaning |
|---|---|---|
| CTLQS# | Numeric 4 0 | Option number (key) |
| CTLQDS | Char 60 | Option description |
| CTLQST | Char 1 | Option status |
| CTLQNV | Numeric 10 3 | Option numeric value |
| CTLQED | Char 1 | Option edit code |
| CTLQAL | Char 10 | Option alpha value (e.g. the job queue name for option 8228) |
| ADDCEN / CTLADD | Char 1 / Numeric 6 0 | Date added (century code plus DDMMYY) |
| CHGCEN / CTLCHG | Char 1 / Numeric 6 0 | Date changed (century code plus DDMMYY) |

Option numbers used by this module: 8228 (job queue for the GST/GSP summary job), 9911 (valid year from), 9912 (valid year to).

### 3.3 User Preference (MENUPRF)

Key: user ID (10 characters).

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User ID (key) |
| MENDEF | Char 6 | Default menu |
| MENJBD | Char 10 | Default job description |
| MENPRQ | Char 10 | Override output queue |
| MENUJQ | Char 10 | User's override job queue |
| MENCMP | Numeric 3 0 | Default G/L company |
| MENUSR | Numeric 5 0 | User number |

### 3.4 System Control (MENUCTL)

Key: not determinable from the staged definition (the staged file definition shows no key line); the selection program chains the file with the key value 1.

| Field | Type | Business meaning |
|---|---|---|
| CTLNAM | Char 40 | System name |
| CTLCTR | Char 40 | System name, centered (shown at the top of the screen) |
| CTLSHT | Char 10 | Short name |
| CTLSCR | Char 78 | Screen name (shown on the screen) |
| CTLUS1 - CTLUS5 | Char 10 each | Fast-path user 01 to 05 |

## 4. Relationship Descriptions

- There are no foreign-key relationships between the four entities; each is an independent lookup table keyed on its own identifier.
- GST Transaction: chained by the entered transaction code (SPM823.RPG lines 62-63). The wave field is the grouping key of the downstream summary report; the report program itself (SPM824JQ) is not staged, so its use of the wave is: Unable to determine from source code.
- System Option: chained by option number -- 8228 by MENU16 (from the controller), 9911 and 9912 by DAT506 (from the selection program's date validation).
- User Preference: chained by the current user ID (SPM823.RPG line 35); at most one record per user.
- System Control: chained with the key value 1 (SPM823.RPG line 32); one record is expected for the running system.

## 5. Key Design Notes

- GSTGLI is the GST transaction file for the G/L interface: each transaction code carries the debit, credit and adjustment G/L accounts and a two-digit transaction wave. The "By Wave" aspect of the report title comes from this wave field; the module's screen selects one code (or all), and the downstream job performs the wave-based summary.
- The selection program never writes to any file: all file access is read-only.
- OPTIONS is the single configuration source for both the report job queue (8228) and the valid year range (9911/9912).
- MENUPRF and MENUCTL are shared header/user files used by many menu-driven programs in the system.

## 6. Known Gaps and Migration Notes

- The staged MENUCTL definition appears partial (no key line visible); the key field used by the chain is: Unable to determine from source code.
- SPM824JQ and GST508 are not staged; no entity for the produced summary can be defined.
- For a modernisation: the four lookup tables map directly to reference tables; the option-driven job queue becomes an application setting; the wave grouping becomes a report parameter.

## 7. Diagram File Index

| Figure | File | Status |
|---|---|---|
| Figure 4 -- Entity Relationship Diagram | diagrams/fig4_erd.jpg | to be rendered separately (mermaid source in section 2) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Generated from staged source (Business View v2) |

## 10. Validation Rules

The same validation rules as Business Rules Wiki section 6 (V1-V15):

| # | Field | Rule | Message on failure |
|---|---|---|---|
| V1 | GST Txn Code | If not blank, the code must exist in the GST transaction table | GST Txn Code does not exist. |
| V2 | GST Txn Code | If not blank, the code must be 60 or above (a school GST code) | This is not School GST Txn Code. |
| V3 | Txn Date From | Must not be blank | Date from must not be blank. |
| V4 | Txn Date From | Must be a valid calendar date in DDMMYYYY format | Date from must be in DDMMYYYY format. |
| V5 | Txn Date From | Year must be within the system valid year range | Year-range message from the validation utility |
| V6 | Txn Date To | Must not be blank | Date to must not be blank. |
| V7 | Txn Date To | Must be a valid calendar date in DDMMYYYY format | Date to must be in DDMMYYYY format. |
| V8 | Txn Date To | Year must be within the system valid year range | Year-range message from the validation utility |
| V9 | Txn Date From / To | Date from must be on or before date to | Date from must be <= Date To. |
| V10 | Run at Date | Must be present if a run at time is entered | Invalid Run at Date entered. |
| V11 | Run at Date | Must be a valid calendar date within the valid year range | Invalid Run at Date entered. / year-range message |
| V12 | Run at Date | Must not be before the current system date | Run at Date cannot be before Current Date. |
| V13 | Run at Time | May only be zero if the run at date is blank | Run at Time can only be 0 if the Run at Date is blank. |
| V14 | Run at Time | Must be a complete time with minutes and seconds 00-59 | Invalid Run at Time entered. |
| V15 | Run at Date + Time | If the run at date is today, the time must be after the current system time | Invalid Run at Time entered. |

Mechanics: the message area is cleared and the highlight indicators reset on every pass at the START tag (lines 40-44); each failing check sets its field-highlight indicator(s) and (where applicable) the message text, then returns to the screen. Cmd 07 is only honoured on a pass where no failure occurred.

## 11. Business Objects

- Selection (transient, in the selection program): GST transaction code, transaction date from, transaction date to, run at date, run at time, return code (OK/KA).
- Job Submission (transient, in the controller): job queue name (from option 8228), job name SPM824JQ, the three job parameters (code, date from, date to), optional schedule date and time.
- GST Transaction (GSTGLI record): see ERD section 3.1 in section 9A.
- System Option (OPTIONS record): see ERD section 3.2 in section 9A.
- User Preference (MENUPRF record): see ERD section 3.3 in section 9A.
- System Control (MENUCTL record): see ERD section 3.4 in section 9A.

## 12. Database Analysis

### 12.1 GSTGLI -- GST Transaction Table

Opened keyed and read-only by SPM823. Chained once per pass when a code is entered (lines 62-63). Used for: code existence (BR-002) and the school-code range test (BR-003). The file is the GST transaction file for the G/L interface: each code carries the wave, the I/O type and the debit/credit/adjustment G/L accounts. The wave is the grouping key of the downstream summary (SPM824JQ -- Not found, so its exact use is: Unable to determine from source code). Field list: ERD 3.1 in section 9A.

### 12.2 OPTIONS -- System Option Table

Not opened by this module's own programs; accessed by the utilities MENU16 (option 8228, job queue name) and DAT506 (options 9911/9912, valid year range). Keyed by option number; read-only. Field list: ERD 3.2 in section 9A.

### 12.3 MENUPRF -- User Preference

Opened keyed and read-only by SPM823. Chained once at start by the current user ID (line 35). The user number is copied to a working variable when found; zero when not found (lines 36-37). No further use in the staged source. Field list: ERD 3.3 in section 9A.

### 12.4 MENUCTL -- System Control

Opened (not keyed in the F-spec) and read by SPM823. Chained once at start with the key value 1 (line 32); not-found (indicator 99) is silently ignored. Supplies the centered system name and the screen name for the header. Field list: ERD 3.4 in section 9A.

### 12.5 ERD Diagram

> **Figure 4 -- Entity Relationship Diagram**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full ERD (entity overview, diagram, definitions, relationships, design notes) is embedded in section 9A. The mermaid source is repeated here for the figure:

```mermaid
erDiagram
    GST_TRANSACTION {
        string GSTTransactionCode PK
        string JournalDescription
        string GSTTransactionWave
        string GSTTypeInputOutput
        string DebitMajorAccount
        string DebitMinorAccount
        string DebitStore
        string CreditMajorAccount
        string CreditMinorAccount
        string CreditStore
        string AdjustmentDebitMajor
        string AdjustmentDebitMinor
        string AdjustmentDebitStore
        string AdjustmentCreditMajor
        string AdjustmentCreditMinor
        string AdjustmentCreditStore
        string PrintGSTReportFlag
    }
    SYSTEM_OPTION {
        string OptionNumber PK
        string Description
        string OptionStatus
        string NumericValue
        string EditCode
        string AlphaValue
        string DateAdded
        string DateChanged
    }
    USER_PREFERENCE {
        string UserId PK
        string DefaultMenu
        string DefaultJobDescription
        string OverrideOutputQueue
        string OverrideJobQueue
        string DefaultGLCompany
        string UserNumber
    }
    SYSTEM_CONTROL {
        string SystemName PK
        string CenteredSystemName
        string ShortName
        string ScreenName
        string FastpathUser01
        string FastpathUser02
    }
```

## 13. Data Flow

1. User input -> selection screen fields (code, dates, schedule).
2. Selection program -> GSTGLI (read, code checks); -> OPTIONS (read, via DAT506 year-range checks and, in the controller, via MENU16 option 8228); -> MENUPRF (read, user number); -> MENUCTL (read, header names); -> GST508 (Cmd 02 code search, returns a code).
3. Selection program -> controller: return code plus code and YYYYMMDD dates (via the parameter list).
4. Controller -> job queue (from option 8228): submitted job SPM824JQ with the three parameters, immediate or scheduled.
5. Controller -> MSGJOBQ -> user: job submission notice screen.

No file is written by any staged program in this module. All downstream file effects belong to SPM824JQ: Unable to determine from source code.

## 14. User Interface Analysis

Display file SPM823FM, record SCRN1 (24 x 80, MSGLOC 24, CHGINPDFT CS, KEEP).

| Field / label | Position (row,col) | Size | Attribute | Purpose |
|---|---|---|---|---|
| 'SPM823' label | 1,3 | 6 | constant | Program ID shown top left |
| System name (centered) | 1,20 | 40 | output | From MENUCTL (centered system name) |
| 'Date:' label | 1,65 | 5 | constant | Header date prompt |
| System date | 1,71 | 8 | output, DD/MM/YYYY display | Current system date with century |
| 'Time:' label | 2,65 | 5 | constant | Header time prompt |
| System time | 2,71 | 6 | output | Current system time |
| Error message | 21,10 | 60 | output, high light on error | Validation message area |
| Screen name | 22,2 | 78 | output | From MENUCTL (screen name) |
| 'Cmd 01 = Return' | 23,2 | 17 | constant | Command help |
| 'Cmd 02 = Search Txn Code' | 23,24 | 23 | constant | Command help |
| 'Cmd 07 = Accept Selections' | 23,54 | 25 | constant | Command help |
| 'GST Txn Code.:' label | 6,10 | 14 | constant | Field label |
| Screen title | 2,20 | 40 | output | "School GST Summary By Wave" |
| GST Txn Code | 6,25 | 2 (numeric, zero decimals) | input/output | The selected code; highlight on indicators 21; labelled "(Blank For All)" at 6,29 |
| 'Txn Date From:' label | 9,10 | 14 | constant | Field label |
| Txn Date From | 9,25 | 8 (numeric, zero decimals) | input/output | From date DDMMYYYY; highlight on indicator 23 |
| 'To' label | 9,37 | 2 | constant | Separator |
| Txn Date To | 9,41 | 8 (numeric, zero decimals) | input/output | To date DDMMYYYY; highlight on indicator 24 |
| 'Run at Date.......:' label | 13,10 | 17 | constant | Field label; format hint "(DD/MM/YYYY)" at 13,42 |
| Run at Date | 13,30 | 8 (numeric, zero decimals) | input/output | Schedule date DDMMYYYY; highlight on indicator 31 |
| 'Run at Time.......:' label | 15,10 | 17 | constant | Field label; format hint "(HH:MM:SS)" at 15,42 |
| Run at Time | 15,30 | 6 (numeric, zero decimals) | input/output | Schedule time HHMMSS; highlight on indicator 32 |

Indicators: 21 (code highlight), 23 (date from highlight), 24 (date to highlight), 31 (run at date highlight), 32 (run at time highlight) drive the display-file subfield attributes; indicator 25 is a numeric indicator initialised to zero at the START tag.

## 15. Reports

This module produces no report of its own. It submits the SPM824JQ summary job; the report content, layout and output of that job are: Unable to determine from source code. The only on-screen output besides the selection screen is the standard job submission notice shown by MSGJOBQ (MSGJOBQ displays a single-message screen via its own display file MSGJOBFM -- Not found in staging).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Role in this module | Availability |
|---|---|---|
| SPM823 | Selection and validation (called by the controller) | Available (staged in module folder) |
| MENU16 | Option lookup (8228 -> job queue name) | Available (CTLSRC) |
| MSGJOBQ | Job submission notice | Available (CTLSRC) |
| SPM824JQ | Summary job (submitted via SBMJOB) | Not found |
| GST508 | GST transaction code search (Cmd 02) | Not found |
| DAT507 | Date conversion DDMMYYYY <-> YYYYMMDD | Available (CTLSRC) |
| SGM525 | DDMMYYYY calendar-date validation | Available (staged in _SUBPROGRAMS) |
| DAT506 | Year-range validation (options 9911/9912) | Available (staged in _SUBPROGRAMS) |
| DAT505 | DDMMYYYY <-> DDMMYY plus century expansion | Available (CTLSRC) |
| IDATE | 6-digit calendar-date validation | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date format conversion (SYS <-> YMD) | Not found (staged as a 3-line placeholder) |
| DATGET | System date retrieval | Not found (staged as a 3-line placeholder) |
| DATE10 | System date with century | Available (CTLSRC) |
| MENU13 | Screen header (callee of MSGJOBQ) | Not found |

### 16.2 Display Files

| File | Used by | Availability |
|---|---|---|
| SPM823FM | SPM823 | Available (staged in module folder) |
| MSGJOBFM | MSGJOBQ | Not found |

## 17. Error Handling

- Display-level errors: message text plus field highlight; the user re-enters. No program abort on validation failure.
- Chain not-found handling: MENUCTL (silently ignored, header areas stay empty); MENUPRF (working variable set to zero); GSTGLI (error 01 shown).
- No message-sending statements and no recovery routines in the staged source; an unhandled exception (for example a file unavailable at runtime) ends the job by default system behaviour.
- The controller has no error handling around the SBMJOB/MSGJOBQ calls; failure there ends the controller job.

## 18. Security

- No auth call in SPM823CL (verified against the full 65-line staged CL source): no SGM580, no GETUSR, no SGM527.
- Access is enforced by the calling menu and by IBM i object authority on the program and its files.
- Deviation flag: the SPM family standard is an auth call in the controller before the screen opens; SPM823CL deviates from it. Documented as an observed deviation, not as an error.
- The user ID (from the system descriptor string) is used only for the informational MENUPRF lookup (BR-015).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu] --> A[SPM823CL]
    A --> B[SPM823]
    A --> C[MENU16]
    A --> D[MSGJOBQ]
    A -.SBMJOB.-> E[SPM824JQ - Not found]
    B --> F[GST508 - Not found]
    B --> G[DAT507]
    B --> H[SGM525]
    B --> I[DAT506]
    B --> J[DAT505]
    B --> K[IDATE]
    B --> L[DATCHG - placeholder stub]
    B --> M2[DATGET - placeholder stub]
    B --> N[DATE10]
    C --> O[OPTIONS file]
    I --> O
    N --> G2[DATGET]
    N --> G3[DATCHG]
    N --> G4[DAT505]
    D --> P2[DATE10]
    D --> Q2[MENU13 - Not found]
    B --> R2[MENUCTL file]
    B --> R3[MENUPRF file]
    B --> R4[GSTGLI file]
    B --> R5[SPM823FM display file]
```

Hierarchy table:

| Level | Program | Caller | Callee role |
|---|---|---|---|
| 0 | Calling menu | user | entry |
| 1 | SPM823CL | menu | controller |
| 2 | SPM823 | SPM823CL | selection |
| 2 | MENU16 | SPM823CL | option lookup |
| 2 | MSGJOBQ | SPM823CL | job notice |
| 2 | SPM824JQ | SPM823CL (SBMJOB) | summary job (Not found) |
| 3 | GST508 | SPM823 | code search (Not found) |
| 3 | DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET, DATE10 | SPM823 | date utilities |
| 3 | DATE10, MENU13 | MSGJOBQ | header/notice support |
| 3 | DATGET, DATCHG, DAT505 | DATE10 | date utilities |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    A[SPM823CL controller] --> B[SPM823 selection RPG]
    A --> C[MENU16 option lookup]
    A --> D[MSGJOBQ job notice]
    A -.SBMJOB.-> E[SPM824JQ summary job - Not found]
    B --> F[SPM823FM display file]
    B --> G[MENUCTL file]
    B --> H[MENUPRF file]
    B --> I[GSTGLI file]
    B --> J[GST508 code search - Not found]
    B --> K[DAT507 date conversion]
    B --> L[SGM525 date format check]
    B --> M[DAT506 year range check]
    B --> N[DAT505 date expansion]
    B --> O[IDATE date validation]
    B --> P[DATCHG - placeholder]
    B --> Q[DATGET - placeholder]
    B --> R[DATE10 system date with century]
    C --> S[OPTIONS file]
    M --> S
    D --> T[MSGJOBFM display file - Not found]
```

## 21. Logical Architecture

- Entry: menu-driven (IBM i menu system) into the CL controller.
- Synchronous layer: controller -> selection RPG -> display file and read-only lookup files; utility programs for date handling and option lookup.
- Asynchronous layer: SBMJOB to a configured job queue (option 8228) carrying the summary job SPM824JQ; immediate or scheduled.
- Platform: OPM, fixed-format RPG and CL; no ILE bindings, no journaling, no file writes anywhere in the staged module.
- Configuration: system option table (job queue 8228; year range 9911/9912).

## 22. Diagram Index

| Figure | Subject | Section | File (to be rendered separately) |
|---|---|---|---|
| Figure 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | Entity Relationship Diagram | 12.5 / 9A | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Low. The selection program is 322 lines with a single screen, a linear validation chain and one initialisation subroutine. The controller is 65 lines of linear CL. No subfiles, no report writer in-module, no complex data structures.

### 23.2 Notable Patterns

- Select-then-submit-job batch pattern with an option-driven job queue (family pattern; the option number 8228 is module-specific).
- The parameter list between controller and selection program is used in both directions (menu defaults in, accepted values out). In practice the in-direction is neutralised because the initialisation subroutine clears the code, date from and date to fields at start (lines 296-298), so the screen always starts blank.
- The two-field Z-ADD form at lines 36 and 237: line 36 copies the user number from the preference record into the working variable (when the record is found); line 237 extracts the seconds component of the packed HHMMSS time by field truncation (the last two digits of the packed time). The minutes component is derived at line 236 by integer division of the packed time by 100, truncated to the last two digits (the minute component). Both are then checked to be 59 or less.
- Display subfield highlighting via indicators 21/23/24/31/32; indicator 25 is a numeric indicator initialised to zero at the START tag.
- The scheduled-submission branch uses SCDDATE/SCDTIME on SBMJOB; the immediate branch is the same SBMJOB without scheduling.

### 23.3 Missing Documentation

- SPM824JQ (the summary job), GST508 (the code search), MENU13 and MSGJOBFM are not staged at all.
- DATGET and DATCHG are staged as 3-line placeholder stubs: interfaces only.
- The staged MENUCTL file definition is partial (no key line visible).
- No PRTF/JQ companions are staged with this module (unlike most listing modules in this batch, which stage their JQ and print members).

### 23.4 Commented-out / removed code

- Column-7 audit of SPM823.RPG: 0 of 322 lines have '-' in column 7 -- there is NO commented-out code. 71 lines are '*' comments (documentation).
- Sequences 1-5 contain change-marker characters ('~' at lines 40/260/268, 's' at lines 15/60/168/173/238/244/250/259, '-' at line 59) with column 7 blank: these mark ACTIVE code lines (verified against the column-7 rule), not removed code.
- SPM823CL.CLP line 37 is a CL comment "/* GOTO INTERACT */" -- no disabled CL statements beyond it.
- The display file record text "Event performance reporting selection screen" is a stale copy-paste label (no functional effect).
- The Cmd 02 search loop (lines 52-59) ends with an unreachable end-of-loop: the loop body always jumps back to the screen.
- Trailing-space difference in the MSGJOBQ job name between the scheduled ('SPM824JQ ', one space) and immediate ('SPM824JQ  ', two spaces) branches -- cosmetic.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Availability | Notes |
|---|---|---|---|
| SPM823FM | Display file | Available | Staged in module folder |
| GSTGLI | Physical file | Available | Staged in _SUBPROGRAMS |
| MENUPRF | Physical file | Available | Staged in _SUBPROGRAMS |
| MENUCTL | Physical file | Available | Staged in _SUBPROGRAMS; definition partial |
| OPTIONS | Physical file | Available | Staged in _SUBPROGRAMS (used via MENU16/DAT506) |
| MSGJOBFM | Display file | Not found | Declared by MSGJOBQ only |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SPM823CL | Controller | Available (staged in module folder) |
| SPM823 | Selection | Available (staged in module folder) |
| SPM824JQ | Summary job | Not found |
| GST508 | Code search | Not found |
| MENU16 | Option lookup | Available (CTLSRC) |
| MSGJOBQ | Job notice | Available (CTLSRC) |
| MENU13 | Header (callee of MSGJOBQ) | Not found |
| DAT507 | Date conversion | Available (CTLSRC) |
| DATE10 | System date with century | Available (CTLSRC) |
| DAT505 | Date expansion | Available (CTLSRC) |
| DAT506 | Year-range check | Available (staged in _SUBPROGRAMS) |
| SGM525 | Date format check | Available (staged in _SUBPROGRAMS) |
| IDATE | Date validation | Available (staged in _SUBPROGRAMS) |
| DATCHG | Date conversion | Not found (staged as a 3-line placeholder) |
| DATGET | System date retrieval | Not found (staged as a 3-line placeholder) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM823FM | Available |
| MSGJOBFM | Not found |

### A.4 Printer Files

None used by this module.

### A.5 Summary

Total dependencies: 15 programs, 6 files (including display files). Not found: SPM824JQ, GST508, MENU13, DATGET, DATCHG, MSGJOBFM (6 items). All Not-found items are listed in the Known Gaps sections with "Unable to determine from source code." for their unprovable behaviour.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM823CL.CLP | 65 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823CL.CLP |
| SPM823.RPG | 322 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823.RPG |
| SPM823FM.DSPF | 90 | 01_SOURCE_FILE\SPM823CL_School_GSTGSP_Summary_By_Wave\SPM823FM.DSPF |

Full text of all three files is in the staged source folder; per the batch standard this md-only build does not reproduce the listings.

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| v2 Business View | December 2026 | Built from staged source per S601_S765_DOC_BUILD_INSTRUCTIONS.md (sections 9-11) and the S401_S450 shared standard (sections 1-8). md-only build; diagrams are mermaid source blocks, images to be rendered separately. |

## Appendix D: Program Call Matrix

### SPM823CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM823 | Open the selection screen | Module folder |
| MENU16 | Read option 8228 (job queue name) | SST930 folder (staged copy) |
| MSGJOBQ | Job submission notice | _SUBPROGRAMS\MSGJOBQ |
| SPM824JQ (via SBMJOB) | Summary job | Not found |

### SPM823.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| GST508 | Cmd 02 code search | Not found |
| DAT507 | DDMMYYYY to YYYYMMDD date conversion (x3: from, to, header date) | _SUBPROGRAMS |
| SGM525 | Date format validation (x2: from, to) | _SUBPROGRAMS |
| DAT506 | Year-range validation (x3: from, to, run at date) | _SUBPROGRAMS |
| DAT505 | Expand run at date DDMMYYYY to DDMMYY plus century | _SUBPROGRAMS |
| IDATE | Run at date calendar validation | _SUBPROGRAMS |
| DATCHG | System date conversion SYS to YMD (x2) | _SUBPROGRAMS (3-line placeholder) |
| DATGET | System date retrieval | _SUBPROGRAMS (3-line placeholder) |
| DATE10 | System date with century for the screen header | _SUBPROGRAMS |
