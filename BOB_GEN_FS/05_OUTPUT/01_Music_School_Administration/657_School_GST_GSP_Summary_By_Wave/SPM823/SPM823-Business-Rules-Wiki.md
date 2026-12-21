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
