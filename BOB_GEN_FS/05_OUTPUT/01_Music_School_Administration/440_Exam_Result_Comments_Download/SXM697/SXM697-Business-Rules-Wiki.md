# Exam Result/Comments Download
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

This wiki describes the business rules governing the **Exam Result/Comments Download** module
(SXM697CL / SXM697 / SXM697FM). It is written for business users, auditors and analysts.
All statements are traceable to the staged source files listed in section 8.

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

Exam Result/Comments Download is a selection screen that lets a user choose which examination
code(s) and exam period to include in a result/comments download, and optionally schedule a
run date and time. The chosen examination code is recorded in a private work-file member; on
Accept the controller submits the download batch job (SXM698JQ) -- immediately, or scheduled
for the entered run date/time -- on the job queue resolved from menu option 8228, and messages
the job queue. Cancelling wipes the work-file member so no selection is kept.

Source: SXM697.RPG header (written 29 Jun 2022 by Janice Tay -- "To allow user to
multi-select Exam Code"); SXM697CL.CLP header (29 Jun 2022).

## 2. How to Access This Module

- Start SXM697CL from the examination menu. The CLP prepares a private work-file member
  (MBRGET member name, ADDMBR into WRKDPT, override), then runs the selection screen.
- Screen fields: Exam Code (input), exam name (output), Exam Period (YYYYMM, input),
  Schedule Run Date (DD/MM/YYYY) and Schedule Run Time (HH:MM:SS) (inputs).
- Commands: "Cmd 01 = Return", "Cmd 03 = Multi Exam", "Cmd 07 = Accept Selections".

Source: SXM697CL.CLP lines 30-35; SXM697FM.DSPF SCRN1.

## 3. User Stories

- US-001: Select one examination code for download
- US-002: Multi-select exam codes
- US-003: Schedule the download run
- US-004: Cancel without keeping a selection
- US-005: Have the selection validated before submission

See `SXM697-User-Stories.md` for the full acceptance criteria.

## 4. Business Rules

### BR-001: The controller has no SGM580 authority check
Unlike most menu modules, SXM697CL performs NO SGM580 (or any other) authority check before
running the selection screen; access control relies on menu entry and IBM i object authority.
This is documented verbatim from the CLP, which contains only MBRGET/ADDMBR/override, the
SXM697 call, and the submit logic.
Source: SXM697CL.CLP lines 30-35 (no SGM580 call present).

### BR-002: Each session gets a private work-file member
The CLP obtains a member name (MBRGET), adds it to the work file WRKDPT (ADDMBR) and
overrides WRKDPT to that member (SHARE *YES), so selections are isolated per session.
Source: SXM697CL.CLP lines 30-32.

### BR-003: Cancel discards the selection
If the user returns with Cmd 01, the program sets the return code to 'CANCEL' and the CLP
deletes all overrides and zaps the work-file member (ZAPMBR) so nothing is downloaded.
Source: SXM697.RPG lines 54-57; SXM697CL.CLP lines 37-41.

### BR-004: A single exam code must exist in the examination master
When the exam-code field is editable (single mode), the entered code is chained against the
examination master logical (SGMEXML1); a missing code raises error 01 "Examination code does
not exist, please check." A blank code with single-select is allowed and sets the selection
flag to 'N' (description hint: "Blank = all").
Source: SXM697.RPG CHKEXM lines 280-298; ERR line 346; WRTDTA lines 271-273.

### BR-005: Multi-exam mode write-protects the code field
Cmd 03 opens the multi-exam search (SXM566). If it returns the 'Y' multi-selected flag, the
exam-code field becomes protected/read-only and the screen shows "Multi-selected"; the
work-file write step is then skipped (the multi-selection was handled by the search program).
Source: SXM697.RPG lines 59-72, 253-275; DSC table line 344.

### BR-006: The selected exam code is written to the work file on Accept
On Accept (Cmd 07), if in single mode with a non-blank, valid code, the program resolves the
exam number from the master, sets the selection flag to 'Y' and writes a WRKDPT record
(exam number; department/sub-department/class fields zeroed) -- but only if that exam number
is not already present (chain-before-write).
Source: SXM697.RPG WRTDTA lines 250-276.

### BR-007: The exam period is mandatory, YYYYMM, and not in the future
The exam period must be entered (error 02), must be a valid YYYYMM date (SGM525, error 03)
and must not be later than the current system year-month (error 04).
Source: SXM697.RPG lines 77-124; ERR lines 347-349.

### BR-008: Run date/time are optional but must be internally consistent
If both run date and run time are zero, validation is skipped (immediate run). Otherwise: a
run time without a run date raises error 06; the date must pass DAT505/IDATE format and
DAT506 year-range checks (error 06) and must not be before the current date (error 07); the
time must be non-zero (error 08), within 00:00:00-23:59:59 with minutes and seconds <= 59
(error 09), and if the date is today the time must not be earlier than the system time
(error 09).
Source: SXM697.RPG lines 126-233; ERR lines 351-354.

### BR-009: Accept submits the download job
On Accept the program sets the return code to 'ACCEPT' and returns. The CLP then resolves the
job queue from menu option 8228 (MENU16) and submits SXM698JQ with the selection flag, exam
period and work-file member -- immediately when no run date was given, otherwise scheduled
with SCDDATE/SCDTIME -- and calls MSGJOBQ to message the job queue.
Source: SXM697.RPG lines 237-241; SXM697CL.CLP lines 45-71.

### BR-010: Overrides are always cleaned up
The CLP deletes all file overrides (DLTOVR *ALL) at the end of every path.
Source: SXM697CL.CLP lines 38, 73.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start via SXM697CL] --> B[Prepare private WRKDPT member and override]
    B --> C[Selection screen: exam code, period, run date time]
    C --> D{User command}
    D -- Cmd01 Return --> E[Return CANCEL, CLP zaps work member]
    E --> Z[End]
    D -- Cmd03 Multi Exam --> F[Call SXM566 multi-exam search]
    F --> G{Multi selected}
    G -- yes --> H[Protect exam code field, skip work write]
    G -- no --> C
    D -- Cmd07 Accept --> I{Validate code, period, run date time}
    I -- error --> C
    I -- valid --> J[Write selected exam code to WRKDPT if single mode]
    J --> K[Return ACCEPT]
    K --> L[CLP resolves job queue via MENU16 8228]
    L --> M{Run date given}
    M -- no --> N[Submit SXM698JQ now, message job queue]
    M -- yes --> O[Submit SXM698JQ scheduled at date time, message job queue]
    N --> Z
    O --> Z
```

## 6. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Exam code | Single mode: must exist in SGMEXML1; blank allowed (= all) | 01 Examination code does not exist, please check. |
| Exam period | Mandatory; valid YYYYMM; <= system month | 02 / 03 / 04 |
| Run date | Optional; both zero = immediate; else valid date, year in range, not before today | 06 / 07 |
| Run time | Zero only when run date blank; 00:00:00-23:59:59; mins/secs <= 59; not past if today | 08 / 09 |

## 7. Data Entities

- **Examination Master** (SGMEXM via logical SGMEXML1) -- exam code validation and name.
- **Download Selection Work File** (WRKDPT, per-session member) -- the selected exam number(s).
- **Menu Control / Menu Profile** (MENUCTL, MENUPRF) -- screen strip; signed-on user number
  resolved but not used for any check in this module.
- **System Tables** (via date utilities) -- none beyond date handling.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| MBRGET | Generate work-file member name | Not found (staged stub only) |
| ADDMBR | Add member to WRKDPT | Not found (staged stub only) |
| ZAPMBR | Zap member on cancel | Not found (staged stub only) |
| SXM697 | Selection screen | Available (own module) |
| SXM566 | Multi-exam search popup | Not found |
| SXM698JQ | Download batch job | Not found |
| MENU16 | Job-queue lookup for option 8228 | Available (CTLSRC) |
| MSGJOBQ | Message the job queue | Available (CTLSRC) |
| DATGET / DATCHG / DATE10 | System date handling | Available (CTLSRC) |
| DAT505 / DAT506 / IDATE | Date format / year-range validation | Available |
| SGM525 | YYYYMMDD validity check | Available |

### Database Files Used

| File | Access |
|---|---|
| SGMEXML1 (logical on SGMEXM) | Read (chain) |
| WRKDPT | UPDATE (write selected rows; member overridden per session) |
| MENUCTL, MENUPRF | Read |

## 9. Security and Authorization

- No SGM580 or other authority check exists in SXM697CL -- documented verbatim; access
  control depends on menu placement and IBM i object authority.
- The signed-on user number is resolved (MENUPRF chain) but is not used for any check in the
  program.
- Writes are limited to the session-private WRKDPT member; cancel zaps it.

## 10. Error Messages

| No. | Message (verbatim) |
|---|---|
| 01 | Examination code does not exist, please check. |
| 02 | Exam period must not be blank. |
| 03 | Exam period must be YYYYMM format. |
| 04 | Exam period must be <= system month. |
| 05 | Exam Code is not valid. |
| 06 | Invalid Run at Date entered. |
| 07 | Run at Date cannot be before Current Date. |
| 08 | Run at Time can only be 0 if the Run at Date is blank. |
| 09 | Invalid Run at Time entered. |

Message 05 ("Exam Code is not valid.") is defined in the ERR table but no current logic path
raises it. DAT506's own error text (passed through as ERROR) can also surface for the run-date
year-range failure.

## 11. Known Gaps and Business Risks

- **SXM698JQ is not staged** -- the actual download job's behaviour is undocumented:
  "Unable to determine from source code." beyond its parameters (selection flag, exam period
  member).
- **SXM566 is not staged** -- the multi-exam search popup is undocumented beyond returning
  the 'Y' multi-selected flag.
- **MBRGET, ADDMBR, ZAPMBR** have staged placeholder files but are classified Not found per
  the batch instructions; their behaviour is taken from the CLP call interface only.
- No authority check in the CLP (BR-001) -- a control gap to raise with business owners.
- The exam number written to WRKDPT zeroes the department/sub-department/class fields; their
  intended values cannot be determined from source code.
- ERR message 05 is unreachable.

## 12. Considerations for Modernisation

- Add an authority check to the CLP (align with the SGM580 family pattern) or document the
  deliberate omission.
- Replace the MBRGET/ADDMBR/OVRDBF/ZAPMBR work-member pattern with a temp-table or job-scoped
  object design.
- Externalise error messages; remove or wire up message 05.
- Document the 8228 menu-option job-queue convention.