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
