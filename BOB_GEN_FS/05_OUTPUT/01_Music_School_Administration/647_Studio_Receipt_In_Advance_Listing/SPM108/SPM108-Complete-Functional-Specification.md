# Studio Receipt In Advance Listing
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**

> **Module:** S647 -- Studio Receipt In Advance Listing
> **Primary Program:** SPM108 (RPG OPM) with control program SPM108CL (CL)
> **System:** Yamaha Music (Asia) AS/400 (IBM i), JDA environment
> **Source Library:** BIBASSRC/SCSRC
> **Document Standard:** Business View v2
> **Version:** 2.0 | December 2026

## Diagram Files

No rendered images are produced in this markdown build. All diagrams are given
inline as fenced mermaid blocks (process flow, component dependency, ERD). The
diagram index in Section 22 lists the conventional image paths for later
rendering.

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

**Studio Receipt In Advance Listing** (menu S647, control program SPM108CL,
interactive program SPM108) is the selection screen for the Studio Receipt in
Advance listing. The user chooses the school scope (a single school, several
schools via the multi-school selection, or blank for all authorised schools),
the report date "as at" (pre-filled with today), which of two report variants
to produce (Details by School; Summary By School, Item Month -- marked with
X), and optionally a Run at Date and Run at Time. On Cmd 07 the CLP submits a
batch job (name SDO_RAS) running the report program SPM109JQ to the job queue
taken from control option 8228, and displays the submission status. The report
itself is produced by the batch job, not on this screen.

The module is a two-program unit: a 74-line CL wrapper (SPM108CL) that creates
a temporary member in the work-file WRKDLC, runs the 378-line interactive RPG
(SPM108) over a 24x80 green screen, and then submits (immediately or scheduled)
the batch report job; and the RPG itself, which owns all screen validation,
the single-school existence check (TBLSTR), the user-to-school authorisation
check (SGM527), the report/schedule validation, and the write of the selected
school into the temporary work-file member.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM108CL.CLP | 74 | Control program: work-file member setup, report job submission (immediate or scheduled), job status, cleanup |
| SPM108.RPG | 378 | Interactive selection program (RPG OPM, fixed format), 3 subroutines (INIT, CHKSTR, WRTDTA) |
| SPM108FM.DSPF | 101 | Display file: single record format SCRN1 (24x80) |

Comment census (fixed-format rule: a line is a comment only when column 7 is
'-' or '*'): SPM108.RPG has 0 lines with column 7 '-' and 106 lines with
column 7 '*'. CLP comments are /* */ blocks (header block, line 44, line 46).
Columns 1-5 on several RPG lines contain dated change markers on ACTIVE code
(see Section 23.4) -- these are not comments.

### 1.2 Scope

In scope: everything the staged source of SPM108CL, SPM108 and SPM108FM does.
Out of scope: the batch report program SPM109JQ (report content, layout and
work-file consumption), the multi-school selection screen SST632, and all
utility programs (SGM525/SGM527, DAT505/506/507, DATGET, DATCHG, IDATE, DATE10,
MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR).

## 2. Program Overview

### 2.1 Entry Point

Menu S647 "Studio Receipt In Advance Listing" starts program SPM108CL. The CLP
performs no authorisation gate (no SGM580, no GETUSR) -- see Sections 18 and 2
of the embedded Business Rules (BR-001). The only data-level authorisation is
the per-school SGM527 check inside SPM108 when a single school is entered.

### 2.2 SPM108CL (CL, 74 lines)

Structure:

- **Work-file setup (lines 32-34):** MBRGET obtains a temporary member name;
  ADDMBR adds it to file WRKDLC; OVRDBF overrides WRKDLC to that member.
- **Interactive call (lines 36-38):** CALL SPM108 with parameters: as-at date
  (output), report-1 flag (I/O), report-2 flag (I/O), all/multi flag (I/O),
  run-at date (output), run-at time (I/O), cancel/accept code (output).
- **Cancel branch (lines 40-42, 72):** if the cancel code is "CANCEL  ", go to
  END1 and ZAPMBR the temporary member, then END.
- **Job queue lookup (lines 48-52):** CHGVAR &CTLQS = 8228; CALL MENU16 returns
  the job queue name in &CTLQAL.
- **Scheduled branch (lines 56-64):** if the run-at date is non-zero, convert
  it to character form and SBMJOB the report program SPM109JQ (job name
  SDO_RAS) with SCDDATE/SCDTIME set to the entered date/time, then CALL
  MSGJOBQ with the job name.
- **Immediate branch (lines 66-70):** otherwise SBMJOB the same job with no
  schedule, then CALL MSGJOBQ with the job name.
- **END (lines 73-74):** DLTOVR FILE(*ALL); ENDPGM.

Written 20 Nov 2012 by Janice Tay (header block lines 1-8). A commented-out
line (line 44, "GOTO INTERACT") indicates an earlier direct interactive run
path.

### 2.3 SPM108 (RPG OPM, 378 lines)

Structure:

- **File specs (lines 9-13):** SPM108FM (WORKSTN CF E), MENUCTL (IF E DISK UC),
  TBLSTR (IF E K DISK), MENUPRF (IF E K DISK), WRKDLC (UF E K DISK A -- update).
- **E specs (lines 14-17):** TTL (1 1 40), DSC (1 3 45), ERR (1 15 60).
- **I spec (lines 19-25):** USERID from system status data (columns 254-263).
- **PLIST (lines 27-34):** as-at date (80), report flags (1, 1), all/multi
  flag (1), run-at date (60), run-at time, cancel/accept code (8).
- **Start-up (lines 36-44):** OPEN/CHAIN/CLOSE MENUCTL (screen control text);
  CHAIN MENUPRF by USERID (97) -- found: home school reference = MENUSR; not
  found: home school reference = 0; EXSR INIT.
- **Main loop (lines 45-239):** START tag, EXFMT SCRN1, clear error line,
  reset field indicators; Cmd 01 (Return) -> CANCEL and exit; Cmd 02
  (Multi School) -> CALL SST632 and lock/unlock the school field; school
  validation (EXSR CHKSTR, skipped when the field is locked); as-at date
  validation (blank, format, year range); report selection validation;
  run-at date/time validation (paired presence, calendar, year range, not in
  past, time range, future-today); Cmd 07 (Accept Selections) -> EXSR WRTDTA,
  ACCEPT and exit.
- **Subroutines:**
  - **WRTDTA (lines 248-281):** in single-school mode writes the entered
    school number to the temporary WRKDLC member (CHAIN then WRITE if absent);
    blank school sets the all/multi flag to N.
  - **CHKSTR (lines 285-321):** blank school shows the "all authorised
    schools" hint; non-blank school is CHAINed against TBLSTR (miss -> error
    01), and when found SGM527 checks user-to-school authorisation (fail ->
    error 02) and the school name is displayed.
  - **INIT (lines 325-360):** zero the school field and flags, load the title
    from the TTL text, set the default school hint, read the system date
    (DATGET), convert it to century + YMD (DATCHG), build the screen date with
    century (DATE10), convert to YMD (DAT507), and pre-fill the as-at date
    with today.
- **Text blocks (lines 361-378):** TTL = "Studio RIA Sundries Listing"; DSC
  hints 01 "(Blank = all)", 02 "(Blank = all authorised schools)", 03
  "Multi-selected"; ERR messages 01-10.

Written 16 Nov 2012 by Janice Tay (header lines 1-8). Change markers in
columns 1-5 (04046, 11012, 12012, tlh--) indicate later amendments on active
lines (Section 23.4).

### 2.4 SPM108FM (DSPF, 101 lines)

One record format on a 24x80 display file (`PRINT` capability declared but
never used):

| Record Format | Type | Purpose |
|---|---|---|
| SCRN1 | plain (KEEP, BLINK) | The whole selection screen: header, school entry, as-at date, two report flags, run-at date/time, red error line, key legend |

Command keys: CF01 (Cmd 01 Return), CF02 (Cmd 02 Multi School), CF07 (Cmd 07
Accept Selections). Screen text constant: 'Event performance reporting
selection screen' (legacy -- see Section 23.2).

## 3. Functional Specification

### 3.1 Selection Screen (SCRN1)

On entry the user sees (24x80):

- Row 1: system name (reverse video, column 20) and "Date:" with the system
  date (row 1 col 71, edited DD MM YYYY, yellow underlined).
- Row 2: program title "Studio RIA Sundries Listing" (reverse video, col 20)
  and the system time (col 71, yellow underlined).
- Row 6: "School.....:" with the 3-digit school number entry field (col 23,
  Z-decimal) and the school name/hint area (col 28) -- initially
  "(Blank = all authorised schools)".
- Row 9: "Report Date As At:" with the as-at date (col 30, DD/MM/YYYY),
  pre-filled with today.
- Rows 12-14: "Report(s) Include" with "(X)" marker: option "1. Details by
  School" (row 13) and "2. Summary By School, Item Month" (row 14), each with
  a 1-character flag field (col 30).
- Rows 18-19: "Run at Date.......:" (DD/MM/YYYY, col 30) and "Run at Time.......:"
  (HH:MM:SS, col 30) -- both optional, both default blank.
- Row 21: red error line (column 10), blank unless a validation failed.
- Row 22: screen-control screen name (78 characters, column 2).
- Row 23: key legend "Cmd 01 = Return", "Cmd 02 = Multi School" and
  "Cmd 07 = Accept Selections".

### 3.2 Per-Round Processing (on any screen response)

The error line is cleared and the field-error indicators are reset, then:

1. **Cmd 01 (Return):** the cancel code is set to CANCEL and the program
   returns to the CLP.
2. **Cmd 02 (Multi School):** SST632 is called. If one or more schools are
   selected, the school number is blanked, the field is locked and its label
   becomes "Multi-selected"; if none are selected the field is unlocked again
   with the "all authorised schools" hint and the all/multi flag is set to N.
3. **School validation (skipped while the field is locked):** blank school
   shows the "all authorised schools" hint; a non-blank school must exist in
   TBLSTR (error 01 otherwise) and the user must be authorised for it by
   SGM527 (error 02 otherwise); on success the school name is displayed.
4. **As-at date validation:** must not be blank (error 09); must be a valid
   calendar date (error 10 text, checked by SGM525); must be within the
   permitted year range (utility message, DAT506). On success it is converted
   DMY to YMD for the CLP.
5. **Report selection:** at least one of the two flags must be X (error 03
   otherwise).
6. **Run-at date/time validation:** both blank -> skip (immediate run). Time
   without date -> error 05 text. Date without time -> error 07 text. A
   non-blank date must be a valid calendar date (error 05 text, IDATE) and
   within the year range (utility message, DAT506), and not earlier than
   today (error 06). A non-blank time must be 00:00:00-23:59:59 with valid
   minutes and seconds (error 08); if the run-at date is today the time must
   be later than the current system time (error 08).
7. **Cmd 07 (Accept Selections):** WRTDTA runs (single-school mode writes the
   school number to the temporary WRKDLC member; blank school sets the
   all/multi flag to N), the accept code is set to ACCEPT and the program
   returns to the CLP.

Any failed validation displays the message in the red error line, highlights
the relevant field(s) and redisplays the screen without submitting.

### 3.3 CLP Submission and Cleanup

- **Cancel:** ZAPMBR deletes the temporary WRKDLC member; DLTOVR FILE(*ALL)
  removes all overrides; no job is submitted.
- **Accept:** MENU16 (control option 8228) returns the job queue name. The
  job SDO_RAS (program SPM109JQ, parameters: as-at date, report-1 flag,
  report-2 flag, all/multi flag, work-file member name) is submitted to that
  queue -- with SCDDATE/SCDTIME when a run-at date/time was entered, without
  schedule otherwise. MSGJOBQ then displays the submission status for
  SDO_RAS. DLTOVR FILE(*ALL) removes the overrides.

## 4. Logical Application Structure

```
SPM108CL (CL)
|-- MBRGET                      temp member name
|-- ADDMBR WRKDLC               add member to work file
|-- OVRDBF WRKDLC               override to temp member
|-- CALL SPM108 (interactive)
|   |-- OPEN/CHAIN/CLOSE MENUCTL
|   |-- CHAIN MENUPRF (user ID)
|   |-- EXSR INIT
|   |-- main loop (START ... ENDPGM tags)
|   |   |-- EXFMT SCRN1
|   |   |-- Cmd 01 -> CANCEL, exit
|   |   |-- Cmd 02 -> CALL SST632, lock/unlock school field
|   |   |-- school validation (EXSR CHKSTR, skipped when locked)
|   |   |   |-- CHAIN TBLSTR (existence, name)
|   |   |   `-- CALL SGM527 (user-to-school authorisation)
|   |   |-- as-at date: blank / SGM525 / DAT506, convert DAT507
|   |   |-- report flags: at least one X
|   |   |-- run-at date/time: DAT505, IDATE, DAT506, DATCHG, past/time checks
|   |   `-- Cmd 07 -> EXSR WRTDTA, ACCEPT, exit
|   |-- WRTDTA: CHAIN/WRITERR WRKDLC (single school) or flag N
|   `-- INIT: DATGET, DATCHG, DATE10, DAT507, defaults
|-- CANCEL branch: ZAPMBR temp member
|-- MENU16 (option 8228) -> job queue name
|-- scheduled: SBMJOB SPM109JQ JOB(SDO_RAS) JOBQ(q) SCDDATE/SCDTIME
`|-- immediate: SBMJOB SPM109JQ JOB(SDO_RAS) JOBQ(q)
    `-- CALL MSGJOBQ (job status) + DLTOVR FILE(*ALL)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The CLP obtains a temporary member name (MBRGET), adds it to WRKDLC
   (ADDMBR) and overrides WRKDLC to it (OVRDBF).
2. The CLP calls SPM108, which loads screen control text (MENUCTL), the user's
   home school reference (MENUPRF) and initial values (INIT), then displays
   the selection screen.
3. On each screen response the program validates in order: Cmd 01 exit; Cmd 02
   multi-school selection; school existence and authorisation (single-school
   mode only); as-at date (blank, format, year range); report selection
   (at least one X); run-at date/time (paired presence, calendar, year range,
   not past, time range, future-today). A failure redisplays with the error
   line and field highlight.
4. On Cmd 07 the program writes the single-school selection into the temporary
   work-file member (WRTDTA), sets the accept code and returns.
5. The CLP resolves the job queue from control option 8228 (MENU16), submits
   job SDO_RAS running SPM109JQ (scheduled when a run-at date/time was entered,
   immediate otherwise), displays the job status (MSGJOBQ) and clears all file
   overrides.
6. On Cmd 01 (cancel) the CLP deletes the temporary work-file member (ZAPMBR)
   and clears overrides; no job is submitted.

### 5.2 Process Flow (mermaid)

```mermaid
flowchart TD
    A[CLP start: temp WRKDLC member created and overridden] --> B[CALL SPM108]
    B --> C[Load screen control, user home school, INIT defaults]
    C --> D[Display selection screen SCRN1]
    D --> E{Command key}
    E -->|Cmd 01 Return| F[Cancel code = CANCEL, return to CLP]
    E -->|Cmd 02 Multi School| G[CALL SST632]
    G --> H{Schools selected}
    H -->|Yes| I[School field blanked and locked, label Multi-selected]
    H -->|No| J[School field unlocked, label all authorised schools]
    I --> D
    J --> D
    E -->|Any other response| K[Validate school, as-at date, reports, schedule]
    K --> L{Validation failed}
    L -->|Yes| M[Show error line and highlight field, redisplay]
    M --> D
    L -->|No| N{Cmd 07 Accept Selections}
    N -->|Not yet| D
    N -->|Yes| O[WRTDTA: write school to temp member or set all/multi flag]
    O --> P[Accept code = ACCEPT, return to CLP]
    F --> Q{Cancel or Accept}
    P --> Q
    Q -->|Cancel| R[ZAPMBR temp member, clear overrides, end]
    Q -->|Accept| S[MENU16 option 8228 gives job queue]
    S --> T{Run at date entered}
    T -->|Yes| U[SBMJOB SPM109JQ scheduled at entered date and time]
    T -->|No| V[SBMJOB SPM109JQ immediate]
    U --> W[MSGJOBQ shows SDO_RAS status, clear overrides, end]
    V --> W
```

## 6. Decision Logic

| # | Decision (SPM108 line) | True outcome | False outcome |
|---|---|---|---|
| D1 | Cmd 01 pressed (51) | Cancel code CANCEL, exit | continue |
| D2 | Cmd 02 pressed (59) | CALL SST632 | continue |
| D3 | SST632 returned a selection (63) | School field blanked and locked, label "Multi-selected" | Field unlocked, label "all authorised schools", all/multi flag N |
| D4 | School field not locked (76) | EXSR CHKSTR | skip school validation |
| D5 | School number zero (291) | Show "all authorised schools" hint | validate school |
| D6 | TBLSTR CHAIN miss (297) | Error 01 "School selected does not exist.", redisplay | school found |
| D7 | SGM527 result not OK (310) | Error 02 "You are not authorised to access this school.", redisplay | authorisation OK, show school name |
| D8 | As-at date zero (80) | Error 09 "Report date as at must not be blank !", redisplay | validate format |
| D9 | SGM525 invalid (96) | Error 10 message, redisplay | validate year range |
| D10 | DAT506 invalid year (107) | Utility message, redisplay | as-at date accepted |
| D11 | Both report flags not X (113-114) | Error 03 "At least one report must be selected.", redisplay | reports accepted |
| D12 | Run-at date and time both zero (128-129) | Skip schedule validation (immediate run) | validate schedule |
| D13 | Run-at date zero (135) | Error 05 "Invalid Run at Date entered.", redisplay | validate date |
| D14 | IDATE invalid (150) | Error 05 message, redisplay | validate year range |
| D15 | DAT506 invalid run-at year (163) | Utility message, redisplay | validate not-past |
| D16 | Run-at date before today (180-191) | Error 06 "Run at Date cannot be before Current Date.", redisplay | validate time |
| D17 | Run-at time zero (195) | Error 07 "Run at Time can only be 0 if the Run at Date is blank.", redisplay | validate time range |
| D18 | Time out of range or minutes/seconds over 59 (201-221) | Error 08 "Invalid Run at Time entered.", redisplay | validate future-today |
| D19 | Run-at date is today and time not after current time (224-230) | Error 08 message, redisplay | schedule accepted |
| D20 | Cmd 07 pressed (235) | EXSR WRTDTA, accept code ACCEPT, exit | redisplay |
| D21 | WRTDTA: school not locked and number non-zero (250-251) | CHAIN WRKDLC; if absent WRITE the school row | (D22) |
| D22 | WRTDTA: school number zero (260) | All/multi flag N | no flag change |
| D23 | CLP: cancel code = CANCEL (line 40) | ZAPMBR temp member, end | proceed to submission |
| D24 | CLP: run-at date non-zero (line 56) | SBMJOB with SCDDATE/SCDTIME | SBMJOB immediate |

## 7. State Transitions

Interactive program states:

| State | Entered by | Exits |
|---|---|---|
| STARTUP | program start | to SCREEN after INIT |
| SCREEN (idle) | STARTUP, or any validation failure | Cmd 01 -> EXITED(CANCEL); Cmd 02 -> MULTI_SELECT; Cmd 07 with valid input -> ACCEPTED; other response -> VALIDATING -> SCREEN |
| MULTI_SELECT | Cmd 02 | SST632 returns -> SCREEN (school field locked or unlocked) |
| VALIDATING | any screen response | failure -> SCREEN (error line shown); success waiting Cmd 07 -> SCREEN |
| ACCEPTED | Cmd 07 with all validations passed, after WRTDTA | return to CLP |
| EXITED(CANCEL) | Cmd 01 | return to CLP |

CLP states:

| State | Exits |
|---|---|
| WORKFILE_CREATED (temp member added and overridden) | interactive call |
| CANCELLED | ZAPMBR -> CLEANED (DLTOVR FILE(*ALL)) -> end |
| SUBMITTING | MENU16 job queue -> SBMJOB (scheduled or immediate) -> STATUS_SHOWN (MSGJOBQ) -> CLEANED -> end |

## 8. Business Rules

# Studio Receipt In Advance Listing

## Business Rules Wiki -- Business View v2

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL (CL) / SPM108 (RPG OPM)
**Screen:** SPM108FM, record format SCRN1, 24x80
**Document Standard:** Business View v2

---

## 1. Purpose

This module is the interactive selection screen for the Studio Receipt in
Advance listing. From the screen the user selects:

- the school scope -- a single school number, several schools (multi-school
  selection), or blank for all authorised schools;
- the report date "as at" (pre-filled with the current date);
- which of the two report variants to produce, marked with X:
  1. Details by School
  2. Summary By School, Item Month
- optionally, a Run at Date and a Run at Time; if both are blank the report is
  run immediately.

On acceptance (Cmd 07) the interactive program returns the selection to the
control program (SPM108CL), which submits a batch job (job name SDO_RAS,
report program SPM109JQ) to the configured job queue and displays the
submission status. No report lines are produced on this screen.

The green-screen header title displayed by the program reads "Studio RIA
Sundries Listing"; the display-file screen text reads "Event performance
reporting selection screen". Neither matches the menu name "Studio Receipt In
Advance Listing" (see Section 11).

---

## 2. Access Control and Authorisation

### BR-001: No Program-Level Authorisation Gate

**Rule:** Neither the control program (SPM108CL) nor the interactive program
(SPM108) invokes the standard school authorisation service (SGM580) or the
user authorisation service (GETUSR). Entry to this module is controlled by the
menu system alone.

**Business Impact:**
- Any user able to select the menu option for this module can open the
  selection screen.
- The only data-level restriction is the per-school check in BR-002, and it
  applies only when a single school number is entered.

**Related Stories:** US-001, US-002

### BR-002: Per-School Authorisation When a Single School Is Entered

**Rule:** When a specific school number is entered and that school exists, the
system performs a user-to-school authorisation check (SGM527), passing the
user's home school reference -- taken from the user's menu preference record,
or zero if the user has no menu preference record -- together with the entered
school number.

**Business Impact:**
- Pass: the school name is displayed next to the school number and the user may
  proceed.
- Fail: "You are not authorised to access this school." is displayed and the
  screen is redisplayed with the school field highlighted.

**Detail:** The internal rules of the check cannot be determined from this
module's source (the SGM527 program is not staged). The check is not applied
when the school field is blank or when the multi-school selection has been
used.

**Related Stories:** US-002, US-003

---

## 3. School Selection

### BR-003: Entered School Must Exist in the School Table

**Rule:** A non-blank school number must match a record in the school table
(TBLSTR); otherwise the number is rejected.

**Business Impact:**
- Pass: the school name is shown in the school name area next to the number.
- Fail: "School selected does not exist." is displayed and the school field is
  highlighted.

**Related Stories:** US-003

### BR-004: Multi-School Selection via Cmd 02

**Rule:** Cmd 02 (Multi School) opens the multi-school selection screen
(SST632). If the user selects one or more schools there, the school number
field is blanked, locked against further entry, and its label changes to
"Multi-selected". If no school is selected, the field returns to normal entry
with the label "(Blank = all authorised schools)".

**Detail:** While the school field is locked, the single-school existence and
authorisation checks (BR-002, BR-003) are not run.

**Related Stories:** US-004

### BR-005: Blank School Means All Authorised Schools

**Rule:** If the school number is left blank, no school is recorded in the
batch work-file and the batch job receives an "all/multi" flag; the listing is
expected to cover all authorised schools.

**Detail:** Historically this program itself wrote every school in the school
table into the work-file when the field was blank; that block is now
commented out (see the Functional Specification, Technical Observations). The
school resolution for the blank case is therefore expected to happen inside
the batch report program SPM109JQ, whose source is not staged.

**Related Stories:** US-005

### BR-006: A Single Entered School Is Recorded in the Batch Work-File

**Rule:** On acceptance, if a single school number was entered, that school
number is written to a temporary member of the batch work-file (WRKDLC). The
control program creates the member before the screen opens, overrides the file
to it, and passes its name to the batch job, so the job receives exactly the
selected school scope.

**Related Stories:** US-009

---

## 4. Report Date (As-At Date)

### BR-007: Report Date As At Is Mandatory

**Rule:** The Report Date As At field is pre-filled with the current system
date and displayed as DD/MM/YYYY. It cannot be left blank.

**Business Impact:**
- Pass: the date is converted to internal YMD form and passed to the batch job.
- Fail: "Report date as at must not be blank !" is displayed and the date field
  is highlighted.

**Related Stories:** US-006

### BR-008: Report Date As At Must Be a Valid Calendar Date

**Rule:** The entered DD/MM/YYYY date must be a valid calendar date (checked by
the date-format utility SGM525).

**Business Impact:**
- Fail: "Report date as at must be in YYYYMM format." is displayed. Note: the
  stored message text says YYYYMM but the field and the check are DD/MM/YYYY;
  the message text is misleading (see Section 11).

**Related Stories:** US-006

### BR-009: Report Date As At Must Be Within the Permitted Year Range

**Rule:** The year of the as-at date must lie within the range enforced by the
year-range validation utility (DAT506).

**Business Impact:**
- Fail: the utility's own error message is displayed.

**Related Stories:** US-006

---

## 5. Report Selection

### BR-010: At Least One Report Must Be Selected

**Rule:** The user marks each required report option with the character X. At
least one of the two options (1. Details by School, 2. Summary By School, Item
Month) must be marked X. Both may be marked.

**Business Impact:**
- Fail: "At least one report must be selected." is displayed and both report
  fields are highlighted.
- A stored message "Please use 'X' only" exists in the program's message table
  but is never raised by this program (see Section 11).

**Related Stories:** US-007

---

## 6. Scheduled Run Date and Time

### BR-011: Blank Run Date and Run Time Means Immediate Run

**Rule:** If both Run at Date and Run at Time are blank/zero, no scheduling
validation runs and the job is submitted to run as soon as possible.

**Related Stories:** US-008, US-009

### BR-012: Run at Time Without Run at Date Is Rejected

**Rule:** The Run at Time may only be entered together with a Run at Date.

**Business Impact:**
- Fail: "Invalid Run at Date entered." is displayed and the Run at Date field
  is highlighted. Note: this is the stored message shown for the condition
  "time entered, date blank" -- the message whose text matches this condition
  ("Run at Time can only be 0 if the Run at Date is blank.") is used for the
  opposite condition instead (BR-013). The pairing of messages to conditions
  appears swapped (see Section 11).

**Related Stories:** US-008

### BR-013: Run at Date Without Run at Time Is Rejected

**Rule:** The Run at Date may only be entered together with a Run at Time.

**Business Impact:**
- Fail: "Run at Time can only be 0 if the Run at Date is blank." is displayed
  and the Run at Time field is highlighted.

**Related Stories:** US-008

### BR-014: Run at Date Must Be a Valid Calendar Date in the Permitted Year Range

**Rule:** A non-blank Run at Date must be a valid calendar date (checked by
IDATE) and its year must be within the range enforced by DAT506.

**Business Impact:**
- Fail (invalid date): "Invalid Run at Date entered." is displayed and the Run
  at Date field is highlighted.
- Fail (year range): the utility's own error message is displayed.

**Related Stories:** US-008

### BR-015: Run at Date Cannot Be in the Past

**Rule:** The Run at Date must not be earlier than the current system date.

**Business Impact:**
- Fail: "Run at Date cannot be before Current Date." is displayed and the Run
  at Date field is highlighted.

**Related Stories:** US-008

### BR-016: Run at Time Must Be Valid and, for Today, Must Be in the Future

**Rule:** A non-blank Run at Time must be between 00:00:00 and 23:59:59 with
valid minutes and seconds. If the Run at Date is today, the time must be later
than the current system time.

**Business Impact:**
- Fail: "Invalid Run at Time entered." is displayed and the Run at Time field
  is highlighted.

**Related Stories:** US-008

---

## 7. Acceptance and Batch Submission

### BR-017: Accepting Writes the Selection and Returns

**Rule:** Cmd 07 (Accept Selections) performs final processing: in single-school
mode the entered school is written to the temporary work-file member (BR-006);
in multi-school or blank mode no work-file row is written. The program then
returns "ACCEPT" to the control program and exits.

**Related Stories:** US-009

### BR-018: The Report Is Always Submitted as a Batch Job

**Rule:** The control program always submits the report as a batch job named
SDO_RAS running the report program SPM109JQ, passing the as-at date, the two
report flags, the all/multi flag, and the work-file member name. An immediate
run is a batch job submitted with no schedule; a scheduled run is the same job
submitted with the entered date and time.

**Detail:** A commented-out line in the control program ("GOTO INTERACT")
indicates that a direct interactive run path existed in an earlier version.

**Related Stories:** US-009, US-010

### BR-019: The Job Queue Is Taken from a System Control Option

**Rule:** The control program obtains the target job queue name from control
option number 8228 via the menu option service (MENU16) and submits the job to
that queue.

**Related Stories:** US-009

### BR-020: Submission Status Is Displayed to the User

**Rule:** After submission, the job status message for job SDO_RAS is displayed
to the user (MSGJOBQ).

**Related Stories:** US-009

---

## 8. Leaving the Screen

### BR-021: Cancelling Cleans Up Without Submitting

**Rule:** Cmd 01 (Return) -- or any exit without acceptance -- returns "CANCEL"
to the control program. The control program then deletes the temporary work-file
member (ZAPMBR) and removes all file overrides (DLTOVR FILE(*ALL)). No batch
job is submitted.

**Related Stories:** US-010

---

## 9. Command Keys

| Key | Function |
|---|---|
| Cmd 01 | Return -- leave the screen; the temporary work-file member is deleted and no job is submitted |
| Cmd 02 | Multi School -- open the multi-school selection screen (SST632); the result locks the school field and shows "Multi-selected" |
| Cmd 07 | Accept Selections -- validate, write the school scope to the work-file, and return to the control program for batch submission |

---

## 10. Data Entities

| Business Entity | Physical File | Usage in S647 |
|---|---|---|
| Screen Control | MENUCTL | Chained at start-up for screen header and description texts |
| Menu Preference | MENUPRF | Chained by user ID to obtain the user's home school reference |
| School Table | TBLSTR | Single-school existence check and school name lookup |
| Batch Work-File | WRKDLC | Temporary member created by the CLP; the selected school number is written here on acceptance |
| Display File | SPM108FM | Selection screen (SCRN1) |

The files used by the batch report program SPM109JQ are not visible from this
module's staged source.

---

## 11. Known Gaps and Limitations

1. **SPM109JQ not staged.** The report program itself (report content, layout,
   and how it consumes the work-file and the all/multi flag) cannot be
   determined from this module's source.
2. **SGM527 not staged.** The exact rules of the user-to-school authorisation
   check cannot be determined from source code.
3. **Error message text mismatches.** The message "Invalid Run at Date
   entered." is shown for "time without date", "Run at Time can only be 0 if
   the Run at Date is blank." is shown for "date without time", and "Report
   date as at must be in YYYYMM format." is shown for an invalid DD/MM/YYYY
   date. The stored message "Please use 'X' only" is never raised.
4. **Header text mismatch.** The program title ("Studio RIA Sundries Listing")
   and the display-file screen text ("Event performance reporting selection
   screen") do not match the menu name "Studio Receipt In Advance Listing".
5. **PRINT capability declared on the display file** but never used (no
   printer file).
6. **Control option 8228 (job queue).** The value and maintenance of this
   option are outside this module's source.
7. Utilities MENU16, MSGJOBQ, MBRGET, ADDMBR, ZAPMBR, DAT505, DAT506, DATGET,
   DATCHG, IDATE, SGM525, SGM527, DATE10 and DAT507 are called but not all are
   staged with this module (see the Functional Specification, Appendix A).

## 9. User Stories

# Studio Receipt In Advance Listing -- User Stories

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL / SPM108
**Document Standard:** Business View v2

---

## Epic 1: Access and Authorisation

### US-001: Open the Listing Selection Screen

**As a** studio finance user,
**I want** to open the Studio Receipt In Advance Listing selection screen from
the menu,
**So that** I can prepare the receipt in advance listing for my schools.

**Acceptance Criteria:**

- **Given** I am logged in and I select the menu option for Studio Receipt In
  Advance Listing,
  **When** the screen opens,
  **Then** I see the school entry (with the hint "(Blank = all authorised
  schools)"), the Report Date As At pre-filled with today's date
  (DD/MM/YYYY), the two report options, the optional Run at Date / Run at Time
  fields, and the command-key legend (Cmd 01 = Return, Cmd 02 = Multi School,
  Cmd 07 = Accept Selections).

- **Given** I launch the module,
  **When** the program starts,
  **Then** no program-level authorisation check (SGM580/GETUSR) is performed;
  access is controlled by menu authority only.

---

### US-002: Check My Authorisation for the School I Enter

**As a** studio finance user,
**I want** the system to check that I am authorised for the school I enter,
**So that** I cannot prepare a listing for a school I have no access to.

**Acceptance Criteria:**

- **Given** I enter a valid school number that I am authorised for,
  **When** the screen validates the entry,
  **Then** the school name is displayed next to the school number.

- **Given** I enter a valid school number that I am not authorised for,
  **When** the screen validates the entry,
  **Then** the message "You are not authorised to access this school." appears
  and the school field is highlighted.

- **Given** I enter a school number that does not exist,
  **When** the screen validates the entry,
  **Then** the message "School selected does not exist." appears and the school
  field is highlighted.

- **Given** I leave the school number blank or use multi-school selection,
  **When** the screen validates,
  **Then** no per-school authorisation check is performed.

---

## Epic 2: School Scope Selection

### US-003: Select a Single School

**As a** studio finance user,
**I want** to enter one school number,
**So that** the listing covers that school only.

**Acceptance Criteria:**

- **Given** I enter a school number that exists and I am authorised for,
  **When** the screen validates,
  **Then** the school name appears beside the number and I may proceed.

- **Given** I enter an unknown school number,
  **When** I proceed,
  **Then** "School selected does not exist." appears and I stay on the screen.

- **Given** I accept the selection with a single school entered,
  **When** the control program prepares the batch job,
  **Then** that school number is recorded in a temporary work-file member that
  the report job consumes.

---

### US-004: Select Multiple Schools

**As a** studio finance user,
**I want** to pick several schools at once,
**So that** one listing run covers all of them.

**Acceptance Criteria:**

- **Given** I press Cmd 02 (Multi School),
  **When** the multi-school selection screen (SST632) returns with one or more
  schools selected,
  **Then** the school number field is blanked and locked against entry and its
  label shows "Multi-selected".

- **Given** I press Cmd 02 and select nothing,
  **When** I return to this screen,
  **Then** the school field is editable again and its label shows
  "(Blank = all authorised schools)".

- **Given** the school field shows "Multi-selected",
  **When** I proceed,
  **Then** the single-school existence and authorisation checks are skipped.

---

### US-005: Leave the School Blank for All Schools

**As a** studio finance user,
**I want** to leave the school field blank,
**So that** the listing covers all authorised schools.

**Acceptance Criteria:**

- **Given** I leave the school number blank,
  **When** I accept the selection,
  **Then** no school row is written to the work-file and the batch job
  receives an "all/multi" flag.

- **Given** the batch job runs with the "all/multi" flag and an empty work-file
  member,
  **When** the report program (SPM109JQ) builds the school list,
  **Then** the listing is expected to cover all authorised schools. The exact
  resolution cannot be determined from this module's source (SPM109JQ not
  staged).

---

## Epic 3: Report Parameters

### US-006: Set the Report Date As At

**As a** studio finance user,
**I want** to choose the "as at" date of the listing,
**So that** the report reflects the position at a specific date.

**Acceptance Criteria:**

- **Given** the screen opens,
  **When** I view the Report Date As At field,
  **Then** it is pre-filled with the current system date in DD/MM/YYYY format.

- **Given** I blank the Report Date As At field,
  **When** I proceed,
  **Then** the message "Report date as at must not be blank !" appears and the
  date field is highlighted.

- **Given** I enter a date that is not a valid calendar date,
  **When** I proceed,
  **Then** the message "Report date as at must be in YYYYMM format." appears
  (the stored message text does not match the actual DD/MM/YYYY format
  checked).

- **Given** I enter a date outside the permitted year range,
  **When** I proceed,
  **Then** the year-range utility's error message appears.

---

### US-007: Choose the Report Variants

**As a** studio finance user,
**I want** to mark which report variant(s) to produce,
**So that** I get a details listing, a summary listing, or both.

**Acceptance Criteria:**

- **Given** I mark option 1 (Details by School) and/or option 2 (Summary By
  School, Item Month) with X,
  **When** I proceed,
  **Then** the marked variant(s) are passed to the batch job.

- **Given** I mark neither option,
  **When** I proceed,
  **Then** the message "At least one report must be selected." appears and both
  report fields are highlighted.

- **Given** I mark both options,
  **When** I accept,
  **Then** both variants are queued in the batch job.

---

### US-008: Schedule the Run for Later

**As a** studio finance user,
**I want** to specify a Run at Date and Run at Time,
**So that** the report runs later instead of immediately.

**Acceptance Criteria:**

- **Given** I leave both Run at Date and Run at Time blank,
  **When** I accept,
  **Then** the job is submitted to run as soon as possible.

- **Given** I enter a Run at Time but leave the Run at Date blank,
  **When** I proceed,
  **Then** the message "Invalid Run at Date entered." appears and the Run at
  Date field is highlighted (stored message pairing -- see US-009 note).

- **Given** I enter a Run at Date but leave the Run at Time blank,
  **When** I proceed,
  **Then** the message "Run at Time can only be 0 if the Run at Date is blank."
  appears and the Run at Time field is highlighted.

- **Given** I enter a Run at Date that is not a valid calendar date or is
  outside the permitted year range,
  **When** I proceed,
  **Then** "Invalid Run at Date entered." or the year-range utility's error
  message appears.

- **Given** I enter a Run at Date earlier than today,
  **When** I proceed,
  **Then** "Run at Date cannot be before Current Date." appears.

- **Given** I enter a Run at Time that is not between 00:00:00 and 23:59:59, or
  the Run at Date is today and the time is not later than the current system
  time,
  **When** I proceed,
  **Then** "Invalid Run at Time entered." appears.

---

## Epic 4: Submission and Exit

### US-009: Accept and Submit the Report

**As a** studio finance user,
**I want** to confirm my selections and hand them to the system,
**So that** the report is produced without further action from me.

**Acceptance Criteria:**

- **Given** all validations pass and I press Cmd 07 (Accept Selections),
  **When** the control program runs,
  **Then** a batch job named SDO_RAS running the report program SPM109JQ is
  submitted, passing the as-at date, the two report flags, the all/multi flag
  and the work-file member name.

- **Given** the job is submitted,
  **When** the control program displays the result,
  **Then** the job status message for SDO_RAS is shown to me.

- **Given** a Run at Date and Time were entered,
  **When** the job is submitted,
  **Then** it is scheduled at that date and time on the job queue taken from
  control option 8228.

- **Given** no Run at Date/Time were entered,
  **When** the job is submitted,
  **Then** it runs immediately on the same job queue.

---

### US-010: Cancel and Leave

**As a** studio finance user,
**I want** to leave the screen without submitting,
**So that** no unwanted report run is queued.

**Acceptance Criteria:**

- **Given** I press Cmd 01 (Return) at any point,
  **When** the control program runs,
  **Then** the temporary work-file member is deleted, all file overrides are
  cleared, and no batch job is submitted.

- **Given** I cancel,
  **When** the screen closes,
  **Then** I return to the calling menu with no trace of the abandoned
  selection.

---

## Appendix: Programs Called by This Module

| Caller | Program | Purpose |
|---|---|---|
| SPM108CL | MBRGET / ADDMBR / ZAPMBR | Create and delete the temporary WRKDLC member |
| SPM108CL | MENU16 | Look up control option 8228 (job queue name) |
| SPM108CL | SPM109JQ | Batch report program (job SDO_RAS) |
| SPM108CL | MSGJOBQ | Display job submission status |
| SPM108 | SST632 | Multi-school selection screen (Cmd 02) |
| SPM108 | SGM527 | User-to-school authorisation check |
| SPM108 | SGM525 | Calendar date format check |
| SPM108 | DAT507 | DMY to YMD date conversion |
| SPM108 | DAT506 | Year range validation |
| SPM108 | DAT505 | Split date into date part and century |
| SPM108 | IDATE | Calendar date validation |
| SPM108 | DATCHG | Date format conversion |
| SPM108 | DATE10 | Screen date with century |
| SPM108 | DATGET | Current system date |

## 9A. Embedded ERD (Business View)

# Studio Receipt In Advance Listing -- ERD

**Module:** S647 -- Studio Receipt In Advance Listing
**Primary Program:** SPM108CL / SPM108

---

## 1. Entity Relationship Diagram

> Placeholder diagram only -- no image is rendered in this markdown build.

```mermaid
erDiagram
    SCHOOL ||--o| BATCH_WORK_FILE : "selected into on accept"
    MENU_PREFERENCE ||--o| SCHOOL : "home school of user"
    SCHOOL ||--o{ SCHOOL_AUTHORIZATION : "grants user access"
    SCHOOL_AUTHORIZATION }o--o| MENU_PREFERENCE : "checked for user"

    SCHOOL {
        numeric SCHOOL_NUMBER PK
        string SCHOOL_NAME
    }

    MENU_PREFERENCE {
        string USER_ID PK
        numeric HOME_SCHOOL
    }

    SCHOOL_AUTHORIZATION {
        numeric SCHOOL_NUMBER FK
        string USER_REFERENCE
    }

    BATCH_WORK_FILE {
        numeric SCHOOL_NUMBER PK
    }
```

---

## 2. Entity Descriptions

| Business Entity | Physical File | Usage in S647 |
|---|---|---|
| SCHOOL | TBLSTR | Keyed by school number. Chained when a single school number is entered to confirm existence and to display the school name. |
| MENU_PREFERENCE | MENUPRF | Chained by user ID at start-up. Supplies the user's home school reference passed to the authorisation check; zero when the user has no menu preference record. |
| SCHOOL_AUTHORIZATION | SCHUAL (file not visible in staged source) | Referenced by the user-to-school authorisation service SGM527, and by a now-disabled legacy chain in the selection program. Layout cannot be determined from this module's source. |
| BATCH_WORK_FILE | WRKDLC | Temporary member created by the control program before the screen opens. The selected single school number is written here on acceptance; the member name is passed to the batch report job and the member is deleted on cancel. |
| SCREEN_CONTROL | MENUCTL | Chained at start-up for the screen header and description texts. |
| SYSTEM_CONTROL_OPTION | file not visible in staged source | Control option 8228 read via MENU16; value is the job queue name used for batch submission. |

---

## 3. Key Relationships

| Relationship | Type | Description |
|---|---|---|
| SCHOOL -- BATCH_WORK_FILE | One-to-zero-or-one | At most one school (the single-school case) is recorded in the temporary work-file member for a given run |
| MENU_PREFERENCE -- SCHOOL | Many-to-one | Each user's menu preference record points at a home school reference |
| SCHOOL -- SCHOOL_AUTHORIZATION | One-to-many | A school may grant access to multiple user references; the check is performed by SGM527 |
| SCHOOL_AUTHORIZATION -- MENU_PREFERENCE | Many-to-zero-or-one | The authorisation check evaluates the home school reference of the user making the selection |

---

## 4. Database Design Findings

1. **Only the work-file is written.** No master file is updated by this
   module; the sole write is the school row into the temporary WRKDLC member.
2. **WRKDLC record layout is not visible.** The file definition is not staged;
   the record is inferred to be keyed by school number from the chain/write
   usage.
3. **Temporary member lifecycle is in the CLP.** The member is added
   (ADDMBR), the file overridden to it (OVRDBF), and deleted on cancel
   (ZAPMBR). If the job is submitted, the member remains for the report job to
   consume.
4. **SCHUAL only appears in disabled code and inside SGM527.** Its record
   layout cannot be determined from source code available in this module.
5. **No foreign-key enforcement anywhere.** All cross-file consistency
   (school exists, user authorised for school) is enforced in application code.
6. **Control option 8228 value is external.** The job queue target for the
   batch run is maintained outside this module's source.

## 10. Validation Rules

All validations run in the interactive program on every screen response, in
the order shown. A failure displays the message in the red error line
(row 21), highlights the field(s) and redisplays the screen.

| # | Field / Condition | Trigger | Message (verbatim from ERR table) |
|---|---|---|---|
| 1 | School number | Non-blank number not in TBLSTR | "School selected does not exist." (ERR 01) |
| 2 | School number | Number exists but SGM527 returns not-OK | "You are not authorised to access this school." (ERR 02) |
| 3 | Report flags | Neither option marked X | "At least one report must be selected." (ERR 03) |
| 4 | Report flags | (reserved) | "Please use 'X' only" (ERR 04 -- defined, never raised) |
| 5 | Run at date/time | Time entered with date blank; or run-at date not a valid calendar date (IDATE) | "Invalid Run at Date entered." (ERR 05) |
| 6 | Run at date | Earlier than the current system date | "Run at Date cannot be before Current Date." (ERR 06) |
| 7 | Run at date/time | Date entered with time blank | "Run at Time can only be 0 if the Run at Date is blank." (ERR 07) |
| 8 | Run at time | Outside 00:00:00-23:59:59, minutes or seconds over 59, or (run-at date = today) time not after the current system time | "Invalid Run at Time entered." (ERR 08) |
| 9 | Report date as at | Blank/zero | "Report date as at must not be blank !" (ERR 09) |
| 10 | Report date as at | Not a valid calendar date (SGM525) | "Report date as at must be in YYYYMM format." (ERR 10 -- text does not match the DD/MM/YYYY format checked) |
| 11 | Report date as at | Year outside permitted range (DAT506) | Utility-generated message (DAT506) |
| 12 | Run at date | Year outside permitted range (DAT506) | Utility-generated message (DAT506) |

Note: the stored messages for the "time without date" and "date without time"
conditions appear swapped relative to their text (Section 23.2).

## 11. Business Objects

Parameters exchanged between the CLP and the interactive program (SPM108
PLIST):

| Parameter | Direction | Meaning |
|---|---|---|
| As-at date (80) | Output | Report date as at in YMD form (YYYYMMDD), converted from the entered DDMMYYYY |
| Report-1 flag (1) | I/O | X = produce "Details by School" |
| Report-2 flag (1) | I/O | X = produce "Summary By School, Item Month" |
| All/multi flag (1) | I/O | Y = a specific school scope applies (single school or multi-school selected); N = blank school (all authorised schools) |
| Run-at date (60) | Output | 6-digit run-at date as produced by DAT505; non-zero means the job is scheduled (see Section 23.2 format note) |
| Run-at time | I/O | HHMMSS; zero means no scheduled time |
| Cancel/accept code (8) | Output | "CANCEL  " or "ACCEPT  " |

Parameters passed by the CLP to the report job (SPM109JQ):

| Parameter | Meaning |
|---|---|
| As-at date (character 8) | The as-at date converted to character form |
| Report-1 flag | X = details report |
| Report-2 flag | X = summary report |
| All/multi flag | Y = specific scope, N = all |
| Work-file member name | Name of the temporary WRKDLC member holding the selected school |

## 12. Database Analysis

Files opened by SPM108 (file specs, lines 9-13):

| File | Spec | Access used | Notes |
|---|---|---|---|
| SPM108FM | CF E WORKSTN | EXFMT SCRN1 | Display file, one format |
| MENUCTL | IF E DISK UC | OPEN, CHAIN, CLOSE | Screen control text (title/description areas) |
| TBLSTR | IF E K DISK | CHAIN by school number | School existence and name lookup |
| MENUPRF | IF E K DISK | CHAIN by user ID (97) | User's home school reference |
| WRKDLC | UF E K DISK A | CHAIN, WRITE (record RRWRKDLC) | Temporary member created by the CLP; the only write in the module |

The CLP additionally adds, overrides and (on cancel) deletes a member of
WRKDLC (ADDMBR/OVRDBF/ZAPMBR) and clears all overrides at the end (DLTOVR
FILE(*ALL)).

## 13. Data Flow

1. **CLP setup:** MBRGET produces a temporary member name; ADDMBR adds it to
   WRKDLC; OVRDBF routes WRKDLC access to it.
2. **Screen data in:** user enters school number, as-at date, report flags,
   run-at date/time; SST632 may replace the school entry with a multi-school
   selection.
3. **Validation lookups:** TBLSTR (school exists/name), MENUPRF (home school
   reference), SGM527 (authorisation), date utilities (format/range).
4. **Work-file write (accept, single school only):** the school number is
   chained against and, if absent, written into the temporary WRKDLC member.
5. **CLP out:** the as-at date, both report flags, the all/multi flag and the
   run-at date/time return to the CLP; MENU16 (option 8228) supplies the job
   queue name; SBMJOB submits SPM109JQ (job SDO_RAS) with the as-at date
   (character form), the flags, the all/multi flag and the member name,
   scheduled (SCDDATE/SCDTIME) when a run-at date was entered; MSGJOBQ
   displays the submission status.

## 14. User Interface Analysis

| Row | Col | Element | Attribute |
|---|---|---|---|
| 1 | 20 | System name (screen control) | Reverse video, white |
| 1 | 65 / 71 | "Date:" and system date | Yellow, underlined; date edited DD MM YYYY |
| 2 | 20 | Program title "Studio RIA Sundries Listing" | Reverse video, white |
| 2 | 71 | System time | Yellow, underlined |
| 6 | 10 / 23 / 28 | "School.....:", school number (3-digit Z-decimal), school name/hint | Number field error-highlighted on ERR 01/02; locked (underline, pink) while multi-selected; hint text shows "(Blank = all authorised schools)" or "Multi-selected" |
| 9 | 10 / 30 | "Report Date As At:", as-at date | DD/MM/YYYY; error-highlighted on ERR 09/10 and year-range failure |
| 12 | 10 / 29 | "Report(s) Include", "(X)" marker | Column heading for the two report flags |
| 13 | 30 / 32 | Report-1 flag field, "1. Details by School" | Flag error-highlighted when no report selected; option text green |
| 14 | 30 / 32 | Report-2 flag field, "2. Summary By School, Item Month" | As above |
| 18 | 10 / 30 / 42 | "Run at Date.......:", run-at date, "(DD/MM/YYYY)" | DD/MM/YYYY; error-highlighted on ERR 05/06 and year-range failure |
| 19 | 10 / 30 / 42 | "Run at Time.......:", run-at time, "(HH:MM:SS)" | HH:MM:SS; error-highlighted on ERR 07/08 |
| 21 | 10 | Error line (60 characters) | Blinking, red; cleared each round |
| 22 | 2 | Screen-control screen name (78 characters) | White |
| 23 | 2 / 26 / 54 | "Cmd 01 = Return", "Cmd 02 = Multi School", "Cmd 07 = Accept Selections" | White key legend |

Command keys: CF01 (Return), CF02 (Multi School), CF07 (Accept Selections).
The display file declares CHGINPDFT(CS), MSGLOC(24), KEEP, BLINK and PRINT
(unused).

## 15. Reports

The module does not print. It queues the batch job SDO_RAS (program
SPM109JQ) which produces up to two report variants:

| Variant | Flag | Content |
|---|---|---|
| Details by School | Report-1 | Unable to determine from source code (SPM109JQ not staged) |
| Summary By School, Item Month | Report-2 | Unable to determine from source code (SPM109JQ not staged) |

Submission: job queue from control option 8228; immediate or scheduled at the
entered run-at date/time; submission status shown via MSGJOBQ.

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| MENU16 (control option 8228) | Out | Obtain the job queue name for batch submission |
| SBMJOB (job SDO_RAS, program SPM109JQ) | Out | Submit the report job, immediate or scheduled |
| MSGJOBQ | Out | Display the submission status of job SDO_RAS |
| SST632 | In/Out (Cmd 02) | Multi-school selection sub-screen |
| SGM527 | Out | User-to-school authorisation check |
| SGM525, DAT505, DAT506, DAT507, DATGET, DATCHG, IDATE, DATE10 | Out | Date validation and conversion utilities |
| MBRGET / ADDMBR / ZAPMBR | Out | Temporary WRKDLC member lifecycle (CL) |

## 17. Error Handling

- **ERR message table** (source lines 368-378): ten messages (01-10); all are
  used except ERR 04 "Please use 'X' only" (Section 23.2).
- **Display-level errors:** the selected message text is moved into the 60-
  character error field and shown blinking red on row 21; the error field is
  cleared at the start of each round (line 47).
- **Field highlighting:** per-field indicators (school, as-at date, report
  flags, run-at date, run-at time) are set on failure and cleared each round
  by the SETOF and the indicator-block clear (line 49); the school field
  lock/underline indicator is managed by the multi-school branch.
- **Chain indicators:** 99 (TBLSTR, WRKDLC), 97 (MENUPRF) handled inline; the
  MENUCTL chain (99) has no failure branch -- a miss is silently ignored.
- **No error subroutines:** all failures GOTO the START tag to redisplay.
- **CLP:** no error handling beyond the cancel branch; a failed SBMJOB would
  surface as an operator message (Unable to determine from source code how
  this is presented in the production environment).

## 18. Security

- Menu/object authority only at module entry: no CLP, no SGM580, no GETUSR
  (BR-001).
- Data-level restriction: SGM527 user-to-school authorisation when a single
  school is entered (BR-002); the check uses the user's home school reference
  from MENUPRF (zero when the user has no menu preference record) and the
  entered school number.
- All file access is read-only except the temporary WRKDLC member write
  (single-school case); no sensitive data is stored by the module.
- Job submission uses the job queue configured by control option 8228; job
  and user authority on the queue are outside this module's source.

## 19. Program Call Hierarchy

```
Menu S647 (Studio Receipt In Advance Listing)
`-- SPM108CL (CL)
    |-- MBRGET (temp member name)
    |-- ADDMBR (add WRKDLC member)
    |-- SPM108 (RPG OPM, interactive)
    |   |-- [files] SPM108FM, MENUCTL, TBLSTR, MENUPRF, WRKDLC
    |   |-- SST632 (multi-school selection, Cmd 02)
    |   |-- SGM527 (user-to-school authorisation)
    |   |-- SGM525 (date format check)
    |   |-- DAT507 (DMY to YMD conversion)
    |   |-- DAT506 (year range check, x2 call sites)
    |   |-- DAT505 (date split)
    |   |-- IDATE (calendar validation)
    |   |-- DATCHG (date format conversion, x2 call sites)
    |   |-- DATGET (system date)
    |   `-- DATE10 (screen date with century)
    |-- MENU16 (control option 8228 to job queue)
    |-- SPM109JQ (batch report, job SDO_RAS, via SBMJOB)
    |-- MSGJOBQ (job status display, x2 call sites)
    |-- ZAPMBR (delete temp member on cancel)
    `-- DLTOVR FILE(*ALL) (cleanup)
```

## 20. Component Dependency Diagram

```mermaid
flowchart LR
    MENU[S647 Studio Receipt In Advance Listing menu] --> CLP[SPM108CL]
    CLP --> MBRGET[MBRGET temp member]
    CLP --> ADDMBR[ADDMBR add WRKDLC member]
    CLP --> RPG[SPM108 RPG interactive]
    CLP --> ZAPMBR[ZAPMBR delete member on cancel]
    CLP --> MENU16[MENU16 option 8228 job queue]
    CLP --> MSGJOBQ[MSGJOBQ job status]
    CLP --> SPM109JQ[SPM109JQ batch report job SDO_RAS]
    RPG --> DSPF[SPM108FM SCRN1 display]
    RPG --> MENUCTL[MENUCTL screen control]
    RPG --> MENUPRF[MENUPRF user home school]
    RPG --> TBLSTR[TBLSTR school table]
    RPG --> WRKDLC[WRKDLC temp work-file member]
    RPG --> SST632[SST632 multi-school selection]
    RPG --> SGM527[SGM527 authorisation]
    RPG --> DATES[SGM525 DAT505 DAT506 DAT507 DATGET DATCHG IDATE DATE10 date utilities]
```

## 21. Logical Architecture

- **Presentation:** single 24x80 green-screen selection form; no subfile, no
  print.
- **Application logic:** the interactive RPG owns all validation and the
  work-file write; the CL owns the temporary member lifecycle, the job queue
  lookup and the job submission (immediate or scheduled).
- **Data:** read-only access to three reference files (screen control, menu
  preference, school table); the only write is the selected school row in the
  temporary work-file member, consumed later by the report job.
- **Batch boundary:** the module ends at job submission; the actual listing is
  produced asynchronously by SPM109JQ.

## 22. Diagram Index

| Figure | Conventional image path | Status in this build |
|---|---|---|
| Process flow | diagrams/fig1_process_flow.jpg | mermaid inline in Section 5.2 (not rendered) |
| Component dependency | diagrams/fig3_call_hierarchy.jpg | mermaid inline in Section 20 (not rendered) |
| ERD | diagrams/fig4_erd.jpg | mermaid inline in Section 9A (not rendered) |

## 23. Technical Observations

### 23.1 Code Complexity

- SPM108: 378 lines; one main display loop, three subroutines (INIT ~36 lines,
  CHKSTR ~37 lines, WRTDTA ~34 lines); 22 decision points in the RPG (Section
  6) plus 2 in the CLP.
- SPM108CL: 74 lines; linear flow with one cancel branch and one
  schedule/immediate branch.
- SPM108FM: 101 lines; one record format.
- Overall a low-complexity selection module; the weight is in date validation
  (six separate date checks for the as-at and run-at dates).

### 23.2 Notable Patterns

- **Swapped schedule error messages:** "Invalid Run at Date entered." (ERR 05)
  is displayed for "time entered, date blank" (line 137), while "Run at Time
  can only be 0 if the Run at Date is blank." (ERR 07) is displayed for "date
  entered, time blank" (line 197). The message-to-condition pairing appears
  swapped relative to the message texts.
- **Unused message:** ERR 04 "Please use 'X' only" is defined in the message
  table but is never referenced by any active line.
- **Misleading message text:** ERR 10 reads "Report date as at must be in
  YYYYMM format." but the field is 8 digits DD/MM/YYYY and SGM525 validates a
  calendar date.
- **Title mismatch:** the E-spec title is "Studio RIA Sundries Listing" and
  the display-file TEXT is 'Event performance reporting selection screen';
  neither matches the menu name "Studio Receipt In Advance Listing".
- **SCDDATE format question:** the CLP passes the 6-digit run-at date as
  produced by DAT505 directly to SBMJOB SCDDATE (which expects YYMMDD). The
  run-at date is validated and converted using 'SYS' (CYYDDD) format
  throughout the RPG, so unless DAT505 outputs YYMMDD the scheduled date could
  be misinterpreted. DAT505 is not staged; Unable to determine from source
  code which layout actually reaches SBMJOB.
- **MSGJOBQ parameter spacing differs between branches:** the scheduled branch
  calls MSGJOBQ with 'SDO_RAS  ' (two trailing spaces, positional parameter)
  while the immediate branch uses PARM('SDO_RAS   ') (three trailing spaces).
  Both refer to the 7-character job name SDO_RAS padded to different lengths.
- **Indicator housekeeping:** SETOF 2123 resets the school, school-lock and
  one unused indicator each round; the indicator-block clear (MOVEA '00000000'
  *IN,25) resets the schedule/report field indicators each round. Indicator 23
  is reset but never set anywhere in the active code (legacy).
- **Defensive work-file write:** WRTDTA chains WRKDLC before writing so a
  pre-existing row for the school is not duplicated; on a fresh temporary
  member the chain always misses.
- **MENUCTL chain failure ignored:** the CHAIN at start-up has a 99 indicator
  but no branch tests it.
- **PRINT capability declared** on SPM108FM but never used (no OPRINT, no
  printer file).

### 23.3 Missing Documentation

- WRKDLC, TBLSTR and MENUPRF file definitions not staged; record layouts
  inferred from usage.
- SPM109JQ (report content and work-file consumption) not staged.
- SGM527, SGM525, MENU16, MSGJOBQ, DAT505, DAT506, DATGET, DATCHG, IDATE,
  DATE10, DAT507, MBRGET, ADDMBR, ZAPMBR sources not staged with this module.
- Control option 8228 definition and maintenance not in this module's source.

### 23.4 Commented-out / removed code (Modification History)

- Column-7 '-' lines in SPM108.RPG: **0**. Column-7 '*' lines: **106**
  (header banner, section banners, inline comments and the disabled blocks
  below). CLP comments are /* */ blocks (header lines 1-8, line 44, line 46).
- **CLP line 44:** `/* GOTO INTERACT */` -- disabled direct interactive run
  path; all runs now go through SBMJOB.
- **RPG lines 264-279 (column 7 '*'):** disabled "blank school = write all
  schools" block -- iterated TBLSTR from its lowest key, chained the
  school-authorisation file (SCHUAL) and wrote each school into WRKDLC. This
  is replaced by passing the all/multi flag and letting SPM109JQ resolve the
  school list.
- **RPG lines 311-314 (column 7 '*'):** disabled legacy SCHUAL chain check
  (with its SETOF of the school-field indicator), replaced by the active
  SGM527 call (lines 306-310).
- **RPG line 120 (column 7 '*'):** single disabled statement that would have
  cleared the error line in the report-selection branch.
- **Change markers in columns 1-5 on ACTIVE lines** (not comments -- the code
  is live): marker 'tlh--' (lines 260, 264); '04046' (lines 261, 331); '11012'
  (lines 295, 305, 314); '12012' (line 291); '|' and '--' markers (lines
  292-294, 315-318). The 04046 and 12012 amendments reworked how the
  all/multi flag is set (blanked at initialisation; set to N for blank school
  in WRTDTA); the 11012/12012 amendments replaced the legacy SCHUAL check
  with SGM527.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in this module | Mark |
|---|---|---|
| SPM108FM | Display file (WORKSTN CF E), EXFMT SCRN1 | Available (SCSRC) -- staged in 01_SOURCE_FILE\SPM108CL_Studio_Receipt_In_Advance_Listing\ |
| MENUCTL | IF E DISK UC: OPEN, CHAIN, CLOSE | Available (CTLSRC) -- always-available CTLSRC object |
| TBLSTR | IF E K DISK: CHAIN by school number | Not found -- definition not staged in any staged library; file in production use |
| MENUPRF | IF E K DISK: CHAIN by user ID | Not found -- definition not staged in any staged library; file in production use |
| WRKDLC | UF E K DISK A: CHAIN, WRITE (temp member created by CLP) | Not found -- definition not staged in any staged library; file in production use |
| SCHUAL | referenced only by disabled code and inside SGM527 | Not found -- no direct access in active code |

### A.2 Programs

| Program | Relationship | Mark |
|---|---|---|
| SPM108CL | Control program (this module) | Available (SCSRC) -- staged |
| SPM108 | Interactive program (this module) | Available (SCSRC) -- staged |
| SPM109JQ | SBMJOB target (batch report, job SDO_RAS) | Available (SCSRC) -- SPM program family; source not staged with this module |
| SST632 | CALL from SPM108 (Cmd 02, multi-school selection) | Available (SCSRC) -- SST program family; source not staged with this module |
| SGM527 | CALL from SPM108 (user-to-school authorisation) | Available (SCSRC) -- SGM program family; source not staged with this module |
| SGM525 | CALL from SPM108 (date format check) | Available (SCSRC) -- SGM program family; source not staged with this module |
| DATE10 | CALL from SPM108 (screen date with century) | Available (CTLSRC) -- always-available CTLSRC program |
| DAT507 | CALL from SPM108 (DMY to YMD conversion) | Available (CTLSRC) -- always-available CTLSRC program |
| MENUCTL | Screen control file/program, OPEN/CHAIN | Available (CTLSRC) -- always-available CTLSRC object |
| MSGJOBQ | CALL from SPM108CL (job status, x2) | Available (CTLSRC) -- always-available CTLSRC program |
| MBRGET | CALL from SPM108CL (temp member name) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\MBRGET.rpg, 13 lines, real content) |
| ADDMBR | CALL from SPM108CL (add WRKDLC member) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\ADDMBR.clp, 57 lines, real content) |
| ZAPMBR | CALL from SPM108CL (delete member on cancel) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\ZAPMBR.clp, 24 lines, real content) |
| MENU16 | CALL from SPM108CL (control option 8228) | Available (staged in 01_SOURCE_FILE\SST930_Print_Student_IU_Transaction\MENU16.rpg, real content) |
| DAT505 | CALL from SPM108 (date split) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\DAT505.rpg, 86 lines, real content) |
| DAT506 | CALL from SPM108 (year range check, x2) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\DAT506.rpg, 71 lines, real content) |
| DATGET | CALL from SPM108 (system date) | Not found -- staged copy in _SUBPROGRAMS is a 3-line stub (placeholder only) |
| DATCHG | CALL from SPM108 (date format conversion, x2) | Not found -- staged copy in _SUBPROGRAMS is a 3-line stub (placeholder only) |
| IDATE | CALL from SPM108 (calendar validation) | Available (staged in 01_SOURCE_FILE\_SUBPROGRAMS\IDATE.rpg, 87 lines, real content) |

Not-found programs list for this module: **DATGET, DATCHG** (staged copies are
3-line stubs only; MBRGET/ADDMBR/ZAPMBR/DAT505/DAT506/IDATE/MENU16 all Available staged). File
definitions not staged: TBLSTR, MENUPRF, WRKDLC, SCHUAL (indirect only).

### A.3 Display Files

| File | Mark |
|---|---|
| SPM108FM (SCRN1) | Available (SCSRC) -- staged |

### A.4 Printer Files

None. (SPM108FM declares PRINT capability; no printer file is used.)

### A.5 Summary

- 1 display file, 4 database access paths (screen control, menu preference,
  school table, work-file), 13 direct program calls (RPG) and 6 CL calls
  (including SBMJOB submission), 1 report job (SPM109JQ via SBMJOB).
- Files written: WRKDLC (temporary member, single row maximum).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Location | Lines |
|---|---|---|
| SPM108.RPG | 01_SOURCE_FILE\SPM108CL_Studio_Receipt_In_Advance_Listing\SPM108.RPG | 378 |
| SPM108CL.CLP | 01_SOURCE_FILE\SPM108CL_Studio_Receipt_In_Advance_Listing\SPM108CL.CLP | 74 |
| SPM108FM.DSPF | 01_SOURCE_FILE\SPM108CL_Studio_Receipt_In_Advance_Listing\SPM108FM.DSPF | 101 |

Line references used throughout this document are to the staged files above.

## Appendix C: Prompt Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial functional specification (Business View v2, markdown) from staged source; embeds BR wiki, user stories, and ERD (Sections 8, 9, 9A) |

## Appendix D: Program Call Matrix

### D.1 SPM108CL.CLP

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 32 | MBRGET | CALL PGM | &MBR1 (8) | Temp member name used by ADDMBR/OVRDBR/SPM109JQ/ZAPMBR |
| 33 | ADDMBR | CALL PGM | 'WRKDLC' &MBR1 | Member added before the screen opens |
| 36-38 | SPM108 | CALL PGM | &ASDT (out), &REP1, &REP2, &MTRNUM, &XRUNDT (out), &XRUNTM, &CANCOD (out) | &CANCOD tested at line 40; &XRUNDT tested at line 56 |
| 49-50 | MENU16 | CALL PGM | &CTLQS=8228 (in), &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL (out) | &CTLQAL used as JOBQ for SBMJOB |
| 59-61 | SPM109JQ | SBMJOB | &ASDTC, &REP1, &REP2, &MTRNUM, &MBR1; JOB(SDO_RAS) JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM) | Scheduled submission |
| 62 | MSGJOBQ | CALL PGM | 'SDO_RAS  ' (positional) | Job status displayed |
| 66-68 | SPM109JQ | SBMJOB | &ASDTC, &REP1, &REP2, &MTRNUM, &MBR1; JOB(SDO_RAS) JOBQ(&RUNQ) | Immediate submission |
| 69 | MSGJOBQ | CALL PGM | PARM('SDO_RAS   ') | Job status displayed |
| 72 | ZAPMBR | CALL PGM | 'WRKDLC  ' &MBR1 | Temp member deleted on cancel |

### D.2 SPM108.RPG

| Call site (line) | Callee | Type | Parameters | Return handling |
|---|---|---|---|---|
| 40 | MENUPRF | CHAIN | USERID (97) | Found: home school ref = MENUSR; 97: home school ref = 0 |
| 60-61 | SST632 | CALL | *BLANK (in), MTRNUM (out, 1) | 'Y' -> multi mode, field locked; else single mode, flag N |
| 85-89 | DAT507 | CALL | WASDT (in, DMY), 'DMY'/'YMD' formats, ZASDT (out, 80) | ZASDT returned to CLP as as-at date |
| 93-95 | SGM525 | CALL | WASDT (in), ERRFDT (out, 1) | 'Y' -> ERR 10 message, redisplay |
| 103-106 | DAT506 | CALL | WASDT (in), ERRFDT (out, 1), ERROR (out) | 'Y' -> utility message, redisplay |
| 141-144 | DAT505 | CALL | WRUNCN (out), WRUNDT (out), WWRUND (in) | 6-digit run-at date + century |
| 146-149 | IDATE | CALL | WRUNDT (in, 'SYS'), ERRYN (out, 1) | 'Y' -> ERR 05, redisplay |
| 159-162 | DAT506 | CALL | WWRUND (in), XERROR (out, 1), ERRMSG (out, 34) | 'Y' -> ERRMSG shown, redisplay |
| 171-176 | DATCHG | CALL | WRUNDT ('SYS'), 'YMD' out, SCHDAT (out), SCHCEN (out) | Compared against current date/century |
| 306-309 | SGM527 | CALL | INUSR# (user ref, 50), WTRNUM (school, 30), OUTCDA (out, 1) | Not 'Y' -> ERR 02, redisplay |
| 336-337 | DATGET | CALL | QDATE (out, 60) | System date for INIT |
| 342-347 | DATCHG | CALL | QDATE ('SYS'), 'YMD' out, XDATE/XCENT (out) | Current date/century for past-date checks |
| 349-350 | DATE10 | CALL | SCDATE (out) | Screen date with century |
| 353-357 | DAT507 | CALL | SCDATE ('DMY'), 'YMD' out, SYSDAT (out, 80) | As-at default date |

File operations (SPM108.RPG): OPEN/CHAIN/CLOSE MENUCTL (36-38); CHAIN TBLSTR
(296, 99); CHAIN WRKDLC (254, 99); WRITERR WRKDLC (256).
