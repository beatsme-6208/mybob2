# Course Receipt In Advance Listing

## Functional Specification and Logical Design Document

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Display file | SPM787FM |
| Batch report program | SPM788JQ (submitted job name RA_RPT) |
| Source staged folder | 01_SOURCE_FILE\SPM787CL_Course_Receipt_In_Advance_Listing |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

No rendered images are produced for this module (markdown-only build). The
entity relationship diagram is embedded as a fenced mermaid erDiagram block
in section 9A.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (full standalone Business Rules Wiki embedded)
9. User Stories (full standalone User Stories embedded)
9A. Embedded ERD (Business View) (full standalone ERD embedded)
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

This module implements the "Course Receipt In Advance Listing" menu option.
A user opens a single selection screen where they choose:

- the school scope (multi-school selection, one entered school number, or the
  default all-schools scope),
- one or both report formats (details by school/base/course-unit, or summary
  by school/item month),
- the report date "as at" (defaults to today), and
- optionally a future run-at date and time for scheduling the report job.

The interactive program (SPM787) validates every selection on the screen and
loops until the user either cancels (Cmd 01) or accepts (Cmd 07). On accept,
any entered single school is recorded in a per-run workfile, and the CL
wrapper (SPM787CL) submits the report program SPM788JQ as job RA_RPT to the
job queue named by system option 8228 - immediately, or scheduled for the
entered date and time. On cancel, the per-run workfile member is deleted and
nothing is submitted. The actual report layout is produced by SPM788JQ,
whose source is not staged for this module.

## 2. Program Overview

| Attribute | Value |
|---|---|
| Function | Collect, validate and hand off selections for the receipt-in-advance report(s) |
| Trigger | Menu selection (CL wrapper SPM787CL invoked from the menu) |
| User interface | One display screen, SPM787FM (24 x 80) |
| Type | Interactive RPG (OPM) driven by a CL wrapper; hands off to a batch job |
| Programs | SPM787CL (CL), SPM787 (RPG), SPM788JQ (batch, not staged) |
| Files | SPM787FM (display), MENUCTL, TBLSTR, MENUPRF, WRKDLC (workfile), SDS (system descriptor space) |
| Authorization in CLP | None (no SGM580 / GETUSR / other auth call in the CLP) |
| In-program access control | Menu preference lookup (MENUPRF); school authorization call (SGM527) present in source but COMMENTED OUT |
| Output | Submitted batch job RA_RPT; spooled report from SPM788JQ (layout not in staged source) |

Parameter handoff (CL wrapper to interactive program, all pass by reference):

| # | Name (RPG) | CLP variable | Type | Meaning |
|---|---|---|---|---|
| 1 | ZASDT | &ASDT | numeric 8 0 | Report date as at (returned in YYYYMMDD numeric form) |
| 2 | WREP1 | &REP1 | char 1 | Report 1 flag (X = selected) |
| 3 | WREP2 | &REP2 | char 1 | Report 2 flag (X = selected) |
| 4 | MTRNUM | &MTRNUM | char 1 | Multiple-school flag (Y = specific school set, N = all schools, blank = not yet set) |
| 5 | WRUNDT | &XRUNDT | numeric 6 0 | Run at date (0 = run immediately) |
| 6 | WRUNTM | &XRUNTM | numeric 6 0 | Run at time (0 = not scheduled) |
| 7 | CANCOD | &CANCOD | char 8 | Result: CANCEL / ACCEPT |

## 3. Functional Specification

### 3.1 Purpose

Produce the Course Receipt In Advance listing(s) for the selected school
scope, report format(s) and report date. The interactive part of the module
is a validated selection screen; the production of the listing itself is a
submitted spooled job.

### 3.2 Selection screen

The screen (SPM787FM) shows:

- Title "Receipt-In-Advance Listing" and a control-centre indicator.
- Current system date and time (top line).
- An error message line (row 21).
- School: a 3-digit school number field plus a school label. The label
  cycles between "(Blank = all authorised schools)" (no selection),
  "(Blank = all)" and "Multi-selected" (multi-select chosen).
- Report Date As At: DD/MM/YYYY, defaulted to today.
- Report(s) Include: two single-character checkboxes -
  "1. Details by School, Base, Course - Unit" and
  "2. Summary By School, Item Month" - each marked X to include.
- Run at Date (DD/MM/YYYY) and Run at Time (HH:MM:SS), both optional.
- Help line: Cmd 01 = Return, Cmd 02 = Multi School, Cmd 07 = Accept
  Selections.

### 3.3 User commands

| Key | On-screen text | Effect |
|---|---|---|
| Cmd 01 | Return | Cancel the request (cancel code CANCEL, no job submitted) |
| Cmd 02 | Multi School | Open the multi-store selection program (SST632) to choose one or many stores |
| Cmd 07 | Accept Selections | Validate all fields; on success write the school selection to the per-run workfile, return ACCEPT and let the CL wrapper submit the report job |

### 3.4 What the module does with the selections

- Multiple-school flag: Y when a specific school set applies (single school
  entered and recorded, or multi-select returned a selection); N when no
  school was picked after a multi-select attempt. Blank at start.
- Single school entered: recorded in the per-run workfile WRKDLC (dedup by
  school number) only in non-multi-select mode.
- Report date as at: normalized to YYYYMMDD numeric and handed to the CL
  wrapper, which converts to character form for the batch job.
- Run at date/time: passed through; the CL wrapper either submits immediately
  (both zero) or schedules the job with SCDDATE/SCDTIME.
- Job: program SPM788JQ, job name RA_RPT, job queue from system option 8228
  (via MENU16), parameters = report date (char), report 1 flag, report 2
  flag, multiple-school flag, workfile member name.
- After submission the user's job receives a message via MSGJOBQ for job
  RA_Rpt.

## 4. Logical Application Structure

### 4.1 CL wrapper SPM787CL (step sequence)

1. MBRGET: obtain a free workfile member name (&MBR1).
2. ADDMBR: add that member to WRKDLC.
3. OVRDBF: override WRKDLC to that member for the run.
4. CALL SPM787 with the seven parameters (section 2 table).
5. If CANCOD = CANCEL: ZAPMBR (delete the member), DLTOVR FILE(*ALL), end.
6. MENU16 with option 8228: retrieve the job queue name for the report.
7. Convert the numeric report date to character form.
8. If run at date = 0: SBMJOB SPM788JQ immediately to that job queue
   (SCREEN1 label); otherwise SBMJOB the same command scheduled with
   SCDDATE/SCDTIME.
9. MSGJOBQ: notify the user's job queue about job RA_Rpt.
10. DLTOVR FILE(*ALL); end.

### 4.2 Interactive program SPM787 (structure)

- File section: SPM787FM (workstation); MENUCTL, TBLSTR, MENUPRF (lookup);
  WRKDLC (workfile, append); user id read from SDS. A file specification for
  SCHUAL is commented out (disabled authorization design).
- Initialization:
  - OPEN/CHAIN/CLOSE MENUCTL (chain result not subsequently tested).
  - CHAIN MENUPRF on user id; if not present, add a new record for the user.
  - Sub-procedure INIT: clear school fields, load title text, set the school
    label to the all-schools description, blank the multiple-school flag,
    fetch the system date (DATGET + DATCHG to century + date), get the
    century-inclusive screen date (DATE10) and default the report date as at
    to today (DAT507 DMY to YMD).
- Main screen loop (tag START): display screen, clear error line, clear the
  field-error highlight group, process keys, validate, and either re-loop or
  exit.
- Sub-procedures:
  - CHKSTR: school validation (see section 6, rule R5; note the as-patched
    structure in section 23, S1).
  - WRTDTA: write the selected single school to WRKDLC if not already
    present; sets the multiple-school flag.
- Exit (tag ENDPGM): normal program return.

## 5. Process Flow

Numbered narrative of the complete run:

1. Menu invokes SPM787CL.
2. CLP obtains a free WRKDLC member name, adds it, and overrides WRKDLC to it.
3. CLP calls SPM787.
4. SPM787 chains MENUCTL (no visible use of the result), chains MENUPRF for
   the user id (adds a record if missing), runs INIT (defaults, including
   report date = today).
5. Screen displays. Error line blank; per-field highlight indicators cleared.
6. User acts:
   - Cmd 01 (Return): cancel code CANCEL; go to end (step 13).
   - Cmd 02 (Multi School): SST632 opens; if a store selection is returned
     the school field is cleared, label "Multi-selected", single-school
     entry write-protected; if no selection, label "(Blank = all authorised
     schools)" and the multiple-school flag is N.
   - Cmd 07 (Accept Selections): proceed to validation.
7. If not in multi-select write-protect mode, school validation runs
   (CHKSTR): as patched, the school-table chain runs only when no school
   number is entered; a chain failure shows "School selected does not
   exist." and re-displays. (See section 23 S1.)
8. Report date as at validation: not blank (error 09); valid date (SGM525,
   error 10); within year range (DAT506). Each failure re-displays with the
   field highlighted.
9. On success the report date is converted to YYYYMMDD numeric.
10. Report selection validation: at least one of the two checkboxes must be
    X (error 03 otherwise).
11. Schedule validation (only if run at date or time is non-zero):
    both zero = run immediately (skip); date blank with time present =
    error 05; date must be a real calendar date (IDATE, error 05) and in
    range (DAT506); date must not be before today (error 06); time must not
    be zero (error 07); time must be 000000 to 235959 with minutes and
    seconds components each at most 59 as computed by the source (error 08,
    see S2); if date is today, time must not be earlier than the current
    system time (error 08).
12. All validations passed: the school selection is written to the workfile
    (WRTDTA, single-school mode only), cancel code ACCEPT, program ends.
13. If CANCEL: CLP deletes the WRKDLC member, releases overrides, ends.
14. If ACCEPT: CLP looks up option 8228 (MENU16) for the job queue, converts
    the report date to character, submits SPM788JQ as job RA_RPT
    (immediately or scheduled), sends the MSGJOBQ notification, releases
    overrides and ends.
15. The batch job RA_RPT runs SPM788JQ with the accepted parameters and the
    workfile member name, producing the spooled listing(s) (layout not in
    staged source).

## 6. Decision Logic

| Rule | Condition | Outcome |
|---|---|---|
| R1 | Cmd 01 pressed | Cancel: cancel code CANCEL, exit, no job |
| R2 | Cmd 02 pressed and SST632 returns Y | Multi-select mode: school field cleared, label "Multi-selected", single-school entry write-protected |
| R3 | Cmd 02 pressed and SST632 returns not Y | Label "(Blank = all authorised schools)", multiple-school flag N |
| R4 | Cmd 07 pressed | Run all validations R5 to R11 |
| R5 | School validation (non-multi-select mode): school-table chain on key (user number, school number) fails | "School selected does not exist." (01), school field highlighted, re-display. As patched, the chain executes only when no school number was entered (S1) |
| R6 | Report date as at is blank/zero | "Report date as at must not be blank !" (09), re-display |
| R7 | Report date as at is not a valid date (SGM525) | "Report date as at must be in YYYYMM format." (10), re-display |
| R8 | Report date as at outside year range (DAT506) | Re-display (utility error) |
| R9 | Both report checkboxes blank | "At least one report must be selected." (03), both checkboxes highlighted, re-display |
| R10 | Run at date blank but run at time non-zero | "Invalid Run at Date entered." (05), date highlighted, re-display |
| R11 | Run at date not a calendar date (IDATE) or out of year range (DAT506) | "Invalid Run at Date entered." (05) or utility error, re-display |
| R12 | Run at date before today | "Run at Date cannot be before Current Date." (06), re-display |
| R13 | Run at time zero while a date is entered | "Run at Time can only be 0 if the Run at Date is blank." (07), time highlighted, re-display |
| R14 | Run at time outside 000000-235959, or minutes/seconds component tests fail (as computed by source, see S2), or same-day time earlier than current system time | "Invalid Run at Time entered." (08), re-display |
| R15 | Both run at date and time zero | No scheduling: job submitted immediately |
| R16 | All validations passed on Cmd 07 | Write school selection (single-school mode), cancel code ACCEPT, exit |

## 7. State Transitions

States of the interactive run:

| State | Entry | Events | Next state |
|---|---|---|---|
| INITIALIZED | Program start after MENUCTL/MENUPRF handling and INIT | - | AWAITING INPUT |
| AWAITING INPUT | Screen displayed | Cmd 01 | CANCELLED |
| AWAITING INPUT | Screen displayed | Cmd 02 | MULTI-SELECT (SST632) |
| MULTI-SELECT | SST632 returned | Y = selection made | AWAITING INPUT (write-protected school field, label "Multi-selected") |
| MULTI-SELECT | SST632 returned | no selection | AWAITING INPUT (label all-schools, flag N) |
| AWAITING INPUT | Screen displayed | Cmd 07 with any validation failure | AWAITING INPUT (re-display with highlighted field + message) |
| AWAITING INPUT | Screen displayed | Cmd 07 with all validations passed | ACCEPTED (workfile written if applicable) |
| CANCELLED | Cancel code CANCEL returned to CLP | CLP deletes workfile member | ENDED (no job) |
| ACCEPTED | Cancel code ACCEPT returned to CLP | CLP submits job RA_RPT (now or scheduled) | ENDED (job submitted) |

## 8. Business Rules

# Course Receipt In Advance Listing

## Business Rules Wiki

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Batch report program | SPM788JQ (job RA_RPT) |
| Screen | SPM787FM |
| Source staged folder | 01_SOURCE_FILE\SPM787CL_Course_Receipt_In_Advance_Listing |
| Document date | 2026-12-20 |

### 1. Purpose

This module lets a user request the Course Receipt In Advance report(s). On the
selection screen the user chooses:

- which school(s) the report covers (multi-select, one single school number,
  or the implicit set built by the multi-select),
- which of the two report formats to produce (details or summary),
- the report date "as at", and
- optionally a future date and time at which the report job should run
  (scheduling).

The interactive program only collects and validates the selections. It then
hands the selections to the CL wrapper, which submits the actual report
program (SPM788JQ) as a spooled job named RA_RPT, either immediately or
scheduled for the requested time.

### 2. Authorization and access control

- BR-01: The CL wrapper (SPM787CL) performs NO authorization call (no SGM580,
  no GETUSR) before invoking the interactive program. Access gating for this
  menu is not present in the staged source of SPM787CL.
- BR-02: On startup the interactive program chains the per-user menu
  preference record (file MENUPRF) on the user id of the job (user id read
  from the job's system descriptor space). If the record does not exist, a
  new one is created for the user. The resulting user number is kept and is
  used (together with the school number) as the chain key into the school
  table (TBLSTR).
- BR-03: A school authorization check (program SGM527, checking the sales
  team / staff file for user access to the selected school) was introduced on
  12-Jan-2012 and produces the screen message "You are not authorised to
  access this school." (error text 02). This check is COMMENTED OUT of the
  active code in the current source; only the school-existence branch of the
  school-validation sub-routine is active. See Section 10 (source
  observations) for the exact structure.
- BR-04: When the user returns from the multi-school selection WITHOUT any
  school selected, the selection field is set back to "blank = all" and the
  multiple-school flag is set to N (all schools); no school is written to the
  report workfile by this program in that case.

### 3. School selection rules

- BR-05: The user may select schools in exactly two ways:
  (a) Cmd 02 "Multi School" opens the multi-store selection program (SST632).
      If SST632 returns Y, at least one store was selected: the single-school
      number field is cleared, the school label displays "Multi-selected", and
      a write-protect indicator is set so the single-school entry path (and the
      single-school validation sub-routine) is bypassed for the run.
      If SST632 returns anything other than Y, the label displays "(Blank =
      all authorised schools)" and the multiple-school flag is set to N.
  (b) The user types a single school number into the School field.
- BR-06: The multiple-school flag (one character, passed to the CL wrapper and
  on to the batch report) carries: Y = a specific school set applies
  (single school entered, or the single-school write path executed), N = all
  schools. The flag is blanked at program start and is set by the program
  during the run (Y in the multi-select branch when SST632 returns Y, N in the
  no-selection branch and in the single-school write path).
- BR-07: Single-school validation (sub-routine CHKSTR, executed only when the
  write-protect indicator is off, i.e. not in multi-select mode):
  The chain key into the school table is the combination (user number, school
  number). If the chain fails (school not found for the key), the screen
  message "School selected does not exist." (error text 01) is displayed,
  indicator 21 is set (highlights the school field), and the screen is
  re-displayed. If the chain succeeds, the school name is taken from the
  school table and shown in the school label field. The commented-out SGM527
  branch (BR-03) would additionally reject schools the user is not authorised
  for; it is not active in the current source.
  NOTE (as-patched structure): after the 12-Jan-2012 patch, in the active
  code the school-table chain executes only in the branch where no school
  number has been entered; when a school number IS entered the sub-routine
  performs no check at all (see Section 10, observation S1). This is recorded
  exactly as the source reads.
- BR-08: When a single school number is entered (write-protect indicator off
  and school number not zero) the sub-routine WRTDTA writes that school number
  to the per-run workfile WRKDLC, but only if that school is not already
  present in the workfile (chain test first); the multiple-school flag is set
  to Y for the run. In multi-select mode (write-protect indicator on) this
  program writes nothing to the workfile itself; any workfile contents in
  that mode come from the multi-select program (SST632) -- SST632's own
  behaviour is not in this module's staged source.

### 4. Report format selection rules

- BR-09: Exactly two report formats exist, each with a single-character
  checkbox that may contain X or blank:
  1. Details by School, Base, Course - Unit
  2. Summary By School, Item Month
- BR-10: At least one of the two report checkboxes must contain X. If both
  are blank, the screen message "At least one report must be selected."
  (error text 03) is displayed, indicators 27 and 28 are set (highlight both
  checkboxes), and the screen is re-displayed. When at least one is X, the
  indicators are cleared.
- BR-11: The screen also carries the error text 04 "Please use 'X' only"; no
  active code path in SPM787 sets this message (the checkboxes are not
  format-checked to X in the active code). Recorded as present-but-unused in
  the source.

### 5. Report date "as at" rules

- BR-12: The report date as-at field (DD/MM/YYYY display) defaults to the
  current system date at program start.
- BR-13: The report date as-at must not be blank. If it is zero/blank, the
  message "Report date as at must not be blank !" (error text 09) is shown,
  indicator 26 is set (highlights the field), and the screen is re-displayed.
- BR-14: The report date as-at must be a valid DDMMYYYY date (checked by
  SGM525). If invalid, the message "Report date as at must be in YYYYMM
  format." (error text 10) is shown. Note: the message text says YYYYMM but
  the field is a full DD/MM/YYYY date; the message is reproduced verbatim
  from the source screen constants. Indicator 26 is set and the screen is
  re-displayed.
- BR-15: The report date as-at must be within the acceptable year range
  (checked by DAT506). If out of range, indicator 26 is set and the screen is
  re-displayed (the year-range error text comes from DAT506 itself; DAT506's
  staged source is not in this module, so its exact message is Unable to
  determine from source code).
- BR-16: After validation the date is normalized to YYYYMMDD numeric form and
  passed to the CL wrapper (which passes it to the batch report as the "as
  at" date).

### 6. Schedule (run at date / run at time) rules

- BR-17: If BOTH the run at date and run at time are left zero/blank, the
  report job is submitted immediately (no scheduling).
- BR-18: If a run at date is entered, the run at date must be non-blank
  (when the time is non-zero but the date is blank): message "Invalid Run at
  Date entered." (error text 05), indicator 31 set (highlights the date
  field), screen re-displayed.
- BR-19: The run at date must be a real calendar date (checked by IDATE in
  system format). If not: error text 05, indicator 31, re-display.
- BR-20: The run at date must be within the acceptable year range (checked by
  DAT506). If not: the error message returned by DAT506 is displayed,
  indicator 31, re-display (DAT506 message text Unable to determine from
  source code).
- BR-21: The run at date must not be before the current system date
  (compared century then date). If it is in the past: message "Run at Date
  cannot be before Current Date." (error text 06), indicator 31, re-display.
- BR-22: If a run at date is entered, the run at time must not be zero:
  message "Run at Time can only be 0 if the Run at Date is blank."
  (error text 07), indicator 32 set (highlights the time field), re-display.
- BR-23: The run at time must be within 000000 to 235959 (HH:MM:SS display).
  If out of range: message "Invalid Run at Time entered." (error text 08),
  indicator 32, re-display.
- BR-24: The run at time must have minutes and seconds components each not
  greater than 59. As written in the source, the "minutes" test value is the
  whole run-at-time value divided by 100 (i.e. the hours-and-minutes part as
  a number) and the "seconds" test value is the whole run-at-time value as
  entered; both are tested <= 59. Observable consequence: with a run at date
  entered, only time values of 59 or less numerically pass both tests (see
  Section 10, observation S2). If a test fails: error text 08, indicator 32,
  re-display.
- BR-25: If the run at date equals today, the run at time must not be earlier
  than the current system time. If it is: error text 08, indicator 32,
  re-display.

### 7. Accept / cancel behaviour

- BR-26: Cmd 01 (Return key) on the screen cancels the request: the cancel
  code is set to CANCEL and the interactive program ends. The CL wrapper then
  deletes the per-run workfile member (ZAPMBR) it had created, releases all
  file overrides, and ends without submitting any report job.
- BR-27: Cmd 07 (Accept Selections key) accepts: the interactive program
  writes the selected school to the workfile per BR-08 (if applicable), sets
  the cancel code to ACCEPT, and ends. The CL wrapper then submits the report
  job.
- BR-28: The interactive program is a screen loop: after each display it
  re-validates all fields (BR-07 through BR-25); any failed validation sets
  the relevant highlight indicator and re-displays the screen. The per-field
  error highlight indicators (26, 27, 28, 31, 32) are reset before each
  re-display, so only the current failure is highlighted.

### 8. CL wrapper behaviour (SPM787CL)

- BR-29: Before invoking the interactive program the CL wrapper:
  (a) calls MBRGET to obtain a free workfile member name,
  (b) calls ADDMBR to add that member to the workfile WRKDLC, and
  (c) overrides WRKDLC to that member (OVRDBF), so all workfile activity of
  the run (and later the batch job) is isolated in one member.
- BR-30: The CL wrapper calls the interactive program with: report date as-at
  (defaulted to 0/blank by the CLP), report 1 flag, report 2 flag,
  multiple-school flag, run at date, run at time, and a cancel/accept code
  output.
- BR-31: If the interactive program returns CANCEL (BR-26), the CL wrapper
  deletes the workfile member (ZAPMBR), releases all overrides (DLTOVR
  FILE(*ALL)) and ends.
- BR-32: If the interactive program returns ACCEPT, the CL wrapper:
  (a) looks up system option 8228 (via MENU16) to obtain the job queue name
      for the report (the CLP comment labels the option "the name of the
      JOBQ"; the program actually stores the returned alarm-queue-name field
      of the option table in the job queue variable -- recorded as written,
      see Section 10 observation S5),
  (b) converts the numeric report date to its character form,
  (c) submits the report program SPM788JQ as job RA_RPT with parameters:
      report date as at (character), report 1 flag, report 2 flag,
      multiple-school flag, and the workfile member name.
- BR-33: If the run at date was zero, the job is submitted to the job queue
  immediately. If the run at date was non-zero, the job is submitted to the
  same job queue but SCHEDULED (SCDDATE/SCDTIME) for the entered date and
  time.
- BR-34: After submission the CL wrapper calls MSGJOBQ to notify the user's
  job queue about job RA_RPT, releases all file overrides (DLTOVR FILE(*ALL))
  and ends. The batch job later picks up its own workfile member by name
  (passed as a parameter), so releasing the override in the interactive job
  does not affect the batch job.

### 9. Batch report handoff

- BR-35: The actual listing is produced by SPM788JQ, a spooled job named
  RA_RPT. SPM788JQ's source is not staged; its report layout, selection
  logic, and spool files are Unable to determine from source code.

### 10. Screen messages and constants (verbatim from source)

Screen constants (display file SPM787FM + program constant area):

Title (TTL 01): Receipt-In-Advance Listing
Control-line descriptions (DSC):
  01: (Blank = all)
  02: (Blank = all authorised schools)
  03: Multi-selected
Error texts (ERR):
  01: School selected does not exist.
  02: You are not authorised to access this school.
  03: At least one report must be selected.
  04: Please use 'X' only
  05: Invalid Run at Date entered.
  06: Run at Date cannot be before Current Date.
  07: Run at Time can only be 0 if the Run at Date is blank.
  08: Invalid Run at Time entered.
  09: Report date as at must not be blank !
  10: Report date as at must be in YYYYMM format.

Screen layout (24 x 80, from SPM787FM.DSPF):
  Row 1: title (receipt-in-advance listing name), control centre indicator,
         current system date, current system time
  Row 2: error message line
  Row 6: School.....: [3-digit school number] [school label]
  Row 9: Report Date As At: [DD/MM/YYYY]
  Row 12-14: Report(s) Include  (X) [1. Details by School, Base, Course -
            Unit]  [2. Summary By School, Item Month]
  Row 18: Run at Date.......: [DD/MM/YYYY]
  Row 19: Run at Time.......: [HH:MM:SS]
  Row 23: help: Cmd 01 = Return | Cmd 02 = Multi School |
         Cmd 07 = Accept Selections

The display file header comment reads "Event performance reporting selection
screen"; this is a carry-over from an earlier version of the screen and does
not match the current menu name. Recorded as source observation S6.

### 11. Source observations (patched code, recorded as found)

- S1 (school validation bypass): The 12-Jan-2012 patch (TAYLH) commented out
  the school-number-branches and the SGM527 authorization call inside the
  school-validation sub-routine. In the resulting active code the school-table
  existence chain sits inside the "school number is zero" branch, so:
  entering a school number performs NO validation (existence or
  authorization), while a blank school number attempts the chain and, since a
  zero school number is not a valid school key, will display error text 01.
  The sub-routine's header comment ("validates if store number entered exist
  in TBLSTR") no longer matches the active logic. Recorded exactly as the
  source reads; business intent is Unable to determine from source code.
- S2 (run-at-time tests): The minutes test divides the whole HHMMSS value by
  100 and compares to 59; the seconds test compares the whole HHMMSS value to
  59. Any time whose value exceeds 59 (i.e. effectively any real clock time)
  fails with error text 08. Recorded exactly as the source reads; business
  intent is Unable to determine from source code.
- S3 (dead branch in workfile sub-routine): A "tlh--"-marked line (active,
  column 7 is not a comment) opens a branch "school number = 0" inside the
  single-school write path that sets the multiple-school flag to N. It is
  unreachable (the enclosing branch requires the school number to be
  non-zero) and the flag is already N at that point. Recorded as found.
- S4 (MSGJOBQ job-name literal): The CL wrapper passes the job-name string
  'RA_Rpt   ' (4 trailing blanks) in one call form and 'RA_Rpt    ' (5
  trailing blanks, 11 characters -- one beyond the 10-character job name) in
  the other. Minor inconsistency; recorded as found.
- S5 (option 8228 mapping): The CLP comment says option 8228 determines "the
  name of the JOBQ"; the option-table field received and used is the field
  labelled alarm-queue-name in the MENU16 parameter list. Recorded as
  written; which physical job queue ends up selected depends on the MENU16
  option-table layout (Unable to determine from source code).
- S6 (screen header): Display file header comment says "Event performance
  reporting selection screen" (see Section 10).
- S7 (user preference): When the user has no menu-preference record, the
  program adds one (Z-ADDMENUSR); the indicator that confirms the add is not
  subsequently tested. If the user number is zero (record could not be
  created), the program continues with a zero user number as part of the
  school chain key. Recorded as found.
- S8 (SCHUAL file): A sales-team/staff file (SCHUAL) appears in a commented-out
  file specification (column 7 = * with a change marker in the sequence
  area); no active code opens or chains it. It is part of the disabled SGM527
  authorization design (BR-03).

### 12. Modification history (from source comments)

| Date | Who | Change |
|---|---|---|
| 30-Jun-2004 | Janice Tay | Original program (CLP, RPG, screen) |
| 04-Apr-2006 | TAYLH | Add flag MTRNUM to indicate multi school selected or blank for all schools (N = all, Y = multi selected); single-school flag set to N when no school selected; MTRNUM blanked at start |
| 11-Jan-2012 | TAYLH | Include check for sales team/staff file (SCHUAL) for user access stores -- SGM527 authorization check added |
| 12-Jan-2012 | TAYLH | Patched the school-validation sub-routine: school-number branches and the SGM527 call commented out; see observation S1. Commented-out block also references an earlier loop over the school table writing all schools of the user's key to the workfile (no longer active) |

## 9. User Stories

# Course Receipt In Advance Listing

## User Stories

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Batch report program | SPM788JQ (job RA_RPT) |
| Document date | 2026-12-20 |

### US-01: Request the receipt-in-advance report for the current date

As a music school administration user, I select the menu option
"Course Receipt In Advance Listing" so that a listing of receipts taken in
advance for courses can be produced.

Acceptance criteria:
- The selection screen displays with the title "Receipt-In-Advance Listing".
- The report date as at is pre-filled with today's date (DD/MM/YYYY).
- The current system date and time are displayed on the top line.
- The school field shows the label "(Blank = all authorised schools)".
- I can choose one or both report formats:
  1. Details by School, Base, Course - Unit
  2. Summary By School, Item Month

### US-02: Run the report for a specific single school

As a user, I enter a school number in the School field so that the report
covers that school.

Acceptance criteria:
- The school number is a 3-digit field.
- When I accept the selections, the entered school number is recorded in the
  per-run workfile (added only if that school is not already recorded for
  this run), and the run is flagged as a specific-school selection (Y).
- Note (as-patched source): with the current active code, an entered school
  number is not validated for existence or for user authorization (the
  validation chain only executes in the blank-school branch); see Business
  Rules wiki BR-07 and observation S1.

### US-03: Run the report for several schools at once (multi-select)

As a user, I press Cmd 02 (Multi School) so that I can pick several schools
in the multi-store selection screen.

Acceptance criteria:
- The multi-store selection program (SST632) opens.
- If I select one or more stores there, the School field is cleared, its
  label changes to "Multi-selected", and the single-school entry is
  write-protected for this run.
- If I close the multi-select screen without any selection, the label shows
  "(Blank = all authorised schools)" and the run is flagged as all-schools
  (N).

### US-04: Be told when my selections are invalid

As a user, when I accept with an incomplete or invalid selection, I want a
clear message on the screen instead of a silent failure.

Acceptance criteria (each failure re-displays the screen with the relevant
field highlighted):
- Report date as at blank: "Report date as at must not be blank !"
- Report date as at not a valid date: "Report date as at must be in YYYYMM
  format." (message verbatim from source; field is DD/MM/YYYY)
- Report date as at outside the acceptable year range: screen re-displayed
  (range error handled by the date-validation utility).
- Neither report format selected: "At least one report must be selected."
- School validation failure (as patched, when no school number is entered):
  "School selected does not exist."

### US-05: Schedule the report to run later

As a user, I enter a Run at Date and Run at Time so that the report job is
submitted for a later time instead of running now.

Acceptance criteria:
- Run at Date is entered as DD/MM/YYYY and must not be blank if a time is
  given ("Invalid Run at Date entered.").
- Run at Date must be a real calendar date and within the acceptable year
  range.
- Run at Date must not be before today ("Run at Date cannot be before
  Current Date.").
- Run at Time is entered as HH:MM:SS and must not be zero when a date is
  given ("Run at Time can only be 0 if the Run at Date is blank.").
- Run at Time must be within 00:00:00 to 23:59:59 and, if the date is
  today, must not be earlier than the current time
  ("Invalid Run at Time entered.").
- If both Run at Date and Run at Time are left blank, the report runs
  immediately (no scheduling).
- The report job (named RA_RPT, program SPM788JQ) is submitted to the job
  queue determined by system option 8228, either immediately or scheduled
  for the entered date and time.
- After submission the user receives a job-queue message for job RA_Rpt.

### US-06: Cancel the request

As a user, I press Cmd 01 (Return) to abandon the request without running
any report.

Acceptance criteria:
- No report job is submitted.
- The per-run workfile member created for the run is deleted.
- The screen ends and control returns to the menu.

### US-07: Receive the report

As a user, I want the report delivered to me as spooled output.

Acceptance criteria:
- The report is produced by the batch job RA_RPT (program SPM788JQ) using
  the selections exactly as accepted (school set, report formats 1 and/or 2,
  report date as at).
- The spooled output name and exact report layout are determined by
  SPM788JQ, whose source is not staged for this module: Unable to determine
  from source code.

### US-08: First-time use for my user id

As a user, on my first use of this function, the system must not fail because
no per-user preference record exists for me.

Acceptance criteria:
- The program looks up my user id in the menu preference file.
- If no record exists, a new record is created for me and the program
  continues.
- If the record already exists, it is used as-is.

### Traceability to business rules

| Story | Business rules |
|---|---|
| US-01 | BR-09, BR-10, BR-12, BR-16 |
| US-02 | BR-06, BR-07, BR-08 |
| US-03 | BR-04, BR-05, BR-06 |
| US-04 | BR-07, BR-10, BR-13, BR-14, BR-15 |
| US-05 | BR-17 to BR-25, BR-32, BR-33, BR-34 |
| US-06 | BR-26, BR-29, BR-31 |
| US-07 | BR-33, BR-34, BR-35 |
| US-08 | BR-02 |

## 9A. Embedded ERD (Business View)

# Course Receipt In Advance Listing

## Entity Relationship Diagram (Business View)

| Item | Value |
|---|---|
| Module (S No) | S646 |
| Menu name | Course Receipt In Advance Listing |
| Entry program (CLP) | SPM787CL |
| Interactive program | SPM787 |
| Document date | 2026-12-20 |

### Entity summary

| Entity | Source file / object | Role in this module |
|---|---|---|
| USER | Job user id (system descriptor space, not a table) | Identifies the running user; key into the user preference record |
| USER_PREFERENCE | MENUPRF | Per-user menu preference record; chained on user id at start, created if missing; supplies the user number used in the school validation key |
| SCHOOL | TBLSTR | School (store) table; existence lookup for the school number with key = user number + school number; source of the school name displayed on screen |
| SELECTED_SCHOOL | WRKDLC (per-run workfile, one member per run) | Accumulates the school numbers the accepted run must cover; one row per school; written by this program for single-school entry and consumed by the batch report |
| REPORT_RUN | Parameter handoff (not a table) | The accepted run: report date as at (YYYYMMDD), report 1 flag, report 2 flag, multiple-school flag, workfile member name; carried by parameters from SPM787 to SPM787CL to SPM788JQ as job RA_RPT |

Relationships (as evidenced in the staged source):
- USER_PREFERENCE is keyed 1:1 on USER (chain on user id; record added when
  missing).
- The SCHOOL existence lookup in this module uses the composite key
  (user number from USER_PREFERENCE, school number); each user number can
  therefore relate to many SCHOOL rows.
- SELECTED_SCHOOL holds one row per school number written for a run; each row
  references a SCHOOL row by school number.
- REPORT_RUN references the SELECTED_SCHOOL set via the workfile member name
  it carries, and is handed to the batch report job RA_RPT.

Note: SCHUAL (sales team / staff file) belongs to the disabled authorization
design (SGM527 call commented out) and is not an active entity of this
module; see Business Rules wiki BR-03 / S8.

### Mermaid ER diagram

```mermaid
erDiagram
    USER {
        char user_id "job user id from system descriptor space"
    }
    USER_PREFERENCE {
        char user_id "key"
        char user_number "used in school chain key"
    }
    SCHOOL {
        numeric school_number "school / store number"
        char school_name "displayed on screen"
        char user_number "chain key part"
    }
    SELECTED_SCHOOL {
        numeric school_number "one row per school for this run"
        char workfile_member "per-run WRKDLC member"
    }
    REPORT_RUN {
        numeric report_date_as_at "YYYYMMDD numeric"
        char report_1_flag "X or blank"
        char report_2_flag "X or blank"
        char multiple_school_flag "Y specific set, N all"
        char workfile_member "member name passed to job"
    }

    USER_PREFERENCE }o--|| USER : "keyed on user id"
    USER_PREFERENCE ||--o{ SCHOOL : "lookup key user number plus school number"
    SCHOOL ||--o{ SELECTED_SCHOOL : "school number recorded for run"
    REPORT_RUN ||--o{ SELECTED_SCHOOL : "run reads school set by member name"
```

## 10. Validation Rules

All validations run in the interactive program on every screen pass; a
failure sets the field's highlight indicator(s), loads the message into the
error line and re-displays the screen. Indicators 25-32 are cleared before
each display; indicators 21 and 23 are cleared at the start of each loop
pass.

| # | Field / condition | Check | Screen message (verbatim) | Highlight indicator(s) | Action |
|---|---|---|---|---|---|
| V1 | School (non-multi-select mode) | Chain TBLSTR on key (user number, school number) | "School selected does not exist." (ERR 01) | 21 | Re-display. As patched, chain only executes when school number is blank (S1) |
| V2 | Report date as at blank | Field zero test | "Report date as at must not be blank !" (ERR 09) | 26 | Re-display |
| V3 | Report date as at valid date | SGM525 | "Report date as at must be in YYYYMM format." (ERR 10, verbatim) | 26 | Re-display |
| V4 | Report date as at year range | DAT506 | Utility-provided (Unable to determine from source code) | 26 | Re-display |
| V5 | Report selection | At least one of the two checkboxes is X | "At least one report must be selected." (ERR 03) | 27, 28 | Re-display |
| V6 | Run at date blank with time present | Date zero test | "Invalid Run at Date entered." (ERR 05) | 31 | Re-display |
| V7 | Run at date calendar validity | IDATE (system format) | "Invalid Run at Date entered." (ERR 05) | 31 | Re-display |
| V8 | Run at date year range | DAT506 | Utility-provided message | 31 | Re-display |
| V9 | Run at date not before today | Century + date compare with system date | "Run at Date cannot be before Current Date." (ERR 06) | 31 | Re-display |
| V10 | Run at time zero with date present | Time zero test | "Run at Time can only be 0 if the Run at Date is blank." (ERR 07) | 32 | Re-display |
| V11 | Run at time range | 000000 to 235959 test | "Invalid Run at Time entered." (ERR 08) | 32 | Re-display |
| V12 | Run at time minutes component | Whole time value divided by 100, must be 59 or less (S2) | "Invalid Run at Time entered." (ERR 08) | 32 | Re-display |
| V13 | Run at time seconds component | Whole time value as entered, must be 59 or less (S2) | "Invalid Run at Time entered." (ERR 08) | 32 | Re-display |
| V14 | Same-day time not in the past | Date equals today and time less than system time | "Invalid Run at Time entered." (ERR 08) | 32 | Re-display |

The screen also carries error text 04 "Please use 'X' only"; no active code
path loads it (recorded as present-but-unused).

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (system descriptor space); per-user record in MENUPRF |
| School / store | TBLSTR row (school number, school name) |
| School selection for a run | WRKDLC workfile row(s) in the per-run member |
| Report format request | Report 1 flag / Report 2 flag (X or blank) |
| Report date as at | Numeric YYYYMMDD (internal) / character (to batch job) |
| Schedule request | Run at date + run at time (zero = immediate) |
| Run outcome | Cancel code CANCEL / ACCEPT |
| Multiple-school flag | Y = specific school set, N = all schools |
| Report job | Job RA_RPT running SPM788JQ on the option-8228 job queue |

## 12. Database Analysis

| File | Access | Use in this module |
|---|---|---|
| SPM787FM | Workstation (display) | The selection screen |
| MENUCTL | Input file (UC), keyed | OPEN, CHAIN, CLOSE at start; chain result not subsequently tested (purpose Unable to determine from source code) |
| TBLSTR | Input file, keyed | School existence lookup in CHKSTR with composite key (user number, school number); school name read back for the label |
| MENUPRF | Input file, keyed | Chain on user id at start; if missing, a new user record is added |
| WRKDLC | Update file, keyed, appendable (workfile) | Chain + conditional write of the selected single school (WRTDTA); per-run member created/overridden/deleted by the CLP via MBRGET/ADDMBR/ZAPMBR |
| SDS | System descriptor space | User id of the running job (source of the MENUPRF key) |
| SCHUAL | (commented-out file specification) | Part of the disabled SGM527 authorization design; not opened by active code |

No physical file definitions are modified by this module; WRKDLC is a
scratch workfile (definition staged in _SUBPROGRAMS).

## 13. Data Flow

```
Menu
  |
  v
SPM787CL
  |  MBRGET -> &MBR1 (free WRKDLC member name)
  |  ADDMBR  WRKDLC &MBR1
  |  OVRDBF  WRKDLC MBR(&MBR1)
  |
  |  CALL SPM787 (&ASDT, &REP1, &REP2, &MTRNUM, &XRUNDT, &XRUNTM, &CANCOD)
  v
SPM787 (screen loop)
  |  reads:  user id (SDS), MENUPRF, TBLSTR, SPM787FM
  |  writes: WRKDLC (single school, dedup)
  |  calls:  SST632, DAT507, SGM525, DAT506, DAT505, IDATE, DATCHG,
  |          DATGET, DATE10
  |  returns: &ASDT = YYYYMMDD numeric, &MTRNUM = Y/N, &CANCOD
  |
  v
SPM787CL (continued)
  |  &CANCOD = CANCEL -> ZAPMBR + DLTOVR + end
  |  MENU16 option 8228 -> job queue name (&RUNQ)
  |  &ASDTC = character form of &ASDT
  |  SBMJOB SPM788JQ (&ASDTC, &REP1, &REP2, &MTRNUM, &MBR1)
  |         JOB(RA_RPT) JOBQ(&RUNQ) [SCDDATE/SCDTIME if scheduled]
  |  MSGJOBQ ('RA_Rpt')
  |  DLTOVR FILE(*ALL) + end
  v
SPM788JQ (batch, not staged) -> spooled report(s)
```

## 14. User Interface Analysis

Screen SPM787FM (24 x 80, DSPSIZ 24 80, CHGINPDFT CS, MSGLOC 24, KEEP,
BLINK, PRINT; control functions CF01/CF02/CF07 defined; no explicit KD* key
entries appear in the staged DDS - key-to-function mapping is as labelled on
the help line).

Layout:

| Row | Content |
|---|---|
| 1 | Title "Receipt-In-Advance Listing" (reverse video), control-centre indicator, "Date:" current date, "Time:" current time |
| 2 | Error message line (60 chars) |
| 6 | "School.....:" school number (3-digit, Z edit) + school label (40 chars) |
| 9 | "Report Date As At:" (DD/MM/YYYY) |
| 12 | "Report(s) Include" and "(X)" |
| 12-14 | Report 1 checkbox + "1. Details by School, Base, Course - Unit"; Report 2 checkbox + "2. Summary By School, Item Month" |
| 18 | "Run at Date.......:" (DD/MM/YYYY) |
| 19 | "Run at Time.......:" (HH:MM:SS) |
| 23 | "Cmd 01 = Return" / "Cmd 02 = Multi School" / "Cmd 07 = Accept Selections" |

Fields:

| Field | Type | Mode | Notes |
|---|---|---|---|
| Title area | 40A | Output | From screen constant TTL 01 |
| Control centre | 40A | Output | Indicator-controlled attribute (RI) |
| School number | 3Y 0 | Input/blankWhenInUse | Z edit; highlighted when indicator 21; hidden and not read (write protect) when indicator 22 |
| School label | 40A | Output | DSC 01/02/03 texts; underlined when indicator 22 is off |
| Report date as at | 8Y 0 | Input | DD/MM/YYYY edit; highlighted when indicator 26; underlined |
| Report 1 checkbox | 1A | Input | Highlighted when indicator 27 |
| Report 2 checkbox | 1A | Input | Highlighted when indicator 28 |
| System date | 8Y 0 | Output | Century-inclusive screen date |
| Run at date | 8Y 0 | Input | DD/MM/YYYY edit; highlighted when indicator 31 |
| Run at time | 6Y 0 | Input | HH:MM:SS edit; highlighted when indicator 32 |
| Error line | 60A | Output | Row 21, high intensity |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (cancel code CANCEL) |
| KB | Cmd 02 Multi School | Call SST632 |
| KG | Cmd 07 Accept Selections | Validate, write workfile, ACCEPT |

## 15. Reports

| Item | Value |
|---|---|
| Report job name | RA_RPT |
| Report program | SPM788JQ (source not staged) |
| Job queue | From system option 8228 (MENU16 lookup) |
| Timing | Immediate (run at date/time both zero) or scheduled (SCDDATE/SCDTIME) |
| Input parameters | Report date as at (character YYYYMMDD), report 1 flag, report 2 flag, multiple-school flag, WRKDLC member name |
| Formats requested | 1 = Details by School, Base, Course - Unit; 2 = Summary By School, Item Month (either or both) |
| Spool files / layout | Unable to determine from source code (SPM788JQ not staged) |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SPM787CL) | Inbound | Entry point |
| SST632 (multi-store selection) | Outbound call | Cmd 02 school selection; returns the multiple-school flag (Y = selection made) |
| MENU16 (option 8228) | Outbound call | Job queue name for the report |
| SBMJOB (job RA_RPT) | Outbound command | Submits SPM788JQ, immediate or scheduled |
| MSGJOBQ | Outbound call | User notification that job RA_Rpt was submitted |
| Date utilities (DAT505, DAT506, DAT507, DATCHG, DATGET, DATE10, IDATE, SGM525) | Outbound calls | Date fetch/conversion/validation (section 10) |
| Workfile utilities (MBRGET, ADDMBR, ZAPMBR) | Outbound calls | Per-run WRKDLC member lifecycle |

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line, field highlighted, re-display. No
  error text is spooled or logged by the interactive program.
- MENUPRF missing: not an error - a new user record is created.
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code.
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user's job queue. (MSGJOBQ staged source is a CLP
  utility; behaviour Unable to determine from source code beyond the call.)
- Cancel path: workfile member is deleted (ZAPMBR) so no scratch data
  remains.
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: NO authorization call. SPM787CL contains no SGM580, no GETUSR
  and no other access-control invocation; anyone who can reach the menu
  option can run the module. (PRGNM quirks are not applicable - there is no
  auth call to pass one to.)
- In-program:
  - MENUPRF chain identifies the user and creates a preference record when
    missing (no rejection path).
  - The school authorization check SGM527 (sales team / staff file for user
    access to stores; error text 02 "You are not authorised to access this
    school.") was added 11-Jan-2012 and is COMMENTED OUT in the current
    source (disabled by the 12-Jan-2012 patch). The associated SCHUAL file
    specification is likewise commented out.
- Net effect: in the active source, a user may enter any 3-digit school
  number and it is neither existence-checked (S1) nor authorization-checked
  (SGM527 disabled).
- Data sensitivity: the report covers receipt-in-advance (prepaid) financial
  data; per-school restriction therefore depends entirely on menu access
  control outside this module (Unable to determine from source code).

## 19. Program Call Hierarchy

```
SPM787CL (CL entry)
+-- MBRGET                     (free WRKDLC member name)
+-- ADDMBR                     (add WRKDLC member)
+-- SPM787 (interactive)
|   +-- OPEN / CHAIN / CLOSE MENUCTL
|   +-- CHAIN MENUPRF (add if missing)
|   +-- INIT: DATGET, DATCHG, DATE10, DAT507
|   +-- [loop]
|   |   +-- SST632             (Cmd 02 multi-school select)
|   |   +-- CHKSTR: CHAIN TBLSTR   [SGM527 commented out]
|   |   +-- DAT507 (report date to YMD)
|   |   +-- SGM525             (report date validity)
|   |   +-- DAT506             (report date year range)
|   |   +-- DAT505, IDATE, DAT506, DATCHG   (schedule date checks)
|   |   +-- WRTDTA: CHAIN / WRITE WRKDLC
|   +-- ENDPGM
+-- MENU16                     (option 8228 -> job queue)
+-- SBMJOB -> SPM788JQ         (job RA_RPT, immediate or scheduled)
+-- MSGJOBQ                    (user notification)
+-- ZAPMBR                     (cancel path only)
+-- DLTOVR FILE(*ALL)
```

## 20. Component Dependency Diagram

```
+----------------+      +----------------+      +------------------+
|     Menu       |----->|   SPM787CL     |----->|     SPM787       |
| (invocation)   |      |   (CL wrapper) |      | (interactive RPG)|
+----------------+      +-------+--------+      +---------+--------+
                          |  |  |  |  |        |        |  |
                          v  v  v  v  v        v        v  v
                       +-----------+   +---------+   +-----------+
                       | MBRGET    |   | MENU16  |   | SST632    |
                       | ADDMBR    |   | (opt    |   | (Cmd 02   |
                       | ZAPMBR    |   | 8228)   |   | multi-sel)|
                       +-----------+   +---------+   +-----------+
                          |
                          v
                       +-----------+   +---------+   +-----------+
                       | WRKDLC    |   | SBMJOB  |   | MSGJOBQ   |
                       | (workfile)|   | RA_RPT  |   | (notify)  |
                       +-----------+   +----+----+   +-----------+
                                             v
                                     +---------------+
                                     |   SPM788JQ    |
                                     | (not staged)  |
                                     +---------------+
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM787FM) with three user commands.
- Application logic: a validated screen loop (SPM787) that converts user
  input into a normalized run record (date, formats, scope, schedule,
  outcome).
- Orchestration: the CL wrapper owns the per-run workfile member lifecycle,
  job queue resolution (option 8228), and job submission (immediate or
  scheduled).
- Batch: the report itself is produced asynchronously by SPM788JQ in job
  RA_RPT, reading the accepted parameters and the workfile member.
- Lookup services: shared date utilities and the school/user tables provide
  validation and naming.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Entity relationship diagram (mermaid erDiagram) | Section 9A |
| 2 | Data flow | Section 13 (ASCII) |
| 3 | Program call hierarchy | Section 19 (ASCII) |
| 4 | Component dependency diagram | Section 20 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

- S1 (school validation bypass after the 12-Jan-2012 patch): In CHKSTR the
  active code is: key list (user number, school number); branch "school
  number is zero" (whose original two label lines are commented out); inside
  it, the school-table chain with failure message ERR 01 and success label
  copy; the former ELSE / "school number not zero" structure and the SGM527
  authorization call (with the SCHUAL chain) are commented out. Consequence
  as written: an entered school number is not validated at all; a blank
  school number triggers the chain and, with a zero key, displays ERR 01.
  The sub-procedure header comment ("validates if store number entered exist
  in TBLSTR") no longer matches. Recorded exactly as the source reads;
  intent Unable to determine from source code.
- S2 (run-at-time component tests): "minutes" = whole run-at-time value
  divided by 100 (result compared to 59); "seconds" = whole run-at-time
  value as entered (compared to 59). Any 6-digit clock value greater than 59
  fails V12/V13 with ERR 08. Recorded exactly as the source reads; intent
  Unable to determine from source code.
- S3 (unreachable branch in WRTDTA): an active line carrying a "tlh--"
  sequence-area marker opens a "school number = 0" branch (setting the
  multiple-school flag to N) inside the "school number not zero" branch;
  unreachable and redundant. Recorded as found.
- S4 (MSGJOBQ literal): job-name string 'RA_Rpt   ' (one call form) versus
  'RA_Rpt    ' (11 characters, the other call form). Minor inconsistency;
  recorded as found.
- S5 (option 8228 mapping): CLP comment says option 8228 gives "the name of
  the JOBQ"; the program stores the option-table field labelled
  alarm-queue-name in the job-queue variable. Recorded as written; resulting
  physical job queue depends on the MENU16 option-table layout (Unable to
  determine from source code).
- S6 (screen header comment): "Event performance reporting selection
  screen" - carry-over text, does not match the current menu.
- S7 (MENUPRF add): the add confirmation indicator (50) is never tested; a
  zero user number is possible and would be used in the school chain key.
- S8 (SCHUAL): commented-out file specification; belongs to the disabled
  authorization design (BR-03).
- S9 (indicator map, as traced):
  99 = chain failure (MENUCTL, TBLSTR, WRKDLC) | 97 = MENUPRF not found |
  50 = MENUPRF add issued | 21 = school error highlight | 22 = single-school
  write-protect / multi-select mode | 23 = cleared each pass (no SETON point
  found in active code) | 25-32 = field-change/error group cleared each pass
  (26 report date, 27 report 1, 28 report 2, 31 run date, 32 run time) |
  KA/KB/KG = key indicators | LR = normal return.
- S10 (commented-out code): 111 column-7 '*' comment lines in SPM787.RPG
  (0 column-7 '-' lines). The notable disabled blocks are the SGM527
  authorization check, the earlier loop that wrote all schools of the user's
  key to the workfile, and the "no school selected" flag branch. Sequence-
  area change markers on active lines include 04046, 11012F, 12012C, tlh--,
  ~ and ^; these mark changed active code, not comments.

## Appendix A: Dependency Inventory

| Dependency | Used by | Purpose | Availability |
|---|---|---|---|
| SPM787 | SPM787CL | Interactive selection program | Available (SCSRC) - this module, staged |
| SPM787FM | SPM787 | Selection screen | Available (staged) |
| SPM788JQ | SPM787CL (SBMJOB) | Batch report program (job RA_RPT) | Not found |
| MBRGET | SPM787CL | Free workfile member name | Available (staged, _SUBPROGRAMS - JDA source) |
| ADDMBR | SPM787CL | Add workfile member | Available (staged, _SUBPROGRAMS - JDA source) |
| ZAPMBR | SPM787CL (cancel path) | Delete workfile member | Available (staged, _SUBPROGRAMS - JDA source) |
| MENU16 | SPM787CL | Option 8228 lookup (job queue) | Available (staged) |
| MSGJOBQ | SPM787CL | User job-queue notification | Available (CTLSRC) |
| SST632 | SPM787 (Cmd 02) | Multi-store selection | Available (staged, _SUBPROGRAMS) |
| SGM527 | SPM787 (COMMENTED OUT) | Store authorization check (disabled) | Available (staged, _SUBPROGRAMS) |
| SGM525 | SPM787 | Date validity check | Available (staged, _SUBPROGRAMS) |
| DAT505 | SPM787 | Date century fill | Available (staged, _SUBPROGRAMS) |
| DAT506 | SPM787 | Year-range check | Available (staged, _SUBPROGRAMS) |
| DAT507 | SPM787 | Date format conversion | Available (CTLSRC) |
| DATCHG | SPM787 | Date format conversion | Available (CTLSRC - staged placeholder points to BIBASSRC/CTLSRC) |
| DATGET | SPM787 | System date fetch | Available (CTLSRC - staged placeholder points to BIBASSRC/CTLSRC) |
| DATE10 | SPM787 | Century-inclusive screen date | Available (CTLSRC) |
| IDATE | SPM787 | Calendar date validity | Available (staged, _SUBPROGRAMS) |
| MENUCTL | SPM787 | Control lookup at start | Available (CTLSRC) |
| MENUPRF | SPM787 | Per-user preference record | Available (staged .pf) |
| TBLSTR | SPM787 | School table (existence + name) | Available (staged .pf) |
| SCHUAL | SPM787 (COMMENTED OUT) | Sales team / staff file (disabled) | Available (staged .pf) |
| WRKDLC | SPM787 / SPM787CL | Per-run school workfile | Available (staged .pf, _SUBPROGRAMS) |
| MBRROLL | MBRGET | Member-roll tracking (inside MBRGET) | Unable to determine from source code (no staged definition) |

Not-found programs for this module: SPM788JQ (the batch report program).

## Appendix B: Source Code Listing

Staged files (01_SOURCE_FILE\SPM787CL_Course_Receipt_In_Advance_Listing):

| File | Lines | Role |
|---|---|---|
| SPM787CL.CLP | 78 | CL wrapper |
| SPM787.RPG | 383 | Interactive program (272 active lines; 111 column-7 '*' comment lines; 0 column-7 '-' lines) |
| SPM787FM.DSPF | 102 | Display file |

Listing note: non-printable bytes in the sequence-number area (columns 1-5)
of the staged text files are shown as '?'.

### SPM787CL.CLP

```cl
     /************************************************************* +
        PROGRAM NAME: SPM787CL                                      +
        WRITTEN ON  : 30 Jun 2004                                   +
        PROGRAMMER  : Janice Tay                                    +
        NOTES       : CL for SPM787                                 +
                                                                    +
      Date    Name   Description                                    +
      040406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  +
                     or blank for all schools (N-All, Y-multi sel)  +
     /**************************************************************/
             PGM
             DCL        &CANCOD *CHAR 8
             DCL        &REP1   *CHAR 1
             DCL        &REP2   *CHAR 1
             DCL        &MTRNUM *CHAR 1
             DCL        VAR(&MBR1) TYPE(*CHAR) LEN(8)
             DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
             DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ASDT) TYPE(*DEC) LEN(8 0)
             DCL        VAR(&ASDTC) TYPE(*CHAR) LEN(8)
             DCL        VAR(&RUNQ) TYPE(*CHAR) LEN(8)
             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
             CALL       PGM(MBRGET) PARM(&MBR1)
             CALL       PGM(ADDMBR) PARM('WRKDLC' &MBR1)
             OVRDBF     FILE(WRKDLC) MBR(&MBR1)
             CALL       PGM(SPM787) PARM(&ASDT +
                          &REP1 &REP2 &MTRNUM &XRUNDT &XRUNTM +
                          &CANCOD)
             IF         COND(&CANCOD = 'CANCEL  ') THEN(DO)
             GOTO       END1
             ENDDO
     /*      GOTO INTERACT       */
    /*  RETRIEVE OPTION VALUE TO DETERMINE THE NAME OF THE JOBQ  */
             CHGVAR     VAR(&CTLQS) VALUE(8228)
             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)
             CHGVAR     VAR(&RUNQ) VALUE(&CTLQAL)
             CHGVAR     VAR(&ASDTC)  VALUE(&ASDT)
             IF         COND(&XRUNDT *EQ 0) THEN(GOTO CMDLBL(SCREEN1))
             CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
             CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
             SBMJOB     CMD(CALL PGM(SPM788JQ) PARM(&ASDTC +
                          &REP1 &REP2 &MTRNUM &MBR1)) +
                          JOB(RA_RPT) +
                          JOBQ(&RUNQ) SCDDATE(&XSCHDT) SCDTIME(&XSCHTM)
             CALL       MSGJOBQ 'RA_Rpt   '
             GOTO       CMDLBL(END)
 SCREEN1:    SBMJOB     CMD(CALL PGM(SPM788JQ) PARM(&ASDTC +
                          &REP1 &REP2 &MTRNUM &MBR1))      +
                          JOB(RA_RPT) +
                          JOBQ(&RUNQ)
             CALL       PGM(MSGJOBQ) PARM('RA_Rpt    ')
             GOTO  END
END1:        CALL       PGM(ZAPMBR) PARM('WRKDLC  ' &MBR1)
END:         DLTOVR     FILE(*ALL)
             ENDPGM
```

### SPM787.RPG

```rpg
    ? *****************************************************************
    ? * PROGRAM     : SPM787
    ? * WRITTEN ON  : 30 June 2004
    ? * PROGRAMMER  : Janice Tay
    ? *             :
    ?H*                                                               *
    ?H*  Date   Name   Description                                    *
    ?H* 040406  TAYLH  Add Flg MTRNUM to indicate multi sch selected  *
    ?H*                or blank for all schools                       *
    ?H* 110112  TAYLH  Include check for sales team/staff file for    *
    ?H*                user access stores                             *
    ? *****************************************************************
     FSPM787FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK                           UC
     FTBLSTR  IF  E           K        DISK
     FMENUPRF IF  E           K        DISK
11012F*SCHUAL IF  E           K        DISK
     FWRKDLC  UF  E           K        DISK                      A
     E*****************************************************************
     E                    TTL     1   1 40
     E                    DSC     1   3 45
     E                    ERR     1  15 60                ERROR MESSAGES
     I*****************************************************************
    ?I** User Id
     I           SDS
     I                                      254 263 USERID
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*****************************************************************
     C           *ENTRY    PLIST
     C                     PARM           ZASDT   80       Date as at
     C                     PARM           WREP1   1        Rpt 1
     C                     PARM           WREP2   1        Rpt 2
     C                     PARM           MTRNUM  1        Sel Sch?
     C                     PARM           WRUNDT  60       run at date
     C                     PARM           WRUNTM           run at time
     C                     PARM           CANCOD  8        Cancel/Accep
      *
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
     C           USERID    CHAINMENUPRF              97
     C  N97                Z-ADDMENUSR    INUSR#  50
     C   97                Z-ADD0         INUSR#
      *
     C                     EXSR INIT
    ?C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVE *BLANKS   ERROR
     C                     SETOF                     2123
     C                     MOVEA'00000000'*IN,25
    ?I* Cmd 01 = Return
     C           *INKA     IFEQ '1'
     C                     MOVE 'CANCEL  'CANCOD
     C                     GOTO ENDPGM
     C                     ENDIF
    ?I*
    ?I* Cmd 02 = Select school
 ?    * Multi-Select School
 ?    *   Y will be pass back if a/many store/s selected.
     C           *INKB     IFEQ '1'
     C                     CALL 'SST632'
     C                     PARM *BLANK    MTRNUM  1
 ?    *
     C           MTRNUM    IFEQ 'Y'
     C                     Z-ADD0         WTRNUM
     C                     MOVE *BLANKS   WTRNAM
     C                     SETON                     22    write protect
     C                     MOVELDSC,3     WTRNAM
     C                     ELSE
     C                     SETOF                     22
     C                     MOVELDSC,2     WTRNAM
     C                     MOVE 'N'       MTRNUM
     C                     ENDIF
     C                     ENDIF
    ?C*
    ?C* Validate entered data
     C  N22                EXSR CHKSTR                     Sch
    ?C*
    ?C* Validate report date as at
     C                     Z-ADD0         ZASDT
     C           WASDT     IFEQ *ZERO
     C                     MOVELERR,9     ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C                     CALL 'DAT507'
     C                     PARM WASDT     INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           ZASDT     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM WASDT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,10    ERROR
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
    ?C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM WASDT     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     26
     C                     GOTO START
     C                     ENDIF
     C*
 ?    * Valid report(s) selected
     C           WREP1     IFNE 'X'
     C           WREP2     ANDNE'X'
     C                     SETON                     2728
     C                     MOVELERR,3     ERROR
     C                     GOTO START
     C                     ELSE
     C                     SETOF                     2728
     C*                    MOVE *BLANKS   ERROR
     C                     ENDIF
     C*
     C*--------------------To validate schedule date/time
    ?C** to skip validation if run at date & time are zero
    ?C*
     C                     Z-ADD0         WRUNCN  10       run at cent
     C                     Z-ADD0         WRUNDT  60       run at date
     C           WWRUND    IFEQ 0
     C           WRUNTM    ANDEQ0
     C                     GOTO SKIP
     C                     ENDIF                           wwrund=0
    ?C*
    ?C** to validate run at date
    ?C*
     C           WWRUND    IFEQ 0
     C                     SETON                     31
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ELSE                            wwrund<>0
    ?C*
     C                     CALL 'DAT505'
     C                     PARM 0         WRUNCN           run at cent
     C                     PARM 0         WRUNDT           run at date
     C                     PARM           WWRUND           run at date
    ?C*
     C                     CALL 'IDATE'
     C                     PARM           WRUNDT           run at date
     C                     PARM *BLANK    ERRYN   1        error y/n?
     C                     PARM 'SYS'     WNFORM           in format
     C           ERRYN     IFEQ 'Y'
     C                     SETON                     31
     C                     MOVELERR,5     ERROR
     C                     GOTO START
     C                     ENDIF                           erryn='y'
     C                     ENDIF                           WWrund=0
    ?C*
    ?C** to validate run at date year
    ?C*
     C                     CALL 'DAT506'
     C                     PARM           WWRUND           run at date
     C                     PARM *BLANK    XERROR  1        error y/n?
     C                     PARM *BLANK    ERRMSG 34        error msg
     C           XERROR    IFEQ 'Y'
     C                     MOVELERRMSG    ERROR
     C                     SETON                     31
     C                     GOTO START
     C                     ENDIF                           xerror='y'
    ?C*
     C                     Z-ADD0         SCHCEN  10       run at cent
     C                     Z-ADD0         SCHDAT  60       run at date
     C                     CALL 'DATCHG'
     C                     PARM WRUNDT    WNDATE  60       in date
     C                     PARM 'SYS'     WNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           SCHDAT    PARM 0         OTDATX  60       out date
     C           SCHCEN    PARM 0         OTCENT  10       out century
    ?C*
    ?C** to validate run at date <= current date
    ?C*
     C           SCHCEN    IFLT XCENT
     C                     SETON                     31
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen<xcent
    ?C*
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDLTXDATE
     C                     SETON                     31
     C                     MOVELERR,6     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    ?C*
    ?C** To validate run at time
    ?C*
     C           WRUNTM    IFEQ 0
     C                     SETON                     32
     C                     MOVELERR,7     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm=0
    ?C*
     C           WRUNTM    IFLT 0
     C           WRUNTM    ORGT 235959
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           wruntm<0
    ?C*
     C           WRUNTM    DIV  100       XMINUT  20       minutes
     C                     Z-ADDWRUNTM    XSECND  20       seconds
    ?C*
     C           XMINUT    IFGT 59
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           xminut>59
    ?C*
     C           XSECND    IFGT 59
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           xsecnd>59
    ?C*
     C                     TIME           QTIME   60       system time
     C           SCHCEN    IFEQ XCENT
     C           SCHDAT    ANDEQXDATE
     C           WRUNTM    ANDLTQTIME
     C                     SETON                     32
     C                     MOVELERR,8     ERROR
     C                     GOTO START
     C                     ENDIF                           schcen=xcent
    ?C*
    ?C           SKIP      TAG
 ?    *
     C  NKG                GOTO START
     C   KG                DO
     C                     EXSR WRTDTA
     C                     MOVE 'ACCEPT  'CANCOD
     C                     GOTO ENDPGM
     C                     ENDDO
 ?    *
 ?   C           ENDPGM    TAG
     C                     SETON                     LR
     C                     RETRN
      *****************************************************************
      * WRTDTA - write selections to their respective workfile if
      *            applicable.
      *****************************************************************
     C           WRTDTA    BEGSR
      * Write selected store to the workfile WRKDLC
     C           *IN22     IFNE '1'
     C           WTRNUM    IFNE 0
     C                     MOVE 'Y'       MTRNUM
     C                     Z-ADDWTRNUM    WSTORE
     C           WTRNUM    CHAINWRKDLC               99
     C           *IN99     IFEQ '1'
     C                     WRITERWRKDLC
     C                     ENDIF
     C                     ENDIF
     C*
tlh--C           WTRNUM    IFEQ 0
04046C                     MOVE 'N'       MTRNUM
     C                     ENDIF
     C*
tlh--C*******    WTRNUM    IFEQ 0
04046C*                    MOVE 'Y'       MTRNUM
     C*          *LOVAL    SETLLTBLSTR
     C*                    READ TBLSTR                   98
     C*          *IN98     DOWEQ'0'
     C*          KEYSTR    CHAINSCHUAL               97
     C*          *IN97     IFEQ '0'
     C*          STRNUM    CHAINWRKDLC               99
     C*          *IN99     IFEQ '1'
     C*                    Z-ADDSTRNUM    WSTORE
     C*                    WRITERWRKDLC
     C*                    ENDIF
     C*                    ENDIF
     C*                    READ TBLSTR                   98
     C*                    ENDDO
     C*****                ENDIF
     C                     ENDIF                            *IN22
     C                     ENDSR
      *****************************************************************
      * CHKSTR - validates if store number entered exist in TBLSTR
      *****************************************************************
     C           CHKSTR    BEGSR
     C*
     C           KEYSTR    KLIST
     C                     KFLD           INUSR#
     C                     KFLD           STRNUM
     C*
12012C           WTRNUM    IFEQ *ZEROS
  |  C                     MOVEL*BLANK    WTRNAM
  |  C                     MOVELDSC,2     WTRNAM
  |  C                     ELSE
12012C***        WTRNUM    IFNE *ZEROS
     C           WTRNUM    CHAINTBLSTR               99
     C           *IN99     IFEQ '1'
     C                     MOVE ERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     MOVEL*BLANK    WTRNAM
     C                     MOVELSTRNAM    WTRNAM
     C*
11012C                     MOVEL*BLANK    OUTCDA
  |  C                     CALL 'SGM527'
  |  C                     PARM INUSR#    QNUSR#  50        User#
  |  C                     PARM WTRNUM    QTRNUM  30        SchoolCde
  |  C                     PARM           OUTCDA  1         Y-OK,N-Err
  |  C           OUTCDA    IFNE 'Y'
  |  C***        KEYSTR    CHAINSCHUAL               98
  |  C*          *IN98     IFEQ '0'
  |  C*                    SETOF                     21
11012C***                  ELSE
   | C                     MOVE ERR,2     ERROR
   | C                     SETON                     21
   | C                     GOTO START
   --C                     ENDIF
     C                     ENDIF
     C                     ENDIF
     C                     ENDSR
 ?    *****************************************************************
 ?    * INIT - Initialise all variable
 ?    *****************************************************************
     C           INIT      BEGSR
     C                     Z-ADD0         WTRNUM
     C                     MOVE *BLANKS   STRNAM
     C                     MOVE *BLANKS   TITLE
     C                     MOVE TTL,1     TITLE
     C                     MOVELDSC,2     WTRNAM
04046C                     MOVE *BLANKS   MTRNUM
 ?   C*
    ?C*
    ?C** to retrieve current system date
    ?C*
     C                     CALL 'DATGET'
     C                     PARM 0         QDATE   60       system date
    ?C*
     C                     Z-ADD0         XCENT   10       system cent
     C                     Z-ADD0         XDATE   60       system date
    ?C*
     C                     CALL 'DATCHG'
     C                     PARM QDATE     XNDATE  60       in date
     C                     PARM 'SYS'     XNFORM  3        in format
     C                     PARM 'YMD'     OTFORX  3        out format
     C           XDATE     PARM 0         OTDATX  60       out date
     C           XCENT     PARM 0         OTCENT  10       out century
    ?C* Get the screen system date with the century inclusive
     C                     CALL 'DATE10'
     C                     PARM           SCDATE           With Century
     C*
     C                     Z-ADD0         SYSDAT  80
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C           SYSDAT    PARM           OTDATE  80       YYYYMMDD    d
     C                     Z-ADDSCDATE    WASDT
     C*
     C                     ENDSR
 ?   C*****************************************************************
** TTL
     Receipt-In-Advance Listing                             01
** DSC
(Blank = all)                                               01
(Blank = all authorised schools)                            02
Multi-selected                                              03
** ERR
                School selected does not exist.             01
   You are not authorised to access this school.            02
       At least one report must be selected.                03
                   Please use 'X' only                      04
                Invalid Run at Date entered.                05
         Run at Date cannot be before Current Date.         06
   Run at Time can only be 0 if the Run at Date is blank.   07
               Invalid Run at Time entered.                 08
   Report date as at must not be blank !                    09
   Report date as at must be in YYYYMM format.              10
```

### SPM787FM.DSPF

```dds
     A*%%TS  SD  20040730  173753  TAYLH       REL-V5R2M0  5722-WDS
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      CF01
     A                                      CF02
     A                                      CF07
     A*  91/07/10  16:28:29    TRACY       REL-R03M00  5728-PW1
     A*            14:23:14    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20040730  173753  TAYLH       REL-V5R2M0  5722-WDS
     A                                      TEXT('Event performance reporting s-
     A                                      election screen')
     A                                      KEEP
     A                                      BLINK
     A                                  1  3'SPM787'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 20DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      DSPATR(UL)
     A            ERROR         60A  O 21 10DSPATR(BL)
     A                                      DSPATR(HI)
     A            CTLSCR        78A  O 22  2COLOR(WHT)
     A                                 23  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 23 54'Cmd 07 = Accept Selections'
     A                                      COLOR(WHT)
     A                                  6 10'School.....:'
     A                                      COLOR(WHT)
     A            WTRNAM        40A  O  6 28
     A N22                                  DSPATR(UL)
     A                                      COLOR(PNK)
     A            TITLE         40A  O  2 20DSPATR(RI)
     A                                      COLOR(WHT)
     A                                 12 29'(X)'
     A                                      COLOR(WHT)
     A            WTRNUM         3Y 0B  6 23
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A  22                                  DSPATR(ND)
     A  22                                  DSPATR(PR)
     A N22                                  DSPATR(UL)
     A                                      COLOR(TRQ)
     A                                 23 26'Cmd 02 = Multi School'
     A                                      COLOR(WHT)
     A            WREP1          1A  B 13 30
     A  27                                  DSPATR(RI)
     A  27                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 13 33'1. Details by School,Base, Course -
     A                                      Unit'
     A                                      COLOR(GRN)
     A                                 14 33'2. Summary By School, Item Month'
     A                                      COLOR(GRN)
     A            WREP2          1A  B 14 30
     A  28                                  DSPATR(RI)
     A  28                                  DSPATR(PC)
     A                                      COLOR(TRQ)
     A                                 12 10'Report(s) Include'
     A                                      COLOR(WHT)
     A            WASDT          8Y 0B  9 30
     A  26                                  DSPATR(RI)
     A  26                                  DSPATR(PC)
     A                                      DSPATR(UL)
     A                                      COLOR(TRQ)
     A                                      EDTWRD('  /  /    ')
     A                                 18 10'Run at Date.......:'
     A                                      COLOR(WHT)
     A                                 19 10'Run at Time.......:'
     A                                      COLOR(WHT)
     A                                 18 42'(DD/MM/YYYY)'
     A                                      COLOR(WHT)
     A            WWRUND         8Y 0B 18 30
     A  31                                  DSPATR(RI)
     A  31                                  DSPATR(UL)
     A  31                                  DSPATR(PC)
     A                                      EDTWRD('  /  /    ')
     A            WRUNTM         6Y 0B 19 30
     A  32                                  DSPATR(RI)
     A  32                                  DSPATR(UL)
     A  32                                  DSPATR(PC)
     A                                      EDTWRD('  :  :  ')
     A                                 19 42'(HH:MM:SS)'
     A                                      COLOR(WHT)
     A                                  9 10'Report Date As At:'
     A                                      COLOR(WHT)
```


## Appendix C: Prompt Version History

| Item | Value |
|---|---|
| Build batch | S641-S650 (batch 5 of 17, S601-S765) |
| Module | S646 |
| Document standard | v2 Business View |
| Embedded sections | 8 = full Business Rules Wiki; 9 = full User Stories; 9A = full ERD |
| Output format | Markdown only (no docx, no rendered images) |
| Source basis | Staged files only (no live AS/400 access in this environment) |
| Build date | 2026-12-20 |

## Appendix D: Program Call Matrix

| Caller | Callee | When | Parameters (as staged) |
|---|---|---|---|
| SPM787CL | MBRGET | Always, at start | &MBR1 (out, member name) |
| SPM787CL | ADDMBR | Always, at start | 'WRKDLC', &MBR1 |
| SPM787CL | SPM787 | Always | &ASDT, &REP1, &REP2, &MTRNUM, &XRUNDT, &XRUNTM, &CANCOD (out) |
| SPM787CL | MENU16 | After ACCEPT | 8228, &CTLQDS, &CTLQST, &CTLQNV, &CTLQED, &CTLQAL (out) |
| SPM787CL | SPM788JQ (SBMJOB) | After ACCEPT | &ASDTC, &REP1, &REP2, &MTRNUM, &MBR1; JOB(RA_RPT) JOBQ(&RUNQ) [SCDDATE/SCDTIME if scheduled] |
| SPM787CL | MSGJOBQ | After submission | 'RA_Rpt   ' / 'RA_Rpt    ' (see S4) |
| SPM787CL | ZAPMBR | Cancel path only | 'WRKDLC  ', &MBR1 |
| SPM787 | SST632 | Cmd 02 pressed | *BLANK, MTRNUM (out: Y if selection made) |
| SPM787 | DAT507 | INIT and each pass | WASDT/SCDATE, 'DMY', 'YMD', OTDATE |
| SPM787 | SGM525 | Each pass | WASDT, ERRFDT (out) |
| SPM787 | DAT506 | Each pass (report date and run date) | date, ERRFDT/XERROR (out), ERROR/ERRMSG (out) |
| SPM787 | DAT505 | Run date non-zero | 0, 0, WWRUND |
| SPM787 | IDATE | Run date non-zero | WRUNDT, ERRYN (out), 'SYS' |
| SPM787 | DATCHG | INIT and run-date check | date, 'SYS', 'YMD', OTDATX, OTCENT |
| SPM787 | DATGET | INIT | QDATE (out) |
| SPM787 | DATE10 | INIT | SCDATE (out) |
| SPM787 | SGM527 | COMMENTED OUT (was: school authorization) | INUSR#, WTRNUM, OUTCDA (out: Y-OK, N-Err) |
