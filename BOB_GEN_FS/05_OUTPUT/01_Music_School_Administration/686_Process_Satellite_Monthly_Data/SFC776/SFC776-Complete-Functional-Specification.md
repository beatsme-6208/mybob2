# SFC776 -- Process Satellite Monthly Data

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S686 |
| Menu name | Process Satellite Monthly Data |
| Entry program (CLP) | SFC776CL |
| Interactive program | SFC776 |
| Display file | SFC776FM |
| Batch job program | SFC777JQ (submitted job name SFC777JQ; source not staged) |
| Source staged folder | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12 |

No rendered images are produced for this module (markdown-only build).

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

This module implements the "Process Satellite Monthly Data" menu option
(S686). A user opens a single selection screen where they enter:

- a satellite id (3 digits; satellites are ids 100 and above; not
  pre-filled),
- the process year/month to run (six-digit yyyymm, pre-filled with the
  current year/month),
- the processing option (1 = Trial, 2 = Actual),
- optionally a Run At Date / Run At Time to schedule the batch run (the
  Run At Date is pre-filled with today's date and the Run At Time with 0, so
  an immediate run requires clearing the date -- observation O2).

The CL wrapper (SFC776CL) first performs the program access check (SGM580,
user type 'SCH', minimum level 1, program name 'SFC776' -- the exact
interactive program name, no variation); on a cancel code other than 'OK' it
ends silently without showing any screen. On success it runs the interactive
program (SFC776). The interactive program validates the satellite id
(required, 100 or above, user authorised for it, present in the master), the
process month (present, valid yyyymm, year in range, not future), the
processing option (1 or 2), the run date/time (consistent, valid, not in the
past), that the month has not already been processed, and that monthly data
exists for the satellite and month. It computes the derived royalty
year/month for display and output. It writes nothing.

On accept (Cmd 07, key KG) the CL wrapper looks up the job queue name from
menu control code 8228 (via MENU16) and submits the batch processing program
SFC777JQ as job SFC777JQ to that queue, passing the internal user number,
the confirmed satellite id, the process year/month, the derived royalty
year/month, and the processing option -- scheduled at the entered date and
time when both are non-zero, otherwise immediately -- then notifies the user
via MSGJOBQ. The actual monthly processing (Teacher Payroll, Royalty,
Teacher Teaching Hour, Enrolment count) is performed by SFC777JQ, whose
source is not staged for this module.

Two notable findings from the staged source:

- The payroll-date gate (errors 16/17) is evaluated once at screen load. The
  screen-loop re-check that should re-assert it on every accept is
  unreachable with the staged display file (observation O5): the gate is
  advisory on screen and cannot block a submission once the screen has
  loaded.
- The default Run At Date (today) plus Run At Time (0) combination is
  rejected with error 04; an immediate run requires the user to clear the
  Run At Date (observation O2).

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SFC776CL.CLP | 84 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776CL.CLP |
| SFC776.RPG | 419 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776.RPG |
| SFC776FM.DSPF | 107 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776FM.DSPF |

Companion batch member SFC777JQ: Not found (no staged source anywhere in
01_SOURCE_FILE).

### 1.2 Scope

In scope: the CL wrapper, the interactive program, the display file, the
validation logic, and the job submission logic, all as traceable from the
staged source. Out of scope (marked "Unable to determine from source code"
where relevant): the batch program SFC777JQ (what it calculates and writes,
trial vs actual behaviour, error listing content), SGM580's on-screen
failure presentation, the utility program internals (DATGET, DAT505, DAT506,
DAT507, DAT508, DATCHG, IDATE, SGM525), and the physical file definitions of
SFCMST, SFLPRD, SFRUAL, SFRDTLL2, SGMTRD and ERR.

Twin module: S674 Process Licensee Monthly Data (SFC707) is the same family
for licensees (ids below 100). SFC776 is the evolved version: it adds the
satellite id entry, the user-satellite authorisation check (SFRUAL) and the
royalty year/month output parameter (source history 060317).

## 2. Program Overview

### 2.1 SFC776CL.CLP (CL wrapper, 84 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; resolve job queue; submit/schedule the batch job; announce submission |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SFC776', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK' |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SFC776, CHGVAR, CALL MENU16, SBMJOB (SFC777JQ), CALL MSGJOBQ |

Declared variables: &FID (3 0), &FIDC (char 3), &MINLVL (1 0, value 1),
&INNBR (5 0), &INNBRC (char 5), &STRNUM (3 0), &SPELVL (1 0), &ASUSR
(char 10), &PRGNM (char 8, value 'SFC776'), &USRLVL (1 0), &CANCOD
(char 2), &KEY1 (char 2), &YYMM (6 0), &YYMMC (char 6), &RYYM (6 0),
&RYYMC (char 6), &JOBQ (char 10), &OPT (char 1), &CTLQS (4 0), &CTLQDS
(char 60), &CTLQST (char 1), &CTLQNV (10 3), &CTLQED (char 1), &CTLQAL
(char 10), &XRUNDT (6 0), &XRUNTM (6 0), &XSCHDT (char 6), &XSCHTM (char 6).

The program name passed to SGM580 is 'SFC776', exactly this module's
interactive program (no cross-naming quirk). The satellite id variable &FID
is declared with no initial value (zero) and is returned from the RPG with
the validated satellite id (the RPG copies the confirmed satellite id back
into it).

### 2.2 SFC776.RPG (interactive program, 419 lines)

| Attribute | Value |
|---|---|
| Function | Single selection screen: collect and validate satellite id, process month, option, run date/time; compute royalty year/month; return outcome key |
| Type | OPM RPG (fixed format; H-spec header dated 28 Apr 2015, change history through 160617) |
| Display file | SFC776FM (F-spec E WORKSTN; staged F-spec line also shows the characters 'CF' in the format position -- observation O4) |
| Other files | MENUCTL, SGMTRD, SFCMST, SFLPRD, SFRUAL, SFRDTLL2 (all F-spec IF E K DISK, externally described, keyed); ERR (E-spec error message file, 60-char messages) |
| Calls | DATGET, DAT508, DAT507 (x2), SGM525, DAT506 (x2), DAT505, IDATE, DATCHG |
| Output | none (no output specifications; no write operations) |

H-spec header (verbatim, with the 160617 change history):

    PROGRAM NAME  :  SFC776
    WRITTEN BY    :  Janice Tay
    WRITTEN DATE  :  28 Apr 2015
    DESCRIPTION   :  Process Monthly Satellite Data
    060516   Add fields in SFLPRD
    180815   TAYLH   Allow to input Satellite Id
    200516   TAYLH   Add fields in SFLPRD
    060317   TAYLH   Add parameter Royalty YM - WRYYM
    160617   TAYLH   Chk teacher payroll proc date > run date

Entry parameter list (8 parameters, in order):

| Position | Parameter | Type | Business meaning |
|---|---|---|---|
| 1 | INNUMB | numeric 5,0 | Internal user number from SGM580; used in the SFRUAL authorisation key |
| 2 | FID | numeric 3,0 | Satellite id; zero from the CLP at entry, returned with the validated satellite id on accept |
| 3 | CMDKEY | char 2 | Command key result: KA = cancel, KG = accept |
| 4 | YYMM | numeric 6,0 | Process year/month (yyyymm); pre-filled with the current year/month |
| 5 | WRYYM | numeric 6,0 | Derived royalty year/month (output; added in source history 060317) |
| 6 | XRUNDT | numeric | 6-digit run-at date (system form); pre-filled with today's system date, replaced by a validated schedule date |
| 7 | XRUNTM | numeric | Run-at time (HHMMSS; 0 = not scheduled) |
| 8 | OPT | char 1 | Processing option: 1 = Trial, 2 = Actual |

Work data structures (I-spec): one 8-digit date area (TEMDAT YYYYMMDD with
subfields TEMMM YYYYMM, TEMDD) and one 6-digit year/month area (TYM with
subfields TYY digits 1-4, TMM digits 5-6). The remaining date/time work
fields referenced by the C-spec (QDATE, SCDATE, CURDTE, CURYM, CURDY, PDAY,
XCENT, XDATE, ZMM, QYY, XRUNDT, and the like) are not defined in the staged
I-spec; they are supplied by the display file record format and the utility
call interfaces. Their exact storage layout is not documented by the staged
source; behaviour below is traced from the C-spec logic only.

### 2.3 SFC776FM.DSPF (display file, 107 lines)

24 x 80 (DSPSIZ 24 80 *DS3), CHGINPDFT, MSGLOC(24), PRINT, ROLLUP(88),
ROLLDOWN(89) at file level. One record format SCRN1 with CF01, CF07 and
KEEP. The PRINT keyword is present at file level but the file defines no
print format, so printed output is unused.

Fields (row, column):

| Field | Type | Mode | Position | Indicator(s) / attributes |
|---|---|---|---|---|
| CTLCTR | 40A (REFFLD MENUCTL) | Output | row 1 col 18 | reverse image |
| SCDATE | 8Y 0 (dd/mm/yyyy) | Output | row 1 col 71 | high intensity, yellow |
| TIME | char 6 | Output | row 2 col 71 | yellow |
| CTLSCR | 78A (REFFLD MENUCTL) | Output | row 21 col 2 | underlined |
| WFID | 3Y 0 | Input | row 4 col 34 | 25 (reverse + underline + protected), blue, EDTCDE(4) |
| WFDSC | 40A | Output | row 4 col 39 | satellite description |
| YYMM | 6Y 0 | Input | row 6 col 34 | 21 (reverse + protected), Z edit, turquoise |
| WRYYM | 6N 0 | Output | row 8 col 34 | Z edit, pink (royalty year/month) |
| OPT | 1A | Input | row 10 col 34 | 24 (reverse + protected), yellow |
| XXRUND | 8Y 0 (dd/mm/yyyy) | Input | row 12 col 25 | 22 (reverse + underline + protected), Z word, turquoise |
| XRUNTM | 6Y 0 (hh:mm:ss) | Input | row 13 col 25 | 23 (reverse + underline + protected), Z word, turquoise |
| ERROR | 60A | Output | row 20 col 11 | red (error message line) |

Fixed text: 'SFC776' (row 2 col 2); banner "       Process Satellite Data
     - " (row 2 col 18, reverse image); 'Date:' (row 1 col 65), 'Time:'
(row 2 col 65); 'Satellite Id.........:' (row 4); 'Process Yr/Mth.......:'
(row 6) with '(yyyymm)' (col 41); 'Royalty Yr/Mth.......:' (row 8) with
'(yyyymm)' (col 41); 'Processing Option....:' (row 10) with '(1=Trial,
2=Actual Processing)' (col 37, red); 'Run At Date.:' (row 12) with
'(dd/mm/yyyy)' (col 36); 'Run At Time.:' (row 13) with '(hh:mm:ss)' (col
36); warning block rows 15-19 (blue: "Note: Please note that by Submitti-ng
this process, you are SUBMITTING Teacher Payroll,Royalty,Teacher Te-aching
Hour and Enrolment count process."; pink: "This program will produce error
li-sting if there is any and processin-g will be stopped. Please refer to
y-our listing for more information."); 'Cmd 01 = Return' (row 22 col 2) and
'Cmd 07 = Accept' (row 22 col 65, red).

Parameter handoff (CL wrapper to interactive program): see the entry
parameter list in section 2.2 (8 parameters, in the order declared in the
CLP CALL).

Batch handoff (CL wrapper to SFC777JQ, as job SFC777JQ): internal user
number (char 5), satellite id (char 3), process year/month (char 6),
royalty year/month (char 6), processing option (char 1). The run-at
date/time are NOT passed to the job; scheduling is done exclusively via
SBMJOB SCDDATE/SCDTIME (observation O9).

## 3. Functional Specification

### 3.1 Purpose

Let an authorised user start the monthly satellite data processing run
(Teacher Payroll, Royalty, Teacher Teaching Hour and Enrolment count) for
one satellite and one processing month, immediately or at a scheduled date
and time, in Trial or Actual mode. See section 8 (Business Rules wiki) for
the full purpose statement.

### 3.2 Selection screen

One screen (SFC776FM/SCRN1, 24 x 80; on-screen banner "Process Satellite
Data -"): program reference 'SFC776' row 2, current system date and time
rows 1-2 right, the Satellite Id and description (row 4), the Process
Yr/Mth (row 6, pre-filled with the current year/month), the Royalty Yr/Mth
output (row 8), the Processing Option (row 10), the Run At Date (row 12,
pre-filled with today) and Run At Time (row 13, 0), the blue/pink warning
block (rows 15-19), the red error line (row 20), the control lines (rows 1
and 21) and the command help line "Cmd 01 = Return / Cmd 07 = Accept".

### 3.3 User commands

| Cmd | Key | On-screen prompt | Action |
|---|---|---|---|
| Cmd 01 | KA | 'Cmd 01 = Return' | Cancel: command key KA returned; controller ends; no job submitted |
| Cmd 07 | KG | 'Cmd 07 = Accept' | Run full validation; on success command key KG returned; controller submits the batch job |

The display file defines control functions CF01 and CF07 only (no CF02).
ROLLUP(88) and ROLLDOWN(89) are defined at file level but the format has no
scrollable fields, so they have no observable effect. The RPG reacts to the
two command-key factors KA (return) and *KG (accept).

### 3.4 What the module does with the selections

On accept (Cmd 07) with all validations passing:

- The interactive program returns command key KG together with the confirmed
  satellite id (FID), the process year/month as entered, the derived royalty
  year/month, the 6-digit run-at date, the run-at time, and the processing
  option.
- The controller looks up menu control code 8228 (MENU16) for the job queue
  name.
- The controller converts the values to character form and submits SFC777JQ
  as job SFC777JQ to that queue, passing &INNBRC, &FIDC, &YYMMC, &RYYMC,
  &OPT; when both &XRUNDT and &XRUNTM are non-zero the SBMJOB carries
  SCDDATE/SCDTIME (scheduled start), otherwise it is immediate.
- The controller posts the job-queued confirmation (MSGJOBQ 'SFC777JQ').

No file is written or updated by any staged part of this module.

### 3.5 Cancel behaviour

On Cmd 01 the interactive program returns command key KA; the controller
ends the program immediately. There is nothing to clean up: the module
creates no working-file members, sets no file overrides, and writes no other
data.

## 4. Logical Application Structure

### 4.1 CL wrapper SFC776CL (step sequence)

1. RTVUSRPRF: read the current user id (&ASUSR).
2. CALL SGM580 PARM('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM,
   &CANCOD, &STRNUM, &SPELVL) with &MINLVL = 1 and &PRGNM = 'SFC776' (the
   program name matches this module's interactive program exactly; no
   variation).
3. If &CANCOD is not 'OK': GOTO END (silent end; no screen, no job).
4. CALL SFC776 PARM(&INNBR &FID &KEY1 &YYMM &RYYM &XRUNDT &XRUNTM &OPT).
5. If &KEY1 = 'KA' (cancel): GOTO END (no job, no cleanup needed).
6. Else (accept): CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS
   &CTLQST &CTLQNV &CTLQED &CTLQAL); job queue = &CTLQAL (&JOBQ).
7. Convert &INNBR to &INNBRC (char 5), &FID to &FIDC (char 3), &YYMM to
   &YYMMC (char 6), &RYYM to &RYYMC (char 6), &XRUNDT to &XSCHDT (char 6),
   &XRUNTM to &XSCHTM (char 6).
8. If &XRUNDT and &XRUNTM are both non-zero: SBMJOB CMD(CALL PGM(SFC777JQ)
   PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT)) JOB(SFC777JQ) JOBQ(&JOBQ)
   SCDDATE(&XSCHDT) SCDTIME(&XSCHTM); otherwise the same SBMJOB without
   schedule attributes (immediate).
9. CALL MSGJOBQ PARM('SFC777JQ'); END.

The SGM580 return values &STRNUM and &SPELVL are received but never used
(observation O10).

### 4.2 Interactive program SFC776 (structure)

- Entry: PLIST with 8 parameters (section 2.2). CHAIN MENUCTL under the
  indicator condition 1 with failure indicator 99 (not tested --
  observation O1).
- Startup: fetch the system date (DATGET -> QDATE); zero the century/date
  work area; fetch the century-inclusive screen date (DAT508 -> SCDATE) and
  the screen time (TIME -> TTIME); convert the screen date DMY to YMD
  (DAT507 -> OTDATE) into CURDTE; derive the current year/month CURYM from
  CURDTE; initialise YYMM = CURYM (process month defaults to the current
  month), CURDY = CURDTE (the date used for the payroll compare); run the
  payroll gate for the current month: CHAIN SGMTRD by CURYM -- not found
  (87) -> indicators 19 and 21 on, message 16 into ERROR, GOTO START; found
  -> PDAY = SGMPRD; if CURDY is on or after PDAY -> indicators 20 and 21 on,
  message 17 into ERROR, GOTO START (observation O5 on the fate of these
  flags in the loop). Initialise XXRUND = SCDATE (today), XRUNTM = 0,
  XRUNDT = QDATE (today); WFID = FID (zero from the CLP); chain SFCMST by
  WFID and, if found, load the description into WFDSC.
- Screen loop (tag START; EXFMT SCRN1): clear the B-factor/lock byte group
  21-28 and blank the error line; then:
  - Cmd 01 (KA): set command key KA, GOTO END.
  - Payroll gate re-check (dead): if B-factor byte 19 equals '1' -> message
    16, lock 21, GOTO START; if B-factor byte 20 equals '1' -> message 17,
    lock 21, GOTO START. With the staged display file these tests can never
    be true (observation O5).
  - Satellite id: zero -> message 12 + lock 25; below 100 -> message 15 +
    lock 25; otherwise CHAIN SFRUAL by (INNUMB, WFID) -- not found (98) ->
    message 14 + lock 25; then CHAIN SFCMST by WFID -- found -> description
    to WFDSC, FID = WFID; not found (98) -> blank description, message 13 +
    lock 25 (observation O7 on the order of the two checks).
  - Process month: zero -> message 01 + lock 21; otherwise build the
    first-of-month date (year/month + day 01) as DMY, check calendar
    validity via SGM525 (failure -> message 06 + lock 21) and year range via
    DAT506 (failure -> utility message + lock 21).
  - Not-future check: YYMM greater than CURYM -> message 07 + locks 21 and
    22.
  - Royalty year/month: zero the work area; when YYMM is not zero, derive
    WRYYM by month group -- 01/04/07/10 same month; 02/05/08 plus two
    months; 03/06/09 plus one month; 11/12 -> January of (work field QYY +
    1), where QYY is a work field whose definition is not in the staged
    listing (observation O6).
  - Processing option: blank -> message 09 + lock 24; neither 1 nor 2 ->
    message 10 + lock 24.
  - Schedule validation (skipped when XXRUND and XRUNTM are both zero --
    immediate path): XXRUND zero (time entered) -> message 02 + lock 22;
    otherwise convert the screen date to 6-digit form (DAT505 ->
    XRUNDT/XRUNCN), calendar validity via IDATE (failure -> message 02 +
    lock 22), year range via DAT506 (failure -> utility message + lock 22),
    convert to century + YMD (DATCHG -> SCHCEN/SCHDAT), not-before-today
    compare (failure -> message 03 + lock 22); XRUNTM zero -> message 04 +
    lock 23; range 0 to 235959, minutes (value divided by 100) and seconds
    (remainder) each 59 or less, and same-day time after the system time --
    all failures -> message 05 + lock 23 (the minute/second idiom is
    observation O8).
  - Tag SKIP: CHAIN SFLPRD by (YYMM, WFID) -- record found (N98) -> message
    08 + locks 21 and 22 (already processed).
  - CHAIN SFRDTLL2 by (STATUS='A', YYMM, WFID) -- not found (98) -> message
    11 + lock 21 (no monthly data).
  - If the Cmd 07 key (KG) is not set: GOTO START (re-display).
  - Cmd 07 (KG): set command key KG; tag END: set the return indicator.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects "Process Satellite Monthly Data" from the menu; SFC776CL
   starts.
2. SFC776CL checks access via SGM580 ('SCH', level 1, 'SFC776'). A cancel
   code other than 'OK' ends the run silently.
3. SFC776 displays the selection screen (Satellite Id 0, Process Yr/Mth =
   current month, Run At Date = today, Run At Time 0, option blank). The
   current month's payroll gate is evaluated once at this point; a failure
   shows error 16 or 17 on the initial screen (and, with the staged display
   file, is not re-enforced later -- observation O5).
4. The user enters the satellite id, confirms or changes the process month,
   enters the processing option, and either clears the Run At Date
   (immediate run) or gives a valid Run At Date and Run At Time (scheduled
   run).
5. The user presses Cmd 07 (Accept).
6. SFC776 validates everything in the fixed order of section 4.2; on any
   failure it shows the message, locks the affected field(s) and re-displays
   the screen. The derived royalty year/month is shown on the screen once
   the month validates.
7. On a fully passing accept SFC776 returns command key KG with the
   validated values (including the royalty year/month).
8. SFC776CL retrieves the job queue from control code 8228 (MENU16),
   converts the parameters, submits SFC777JQ as job SFC777JQ (immediately,
   or scheduled when both schedule values are non-zero), and posts the
   MSGJOBQ notification.
9. The batch job SFC777JQ later performs the monthly processing (content
   and effects not in staged source).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Process Satellite Monthly Data"] --> B["Controller SFC776CL starts"]
    B --> C["Access check SGM580: user type SCH, minimum level 1, program SFC776"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Screen: Satellite Id 0, Process YM = current month, Run At Date = today, Run At Time 0"]
    F --> F1["Payroll gate evaluated once for the current month; failure shows error 16 or 17 on screen"]
    F1 --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept pressed"}
    I -- "no" --> J["Screen re-displayed"]
    J --> F1
    I -- "yes" --> K1{"Satellite id valid, authorised and in master"}
    K1 -- "no" --> L["Error message shown, affected field locked"]
    L --> J
    K1 -- "yes" --> K2{"Process month valid, year in range, not future"}
    K2 -- "no" --> L
    K2 -- "yes" --> K3{"Processing option 1 or 2"}
    K3 -- "no" --> L
    K3 -- "yes" --> K4{"Run date and time consistent and valid"}
    K4 -- "no" --> L
    K4 -- "yes" --> K5{"Month already processed"}
    K5 -- "yes" --> L
    K5 -- "no" --> K6{"Active monthly data exists"}
    K6 -- "no" --> L
    K6 -- "yes" --> M["Royalty YM computed; accept outcome returned to controller"]
    M --> N["Job queue read from control code 8228"]
    N --> O{"Run at Date and Run at Time both present"}
    O -- "yes" --> P["Submit batch job SFC777JQ scheduled at run at date and time"]
    O -- "no" --> Q["Submit batch job SFC777JQ immediately"]
    P --> R["Job-queued confirmation posted (MSGJOBQ)"]
    Q --> R
    R --> S["End; batch job performs the monthly processing"]
```

## 6. Decision Logic

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | SGM580 cancel code not 'OK' (CLP) | Silent end; no screen, no job |
| D2 | Startup: SGMTRD not found for the current month (indicator 87) | Indicators 19 and 21 on, message 16 to error line, screen displayed with the error |
| D3 | Startup: system date on or after the month's payroll process date | Indicators 20 and 21 on, message 17 to error line, screen displayed with the error |
| D4 | Cmd 01 (KA) | Command key KA; controller ends; no job |
| D5 | Screen loop: B-factor byte 19 equals '1' | Message 16, lock 21, re-display (unreachable with the staged display file -- observation O5) |
| D6 | Screen loop: B-factor byte 20 equals '1' | Message 17, lock 21, re-display (unreachable with the staged display file -- observation O5) |
| D7 | Satellite Id = 0 | Message 12, lock 25, re-display |
| D8 | Satellite Id below 100 | Message 15, lock 25, re-display |
| D9 | SFRUAL not found for (internal user number, satellite id) | Message 14, lock 25, re-display |
| D10 | SFCMST not found for the satellite id | Message 13, blank description, lock 25, re-display |
| D11 | Process Yr/Month = 0 | Message 01, lock 21, re-display |
| D12 | SGM525 flags the derived first-of-month date | Message 06, lock 21, re-display |
| D13 | DAT506 flags the derived first-of-month date | Utility message, lock 21, re-display |
| D14 | Process Yr/Month greater than the current year/month | Message 07, locks 21 and 22, re-display |
| D15 | Processing Option blank | Message 09, lock 24, re-display |
| D16 | Processing Option neither 1 nor 2 | Message 10, lock 24, re-display |
| D17 | XXRUND = 0 AND XRUNTM = 0 | Skip all schedule checks (immediate run path) |
| D18 | XXRUND = 0 (time entered) | Message 02, lock 22, re-display |
| D19 | IDATE flags the converted run-at date | Message 02, lock 22, re-display |
| D20 | DAT506 flags the run-at date | Utility message, lock 22, re-display |
| D21 | Run-at century less than system century, or equal century with run-at date before system date | Message 03, lock 22, re-display |
| D22 | XRUNTM = 0 | Message 04, lock 23, re-display |
| D23 | XRUNTM outside 0 to 235959 | Message 05, lock 23, re-display |
| D24 | Minutes (value / 100) above 59 or seconds (remainder) above 59 | Message 05, lock 23, re-display (observation O8) |
| D25 | Run-at date = today and run-at time before the system time | Message 05, lock 23, re-display |
| D26 | SFLPRD record found for (process YM, satellite id) | Message 08, locks 21 and 22, re-display |
| D27 | SFRDTLL2 not found for (status A, process YM, satellite id) | Message 11, lock 21, re-display |
| D28 | Cmd 07 (KG) not set after validation | Re-display |
| D29 | Cmd 07 (KG) set after full validation | Command key KG; controller submits job |
| D30 | CLP: &XRUNDT and &XRUNTM both non-zero | SBMJOB scheduled (SCDDATE/SCDTIME); otherwise immediate SBMJOB |

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_AUTH | SGM580 cancel code 'OK' | SCREEN |
| CLP_AUTH | SGM580 cancel code not 'OK' | END |
| SCREEN (AWAITING INPUT) | Cmd 01 (KA) | END (cancel, no job) |
| SCREEN (AWAITING INPUT) | any other input, Cmd 07 not pressed | SCREEN (re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation failed | SCREEN (message + field lock, re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation passed | JOB_SUBMIT (command key KG) |
| JOB_SUBMIT | SBMJOB done (immediate or scheduled) | NOTIFY |
| NOTIFY | MSGJOBQ done | END |

## 8. Business Rules

# Process Satellite Monthly Data - Business Rules Wiki

**Menu Function:** 686 - Process Satellite Monthly Data
**Primary Program:** SFC776
**Document Type:** Business Rules Wiki (Business View)
**Document Version:** 1.0
**Prepared From:** OPM RPG / CL / DDS source code only

---

## Table of Contents

1. [Document Control](#1-document-control)
2. [Module Summary](#2-module-summary)
3. [Who Uses This Module](#3-who-uses-this-module)
4. [The Screen At A Glance](#4-the-screen-at-a-glance)
5. [Functional Flow](#5-functional-flow)
6. [Business Rules](#6-business-rules)
7. [Validation Rules](#7-validation-rules)
8. [Data Read And Data Written](#8-data-read-and-data-written)
9. [Batch Submission And Scheduling Rules](#9-batch-submission-and-scheduling-rules)
10. [Error Message Catalogue](#10-error-message-catalogue)
11. [Known Defects, Dead Logic And Quirks](#11-known-defects-dead-logic-and-quirks)
12. [Rule To Source Tracing](#12-rule-to-source-tracing)

---

## 1. Document Control

| Item | Value |
|---|---|
| Module | 686 - Process Satellite Monthly Data |
| CL wrapper (entry program) | SFC776CL |
| Interactive program | SFC776 |
| Display file | SFC776FM |
| Batch program submitted | SFC777JQ (source NOT staged - see Known Gaps) |
| Source staged folder | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data |
| Document date | 2026-12-20 |
| Document standard | v2 Business View |
| Twin module | 674 - Process Licensee Monthly Data (SFC707): same family, same shared files, licensee ids below 100 |
| Staged source status | SFC776CL.CLP 84 lines, SFC776.RPG 419 lines, SFC776FM.DSPF 107 lines |

---

## 2. Module Summary

This module lets an authorised user start the **monthly satellite data
processing run** for one satellite (branch) and one processing year/month.
The monthly satellite run covers the Teacher Payroll, Royalty, Teacher
Teaching Hour and Enrolment count processes (as stated by the on-screen
warning text).

The interactive program SFC776 is a **validation front end only**. It:

1. Confirms the teacher payroll deadline for the current month has not passed.
2. Confirms the satellite id is valid, is a satellite (id 100 or above), and
   that the signed-in user is authorised for that satellite.
3. Confirms the processing year/month is valid, not in the future, and not
   already processed.
4. Confirms monthly data actually exists for the satellite and month.
5. Computes the derived **Royalty Year/Month** shown to the user.
6. Submits the real processing work as a **batch job** (job and program name
   SFC777JQ), either immediately or at a user-scheduled date and time.

SFC776 itself **writes no records**. The source of the batch program
SFC777JQ is not in this repository, so what the batch job actually
calculates and updates is **Unable to determine from source code**; the
list of processes above is known only from the warning text on the screen.

The twin module 674 (SFC707, licensee monthly data) uses the same shared
master and detail files; satellites are distinguished from licensees by
having ids of 100 or above. This module is the evolved version of that
front end: it adds the satellite id entry, the satellite authorisation
check, and the Royalty Year/Month output passed to the batch job
(source history code 060317).

---

## 3. Who Uses This Module

| Role | What they do | Access control |
|---|---|---|
| Monthly process coordinator (office administration) | Starts the monthly processing run for one satellite and month, either now or scheduled | Two gates: program level authorisation for SFC776, and satellite level authorisation for the specific satellite id entered |
| System administrator | Maintains the satellite master, the user-satellite authorisation table, and the teacher payroll process dates table | Not a role of this screen |

Access control detail:

- **Program level:** the CL wrapper calls the authorisation program SGM580
  with the signed-in user id and the exact program name **SFC776** (no
  cross-naming quirk in this module). The minimum level requested is 1, and
  the user level returned by SGM580 must permit entry; if the cancel code
  returned is not OK, the program ends without showing the screen.
- **Satellite level:** inside SFC776, the user's internal number plus the
  satellite id entered must exist in the user-satellite authorisation table
  (SFRUAL); otherwise error 14 is raised.

The internal user number of the signed-in user is passed as a parameter to
the submitted batch job, so the batch run is attributable to the person who
started it.

---

## 4. The Screen At A Glance

Display file SFC776FM, screen SCRN1, 24 x 80. On-screen legends read
"Cmd 01 = Return" and "Cmd 07 = Accept" (these are function keys F1 and F7
in project convention, see Quirk Q5).

| Screen field | Direction | Default | Notes |
|---|---|---|---|
| Satellite Id | Input | 0 (not pre-filled) | Must be 100 or above; user must be authorised for it |
| Satellite Description | Output | blank | Filled from the satellite master once the id validates |
| Process Yr/Mth (YYYYMM) | Input | current year/month | Month to be processed |
| Royalty Yr/Mth (YYYYMM) | Output | blank until accepted | Computed from Process Yr/Mth, see BR-11 |
| Run At Date (dd/mm/yyyy) | Input | today | Blank plus Run At Time blank means run immediately |
| Run At Time (hh:mm:ss) | Input | 0 | Required when Run At Date is entered, see V-09 |
| Processing Option | Input | blank | 1 = Trial processing, 2 = Actual processing |
| System Date / System Time | Output | from the system | Shown for reference |
| Error message | Output | blank | Shown in red; one of the 17 catalogue messages |
| Menu header fields | Output | from menu control | Standard menu control banner |

Function keys:

| Key | Screen legend | Effect |
|---|---|---|
| F1 | Cmd 01 = Return | End the program; nothing is submitted |
| F7 | Cmd 07 = Accept | Run all validations; if passed, submit the batch job and end |

On-screen warning text (paraphrased from the DDS source): submitting starts
the Teacher Payroll, Royalty, Teacher Teaching Hour and Enrolment count
processes; if any error occurs an error listing is produced and processing
is stopped.

---

## 5. Functional Flow

```mermaid
flowchart TD
  A[Menu 686 selected] --> B{User authorised for SFC776}
  B -->|no| E1[Program ends]
  B -->|yes| S[Show screen with defaults]
  S --> K{Command key}
  K -->|F1 Return| E2[End - no batch job]
  K -->|F7 Accept| V1{Payroll date gate passed}
  V1 -->|no| ERR[Show error and re-display screen]
  ERR --> K
  V1 -->|yes| V2{Satellite Id valid and authorised}
  V2 -->|no| ERR
  V2 -->|yes| V3{Process month valid and not future}
  V3 -->|no| ERR
  V3 -->|yes| V4{Processing option 1 or 2}
  V4 -->|no| ERR
  V4 -->|yes| V5{Run date and time consistent}
  V5 -->|no| ERR
  V5 -->|yes| V6{Month already processed}
  V6 -->|yes| ERR
  V6 -->|no| V7{Active monthly data exists}
  V7 -->|no| ERR
  V7 -->|yes| V8[Compute royalty year/month]
  V8 --> B1[Submit batch job SFC777JQ]
  B1 --> B2[Post job message via MSGJOBQ]
  B2 --> E3[End]
```

Step narrative:

1. The user selects menu function 686. The CL wrapper retrieves the signed-in
   user id and calls SGM580 with program name SFC776. If not authorised, the
   program ends.
2. SFC776 initialises the screen: it obtains the system date and time, sets
   Process Yr/Mth to the current year/month, Run At Date to today, Run At
   Time to 0, and Satellite Id to 0. It then performs the teacher payroll
   date check (BR-02) for the current month and displays the screen.
3. The user enters or confirms Satellite Id, Process Yr/Mth, the Run At
   date/time, and the Processing Option, and presses F7.
4. SFC776 attempts a re-check of the payroll date gate (unreachable in the
   staged display file -- Quirk Q10), then validates in this exact
   order: satellite id required, satellite id at least 100, user-satellite
   authorisation, satellite master existence, process month not blank,
   process month format, process month year range, process month not
   future, processing option entered, processing option 1 or 2, run date
   and time consistency, month-not-already-processed, monthly-data-exists.
   Any failure shows the corresponding red error message and re-displays
   the screen.
5. On the Royalty Yr/Mth computation (BR-11) the derived month is stored and
   will be passed to the batch job.
6. When all validations pass and F7 was used, SFC776 returns to the CL
   wrapper with an accept flag. The wrapper looks up the configured job
   queue, submits job SFC777JQ (immediately, or scheduled if a run date and
   time were entered), posts a job-submission message via MSGJOBQ, and ends.
7. F1 at any time returns to the menu with nothing submitted.

---

## 6. Business Rules

| ID | Rule | On failure |
|---|---|---|
| BR-01 | Only a user authorised for program SFC776 (SGM580, minimum level 1, exact program name SFC776) can use the module. | Program ends; no screen shown. |
| BR-02 | The teacher payroll process date for the **current** month must exist in the teacher payroll dates table (SGMTRD). If it exists, today's date must be **before** it. This gate protects the whole module: satellite monthly processing must finish before the teacher payroll process date of the month. The condition is evaluated **once** when the screen loads. A re-check that should re-assert it on every F7 exists in the program but is unreachable in the staged display file (see Quirk Q10). | Error 16 (no record) or error 17 (date passed) is displayed on the initial screen display; because of Quirk Q10 it is not re-enforced when the user presses F7. |
| BR-03 | A Satellite Id must be entered. | Error 12. |
| BR-04 | The Satellite Id must be 100 or above; ids below 100 are not satellites (they belong to the licensee family). | Error 15. |
| BR-05 | The signed-in user must be authorised for the specific satellite id (user-satellite authorisation table SFRUAL, keyed by internal user number plus satellite id). | Error 14. Note: this check runs **before** the master existence check, so an id that does not exist and the user is not authorised for reports error 14, not error 13 (see Quirk Q3). |
| BR-06 | The Satellite Id must exist in the satellite master (SFCMST). On success the satellite description is shown on screen and the id is confirmed for the batch job. | Error 13. |
| BR-07 | Process Yr/Mth must be entered. | Error 1. |
| BR-08 | Process Yr/Mth must be a valid YYYYMM value (a real month). Checked by reformatting and calling the date-format validator SGM525. | Error 6. |
| BR-09 | The year part of Process Yr/Mth must be within the supported year range (year-range checker DAT506; its own explanatory message is shown). | DAT506 message text. |
| BR-10 | Process Yr/Mth must not be a future month (later than the current year/month). | Error 7. |
| BR-11 | The **Royalty Yr/Mth** is derived from Process Yr/Mth by a fixed month-group table (added in source history 060317) and is displayed for information and passed to the batch job: processing months 01, 04, 07, 10 map to the same month; months 02, 05, 08 map to plus 2 months; months 03, 06, 09 map to plus 1 month; months 11 and 12 map to January of the year after the system year (see Quirk Q2 on the year source). | No error; display only. |
| BR-12 | The Processing Option must be entered and must be 1 (Trial) or 2 (Actual). Trial vs Actual is passed to the batch job so the run mode is under the user's control. | Error 9 (blank) or error 10 (other value). |
| BR-13 | Scheduling is all-or-nothing: Run At Date and Run At Time are both blank, or both entered. If both are blank the batch job runs immediately. If both are entered, the date must be a real calendar date, within the supported year range, not before today, the time must be a valid hh:mm:ss, and if the date is today the time must be later than the current time. | Errors 2, 3, 4 or 5 (see Validation Rules). |
| BR-14 | A satellite month may be processed **only once**: if a processing record already exists for (Process Yr/Mth, Satellite Id) in the satellite processing record table (SFLPRD), the run is rejected. | Error 8. |
| BR-15 | Monthly data must exist before processing: an active (status A) record for (Process Yr/Mth, Satellite Id) must exist in the satellite royalty detail table (SFRDTLL2). | Error 11. |
| BR-16 | On F7 with all checks passed, the CL wrapper submits batch job SFC777JQ carrying: the internal user number, the confirmed satellite id, the process year/month, the derived royalty year/month, and the processing option. The job queue is the one configured in the menu system (control code 8228). A job-submission confirmation is posted via MSGJOBQ. | N/A (submission path). |
| BR-17 | On F1 (Return) nothing is submitted and the program ends. The interactive program SFC776 never writes records itself. | N/A. |

---

## 7. Validation Rules

| ID | What is validated | How (business terms) | Failure message |
|---|---|---|---|
| V-01 | Teacher payroll process date record exists for the current month | Read the payroll dates table (SGMTRD) for the current year/month | Error 16 |
| V-02 | Today is before the teacher payroll process date | Compare system date with the payroll date found | Error 17 |
| V-03 | Satellite Id entered | Satellite Id not zero | Error 12 |
| V-04 | Satellite Id is a satellite | Satellite Id at least 100 | Error 15 |
| V-05 | User authorised for the satellite | User-satellite authorisation table (SFRUAL) lookup by internal user number plus satellite id | Error 14 |
| V-06 | Satellite exists | Satellite master (SFCMST) lookup by satellite id | Error 13 |
| V-07 | Process Yr/Mth entered | Year/month not zero | Error 1 |
| V-08 | Process Yr/Mth is a valid YYYYMM | Reformat to a first-of-month date, then run the date format validator SGM525 | Error 6 |
| V-09 | Process Yr/Mth year in supported range | Year-range checker DAT506 (its own message text is displayed) | DAT506 text |
| V-10 | Process Yr/Mth not in the future | Year/month not greater than the current year/month | Error 7 |
| V-11 | Processing Option entered and 1 or 2 | Blank check, then value check | Error 9 or 10 |
| V-12 | Run At Date and Run At Time consistent | Both blank means immediate. Otherwise: date is a real calendar date (built and checked with DAT505 and IDATE), year in range (DAT506, its own message), date not before today (century and date compared after conversion with DATCHG), time required, time within 000000 to 235959 with minutes and seconds each 59 or less, and for a same-day run the time must be after the current system time | Error 2, 3, 4, 5 or DAT506 text |
| V-13 | Month not already processed | Satellite processing record table (SFLPRD) lookup by year/month plus satellite id | Error 8 |
| V-14 | Monthly data exists | Satellite royalty detail table (SFRDTLL2) lookup by status A plus year/month plus satellite id | Error 11 |

Note on V-12 ordering: if the date is blank but a time was entered, the
program fails with error 2 ("Invalid Run at Date entered"); if a date was
entered but the time is 0, it fails with error 4. Only the both-blank and
the both-entered combinations are accepted.

---

## 8. Data Read And Data Written

Files read by SFC776:

| Business entity | Physical file | Key used | Purpose in this module |
|---|---|---|---|
| Menu control | MENUCTL | record 1 | Screen banner/menu name. The chain result indicator is never tested (Quirk Q4). |
| Teacher payroll process dates | SGMTRD | current year/month | Supplies the month's payroll process date for BR-02. |
| Satellite master | SFCMST | satellite id | Proves the satellite exists and supplies its description. Shared with the licensee family (module 674); satellites are ids 100 and above. |
| User satellite authorisation | SFRUAL | internal user number plus satellite id | Proves the user may process this satellite (BR-05). |
| Satellite processing record | SFLPRD | process year/month plus satellite id | Proves the month has not already been processed (BR-14). |
| Satellite royalty detail table | SFRDTLL2 | status A plus process year/month plus satellite id | Proves monthly data exists (BR-15). |
| Error messages | ERR | message number 01 to 17 | The 17 catalogue messages, 60 characters each. |

Files read by SFC776CL: none directly (menu settings are read by the
utility MENU16, control code 8228, to obtain the configured job queue name).

Files written: **none by SFC776 or SFC776CL.** The batch job SFC777JQ
certainly writes (it performs the monthly processing), but its source is not
in this repository, so which files it updates is **Unable to determine from
source code.**

Structure of SFLPRD, SFRDTLL2, SFCMST, SFRUAL and SGMTRD: no DDS source for
these files exists in this repository; field meanings are inferred from how
this program uses them.

---

## 9. Batch Submission And Scheduling Rules

The CL wrapper SFC776CL does the submission in the user's interactive job,
after SFC776 returns:

1. If the returned command key is KA (Return), the wrapper ends immediately;
   no batch job is submitted.
2. Otherwise the wrapper asks the menu utility MENU16 for the configured
   value of control code 8228; that value is the **job queue name** the batch
   job is submitted to.
3. The wrapper converts the confirmed values (internal user number,
   satellite id, process year/month, royalty year/month, processing option)
   to character form.
4. If both Run At Date and Run At Time are non-zero, the job is submitted
   with SCDDATE and SCDTIME (scheduled for that date and time); otherwise it
   is submitted with no schedule (runs as soon as the job queue runs it).
5. The job is always named **SFC777JQ** and always calls program **SFC777JQ**
   with the five parameters: internal user number, satellite id, process
   year/month, royalty year/month, processing option.
6. After submission the wrapper calls MSGJOBQ with the job name SFC777JQ,
   which posts the standard "job submitted" confirmation message.

Scheduling constraints that the front end already enforces (so the wrapper
never submits an impossible schedule): the run date is a real date, not in
the past, and a same-day run time must be in the future (V-12).

The batch program SFC777JQ itself: **source not staged in this repository**;
its behaviour is Unable to determine from source code.

---

## 10. Error Message Catalogue

All messages come from the error message file ERR, 60 characters wide,
numbers 01 to 17. Text below is quoted **verbatim from source, including
typos** (see Quirk Q8).

| No. | Message text (verbatim) | Raised when |
|---|---|---|
| 01 | Year/Month cannot be blank ! | Process Yr/Mth is zero (V-07). |
| 02 | Invalid Run at Date entered. | Run At Date blank while a time was entered, or the date fails the calendar-date build (V-12). |
| 03 | Run at Date cannot be before Current Date. | Run At Date earlier than today (V-12). |
| 04 | Run at Time can only be 0 if the Run at Date is blank. | Run At Date entered but Run At Time is 0 (V-12). |
| 05 | Invalid Run at Time entered. | Time outside 000000 to 235959, minutes or seconds above 59, or same-day time not in the future (V-12). |
| 06 | Year/Month must be in YYYYMM format. | Process Yr/Mth fails the date-format validator (V-08). |
| 07 | Item Year/Month must not be for FUTURE month ! | Process Yr/Mth later than the current year/month (V-10). |
| 08 | Satellite data had already processed, please check ! | A processing record already exists for this satellite and month (V-13). |
| 09 | Please specify processing option ! | Processing Option blank (V-11). |
| 10 | Please specify 1=Trial processing, 2=Actual Processing. | Processing Option neither 1 nor 2 (V-11). |
| 11 | Satellite Yr/Mth data does not exist.Not allow to process. | No active monthly detail record for this satellite and month (V-14). |
| 12 | Satellite Id must be entered. | Satellite Id is zero (V-03). |
| 13 | Satellite Id not valid Id. | Satellite id not found in the satellite master (V-06). |
| 14 | You are not authorised to access this Id.Pls check. | User not authorised for the satellite id (V-05). |
| 15 | Satellite Id must be =>100. | Satellite id below 100 (V-04). |
| 16 | Teacher payroll process date rec not found in table. | No payroll date record for the current month (V-01). |
| 17 | Not allow to process after teacher payroll procss date. | Today is on or after the current month's teacher payroll process date (V-02). |

In addition, the year-range checker DAT506 displays its own explanatory text
(not one of the 17) when the year of a Process Yr/Mth or a Run At Date is
outside the supported range.

---

## 11. Known Defects, Dead Logic And Quirks

| ID | Observation |
|---|---|
| Q1 | **Default Run At Date / Time combination is rejected.** The screen defaults to Run At Date = today and Run At Time = 0. That combination fails validation with error 4, so a user who accepts the defaults without editing the date/time gets an error. Immediate processing requires clearing the Run At Date (both date and time blank); a scheduled run requires both. The default should probably be blank, not today. |
| Q2 | **Royalty month for Nov/Dec uses a system-year work field.** The Nov/Dec branch of the royalty computation copies a work field QYY, adds 1, and combines it with month 01. The definition of QYY is not present in the staged SFC776.RPG listing, so whether it always holds the current system year is Unable to determine from source code. If it does, processing a historical November or December month (for example 2025-11 run in 2026) would produce a royalty month of January 2027 (system year plus 1) rather than January 2026 (processed year plus 1). Flag for verification against the live source. The same branch also adds 1 to the work field in place, destroying the original value (it is used only once, so no visible effect today). |
| Q3 | **Authorisation is checked before existence.** A satellite id that does not exist in the master and for which the user has no authorisation reports error 14 ("not authorised") rather than error 13 ("not valid Id"), because the SFRUAL lookup runs first. |
| Q4 | **Menu control chain result ignored.** The program chains record 1 of MENUCTL and sets a not-found indicator, but never tests it. If the record were missing the program would simply continue with a blank banner. |
| Q5 | **Screen legend wording.** The DDS legends read "Cmd 01 = Return" and "Cmd 07 = Accept". In project convention these are function keys F1 and F7; the RPG tests the corresponding command-key factors (return factor KA, accept factor KG). Functionally consistent, non-standard wording. |
| Q6 | **Batch program not staged.** SFC777JQ (the actual monthly processing: Teacher Payroll, Royalty, Teacher Teaching Hour, Enrolment count) is not in the repository. What it reads, calculates and writes is Unable to determine from source code; this module documents the front end and submission path only. |
| Q7 | **Unused SGM580 return values.** SGM580 returns a structure number and a special level to the CL wrapper, but the wrapper never uses them. |
| Q8 | **Message typos.** Error 17 contains "procss" for "process"; message 08 uses "had already processed"; message 11 has no space after the period; message 15 uses "=>100". All quoted verbatim in the catalogue. |
| Q9 | **Satellite Id is not pre-filled.** The CL wrapper passes a zero satellite id, so the screen starts with Satellite Id 0; pressing F7 without typing anything fails with error 12. (The twin module 674 behaves the same way.) |
| Q10 | **The payroll gate re-assertion is dead code (defect).** The screen loop tests B-factor bytes 19 and 20 for the character value '1' (*IN19/*IN20 equal '1'). SETON 19/20 at load time writes the numeric 1 into those bytes, not the character '1', and the staged SFC776FM has no field associated with indicator 19 or 20 (its fields use indicators 21 to 25 only), so those bytes can never become '1'. Consequence: if the gate fails at load, error 16/17 is shown on the initial screen, but on F7 the loop skips straight to the satellite checks; the payroll dates table is not re-read, and a user who completes the other fields can still submit the batch job after the teacher payroll process date has passed. If the live display file differs from the staged one (for example it carries a B-factor field on indicator 19 or 20), the behaviour would differ; based on the staged source the re-assertion is unreachable. Flag for verification against the live system. |

---

## 12. Rule To Source Tracing

All line numbers refer to the staged members in
01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data.
Lines carrying a mark in column 3 (for example 060317, 160617, 180815) are
historically modified **active** code lines in this codebase; lines with a
star in column 7 are comments.

| Rule / behaviour | Program | Staged source location |
|---|---|---|
| BR-01 program authorisation, PRGNM = SFC776, MINLVL 1 | SFC776CL | lines 41 to 44 |
| Default values (current YM, run date today, time 0, satellite id 0) | SFC776 | lines 59 to 104 |
| BR-02 payroll date check (initial) | SFC776 | lines 83 to 96 |
| Screen display loop start | SFC776 | lines 108 to 111 |
| BR-17 / F1 return handling | SFC776 | lines 114 to 117 |
| BR-02 payroll gate re-assertion on F7 (unreachable -- see Q10) | SFC776 | lines 119 to 131 |
| BR-03, BR-04 satellite id required and at least 100 | SFC776 | lines 134 to 143 |
| BR-05 user-satellite authorisation | SFC776 | lines 144 to 149 |
| BR-06 satellite master existence and description | SFC776 | lines 150 to 158 |
| BR-07 to BR-10 process month validation | SFC776 | lines 162 to 207 |
| BR-11 royalty year/month computation | SFC776 | lines 209 to 243 |
| BR-12 processing option validation | SFC776 | lines 245 to 256 |
| BR-13 run date and time validation | SFC776 | lines 260 to 364 |
| BR-14 already-processed check | SFC776 | lines 368 to 380 |
| BR-15 monthly data existence check | SFC776 | lines 382 to 393 |
| F7 accept flag and program end | SFC776 | lines 395 to 401 |
| Error message catalogue (17 messages) | SFC776 | lines 402 to 419 |
| BR-16 batch submission, job queue 8228, SCDDATE/SCDTIME, MSGJOBQ | SFC776CL | lines 52 to 82 |
| Batch program parameters (5 values) | SFC776CL | lines 72 to 80 |

Utility programs called (availability in Appendix A of the Functional
Specification): SGM580 (authorisation), DATGET, DAT508, DAT507, SGM525,
DAT506, DAT505, IDATE, DATCHG (date and time conversion and validation),
MENU16 (menu settings), MSGJOBQ (job message). SFC777JQ (the submitted
batch program) is **Not found** in the repository.

---

*End of Business Rules Wiki - SFC776 - Process Satellite Monthly Data*

## 9. User Stories

# Process Satellite Monthly Data

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Process Satellite Monthly Data module (SFC776CL/SFC776) from the perspective
of the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and testers
can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

The actual monthly processing (Teacher Payroll, Royalty, Teacher Teaching
Hour and Enrolment count) runs in a background batch job (SFC777JQ) whose
source is not in this repository; stories therefore describe what the user
can see and control at submission time, and note where the batch behaviour
cannot be determined from the available source.

---

## Metadata

| Field | Value |
|---|---|
| Module | Process Satellite Monthly Data (S686) |
| Primary Program | SFC776 |
| Controller | SFC776CL |
| Display File | SFC776FM |
| Batch job submitted | SFC777JQ |
| Document date | 2026-12-20 |
| Document standard | v2 Business View |
| Related module | 674 - Process Licensee Monthly Data (SFC707), same family |

---

## Theme 1: Getting In

### US-01 As an authorised administrator I want the system to let me start the satellite monthly process only if I am allowed

So that satellite monthly data is started only by people who have been given
this responsibility.

- AC-01-1: When I select menu function 686, the system checks my user id
  against the authorisation for program SFC776 (minimum level 1).
- AC-01-2: If I am not authorised, the program ends and no screen is shown.
- AC-01-3: If I am authorised, the selection screen is displayed.

### US-02 As an authorised administrator I want the system to stop me from processing a satellite I am not responsible for

So that each person only runs monthly processing for satellites they have
been assigned.

- AC-02-1: When I enter a satellite id and press Accept, the system checks
  whether my user id is authorised for that specific satellite.
- AC-02-2: If I am not authorised for the satellite, I see the message
  "You are not authorised to access this Id.Pls check." and the screen
  re-displays.
- AC-02-3: No batch job is submitted when the authorisation check fails.

---

## Theme 2: Selecting The Satellite And Month

### US-03 As an administrator I want to choose which satellite to process

So that I can run the monthly process for one satellite at a time.

- AC-03-1: The screen shows a Satellite Id input field. It is not pre-filled
  (it starts at 0), so I must type the satellite id.
- AC-03-2: If I leave it at 0, I see "Satellite Id must be entered."
- AC-03-3: If I type an id below 100, I see "Satellite Id must be =>100."
  because ids below 100 are not satellites.
- AC-03-4: If the id does not exist in the satellite master, I see
  "Satellite Id not valid Id."
- AC-03-5: When the id is valid, the satellite description is shown next to
  it so I can confirm I have the right satellite.

### US-04 As an administrator I want the processing month to default to the current month

So that the common case (processing the month just ended, or the current
month) needs no typing.

- AC-04-1: The Process Yr/Mth field is pre-filled with the current year and
  month in YYYYMM form.
- AC-04-2: I can overwrite it with another month.
- AC-04-3: If I clear it, I see "Year/Month cannot be blank !".
- AC-04-4: If I enter a value that is not a real year/month, I see
  "Year/Month must be in YYYYMM format."
- AC-04-5: If the year is outside the supported range, the year-range
  checker shows its own explanatory message.

### US-05 As an administrator I want to be prevented from processing a future month

So that data is only processed for months that have actually occurred.

- AC-05-1: If the Process Yr/Mth is later than the current year/month, I see
  "Item Year/Month must not be for FUTURE month !".
- AC-05-2: No batch job is submitted for a future month.

---

## Theme 3: Choosing How The Run Happens

### US-06 As an administrator I want to choose Trial or Actual processing

So that I can test a month before the real run, without affecting the
production outcome.

- AC-06-1: The Processing Option field accepts 1 (Trial) or 2 (Actual).
- AC-06-2: If I leave it blank, I see "Please specify processing option !".
- AC-06-3: If I enter anything other than 1 or 2, I see
  "Please specify 1=Trial processing, 2=Actual Processing."
- AC-06-4: The option I choose is passed to the background batch job, which
  performs the processing in the mode I selected.
- AC-06-5: Whether the Trial run prevents or allows the later Actual run for
  the same month is determined by the batch program, whose source is not in
  this repository: Unable to determine from source code.

### US-07 As an administrator I want to let the batch job run immediately

So that the processing starts straight away when I submit.

- AC-07-1: If both the Run At Date and the Run At Time are blank, the batch
  job is submitted with no schedule and runs as soon as its job queue runs
  it.
- AC-07-2: The screen defaults Run At Date to today and Run At Time to 0;
  that combination is not "immediate" and is rejected (see US-08). To get an
  immediate run I must clear the Run At Date.

### US-08 As an administrator I want to schedule the batch job for a later date and time

So that I can submit several satellites and have them processed overnight or
at a chosen moment.

- AC-08-1: I can enter a Run At Date (dd/mm/yyyy) and a Run At Time
  (hh:mm:ss).
- AC-08-2: If I enter a date but leave the time at 0, I see "Run at Time can
  only be 0 if the Run at Date is blank."
- AC-08-3: If I enter a time but leave the date blank, I see "Invalid Run at
  Date entered."
- AC-08-4: If the date is not a real calendar date, I see "Invalid Run at
  Date entered."
- AC-08-5: If the date is before today, I see "Run at Date cannot be before
  Current Date."
- AC-08-6: If the year of the date is outside the supported range, the
  year-range checker shows its own explanatory message.
- AC-08-7: If the time is not a valid time of day, I see "Invalid Run at
  Time entered."
- AC-08-8: If I schedule for today, the time must be later than the current
  time; otherwise I see "Invalid Run at Time entered."
- AC-08-9: When accepted, the job is submitted with that exact date and time
  as its scheduled start.

---

## Theme 4: Safety Gates

### US-09 As an administrator I want the system to block me after the teacher payroll process date has passed

So that the satellite monthly process always completes before the teacher
payroll run of the month, keeping the two processes in the correct order.

- AC-09-1: When the screen loads, the system looks up the teacher payroll
  process date for the current month.
- AC-09-2: If no payroll date record exists for the current month, I see
  "Teacher payroll process date rec not found in table." on the screen.
- AC-09-3: If today is on or after that date, I see "Not allow to process
  after teacher payroll procss date." on the screen.
- AC-09-4: The check is evaluated once when the screen loads. (Found
  defect: the re-check on Accept is unreachable in the staged display file,
  so a run can still be submitted after the date has passed once the screen
  is loaded; see the Business Rules Wiki, Quirk Q10.)

### US-10 As an administrator I want the system to stop me from processing the same satellite month twice

So that monthly figures are never calculated over themselves.

- AC-10-1: When I accept, the system checks whether a processing record
  already exists for this satellite and month.
- AC-10-2: If it does, I see "Satellite data had already processed, please
  check !" and no batch job is submitted.
- AC-10-3: If I did not intend to re-process, the message tells me to check
  (for example, the month may already be done, or my Trial/Actual choice may
  have already consumed the month -- batch-side behaviour is Unable to
  determine from source code).

### US-11 As an administrator I want the system to confirm that the month has data before starting

So that the batch job is not started for a satellite month with nothing to
process.

- AC-11-1: When I accept, the system checks for an active monthly detail
  record for this satellite and month.
- AC-11-2: If none exists, I see "Satellite Yr/Mth data does not exist.Not
  allow to process." and no batch job is submitted.

---

## Theme 5: Seeing What Will Happen

### US-12 As an administrator I want to see the royalty month that will be used

So that I know which royalty period the run will target before I submit.

- AC-12-1: The screen shows a read-only Royalty Yr/Mth field.
- AC-12-2: The value is derived from my Process Yr/Mth: months 01, 04, 07,
  10 map to the same month; months 02, 05, 08 map to plus two months; months
  03, 06, 09 map to plus one month; months 11 and 12 map to January of the
  following year (year taken from the system year, see the Business Rules
  Wiki quirk on Nov/Dec).
- AC-12-3: The derived royalty year/month is passed to the batch job.

### US-13 As an administrator I want to see the satellite description and the current date and time

So that I can confirm the selection and the moment of submission at a
glance.

- AC-13-1: When the satellite id validates, its description is displayed.
- AC-13-2: If the id does not validate, the description is cleared.
- AC-13-3: The system date and time are displayed on the screen.

### US-14 As an administrator I want a warning before I commit to the run

So that I understand what a submission starts.

- AC-14-1: The screen displays warning text stating that submitting starts
  the Teacher Payroll, Royalty, Teacher Teaching Hour and Enrolment count
  processes.
- AC-14-2: The warning also states that if any error occurs during the run,
  an error listing is produced and processing is stopped.

---

## Theme 6: Finishing And Getting Feedback

### US-15 As an administrator I want to leave without submitting

So that I can inspect or change my mind without side effects.

- AC-15-1: Pressing Return (F1) ends the program.
- AC-15-2: No batch job is submitted and no data is changed.
- AC-15-3: I am returned to the menu.

### US-16 As an administrator I want confirmation that the job was submitted

So that I know the run is queued, and where to look for its results.

- AC-16-1: After a successful Accept, the batch job (job name SFC777JQ) is
  submitted to the configured job queue.
- AC-16-2: A job-submission confirmation message is posted to me referencing
  the job name.
- AC-16-3: The job carries my user number, the satellite id, the process
  year/month, the derived royalty year/month, and my Trial/Actual option.
- AC-16-4: What the job does when it runs, and how I review its results and
  any error listing, is determined by the batch program, whose source is not
  in this repository: Unable to determine from source code.

---

## Roles Referenced

| Role | Appears in |
|---|---|
| Authorised administrator (monthly process coordinator) | all stories |
| System administrator (maintains satellites, authorisation, payroll dates) | context for US-01, US-02, US-09 |

## Known Limitations Of This Story Set

1. The batch program SFC777JQ is not in the repository; every story that
   depends on batch-side behaviour marks it "Unable to determine from source
   code" rather than guessing.
2. The Trial (1) versus Actual (2) interaction -- for example whether a Trial
   run blocks the later Actual run -- is a batch-side question and is left
   undetermined for the same reason.
3. The Royalty Yr/Mth derivation for November/December uses a work field
   whose definition is missing from the staged source; the story states the
   visible rule and defers the year-source question to the Business Rules
   Wiki (Quirk Q2).

---

*End of User Stories - SFC776 - Process Satellite Monthly Data*

## 9A. Embedded ERD (Business View)

# Process Satellite Monthly Data

## Entity Relationship Diagram (Business View)

> **Module:** Process Satellite Monthly Data (SFC776CL / SFC776)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUCTL, SGMTRD, SFCMST, SFLPRD, SFRUAL, SFRDTLL2, ERR; SFC776FM (display file, not an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps And Migration Notes
7. Diagram File Index
8. Version History

---

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number passed to the batch job and used in the satellite authorisation lookup |
| SATELLITE_MASTER | SFCMST | Satellite ID | Proves the satellite exists; supplies the description shown on screen. Shared with the licensee family (module 674); satellites are ids 100 and above |
| USER_SATELLITE_AUTH | SFRUAL | Internal user number + Satellite ID | Proves the signed-in user may process the chosen satellite |
| TEACHER_PAYROLL_PROCESS_DATES | SGMTRD | Year/Month (current month) | Supplies the month's payroll process date; the module is blocked once today reaches that date |
| SATELLITE_PROCESSING_RECORD | SFLPRD | Process Year/Month + Satellite ID | Records that a satellite month has been processed; prevents a second run |
| SATELLITE_ROYALTY_DETAIL_TABLE | SFRDTLL2 | Status + Year/Month + Satellite ID | An active (status A) row proves the month has data to process |
| MENU_CONTROL | MENUCTL | Record 1 | Screen banner / menu name; chain result not tested |
| ERROR_MESSAGES | ERR | Message number 01 to 17 | The 17 catalogue messages shown in red on the screen |

Not an entity but part of the data flow: the submitted **batch job**
SFC777JQ (program source not staged) receives internal user number,
satellite id, process year/month, derived royalty year/month, and the
processing option, and is the only component that writes data.

---

## 2. ERD Diagram

```mermaid
erDiagram
  USER ||--o{ USER_SATELLITE_AUTH : "user may process satellites"
  SATELLITE_MASTER ||--o{ USER_SATELLITE_AUTH : "satellites granted to users"
  SATELLITE_MASTER ||--o{ SATELLITE_PROCESSING_RECORD : "one row per processed month"
  SATELLITE_MASTER ||--o{ SATELLITE_ROYALTY_DETAIL_TABLE : "monthly data rows per satellite"
  TEACHER_PAYROLL_PROCESS_DATES ||--o{ SATELLITE_PROCESSING_RECORD : "gates the monthly run"
  USER {
    char user_id PK
    numeric internal_user_number
  }
  SATELLITE_MASTER {
    numeric satellite_id PK
    text description
  }
  USER_SATELLITE_AUTH {
    numeric internal_user_number PK
    numeric satellite_id PK
  }
  TEACHER_PAYROLL_PROCESS_DATES {
    yyyymm year_month PK
    date payroll_process_date
  }
  SATELLITE_PROCESSING_RECORD {
    yyyymm process_year_month PK
    numeric satellite_id PK
  }
  SATELLITE_ROYALTY_DETAIL_TABLE {
    char status PK
    yyyymm year_month PK
    numeric satellite_id PK
  }
```

Note: MENU_CONTROL and ERROR_MESSAGES are single-purpose lookup files for
the screen (banner and message text); they are deliberately left out of the
relationship diagram because they participate in no business relationship
in this module.

---

## 3. Entity Definitions

Field lists below are limited to what this module provably uses. No DDS
source exists in this repository for the data files, so further fields, if
any, are unknown here.

### USER
| Field (business) | Meaning | Used in |
|---|---|---|
| user_id | The signed-in 5250 user id | SGM580 entry check |
| internal_user_number | Numeric id assigned by SGM580 | Key part of USER_SATELLITE_AUTH; parameter of the batch job |

### SATELLITE_MASTER (SFCMST)
| Field (business) | Meaning | Used in |
|---|---|---|
| satellite_id (PK) | 3-digit satellite id; 100 or above for satellites; below 100 belongs to the licensee family | Looked up by the id entered on screen |
| description | Satellite description | Displayed on screen once the id validates |

### USER_SATELLITE_AUTH (SFRUAL)
| Field (business) | Meaning | Used in |
|---|---|---|
| internal_user_number (PK part) | Which user | Combined key with the satellite id |
| satellite_id (PK part) | Which satellite the user may process | Combined key with the user number |

### TEACHER_PAYROLL_PROCESS_DATES (SGMTRD)
| Field (business) | Meaning | Used in |
|---|---|---|
| year_month (PK) | The month the payroll date applies to | Looked up with the CURRENT year/month |
| payroll_process_date | Date after which satellite monthly processing is blocked | Compared with today's date |

### SATELLITE_PROCESSING_RECORD (SFLPRD)
| Field (business) | Meaning | Used in |
|---|---|---|
| process_year_month (PK part) | The satellite month | Combined key with the satellite id |
| satellite_id (PK part) | The satellite | Combined key with the month |

Presence of a row means "already processed". The program source history
notes that fields were added to SFLPRD in 2005 (history codes 060516 and
200516); their meaning is not used by this module and is not documented
here.

### SATELLITE_ROYALTY_DETAIL_TABLE (SFRDTLL2)
| Field (business) | Meaning | Used in |
|---|---|---|
| status (PK part) | Record state; only status A (active) is looked up | Filter for the existence check |
| year_month (PK part) | The satellite month | Combined key |
| satellite_id (PK part) | The satellite | Combined key |

Presence of an active row means the month has data that can be processed.

### MENU_CONTROL (MENUCTL)
| Field (business) | Meaning |
|---|---|
| menu name / banner fields | Screen header content (record 1) |

### ERROR_MESSAGES (ERR)
| Field (business) | Meaning |
|---|---|
| message number 01 to 17 | Selects one of the 17 catalogue messages |
| message text (60 characters) | Displayed in red on the screen |

---

## 4. Relationship Descriptions

| Relationship | Type | Enforced by | Notes |
|---|---|---|---|
| USER to USER_SATELLITE_AUTH | one to many | program check (CHAIN SFRUAL) | A user may be granted many satellites; no row means no access to that satellite (error 14) |
| SATELLITE_MASTER to USER_SATELLITE_AUTH | one to many | program check | Grants reference satellites; the program does not verify the satellite exists in the master before the grant check (see Business Rules Wiki Quirk Q3) |
| SATELLITE_MASTER to SATELLITE_PROCESSING_RECORD | one to many | program check (CHAIN SFLPRD) | At most one run per satellite month is accepted |
| SATELLITE_MASTER to SATELLITE_ROYALTY_DETAIL_TABLE | one to many | program check (CHAIN SFRDTLL2) | Active rows are the monthly data payload |
| TEACHER_PAYROLL_PROCESS_DATES to SATELLITE_PROCESSING_RECORD | one to many (logical) | program gate (SGMTRD lookup) | Not a database relationship: the current month's payroll date gates every satellite run, regardless of which month is being processed (see Key Design Note KDN-2) |

No database-level foreign keys are evidenced in the staged source; all
relationships above are enforced by the program's CHAIN checks.

---

## 5. Key Design Notes

| ID | Note |
|---|---|
| KDN-1 | SFCMST, SFLPRD, SFRUAL and SFRDTLL2 are shared with the twin module 674 (Process Licensee Monthly Data, SFC707). The satellite id range (100 and above) separates satellite rows from licensee rows in the same files. |
| KDN-2 | The teacher payroll gate uses the CURRENT month's payroll date (the lookup is keyed on the system year/month, not the process year/month). A user processing a historical satellite month is still blocked once the current month's payroll date has passed. |
| KDN-3 | The interactive program is read-only by design: SFC776 performs six data file lookups (MENUCTL, SGMTRD, SFRUAL, SFCMST, SFLPRD, SFRDTLL2) plus message retrieval from ERR, and writes nothing. All writes happen in the batch job SFC777JQ, whose source is not staged. |
| KDN-4 | The once-per-month rule (SFLPRD) is checked only after the run date/time validation has passed and before the data-existence check, so an invalid schedule reports error 2, 3, 4 or 5 before an already-processed month can ever report error 8. |
| KDN-5 | The derived royalty year/month is not stored by this module; it is computed for display and passed as a parameter to the batch job. |

---

## 6. Known Gaps And Migration Notes

| Gap | Impact |
|---|---|
| No DDS source for SFCMST, SFLPRD, SFRUAL, SFRDTLL2, SGMTRD, ERR | Field lists are inferred from program usage; full record layouts unknown |
| SFC777JQ (batch program) not staged in the repository | Which rows the batch creates in SFLPRD or other files, and how Trial vs Actual is recorded, is Unable to determine from source code |
| The work field used for the Nov/Dec royalty year (QYY) is not defined in the staged SFC776.RPG listing | The exact year source for November/December royalty months is Unable to determine from source code (Business Rules Wiki Quirk Q2) |
| MENU16 utility reads menu control code 8228 for the job queue name | The configured job queue is an operator setting, not source data |

---

## 7. Diagram File Index

| Figure | Format | Location |
|---|---|---|
| ERD (this document) | Mermaid erDiagram code block | Section 2, embedded above |

No raster diagram files are produced for this module set; the mermaid block
above is the single source of the ERD and is also embedded verbatim in
section 9A of the Functional Specification.

---

## 8. Version History

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-20 | First issue from staged source |

---

*End of ERD - SFC776 - Process Satellite Monthly Data*

## 10. Validation Rules

All validations run in the interactive program on every screen pass after
Cmd 07; a failure loads the message into the error line (row 20), sets the
affected field highlight/lock indicator, and re-displays the screen. The
field indicators (21 process month, 22 run at date, 23 run at time, 24
processing option, 25 satellite id) are cleared before each display pass
(B-factor/lock byte group 21-28 zeroed after every EXFMT).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Satellite Id blank (zero) | Zero test | "Satellite Id must be entered." (ERR 12) | Satellite Id (25) |
| V2 | Satellite Id below 100 | Numeric compare | "Satellite Id must be =>100." (ERR 15) | Satellite Id (25) |
| V3 | User authorised for the satellite | SFRUAL lookup by internal user number plus satellite id | "You are not authorised to access this Id.Pls check." (ERR 14) | Satellite Id (25) |
| V4 | Satellite exists in the master | SFCMST lookup by satellite id | "Satellite Id not valid Id." (ERR 13) | Satellite Id (25) |
| V5 | Process Yr/Month blank (zero) | Zero test | "Year/Month cannot be blank !" (ERR 01) | Process Yr/Mth (21) |
| V6 | Process Yr/Month forms a real calendar month | First-of-month date built and checked by SGM525 | "Year/Month must be in YYYYMM format." (ERR 06) | Process Yr/Mth (21) |
| V7 | Process Yr/Month within allowed year range | DAT506 on the derived first-of-month date | Utility-provided message | Process Yr/Mth (21) |
| V8 | Process Yr/Month not in the future | Compare with the current year/month | "Item Year/Month must not be for FUTURE month !" (ERR 07) | Process Yr/Mth and Run at Date (21, 22) |
| V9 | Processing Option blank | Blank test | "Please specify processing option !" (ERR 09) | Processing Option (24) |
| V10 | Processing Option not 1 or 2 | Character test | "Please specify 1=Trial processing, 2=Actual Processing." (ERR 10) | Processing Option (24) |
| V11 | Run at Date blank while Run at Time entered | Zero test (schedule path) | "Invalid Run at Date entered." (ERR 02) | Run at Date (22) |
| V12 | Run at Date calendar validity | DAT505 conversion then IDATE (system format) | "Invalid Run at Date entered." (ERR 02) | Run at Date (22) |
| V13 | Run at Date year range | DAT506 | Utility-provided message | Run at Date (22) |
| V14 | Run at Date not before today | Century then date compare with system date (DATCHG-converted) | "Run at Date cannot be before Current Date." (ERR 03) | Run at Date (22) |
| V15 | Run at Time zero with Run at Date present | Zero test | "Run at Time can only be 0 if the Run at Date is blank." (ERR 04) | Run at Time (23) |
| V16 | Run at Time range | 000000 to 235959 test | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V17 | Run at Time minutes component | Whole time value divided by 100, must be 59 or less (observation O8) | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V18 | Run at Time seconds component | Remainder after division by 100, must be 59 or less (observation O8) | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V19 | Same-day Run at Time not in the past | Date equals today and time before system time | "Invalid Run at Time entered." (ERR 05) | Run at Time (23) |
| V20 | Month already processed | SFLPRD lookup by process YM plus satellite id | "Satellite data had already processed, please check !" (ERR 08) | Process Yr/Mth and Run at Date (21, 22) |
| V21 | Monthly data exists | SFRDTLL2 lookup by status A plus process YM plus satellite id | "Satellite Yr/Mth data does not exist.Not allow to process." (ERR 11) | Process Yr/Mth (21) |

The schedule checks (V11 to V19) are skipped entirely when both the Run at
Date and the Run at Time are zero (immediate run path). The payroll gate
(errors 16/17) is not part of the per-pass validation: it is evaluated once
at startup and its screen-loop re-check is unreachable with the staged
display file (observation O5). All seventeen message-table entries are
reachable from active code except the 16/17 re-assertion path.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (RTVUSRPRF, system); internal user number returned by SGM580 (5 0) |
| Menu control record | MENUCTL record chained at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (observation O1) |
| Menu control code 8228 | Read via MENU16; value stored into the 10-char job-queue variable |
| Satellite | Satellite id (numeric 3,0; 100 or above); description from the satellite master SFCMST |
| User-satellite authorisation | SFRUAL row keyed by internal user number plus satellite id |
| Teacher payroll process date | SGMTRD row for the current year/month; the date that gates the module |
| Processing request | Process YM (yyyymm), processing option (1 Trial / 2 Actual), satellite id |
| Derived royalty period | WRYYM (yyyymm), computed by the month-group table (observation O6 for Nov/Dec) |
| Schedule request | Run at date (screen field XXRUND, 8Y 0, pre-filled with today) + run at time (XRUNTM, HHMMSS); the 6-digit schedule date parameter (XRUNDT) pre-filled with today's system date (observation O3) |
| Run outcome | Command key KA = cancel, KG = accept |
| Run log row | SFLPRD row for (process YM, satellite id); presence means "already processed" |
| Monthly data row | SFRDTLL2 row for (status A, process YM, satellite id); presence means "data exists" |
| Processing job | Job SFC777JQ running SFC777JQ on the control-code-8228 job queue, with user number, satellite id, process YM, royalty YM and option as parameters |

## 12. Database Analysis

The interactive program is read-only: every file it touches is opened input
only (F-spec IF E K DISK) and is only chained or read. No file is written or
updated by any staged member of this module.

### 12.1 SFC776FM (display file)

Workstation display file (F-spec E WORKSTN), one record format SCRN1. The
PRINT keyword at file level is unused (no print format, no output
specifications in the staged program).

### 12.2 MENUCTL (menu control file)

Input file, externally described, keyed. CHAIN under the indicator condition
1 with failure indicator 99 (not tested) at program start (observation O1).
The file's same-named CTLCTR (40A) and CTLSCR (78A) fields fill the two
screen control lines via the display file's REFFLD references. Available
(CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS).

### 12.3 SGMTRD (teacher payroll process dates)

Chained once at startup, keyed by the current year/month (CURYM). Field used:
the month's payroll process date (SGMPRD), compared with the system date.
File definition staged (SGMTRD.pf in _SUBPROGRAMS).

### 12.4 SFCMST (satellite master)

Chained by satellite id: once at startup (description for the defaulted
id) and again on every Cmd 07 pass (description plus confirmation of the
satellite id returned to the CLP). Shared with the licensee family (module
674); satellites are ids 100 and above. No DDS in the repository.

### 12.5 SFRUAL (user satellite authorisation)

Chained on every Cmd 07 pass by the KLIST key (INNUMB, WFID). Presence of a
row authorises the user for that satellite. No DDS in the repository.

### 12.6 SFLPRD (satellite processing record)

Chained at tag SKIP on every passing Cmd 07 pass by the KLIST key (YYMM,
WFID). A found record blocks the run (error 08). Source history (060516,
200516) records that fields were added to this file in 2005; they are not
used by the staged program. No DDS in the repository.

### 12.7 SFRDTLL2 (satellite royalty detail table)

Chained on every passing Cmd 07 pass by the KLIST key (STATUS, YYMM, WFID)
with STATUS set to 'A'. A found record proves the month has data; absence
blocks the run (error 11). No DDS in the repository.

### 12.8 ERR (error message file)

E-spec: 17 message entries of 60 characters, numbers 01 to 17, declared at
the end of the program (lines 402-419). Messages are moved into the screen
error field by number (MOVEL ERR,nn ERROR). No DDS in the repository.

### 12.9 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SFC776CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SFC776', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |
  |  CALL SFC776 (&INNBR, &FID, &KEY1, &YYMM, &RYYM, &XRUNDT, &XRUNTM, &OPT)
  v
SFC776 (screen loop)
  |  reads:  SFC776FM (display), MENUCTL (chain at start - O1),
  |          SGMTRD (payroll gate at start), SFRUAL + SFCMST (per accept),
  |          SFLPRD + SFRDTLL2 (per passing accept)
  |  writes: (none)
  |  calls:  DATGET, DAT508, DAT507 (startup)
  |          DAT507, SGM525, DAT506 (month checks)
  |          DAT505, IDATE, DAT506, DATCHG (schedule checks)
  |  returns: &KEY1 = KA (cancel) / KG (accept), &FID (confirmed satellite
  |           id), &YYMM, &RYYM (derived royalty YM), &XRUNDT, &XRUNTM, &OPT
  |
  v
SFC776CL (continued)
  |  &KEY1 = 'KA' -> end (no job, no cleanup)
  |  MENU16 control code 8228 -> job queue name (&JOBQ)
  |  character conversion of &INNBR, &FID, &YYMM, &RYYM, &XRUNDT, &XRUNTM
  |  SBMJOB CMD(CALL PGM(SFC777JQ)
  |           PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT))
  |         JOB(SFC777JQ) JOBQ(&JOBQ)
  |         [SCDDATE/SCDTIME when both schedule values non-zero]
  |  MSGJOBQ ('SFC777JQ')
  |  end
  v
SFC777JQ (batch, not staged) -> monthly satellite processing
   (Teacher Payroll, Royalty, Teacher Teaching Hour, Enrolment count;
   effects Unable to determine from source code)
```

## 14. User Interface Analysis

Screen SFC776FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT, MSGLOC(24), PRINT
attribute unused, ROLLUP(88)/ROLLDOWN(89) defined with no scrollable fields;
control functions CF01/CF07 only; key labels as shown on the help line).
On-screen banner: "Process Satellite Data -" (row 2, reverse image).

Layout:

| Row | Content |
|---|---|
| 1 | Control-centre display field (CTLCTR, 40A, reverse image, col 18), "Date:" (col 65) and the current system date with century (SCDATE, col 71, dd/mm/yyyy, high intensity yellow) |
| 2 | 'SFC776' label (col 2), banner "       Process Satellite Data     - " (reverse image, col 18), "Time:" (col 65) and the current system time (TIME, col 71, yellow) |
| 4 | "Satellite Id.........:" (col 11)  Satellite Id (3-digit numeric, no zero fill, col 34)  Satellite Description (WFDSC, 40A, col 39) |
| 6 | "Process Yr/Mth.......:" (col 11)  Process Yr/Mth (6-digit numeric, Z edit, col 34)  "(yyyymm)" (col 41) |
| 8 | "Royalty Yr/Mth.......:" (col 11)  Royalty Yr/Mth (6-digit numeric output, Z edit, col 34, pink)  "(yyyymm)" (col 41) |
| 10 | "Processing Option....:" (col 11)  Processing Option (1 char, col 34)  "(1=Trial, 2=Actual Processing)" (col 37, red) |
| 12 | "Run At Date.:" (col 11)  Run At Date (8-digit numeric, dd/mm/yyyy, col 25)  "(dd/mm/yyyy)" (col 36) |
| 13 | "Run At Time.:" (col 11)  Run At Time (6-digit numeric, hh:mm:ss, col 25)  "(hh:mm:ss)" (col 36) |
| 15-17 | Blue warning: "Note: Please note that by Submitti-ng this process, you are SUBMITTING Teacher Payroll,Royalty,Teacher Te-aching Hour and Enrolment count process." |
| 18-19 | Pink warning: "This program will produce error li-sting if there is any and processin-g will be stopped. Please refer to y-our listing for more information." |
| 20 | Error message line (ERROR, 60A, red, col 11) |
| 21 | Second control line (CTLSCR, 78A, underlined, col 2) |
| 22 | "Cmd 01 = Return" (col 2, white) / "Cmd 07 = Accept" (col 65, red) |
| 24 | Reserved message area (MSGLOC(24)) |

Fields and indicators:

| Field | Type | Mode | Highlight / lock indicator(s) |
|---|---|---|---|
| Satellite Id (WFID) | 3Y 0 | Input | 25 (reverse video + underline + protected) |
| Process Yr/Mth (YYMM) | 6Y 0 | Input | 21 (reverse video + protected) |
| Processing Option (OPT) | 1A | Input | 24 (reverse video + protected) |
| Run At Date (XXRUND) | 8Y 0 | Input | 22 (reverse video + underline + protected) |
| Run At Time (XRUNTM) | 6Y 0 | Input | 23 (reverse video + underline + protected) |
| Satellite Description (WFDSC) | 40A | Output | row 4 |
| Royalty Yr/Mth (WRYYM) | 6N 0 | Output | row 8 |
| System date (SCDATE) | 8Y 0 | Output | row 1 |
| System time (TIME) | char 6 | Output | row 2 |
| Error line (ERROR) | 60A | Output | row 20, red |
| Control lines (CTLCTR, CTLSCR) | 40A / 78A | Output | reverse image / underlined; populated by the MENUCTL chain (observation O1) |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (command key KA) |
| KG | Cmd 07 Accept | Validate; on success command key KG |

Note on the legends: "Cmd 01" and "Cmd 07" are function keys F1 and F7 in
project convention (observation O12).

## 15. Reports

| Item | Value |
|---|---|
| Report job name | SFC777JQ |
| Report program | SFC777JQ (source not staged) |
| Job queue | From menu control code 8228 (MENU16 lookup) |
| Timing | Immediate (both schedule values zero) or scheduled (SCDDATE/SCDTIME) |
| Input parameters | Internal user number (char 5), satellite id (char 3), process year/month (char 6), royalty year/month (char 6), processing option (char 1) |
| Processing modes | 1 = Trial, 2 = Actual (trial vs actual behaviour is batch-side: Unable to determine from source code) |
| Period | The entered process year/month (single month) |
| Outputs / spool files | Unable to determine from source code (SFC777JQ not staged); the screen warning states that an error listing is produced and processing stops if any error occurs during the run |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SFC776CL) | Inbound | Entry point |

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| SGM580 | SFC776CL | Outbound call | Program access check (type 'SCH', minimum level 1, program 'SFC776') |
| SFC776 | SFC776CL | Outbound call | The interactive selection program |
| MENU16 | SFC776CL | Outbound call | Control code 8228 lookup (job queue name) |
| SFC777JQ | SFC776CL (SBMJOB) | Outbound command | Submits the batch processing job, immediate or scheduled |
| MSGJOBQ | SFC776CL | Outbound call | User notification that job SFC777JQ was submitted |
| DATGET | SFC776 | Outbound call | System date fetch |
| DAT508 | SFC776 | Outbound call | Century-inclusive screen date |
| DAT507 | SFC776 (x2) | Outbound call | Date format conversion (screen date to YMD; month date to DMY) |
| SGM525 | SFC776 | Outbound call | Calendar date validity (month check) |
| DAT506 | SFC776 (x2) | Outbound call | Year-range check (supplies its own message) |
| DAT505 | SFC776 | Outbound call | 8-digit to 6-digit date conversion (schedule) |
| IDATE | SFC776 | Outbound call | Calendar date validity (schedule date) |
| DATCHG | SFC776 | Outbound call | Date conversion to century + YMD (schedule compare) |

### 16.2 Display Files

| Display file | Used by | Purpose |
|---|---|---|
| SFC776FM | SFC776 | The single selection screen (SCRN1); unused PRINT portion |

No printer files are referenced by any staged member of this module (the
batch output, if any, is produced by the non-staged SFC777JQ).

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line (row 20), affected field(s)
  locked, re-display. No message is spooled or logged by the interactive
  program.
- Payroll gate (errors 16/17): evaluated once at startup; the failing
  message is displayed on the initial screen, but the screen-loop
  re-assertion is unreachable with the staged display file (observation
  O5), so the gate does not block a later accept. Flagged as a defect in
  the embedded Business Rules wiki (section 8, Quirk Q10).
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code
  (observation O1).
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user. (MSGJOBQ is a CTLSRC utility; behaviour
  Unable to determine from source code beyond the call.)
- Cancel path: nothing to clean up (no working files, no overrides, no
  scratch data). Accept path: likewise no cleanup.
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: authorization is performed up front via SGM580 with
  PARM('SCH', user id, minimum level 1, 'SFC776', ...) -- the program name
  passed matches this module's interactive program name exactly (no
  variation, unlike modules that pass a different program name). On a
  cancel code other than 'OK' the wrapper ends silently (no message, no
  screen, no job).
- In-program: the interactive program receives the internal user number
  (INNUMB) and uses it for a real per-satellite authorisation check -- the
  SFRUAL lookup (V3) restricts each user to the satellites they are granted.
  This is stronger than sibling listing modules, which pass the user number
  but never use it.
- Data sensitivity: the run triggers financial processes (Teacher Payroll,
  Royalty). Per-satellite restriction is enforced at submission time by the
  SFRUAL check; any further scoping inside the batch run would have to be
  in SFC777JQ, whose source is not staged: Unable to determine from source
  code.
- The processing option (Trial vs Actual) is user-controlled and passed to
  the batch job; whether a Trial run consumes the month (blocking the later
  Actual run via SFLPRD) is batch-side: Unable to determine from source
  code.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Menu"] --> CL["SFC776CL (CL entry)"]
    CL --> S1["RTVUSRPRF (current user id)"]
    CL --> S2["SGM580 (access check: SCH, level 1, SFC776)"]
    CL --> R["SFC776 (interactive RPG)"]
    R --> R1["CHAIN MENUCTL (chain result unused - O1)"]
    R --> R2["INIT: DATGET, DAT508, DAT507, TIME, CHAIN SGMTRD (payroll gate)"]
    R --> R3["VALIDATE: DAT507, SGM525, DAT506 (month); SFRUAL + SFCMST (satellite)"]
    R --> R4["VALIDATE: DAT505, IDATE, DAT506, DATCHG (schedule)"]
    R --> R5["CHAIN SFLPRD (processed log) and SFRDTLL2 (data exists)"]
    CL --> S3["MENU16 (control code 8228 to job queue)"]
    CL --> S4["SBMJOB: SFC777JQ (job SFC777JQ, immediate or scheduled)"]
    CL --> S5["MSGJOBQ (user notification)"]
```

Hierarchy table:

| Level | Program | Called by | Purpose |
|---|---|---|---|
| 0 | SFC776CL | Menu | Entry / orchestration |
| 1 | SGM580 | SFC776CL | Access check |
| 1 | SFC776 | SFC776CL | Selection screen |
| 1 | MENU16 | SFC776CL | Control code 8228 lookup |
| 1 | SFC777JQ | SFC776CL (SBMJOB, job) | Batch monthly processing (not staged) |
| 1 | MSGJOBQ | SFC776CL | Job-queued notification |
| 2 | DATGET | SFC776 | System date |
| 2 | DAT508 | SFC776 | Century-inclusive screen date |
| 2 | DAT507 (x2) | SFC776 | Date format conversion |
| 2 | SGM525 | SFC776 | Calendar date validity |
| 2 | DAT506 (x2) | SFC776 | Year-range check |
| 2 | DAT505 | SFC776 | 8-digit to 6-digit date |
| 2 | IDATE | SFC776 | Calendar date validity |
| 2 | DATCHG | SFC776 | Date conversion for compare |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu (invocation)"] --> CL["SFC776CL (CL wrapper)"]
    CL --> R["SFC776 (interactive RPG)"]
    CL --> U1["SGM580 (access check)"]
    CL --> U2["MENU16 (control code 8228)"]
    CL --> U3["MSGJOBQ (notification)"]
    CL --> J["SBMJOB: SFC777JQ (batch processing, not staged)"]
    R --> F1["SFC776FM (display screen)"]
    R --> F2["MENUCTL (control record)"]
    R --> F3["SGMTRD (payroll gate)"]
    R --> F4["SFCMST + SFRUAL (satellite validity and authorisation)"]
    R --> F5["SFLPRD + SFRDTLL2 (processed log and data existence)"]
    R --> F6["ERR (17 message texts)"]
    R --> U4["Date utilities: DATGET, DAT505, DAT506, DAT507, DAT508, DATCHG, IDATE, SGM525"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SFC776FM) with two processed key
  commands (Cmd 01 Return, Cmd 07 Accept) and a red error line; file-level
  MSGLOC(24) and ROLLUP/ROLLDOWN with no observable effect.
- Application logic: a validated screen loop (SFC776) that converts user
  input into a normalized run request (satellite id, process year/month,
  derived royalty year/month, schedule date/time, option, outcome key). The
  program is strictly read-only.
- Orchestration: the CL wrapper owns the access gate (SGM580), job queue
  resolution (control code 8228 via MENU16), job submission (immediate or
  scheduled), and the user notification (MSGJOBQ).
- Batch: the monthly processing is performed asynchronously by SFC777JQ in
  job SFC777JQ (not staged).
- Lookup services: shared date utilities provide the screen header
  date/time and all date validation; MENUCTL provides the screen control
  lines; SFRUAL provides per-satellite authorisation.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.9 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single linear screen loop (419 staged lines,
  92 of them with a '*' in column 7, i.e. full-line or inline comments)
  with four validation groups (satellite, month, option, schedule) plus two
  file-existence checks and two exit keys. No subroutines, no
  working-storage file I/O. Complexity is moderate.
- The CL wrapper is the standard SFC submission pattern (SGM580 gate,
  MENU16 control code 8228, SBMJOB immediate/scheduled, MSGJOBQ).

### 23.2 Notable Patterns

- O1 (MENUCTL chain populates the screen control lines): the menu-control
  file is chained under the indicator condition 1 with failure indicator
  99 (not tested) at start. The display file's CTLCTR and CTLSCR fields
  carry REFFLD references to MENUCTL, so the chained record's same-named
  fields fill the two screen control lines; no other field of the chained
  record is referenced.
- O2 (screen Run At Date pre-filled with today): at program start the screen
  Run At Date field (XXRUND) is set from the screen date (today) and the
  Run At Time field is zeroed. Consequence: pressing Accept without editing
  the date/time fails the "time required when date present" check (message
  04); the user must clear the date to run immediately, or enter both a
  date and a future time to schedule. Reported as found.
- O3 (6-digit schedule date parameter pre-filled with today): the XRUNDT
  output parameter is initialized to today's system date (QDATE) at start
  and is replaced by the DAT505 conversion only when a schedule date is
  entered and validated. The CLP schedules the job only when BOTH &XRUNDT
  and &XRUNTM are non-zero, so the no-date path (time zero) still results in
  an immediate submission. The XRUNDT value is not passed to the job
  (observation O9). Recorded as found.
- O4 (staged F-spec format label): the staged F-spec line for the display
  file reads (after the sequence area) "F SFC776FM CF E WORKSTN" with the
  format character in the 6th staged column (the staged file is shifted one
  column; observation O11). The characters 'CF' sit in the format name
  position. The staged display file defines only format SCRN1 and the
  program uses EXFMT SCRN1; the role of the 'CF' label is not explained by
  the staged source. The twin member SFC707.RPG shows the identical
  pattern.
- O5 (payroll gate re-assertion is unreachable -- defect): at startup the
  payroll gate sets indicators 19/20 (numeric 1) and displays the error on
  the initial screen. In the screen loop the program tests the B-factor
  bytes 19 and 20 for the character value '1' (*IN19/*IN20 IFEQ '1').
  SETON 19/20 writes the numeric 1, not the character '1', and the staged
  SFC776FM associates its fields with indicators 21 to 25 only -- no field
  is associated with indicator 19 or 20, so B-factor bytes 19/20 can never
  become '1'. The re-assertion therefore never fires: once the screen has
  loaded, a user who completes the other fields can submit the batch job
  even when the teacher payroll process date of the current month has
  passed. If the live display file differs from the staged one, the
  behaviour would differ; based on the staged source this is a defect.
- O6 (royalty year for Nov/Dec uses a work field not defined in the staged
  listing): the 11/12 branch of the royalty computation copies work field
  QYY, adds 1 to it in place (destroying the original), and combines the
  result with month 01 into the royalty year/month. QYY is referenced but
  its definition is not present in the staged I-spec. If QYY carries the
  current system year, processing a historical November or December month
  yields a royalty month in the year after the system year rather than the
  year after the processed month. Unable to determine from source code;
  flagged for verification. The other month groups (01/04/07/10 same month;
  02/05/08 plus two; 03/06/09 plus one) are unambiguous.
- O7 (authorisation before existence): the SFRUAL lookup (error 14) runs
  before the SFCMST lookup (error 13), so an unknown satellite id that the
  user is also not authorised for reports "not authorised" rather than "not
  valid". Recorded as written.
- O8 (run-at-time component tests): the "minutes" test divides the whole
  HHMMSS value by 100 (the field is left with the remainder) and compares to
  59; the "seconds" test compares that remainder to 59. As written, a
  well-formed hh:mm:ss value always passes these two component tests, and
  the effective constraint is the 0 to 235959 range test plus the same-day
  not-in-the-past test. The same idiom appears in sibling modules. Recorded
  exactly as the source reads.
- O9 (schedule values not passed to the job): the CLP takes &XRUNDT/&XRUNTM
  back from the RPG and uses them only for the SBMJOB SCDDATE/SCDTIME
  decision; the job parameter list is &INNBRC, &FIDC, &YYMMC, &RYYMC, &OPT
  only. The royalty year/month (&RYYMC) is new in this module versus the
  twin (source history 060317).
- O10 (unused SGM580 return values): SGM580 returns &STRNUM (structure
  number) and &SPELVL (special level) to the CLP; neither is used anywhere
  in the staged CLP.
- O11 (staged file column shift): the staged SFC776.RPG reads as if one
  leading column was dropped relative to standard fixed format: the format
  character (C/F/E/H/I) sits in the 6th staged column and the first
  operation/comment column in the 7th. All logic in this document was
  traced on the staged text as it reads; in the true fixed format the line
  meanings are unchanged. Lines with a mark in columns 1-6 (dates such as
  060317, 160617, 180815, or '|') and a blank 7th column are ACTIVE code,
  not comments (92 lines carry a '*' in column 7; 0 lines carry a '-' in
  column 7).
- O12 (screen legend wording and message typos): the DDS legends read "Cmd
  01 = Return" and "Cmd 07 = Accept" (function keys F1/F7 in project
  convention; the RPG tests the KA return factor and the *KG accept
  factor). Error message 17 contains the typo "procss", message 08 reads
  "had already processed", message 11 has no space after the period, and
  message 15 uses "=>100"; all are quoted verbatim in the catalogue.

### 23.3 Missing Documentation

- SFC777JQ: no staged source; what the batch computes, writes, and spools is
  undocumented (Unable to determine from source code).
- SFCMST, SFLPRD, SFRUAL, SFRDTLL2, ERR: no DDS source in the repository;
  field lists are inferred from program usage.
- SGMTRD, MENUCTL, OPTIONS: file definitions staged (MENUCTL.pf, SGMTRD.pf
  in _SUBPROGRAMS; OPTIONS not staged -- its 8228 row layout is inferred
  from the MENU16 call).
- Work fields of SFC776.RPG (QDATE, SCDATE, CURDTE, CURYM, CURDY, PDAY,
  ZMM, QYY, XCENT, XDATE, and related): referenced by the C-spec but not
  defined in the staged I-spec; storage layout undocumented (see section
  2.2).

### 23.4 Commented-out / removed code

None. Column-7 audit of the staged SFC776.RPG: 0 lines have '-' in column 7
(no commented-out code); 92 lines have '*' in column 7, all of which are
documentation (program header, spec dividers, inline C* comments) and the
17-entry error message table at lines 402-419. Sequence-area marks in
columns 1-6 (the 060317/160617/180815/18085C/06037C dates and the '|'
markers) sit on active code lines and do not comment anything out
(observation O11). The CLP uses /* */ block comments and /**** divider
lines only.

## Appendix A: Dependency Inventory

Availability marks follow the classification used across this repository:
"Available" means the source is present in this repository; "Available
(CTLSRC)" means the object lives in BIBASSRC/CTLSRC and is treated as
always available; "Not found" means it was searched for and is absent.

### A.1 Programs

| Dependency | Called by | Purpose | Availability | Source seen in this repository |
|---|---|---|---|---|
| SGM580 | SFC776CL | Common security check; supplies the internal user number and the return code | Available | _SUBPROGRAMS\SGM580.rpg |
| SFC776 | SFC776CL | The panel program itself | Available | This module |
| SFC776FM | SFC776 | Display file for the panel | Available | This module |
| MENU16 | SFC776CL | Translate a menu control code into a job queue name | Available (CTLSRC) | SST930_Print_Student_IU_Transaction\MENU16.rpg |
| MSGJOBQ | SFC776CL | Show the standard "job queued" message | Available (CTLSRC) | Known-available CTLSRC utility |
| SFC777JQ | Submitted by SFC776CL | The batch program that performs the satellite monthly processing | Not found | Absent from the repository |
| DATGET | SFC776 | Return the system date | Available | _SUBPROGRAMS\DATGET.clp |
| DAT508 | SFC776 | Attach the century to a date | Available | _SUBPROGRAMS\DAT508.rpg |
| DAT507 | SFC776 (x2) | Reformat a date between formats | Available (CTLSRC) | _SUBPROGRAMS\DAT507.rpg |
| DAT505 | SFC776 | Expand or contract a date between six and eight digits | Available | _SUBPROGRAMS\DAT505.rpg |
| IDATE | SFC776 | Validate a date | Available | _SUBPROGRAMS\IDATE.rpg |
| DAT506 | SFC776 (x2) | Validate the year of a date and return explanatory text | Available | _SUBPROGRAMS\DAT506.rpg |
| DATCHG | SFC776 | Convert a date between internal formats | Available | _SUBPROGRAMS\DATCHG.rpg |
| SGM525 | SFC776 | Validate a date format | Available | _SUBPROGRAMS\SGM525.rpg |

### A.2 Files

| File | Used by | Purpose | Availability | Definition source |
|---|---|---|---|---|
| MENUCTL | SFC776, and every panel in the system | Menu and banner captions | Available | _SUBPROGRAMS\MENUCTL.pf |
| OPTIONS | MENU16 | Menu control code to job queue mapping | Not found | Field list inferred from MENU16 |
| SGMTRD | SFC776 | Teacher payroll process days per month | Available | _SUBPROGRAMS\SGMTRD.pf |
| SFCMST | SFC776 | Satellite (and licensee) master | Not found | No DDS in the repository |
| SFRUAL | SFC776 | User to satellite authorisation | Not found | No DDS in the repository |
| SFLPRD | SFC776 | Satellite month processed log | Not found | No DDS in the repository |
| SFRDTLL2 | SFC776 | Satellite royalty detail table | Not found | No DDS in the repository |
| ERR | SFC776 | 17 screen error messages (60 chars) | Not found | Message texts in the staged RPG (lines 402-419); no DDS |

### A.3 Missing dependencies and their consequence

| Missing item | Consequence for this specification |
|---|---|
| SFC777JQ | The actual monthly processing cannot be documented. What trial mode does differently, what the error listing contains, where it is spooled, which files are updated, and whether the run is commit controlled are all unknown |
| SFCMST | The satellite master attributes, its key length and its other fields are unknown |
| SFRUAL | Whether the authorisation file carries levels, effective dates or expiry is unknown |
| SFLPRD | What the processed log stores beyond its key, for example who ran it and when, is unknown |
| SFRDTLL2 | The composition of the monthly satellite detail is unknown, so the data this run consumes cannot be described |
| ERR | The physical layout of the message file is unknown; only the 17 staged texts are known |
| OPTIONS | Which physical job queue control code 8228 resolves to is unknown |

---

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SFC776CL.CLP | 84 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776CL.CLP |
| SFC776.RPG | 419 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776.RPG |
| SFC776FM.DSPF | 107 | 01_SOURCE_FILE\SFC776CL_Process_Satellite_Monthly_Data\SFC776FM.DSPF |

The three listings below are the complete staged copies of the members that
make up this function. Two changes have been made and nothing else: a line
number gutter has been added so that the line references used throughout
this specification can be checked, and non-printable bytes (values above
127) in the sequence-number and comment areas have been replaced with '?'
so that this document remains pure ASCII. The staged source bytes on disk
are unchanged.

### B.2 SFC776CL.CLP - CL wrapper

```text
    1 | /*===================================================================*/
    2 |              PGM
    3 | 
    4 |              DCL        VAR(&FID) TYPE(*DEC) LEN(3 0)
    5 |              DCL        VAR(&FIDC) TYPE(*CHAR) LEN(3)
    6 | 
    7 |              DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
    8 |              DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
    9 |              DCL        VAR(&INNBRC) TYPE(*CHAR) LEN(5)
   10 |              DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
   11 |              DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
   12 |              DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
   13 |              DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC776')
   14 |              DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
   15 |              DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
   16 |              DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
   17 |              DCL        VAR(&YYMM) TYPE(*DEC) LEN(6 0)
   18 |              DCL        VAR(&YYMMC) TYPE(*CHAR) LEN(6)
   19 |              DCL        VAR(&RYYM) TYPE(*DEC) LEN(6 0)
   20 |              DCL        VAR(&RYYMC) TYPE(*CHAR) LEN(6)
   21 |              DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
   22 | 
   23 |              DCL        VAR(&OPT) TYPE(*CHAR) LEN(1)
   24 | 
   25 |              DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
   26 |              DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
   27 |              DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
   28 |              DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
   29 |              DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
   30 |              DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)
   31 | 
   32 |              DCL        VAR(&XRUNDT) TYPE(*DEC) LEN(6 0)
   33 |              DCL        VAR(&XRUNTM) TYPE(*DEC) LEN(6 0)
   34 |              DCL        VAR(&XSCHDT) TYPE(*CHAR) LEN(6)
   35 |              DCL        VAR(&XSCHTM) TYPE(*CHAR) LEN(6)
   36 | 
   37 | 
   38 | /*===================================================================*/
   39 | /*  Retrieve School User ID                                          */
   40 | /*===================================================================*/
   41 |              RTVUSRPRF  RTNUSRPRF(&ASUSR)
   42 |              CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
   43 |                           &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
   44 |              IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
   45 | /*                                                                   */
   46 | /*===================================================================*/
   47 | /*   Call initial program                                            */
   48 | /*===================================================================*/
   49 |              CALL       PGM(SFC776) PARM(&INNBR &FID &KEY1 &YYMM +
   50 |                         &RYYM  &XRUNDT &XRUNTM &OPT)
   51 | 
   52 |              IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
   53 |       /*************************************************************/
   54 |       /****  Get Option Value to determine the Name of the JOBQ ****/
   55 |       /*************************************************************/
   56 |              CHGVAR     VAR(&CTLQS) VALUE(8228)
   57 | 
   58 |              CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
   59 |                           &CTLQNV &CTLQED &CTLQAL)
   60 | 
   61 |              CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)
   62 | 
   63 |              CHGVAR     VAR(&INNBRC) VALUE(&INNBR)
   64 |              CHGVAR     VAR(&FIDC) VALUE(&FID)
   65 |              CHGVAR     VAR(&YYMMC) VALUE(&YYMM)
   66 |              CHGVAR     VAR(&RYYMC) VALUE(&RYYM)
   67 |              CHGVAR     VAR(&XSCHDT) VALUE(&XRUNDT)
   68 |              CHGVAR     VAR(&XSCHTM) VALUE(&XRUNTM)
   69 | 
   70 |              /** to submit job as batch job **/
   71 | 
   72 |              IF         COND(&XRUNDT *NE 0 *AND &XRUNTM *NE 0) +
   73 |                           THEN(SBMJOB CMD(CALL PGM(SFC777JQ) +
   74 |                           PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT)) +
   75 |                           JOB(SFC777JQ) JOBQ(&JOBQ) +
   76 |                           SCDDATE(&XSCHDT) SCDTIME(&XSCHTM))
   77 | 
   78 |              ELSE       CMD(SBMJOB CMD(CALL PGM(SFC777JQ) +
   79 |                           PARM(&INNBRC &FIDC &YYMMC &RYYMC &OPT)) +
   80 |                           JOB(SFC777JQ) JOBQ(&JOBQ))
   81 | 
   82 |              CALL       PGM(MSGJOBQ) PARM('SFC777JQ')
   83 | 
   84 |  END:        ENDPGM
```

### B.3 SFC776.RPG - interactive program

```text
    1 |     ?H****************************************************************
    2 |     ?H* Program Name : SFC776                                        *
    3 |     ?H* Written By   : Janice Tay                                    *
    4 |     ?H* Written Date : 28 Apr 2015                                   *
    5 |     ?H* Description  : Process Monthly Satellite Data                *
    6 |     ?H* 060516          Add fields in SFLPRD                          *
    7 |     ?H*--------------------------------------------------------------*
    8 |     ?H* Date     Name    Description                                 *
    9 |     ?H* 180815   TAYLH   Allow to input Satellite Id                 *
   10 |     ?H* 200516   TAYLH   Add fields in SFLPRD                        *
   11 |     ?H* 060317   TAYLH   Add parameter Royalty YM - WRYYM            *
   12 |     ?H* 160617   TAYLH   Chk teacher payroll proc date > run date    *
   13 |     ?H*--------------------------------------------------------------*
   14 |      FSFC776FMCF  E                    WORKSTN
   15 |      FMENUCTL IF  E                    DISK
   16 | 16067FSGMTRD  IF  E           K        DISK
   17 |      FSFCMST  IF  E           K        DISK
   18 |      FSFLPRD  IF  E           K        DISK
   19 | 18085FSFRUAL  IF  E           K        DISK
   20 |      FSFRDTLL2IF  E           K        DISK
   21 |     ?F****************************************************************
   22 |      E                    ERR     1  20 60               ERROR MESSAGE
   23 |     ?E****************************************************************
   24 |      I           SDS
   25 |      I                                      244 253 QJOBN                 System
   26 |      I                                      254 263 QUSER                 System
   27 |     ?I***** Input Specification ***************************************
   28 |     ?I** DATE - YYYYMMDD
   29 |      I            DS
   30 |      I                                        1   80TEMDAT
   31 |      I                                        1   60TEMMM
   32 |      I                                        7   80TEMDD
   33 |     ?I** DATE - YYYYMM
   34 |      I            DS
   35 |      I                                        1   60TYM
   36 |      I                                        1   40TYY
   37 |      I                                        5   60TMM
   38 |      I*=====================================================================
   39 |      C           *ENTRY    PLIST
   40 |      C                     PARM           INNUMB  50
   41 |      C                     PARM           FID     30
   42 |      C                     PARM           CMDKEY  2
   43 |      C                     PARM           YYMM    60
   44 | 06037C                     PARM           WRYYM   60
   45 |      C                     PARM           XRUNDT
   46 |      C                     PARM           XRUNTM
   47 |      C                     PARM           OPT     1
   48 |      C*
   49 |      C           KUAL1     KLIST
   50 |      C                     KFLD           INNUMB
   51 |      C                     KFLD           WFID
   52 |      C*
   53 |      C           1         CHAINMENUCTL              99
   54 |      C*
   55 |      C                     MOVEL*BLANKS   XGFNAM 40
   56 |      C                     MOVELCTLNAM    XGFNAM
   57 |      C*
   58 |     ?C* Get the screen system date with the century inclusive
   59 |     ?C*
   60 |      C                     CALL 'DATGET'
   61 |      C                     PARM 0         QDATE   60       system date
   62 |     ?C*
   63 |      C                     Z-ADD0         XCENT   10       system cent
   64 |      C                     Z-ADD0         XDATE   60       system date
   65 |      C                     CALL 'DAT508'
   66 |      C                     PARM           SCDATE           With Century
   67 |      C                     TIME           TTIME   60
   68 |      C*
   69 |      C                     CALL 'DAT507'
   70 |      C                     PARM SCDATE    INDATE  80
   71 |      C                     PARM 'DMY'     INFORM  3
   72 |      C                     PARM 'YMD'     OTFORM  3
   73 |      C                     PARM           OTDATE  80
   74 |      C                     Z-ADDOTDATE    CURDTE  80       System Date
   75 |      C*
   76 |      C                     MOVELCURDTE    CURYM   60
   77 | 16067C                     Z-ADDCURYM     YYMM
   78 | 16067C                     Z-ADD0         CURDY   20
   79 |   |  C                     MOVE CURDTE    CURDY
   80 |   |  C*
   81 |   |  C*To Retrieve Processing Date from SGMTRD
   82 |   |  C*
   83 |   |  C                     SETOF                     1921
   84 |   |  C           CURYM     CHAINSGMTRD               87
   85 |   |  C  N87                Z-ADDSGMPRD    PDAY    20
   86 |   |  C   87                DO
   87 |   |  C                     SETON                     1921
   88 |   |  C                     MOVELERR,16    ERROR
   89 |   |  C                     GOTO START
   90 |   |  C                     ENDDO
   91 |   |  C*
   92 |   |  C                     SETOF                     2021
   93 |   |  C           CURDY     IFGE PDAY
   94 |   |  C                     SETON                     2021
   95 |   |  C                     MOVELERR,17    ERROR
   96 |   |  C                     GOTO START
   97 | 16067C                     ENDIF
   98 |      C*
   99 |      C                     Z-ADDSCDATE    XXRUND           run at date
  100 |      C                     Z-ADD0         XRUNTM           run at time
  101 |      C                     Z-ADDQDATE     XRUNDT  60       run at date
  102 |      C*
  103 |      C                     Z-ADDFID       WFID
  104 |      C                     MOVEL*BLANK    WFDSC
  105 |      C           WFID      CHAINSFCMST               98
  106 |      C  N98                MOVELSFFRDS    WFDSC
  107 |  ?   C*
  108 |     ?C           START     TAG
  109 |      C                     EXFMTSCRN1
  110 |      C                     MOVEA'0000000' *IN,21
  111 |      C                     MOVEL*BLANKS   ERROR
  112 |     ?C*
  113 |     ?C*  Cmd 01 = Return
  114 |      C   KA                DO
  115 |      C                     MOVE 'KA'      CMDKEY
  116 |      C                     GOTO END
  117 |      C                     ENDDO                           KA
  118 | 16067C*
  119 |   | ?C* Teacher payroll process date rec not found,
  120 |   |  C           *IN19     IFEQ '1'
  121 |   |  C                     SETON                     21
  122 |   |  C                     MOVELERR,16    ERROR
  123 |   |  C                     GOTO START
  124 |   |  C                     ENDIF
  125 |   |  C*
  126 |   | ?C* Teacher payroll process date <= system date,
  127 |   |  C           *IN20     IFEQ '1'
  128 |   |  C                     SETON                     21
  129 |   |  C                     MOVELERR,17    ERROR
  130 |   |  C                     GOTO START
  131 | 16067C                     ENDIF
  132 |      C*
  133 |     ?C* Validate Satellite Id
  134 | 18085C           WFID      IFEQ 0
  135 |   |  C                     MOVELERR,12    ERROR
  136 |   |  C                     SETON                     25
  137 |   |  C                     GOTO START
  138 | 18085C                     ELSE
  139 | 06037C           WFID      IFLT 100
  140 |   |  C                     MOVELERR,15    ERROR
  141 |   |  C                     SETON                     25
  142 |   |  C                     GOTO START
  143 | 06037C                     ENDIF
  144 | 18085C           KUAL1     CHAINSFRUAL               98
  145 |   |  C   98                DO
  146 |   |  C                     MOVELERR,14    ERROR
  147 |   |  C                     SETON                     25
  148 |   |  C                     GOTO START
  149 |   |  C                     ENDDO
  150 |   |  C           WFID      CHAINSFCMST               98
  151 |   |  C  N98                MOVELSFFRDS    WFDSC
  152 |   |  C  N98                Z-ADDWFID      FID
  153 |   |  C   98                DO
  154 |   |  C                     MOVEL*BLANK    WFDSC
  155 |   |  C                     MOVELERR,13    ERROR
  156 |   |  C                     SETON                     25
  157 |   |  C                     GOTO START
  158 |   |  C                     ENDDO
  159 | 18085C                     ENDIF
  160 |     ?C*
  161 |     ?C* Validate Process Yr/Mth
  162 |      C           YYMM      IFEQ *ZERO
  163 |      C                     MOVELERR,1     ERROR
  164 |      C                     SETON                     21
  165 |      C                     GOTO START
  166 |      C                     ELSE
  167 |      C                     Z-ADD0         TEMDAT
  168 |      C                     Z-ADD0         TEMMM
  169 |      C                     Z-ADD0         TEMDD
  170 |      C                     Z-ADDYYMM      TEMMM
  171 |      C                     Z-ADD01        TEMDD
  172 |      C                     Z-ADDTEMDAT    XYYMM   80        YMD
  173 |      C                     Z-ADD0         ZYYMM   80        DMY
  174 |      C                     CALL 'DAT507'
  175 |      C                     PARM XYYMM     INDATE  80
  176 |      C                     PARM 'YMD'     INFORM  3
  177 |      C                     PARM 'DMY'     OTFORM  3
  178 |      C           ZYYMM     PARM           OTDATE  80        DMY
  179 |      C*
  180 |     ?C*  In valid DDMMYYYY format
  181 |      C                     MOVEL*BLANKS   ERRFDT
  182 |      C                     CALL 'SGM525'
  183 |      C                     PARM ZYYMM     INDATE  80       DMY
  184 |      C                     PARM           ERRFDT  1
  185 |      C           ERRFDT    IFEQ 'Y'
  186 |      C                     MOVELERR,6     ERROR
  187 |      C                     SETON                     21
  188 |      C                     GOTO START
  189 |      C                     ENDIF
  190 |     ?C*  in valid year range
  191 |      C                     MOVEL*BLANKS   ERRFDT
  192 |      C                     CALL 'DAT506'
  193 |      C                     PARM ZYYMM     INDATE  80       DMY
  194 |      C                     PARM           ERRFDT  1
  195 |      C                     PARM           ERROR
  196 |      C           ERRFDT    IFEQ 'Y'
  197 |      C                     SETON                     21
  198 |      C                     GOTO START
  199 |      C                     ENDIF
  200 |      C                     ENDIF                           WFRMTH<>0
  201 |     ?C*
  202 |     ?C* Validate Item Yr/Mth > Current YM
  203 |      C           YYMM      IFGT CURYM
  204 |      C                     MOVELERR,7     ERROR
  205 |      C                     SETON                     2122
  206 |      C                     GOTO START
  207 |      C                     ENDIF
  208 |     ?C*
  209 | 06037C                     Z-ADD0         TYM
  210 |   |  C                     Z-ADD0         TYY
  211 | 06037C                     Z-ADD0         TMM
  212 |     ?C* Compute  Royalty Yr/Mth
  213 | 06037C           YYMM      IFNE *ZERO
  214 |   |  C                     Z-ADDYYMM      TYM
  215 |   |  C                     Z-ADDTMM       ZMM     20
  216 |   |  C           ZMM       IFEQ 01
  217 |   |  C           ZMM       OREQ 04
  218 |   |  C           ZMM       OREQ 07
  219 |   |  C           ZMM       OREQ 10
  220 |   |  C                     Z-ADDYYMM      WRYYM
  221 |   |  C                     ENDIF
  222 |   |  C*
  223 |   |  C           ZMM       IFEQ 02
  224 |   |  C           ZMM       OREQ 05
  225 |   |  C           ZMM       OREQ 08
  226 |   |  C           YYMM      ADD  2         WRYYM
  227 |   |  C                     ENDIF
  228 |   |  C*
  229 |   |  C           ZMM       IFEQ 03
  230 |   |  C           ZMM       OREQ 06
  231 |   |  C           ZMM       OREQ 09
  232 |   |  C           YYMM      ADD  1         WRYYM
  233 |   |  C                     ENDIF
  234 |   |  C*
  235 |   |  C           ZMM       IFEQ 11
  236 |   |  C           ZMM       OREQ 12
  237 |   |  C                     Z-ADDTYY       QYY     40
  238 |   |  C                     ADD  1         QYY
  239 |   |  C                     Z-ADDQYY       TYY
  240 |   |  C                     Z-ADD01        TMM
  241 |   |  C                     Z-ADDTYM       WRYYM
  242 |   |  C                     ENDIF
  243 | 06037C                     ENDIF
  244 |      C*
  245 |      C           OPT       IFEQ *BLANK
  246 |      C                     MOVELERR,9     ERROR
  247 |      C                     SETON                     24
  248 |      C                     GOTO START
  249 |      C                     ENDIF
  250 |      C*
  251 |      C           OPT       IFNE '1'
  252 |      C           OPT       ANDNE'2'
  253 |      C                     MOVELERR,10    ERROR
  254 |      C                     SETON                     24
  255 |      C                     GOTO START
  256 |      C                     ENDIF
  257 |     ?C*
  258 |     ?C** to skip validation if run at date & time are zero
  259 |     ?C*
  260 |      C           XXRUND    IFEQ 0
  261 |      C           XRUNTM    ANDEQ0
  262 |      C                     GOTO SKIP
  263 |      C                     ENDIF                           xxrund=0
  264 |     ?C*
  265 |     ?C** to validate run at date
  266 |     ?C*
  267 |      C           XXRUND    IFEQ 0
  268 |      C                     SETON                     22
  269 |      C                     MOVELERR,2     ERROR
  270 |      C                     GOTO START
  271 |      C                     ELSE                            xxrund<>0
  272 |     ?C*
  273 |      C                     Z-ADD0         XRUNCN  10       run at cent
  274 |      C                     Z-ADD0         XRUNDT  60       run at date
  275 |      C                     CALL 'DAT505'
  276 |      C                     PARM 0         XRUNCN           run at cent
  277 |      C                     PARM 0         XRUNDT           run at date
  278 |      C                     PARM           XXRUND           run at date
  279 |     ?C*
  280 |      C                     CALL 'IDATE'
  281 |      C                     PARM           XRUNDT           run at date
  282 |      C                     PARM *BLANK    ERRYN   1        error y/n?
  283 |      C                     PARM 'SYS'     XNFORM           in format
  284 |      C           ERRYN     IFEQ 'Y'
  285 |      C                     SETON                     22
  286 |      C                     MOVELERR,2     ERROR
  287 |      C                     GOTO START
  288 |      C                     ENDIF                           erryn='y'
  289 |      C                     ENDIF                           xxrund=0
  290 |     ?C*
  291 |     ?C** to validate run at date year
  292 |     ?C*
  293 |      C                     CALL 'DAT506'
  294 |      C                     PARM           XXRUND           run at date
  295 |      C                     PARM *BLANK    XERROR  1        error y/n?
  296 |      C                     PARM *BLANK    ERRMSG 34        error msg
  297 |      C           XERROR    IFEQ 'Y'
  298 |      C                     MOVELERRMSG    ERROR
  299 |      C                     SETON                     22
  300 |      C                     GOTO START
  301 |      C                     ENDIF                           xerror='y'
  302 |     ?C*
  303 |      C                     Z-ADD0         SCHCEN  10       run at cent
  304 |      C                     Z-ADD0         SCHDAT  60       run at date
  305 |      C                     CALL 'DATCHG'
  306 |      C                     PARM XRUNDT    XNDATE  60       in date
  307 |      C                     PARM 'SYS'     XNFORM  3        in format
  308 |      C                     PARM 'YMD'     OTFORX  3        out format
  309 |      C           SCHDAT    PARM 0         OTDATX  60       out date
  310 |      C           SCHCEN    PARM 0         OTCENT  10       out century
  311 |     ?C*
  312 |     ?C** to validate run at date <= current date
  313 |     ?C*
  314 |      C           SCHCEN    IFLT XCENT
  315 |      C                     SETON                     22
  316 |      C                     MOVELERR,3     ERROR
  317 |      C                     GOTO START
  318 |      C                     ENDIF                           schcen<xcent
  319 |     ?C*
  320 |      C           SCHCEN    IFEQ XCENT
  321 |      C           SCHDAT    ANDLTXDATE
  322 |      C                     SETON                     22
  323 |      C                     MOVELERR,3     ERROR
  324 |      C                     GOTO START
  325 |      C                     ENDIF                           schcen=xcent
  326 |     ?C*
  327 |     ?C** to validate run at time
  328 |     ?C*
  329 |      C           XRUNTM    IFEQ 0
  330 |      C                     SETON                     23
  331 |      C                     MOVELERR,4     ERROR
  332 |      C                     GOTO START
  333 |      C                     ENDIF                           xruntm=0
  334 |     ?C*
  335 |      C           XRUNTM    IFLT 0
  336 |      C           XRUNTM    ORGT 235959
  337 |      C                     SETON                     23
  338 |      C                     MOVELERR,5     ERROR
  339 |      C                     GOTO START
  340 |      C                     ENDIF                           xruntm<0
  341 |     ?C*
  342 |      C           XRUNTM    DIV  100       XMINUT  20       minutes
  343 |      C                     Z-ADDXRUNTM    XSECND  20       seconds
  344 |     ?C*
  345 |      C           XMINUT    IFGT 59
  346 |      C                     SETON                     23
  347 |      C                     MOVELERR,5     ERROR
  348 |      C                     GOTO START
  349 |      C                     ENDIF                           xminut>59
  350 |     ?C*
  351 |      C           XSECND    IFGT 59
  352 |      C                     SETON                     23
  353 |      C                     MOVELERR,5     ERROR
  354 |      C                     GOTO START
  355 |      C                     ENDIF                           xsecnd>59
  356 |     ?C*
  357 |      C                     TIME           QTIME   60       system time
  358 |      C           SCHCEN    IFEQ XCENT
  359 |      C           SCHDAT    ANDEQXDATE
  360 |      C           XRUNTM    ANDLTQTIME
  361 |      C                     SETON                     23
  362 |      C                     MOVELERR,5     ERROR
  363 |      C                     GOTO START
  364 |      C                     ENDIF                           schcen=xcent
  365 |      C*
  366 |     ?C           SKIP      TAG
  367 |      C*
  368 |      C           KPRDL1    KLIST
  369 |      C                     KFLD           YYMM
  370 |      C                     KFLD           WFID
  371 |      C*
  372 |      C                     SETOF                     12
  373 |      C           KPRDL1    CHAINSFLPRD               98
  374 |      C*
  375 |      C* If payroll details found
  376 |      C  N98                DO
  377 |      C                     MOVELERR,8     ERROR
  378 |      C                     SETON                     2122
  379 |      C                     GOTO START
  380 |      C                     ENDDO
  381 |      C*
  382 |      C           KDTLL2    KLIST
  383 |      C                     KFLD           STATUS
  384 |      C                     KFLD           YYMM
  385 |      C                     KFLD           WFID
  386 |      C                     MOVEL'A'       STATUS  1
  387 |      C*
  388 |      C           KDTLL2    CHAINSFRDTLL2             98
  389 |      C   98                DO
  390 |      C                     MOVELERR,11    ERROR
  391 |      C                     SETON                     21
  392 |      C                     GOTO START
  393 |      C                     ENDDO
  394 |     ?C*
  395 |      C  NKG                GOTO START
  396 |     ?C*
  397 |      C                     MOVE 'KG'      CMDKEY
  398 |      C*
  399 |     ?C           END       TAG
  400 |      C                     SETON                     LR
  401 |      C*==============================================================  =====
  402 | **   ERROR MESSAGES TABLE........60 LENGTH..................
  403 |    Year/Month cannot be blank !                              01
  404 |                 Invalid Run at Date entered.                 02
  405 |          Run at Date cannot be before Current Date.          03
  406 |    Run at Time can only be 0 if the Run at Date is blank.    04
  407 |                Invalid Run at Time entered.                  05
  408 |            Year/Month must be in YYYYMM format.              06
  409 |  Item Year/Month must not be for FUTURE month !              07
  410 |  Satellite data had already processed, please check !        08
  411 |  Please specify processing option !                          09
  412 |  Please specify 1=Trial processing, 2=Actual Processing.     10
  413 |  Satellite Yr/Mth data does not exist.Not allow to process.  11
  414 |  Satellite Id must be entered.                               12
  415 |  Satellite Id not valid Id.                                  13
  416 |  You are not authorised to access this Id.Pls check.         14
  417 |  Satellite Id must be =>100.                                 15
  418 |  Teacher payroll process date rec not found in table.        16
  419 |  Not allow to process after teacher payroll procss date.     17
```

### B.4 SFC776FM.DSPF - display file

```text
    1 |      A*%%TS  SD  20170306  092215  TAYLH       REL-V7R1M0  5770-WDS
    2 |      A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
    3 |      A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
    4 |      A*%%EC
    5 |      A                                      DSPSIZ(24 80 *DS3)
    6 |      A                                      CHGINPDFT
    7 |      A                                      MSGLOC(24)
    8 |      A                                      PRINT
    9 |      A                                      ROLLUP(88)
   10 |      A                                      ROLLDOWN(89)
   11 |      A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
   12 |      A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
   13 |      A          R SCRN1
   14 |      A*%%TS  SD  20170306  092215  TAYLH       REL-V7R1M0  5770-WDS
   15 |      A                                      CF07
   16 |      A                                      CF01
   17 |      A                                      KEEP
   18 |      A                                  2  2'SFC776'
   19 |      A                                      COLOR(WHT)
   20 |      A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
   21 |      A                                      DSPATR(RI)
   22 |      A                                      COLOR(WHT)
   23 |      A                                  2 18'       Process Satellite Data     -
   24 |      A                                            '
   25 |      A                                      DSPATR(RI)
   26 |      A                                      COLOR(WHT)
   27 |      A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
   28 |      A                                      COLOR(WHT)
   29 |      A                                      DSPATR(UL)
   30 |      A                                  1 65'Date:'
   31 |      A                                      COLOR(WHT)
   32 |      A                                  2 65'Time:'
   33 |      A                                      COLOR(WHT)
   34 |      A                                  2 71TIME
   35 |      A                                      COLOR(YLW)
   36 |      A            SCDATE         8Y 0O  1 71DSPATR(HI)
   37 |      A                                      COLOR(YLW)
   38 |      A                                      EDTWRD('  /  /    ')
   39 |      A                                 22  2'Cmd 01 = Return'
   40 |      A                                      COLOR(WHT)
   41 |      A            ERROR         60A  O 20 11COLOR(RED)
   42 |      A                                  4 11'Satellite Id.........:'
   43 |      A                                      COLOR(WHT)
   44 |      A            WFID           3Y 0B  4 34EDTCDE(4)
   45 |      A  25                                  DSPATR(RI)
   46 |      A                                      DSPATR(UL)
   47 |      A  25                                  DSPATR(PC)
   48 |      A                                      COLOR(BLU)
   49 |      A                                  6 11'Process Yr/Mth.......:'
   50 |      A                                      COLOR(WHT)
   51 |      A            YYMM           6Y 0B  6 34
   52 |      A  21                                  DSPATR(RI)
   53 |      A  21                                  DSPATR(PC)
   54 |      A                                      EDTCDE(Z)
   55 |      A                                      COLOR(TRQ)
   56 |      A                                 22 65'Cmd 07 = Accept'
   57 |      A                                      COLOR(RED)
   58 |      A                                 12 11'Run At Date.:'
   59 |      A                                      COLOR(WHT)
   60 |      A                                 13 11'Run At Time.:'
   61 |      A                                      COLOR(WHT)
   62 |      A            XXRUND         8Y 0B 12 25EDTWRD('  /  /    ')
   63 |      A  22                                  DSPATR(RI)
   64 |      A  22                                  DSPATR(PC)
   65 |      A                                      DSPATR(UL)
   66 |      A                                      COLOR(TRQ)
   67 |      A            XRUNTM         6Y 0B 13 25EDTWRD('  :  :  ')
   68 |      A  23                                  DSPATR(RI)
   69 |      A  23                                  DSPATR(PC)
   70 |      A                                      DSPATR(UL)
   71 |      A                                      COLOR(TRQ)
   72 |      A                                 12 36'(dd/mm/yyyy)'
   73 |      A                                      COLOR(WHT)
   74 |      A                                 13 36'(hh:mm:ss)'
   75 |      A                                      COLOR(WHT)
   76 |      A                                  6 41'(yyyymm)'
   77 |      A                                      COLOR(WHT)
   78 |      A                                 15  8'Note: Please note that by Submitti-
   79 |      A                                      ng this process, you are SUBMITTING'
   80 |      A                                      COLOR(BLU)
   81 |      A                                 16 14'Teacher Payroll,Royalty,Teacher Te-
   82 |      A                                      aching Hour and Enrolment count'
   83 |      A                                      COLOR(BLU)
   84 |      A                                 17 14'process.'
   85 |      A                                      COLOR(BLU)
   86 |      A                                 18  8'This program will produce error li-
   87 |      A                                      sting if there is any and processin-
   88 |      A                                      g'
   89 |      A                                      COLOR(PNK)
   90 |      A                                 19  8'will be stopped. Please refer to y-
   91 |      A                                      our listing for more information.'
   92 |      A                                      COLOR(PNK)
   93 |      A                                 10 11'Processing Option....:'
   94 |      A                                      COLOR(WHT)
   95 |      A                                 10 37'(1=Trial, 2=Actual Processing)'
   96 |      A                                      COLOR(RED)
   97 |      A            OPT            1A  B 10 34
   98 |      A  24                                  DSPATR(RI)
   99 |      A  24                                  DSPATR(PC)
  100 |      A                                      COLOR(YLW)
  101 |      A            WFDSC         40A  O  4 39
  102 |      A                                  8 11'Royalty Yr/Mth.......:'
  103 |      A                                      COLOR(WHT)
  104 |      A            WRYYM          6  0O  8 34EDTCDE(Z)
  105 |      A                                      COLOR(PNK)
  106 |      A                                  8 41'(yyyymm)'
  107 |      A                                      COLOR(WHT)
```


## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SFC776CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| SGM580 | CALL | Access check ('SCH', level 1, 'SFC776') | _SUBPROGRAMS (SGM580.rpg) |
| SFC776 | CALL | Interactive selection program | this module |
| MENU16 | CALL | Control code 8228 lookup (job queue) | SST930 module folder (MENU16.rpg) |
| SFC777JQ | SBMJOB (job) | Batch monthly processing, immediate or scheduled | Not found |
| MSGJOBQ | CALL | Job-queued notification | CTLSRC (known-available utility) |
| RTVUSRPRF | command | Read current user id | system command |
| CHGVAR | command | Variable conversions only (no file overrides in this CLP) | system command |

### D.2 Calls made by SFC776 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DATGET | 1 | System date fetch | _SUBPROGRAMS (DATGET.clp) |
| DAT508 | 1 | Century-inclusive screen date | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | 2 | Screen date to YMD; month date YMD to DMY | _SUBPROGRAMS (DAT507.rpg) |
| SGM525 | 1 | Month date calendar validity | _SUBPROGRAMS (SGM525.rpg) |
| DAT506 | 2 | Month date year range; schedule date year range | _SUBPROGRAMS (DAT506.rpg) |
| DAT505 | 1 | Schedule date 8-digit to 6-digit | _SUBPROGRAMS (DAT505.rpg) |
| IDATE | 1 | Schedule date calendar validity | _SUBPROGRAMS (IDATE.rpg) |
| DATCHG | 1 | Schedule date to century + YMD | _SUBPROGRAMS (DATCHG.rpg) |

### D.3 File access by SFC776

| File | Access | Where |
|---|---|---|
| SFC776FM | Workstation display (EXFMT SCRN1) | screen loop |
| MENUCTL | CHAIN under indicator condition 1 (failure indicator 99 not tested) | startup (observation O1) |
| SGMTRD | CHAIN by current year/month (failure indicator 87 tested) | startup (payroll gate) |
| SFCMST | CHAIN by satellite id (not-found indicator 98 tested), x2 | startup and every accept |
| SFRUAL | CHAIN by KLIST (INNUMB, WFID) (not-found indicator 98 tested) | every accept |
| SFLPRD | CHAIN by KLIST (YYMM, WFID) (not-found indicator 98 tested) | tag SKIP, every passing accept |
| SFRDTLL2 | CHAIN by KLIST (STATUS, YYMM, WFID) (not-found indicator 98 tested) | every passing accept |
| ERR | MOVEL message text by number (E-spec) | every validation failure |

*End of Functional Specification - SFC776 - Process Satellite Monthly Data*
