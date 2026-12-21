# SFC713 -- Licensee/Satellite Royalty Report
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | not rendered (markdown-only build) | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | not rendered (markdown-only build) | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | not rendered (markdown-only build) | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | not rendered (markdown-only build) | section 9A (and 12.2) |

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

**Licensee/Satellite Royalty Report** (menu S677) is the single-screen request
panel for one of six monthly royalty reports of a Licensee/Satellite
(franchise). The user enters the royalty processing year/month (YYYYMM), the
Licensee/Satellite id (1-3 digits) and a report type (1-6); on F7 the program
calls the report producer **SFC714CL** synchronously **in the same interactive
job** and then ends. One accepted request per invocation.

**Authorization:** the controller `SFC713CL` runs the standard school-user
gate: `RTVUSRPRF` + `CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
&PRGNM &CANCOD &STRNUM &SPELVL)` with `&MINLVL = 1` and `&PRGNM = 'SFC713'` --
**no cross-naming quirk** (PRGNM equals the called program name). The check's
output `&INNBR` (internal user number, from MENUPRF.MENUSR inside SGM580) is
the program's only parameter and the key of every entitlement check.

**Batch job status:** the CLP contains **no SBMJOB, no job-queue lookup
(OPTIONS/MENU16), and no MSGJOBQ** confirmation -- there is no batch job in
the staged path; all work runs in-job. Whether the unstaged SFC714CL itself
submits a batch job is "Unable to determine from source code."

The report half of the module lives entirely in SFC714CL, which is **not
staged**: report layout, selection and spooling are "Unable to determine from
source code." The physical files SFCMST (franchise master) and SFRUAL
(royalty records) are also not staged (no DDS); their layouts beyond the
chained keys could not be verified.

Notable behaviour: report types 5 (Royalty By Class#, Item Yr/Mth) and 6
(Royalty By Satellite Course Listing) have legend lines that appear only when
the user has a royalty record for franchise id **100** in SFRUAL, yet the
report-type validation accepts 5/6 regardless of that flag -- the gate is
screen-visibility only (sections 6, 23.1).

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC713CL.CLP | 31 | Controller: SGM580 auth gate (group SCH, min level 1, PRGNM SFC713), in-job CALL of SFC713; no batch handling |
| SFC713.RPG | 173 | Selection screen program: availability flag, franchise/month/type validation, CALL SFC714CL on F7 (47 column-7 comment lines, 0 column-7 dash lines) |
| SFC713FM.DSPF | 83 | Display file: SCRN1 (single record format) |

Referenced, not part of the module: SGM580 + MENUPRF/SCHUSR/SCHUAL/SCHPAL
(authority, staged in _SUBPROGRAMS), DAT508 -> INVDAT/DAT505/DATCHG (system
date), MENUCTL (captions), SFC714CL (**not found**).

### 1.2 Scope

In scope: the auth gate contract, the in-job execution model, screen
collection and validation, the franchise-100 availability flag, and the
parameter contract to SFC714CL. Out of scope / not traceable: SFC714CL
itself, SFCMST/SFRUAL record layouts, any post-request processing -- those are
marked "Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC713CL (CLP, controller, 31 lines)

1. Declares 12 variables; `&MINLVL` = 1, `&INNBR` = 0 (filled by SGM580),
   `&PRGNM` = 'SFC713' (lines 4-15). `&FLAG`, `&INCNTR`, `&NAME`, `&CMD` are
   declared but never used (see 23.4).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` -- signed-on profile (line 20).
3. `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL)` -- standard school-user gate; SGM580 returns the internal
   user number in `&INNBR` and 'OK'/'NO' in `&CANCOD` (line 21-22).
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- silent exit on
   failure (line 23).
5. `CALL PGM(SFC713) PARM(&INNBR)` -- in-job; no return-code test (line 29).
6. `END: ENDPGM` -- no DLTOVR, no member handling, **no SBMJOB/MSGJOBQ**.

### 2.2 SFC713 (OPM RPG, 173 lines)

| Aspect | Value |
|---|---|
| Files | SFC713FM (CF E WORKSTN); SFCMST (IF E K DISK); SFRUAL (IF E K DISK, date-marked 16065); MENUCTL (IF E DISK) -- all externally described |
| E-list | ERR: 1 occurrence x 15 elements x 60 chars ("ERROR MESSAGE"); 9 elements populated in the source tail (lines 165-173) |
| SDS | QPROG, QPARMS, QJOBN(244-253), QUSER(254-263) mapped -- **none used** |
| *ENTRY PLIST | INNUMB 5 0 -- internal user number from the controller (from SGM580) |
| Key lists | KUAL = (INNUMB, ZFID) with ZFID preset 100; KUAL1 = (INNUMB, FID); RTRKEY = (RYYMM, FID) -- **never used** |
| Start-up | SETOF 17; KUAL CHAIN SFRUAL -> N98 SETON 17 (franchise-100 availability); FID(=0) CHAIN SFCMST (result unused); 1 CHAIN MENUCTL (captions); CALL DAT508 -> SCDATE; TIME TTIME; dead CURYM derivation (23.4) |
| Panel loop | EXFMT SCRN1; MOVEA '0000000' *IN,21 (reset 21-27); blank ERROR; F1(*INKA) GOTO END; validate RYYMM -> month part -> FID -> SFRUAL -> SFCMST -> RTYPE (dual N17/17 branch 1..6); NKG GOTO START |
| Accept | F7(*INGK): FIDC = FID (char 3), RYYMMC = RYYMM (char 6), CALL 'SFC714CL' PARM FIDC, RYYMMC, RTYPE; END: SETON LR |

### 2.3 SFC713FM.DSPF (83 lines)

One record format `SCRN1` (DSPSIZ 24x80 *DS3, CHGINPDFT, MSGLOC(24), PRINT,
ROLLUP(88) ROLLDOWN(89), KEEP; CF01 CF02 CF03 CF05 CF07 CF09): program id
'SFC713' (1,2), CTLCTR caption from MENUCTL (1,18, reverse image), hard-coded
title "Licensee/Satellite Royalty Report" (2,18), Date (SCDATE dd/mm/yyyy with
century) + Time (TIME built-in) at rows 1-2 col 65/71, input fields RYYMM
(6Y0, 6,34), FID (3Y0, 8,34), SFFRDS franchise description (40A output, 8,39,
pink), RTYPE (1Y0, 10,22) with legend lines 12-17 for report types 1-6 (5/6
shown only under indicator 17), ERROR line (60A red, 19,11), CTLSCR footer
(21,2), legends "Cmd 01 = Return" (22,2), "Cmd 07 = Accept" (22,34, red),
"Roll keys To Page" (22,63, green).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Asks an authorised school user for one royalty report request: franchise,
  royalty year/month, report type 1-6.
- Confirms the franchise exists and is allocated to the user (royalty
  records), otherwise refuses with an explanatory message.
- Shows the two satellite-course report options only to users entitled to
  franchise 100's royalty data (visibility only -- validation accepts 5/6
  from anyone, see 23.1).
- Produces the report by calling SFC714CL in-job on F7; exits afterwards.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Royalty Processing Yr/Mth | RYYMM | 6Y 0 EDTCDE(Z), TRQ | yes | BR-007, BR-008 (V1-V3) |
| Licensee/Satellite Id | FID | 3Y 0 EDTCDE(Z), TRQ | yes | BR-004, BR-005, BR-006 (V4-V6) |
| Report Type | RTYPE | 1Y 0 EDTCDE(Z), TRQ | yes, 1-6 | BR-009 (V7-V9) |

(CTLCTR, CTLSCR, SCDATE, SFFRDS, ERROR are output-only; TIME is a display-file
built-in.)

### 3.3 Processing (accept path)

With every check passed, F7 converts the numeric franchise id to a 3-character
string and the year/month to a 6-character string, then CALLs SFC714CL with
(FIDC, RYYMMC, RTYPE) inside the interactive job. The program sets LR and
returns; the CLP ends. No loop back: one request per screen invocation.

### 3.4 Outputs

- No file writes, no spool output from this program; the six printed reports
  come from SFC714CL (not staged -- "Unable to determine from source code.").
- On-screen only: franchise description (SFFRDS from SFCMST), MENUCTL
  captions, system date/clock, one red error line.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S No 677 (menu number not confirmed from source) | entry |
| Controller | SFC713CL | SGM580 auth gate + in-job call; no batch lifecycle |
| Presentation | SFC713FM.SCRN1 | single form, KEEP |
| Application logic | SFC713.RPG | availability flag + validation + hand-off call |
| Data access | SFCMST/SFRUAL/MENUCTL (read-only, keyed CHAIN) | entitlement and captions |
| Services | SGM580 (authority), DAT508 (system date, using INVDAT/DAT505/DATCHG) | family utilities |
| Report producer | SFC714CL (in-job CALL) | **NOT STAGED** |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu option S677] --> B[Controller SFC713CL]
  B --> C{SGM580 check group SCH min level 1 PRGNM SFC713}
  C -->|not OK| Z[Exit silently no screen]
  C -->|OK returns internal user number| D[CALL SFC713 in-job]
  D --> E[SFRUAL chain user and franchise 100]
  E -->|found| F[Flag 17 on -- legends 5 and 6 shown]
  E -->|not found| G[Legends 5 and 6 hidden]
  F --> H[EXFMT SCRN1]
  G --> H
  H --> I{Key pressed}
  I -->|F1| Y[SETON LR return]
  I -->|Enter or F2 F3 F5 F9| J{Validation Yr-Mth then month part then franchise then entitlement then master then type}
  J -->|first failure| K[Red ERROR line plus highlight and re-display]
  K --> H
  J -->|all pass| H
  I -->|F7 accept| L[CALL SFC714CL in-job FIDC RYYMMC RTYPE]
  L --> Y
```

Figure 1 -- process flow (not rendered in this markdown-only pass).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | SGM580 CANCOD <> 'OK' | controller exits, screen never shown | CLP 21-23 |
| D2 | SFRUAL (user, 100) found at start | indicator 17 ON (legend lines 5/6 visible; alt validation branch) | RPG 47-50, DSPF 79-83 |
| D3 | *INKA (F1) pressed | GOTO END (exit, no message) | RPG 74 |
| D4 | RYYMM = 0 | ERR,1, ind 21, redisplay | RPG 76-80 |
| D5 | month part (last 2 digits) > 12 | ERR,4, ind 21, redisplay | RPG 84-90 |
| D6 | month part = 0 | ERR,5, ind 21, redisplay | RPG 92-96 |
| D7 | FID = 0 | ERR,6, ind 23, redisplay | RPG 98-101 |
| D8 | FID <> 0 and no SFRUAL (user, FID) | ERR,9, ind 23, redisplay | RPG 102-109 |
| D9 | FID not in SFCMST | SFFRDS blanked, ERR,7, ind 23, redisplay | RPG 111-117 |
| D10 | RTYPE = 0 | ERR,2, ind 22, redisplay | RPG 119-122 |
| D11 | flag 17 OFF and RTYPE not in 1..6 | ERR,3, ind 22, redisplay | RPG 124-135 |
| D12 | flag 17 ON and (RTYPE < 1 or RTYPE > 6) | ERR,8, ind 22, redisplay | RPG 137-144 |
| D13 | not F7 | GOTO START (redisplay) | RPG 151 |
| D14 | F7 | FIDC/RYYMMC conversion, CALL SFC714CL, END + LR | RPG 153-162 |

Indicator map: **17** = satellite-course availability (set once at start, never
reset); **21/22/23** = error attributes on RYYMM/RTYPE/FID (DSPATR RI+PC),
reset every pass via `MOVEA '0000000' *IN,21` (indicators 21-27); **98/99** =
transient CHAIN results; ***INKA** = F1 (Return), ***INGK** = F7 (Accept).
CF02/CF03/CF05/CF09 and the roll keys are enabled but never tested -- they
fall through to the validate-and-redisplay loop.

## 7. State Transitions

No persistent state: nothing is written. Lifecycle of one invocation:
MENU -> AUTH_CHECK (SGM580) -> (fail: END | pass: START-UP: availability flag +
captions + date) -> PANEL_LOOP (each pass: F1 exit | validate | on F7 with a
clean pass -> REPORT_CALL -> LR). After the SFC714CL call the program cannot
return to the panel; a second report requires a new invocation. Availability
flag 17 is fixed for the whole run (computed at start-up only -- changing the
user's SFRUAL data mid-run would not be re-read).

## 8. Business Rules

# Licensee/Satellite Royalty Report

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Royalty Report** module (menu S677). The module is an
interactive selection screen for one of six royalty reports covering a single
Licensee/Satellite (franchise) and one royalty-processing year/month. On
acceptance the screen calls the report producer **SFC714CL** synchronously, in
the same interactive job. SFC714CL is **not staged**: the report content,
layout and file selection are "Unable to determine from source code."

The content is derived strictly from the staged source:

- `SFC713CL.CLP` (controller, 31 lines)
- `SFC713.RPG` (selection screen program, 173 lines, 47 column-7 comment
  lines, 0 column-7 change-dash lines)
- `SFC713FM.DSPF` (display file, 83 lines, 1 record format: SCRN1)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History

## 1. System Overview

Licensees and Satellites are franchised music-school operations whose royalty
payments are processed monthly by the franchise (SFC) part of the system. This
module is the print-request front end for their royalty reports. The user
enters:

- **Royalty Processing Yr/Mth** (YYYYMM) -- the royalty month to report on;
- **Licensee/Satellite Id** (1-3 digit franchise id) -- the franchise;
- **Report Type** (1-6):
  1. Royalty By Classes Detail
  2. Royalty By Course Listing
  3. Royalty By Location By Base (Summary)
  4. Royalty By Location By Item Yr/Mth (Summary)
  5. Royalty By Class#, Item Yr/Mth          (legend visible only when allowed)
  6. Royalty By Satellite Course Listing     (legend visible only when allowed)

Report types 5 and 6 exist for franchise "100": their on-screen legend lines
appear only when the current user has a royalty record for franchise id 100 in
the royalty file SFRUAL (program comment: "Allow to print Royalty By Satellite
Course Listing").

The panel validates the entry and, on F7 (Cmd 07 = Accept), calls SFC714CL
with the franchise id, the year/month and the report type; the program then
ends. One accepted request per invocation -- there is no loop back after the
report call. Nothing is printed or spooled by this program itself: the printed
output is entirely SFC714CL's responsibility, and its source is not staged
("Unable to determine from source code.").

The module writes no files. It is read-only plus one outbound call.

| Program | Type | Purpose |
|---|---|---|
| SFC713CL | CL controller | Standard school-user access check (SGM580, group 'SCH', min level 1, program name 'SFC713'); calls SFC713 in-job. No batch job is submitted |
| SFC713 | Interactive RPG | One selection screen (SCRN1): collect and validate franchise, Yr/Mth, report type; call SFC714CL on accept |
| SFC713FM | Display file | The selection screen |
| SFC714CL | Report producer (called in-job) | Source not staged: report generation, output and file scope are Unable to determine from source code |

## 2. How to Access This Module

The module is offered as menu option "Licensee/Satellite Royalty Report" (S No
677) in the Music School Administration menu (source: module table derived from
Menu and Programs - 16122026 SCH_Fritz.csv; exact menu number not confirmed
from source). The menu calls the controller `SFC713CL`.

**Controller-level access check:** the controller retrieves the signed-on user
profile and calls the shared check program `SGM580` with user group `'SCH'`,
minimum access level `1`, program name `'SFC713'`. If the check does not
return 'OK' the controller ends immediately -- the user never sees the screen.
There is no password-prompt ('AP') variant in this controller. The PRGNM value
'SFC713' matches the called program exactly (no cross-naming quirk).

## 3. User Stories

Full stories (with acceptance criteria) are in SFC713-User-Stories.md and are
embedded verbatim in the Complete Functional Specification (section 9).

| Story | Title | Business rules |
|---|---|---|
| US-01 | Open the royalty report screen as an authorised school user | BR-001, BR-002 |
| US-02 | Choose a Licensee/Satellite I am entitled to | BR-004, BR-005, BR-006 |
| US-03 | Choose the royalty month to report on | BR-007, BR-008 |
| US-04 | Choose one of the six royalty report types | BR-009, BR-010 |
| US-05 | See satellite-course options only when entitled | BR-003 |
| US-06 | Accept and get the report produced | BR-011, BR-012 |
| US-07 | Leave the screen cleanly, or refresh it | BR-013 |

## 4. Business Rules

### BR-001 -- Entry is allowed only to authorised school users

The controller calls the shared authority program `SGM580` with user group
'SCH' (school user), the signed-on profile, minimum access level 1, and
program name 'SFC713'. The check verifies the user exists in the school user
master, has a school access level, and that the level meets the program's own
required level; any failure shows the check program's own message and the
controller exits without running the screen (SFC713CL.CLP lines 20-23;
SGM580.rpg source, available in _SUBPROGRAMS).

### BR-002 -- The internal user number is the identity carried into the screen

`SGM580` returns the internal school user number (the user master record
number) in parameter 4; the controller passes it to `SFC713` as its only
parameter (`INNUMB`). Every franchise-access check on the screen is keyed by
this user number -- a user can only work with franchises that have royalty
records allocated to that user number (SFC713CL.CLP lines 21, 29;
SFC713.RPG lines 30-31; SGM580.rpg lines 33-41, 62-64).

### BR-003 -- Report types 5 and 6 are unlocked by a "franchise 100" royalty record

At program start the royalty file `SFRUAL` is chained with key (user number,
franchise id 100). When that record exists, internal flag 17 turns on: the two
legend lines "5. Royalty By Class#, Item Yr/Mth" and "6. Royalty By Satellite
Course Listing" become visible on the screen, and report-type validation runs
through the "flag 17 on" branch. When the record does not exist, the two
legend lines stay hidden (SFC713.RPG lines 33-36, 47-50; SFC713FM.DSPF lines
79-83). Note the caveat in BR-009: validation still accepts 5 or 6 when the
flag is off.

### BR-004 -- A Licensee/Satellite Id must be entered

A zero (blank) franchise id is rejected with "Franchise ID cannot be zero !"
and the field is highlighted for re-entry (SFC713.RPG lines 98-101).

### BR-005 -- The franchise must be allocated to the user's royalty records

With a non-zero franchise id, the royalty file `SFRUAL` is chained by
(user number, franchise id). No record means the user is not entitled to that
franchise: "You are not authorised to access this Id.Pls check." is shown and
the field is highlighted (SFC713.RPG lines 102-109). The exact record layout
of SFRUAL is not staged -- "Unable to determine from source code." beyond the
chained key.

### BR-006 -- The franchise must exist in the franchise master

The franchise id is then chained in the franchise master `SFCMST`. A miss is
rejected with "Franchise ID doest not exist,pls check !" (sic, verbatim) and
the franchise-name display is cleared. A hit makes the franchise description
(`SFFRDS`, 40 characters) appear beside the id in pink -- the display field
shares the name of the field read from SFCMST; the master file layout itself
is not staged (SFC713.RPG lines 111-117; SFC713FM.DSPF lines 70-76).

### BR-007 -- The royalty month is mandatory

A blank (zero) "Royalty Processing Yr/Mth" is rejected with "Royalty
Processing Yr/Mth must not be blank !" and the field is highlighted
(SFC713.RPG lines 76-80).

### BR-008 -- Only the month part of the year/month is validated

The last two digits (the MM part) must be 1-12: greater than 12 gives "Month
cannot be greater than 12 !", zero gives "Month cannot be equal to 0 !". The
year part is never checked (any 4-digit year passes, including 0000), the
value is not proven to be a real calendar date through a date service, and
**future months are accepted** -- unlike the sibling programs SFC712 and
SFC703, this screen has no "not allow for future month" check. What SFC714CL
does with a future or impossible year is "Unable to determine from source
code." (SFC713.RPG lines 84-96; compare the staged SFC712.RPG/SFC703.RPG
message lists).

### BR-009 -- Report Type is mandatory and must be 1 to 6

Blank (zero) report type gives "Report Type must not be blank !". The allowed
set is exactly {1,2,3,4,5,6} on either availability branch: when franchise-100
availability is off, any other value gives "Report Type must be 1 to 6 only !"
(ERR,3); when it is on, out-of-range values give the same text through ERR,8.
Because both branches allow the identical set, types 5 and 6 also pass
validation when their legend lines are hidden -- visibility is cosmetic only
(SFC713.RPG lines 119-145).

### BR-010 -- Validation runs on every pass except the F1 exit

After each screen return the program resets the error line and indicators
21-27, honours F1, then validates Yr/Mth, franchise and report type in that
order -- regardless of which key (Enter, F2, F3, F5, F9) was pressed. So even
a "refresh" press surfaces the first failed rule's message, and the user can
never see a clean re-display of an invalid form (SFC713.RPG lines 70-145).

### BR-011 -- F7 (Cmd 07) is the only action key; it calls the report producer in-job

With all checks passed, pressing F7 copies the franchise id to a 3-character
field and the Yr/Mth to a 6-character field and calls `SFC714CL` with
(franchise id, year/month, report type). Any other key simply re-displays the
screen. There is no loop after the call -- one accepted request per screen
run (SFC713.RPG lines 147-162). What SFC714CL then does (spooled output,
further batch submission, spool file names) is "Unable to determine from
source code." -- the member is not staged.

### BR-012 -- No batch job is submitted by this module's controller

`SFC713CL` contains no SBMJOB, no job-queue lookup, no MSGJOBQ confirmation
and no work-member handling: the whole module runs inside the interactive job,
and the report call is a plain in-job CALL. This differs from the family of
report controllers (e.g. SPM122CL) that schedule a JQ batch job. Whether
SFC714CL internally submits a batch job cannot be verified from staged source.

### BR-013 -- F1 (Cmd 01 = Return) leaves immediately, without validation

F1 jumps straight to program end: no validation, no message, no report call.
The controller then just ends. F2/F3/F5/F9 are enabled function keys but have
no program logic -- they fall into the validate-and-redisplay loop. The screen
also defines roll-up/roll-down keys ("Roll keys To Page") although the display
file has only the one format and the program never acts on roll keys
(SFC713.RPG line 74; SFC713FM.DSPF lines 9-20, 34, 45, 48).

### BR-014 -- Screen identity comes from shared tables and system date

The control-centre caption (CTLCTR) and footer legend (CTLSCR) are taken from
MENUCTL record 1; the 56+2 character title is hard-coded on the form ("SFC713"
at top-left, "Licensee/Satellite Royalty Report" at row 2). The date shown is
the system date **with century** (from utility DAT508, which reads the system
date record INVDAT record 1), displayed dd/mm/yyyy; the clock uses the display
file TIME built-in (SFC713.RPG lines 54-59; SFC713FM.DSPF lines 22-44).

### BR-015 -- The module is read-only

No file is written or updated by SFC713: SFCMST, SFRUAL and MENUCTL are all
input-only (F-specs "IF E"), and the display file is the only output device.
The only external effect is the CALL of SFC714CL (SFC713.RPG lines 16-19).

## 5. Process Flow

1. Menu option (S No 677) calls `SFC713CL`.
2. Controller: RTVUSRPRF -> CALL SGM580 ('SCH', min level 1, PRGNM 'SFC713');
   not 'OK' -> exit.
3. CALL `SFC713` passing the internal user number.
4. Start-up: franchise-100 availability test (SFRUAL key user+100 -> flag 17);
   zero-franchise prefetch of SFCMST (result unused); MENUCTL record 1
   captions; DAT508 system date; current-YM derivation (dead code, unused).
5. Screen loop (SCRN1): F1 exits. Any other key validates: Yr/Mth required ->
   month 1-12 -> franchise non-zero -> SFRUAL entitlement -> SFCMST existence
   -> report type required -> report type 1-6. Failures show one error line
   and re-display.
6. F7 with all checks clean: CALL `SFC714CL` (franchise id char 3, YYYYMM char
   6, report type) in-job; program ends (LR on).

```mermaid
flowchart TD
  A[Menu option S677] --> B[Controller SFC713CL]
  B --> C{SGM580 check group SCH level 1 PRGNM SFC713}
  C -->|not OK| Z[Exit no screen]
  C -->|OK| D[CALL SFC713 with internal user number]
  D --> E{SFRUAL record user and franchise 100 exists}
  E -->|yes| F[Flag 17 on -- options 5 and 6 legends shown]
  E -->|no| G[Options 5 and 6 legends hidden]
  F --> H[Screen loop SCRN1]
  G --> H
  H --> I{Key pressed}
  I -->|F1 Return| Y[End program no message]
  I -->|Enter F2 F3 F5 F9| J{Yr-Mth month range franchise entitlement franchise exists report type 1 to 6}
  J -->|first failure| K[Show error line and highlight field]
  K --> H
  J -->|all pass| H
  I -->|F7 Accept| L[CALL SFC714CL in-job with franchise and Yr-Mth and type]
  L --> Y
```

## 6. Validation Rules

Order of evaluation on each screen pass (first failure wins, then re-display):

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Royalty Processing Yr/Mth | not zero | ERR,1 / ind 21 |
| V2 | Yr/Mth month part (last 2 digits) | not greater than 12 | ERR,4 / ind 21 |
| V3 | Yr/Mth month part | not equal to 0 | ERR,5 / ind 21 |
| V4 | Licensee/Satellite Id | not zero | ERR,6 / ind 23 |
| V5 | Licensee/Satellite Id | SFRUAL record (user number, id) must exist | ERR,9 / ind 23 |
| V6 | Licensee/Satellite Id | must exist in SFCMST (else name cleared) | ERR,7 / ind 23 |
| V7 | Report Type | not zero | ERR,2 / ind 22 |
| V8 | Report Type, availability flag OFF | must be one of 1,2,3,4,5,6 | ERR,3 / ind 22 |
| V9 | Report Type, availability flag ON | must be 1..6 (same set) | ERR,8 / ind 22 |

Not validated anywhere: the year part of Yr/Mth (any value), future months,
whether the month has any royalty data at all, and the combination of a hidden
option (5/6) with an unauthorised user (see BR-003/BR-009 caveats).

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| School user (identity + access level) | MENUPRF / SCHUSR / SCHUAL / SCHPAL (all inside SGM580) | Authorisation at entry; supplies the internal user number |
| Franchise (Licensee/Satellite) | SFCMST (layout not staged) | Existence check + franchise description on screen |
| Franchise royalty record | SFRUAL (layout not staged) | Per-user franchise entitlement; the (user, 100) record unlocks report types 5/6 |
| Menu control | MENUCTL (record 1) | Screen header/footer captions |
| System date | INVDAT record 1 (via DAT508) | Display date with century |
| Report request | logical: (franchise id, YYYYMM, report type) -> SFC714CL | The hand-off; SFC714CL not staged |
| Screen file | SFC713FM | SCRN1 (DSPF, not an entity) |

Field-level detail is in the functional specification, sections 12 and 9A.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authority gate; returns internal user number |
| SFC714CL | Out (CALL, in-job, from RPG) | The royalty report producer; **not staged** -- behaviour Unable to determine from source code |
| DAT508 | Out (CALL) | System date with century (itself uses INVDAT, DAT505, DATCHG) |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL, INVDAT | Read indirectly (inside SGM580 / DAT508) | Identity, authority, system date |
| No SBMJOB / MSGJOBQ / OPTIONS lookup | -- | The module never submits a batch job from the staged code |

## 9. Security and Authorization

- **Entry gate:** standard SGM580 school-user check, group 'SCH', minimum
  level 1, PRGNM 'SFC713' (exact match with the program name). Failure is
  presented by SGM580 itself; the controller silently ends.
- **Identity hand-off:** SGM580 returns the internal user number; SFC713
  receives it as its only parameter and keys all entitlement checks with it.
  A signed-on profile without a MENUPRF record never reaches the screen
  (SGM580 reports "School User not exist !").
- **Franchise-level control:** the entered franchise must appear in the user's
  SFRUAL royalty records (ERR,9 "You are not authorised to access this Id.")
  and in the franchise master SFCMST (ERR,7). This is the module's only
  data-scope control.
- **Weak spot:** availability of report types 5/6 (the franchise-100 record)
  is enforced on screen visibility only -- the range check accepts 5/6 for
  everyone (BR-009). Whether SFC714CL re-checks entitlement server-side is
  "Unable to determine from source code."

## 10. Error Messages

All nine messages of the in-program ERR message array (60-character lines; the
element number is the 2-digit suffix in the source tail):

| Ref | Text (verbatim from the ERR message list) |
|---|---|
| ERR,1 | Royalty Processing Yr/Mth must not be blank ! |
| ERR,2 | Report Type must not be blank ! |
| ERR,3 | Report Type must be 1 to 6 only ! |
| ERR,4 | Month cannot be greater than 12 ! |
| ERR,5 | Month cannot be equal to 0 ! |
| ERR,6 | Franchise ID cannot be zero ! |
| ERR,7 | Franchise ID doest not exist,pls check ! |
| ERR,8 | Report Type must be 1 to 6 only ! |
| ERR,9 | You are not authorised to access this Id.Pls check. |

Notes: ERR,3 and ERR,8 carry identical text on the two mutually-exclusive
availability branches; ERR,7 contains the source typos "doest"/"pls". The
message array is declared with 15 elements; only elements 1-9 are populated
and used.

## 11. Known Gaps and Business Risks

1. **SFC714CL not staged** -- the report half of the module (selection logic,
   print layout, any server-side entitlement re-check, any batch submission)
   is entirely "Unable to determine from source code."
2. **SFCMST and SFRUAL layouts not staged** -- field semantics beyond the
   chained keys (e.g. SFFRDS as the franchise description source, SFRUAL key
   completeness) are inferred from usage, not proven from DDS.
3. **Satellite-course gate is cosmetic** -- report types 5/6 are accepted by
   validation even when their legends are hidden (BR-009). An unauthorised
   but knowledgeable user can request type 5/6; safety then depends entirely
   on unstaged SFC714CL code.
4. **No future-month or real-date validation of Yr/Mth** (BR-008) -- unlike
   siblings SFC712/SFC703; a typo year (e.g. 201613 is blocked, 999912 is not)
   reaches the report producer.
5. **No royalty-data existence check for the chosen month** -- the user can
   request an empty report; behaviour "Unable to determine from source code."
6. Dead artifacts in the RPG: unused SDS fields QPROG/QPARMS/QJOBN/QUSER,
   unused HAVREC, an unused current-month derivation whose arithmetic does not
   even produce YYYYMM from the ddmm-yyyy screen date, an unused RTRKEY key
   list, and a start-up SFCMST chain with FID=0 whose result is never checked
   (functional specification section 23).
7. **One request per run** -- after F7 the program ends; producing reports for
   several franchises means repeating the whole screen (by design or accident:
   Unable to determine from source code.).

## 12. Considerations for Modernisation

- Replace the (user, franchise) SFRUAL existence test with an explicit
  entitlement service call, and enforce the satellite-course option (5/6) in
  the service layer, not by screen legend visibility.
- Validate Yr/Mth as a real YYYYMM and bound it (not future, sane year range)
  the way SFC712/SFC703 do.
- Keep the synchronous in-job production pattern only if reports are short;
  otherwise move production to a submitted job with confirmation (family
  SBMJOB + MSGJOBQ pattern).
- The nine error texts map 1:1 to field rules today -- a straightforward port
  to message files; fix the "doest"/"pls" typos at that time.

## 13. Modification History

Source header history (H-spec comments, verbatim dates):

| Date (as written) | By | Change |
|---|---|---|
| 31 Jan 2011 | TEECH | Written: "Print Licensee/Satellite Royalty Listig" (sic) |
| 10 Aug 2011 | TeeCH | "To include Book Used in the lisitng" (sic) -- not observable in this selection program |
| 040615 | TAYLH | Change Screen Layout |
| 160615 | (no name) | Add Satellite Course listing (matches the 5-char date-marked lines: KUAL/ZFID klist, N17/17 validation branches, DSPF option-6 legend) |
| 150616 | (no name) | Add report By Class#, Item Mth (matches the 15066-marked OREQ 5 / OREQ 6 lines) |

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC713CL.CLP 31 lines, SFC713.RPG 173 lines, SFC713FM.DSPF 83 lines); column-7 comment rule applied (47 comment lines, 0 dash lines; all marks in columns 1-6 treated as active code). |

## 9. User Stories

# Licensee/Satellite Royalty Report

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Royalty Report module (SFC713CL/SFC713) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying technical
system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Royalty Report (S677) |
| Primary Program | SFC713 (selection screen) |
| Controller | SFC713CL |
| Report producer | SFC714CL, called in-job on accept -- source not staged |
| Menu | Music School Administration menu, S No 677 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) royalty reporting |
| Primary Users | Head-office franchise/finance users authorised for school group 'SCH' |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC713CL.CLP, SFC713.RPG, SFC713FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Access | US-01 | Authorised entry |
| E2 -- Building the report request | US-02, US-03, US-04 | Franchise, month, report type |
| E3 -- Entitlement boundaries | US-05 | Satellite-course options |
| E4 -- Acting on the request | US-06, US-07 | Accept, exit, refresh |

---

## Epic E1 -- Access

### US-01 -- Open the royalty report screen as an authorised school user

**As a** head-office franchise user,
**I want** the system to check my school-group authority when I choose
"Licensee/Satellite Royalty Report",
**so that** only entitled users can request franchise royalty reports.

**Acceptance criteria**

1. The standard school-user check runs before the screen appears, with user
   group 'SCH', minimum access level 1, and program name 'SFC713'; if it does
   not return OK, the module ends without showing the screen.
2. My internal user number is remembered for the whole run and is what every
   later franchise check is based on.
3. A profile that is not registered as a school user never reaches this
   screen (the shared check program reports that).

---

## Epic E2 -- Building the report request

### US-02 -- Choose a Licensee/Satellite I am entitled to

**As a** franchise administrator,
**I want to** enter a Licensee/Satellite Id and have the system confirm both
that it exists and that royalty records are allocated to me for it,
**so that** I work only inside my data scope.

**Acceptance criteria**

1. A blank id is rejected: "Franchise ID cannot be zero !" and the field is
   highlighted.
2. An id that is not in the set of royalty records allocated to my user
   number is rejected: "You are not authorised to access this Id.Pls check.".
3. An id that is not in the franchise master is rejected: "Franchise ID doest
   not exist,pls check !" (source spelling preserved).
4. A valid id shows the franchise name/description beside the field so I can
   see I picked the right outlet.

### US-03 -- Choose the royalty month to report on

**As a** franchise administrator,
**I want to** enter the Royalty Processing Yr/Mth (YYYYMM),
**so that** the report covers exactly the royalty month I am checking.

**Acceptance criteria**

1. A blank month is rejected: "Royalty Processing Yr/Mth must not be blank !".
2. A month part above 12 is rejected: "Month cannot be greater than 12 !";
   a zero month part is rejected: "Month cannot be equal to 0 !".
3. (Known gap, acknowledged) Nothing else is validated: any year value and
   future months are accepted by this screen; behaviour of the report
   producer for those inputs is Unable to determine from source code.

### US-04 -- Choose one of the six royalty report types

**As a** franchise administrator,
**I want to** pick Report Type 1-6 (Classes Detail, Course Listing, Location
By Base Summary, Location By Item Yr/Mth Summary, Class# Item Yr/Mth,
Satellite Course Listing),
**so that** the output is the exact royalty view I need.

**Acceptance criteria**

1. A blank type is rejected: "Report Type must not be blank !".
2. Values outside 1-6 are rejected: "Report Type must be 1 to 6 only !".
3. The chosen type is handed to the report producer unchanged on accept.

---

## Epic E3 -- Entitlement boundaries

### US-05 -- See satellite-course options only when entitled

**As a** head-office user,
**I want** the special options "5. Royalty By Class#, Item Yr/Mth" and
"6. Royalty By Satellite Course Listing" to appear only for users entitled to
franchise 100's satellite-course royalty data,
**so that** ordinary franchise users are not offered reports they should not
run.

**Acceptance criteria**

1. When my royalty records include the franchise-100 record, both legend
   lines are displayed.
2. When they do not, both lines are hidden.
3. (Known gap, acknowledged) The screen still *accepts* typed values 5 and 6
   even when the lines are hidden -- the gate is visibility only; any real
   enforcement would have to live in the report producer, whose source is not
   staged (Unable to determine from source code.).

---

## Epic E4 -- Acting on the request

### US-06 -- Accept and get the report produced

**As a** franchise administrator,
**I want** F7 (Cmd 07 = Accept) to produce my royalty report immediately in my
own session,
**so that** I get the output without a separate batch booking step.

**Acceptance criteria**

1. With all checks passed, F7 calls the royalty report producer SFC714CL with
   exactly three values: the franchise id (as 3 characters), the year/month
   (as 6 characters), and the report type.
2. The call runs inside my interactive job -- no batch job is submitted and no
   job-queue message is displayed by this module's controller.
3. After the call the screen program ends: one accepted request per opening
   of the screen; for another franchise I must re-enter the module.
4. What the producer outputs (spooled report name, layout, data selection) is
   Unable to determine from source code -- SFC714CL is not staged.

### US-07 -- Leave the screen cleanly, or refresh it

**As a** franchise administrator,
**I want** F1 (Cmd 01 = Return) to abandon my request at any moment, and the
other keys to refresh safely,
**so that** mistakes have no consequence.

**Acceptance criteria**

1. F1 exits immediately at any point -- no validation, no message, no report
   call, nothing left behind (the module writes no files).
2. F2/F3/F5/F9 and Enter are enabled keys with no dedicated action: they
   re-display the screen; if the current entry is invalid, the first failed
   rule's message is shown while doing so.
3. The printed legend "Roll keys To Page" exists, but the screen has a single
   format and no roll behaviour is traceable in the program.

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-001, BR-002 | SFC713CL.CLP lines 20-23, 29; SGM580.rpg |
| US-02 | BR-004, BR-005, BR-006 | SFC713.RPG lines 98-117 |
| US-03 | BR-007, BR-008 | SFC713.RPG lines 76-96 |
| US-04 | BR-009 | SFC713.RPG lines 119-145 |
| US-05 | BR-003 | SFC713.RPG lines 33-36, 47-50; SFC713FM.DSPF lines 79-83 |
| US-06 | BR-011, BR-012, BR-015 | SFC713.RPG lines 147-162; SFC713CL.CLP (no SBMJOB) |
| US-07 | BR-010, BR-013 | SFC713.RPG lines 70-74, 151; SFC713FM.DSPF lines 9-20 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC713CL_LicenseeSatellite_Royalty_Report*

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Royalty Report

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Royalty Report (SFC713CL / SFC713)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC/SCSRC (staged folder SFC713CL_LicenseeSatellite_Royalty_Report)
> **Physical Files:** SFCMST, SFRUAL, MENUCTL (read); INVDAT (read inside DAT508); MENUPRF/SCHUSR/SCHUAL/SCHPAL (read inside SGM580); SFC713FM is a display file (not an entity). No file is written.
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
| SCHOOL_USER | MENUPRF + SCHUSR + SCHUAL + SCHPAL (all inside SGM580) | AS/400 profile -> internal user number | Entry authorisation; the internal user number keys every franchise check |
| FRANCHISE | SFCMST (layout **not staged**) | Franchise id (3 digits, field FID) | Licensee/Satellite master: existence test + description shown on screen (SFFRDS) |
| FRANCHISE_ROYALTY_RECORD | SFRUAL (layout **not staged**) | Keyed as coded: (internal user number, franchise id) | Entitlement gate: the user may only use franchises that have a royalty record under their user number |
| SATELLITE_COURSE_ENTITLEMENT | Same file SFRUAL -- the record with franchise id 100 | (internal user number, 100) | Presence unlocks report types 5 and 6 on screen; absence hides the two legend lines |
| MENU_CONTROL | MENUCTL (record 1, layout staged in _SUBPROGRAMS) | Control record 1 | Screen header caption (CTLCTR) and footer legend (CTLSCR) |
| SYSTEM_DATE | INVDAT (record 1, read by utility DAT508) | Record 1 | Display date with century on the screen |
| REPORT_REQUEST | (no physical file -- parameter set handed to SFC714CL) | n/a | Franchise id (char 3) + year/month (char 6) + report type, in-job call |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image not produced in this markdown-only pass.

```mermaid
erDiagram
    SCHOOL_USER ||--o{ FRANCHISE_ROYALTY_RECORD : "royalty records allocated to the user number"
    FRANCHISE ||--o{ FRANCHISE_ROYALTY_RECORD : "franchise id referenced by royalty records"
    SCHOOL_USER ||--o| SATELLITE_COURSE_ENTITLEMENT : "record with id 100 unlocks options 5 and 6"
    SCHOOL_USER ||--o{ REPORT_REQUEST : "one accepted request per screen run"
    FRANCHISE ||--o{ REPORT_REQUEST : "one franchise per request"
    MENU_CONTROL ||--o| REPORT_REQUEST : "caption lines shown on the selection screen"
    SYSTEM_DATE ||--o| REPORT_REQUEST : "display date with century"

    SCHOOL_USER {
        string PROFILE "signed-on AS/400 user id"
        numeric USRSCH "internal user number from MENUPRF"
        numeric USRLVL "school access level from SCHUAL"
        numeric PRGLVL "program access level from SCHPAL"
    }

    FRANCHISE_ROYALTY_RECORD {
        numeric USER_KEY "internal user number, key part"
        numeric FR_KEY "franchise id, key part"
        string REST "remainder of layout not staged"
    }

    SATELLITE_COURSE_ENTITLEMENT {
        numeric USER_KEY "internal user number"
        numeric FR_KEY "constant 100 in the program klist"
    }

    FRANCHISE {
        numeric FID "franchise id 3 digits"
        string SFFRDS "40-char description shown on screen"
    }

    REPORT_REQUEST {
        string FIDC "franchise id as 3 characters"
        string RYYMMC "royalty year-month as 6 characters"
        string RTYPE "report type 1 to 6"
    }

    MENU_CONTROL {
        string CTLCTR "header caption 40 chars"
        string CTLSCR "footer legend 78 chars"
    }

    SYSTEM_DATE {
        string D8DATE "system date ddmm-yyyy with century"
    }
```

## 3. Entity Definitions

### 3.1 SCHOOL_USER (MENUPRF / SCHUSR / SCHUAL / SCHPAL via SGM580)

The signed-on profile is resolved by the shared gate SGM580: it must exist in
the user master (MENUPRF -> internal number), be a school user (SCHUSR), carry
a school access level (SCHUAL), and meet the program level for 'SFC713'
(SCHPAL). The internal user number is the only identity value SFC713 ever
sees (single *ENTRY parameter INNUMB). The module itself never reads these
files; SGM580 does.

### 3.2 FRANCHISE (SFCMST)

The Licensee/Satellite master, chained by the 3-digit franchise id (FID). A
hit supplies the 40-character description (SFFRDS) displayed in pink beside
the id -- the display field shares the name of the file field, so a successful
read makes the description appear without an explicit move. The DDS of SFCMST
is not staged: attribute list "Unable to determine from source code." A second
startup chain with FID=0 exists in the source; its result is never inspected.

### 3.3 FRANCHISE_ROYALTY_RECORD (SFRUAL)

The royalty file is the module's entitlement table: keyed CHAIN with the
2-field key list (internal user number, franchise id). No record for the
entered franchise = "not authorised" (ERR,9). The name suggests franchise
royalty data; whether the record also carries royalty amounts or settings is
"Unable to determine from source code." (layout not staged, CHAIN may be a
partial key).

### 3.4 SATELLITE_COURSE_ENTITLEMENT (SFRUAL record for franchise id 100)

At program start the same file is chained with the constant franchise id 100
under the current user number. Found: internal flag 17 on -> the legend lines
for report types 5 and 6 are shown. Not found: they stay hidden. Business
meaning of id 100 (a pseudo-franchise for satellite courses) is suggested by
the source comment "Allow to print Royalty By Satellite Course Listing"; full
semantics "Unable to determine from source code."

### 3.5 MENU_CONTROL (MENUCTL)

Record 1 is chained once at start; CTLCTR/CTLSCR captions appear at the top
and bottom of the screen. Managed outside this module.

### 3.6 SYSTEM_DATE (INVDAT via DAT508)

Utility DAT508 chains INVDAT record 1 and returns the current system date as
ddmm-yyyy (with century) via DAT505/DATCHG; the screen displays it with the
edit word '  /  /    '.

### 3.7 REPORT_REQUEST (logical)

On F7 the program converts the numeric franchise id to 3 characters and the
year/month to 6 characters and CALLs SFC714CL (franchise id, year/month,
report type) in the same job. No spool file, work file or parameter file is
written by this module -- the hand-off is the call itself. SFC714CL is not
staged.

## 4. Relationship Descriptions

- SCHOOL_USER owns FRANCHISE_ROYALTY_RECORD rows; an entered franchise is
  accepted only when one of the user's rows carries that franchise id.
- SATELLITE_COURSE_ENTITLEMENT is a special FRANCHISE_ROYALTY_RECORD (id 100);
  its presence toggles the visibility of report types 5 and 6 (not their
  validation -- see Key Design Note 2).
- FRANCHISE must contain the entered id for the request to be accepted, and
  supplies the on-screen name.
- Exactly one REPORT_REQUEST is produced per accepted screen run; it carries
  one franchise, one month and one report type to SFC714CL.

## 5. Key Design Notes

1. The module is a pure reader: no INSERT/UPDATE/DELETE anywhere; the only
   external effect is the in-job CALL of SFC714CL.
2. Entitlement (SFRUAL) and existence (SFCMST) are enforced for the franchise,
   but the satellite-course entitlement gates only the screen legends --
   report-type validation accepts 5/6 for every user.
3. The "user number + franchise id" CHAIN doubles as both data check and
   authorisation check; the error text (ERR,9) frames it as authorisation.
4. MENUPRF/SCHUSR/SCHUAL/SCHPAL/INVDAT are accessed only inside shared
   utilities (SGM580, DAT508) -- they are listed for completeness of the data
   picture this module depends on.

## 6. Known Gaps and Migration Notes

- SFCMST and SFRUAL DDS not staged: field lists, additional keys and record
  semantics are "Unable to determine from source code." A rebuild must
  confirm the real SFRUAL key before assuming (user, franchise) is complete.
- SFC714CL not staged: whether the report producer re-validates the
  satellite-course entitlement (types 5/6) or the royalty data for the month
  cannot be proven here.
- In a rebuild, model the entitlement explicitly (user <-> franchise grants)
  instead of piggy-backing on royalty-record existence, and enforce report
  type 5/6 server-side.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this markdown-only pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC713CL.CLP, SFC713.RPG, SFC713FM.DSPF); column-7 comment rule applied; no images rendered in this pass. |

## 10. Validation Rules

Evaluated in this order on every screen pass except the F1 exit; the first
failure writes the ERROR line, sets its highlight indicator and re-displays.

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | RYYMM | RYYMM IFEQ 0 | ERR,1 Royalty Processing Yr/Mth must not be blank ! | 21 |
| V2 | RYYMM | CHKMM = last 2 digits; IFGT 12 | ERR,4 Month cannot be greater than 12 ! | 21 |
| V3 | RYYMM | CHKMM IFEQ *ZERO | ERR,5 Month cannot be equal to 0 ! | 21 |
| V4 | FID | FID IFEQ 0 | ERR,6 Franchise ID cannot be zero ! | 23 |
| V5 | FID | KUAL1 (INNUMB, FID) CHAIN SFRUAL must hit | ERR,9 You are not authorised to access this Id.Pls check. | 23 |
| V6 | FID | FID CHAIN SFCMST must hit (SFFRDS blanked on miss) | ERR,7 Franchise ID doest not exist,pls check ! | 23 |
| V7 | RTYPE | RTYPE IFEQ *ZERO | ERR,2 Report Type must not be blank ! | 22 |
| V8 | RTYPE, flag 17 OFF | IFEQ chain 1/2/3/4/5/6 must match one | ERR,3 Report Type must be 1 to 6 only ! | 22 |
| V9 | RTYPE, flag 17 ON | IFLT 1 ORGT 6 must be false | ERR,8 Report Type must be 1 to 6 only ! | 22 |

Deliberate non-checks (verified absent from the 173-line source): no year
validation, no real-calendar-date check via a date utility, **no
future-month rule** (siblings SFC712/SFC703 have one), no check that royalty
data exists for the chosen month, and no coupling between flag 17 and the
legal set of RTYPE values (V8/V9 accept the identical set 1..6).

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Royalty report request | RYYMM + FID + RTYPE -> SFC714CL parameters | one per invocation |
| Licensee/Satellite (franchise) | SFCMST record; SFFRDS description on screen | layout not staged |
| Franchise entitlement | SFRUAL record (user number, franchise id) | existence == authorisation |
| Satellite-course entitlement | SFRUAL record (user number, 100) | flag 17; legend visibility only |
| Report type catalogue 1-6 | hard-coded legend lines in SCRN1 | names verbatim in section 15 |
| Screen identity block | MENUCTL record 1 + DAT508 date + TIME | BR-014 |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFC713FM | DSPF | EXFMT | the screen (SCRN1) |
| SFCMST | PF (DDS **not staged**) | IF, keyed CHAIN (FID) | franchise master; supplies SFFRDS description |
| SFRUAL | PF/LF (DDS **not staged**) | IF, keyed CHAIN (KUAL, KUAL1) | franchise royalty records; entitlement gate + flag-100 test |
| MENUCTL | PF (staged _SUBPROGRAMS) | IF, CHAIN record 1 | CTLCTR/CTLSCR captions |
| INVDAT | PF | read inside DAT508 (record 1) | system date control record |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL | PF (staged _SUBPROGRAMS) | read inside SGM580 | user master / school user / access levels |

No file is opened for update anywhere in this module.

### 12.2 Key relationships

See section 9A (embedded ERD). In one line: SGM580 turns the profile into the
internal user number (INNUMB); SFRUAL is chained by (INNUMB, franchise id)
for both the 100-availability test and the per-request entitlement test;
SFCMST is chained by franchise id for existence and the description.

### 12.3 MENUCTL (staged DDS, abridged)

RMENUCTL: CTLNAM(40), CTLCTR(40 "SYSTEM NAME CENTERED"), CTLSHT(10),
CTLSCR(78 "SCREEN NAME"), CTLUS1..CTLUS5(10 each). Record 1 is chained; the
DSPF fields CTLCTR/CTLSCR reference these (DSPF line 24 uses
REFFLD(CTLCTR MENUCTL)).

### 12.4 SFCMST / SFRUAL (not staged)

Field inventory "Unable to determine from source code." Observable from the
RPG/DSPF: SFCMST is keyed by the 3-digit numeric franchise id and contains a
field named SFFRDS (40 characters, the franchise description displayed in
pink); SFRUAL accepts a CHAIN with the 2-field key list (INNUMB 5 0, franchise
id 3 0) -- whether the physical key is exactly these two fields or a longer
key addressed by partial-key CHAIN cannot be proven from staged material.

### 12.5 ERR message array

E-spec `ERR 1 15 60` -- 15 elements of 60 characters. The source tail (lines
163-173: an O-spec comment banner, a `**` divider, then nine 62-character
lines) carries the populated elements; the 2-digit number at the end of each
line is the element position (ERR,1..ERR,9). This is the house idiom shared by
the whole SFC/SST family (identical structure in staged SFC712.RPG and
SFC703.RPG); the calculation specs reference the elements by ERR,n.

## 13. Data Flow

1. Profile (RTVUSRPRF) -> SGM580 -> internal user number -> SFC713 INNUMB.
2. INNUMB + constant 100 -> SFRUAL CHAIN -> flag 17 -> legend visibility.
3. MENUCTL record 1 -> CTLCTR/CTLSCR; DAT508 (INVDAT) -> SCDATE; TIME -> clock.
4. Panel entry RYYMM/FID/RTYPE -> validation chain (V1-V9); failures stay on
   the panel with one red message line.
5. FID -> SFRUAL entitlement + SFCMST existence (SFFRDS back to the screen).
6. F7: (FIDC char 3, RYYMMC char 6, RTYPE) -> CALL SFC714CL in-job -> LR.
   Everything after that call: "Unable to determine from source code."

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, MSGLOC(24), PRINT, CHGINPDFT, ROLLUP(88)
ROLLDOWN(89)):

- Row 1: 'SFC713' (white) + CTLCTR caption (reverse image, via REFFLD to
  MENUCTL) at col 18; 'Date:' + SCDATE (8Y, yellow, highlighted,
  EDTWRD('  /  /    ')) at col 65/71. Row 2: title "Licensee/Satellite
  Royalty Report" (reverse image) at col 18; 'Time:' + TIME built-in (yellow).
- Row 6: "Royalty Processing Yr/Mth:" + RYYMM (6Y 0, turquoise, EDTCDE(Z),
  RI+PC under ind 21). Row 8: "Licensee/Satellite Id....:" + FID (3Y 0, TRQ,
  EDTCDE(Z), RI+PC under ind 23) + SFFRDS (40A, pink, col 39). Row 10:
  "Report Type..:" + RTYPE (1Y 0, TRQ, EDTCDE(Z), RI+PC under ind 22).
- Legend rows 12-17 (col 22), colours as coded: 12 "1. Royalty By Classes
  Detail" (green); 13 "2. Royalty By Course Listing" (green); 14 "3. Royalty
  By Location By Base (Summary)" (pink); 15 "4. Royalty By Location By Item
  Yr/Mth (Summary)" (blue); 16 "5. Royalty By Class#, Item Yr/Mth" (green,
  only with indicator 17); 17 "6. Royalty By Satellite Course Listing"
  (green, only with indicator 17).
- Row 19: ERROR (60A, red). Row 21: CTLSCR footer (white, underline). Row 22:
  "Cmd 01 = Return" (white, col 2), "Cmd 07 = Accept" (red, col 34), "Roll
  keys To Page" (green, col 63).
- Enabled keys: CF01 CF02 CF03 CF05 CF07 CF09 + roll up/down. Only F1 and F7
  have program logic; F2/F3/F5/F9 land in the validate-and-redisplay loop;
  the roll keys have no single-format effect that is traceable in the program
  (impact: Unable to determine from source code.).
- Screen legend wording "Cmd 01/07" is the house notation for F1/F7:
  *INKA = F1, *INGK = F7 (no letter O indicator exists).

## 15. Reports

The program itself prints nothing. The six report types the screen can
request (legend text verbatim): 1 "Royalty By Classes Detail", 2 "Royalty By
Course Listing", 3 "Royalty By Location By Base (Summary)", 4 "Royalty By
Location By Item Yr/Mth (Summary)", 5 "Royalty By Class#, Item Yr/Mth", 6
"Royalty By Satellite Course Listing". Which files SFC714CL reads, its print
file(s), layout and headers are "Unable to determine from source code." (the
member is not staged). The H-spec note "To include Book Used in the lisitng"
(10 Aug 2011) refers to a change not observable in this selection program --
presumably inside the report producer (that attribution is inference; the
change itself is recorded in section 13 of the wiki, history).

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | in: 'SCH', profile, min level 1, PRGNM 'SFC713'; out: internal user number (&INNBR), user level, special level, CANCOD 'OK'/'NO' |
| SFC714CL | CALL from RPG (**in-job, synchronous**) | FIDC char(3), RYYMMC char(6), RTYPE (1-digit type); NOT STAGED -- semantics Unable to determine from source code |
| DAT508 | CALL (RPG) | returns D8DATE (ddmm-yyyy system date from INVDAT record 1 via DATCHG/DAT505) |
| (no SBMJOB / MSGJOBQ / MENU16/OPTIONS) | -- | the staged path never submits a batch job |

### 16.2 Display Files

SFC713FM -- SCRN1 (section 14). SGM580's own screen file (SGM580FM) may appear
when the auth check fails; it belongs to the utility.

## 17. Error Handling

- Validation failures: one 60-char red ERROR line at row 19 + RI/PC
  highlighting on the offending field (ind 21/22/23) + GOTO START. Indicators
  21-27 and the message are cleared each pass (MOVEA '0000000' *IN,21).
- The ERR array has 15 slots; only 1-9 are populated; ERR,3/ERR,8 duplicate
  one text across the two mutually-exclusive branches (23.2).
- Auth failure is presented by SGM580 (its own screen/messages); the
  controller only checks CANCOD <> 'OK' and quits -- no message of its own.
- No escape-message handling, no *PSSR logic, no CL monitor: an escape in the
  SFC714CL call surfaces as the standard system error message in the user's
  job. Nothing persistent can be left behind (no files are written).

## 18. Security

- **Entry gate (staged, exact):** SGM580 with user group 'SCH', MINLVL 1,
  PRGNM 'SFC713' (matches the program name; no cross-naming quirk in this
  CLP). Rejected users see only SGM580's own presentation.
- **Identity:** internal user number from MENUPRF (returned in the CLP
  variable passed to the RPG). Never re-checked afterwards.
- **Data scope:** SFRUAL existence for (user number, franchise id) -- framed
  by the message as authorisation (ERR,9); plus SFCMST existence.
- **Gap:** report types 5/6 are gated by visibility, not by validation
  (23.1); direct CALL of SFC713 with a hand-made user number would bypass the
  SGM580 gate exactly as in every family member of this vintage -- object
  authority is the only protection (as with rule 10.4 modules, but here the
  sanctioned path does include the gate).

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S No 677] --> CLP[SFC713CL]
  CLP --> S580[SGM580 authority gate]
  S580 --> MPR[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> PGM[SFC713]
  PGM --> DSP[SFC713FM SCRN1]
  PGM --> SFR[(SFRUAL)]
  PGM --> SFC[(SFCMST)]
  PGM --> MCT[(MENUCTL)]
  PGM --> D508[DAT508 system date]
  D508 --> INV[(INVDAT)]
  D508 --> D505[DAT505]
  D508 --> DCHG[DATCHG]
  PGM --> R14[SFC714CL in-job report producer NOT STAGED]
```

Figure 3 -- call hierarchy (not rendered in this markdown-only pass).

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S677c [S677 components]
    CLP[SFC713CL]
    PGM[SFC713]
    DSP[SFC713FM]
  end
  PGM --> DSP
  PGM --> SFR[(SFRUAL)]
  PGM --> SFC[(SFCMST)]
  PGM --> MCT[(MENUCTL)]
  CLP --> AUTH[SGM580]
  AUTH --> PF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  PGM --> D508[DAT508]
  D508 --> INV[(INVDAT)]
  PGM --> R14[SFC714CL NOT STAGED]
```

Figure 2 -- component dependency (not rendered in this markdown-only pass).

## 21. Logical Architecture

A two-artifact OPM pattern of the "authorised enquiry/report front end"
family, but in its simplest form: the CLP is a pure auth wrapper (no member
lifecycle, no job submission), the RPG is a pure collect-and-validate form,
and report production is a **synchronous in-job subroutine call** rather than
a submitted batch job. All business data access is read-only keyed CHAINs;
authorisation is split between the shared gate (who may enter) and SFRUAL
existence (which franchises a user may use). The franchise-100 flag is the
only "feature flag" mechanism in the module -- a data-driven UI hint with no
server-side enforcement in this program.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded ERD) | mermaid only |

## 23. Technical Observations

### 23.1 Satellite-course gate is cosmetic
Indicator 17 (SFRUAL record for franchise 100) controls only the visibility
of legend lines 5/6 (DSPF lines 79-83). The validation branches are
functionally identical (V8 and V9 both accept exactly 1..6), so any user can
submit report type 5 or 6 while the lines are hidden. Enforcement, if any,
would have to live in SFC714CL -- "Unable to determine from source code."

### 23.2 Duplicate error text on mutually exclusive branches
ERR,3 and ERR,8 carry the same text "Report Type must be 1 to 6 only !". The
N17-branch (IFEQ/OREQ chain) and the 17-branch (IFLT/ORGT) implement the same
rule twice with different message elements -- a redundant dual check, almost
certainly accreted when report types 5/6 were added (the '|' and 16065 marks
sit exactly on these lines).

### 23.3 Weak year/month validation
Only the month part is checked (>12, =0). There is no year sanity check, no
calendar-date validation via the family date services, and -- uniquely among
its staged siblings -- no future-month check (SFC712: "Item Yr/Mth not allow
for future month !"; SFC703: "Payroll YYYYMM not allow for future month !").
Values such as 000001 or 999912 pass this screen.

### 23.4 Dead code inventory
(a) SDS subfields QPROG/QPARMS/QJOBN/QUSER mapped, never used; (b) HAVREC
initialised ('0') and never referenced; (c) the "current month" derivation
YM1/YM2/MM/CURYM/CURYM1 is never used -- and would be wrong even if it were:
SCDATE is ddmm-yyyy from DAT508, so the MOVE/MOVEL chain builds DDMMDD, not
YYYYMM; (d) KLIST RTRKEY (RYYMM, FID) is defined but no CHAIN/SETLL uses it;
(e) start-up `FID CHAIN SFCMST` with FID=0 -- result indicator never checked;
(f) CLP variables &FLAG, &INCNTR, &NAME, &CMD never used; (g) E-array elements
ERR,10..ERR,15 unpopulated. None changes behaviour; all are maintenance smells.

### 23.5 F3 and roll keys are enabled but inert
CF03 is on the format, yet *INC is never tested -- F3 does NOT exit (unlike
most sibling screens); F1 is the only exit. CF02/CF05/CF09 behave as
refresh-with-validation. ROLLUP(88)/ROLLDOWN(89) plus the "Roll keys To Page"
legend sit on a single-format file with no roll logic -- observable effect:
Unable to determine from source code.

### 23.6 One request per invocation
The F7 path calls SFC714CL and falls into END+LR; there is no way to request a
second report from the same screen session, and no loop-back even if the call
were removed. Whether this was intended as "run once" design or an oversight
is Unable to determine from source code.

### 23.7 Column-7 / change-marker audit
SFC713.RPG: 173 lines; 47 lines carry '*' in column 7 (comments); 0 lines
carry '-' in column 7. Active-code marks that must NOT be read as comments:
'*' variants in columns 1-6 do not occur here, but the file carries 5-character
date marks "16065"/"15066" in columns 1-5 (lines 18, 33, 40, 102, 109, 124,
129, 130, 136, 137, 144 -- the 160615 satellite-course and 150616 report
type 5/6 changes), '|' marks in columns 1-4 (lines 34-39, 103-108, 138-143),
and 19 non-ASCII annotation bytes (raw 0x9A/0x88) in column 5 or 2 (lines 1,
4-15, 20, 22, 56, 68, 69, 161). All such lines were treated as ACTIVE code.
SFC713CL.CLP (31 lines) and SFC713FM.DSPF (83 lines) are pure ASCII. In
Appendix B the 19 non-ASCII bytes are rendered as '?'.

### 23.8 Source-text quirks kept verbatim
Header "Print Licensee/Satellite Royalty Listig" and "include Book Used in
the lisitng" (typos), ERR,7 "Franchise ID doest not exist,pls check !",
title literal split as "Rep-" + "ort" across two DSPF continuation lines.
The exact menu option number is from the module reference CSV, not from the
staged code.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC713CL | CLP | Available (SCSRC, staged folder) | controller / auth gate |
| SFC713 | RPG | Available (SCSRC, staged folder) | selection screen |
| SFC713FM | DSPF | Available (SCSRC, staged folder) | screen |
| SGM580 | RPG | Available (_SUBPROGRAMS, SAVED) | school-user authority gate |
| DAT508 | RPG | Available (_SUBPROGRAMS; known-list utility) | system date with century |
| DAT505 | RPG | Available (_SUBPROGRAMS) | date split (inside DAT508) |
| DATCHG | RPG | Staged 3-line placeholder -> Not found (live copy in BIBASSRC/CTLSRC) | date conversion (inside DAT508) |
| INVDAT | PF | Not found (DDS not staged; live system object) | system date record (inside DAT508) |
| MENUPRF | PF | Available (_SUBPROGRAMS) | user master (inside SGM580) |
| SCHUSR | PF | Available (_SUBPROGRAMS) | school user (inside SGM580) |
| SCHUAL | PF | Available (_SUBPROGRAMS) | school access level (inside SGM580) |
| SCHPAL | PF | Available (_SUBPROGRAMS) | program access level (inside SGM580) |
| MENUCTL | PF | Available (_SUBPROGRAMS / CTLSRC) | caption lines |
| SFCMST | PF | **Not found** (DDS not staged) | franchise master |
| SFRUAL | PF/LF | **Not found** (DDS not staged) | franchise royalty records |
| SFC714CL | CLP | **Not found** (not staged, not in _SUBPROGRAMS) | royalty report producer |

No live IBM i search was performed in this offline pass; availability
reflects the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS.
Known-available shared utilities per batch rule 10.5 (SGM580, DATE10, DAT507,
DAT508, DEV500, MENUCTL, MSGJOBQ...) are marked Available even where only a
placeholder copy is staged.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed below. The staged RPG
contains 19 non-ASCII annotation bytes (raw 0x9A / 0x88 in columns 2 and 5);
they are rendered as '?' in this listing. Trailing blanks are trimmed;
otherwise the source is verbatim (CRLF normalised to LF).

### B.1 SFC713CL.CLP (controller, 31 lines)

```
/*===================================================================*/
             PGM

             DCL        VAR(&FLAG) TYPE(*CHAR) LEN(1)
             DCL        VAR(&INCNTR) TYPE(*DEC) LEN(8) VALUE(0)
             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&NAME) TYPE(*CHAR) LEN(30)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&CMD) TYPE(*CHAR) LEN(1)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC713')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)

/*===================================================================*/
/*  Retrieve Education User ID                                       */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Business Table                                                  */
/*===================================================================*/

             CALL       PGM(SFC713) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SFC713.RPG (royalty report selection screen, 173 lines)

```
    ?H****************************************************************
     H* Program Name : SFC713                                        *
     H* Written By   : TEECH                                         *
    ?H* MODIFIED ON  : 31 Jan 2011                                   *
    ?H* NOTE         : Print Licensee/Satellite Royalty Listig       *
    ?H*--------------------------------------------------------------*
    ?H* Modified On  : 10 Aug 2011                                   *
    ?H* Modified By  : TeeCH                                         *
    ?H* NOTE         : To include Book Used in the lisitng           *
    ?H*--------------------------------------------------------------*
    ?H* Date    Name      Description                                *
    ?H* 040615  TAYLH     Change Screen Layout                       *
    ?H* 160615            Add Satellite Course listing               *
    ?H* 150616            Add report By Class#, Item Mth             *
    ?H*--------------------------------------------------------------*
     FSFC713FMCF  E                    WORKSTN
     FSFCMST  IF  E           K        DISK
16065FSFRUAL  IF  E           K        DISK
     FMENUCTL IF  E                    DISK
    ?F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    ?E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
16065C           KUAL      KLIST
  |  C                     KFLD           INNUMB
  |  C                     KFLD           ZFID    30
  |  C                     Z-ADD100       ZFID
  |  C*
  |  C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
16065C                     KFLD           FID
     C*
     C                     Z-ADD0         FID
     C                     Z-ADD0         RYYMM
     C                     Z-ADD*ZERO     RTYPE
     C                     MOVEL*ZERO     HAVREC  1
     C*
     C* Allow to print Royalty By Satellite Course Listing
     C                     SETOF                     17
     C           KUAL      CHAINSFRUAL               98
     C  N98                SETON                     17
     C*
     C           FID       CHAINSFCMST               98
     C*
     C           1         CHAINMENUCTL              99
     C*
    ?C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     TIME           TTIME   60
     C                     MOVE SCDATE    YM1     6
     C                     MOVE YM1       YM2     4
     C                     MOVELYM1       MM      2
     C                     MOVELYM2       CURYM   6
     C                     MOVE MM        CURYM
     C                     MOVELCURYM     CURYM1  60
 ?   C*
 ?   C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                GOTO END                        CMD 01
     C*
     C           RYYMM     IFEQ 0
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C* To validate correct YYYYMM keyed in
     C*
     C                     MOVE RYYMM     CHKMM   20
     C*
     C           CHKMM     IFGT 12
     C                     MOVELERR,4     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           CHKMM     IFEQ *ZERO
     C                     MOVELERR,5     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           FID       IFEQ 0
     C                     MOVELERR,6     ERROR
     C                     SETON                     23
     C                     GOTO START
16065C                     ELSE
  |  C           KUAL1     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,9     ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
16065C                     ENDIF
     C*
     C           FID       CHAINSFCMST               98
     C   98                DO
     C                     MOVEL*BLANKS   SFFRDS
     C                     MOVELERR,7     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C           RTYPE     IFEQ *ZERO
     C                     MOVELERR,2     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ELSE
16065C  N17                DO
     C           RTYPE     IFEQ 1
     C           RTYPE     OREQ 2
     C           RTYPE     OREQ 3
     C           RTYPE     OREQ 4
15066C           RTYPE     OREQ 5
15066C           RTYPE     OREQ 6
     C                     ELSE
     C                     MOVELERR,3     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
16065C                     ENDDO                           Do N17
16065C   17                DO
  |  C           RTYPE     IFLT 1
  |  C           RTYPE     ORGT 6
  |  C                     MOVELERR,8     ERROR
  |  C                     SETON                     22
  |  C                     GOTO START
  |  C                     ENDIF
16065C                     ENDDO                           Do 17
     C                     ENDIF
     C*
     C           RTRKEY    KLIST
     C                     KFLD           RYYMM
     C                     KFLD           FID
     C*
     C  NKG                GOTO START
     C*
     C                     MOVELFID       FIDC    3
     C                     MOVELRYYMM     RYYMMC  6
     C*
     C                     CALL 'SFC714CL'
     C                     PARM           FIDC
     C                     PARM           RYYMMC
     C                     PARM           RTYPE
     C*
 ?   C           END       TAG
     C                     SETON                     LR
     O*=====================================================================
**
         Royalty Processing Yr/Mth must not be blank !      01
                  Report Type must not be blank !           02
             Report Type must be 1 to 6 only !              03
             Month cannot be greater than 12 !              04
             Month cannot be equal to 0 !                   05
             Franchise ID cannot be zero !                  06
             Franchise ID doest not exist,pls check !       07
             Report Type must be 1 to 6 only !              08
 You are not authorised to access this Id.Pls check.        09
```

### B.3 SFC713FM.DSPF (display file, 83 lines)

```
     A*%%TS  SD  20160615  140611  TAYLH       REL-V7R1M0  5770-WDS
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT
     A                                      MSGLOC(24)
     A                                      PRINT
     A                                      ROLLUP(88)
     A                                      ROLLDOWN(89)
     A*  91/05/15  09:42:41    VINCENT     REL-R03M00  5728-PW1
     A*            13:19:47    QPGMR       REL-R08M00  5714-UT1
     A          R SCRN1
     A*%%TS  SD  20160615  140611  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF03
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF05
     A                                      CF09
     A                                      KEEP
     A                                  1  2'SFC713'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'    Licensee/Satellite Royalty Rep-
     A                                      ort   '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 63'Roll keys To Page'
     A                                      COLOR(GRN)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 19 11COLOR(RED)
     A                                 22 34'Cmd 07 = Accept'
     A                                      COLOR(RED)
     A                                  6  7'Royalty Processing Yr/Mth:'
     A                                      COLOR(WHT)
     A                                 10  7'Report Type..:'
     A                                      COLOR(WHT)
     A                                 13 22'2. Royalty By Course Listing '
     A                                      COLOR(GRN)
     A                                 14 22'3. Royalty By Location By Base (Su-
     A                                      mmary)'
     A                                      COLOR(PNK)
     A            RTYPE          1Y 0B 10 22EDTCDE(Z)
     A                                      COLOR(TRQ)
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A            RYYMM          6Y 0B  6 34COLOR(TRQ)
     A                                      EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                 15 22'4. Royalty By Location By Item Yr/-
     A                                      Mth (Summary)'
     A                                      COLOR(BLU)
     A                                  8  7'Licensee/Satellite Id....:'
     A                                      COLOR(WHT)
     A            FID            3Y 0B  8 34COLOR(TRQ)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            SFFRDS        40A  O  8 39COLOR(PNK)
     A                                 12 22'1. Royalty By Classes Detail'
     A                                      COLOR(GRN)
     A  17                             16 22'5. Royalty By Class#, Item Yr/Mth'
     A                                      COLOR(GRN)
     A  17                             17 22'6. Royalty By Satellite Course Lis-
     A                                      ting'
     A                                      COLOR(GRN)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-8 prompt (col-7 comment rule, exact 9A heading, ASCII/LF/no-BOM, markdown-only) | 2026-12-20 | Generated for S677 from staged sources SFC713CL.CLP / SFC713.RPG / SFC713FM.DSPF; no rendered images, no docx; mermaid fenced blocks for all figures; standalones embedded verbatim in sections 8, 9, 9A. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu (S No 677) | SFC713CL | CALL | entry |
| SFC713CL | SGM580 | CALL | always, before the screen |
| SGM580 | MENUPRF, SCHUSR, SCHUAL, SCHPAL, MENUCTL, DATE10 | file/CALL (inside utility) | during the check |
| SFC713CL | SFC713 | CALL (in-job) | only when SGM580 returns 'OK' |
| SFC713 | SFC713FM (SCRN1) | EXFMT | every panel pass |
| SFC713 | SFRUAL | keyed CHAIN | start-up (user+100) and per pass (user+FID) |
| SFC713 | SFCMST | keyed CHAIN | start-up (FID=0, unchecked) and per pass (FID) |
| SFC713 | MENUCTL | CHAIN record 1 | start-up |
| SFC713 | DAT508 | CALL | start-up |
| DAT508 | INVDAT, DATCHG, DAT505 | file/CALL (inside utility) | inside the date call |
| SFC713 | SFC714CL | CALL (in-job, synchronous) | F7 only, after all validations pass |
