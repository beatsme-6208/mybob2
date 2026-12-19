# SEN533 -- Enrol Download By Sel Course(3Yrs)
## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File Name | Status | Mermaid Source Location |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 (also in Business Rules Wiki section 5) |
| fig2 component graph | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A (also in SEN533-ERD.md) |

---

## Table of Contents

1. [Executive Summary](#1-executive-summary)
2. [Program Overview](#2-program-overview)
3. [Functional Specification](#3-functional-specification)
4. [Logical Application Structure](#4-logical-application-structure)
5. [Process Flow](#5-process-flow)
6. [Decision Logic](#6-decision-logic)
7. [State Transitions](#7-state-transitions)
8. [Business Rules](#8-business-rules)
9. [User Stories](#9-user-stories)
9A. [Embedded ERD (Business View)](#9a-embedded-erd-business-view)
10. [Validation Rules](#10-validation-rules)
11. [Business Objects](#11-business-objects)
12. [Database Analysis](#12-database-analysis)
13. [Data Flow](#13-data-flow)
14. [User Interface Analysis](#14-user-interface-analysis)
15. [Reports](#15-reports)
16. [External Interfaces](#16-external-interfaces)
17. [Error Handling](#17-error-handling)
18. [Security](#18-security)
19. [Program Call Hierarchy](#19-program-call-hierarchy)
20. [Component Dependency Diagram](#20-component-dependency-diagram)
21. [Logical Architecture](#21-logical-architecture)
22. [Diagram Index](#22-diagram-index)
23. [Technical Observations](#23-technical-observations)
- [Appendix A: Dependency Inventory](#appendix-a-dependency-inventory)
- [Appendix B: Source Code Listing](#appendix-b-source-code-listing)
- [Appendix C: Prompt Version History](#appendix-c-prompt-version-history)
- [Appendix D: Program Call Matrix](#appendix-d-program-call-matrix)

---

## 1. Executive Summary

### 1.1 Source Files Analyzed

| File | Type | Staged Path |
|---|---|---|
| SEN533.RPG | OPM RPG interactive program | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533.RPG |
| SEN533CL.CLP | CL controller | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533CL.CLP |
| SEN533JQ.CLP | CL batch job program | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533JQ.CLP |
| SEN533FM.DSPF | Display file (SCRN1) | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533FM.DSPF |

### 1.2 Scope

The module lets an authorised School User (level 1+) select an "as at" month, see the
computed 36-month extract window, optionally schedule the run, and submit a background
job that extracts three years of enrolment data for a fixed set of group-class course
codes, converts it to CSV, and e-mails it to a configured recipient. Companion
extraction programs SEN534/SEN535/SEN536 and the CSV/e-mail utilities are not staged;
their internal behaviour is marked "Unable to determine from source code."

---

## 2. Program Overview

### 2.1 SEN533CL.CLP (CL controller)

1. Declares variables for the SGM580 gate, the selection parameters, and job-queue
   retrieval.
2. RTVUSRPRF to obtain the current user profile; CALL SGM580 with ('SCH', user, 1, 0,
   user-level, 'SEN533', cancel-code, screen-number, special-level). If the cancel
   code is not 'OK', the program ends.
3. CALL SEN533 (RPG) with period from/to, run-at date, run-at time, and cancel code.
4. If cancel code 'KA' (Return), end.
5. CHGVAR &CTLQS 8228; CALL MENU16 to retrieve the configured batch job-queue name.
6. If run-at date is 0: goto SCREEN1 (immediate submission). Otherwise schedule:
   SBMJOB CALL SEN533JQ with SCDDATE/SCDTIME, job name SEN335JQ (sic), then
   `CALL MSGJOBQ 'SEN533JQ '` (see Technical Observations 23.4), then END.
7. SCREEN1: SBMJOB CALL SEN533JQ (immediate), job name SEN533JQ; CALL MSGJOBQ
   'SEN533JQ  '; END.

### 2.2 SEN533.RPG (interactive program)

Parameters: period from YM, period to YM, run-at date, run-at time, cancel code.

- Opens/chains MENUCTL (header), chains MENUPRF by user ID to the registered number.
- EXSR INIT: system date (DATGET/DATCHG), screen date with century (DAT508),
  system YM (DAT507 then divide by 100).
- CALL SGM670 to check the user has an e-mail address (Y/N flag).
- Main loop on SCRN1 (EXFMT):
  - Cmd 01 (KA): cancel code 'KA', end.
  - E-mail check: if flag not 'Y', show ERR,8, redraw.
  - As At Month: blank -> ERR,1; convert to first-of-month date; SGM525 format check
    -> ERR,2; DAT506 year-range check -> utility message.
  - (Disabled) As At Month <= system month check (ERR,3; commented out 30/12/2024).
  - Compute Period From = As At Month - 35 with month-borrow loop; Period To = As At
    Month. (Disabled) Period From >= 202001 check (ERR,9; commented out 06/02/2025).
  - Run-at date/time validation (ERR,4..ERR,7) unless both are zero (SKIP tag).
  - Cmd 07 (KG): cancel code 'OK', end.

### 2.3 SEN533JQ.CLP (batch job program)

Parameters: period from YM (char), period to YM (char).

1. MBRGET -> unique member; ADDMBR on WRKERP and WORKF999; ADDLFMBR on WRKERPL1.
2. OVRDBF WRKERP, WRKERPL1, WORKF999 to the member (SHARE(*YES)).
3. CALL SEN534 (period params), CALL SEN535 (period params), CALL SEN536 (title).
4. DEV567 (title, 'CSV', member) -- convert work data to CSV.
5. DEV584 (title, 'CSV', member, email, msg text 1, msg text 2) -- prepare e-mail.
6. DEV568 (member, 'MSG', doc, option 36) -> message stream file name; CPYTOIMPF
   WORKF999 member to that stream (*ADD, *CRLF, *FIXED).
7. DEV568 (member, 'CSV', doc, option 37) -> attachment stream file name; CPYTOIMPF
   (*PCASCII, *LF).
8. MONMSG CPF2817 -> goto END (skip mail if stream file absent).
9. MENU55 option 200 -> mail target; option 214 -> attachment target.
10. SMLFTPC1 (msg file, mail target, 'CSV', attach file, attach target) -- FTP to mail
    server.
11. END: DLTOVR FILE(*ALL); ZAPMBR on WORKF999, WRKERPL1, WRKERP.

### 2.4 SEN533FM.DSPF (selection screen)

Record format SCRN1, 24x80. Fields: control centre (row 1), title (row 2), error
(row 21, 60 chars), control string (row 22), As At Month (row 9, 6-digit numeric,
EDTCDE(4)), system date (row 1), Run at Date (row 16, 8-digit DMY), Run at Time
(row 18, 6-digit HHS), Period From / To (row 11, output, pink). Command keys: CF01
Return, CF07 Accept Selections. The screen text also carries the fixed course-code
scope labels "For Course Code: ... Group Class" (APPLE/NMW/MW/YJCN/JNC/ANC and
JSACN/SSACN/NJAC/NAXC/YNP).

---

## 3. Functional Specification

### 3.1 Authentication Gate (controller)

The controller resolves the current user, calls SGM580 (school-user gate, USRGRP
'SCH', minimum level 1, program 'SEN533'). A non-'OK' result ends the module
silently. On success the interactive program runs.

### 3.2 Selection Screen (SCRN1)

The user enters the As At Month (YYYYMM). Optional: Run at Date (DD/MM/YYYY) and Run
at Time (HH:MM:SS). The screen displays the fixed group-class course scope and the
system date. Cmd 01 returns; Cmd 07 accepts.

### 3.3 Validation and Period Computation

On Cmd 07 the program validates e-mail presence, month presence/format/range, and
run date/time. Period From is derived as As At Month minus 35 months (year rollover
handled); Period To equals As At Month. Both are displayed and returned to the
controller.

### 3.4 Job Submission

The controller reads the batch job-queue name from menu option 8228 (MENU16) and
submits SEN533JQ immediately or at the requested schedule, then displays the
job-queue status via MSGJOBQ.

### 3.5 Batch Extraction and E-mail Delivery

The batch job isolates per-run working members, runs the three extraction programs in
sequence, converts the result to CSV, builds the e-mail, copies message and CSV to
temporary stream files, transfers them to the mail server (targets from menu options
200/214), and cleans up all overrides and members.

---

## 4. Logical Application Structure

| Layer | Component | Responsibility |
|---|---|---|
| Controller | SEN533CL | Authentication, screen invocation, job submission |
| Interactive | SEN533 | Selection, validation, period computation |
| Batch driver | SEN533JQ | Work-file isolation, extraction calls, CSV/e-mail pipeline, cleanup |
| Extractors | SEN534 / SEN535 / SEN536 | Data extraction (not staged; Unable to determine from source code) |
| Utilities | SGM670, SGM525, DAT505-508, DATGET, DATCHG, IDATE, MENU16, MENU55, MSGJOBQ, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR, DEV567/568/584, SMLFTPC1 | Support services |

---

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The user selects the module from the menu. SGM580 checks the School User
registration (level 1+) silently; failure returns to the menu. On the selection
screen the user enters the As At Month and, optionally, a Run at Date/Time. Cmd 07
triggers validation (e-mail address, month format and range, run date/time). On
success the 36-month window is computed and displayed. The controller submits
batch job SEN533JQ to the job queue named by menu option 8228, immediately or at
the scheduled time, and shows the job-queue status. In the background the job
creates private working members, runs SEN534/SEN535/SEN536, converts the result to
CSV, resolves stream-file names (DEV568 options 36/37), copies the data, retrieves
the mail targets (MENU55 options 200/214), transfers everything via SMLFTPC1, and
removes all overrides and working members.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu selection] --> B[SGM580 school user check MINLVL 1]
    B -->|fail| Z1[Return to menu silently]
    B -->|pass| C[SCRN1 selection screen]
    C --> D[User enters As At Month and optional Run at Date/Time]
    D --> E{Cmd 01 Return?}
    E -->|yes| Z2[End module]
    E -->|no| F{Validations pass?}
    F -->|no| G[Show error on SCRN1]
    G --> D
    F -->|yes| H[Compute Period From = month - 35, Period To = month]
    H --> I{Run at Date entered?}
    I -->|no| J[SBMJOB SEN533JQ to job queue from MENU16 option 8228]
    I -->|yes| K[SBMJOB SEN533JQ with SCDDATE and SCDTIME]
    J --> L[MSGJOBQ status display]
    K --> L
    L --> Z3[User session ends]
    J --> M[Batch: create working members via MBRGET/ADDMBR]
    K --> M
    M --> N[OVRDBF WRKERP/WRKERPL1/WORKF999]
    N --> O[CALL SEN534 then SEN535 then SEN536]
    O --> P[DEV567 convert to CSV]
    P --> Q[DEV584 prepare email, DEV568 resolve stream files]
    Q --> R[CPYTOIMPF message and CSV to stream files]
    R --> S{Stream file exists}
    S -->|no CPF2817| V
    S -->|yes| T[MENU55 options 200/214 mail targets, SMLFTPC1 FTP to mail server]
    T --> V[DLTOVR all, ZAPMBR working members]
    V --> Z4[Batch job ends]
```

---

## 6. Decision Logic

| Decision | Condition | Outcome |
|---|---|---|
| Auth gate | SGM580 cancel code not 'OK' | End controller, no screen |
| Return key | Cmd 01 on SCRN1 | Cancel code 'KA', end |
| E-mail check | SGM670 flag not 'Y' | ERR,8 shown, stay on SCRN1 |
| As At Month blank | value = 0 | ERR,1 |
| Month format | SGM525 returns 'Y' | ERR,2 |
| Year range | DAT506 returns 'Y' | utility message |
| Future month | (disabled) As At > system YM | no action (commented 30/12/2024) |
| Pre-2020 window | (disabled) Period From < 202001 | no action (commented 06/02/2025) |
| Run date present? | Run at Date = 0 | immediate job; otherwise scheduled job |
| Run date valid | DAT505/IDATE/DAT506 fail | ERR,4 |
| Run date past | date < current date | ERR,5 |
| Run time zero with date | time = 0 and date <> 0 | ERR,6 |
| Run time invalid | outside 0..235959, parts >59, or (today and time < now) | ERR,7 |
| Accept | Cmd 07 | cancel code 'OK', controller submits job |
| Batch: stream file missing | CPF2817 on CPYTOIMPF | skip mail, go to cleanup |

---

## 7. State Transitions

This module is a one-shot request pipeline; there are no persistent state fields.

| State | Meaning | Entered By |
|---|---|---|
| Screen open | SCRN1 displayed | Auth passed |
| Validating | Cmd 07 processing | User action |
| Submitted | Job in queue (immediate or scheduled) | Controller SBMJOB |
| Running (batch) | Extraction/CSV/mail pipeline | Job queue |
| Completed | Cleanup done, members removed | Batch END |

---

## 8. Business Rules

(Full list from SEN533-Business-Rules-Wiki.md, embedded verbatim.)

### BR-001: School User Authentication Required
Only users with a registered School User account can open this module. The CL controller (SEN533CL) calls SGM580 with USRGRP 'SCH', minimum level 1, and PRGNM 'SEN533' before showing any screen. If the check does not return 'OK', the program ends and the user returns to the calling menu. Source: SEN533CL.CLP lines 37-41.

### BR-002: Access Level Minimum of 1 Required
The minimum School User access level is 1 (hardcoded in the controller). Source: SEN533CL.CLP line 12.

### BR-003: User Must Have an E-mail Address in the Employee Master
Before the selection screen is accepted, the system verifies that the current user has an e-mail address in the employee master. If not, error "You do not have email address in employee master." is shown. Source: SEN533.RPG lines 49-55, 68-72; ERR 08.

### BR-004: As At Month Is Mandatory
The As At Month (YYYYMM) field must not be blank when selections are accepted (Cmd 07). Error "As at month must not be blank." Source: SEN533.RPG lines 75-79.

### BR-005: As At Month Must Be a Valid YYYYMM Month
The month is converted to a first-of-month date and validated by SGM525 (format, ERR,2) and DAT506 (year range, utility message). Source: SEN533.RPG lines 80-112.

### BR-006: Future Months Are Temporarily Allowed
The "As At Month <= system month" check was commented out on 30/12/2024. ERR,3 is defined but not triggered. Source: SEN533.RPG lines 113-118.

### BR-007: The Extract Covers a 36-Month (3-Year) Window
Period From = As At Month - 35 months (year rollover handled); Period To = As At Month. Both are displayed and passed to the batch job. Source: SEN533.RPG lines 120-137; SEN533FM.DSPF rows 11.

### BR-008: The Jan 2020 Lower Bound Is Temporarily Disabled
The "Period From >= Jan 2020" check was commented out on 06/02/2025. ERR,9 is defined but not triggered. Source: SEN533.RPG lines 139-144.

### BR-009: Run at Date Validation
A Run at Date must be a valid calendar date (DAT505/IDATE/DAT506) and not before the current date. Source: SEN533.RPG lines 156-214; ERR 04/05.

### BR-010: Run at Time Validation
With a Run at Date, the time must not be 0, must be within 00:00:00..23:59:59, and must be later than the current time if the date is today. Source: SEN533.RPG lines 216-253; ERR 06/07.

### BR-011: Accept Submits a Background Job
Cmd 07 does not run the extract inline; the controller submits SEN533JQ to the job queue from menu option 8228 (MENU16) and displays status via MSGJOBQ. Source: SEN533CL.CLP lines 44-76.

### BR-012: Immediate or Scheduled Run
No Run at Date means immediate submission; a valid date/time means SCDDATE/SCDTIME scheduling. Source: SEN533CL.CLP lines 63-76.

### BR-013: Batch Job Works on Dedicated Working-File Members
MBRGET/ADDMBR create unique members on WRKERP, WRKERPL1 (ADDLFMBR) and WORKF999; OVRDBF SHARE(*YES) isolates the run. Source: SEN533JQ.CLP lines 45-51.

### BR-014: The Batch Runs Three Extraction Programs in Sequence
SEN534, then SEN535 (both with period params), then SEN536 (with title). Their internal behaviour: Unable to determine from source code. Source: SEN533JQ.CLP lines 53-55.

### BR-015: Result Is Converted to CSV and E-mailed
DEV567 converts to CSV; DEV584 prepares the e-mail; DEV568 (options 36/37) resolves stream names; CPYTOIMPF copies message (CRLF) and CSV (PCASCII, LF). Source: SEN533JQ.CLP lines 59-87.

### BR-016: Mail Targets Come from System Configuration
MENU55 option 200 (mail target) and 214 (attachment target); SMLFTPC1 performs the FTP transfer. Source: SEN533JQ.CLP lines 96-115.

### BR-017: Missing Temporary Stream Skips Mail Transfer Safely
MONMSG CPF2817 diverts to cleanup without failing. Source: SEN533JQ.CLP lines 89, 117.

### BR-018: Working Members Are Always Removed
END label performs DLTOVR FILE(*ALL) and ZAPMBR on all three working files. Source: SEN533JQ.CLP lines 117-120.

### BR-019: Extract Scope Is a Fixed Group-Class Course List
The screen labels fix the scope (APPLE/NMW/MW/YJCN/JNC/ANC; JSACN/SSACN/NJAC/NAXC/YNP, YNP added 01/07/2025). Application of the list happens in the non-staged extractors: Unable to determine from source code. Source: SEN533FM.DSPF lines 79-86.

---

## 9. User Stories

(Full list from SEN533-User-Stories.md, embedded verbatim.)

### US-001 | Secure Access to the Enrol Download Module
As a system administrator, I want to ensure only registered School Users with level 1 or higher can open this module, so that enrolment extract requests are made only by authorised staff. Rules: BR-001, BR-002. Acceptance: unregistered users are turned away silently; level 1+ users reach the screen; SGM580 with USRGRP 'SCH', PRGNM 'SEN533'.

### US-002 | Select the Report Month and Review the Computed Period
As a school administration user, I want to enter only the as-at month and see the 3-year period that will be extracted, so that I do not calculate boundaries myself. Rules: BR-004, BR-005, BR-007, BR-019. Acceptance: YYYYMM entry; Period From = month - 35, Period To = month shown; fixed group-class course scope displayed and not alterable; blank/invalid month rejected.

### US-003 | Submit the Extract for Immediate Processing
As a school administration user, I want to submit the extract without waiting, so that I can continue working. Rules: BR-011, BR-012. Acceptance: blank run fields + Cmd 07 -> job SEN533JQ submitted to configured queue; job-queue status shown; session returns to menu.

### US-004 | Schedule the Extract for a Later Date and Time
As a school administration user, I want to schedule the extract at a chosen future date/time, so that it aligns with my reporting cycle. Rules: BR-009, BR-010, BR-012. Acceptance: valid future date/time + Cmd 07 -> scheduled submission; job runs at the scheduled time.

### US-005 | Receive the Extracted Enrolment Data by E-mail
As a school administration user, I want to receive the extract as a CSV e-mail attachment, so that I can analyse it in a spreadsheet. Rules: BR-013..BR-018. Acceptance: extractors run in sequence; CSV attached to e-mail to configured recipient; missing stream file skips mail cleanly; working members removed; exact columns: Unable to determine from source code.

### US-006 | Be Protected Against Missing E-mail Address and Invalid Run Times
As a school administration user, I want immediate errors for a missing e-mail address or invalid run date/time, so that I can correct before wasting a batch run. Rules: BR-003, BR-009, BR-010. Acceptance: ERR,8 when no e-mail; past run date rejected; time 0 with date rejected; past time on today rejected.

---

## 9A. Embedded ERD (Business View)

(Full content of SEN533-ERD.md, embedded.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Menu Control | MENUCTL | 1 (constant) | Screen header captions |
| School User Preference | MENUPRF | User ID | Resolves IBM i user to registered school user number |
| Work CSV Data | WRKERP | member (per run) | Holds extract rows built by SEN534/SEN535, converted to CSV |
| Work CSV List | WRKERPL1 | member (per run) | Logical view of Work CSV Data used by extractors |
| Work Message Data | WORKF999 | member (per run) | Holds message text copied to the mail stream file |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_USER_PREFERENCE ||--o| DOWNLOAD_SELECTION : "authorises"
    MENU_CONTROL ||--|| MODULE_SCREEN : "titles"
    DOWNLOAD_SELECTION ||--|| WORK_CSV_DATA : "populates"
    WORK_CSV_DATA ||--|| WORK_CSV_LIST : "viewed through"
    DOWNLOAD_SELECTION ||--|| WORK_MESSAGE_DATA : "populates"
    WORK_CSV_DATA ||--o| EMAIL_DELIVERY : "attached as"
    WORK_MESSAGE_DATA ||--o| EMAIL_DELIVERY : "copied to"

    SCHOOL_USER_PREFERENCE {
        string User_ID "IBM i user profile"
        string Registered_Number "school user number"
        string Sub_School "sub-school code"
    }
    DOWNLOAD_SELECTION {
        string As_At_Month "YYYYMM entered by user"
        string Period_From "As at month minus 35 months"
        string Period_To "equals As at month"
        string Run_At_Date "optional future date"
        string Run_At_Time "optional future time"
    }
    WORK_CSV_DATA {
        string Member "unique per run"
        string Enrol_Rows "built by extractors, converted to CSV"
    }
    WORK_CSV_LIST {
        string Member "same per-run member as Work CSV Data"
    }
    WORK_MESSAGE_DATA {
        string Member "unique per run"
        string Message_Text "copied to mail stream file"
    }
    EMAIL_DELIVERY {
        string Message_Target "menu option 200"
        string Attachment_Target "menu option 214"
        string File_Type "CSV"
    }
    MENU_CONTROL {
        string Screen_Header "menu centre caption"
        string Screen_Footer "control string"
    }
    MODULE_SCREEN {
        string Title "SCRN1 header"
    }
```

### 9A.3 Entity Definitions

**9A.3.1 School User Preference (MENUPRF)**

| Field | Type | Business meaning |
|---|---|---|
| User ID | 10A (key) | IBM i user profile from the job environment |
| Registered Number | 50N | Registered school user number; 0 if not registered |
| Sub School | 1A (part of key) | Sub-school code |

**9A.3.2 Menu Control (MENUCTL)**

| Field | Type | Business meaning |
|---|---|---|
| Menu Number | 3 (key, value 1) | Constant chain key |
| Control Centre | 40A | Header caption on screen |

**9A.3.3 Work CSV Data (WRKERP)**

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Unique per-run member (MBRGET), overridden SHARE(*YES) |
| Extract rows | n/a | Written by SEN534/SEN535, converted by DEV567; layout: Unable to determine from source code |

**9A.3.4 Work CSV List (WRKERPL1)**

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Logical file member over WRKERP, added per run |

**9A.3.5 Work Message Data (WORKF999)**

| Field | Type | Business meaning |
|---|---|---|
| Member | 8A | Unique per-run member holding message text (CPYTOIMPF, CRLF) |

### 9A.4 Relationship Descriptions

- SCHOOL_USER_PREFERENCE authorises DOWNLOAD_SELECTION: MENUPRF chain by user ID yields the registered number (0 tolerated).
- MENU_CONTROL titles MODULE_SCREEN: single record chained for the header caption.
- DOWNLOAD_SELECTION populates WORK_CSV_DATA / WORK_MESSAGE_DATA: the accepted period parameters drive the batch run that fills the private members.
- WORK_CSV_DATA is viewed through WORK_CSV_LIST (same per-run member).
- WORK_CSV_DATA and WORK_MESSAGE_DATA feed EMAIL_DELIVERY via stream files and SMLFTPC1.

### 9A.5 Key Design Notes

1. Per-run isolation via member override with SHARE(*YES); cleanup on every exit path.
2. Extractor table dependencies are not evidenced in staged source.
3. No permanent user tables are written; only temporary working members are created/destroyed.

---

## 10. Validation Rules

Same table as Business Rules Wiki section 6 (V-001..V-010), summarised:

| ID | Condition | Failure Message |
|---|---|---|
| V-001 | E-mail address present (SGM670) | "You do not have email address in employee master." |
| V-002 | As At Month not blank | "As at month must not be blank." |
| V-003 | As At Month valid YYYYMM (SGM525) | "As at month must be in YYYYMM format." |
| V-004 | Year range (DAT506) | utility message |
| V-005 | <= system month (DISABLED) | not enforced |
| V-006 | Period From >= 202001 (DISABLED) | not enforced |
| V-007 | Run at Date valid | "Invalid Run at Date entered." |
| V-008 | Run at Date not past | "Run at Date cannot be before Current Date." |
| V-009 | Time 0 only with blank date | "Run at Time can only be 0 if the Run at Date is blank." |
| V-010 | Time range / future today | "Invalid Run at Time entered." |

---

## 11. Business Objects

| Object | Origin | Used For |
|---|---|---|
| Selection (as-at month, run schedule) | SCRN1 entry | Period computation, job parameters |
| Extract window (period from/to) | computed | Passed to SEN533JQ and the extractors |
| Work members (3) | MBRGET | Batch isolation |
| E-mail package (message + CSV) | DEV584/DEV567/DEV568 | Delivery via SMLFTPC1 |

---

## 12. Database Analysis

### 12.1 MENUCTL
Read-only; constant key 1; provides the screen header caption (control centre) and
control string.

### 12.2 MENUPRF
Read-only; chained by user ID; yields the registered number (50N) and sub-school.

### 12.3 WRKERP
Batch working file; per-run member; content defined by non-staged extractors
(Unable to determine from source code); overridden SHARE(*YES) for the run.

### 12.4 WRKERPL1
Logical file over WRKERP; per-run member via ADDLFMBR.

### 12.5 WORKF999
Batch working file; per-run member; message text source for CPYTOIMPF.

### 12.x ERD Diagram

See Section 9A.2 (Figure 4, mermaid source embedded there).

---

## 13. Data Flow

1. User -> SCRN1: as-at month, run date/time.
2. SEN533 -> controller: period from/to + run schedule + cancel code.
3. Controller -> SEN533JQ (batch): period from/to (char 6).
4. SEN534/SEN535/SEN536 -> WRKERP/WORKF999 members (per run).
5. DEV567: WRKERP -> CSV form in member.
6. DEV568 + CPYTOIMPF: members -> temporary stream files.
7. MENU55 -> targets; SMLFTPC1 -> mail server.
8. Cleanup: DLTOVR + ZAPMBR.

---

## 14. User Interface Analysis

**Screen SCRN1 (SEN533FM)** -- "Enrol Download By Sel Course(3Yrs)" selection:

| Row | Field / Text | Business Meaning |
|---|---|---|
| 1 | Control centre, Date, system date | Header |
| 2 | Title "Sch Enrolment Download -Selected Course" | Screen title |
| 5 | "For Course Code:" + fixed code list, "Group Class" | Extract scope (label only) |
| 9 | As At Month (YYYYMM) | Report month |
| 11 | Period From / To (output) | Computed 36-month window |
| 16 | Run at Date (DD/MM/YYYY) | Optional schedule date |
| 18 | Run at Time (HH:MM:SS) | Optional schedule time |
| 21 | Error message (60 chars) | Validation feedback |
| 22 | Control string | Footer |
| 23 | Cmd 01 = Return; Cmd 07 = Accept Selections | Actions |

---

## 15. Reports

No printed reports. The deliverable is a CSV file e-mailed as an attachment; its
layout is produced by the non-staged extractors/DEV567 (Unable to determine from
source code).

---

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

See Appendix D. Called programs: SGM580, SEN533, MENU16, SEN533JQ, MSGJOBQ, SGM670,
DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG, DATGET, DAT508, MBRGET, ADDMBR,
ADDLFMBR, SEN534, SEN535, SEN536, DEV567, DEV584, DEV568, MENU55, SMLFTPC1, ZAPMBR.

### 16.2 Display Files

| File | Record Formats | Used By |
|---|---|---|
| SEN533FM | SCRN1 | SEN533 |

---

## 17. Error Handling

- Interactive errors are compile-time text (ERR array, 9 entries) displayed in the
  SCRN1 error field; the user stays on the screen until corrected or returns.
- Batch: CPF2817 (stream file absent) is monitored and diverts to cleanup; no other
  message monitoring is present in the staged batch source.
- Authentication failure ends silently (no message), by design of the SGM580 gate.

---

## 18. Security

- SGM580 gate: USRGRP 'SCH', MINLVL 1, PRGNM 'SEN533' (see BR-001/BR-002).
- E-mail prerequisite via SGM670 before acceptance.
- Per-run working members prevent cross-user data mixing in the batch.
- The batch job runs under the submitting user's authority; no re-authentication in
  the batch program.

---

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu] --> CL[SEN533CL]
    CL --> A[SGM580]
    CL --> RPG[SEN533]
    CL --> MQ[MENU16]
    CL --> MJ[MSGJOBQ]
    CL -->|SBMJOB| JQ[SEN533JQ batch]
    RPG --> E[SGM670]
    RPG --> D1[DATGET]
    RPG --> D2[DATCHG]
    RPG --> D3[DAT508]
    RPG --> D4[DAT507]
    RPG --> D5[SGM525]
    RPG --> D6[DAT506]
    RPG --> D7[DAT505]
    RPG --> D8[IDATE]
    JQ --> G1[MBRGET]
    JQ --> G2[ADDMBR]
    JQ --> G3[ADDLFMBR]
    JQ --> X1[SEN534]
    JQ --> X2[SEN535]
    JQ --> X3[SEN536]
    JQ --> C1[DEV567]
    JQ --> C2[DEV584]
    JQ --> C3[DEV568]
    JQ --> M55[MENU55]
    JQ --> F[SMLFTPC1]
    JQ --> Z1[ZAPMBR]
```

| Caller | Callee | Purpose |
|---|---|---|
| SEN533CL | SGM580 | authentication |
| SEN533CL | SEN533 | selection screen |
| SEN533CL | MENU16 | job-queue name (opt 8228) |
| SEN533CL | MSGJOBQ | job-queue status |
| SEN533CL | SEN533JQ | SBMJOB extraction job |
| SEN533 | SGM670 | e-mail address check |
| SEN533 | DATGET/DATCHG/DAT508/DAT507 | system date handling |
| SEN533 | SGM525/DAT506/DAT505/IDATE | date validation |
| SEN533JQ | MBRGET/ADDMBR/ADDLFMBR/ZAPMBR | work member lifecycle |
| SEN533JQ | SEN534/SEN535/SEN536 | extraction |
| SEN533JQ | DEV567/DEV568/DEV584 | CSV and e-mail preparation |
| SEN533JQ | MENU55 | mail targets (opts 200/214) |
| SEN533JQ | SMLFTPC1 | FTP to mail server |

---

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    subgraph Interactive
        CL[SEN533CL] --> RPG[SEN533]
        RPG --> FM[SEN533FM SCRN1]
        RPG --> UC1[SGM670]
        RPG --> UC2[SGM525 DAT505 DAT506 DAT507 DAT508 DATGET DATCHG IDATE]
    end
    subgraph Batch
        JQ[SEN533JQ] --> EX[SEN534 SEN535 SEN536]
        JQ --> CV[DEV567 DEV568 DEV584]
        JQ --> MT[MENU55 SMLFTPC1]
        JQ --> WF[WRKERP WRKERPL1 WORKF999]
    end
    CL -->|SBMJOB| JQ
    CL --> AUTH[SGM580]
    CL --> JQCFG[MENU16 opt 8228 + MSGJOBQ]
```

---

## 21. Logical Architecture

Classic OPM three-tier: CL controller (session control + job submission), RPG
interactive program (validation), CL batch program (extraction orchestration +
mail pipeline). All persistence goes through per-run working-file members; all
shared services are CL/RPG utilities from CTLSRC/SCSRC staging. The mail transport
is FTP-based (SMLFTPC1) to configured targets.

---

## 22. Diagram Index

| Figure | Name | Section |
|---|---|---|
| fig1 | Process flow | 5.2 |
| fig2 | Component dependency | 20 |
| fig3 | Call hierarchy | 19 |
| fig4 | ERD | 9A.2 |

---

## 23. Technical Observations

### 23.1 Code Complexity

- Moderate. The interactive program is a straightforward validation loop; the batch
  program is a linear pipeline. The 35-month subtraction with borrow loop
  (SEN533.RPG lines 120-137) is the most intricate calculation.

### 23.2 Notable Patterns

- MENU16 option 8228 as the standard "batch job queue name" lookup, repeated across
  the download modules.
- MBRGET/ADDMBR/OVRDBF/ZAPMBR work-member isolation pattern for concurrent batch
  downloads.
- DEV568 option numbers (36 message, 37 CSV) as a temporary-file naming service.

### 23.3 Missing Documentation

- No comment trail explaining the intended permanence of the two disabled
  validations (marked "Temporary").
- Extractor programs and CSV/e-mail utilities are not staged; their contracts are
  only inferable from parameter lists.

### 23.4 Commented-out / removed code

- SEN533.RPG lines 113-118 (marker 30122, 30/12/2024): "As at month <= system month"
  check (ERR,3) commented out -- "Temporary allow future month".
- SEN533.RPG lines 139-144 (marker 06025, 06/02/2025): "Period From < 202001" check
  (ERR,9) commented out -- "Allow to run b4 Jan 2020".
- SEN533CL.CLP line 69: `CALL MSGJOBQ 'SEN533JQ '` lacks the PGM() keyword in the
  scheduled branch (immediate branch at line 75 is well formed).
- SEN533CL.CLP lines 66-68: the scheduled job is named SEN335JQ (digit
  transposition) while the immediate job is named SEN533JQ.
- SEN533FM.DSPF TEXT: 'Event performance reporting selection screen' -- a generic
  text that does not match this module's purpose.

---

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access | Availability |
|---|---|---|
| MENUCTL | Read | Available (CTLSRC) |
| MENUPRF | Read | Available (CTLSRC) |
| WRKERP | Read/Write (batch) | Not found (work file; layout defined by non-staged extractors) |
| WRKERPL1 | Read (batch) | Not found (work file logical) |
| WORKF999 | Read/Write (batch) | Not found (work file) |

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| SGM670 | Available (staged) |
| SGM525 | Available (staged) |
| DAT505 / DAT506 / DAT507 / DAT508 | Available (CTLSRC/staged) |
| DATGET / DATCHG | Available (CTLSRC/staged) |
| IDATE | Available (staged) |
| MENU16 | Available (CTLSRC) |
| MENU55 | Available (staged) |
| MSGJOBQ | Available (CTLSRC) |
| MBRGET / ADDMBR / ZAPMBR | Available (staged, _SUBPROGRAMS) |
| SEN534 | Not found |
| SEN535 | Not found |
| SEN536 | Not found |
| DEV567 | Not found |
| DEV568 | Not found |
| DEV584 | Not found |
| SMLFTPC1 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SEN533FM | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

4 staged source files; 11 called programs/utilities not found in staging; 5 physical
files referenced (2 available, 3 work files not staged).

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged Path |
|---|---|---|
| SEN533.RPG | 313 | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533.RPG |
| SEN533CL.CLP | 78 | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533CL.CLP |
| SEN533JQ.CLP | 122 | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533JQ.CLP |
| SEN533FM.DSPF | 87 | 01_SOURCE_FILE\SEN533_Enrol_Download_By_Sel_Course_3Yrs\SEN533FM.DSPF |

Full text in staged source folder.

---

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S501-S600 batch instructions, S536) |

---

## Appendix D: Program Call Matrix

| Calling File | CALL Target | Purpose | Where Staged |
|---|---|---|---|
| SEN533CL.CLP | SGM580 | auth gate | staged |
| SEN533CL.CLP | SEN533 | selection screen | staged |
| SEN533CL.CLP | MENU16 | job-queue name (8228) | staged |
| SEN533CL.CLP | MSGJOBQ | status (line 69 malformed, line 75 normal) | staged |
| SEN533CL.CLP | SEN533JQ (SBMJOB) | extraction job | staged |
| SEN533.RPG | SGM670 | e-mail check | staged |
| SEN533.RPG | DATGET, DATCHG, DAT508, DAT507, SGM525, DAT506, DAT505, IDATE | date services | staged |
| SEN533JQ.CLP | MBRGET, ADDMBR, ADDLFMBR, ZAPMBR | work members | staged |
| SEN533JQ.CLP | SEN534, SEN535, SEN536 | extraction | Not found |
| SEN533JQ.CLP | DEV567, DEV568, DEV584 | CSV/e-mail | Not found |
| SEN533JQ.CLP | MENU55 | mail targets | staged |
| SEN533JQ.CLP | SMLFTPC1 | FTP mail transfer | Not found |

*End of SEN533 Complete Functional Specification (Business View v2.0)*
