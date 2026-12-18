# SXM697 -- Exam Result/Comments Download
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| fig1_process_flow.jpg | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| fig2_component_graph.jpg | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3_call_hierarchy.jpg | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4_erd.jpg | diagrams/fig4_erd.jpg | to be rendered separately | Sections 9A and 12 |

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

Exam Result/Comments Download is a selection and submission front-end. The user picks one
examination code (or uses the multi-exam search), enters the exam period (YYYYMM) and an
optional run date/time. On Accept the selected exam number is recorded in a session-private
work-file member and the controller submits the download batch job SXM698JQ -- immediately or
scheduled -- on the job queue resolved from menu option 8228, then messages the job queue.
Cancel zaps the work member so nothing is kept.

### 1.1 Source Files Analyzed

| File | Staged path | Role |
|---|---|---|
| SXM697CL.CLP | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\ | Controller (work member, screen call, job submit) |
| SXM697.RPG | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\ | Selection screen program (354 lines) |
| SXM697FM.DSPF | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\ | Display file (SCRN1 selection screen) |

### 1.2 Scope

In scope: the selection screen, its validations, the work-file write and the job submission
flow. Out of scope: SXM698JQ (download job, not staged), SXM566 (multi-exam search, not
staged), MBRGET/ADDMBR/ZAPMBR internals (placeholders, classified Not found).

## 2. Program Overview

### 2.1 SXM697CL (controller)

Obtains a member name (MBRGET), adds it to WRKDPT (ADDMBR) and overrides WRKDPT to it
(SHARE *YES). Calls SXM697 with exam period, selection flag, run date, run time and a return
code. On 'CANCEL' it deletes overrides and zaps the member. On 'ACCEPT' it resolves the job
queue via MENU16 (option 8228), submits SXM698JQ (immediately, or scheduled with
SCDDATE/SCDTIME when a run date was given) and calls MSGJOBQ. Overrides are deleted on every
path.

### 2.2 SXM697 (selection program)

OPM RPG. Entry parameters: exam period (out), selection flag (in/out), run date, run time,
return code (out). Reads MENUCTL/MENUPRF, initialises (system date via DATGET/DATCHG/DATE10/
DAT507), and presents SCRN1. Cmd 03 calls SXM566 for multi-exam selection (protects the code
field when 'Y'). Validation covers exam code existence (SGMEXML1), exam period (mandatory,
YYYYMM via SGM525, <= system month) and the optional run date/time (DAT505/IDATE/DAT506/
DATCHG checks). On Accept, WRTDTA writes the selected exam number to WRKDPT (chain-before-
write, single mode only) and returns 'ACCEPT'.

### 2.3 SXM697FM (display file)

SCRN1 ("Event performance reporting selection screen"): exam code input (protected in multi
mode), exam name output, exam period YYYYMM input, run date DD/MM/YYYY and run time
HH:MM:SS inputs, error line, help "Cmd 01 = Return", "Cmd 03 = Multi Exam",
"Cmd 07 = Accept Selections".

## 3. Functional Specification

### 3.1 Initialisation
Chain MENUCTL; chain MENUPRF by user id for the user number (0 if absent -- unused). INIT
clears fields, sets the title from the TTL table, retrieves the system date (DATGET +
DATCHG to YMD + century) and the system year-month (DATE10 + DAT507).

### 3.2 Commands
- Cmd 01: return code 'CANCEL', end.
- Cmd 03: call SXM566 (blank, selection flag); 'Y' -> multi-selected: protect the code
  field, show "Multi-selected"; else single mode, reset flag to 'N'.
- Cmd 07 (Accept): validate, then WRTDTA and return 'ACCEPT'.

### 3.3 Validation
Exam code (single mode, not protected): must chain in SGMEXML1 (error 01); blank shows
"(Blank = all)". Exam period: mandatory (02), valid YYYYMM (SGM525, 03), <= system month
(04). Run date/time: both zero -> skip (immediate); time without date -> 06; date checked by
DAT505/IDATE (06) and DAT506 year range (06), not before today (07); time zero -> 08,
out-of-range or minutes/seconds > 59 -> 09, earlier than system time when the date is today
-> 09.

### 3.4 Work-file write (WRTDTA)
Single mode only: blank code -> flag 'N'; valid code -> flag 'Y', exam number from the
master, department fields zeroed, write WRKDPT only if the exam number is not already
present. Multi mode: skipped (SXM566 handled the selection).

### 3.5 Submission (CLP)
MENU16(8228) returns the job queue; SBMJOB SXM698JQ with (selection flag, exam period,
member), scheduled when a run date is present; MSGJOBQ messages the queue; DLTOVR *ALL.

## 4. Logical Application Structure

- Controller CLP (work member lifecycle + submit) -> selection RPG -> single-format display
  file.
- Subroutines: INIT, CHKEXM, WRTDTA.
- One update file (WRKDPT, session member); SGMEXML1/MENUCTL/MENUPRF read-only.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller prepares the session work member and shows the selection screen. The user
enters an exam code (or multi-selects), the exam period and optionally a run date/time. On
Accept the program validates everything, records the selection and returns 'ACCEPT'; the
controller submits the download job immediately or scheduled and messages the queue. Cmd 01
cancels and the work member is zapped.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Cancel | Cmd 01 | 'CANCEL', CLP zaps member |
| Multi mode | SXM566 returns 'Y' | Code field protected; write skipped |
| Code check | SGMEXML1 chain fails | error 01 |
| Period | blank / invalid / future | errors 02 / 03 / 04 |
| Run schedule | both zero | skip validation (immediate) |
| Time without date | run date = 0, time <> 0 | error 06 |
| Date checks | invalid format/year or before today | errors 06 / 07 |
| Time checks | zero / out of range / past (today) | errors 08 / 09 |
| Accept | all pass | WRTDTA, 'ACCEPT', submit job |
| Work write | single mode, valid non-blank code, not present | write WRKDPT |

## 7. State Transitions

Screen states: initial, error redisplay, multi-selected (protected), accepted (job
submitted), cancelled (member zapped). The work member transitions: created (ADDMBR) ->
written (Accept) -> zapped (Cancel) or consumed by SXM698JQ.

## 8. Business Rules

### BR-001: The controller has no SGM580 authority check
Unlike most menu modules, SXM697CL performs NO SGM580 (or any other) authority check before
running the selection screen; access control relies on menu entry and IBM i object authority.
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
Source: SXM697.RPG CHKEXM lines 280-298; WRTDTA lines 271-273.

### BR-005: Multi-exam mode write-protects the code field
Cmd 03 opens the multi-exam search (SXM566). If it returns the 'Y' multi-selected flag, the
exam-code field becomes protected/read-only and the screen shows "Multi-selected"; the
work-file write step is then skipped (the multi-selection was handled by the search program).
Source: SXM697.RPG lines 59-72, 253-275.

### BR-006: The selected exam code is written to the work file on Accept
On Accept (Cmd 07), if in single mode with a non-blank, valid code, the program resolves the
exam number from the master, sets the selection flag to 'Y' and writes a WRKDPT record
(exam number; department/sub-department/class fields zeroed) -- but only if that exam number
is not already present (chain-before-write).
Source: SXM697.RPG WRTDTA lines 250-276.

### BR-007: The exam period is mandatory, YYYYMM, and not in the future
The exam period must be entered (error 02), must be a valid YYYYMM date (SGM525, error 03)
and must not be later than the current system year-month (error 04).
Source: SXM697.RPG lines 77-124.

### BR-008: Run date/time are optional but must be internally consistent
If both run date and run time are zero, validation is skipped (immediate run). Otherwise: a
run time without a run date raises error 06; the date must pass DAT505/IDATE format and
DAT506 year-range checks (error 06) and must not be before the current date (error 07); the
time must be non-zero (error 08), within 00:00:00-23:59:59 with minutes and seconds <= 59
(error 09), and if the date is today the time must not be earlier than the system time
(error 09).
Source: SXM697.RPG lines 126-233.

### BR-009: Accept submits the download job
On Accept the program sets the return code to 'ACCEPT' and returns. The CLP then resolves the
job queue from menu option 8228 (MENU16) and submits SXM698JQ with the selection flag, exam
period and work-file member -- immediately when no run date was given, otherwise scheduled
with SCDDATE/SCDTIME -- and calls MSGJOBQ to message the job queue.
Source: SXM697.RPG lines 237-241; SXM697CL.CLP lines 45-71.

### BR-010: Overrides are always cleaned up
The CLP deletes all file overrides (DLTOVR *ALL) at the end of every path.
Source: SXM697CL.CLP lines 38, 73.

## 9. User Stories

### US-001 | Select one examination code for download
As an examination administration user, I want to pick one examination code and period for the
result/comments download, so that the batch processes only the exam I choose.
Acceptance criteria: code must exist (error 01); blank allowed = all (flag 'N', no row
written); period mandatory/valid/YYYYMM/not future (errors 02-04); on Accept a valid code is
written to the session work file (flag 'Y', chain-before-write).

### US-002 | Multi-select exam codes
As an examination administration user, I want to select several exam codes at once, so that
I can download a group of exams in one run.
Acceptance criteria: Cmd 03 calls SXM566; 'Y' protects the code field and shows
"Multi-selected"; the local work-file write is skipped; otherwise single mode resumes.

### US-003 | Schedule the download run
As an examination administration user, I want to schedule the download for a future date and
time, so that it runs outside working hours.
Acceptance criteria: both blank = immediate; time without date = error 06; date valid and
not before today (06/07); time non-zero, in range, not past when today (08/09); Accept
submits SXM698JQ scheduled via SCDDATE/SCDTIME on the MENU16(8228) job queue and messages it.

### US-004 | Cancel without keeping a selection
As an examination administration user, I want Cancel to leave no trace, so that an abandoned
selection is never downloaded.
Acceptance criteria: Cmd 01 returns 'CANCEL'; overrides deleted; work member zapped; no job
submitted.

### US-005 | Have the selection validated before submission
As an examination administration user, I want every field validated before the job is
submitted, so that the download job never runs with an invalid period or schedule.
Acceptance criteria: Accept reachable only when all validations pass; work write after
validation, single mode only; overrides removed on every CLP path.

## 9A. Embedded ERD (Business View)

> **Module:** Exam Result/Comments Download (SXM697CL / SXM697)
> **Physical Files:** SGMEXM (via SGMEXML1), WRKDPT, MENUCTL, MENUPRF

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Examination Master | SGMEXM (logical SGMEXML1) | Exam code | Validation of the entered exam code; exam number and name |
| Download Selection | WRKDPT (session member) | Exam number | Records the exam code selected for download; handed to job SXM698JQ |
| Menu Control | MENUCTL | Control record | Screen header/footer text |
| Menu Profile | MENUPRF | User id | Signed-on user number (resolved but unused for checks) |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    EXAMINATION_MASTER ||--o| DOWNLOAD_SELECTION : "selected for download"
    MENU_PROFILE ||--|| SCREEN_SESSION : "session user resolved"
    EXAMINATION_MASTER {
        string ExamCode "entered code, validated"
        string ExamNumber "written to selection"
        string ExamName "shown on screen"
    }
    DOWNLOAD_SELECTION {
        string ExamNumber "key, written once per code"
        string SelectionFlag "Y when a code was selected"
        string DeptFields "zeroed, purpose undocumented"
    }
    MENU_PROFILE {
        string UserId "signed-on user"
        string UserNumber "resolved, unused"
    }
    SCREEN_SESSION {
        date ExamPeriod "YYYYMM, validated"
        date RunDate "optional schedule date"
        time RunTime "optional schedule time"
        string ReturnCode "CANCEL or ACCEPT"
    }
```

### 9A.3 Entity Definitions

#### Examination Master (SGMEXM via SGMEXML1)

| Field | Type | Business meaning |
|---|---|---|
| Exam code | Char (8) | Entered value; chained for existence validation |
| Exam number | Numeric | Written to the download selection on Accept |
| Exam name | Char (40) | Shown beside the code field |

#### Download Selection (WRKDPT)

| Field | Type | Business meaning |
|---|---|---|
| Exam number | Numeric | Key; a row is written only when not already present |
| Selection flag | Char | 'Y' when a single code was selected, 'N' when blank (all) |
| Department / sub-department / class fields | Numeric | Written as zero; intended purpose unable to be determined from source code |
| Member name | (override) | One private member per session; zapped on Cancel |

#### Menu Control (MENUCTL) / Menu Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Controller / screen text | Char | Screen strip and footer |
| User id / user number | Char / Numeric | Signed-on user resolution; no check uses it in this module |

### 9A.4 Relationship Descriptions

- Each selected **Exam Code** from the **Examination Master** produces at most one
  **Download Selection** row (chain-before-write on the exam number).
- The **Download Selection** member is consumed by the submitted job SXM698JQ (not staged);
  the hand-off is by member name passed as a parameter.
- The **Menu Profile** user is resolved at start-up but no relationship beyond resolution is
  exercised.

### 9A.5 Key Design Notes

- WRKDPT is the only update file, and it is overridden to a session-private member created
  by the CLP (MBRGET / ADDMBR / OVRDBF); Cancel zaps it (ZAPMBR).
- The program is a pure selection/submission front-end: it writes no exam data itself.
- Multi-exam mode (flag 'Y' returned by SXM566) bypasses the local work-file write entirely.

## 10. Validation Rules

| Input | Rule | Error |
|---|---|---|
| Exam code | Single mode: must exist in SGMEXML1; blank allowed (= all) | 01 |
| Exam period | Mandatory; valid YYYYMM; <= system month | 02 / 03 / 04 |
| Run date | Optional; both zero = immediate; else valid, in year range, not before today | 06 / 07 |
| Run time | Zero only when run date blank; range 00:00:00-23:59:59; not past when today | 08 / 09 |

## 11. Business Objects

- Selection session (exam period, code/flag, run date/time, return code).
- Session work member in WRKDPT (0..n selected exam numbers).
- Error message table (ERR, 9 messages) and description table (DSC, 3 hints).

## 12. Database Analysis

### 12.1 SGMEXM via SGMEXML1 (Examination Master)
Read-only chain by exam code for validation, name and exam number.

### 12.2 WRKDPT (Download Selection)
UPDATE (write). Session-private member via override; chain-before-write on exam number;
zapped on Cancel; consumed by SXM698JQ.

### 12.3 MENUCTL / MENUPRF
Read-only. MENUCTL control record; MENUPRF chain resolves the user number (unused).

### 12.4 ERD Diagram
See section 9A.2 (fig4 mermaid source) and the standalone ERD document.

## 13. Data Flow

Signed-on user -> MENUPRF (unused). Exam code -> SGMEXML1 validation -> WRKDPT member
(Accept). Period + run schedule -> validation -> CLP parameters -> SXM698JQ job (via member
name). MENU16(8228) -> job queue -> SBMJOB + MSGJOBQ.

## 14. User Interface Analysis

### 14.1 SCRN1 (selection screen)
"Exam Code" input (write-protected in multi mode, green when protected), exam name output,
"Exam Period" (YYYY/MM edit) input, "Schedule Run Date" (DD/MM/YYYY) and "Schedule Run
Time" (HH:MM:SS) inputs, date/time header, error line (red), title "Exam Result/Comments
Download". Help: "Cmd 01 = Return", "Cmd 03 = Multi Exam", "Cmd 07 = Accept Selections".

## 15. Reports

None in this module. The downloaded result/comments report is produced by SXM698JQ (not
staged): "Unable to determine from source code."

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Callee | Parameters | Purpose | Where |
|---|---|---|---|
| MBRGET | member name out | Work member name | Not found (stub) |
| ADDMBR | 'WRKDPT', member | Add member | Not found (stub) |
| ZAPMBR | 'WRKDPT', member | Zap on cancel | Not found (stub) |
| SXM697 | period, flag, run date, run time, return code | Selection screen | Own module |
| SXM566 | blanks, selection flag | Multi-exam search | Not found |
| MENU16 | 8228, outputs incl. job queue | Job-queue lookup | Available (CTLSRC) |
| SXM698JQ | flag, period, member (+ SCDDATE/SCDTIME) | Download job | Not found |
| MSGJOBQ | 'SXM698JQ' | Message the queue | Available (CTLSRC) |
| DATGET / DATCHG / DATE10 | dates | System date handling | Available (CTLSRC) |
| DAT505 / DAT506 / IDATE / SGM525 | dates | Date validation | Available |

### 16.2 Display Files

SXM697FM (SCRN1) as described in section 14.

## 17. Error Handling

Validation failures set indicators 23/29/41/42 and move ERR text (01-09, plus DAT506's own
message for the run-date year range) to the error line; the screen redisplays. Cancel and
Accept are the only exits; the CLP guarantees override cleanup on all paths.

## 18. Security

- No SGM580 or other authority check in the CLP (documented verbatim; control gap flagged).
- User number resolved from MENUPRF but unused for any check.
- Writes limited to the session-private WRKDPT member; zapped on Cancel.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Examination menu] --> CLP[SXM697CL]
    CLP --> MBR[MBRGET ADDMBR OVRDBF - Not found stubs]
    CLP --> PGM[SXM697]
    PGM --> SXM566[SXM566 multi exam search - not staged]
    PGM --> DATE[DATGET DATCHG DATE10 DAT505 DAT506 IDATE SGM525]
    CLP --> M16[MENU16 job queue lookup]
    CLP --> JOB[SXM698JQ download job - not staged]
    CLP --> MSG[MSGJOBQ message queue]
    CLP --> ZAP[ZAPMBR on cancel - Not found stub]
```

| Level | Program | Role |
|---|---|---|
| 0 | SXM697CL | Controller / submitter |
| 1 | SXM697 | Selection screen |
| 2 | SXM566, date utilities, MENU16, SXM698JQ, MSGJOBQ, MBRGET/ADDMBR/ZAPMBR | Utilities and callees |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    CLP[SXM697CL] --> RPG[SXM697]
    RPG --> DSPF[SXM697FM]
    RPG --> F1[(SGMEXML1)]
    CLP --> F2[(WRKDPT session member)]
    RPG --> F3[(MENUCTL MENUPRF)]
    CLP --> U1[MENU16 MSGJOBQ]
    RPG --> U2[Date utilities]
    CLP --> C1[SXM698JQ]
    RPG --> C2[SXM566]
```

## 21. Logical Architecture

Presentation: SCRN1. Application: selection RPG (3 subroutines) + CLP submit logic. Data: one
read master, one session work file, two menu files. Security: none enforced beyond object
authority. The module is a thin front-end to batch job SXM698JQ.

## 22. Diagram Index

| Figure | Title | Location |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Sections 9A.2 and 12.4 |

## 23. Technical Observations

### 23.1 Code Complexity
The run-date/time validation block (lines 126-233) performs five sequential utility checks
with century handling; it is linear but repetitive.

### 23.2 Notable Patterns
- Session-private work member via MBRGET/ADDMBR/OVRDBF/ZAPMBR (member-override pattern).
- Return-code handshake ('CANCEL  ' / 'ACCEPT  ', 8 chars) between RPG and CLP.
- MENU16 option 8228 as the job-queue resolution convention.

### 23.3 Missing Documentation
- SXM698JQ (download job) and SXM566 (multi-exam search): not staged, no README entries --
  behaviour "Unable to determine from source code." beyond call parameters.
- MBRGET / ADDMBR / ZAPMBR: placeholder stubs, classified Not found per batch rules.
- Physical definitions of SGMEXM, WRKDPT, MENUCTL, MENUPRF not staged.

### 23.4 Commented-out / removed code
- Line 43: `/* GOTO INTERACT */` commented out in the CLP.
- Lines 45-51 comment block: the original option-retrieval comment retained above MENU16.
- ERR message 05 ("Exam Code is not valid.") is unreachable in current logic.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| SGMEXM (via SGMEXML1) | Read | Available |
| WRKDPT | UPDATE (session member) | Available |
| MENUCTL, MENUPRF | Read | Available |

### A.2 Programs

| Program | Availability |
|---|---|
| MENU16, MSGJOBQ, DATGET, DATCHG, DATE10 | Available (CTLSRC) |
| DAT505, DAT506, IDATE, SGM525 | Available |
| MBRGET, ADDMBR, ZAPMBR | Not found |
| SXM566, SXM698JQ | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SXM697FM | Available |

### A.4 Printer Files

None.

### A.5 Summary

12 programs referenced, 4 database files (1 updated), 1 display file. Five dependencies
(MBRGET, ADDMBR, ZAPMBR, SXM566, SXM698JQ) are Not found in staging and are listed under
Known Gaps.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SXM697.RPG | 354 | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\SXM697.RPG |
| SXM697CL.CLP | 74 | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\SXM697CL.CLP |
| SXM697FM.DSPF | 85 | 01_SOURCE_FILE\SXM697_Exam_Result_Comments_Download\SXM697FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| 2.0 | December 2026 | Business View v2 build from S401_S450_DOC_BUILD_INSTRUCTIONS.md |

## Appendix D: Program Call Matrix

### SXM697CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | Work member name | Not found (stub) |
| ADDMBR | Add WRKDPT member | Not found (stub) |
| SXM697 | Selection screen | Own folder |
| ZAPMBR | Zap member on cancel | Not found (stub) |
| MENU16 | Job-queue lookup (8228) | CTLSRC (available) |
| SXM698JQ | Download job (SBMJOB) | Not found |
| MSGJOBQ | Message the job queue | CTLSRC (available) |

### SXM697.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| SXM566 | Multi-exam search | Not found |
| DATGET / DATCHG / DATE10 | System date | CTLSRC (available) |
| DAT507 | Date conversion | CTLSRC (available) |
| DAT505 / DAT506 / IDATE | Date validation | _SUBPROGRAMS |
| SGM525 | YYYYMMDD validity | _SUBPROGRAMS\SGM525.rpg |