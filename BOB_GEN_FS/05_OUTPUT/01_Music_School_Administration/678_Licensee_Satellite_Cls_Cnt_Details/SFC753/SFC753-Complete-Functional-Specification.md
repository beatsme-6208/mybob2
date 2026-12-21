# SFC753 -- Licensee/Satellite Class Count Details
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Licensee/Satellite Class Count Details** (menu S678) is a print-request screen
for the franchise (licensee/satellite) monthly reporting family. The user enters
one 3-digit Licensee/Satellite Id, a Processing Yr/Mth (YYYYMM) and a Report Type
(A=Active, P=Process, V=Voided, blank=All), and presses F7 (Cmd 07 = Accept). The
panel validates every input, confirms the outlet exists in the franchise master
`SFCMST` (echoing its name), confirms that monthly data for that year/month
exists in `SFRDTL`, and then calls the detail program `SFC754` **in the same
job** with the three values. The controller `SFC753CL` gates entry through the
family authorization program `SGM580` (group 'SCH', minimum level 1, PRGNM
'SFC753') and pre-declares the print override `OVRPRTF FILE(SFC754RP)
PAGESIZE(*N 180) CPI(12)` so the listing runs off 180 columns wide at 12 CPI.

**No batch job is submitted.** The staged CLP contains no SBMJOB and no MSGJOBQ:
the whole run is synchronous in the interactive job's spool.

`SFC754` and its print file `SFC754RP` are **not staged** -- the content of the
class-count detail listing (files read, A/P/V filtering, print layout) is
"Unable to determine from source code." The physical files `SFCMST` and
`SFRDTL` are likewise not staged; only their use from this program is
documentable.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SFC753CL.CLP | 32 | Controller: SGM580 auth gate, SFC754RP print override, call to the panel |
| SFC753.RPG | 128 | Selection panel: MENUCTL captions, DAT508 header date, input validation, SFCMST/SFRDTL existence checks, in-job dispatch of SFC754 |
| SFC753FM.DSPF | 71 | Display file: SCRN1 (single record format) |

Column-7 audit ground truth (project rule: a line is a comment only if column 7
is '*' or '-'): SFC753.RPG 128 lines, column-7 '*' = 37 comment lines, column-7
'-' = 0. Eleven non-ASCII bytes (10 x 0x9A, 1 x 0x88) sit in the sequence-number
area (columns 1-5) of lines 1, 4-9, 14, 16, 36 and 48 -- all of which are
column-7 comment lines, so no active statement is hidden and no active line is
a comment. SFC753CL.CLP: 32 lines, 7 comment lines, 0 non-ASCII bytes.
SFC753FM.DSPF: 71 lines, 7 column-7 '*' history comments, 0 non-ASCII bytes.

### 1.2 Scope

In scope: the authorization gate, the panel's inputs, validation order and
messages, the existence checks against SFCMST/SFRDTL, the print-override
contract, and the F7 dispatch. Out of scope / not traceable: SFC754 itself,
SFC754RP's layout, and the record structures of SFCMST/SFRDTL -- all unstaged;
where those internals matter this document states: "Unable to determine from
source code."

## 2. Program Overview

### 2.1 SFC753CL (CLP, controller, 32 lines)

1. Declares 12 variables (lines 4-15); `&PRGNM` carries the constant 'SFC753'
   (line 13) and `&MINLVL` is packed 1-digit value 1 (line 6). `&FLAG` (line 4)
   and `&NAME` (line 7) are declared but never used (dead declarations).
2. `RTVUSRPRF RTNUSRPRF(&ASUSR)` puts the signed-on profile into &ASUSR (line 20).
3. Authorization: `CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
   &PRGNM &CANCOD &STRNUM &SPELVL)` (lines 21-22). Per the staged SGM580 entry
   PLIST these are: user group, AS/400 id, min access level, OUT JDA user id
   (into &INNBR), OUT access level, program name, cancel code, school number
   slot, special level slot.
4. `IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))` -- any other reply skips
   everything (line 23).
5. Accept path: `OVRPRTF FILE(SFC754RP) PAGESIZE(*N 180) CPI(12)` (line 29),
   then `CALL PGM(SFC753) PARM(&INNBR)` (line 30). END label: plain ENDPGM
   (line 32) -- no DLTOVR is issued; the overrides end with the invocation
   scope.

**Auth pattern: SGM580, PRGNM = 'SFC753'** -- identical to the program actually
called; no cross-naming quirk in this module (contrast SGM664CL/SGM672CL family
notes). **Batch job: none** -- no SBMJOB, no MENU16 job-queue lookup, no MSGJOBQ;
work runs in-job.

### 2.2 SFC753 (OPM RPG, 128 lines)

| Aspect | Value |
|---|---|
| Files | SFC753FMCF (E WORKSTN); SFCMST (IF E K); SFRDTL (IF E K); MENUCTL (IF E) -- all externally described |
| E-lists | ERR: 1 set, 15 elements x 60 chars (line 15); 8 messages initialized (lines 121-128) |
| SDS | *PROGRAM/QPROG, *PARMS/QPARMS, QJOBN (244-253), QUSER (254-263) -- all defined, none used |
| *ENTRY PLIST | INNUMB 5 0 -- JDA user number from the controller; never referenced afterwards |
| Start-up | Z-ADD 0 FID; Z-ADD 0 RYYMM; MOVEL *BLANK RTYPE; MOVEL *ZERO HAVREC 1 (lines 27-30); FID CHAIN SFCMST (line 32, indicator 98 unchecked -- no-op with FID=0); 1 CHAIN MENUCTL (line 34); CALL 'DAT508' PARM SCDATE (lines 38-39); TIME TTIME (line 41); dead derivation SCDATE -> YM1 -> YM2/MM -> CURYM -> CURYM1 (lines 42-47) |
| Panel loop | START TAG EXFMT SCRN1 (49-50); MOVEA '0000000' *IN,21 (51); blanks ERROR (52); KA exit (54); validations per section 6 |
| Accept | NKG GOTO START (109); KG fall-through: CALL 'SFC754' PARM FID, RYYMM, RTYPE (111-114) |
| Exit | END TAG SETON LR (116-117) |

### 2.3 SFC753FM.DSPF (71 lines)

One record format `SCRN1`: 24x80 *DS3, CHGINPDFT, MSGLOC(24), PRINT (screen
print key), ROLLUP(88)/ROLLDOWN(89), KEEP; function keys CF01 CF02 CF07 CF03
CF05 CF09 enabled (lines 15-20). Header: literal 'SFC753' (1,2 white), CTLCTR
caption from MENUCTL (1,18 reverse image), fixed title " Licensee/Satellite
Class Count Details " (2,18, two-line literal), Date: SCDATE 8Y 0 output with
EDTWRD('  /  /    ') (1,71 yellow highlighted), Time: TIME built-in (2,71
yellow). Body: "Process Yr/Mth:" + RYYMM 6Y 0 (6,28, EDTCDE(Z), TRQ, RI+PC on
21); "Id............:" + FID 3Y 0 (8,28, EDTCDE(Z), TRQ, RI+PC on 23) + SFFRDS
40A pink output (8,32); "Report Type...:" + RTYPE 1A (10,28, yellow, RI+PC on
22) + legend " ( A=Active,P=Process,V=Voided,Blank=All )". Footer: ERROR 60A
red (19,11), CTLSCR caption from MENUCTL (21,2 underline), "Cmd 01 = Return"
(22,2 white), "Cmd 07 = Accept" (22,34 red), "Roll keys To Page" (22,63 green,
vestigial -- nothing pages on this single-format screen).

## 3. Functional Specification

### 3.1 What the module does (business language)

- Prints the class-count detail listing for ONE licensee/satellite outlet for
  ONE processing month.
- Lets the user scope the listing by class status: Active, Process, Voided, or
  all types.
- Guarantees before printing: outlet exists (and shows its name), month is a
  plausible 1-12, and monthly data has actually been generated for that month.
- Runs entirely in the user's interactive job; no scheduling, no queueing.

### 3.2 Inputs (panel fields)

| Field | Name | Format | Required | Rule reference |
|---|---|---|---|---|
| Processing Yr/Mth | RYYMM | 6Y 0 EDTCDE(Z) YYYYMM | yes | BR-04, BR-05, BR-09 (V1-V3, V7) |
| Id | FID | 3Y 0 EDTCDE(Z) | yes | BR-06, BR-07 (V4-V5) |
| Report Type | RTYPE | 1A (A/P/V/blank) | domain-checked | BR-08 (V6) |

### 3.3 Processing (accept path)

With all checks passed, F7 calls SFC754 in-job with (FID, RYYMM, RTYPE). The
listing prints via SFC754RP under the controller's 180-column/12-CPI override.
SFC754 returns, the panel sets on LR and exits -- one accepted request per
invocation (BR-12). What SFC754 reads and prints: "Unable to determine from
source code."

### 3.4 Outputs

- One printed class-count detail listing (spooled in the interactive job). Its
  layout/content are unstaged -- "Unable to determine from source code."
- No database writes; no submitted batch jobs; no work files.

## 4. Logical Application Structure

| Layer | Artifact | Notes |
|---|---|---|
| Menu | option S678 (menu number not confirmed from source) | entry |
| Controller | SFC753CL | SGM580 auth + OVRPRTF + call |
| Presentation | SFC753FM.SCRN1 | single form, KEEP, PRINT |
| Application logic | SFC753.RPG | validation, existence probes, dispatch |
| Data access | SFCMST/SFRDTL/MENUCTL (read-only) | no writes |
| Services | SGM580 (auth), DAT508 (system date) | family utilities |
| Report engine | SFC754 + print file SFC754RP | NOT STAGED |

## 5. Process Flow

```mermaid
flowchart TD
  A[Menu S678] --> B[SFC753CL RTVUSRPRF]
  B --> C{SGM580 returns OK}
  C -->|no| Z1[ENDPGM silent exit]
  C -->|yes| D[OVRPRTF SFC754RP PAGESIZE 180 CPI 12]
  D --> E[CALL SFC753 with JDA user number]
  E --> F[Startup: MENUCTL rec1, DAT508 date, dead pre-reads]
  F --> G[EXFMT SCRN1]
  G -->|F1| Z2[SETON LR return, nothing printed]
  G --> H{Validation chain}
  H -->|month blank or month part invalid| M[ERROR message, indicator, redraw]
  H -->|id zero or id unknown| M
  H -->|type not A P V blank| M
  H -->|no SFRDTL row for month| M
  M --> G
  H -->|all pass| I{F7}
  I -->|other key| G
  I -->|F7| J[CALL SFC754 FID RYYMM RTYPE in-job]
  J --> K[Detail listing spooled 180 columns]
  K --> Z2
```

Figure 1 -- process flow (render separately).

## 6. Decision Logic

| # | Condition | Outcome | Source |
|---|---|---|---|
| D1 | CLP: &CANCOD *NE 'OK' after SGM580 | GOTO END -- no screen, no print | CLP 21-23, 32 |
| D2 | RPG: *INKA (F1) on | GOTO END (SETON LR) | RPG 54, 116-117 |
| D3 | RYYMM = 0 | ERR,1 + indicator 21, redraw | RPG 56-60 |
| D4 | CHKMM (month part) > 12 | ERR,4 + indicator 21, redraw | RPG 64-70 |
| D5 | CHKMM = 0 | ERR,5 + indicator 21, redraw | RPG 72-76 |
| D6 | FID = 0 | ERR,6 + indicator 23, redraw | RPG 78-82 |
| D7 | FID not found in SFCMST (ind 98) | ERR,7 + indicator 23, redraw | RPG 84-90 |
| D8 | RTYPE not one of A/P/V/space | ERR,3 + indicator 22, redraw | RPG 92-100 |
| D9 | RYYMM not found in SFRDTL (ind 98) | ERR,8 + indicator 21, redraw | RPG 102-107 |
| D10 | NKG (F7 not pressed) | redraw | RPG 109 |
| D11 | KG with everything valid | CALL SFC754 (FID, RYYMM, RTYPE), then END | RPG 111-117 |

Indicator map: 21 = RYYMM error (also set by the SFRDTL data-existence failure);
22 = RTYPE error; 23 = FID error. All three drive DSPATR(RI)+DSPATR(PC) on their
field in the DSPF. Result indicators: 98 = CHAIN not found (SFCMST/SFRDTL), 99 =
MENUCTL chain (unchecked). `MOVEA '0000000' *IN,21` clears indicators 21-27
after every EXFMT (line 51). Function keys: *INKA = F1, *INGK = F7 (the screen's
"Cmd 01"/"Cmd 07" legends); CF02/CF03/CF05/CF09 are enabled but untested -- they
act as plain Enter.

## 7. State Transitions

The module keeps no persistent state: nothing is written, nothing is queued.
Lifecycle of one invocation: AUTH (SGM580 'OK' or abort) -> PANEL loop (screen
repeatedly revalidated/reDisplayed; multi-school-style state does not exist) ->
either F1-exit or VALID+F7 -> SFC754 in-job print -> exit (LR on). Indicators
are the only intra-session state and are reset every panel pass.

## 8. Business Rules

# Licensee/Satellite Class Count Details
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S678 | Primary Program: SFC753 | Controller: SFC753CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Licensee/Satellite
Class Count Details** module (menu S678; menu text abbreviated "Licensee/Satellite
Cls Cnt Details"). The module is a selection-and-run screen: the user names one
Licensee/Satellite (a 3-digit franchise outlet ID), a processing year/month, and a
report type (Active / Process / Voided / all), and on F7 the system prints the
class-count detail listing for that outlet and month.

The actual listing is produced by the detail program **SFC754**, called in-job with
(ID, year/month, report type). SFC754 and its print file SFC754RP are **not
staged**: the content of the printed detail is "Unable to determine from source
code." What this module governs is the authorization gate, the selection screen,
all validation, the data-existence guard, and the dispatch of SFC754.

The content is derived strictly from the staged source:

- `SFC753CL.CLP` (controller, 32 lines)
- `SFC753.RPG` (selection panel, 128 lines)
- `SFC753FM.DSPF` (display file, 71 lines, 1 record format: SCRN1)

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

Licensee and Satellite outlets are franchise music schools operated under Yamaha.
Every month their class data is generated and processed (see the sibling modules
S672 "Generate Licensee Monthly Data" and S674/S686 "Process ... Monthly Data").
This module lets a user print the **class count detail** for ONE outlet for ONE
month: enter the Processing Yr/Mth (YYYYMM), the outlet Id, and a Report Type, and
press F7 (the screen legend reads "Cmd 07 = Accept").

Report Type filters which classes are counted, per the on-screen legend
"( A=Active, P=Process, V=Voided, Blank=All )" (SFC753FM.DSPF lines 65-66). How
each value changes the printed output is decided inside SFC754 -- "Unable to
determine from source code."

Before dispatching the job the panel checks that (a) the outlet exists in the
Licensee/Satellite master `SFCMST` and shows its 40-character name in pink, and
(b) monthly data for the entered year/month exists in `SFRDTL`; a month without
data is refused with "Licensee/Satellite data not exist, please check !".

The listing prints through print file `SFC754RP`, overridden by the controller to
180 characters per line, 12 CPI, with no fixed page length (SFC753CL.CLP line 29).
Everything runs synchronously in the user's own job -- there is no batch submission.

Function keys: F1 exits ("Cmd 01 = Return"), F7 accepts and prints. F2, F3, F5 and
F9 are enabled on the screen but have no programmed behaviour; they re-display the
panel after validation (section 4, BR-11).

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S678** (exact
menu number and menu file: Unable to determine from source code.). The menu calls
the controller `SFC753CL`, which authorises the user and then runs the panel
`SFC753`.

**Authorization call.** `SFC753CL` retrieves the signed-on profile
(`RTVUSRPRF RTNUSRPRF(&ASUSR)`, line 20) and calls the family gate:
`CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
&STRNUM &SPELVL)` (lines 21-22) with user group `SCH`, minimum access level 1 and
`&PRGNM = 'SFC753'` -- the program name matches the called program exactly (no
cross-naming quirk). If the returned cancel code is not 'OK' the controller ends
without showing anything (line 23, END at line 32). This follows the standard
SGM580 pattern of the family (compare S651/SPM798); GETUSR is not used here.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to print the class count
  detail for one licensee/satellite outlet for one month.
- **US-02** As a user, I want to choose whether the listing counts Active,
  Process or Voided classes, or all of them.
- **US-03** As a user, I want clear messages when the month, outlet or report
  type is wrong, with the offending field highlighted.
- **US-04** As a user, when I enter an outlet id I want to see its name echoed
  so I know I selected the right outlet.
- **US-05** As a user, I want the system to refuse a month that has no
  licensee/satellite data instead of printing an empty listing.
- **US-06** As a security administrator, only authorised SCH users with the
  required access level must be able to reach this screen.
- **US-07** As a user, F1 must let me leave without printing anything.

## 4. Business Rules

### BR-01 -- Entry is gated by the school-user authorization check
The controller calls `SGM580` (class 'SCH', minimum level 1, `PRGNM 'SFC753'`)
before anything else; any reply other than cancel code 'OK' ends the controller
immediately (SFC753CL.CLP lines 13, 20-23, 32). SGM580 (staged) validates the
signed-on profile against the user master MENUPRF, the school user master SCHUSR,
the user access rows SCHUAL and the program access level of PRGNM in SCHPAL.
&INNBR (declared 5-digit, initial 0) is the slot SGM580 returns the internal JDA
user number in (SGM580 *ENTRY PLIST parameter USRSCH).

### BR-02 -- The work runs in-job; no batch submission anywhere
The staged CLP contains no `SBMJOB`, no job-queue lookup and no `MSGJOBQ` call.
After the authorization check it places a print override -- `OVRPRTF FILE(SFC754RP)
PAGESIZE(*N 180) CPI(12)` (line 29) -- and calls the panel `CALL PGM(SFC753)
PARM(&INNBR)` (line 30). The detail listing therefore prints synchronously to the
interactive job's spool: a continuous 180-column-wide, 12-CPI page with no fixed
page length.

### BR-03 -- The panel collects exactly three inputs
SCRN1 (SFC753FM.DSPF) prompts: Processing Yr/Mth `RYYMM` 6-digit zoned with
EDTCDE(Z) (line 54), Id `FID` 3-digit zoned EDTCDE(Z) (line 60), Report Type
`RTYPE` 1 character (line 68) with the legend "( A=Active,P=Process,V=Voided,
Blank=All )" (lines 65-66). The panel pre-initialises ID to 0, month to 0 and
report type to blank (SFC753.RPG lines 27-30).

### BR-04 -- Processing Yr/Mth is mandatory
A zero (blank) year/month gives ERR,1 "Processing Yr/Mth must not be blank." with
indicator 21 (reverse image + position cursor on the field) and re-display
(SFC753.RPG lines 56-60).

### BR-05 -- The month part of the year/month must be 1 to 12
The two rightmost digits of RYYMM are moved into CHKMM (line 64; the MOVE
right-justifies, so CHKMM holds the MM part). CHKMM > 12 gives ERR,4 "Month cannot
be greater than 12 !"; CHKMM = 0 gives ERR,5 "Month cannot be equal to 0 !" --
both with indicator 21 (lines 66-76). The four-digit YEAR part is never validated
(see Known Gaps 3).

### BR-06 -- The Licensee/Satellite ID is mandatory
FID = 0 gives ERR,6 "Licensee/Satellite ID cannot be zero !" with indicator 23
(lines 78-82). The report is per single outlet -- there is no all-outlets mode and
no ID range.

### BR-07 -- The ID must exist in the Licensee/Satellite master
FID is chained in `SFCMST` (keyed DISK, input-only) at line 84. Not-found (result
indicator 98) gives ERR,7 "Licensee/Satellite ID doest not exist,pls check !"
(typo verbatim) with indicator 23 and re-display (lines 85-90). On a hit the 40-
character outlet name `SFFRDS` is displayed in pink next to the Id field on the
next screen write (SFC753FM.DSPF line 64).

### BR-08 -- Report type domain: A, P, V or blank
RTYPE must equal 'A', 'P', 'V' or ' ' or ERR,3 "Report Type must be A , P or V
only !" with indicator 22 fires (lines 92-100). Blank is explicitly legal and
means "All" per the screen legend. The message ERR,2 "Report Type must not be
blank !" exists in the message list (E-list line 02) but is never triggered --
dead message, and it contradicts the blank-is-All design (Known Gaps 1).

### BR-09 -- The month must actually have licensee/satellite data
The year/month value is chained in `SFRDTL` (keyed DISK, input-only) at line 102;
the 6-digit CHAIN key proves SFRDTL's key field starts with YYMM (the sibling
module SFC752 reads the same file with SETLL/READE on YYMM). Not-found gives ERR,8
"Licensee/Satellite data not exist, please check !" with indicator 21 and re-
display (lines 103-107). This prevents dispatching a print run for a month whose
monthly data has never been generated.

### BR-10 -- F1 (Cmd 01 = Return) exits immediately
After every screen read the very first branch tested is the F1 indicator:
`KA GOTO END` -- the program sets on LR and returns without running SFC754
(SFC753.RPG line 54; legend "Cmd 01 = Return", SFC753FM.DSPF line 45). F1 is not
blocked by pending validation errors.

### BR-11 -- F7 (Cmd 07 = Accept) is the only key that runs the listing
After all validations pass, `NKG GOTO START` re-displays the panel unless the F7
indicator is on (line 109; legend "Cmd 07 = Accept" in red, SFC753FM.DSPF line 48).
CF02/CF03/CF05/CF09 are enabled on the format (DSPF lines 15-20) but no RPG logic
tests them, so F2/F3/F5/F9 behave exactly like plain Enter: validation runs, then
the screen redraws.

### BR-12 -- Accept dispatches SFC754 with three parameters
On F7 with a fully valid screen, the panel executes `CALL 'SFC754'` passing
`FID`, `RYYMM` and `RTYPE` (SFC753.RPG lines 111-114) and then reaches the END tag
(LR on): one accepted run terminates the program -- there is no panel loop after
the print. SFC754 is not staged; which files it reads and what exactly prints is
"Unable to determine from source code."

### BR-13 -- Screen identity comes from MENUCTL plus fixed literals
Record 1 of `MENUCTL` is chained at start-up (SFC753.RPG line 34); its CTLCTR
caption prints top-of-screen (DSPF line 24, reverse image) and CTLSCR prints the
bottom control line (line 31, underline). The program id literal 'SFC753' (line
22) and the fixed title "Licensee/Satellite Class Count Details" (lines 27-28)
are hard-coded; the header also shows the system date from DAT508 as DD/MM/YYYY
(SCDATE, lines 42-44) and a live clock (TIME built-in, line 40). This header
matches the 05/06/2015 change "Chg Screen Header and id display".

### BR-14 -- Error line and error-field housekeeping
A 60-character red ERROR line at row 19 carries the message (DSPF line 47). After
each screen read the panel blanks ERROR and resets indicators 21-27 with
`MOVEA '0000000' *IN,21` (SFC753.RPG lines 51-52). Each validated field carries
DSPATR(RI)+DSPATR(PC) under its own error indicator: 21 = year/month, 22 = report
type, 23 = Id.

### BR-15 -- The internal user number is handed to the panel but ignored
The controller passes &INNBR (the JDA internal user number returned by SGM580) to
SFC753 as `INNUMB` 5-digit (SFC753.RPG *ENTRY PLIST line 25). No calculation in
the panel ever references INNUMB -- the hand-off is dead (Known Gaps 2). The
panel's own user context fields (QPROG/QPARMS/QJOBN/QUSER from the job SDS, lines
17-22) are likewise never used.

### BR-16 -- Data entities are read-only here
Every database file used by the panel (SFCMST, SFRDTL, MENUCTL -- all IF
=input, externally described, SFC753.RPG lines 10-13) is read-only; the module
writes nothing. All state lives in indicators for the duration of one session.

## 5. Process Flow

1. Menu option S678 calls `SFC753CL`: RTVUSRPRF -> SGM580 auth gate (SCH, level 1,
   PRGNM SFC753); not 'OK' -> exit.
2. `OVRPRTF SFC754RP` (180 columns, 12 CPI, no page size), then CALL SFC753.
3. `SFC753`: pre-read CHAIN SFCMST with ID 0 (no-op), CHAIN MENUCTL record 1,
   CALL DAT508 for the header date, dead date-derivation block, then panel loop.
4. Panel loop (SCRN1): F1 -> exit. Else validate: month blank (ERR,1), month part
   > 12 (ERR,4), month part = 0 (ERR,5), ID zero (ERR,6), ID not in SFCMST (ERR,7,
   else name shown), report type not A/P/V/blank (ERR,3), month not in SFRDTL
   (ERR,8); any failure -> ERROR line + indicator + re-display.
5. Valid screen + F7 -> `CALL SFC754 (FID, RYYMM, RTYPE)`: the class-count detail
   listing prints (SFC754 unstaged -- output "Unable to determine from source
   code."). Any other key -> re-display.
6. Program returns (LR on); controller ENDPGM ends the overrides.

```mermaid
flowchart TD
  A[Menu S678] --> B[Controller SFC753CL]
  B --> C{SGM580 auth OK}
  C -->|no| Z[End silently]
  C -->|yes| D[OVRPRTF SFC754RP 180 columns 12 CPI]
  D --> E[Panel SFC753]
  E --> F[EXFMT SCRN1]
  F -->|F1| Y[Return no print]
  F --> G{Month id type valid}
  G -->|no| M[ERROR line plus highlight, redraw]
  M --> F
  G -->|month not in SFRDTL| M
  G -->|yes| H{F7 pressed}
  H -->|no| F
  H -->|yes| I[CALL SFC754 with id month type]
  I --> J[Class count detail listing printed in-job]
  J --> Y
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Processing Yr/Mth | must not be blank/zero | ERR,1 / 21 |
| V2 | Yr/Mth month part | must not be greater than 12 | ERR,4 / 21 |
| V3 | Yr/Mth month part | must not be 0 | ERR,5 / 21 |
| V4 | Id | must not be zero | ERR,6 / 23 |
| V5 | Id | must exist in SFCMST | ERR,7 / 23 |
| V6 | Report Type | must be A, P, V or blank | ERR,3 / 22 |
| V7 | Processing Yr/Mth | must exist as a key in SFRDTL (data exists) | ERR,8 / 21 |

Order of execution is V1, V2, V3, V4, V5, V6, V7 (SFC753.RPG lines 56-107); the
first failure short-circuits via GOTO START. The year part of the Yr/Mth is not
validated (see section 11.3). V7 runs on every key press that reaches it, not
only on F7.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Licensee/Satellite master | SFCMST (PF, keyed; DDS not staged) | Existence check of the 3-digit Id; name SFFRDS shown on screen |
| Monthly licensee/satellite data | SFRDTL (PF, keyed on YYMM-leading key; DDS not staged) | Data-existence guard for the requested month |
| Menu control | MENUCTL (PF) | Record 1: CTLCTR/CTLSCR screen captions |
| Report request | (no physical file -- FID + RYYMM + RTYPE parameters to SFC754) | The printed listing itself |
| Print output | SFC754RP (PRTF; DDS not staged) | Overridden to 180 columns / 12 CPI / no page size |
| User authorization | MENUPRF, SCHUSR, SCHUAL, SCHPAL (read inside SGM580) | Entry gate decision |
| Screen file | SFC753FM | SCRN1 (DSPF) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | In-program CALL (from CLP) | School-user authorization gate (class SCH, min level 1, PRGNM SFC753) |
| SFC754 | Out (CALL from RPG, in-job) | Generates the class count detail listing; **source not staged** |
| SFC754RP | OVRPRTF (from CLP) | Print file of SFC754: PAGESIZE(*N 180) CPI(12); DDS not staged |
| DAT508 | Out (CALL from RPG) | System date with century (DDMMYYYY) for the screen header |
| MENUCTL | File read | Screen caption lines |

## 9. Security and Authorization

- **Controller-level gate**: SGM580 with user group 'SCH', minimum access level 1,
  program name 'SFC753' (exact match with the program actually called -- no
  PRGNM cross-naming quirk in this module). Cancel code not 'OK' -> the controller
  exits with no screen and no print (SFC753CL.CLP lines 20-23).
- SGM580 (staged at 01_SOURCE_FILE\_SUBPROGRAMS) resolves the signed-on profile in
  MENUPRF, checks SCHUSR/SCHUAL for the user's access level and SCHPAL for the
  program access level of 'SFC753'.
- **No per-outlet check in the panel**: any outlet id that exists in SFCMST is
  accepted regardless of which schools/regions the user manages -- the only
  entitlement decision is the SGM580 access level. Whether additional filtering
  happens inside SFC754 is "Unable to determine from source code."
- The internal JDA user number returned by SGM580 is passed into the panel but
  never used (BR-15).

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) |
|---|---|
| ERR,1 | Processing Yr/Mth must not be blank. |
| ERR,2 | Report Type must not be blank ! (defined but never triggered) |
| ERR,3 | Report Type must be A , P or V only ! |
| ERR,4 | Month cannot be greater than 12 ! |
| ERR,5 | Month cannot be equal to 0 ! |
| ERR,6 | Licensee/Satellite ID cannot be zero ! |
| ERR,7 | Licensee/Satellite ID doest not exist,pls check ! (typo "doest" verbatim) |
| ERR,8 | Licensee/Satellite data not exist, please check ! |

Each E-list record is a 60-character text field; the two-digit numbers (01-08)
seen at the end of each initialization line in the source (lines 121-128) are the
element-order markers outside the text.

## 11. Known Gaps and Business Risks

1. **Dead ERR,2 vs blank = All**: "Report Type must not be blank !" (ERR,2) is
   never displayed and contradicts the screen legend "Blank=All"; the blank case
   is explicitly accepted (SFC753.RPG line 95). A maintainer could "fix" the
   dead message into the flow and silently break the all-classes report.
2. **Dead parameter hand-off**: &INNBR (JDA user number) is passed from the
   controller to INNUMB but never used; several other initialisations are dead
   code (HAVREC, the YM1/YM2/MM/CURYM/CURYM1 derivation, QPROG/QPARMS/QJOBN/QUSER,
   the pre-loop FID CHAIN with indicator 98 unchecked). They inflate maintenance
   surface but cause no behaviour.
3. **Year part never validated**: any nonzero year 0000-9999 with a valid month
   passes the panel (e.g. 000106); only the SFRDTL data-existence guard can stop
   it, and only when no data exists for that literal key.
4. **SFC754 / SFC754RP not staged**: the class-count logic, the precise A/P/V
   semantics and the printed layout are "Unable to determine from source code."
5. **SFCMST / SFRDTL DDS not staged**: field layouts and full key structures
   cannot be documented; only the CHAIN keys (FID 3-digit; RYYMM 6-digit) are
   provable from this module.
6. **Four unprogrammed function keys** (F2/F3/F5/F9): enabled by the display file
   but untested in the program; users get a silent redraw.
7. **Vestige paging help**: ROLLUP(88)/ROLLDOWN(89) and the green "Roll keys To
   Page" caption exist on a single-page KEEP format with nothing to page through.
8. **Print runs in the interactive job**: a large listing blocks the session
   (by design for this family of enquiry-style printouts, but there is no
   scheduled/queue option).

## 12. Considerations for Modernisation

- Keep the three-input contract (outlet, month, type A/P/V/All) -- it is the
  whole business interface; the dead user-number hand-off and vestigial
  date-derivation code should not be carried over.
- Decide explicitly whether the outlet list should be restricted per user; today
  only the coarse SGM580 level protects the data (section 9).
- Wire ERR,2 out of the message list (or reject blank and add an explicit "All"
  option) so the validation domain is single-sourced.
- Validate the full YYYYMM as a calendar month (year >= a sane lower bound)
  instead of only the month part.
- Run the listing on a job queue today would reproduce the SBMJOB pattern used by
  the family's true batch reports; here the in-job pattern is intentional for
  on-demand prints.

## 13. Modification History

| Date | Change |
|---|---|
| 18/10/2011 | SFC753 written by TEECH (program header, SFC753.RPG lines 2-4). |
| 05/06/2015 | TAYLH: "Chg Screen Header and id display" (H-spec change mark line 8; matches the MENUCTL CTLCTR/CTLSCR header, SCDATE/TIME block and DSPF %%TS stamp 20150605 TAYLH REL-V7R1M0). |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC753CL.CLP 32 lines, SFC753.RPG 128 lines, SFC753FM.DSPF 71 lines). |

## 9. User Stories

# Licensee/Satellite Class Count Details

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee/
Satellite Class Count Details module (SFC753CL/SFC753) from the perspective of
the people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can review
them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so
that [I get a business outcome]. Acceptance criteria describe what must be true
for the story is considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Class Count Details (S678) |
| Primary Program | SFC753 (selection panel) |
| Controller | SFC753CL |
| Detail listing program | SFC754 (called in-job; print file SFC754RP) -- source not staged |
| Menu | Licensee/Satellite menu option S678 (exact menu number not confirmed from source) |
| Business Area | Music School Administration -- Franchise (Licensee/Satellite) monthly class counts |
| Primary Users | Franchise administration / licensee liaison users (SCH user group) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC753CL.CLP, SFC753.RPG, SFC753FM.DSPF (all staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| E1 -- Requesting the class count listing | US-01, US-02 | Outlet, month and class-status scope |
| E2 -- Trustworthy input | US-03, US-04, US-05 | Validation and existence guards |
| E3 -- Trust and safety | US-06 | Authorization gate |
| E4 -- Way out | US-07 | Clean exit without printing |

---

## Epic E1 -- Requesting the class count listing

### US-01 -- Print the class count detail for one outlet and month

**As a** franchise administration user,
**I want to** enter a Processing Yr/Mth (YYYYMM) and the 3-digit Licensee/
Satellite Id and press F7 (Cmd 07 = Accept),
**so that** I get the printed class-count detail listing for that single outlet
and month.

**Acceptance criteria**

1. With a valid month, an existing outlet id and a legal report type, F7
   dispatches the detail program SFC754 with the three values (id, year/month,
   report type) and the listing prints in my own job.
2. The listing prints through SFC754RP at 180 columns wide, 12 CPI, no fixed
   page length (controller override).
3. The printed content itself is out of scope here (SFC754 not staged --
   "Unable to determine from source code.").
4. After the print dispatch the screen closes; a second listing needs a second
   run.

### US-02 -- Choose which class statuses the listing counts

**As a** franchise administration user,
**I want to** set Report Type to A (Active), P (Process), V (Voided) or leave it
blank for all,
**so that** the listing matches the class-status scope of my task.

**Acceptance criteria**

1. Only A, P, V and blank are accepted; anything else is rejected with
   "Report Type must be A , P or V only !" and the field is highlighted.
2. Blank is explicitly allowed and the screen legend says "( A=Active,
   P=Process, V=Voided, Blank=All )".
3. The character is passed to SFC754 unchanged; (known gap, acknowledged) the
   dead message "Report Type must not be blank !" is never shown, and how each
   code filters the output lives inside SFC754 -- "Unable to determine from
   source code.".

---

## Epic E2 -- Trustworthy input

### US-03 -- Get precise, field-pointing error messages

**As a** user of the screen,
**I want** each input mistake to produce its own red message on line 19 and
highlight the offending field,
**so that** I can fix the exact problem instead of guessing.

**Acceptance criteria**

1. Blank year/month: "Processing Yr/Mth must not be blank." (field highlighted).
2. Month part greater than 12: "Month cannot be greater than 12 !"; month part
   equal to 0: "Month cannot be equal to 0 !".
3. Zero id: "Licensee/Satellite ID cannot be zero !"; bad report type:
   "Report Type must be A , P or V only !".
4. After any error the screen redraws keeping everything I typed; error
   messages and highlights clear on the next pass.
5. (Known gap, acknowledged) The year part of the year/month is not validated
   at all -- only the month part (1-12) and the later data-existence check
   guard against nonsense values.

### US-04 -- Know that the outlet id I typed is real (and which one it is)

**As a** user,
**I want** the system to check the Licensee/Satellite Id against the franchise
master and echo the outlet's name,
**so that** I never print for a wrong or non-existent outlet.

**Acceptance criteria**

1. An id that is not in the master SFCMST is rejected with "Licensee/Satellite
   ID doest not exist,pls check !" (typo shown exactly as in the program).
2. A valid id shows the 40-character outlet name next to the Id field in pink
   on the next screen refresh.
3. Only a single id is supported -- no ranges, no multi-select.

### US-05 -- Be stopped when the month has no data

**As a** user,
**I want** the system to check that monthly licensee/satellite data exists for
the month I entered before printing,
**so that** I do not collect empty listings for months that were never
generated.

**Acceptance criteria**

1. The entered YYYYMM is looked up in the monthly data file SFRDTL; a month
   without data is rejected with "Licensee/Satellite data not exist, please
   check !".
2. The check is a key lookup on the year/month, so it proves data exists for
   that month, not necessarily for the chosen outlet (the per-outlet outcome is
   decided inside SFC754 -- unprovable from staged source).
3. The check runs on every key press that gets that far, not only on F7.

---

## Epic E3 -- Trust and safety

### US-06 -- Only authorized users may reach this report

**As a** security administrator,
**I want** the controller to verify the signed-on user against the school-user
authorization data before the screen appears,
**so that** franchise financial/class data cannot be printed by unauthorized
staff.

**Acceptance criteria**

1. The controller calls the standard gate SGM580 with user group 'SCH', minimum
   access level 1 and program name 'SFC753' (exact match, no cross-naming).
2. If the gate does not return cancel code 'OK', the controller ends -- no
   screen, no print, no further processing.
3. (Known gap, acknowledged) Beyond the gate there is no per-outlet entitlement
   check: any existing outlet id passes; filtering per user inside SFC754 is
   not provable from staged source.

---

## Epic E4 -- Way out

### US-07 -- Leave without printing (F1)

**As a** user,
**I want** F1 (screen legend "Cmd 01 = Return") to close the screen immediately,
**so that** I can abandon a mistaken request without producing output.

**Acceptance criteria**

1. F1 exits at once -- even if the current screen contents are invalid; nothing
   is printed and no job is submitted anywhere (the module never uses batch
   submission).
2. F2, F3, F5 and F9 are enabled on the screen but unprogrammed: they simply
   re-display the panel after validation (Enter behaves the same).

---

## Traceability

| Story | Business rules (BR wiki) | Main source evidence |
|---|---|---|
| US-01 | BR-02, BR-03, BR-12 | SFC753CL.CLP lines 29-30; SFC753.RPG lines 24-25, 109-114 |
| US-02 | BR-08 | SFC753.RPG lines 92-100; SFC753FM.DSPF lines 65-66, 68-71 |
| US-03 | BR-04, BR-05, BR-14 | SFC753.RPG lines 51-52, 56-76, 78-82, 92-100 |
| US-04 | BR-06, BR-07 | SFC753.RPG lines 78-90; SFC753FM.DSPF lines 58-64 |
| US-05 | BR-09 | SFC753.RPG lines 102-107 |
| US-06 | BR-01 | SFC753CL.CLP lines 13, 20-23 |
| US-07 | BR-10, BR-11 | SFC753.RPG lines 54, 109; SFC753FM.DSPF lines 15-20, 45, 48 |

---

*Document standard: Business View v2 | Generated from staged sources in 01_SOURCE_FILE\SFC753CL_LicenseeSatellite_Cls_Cnt_Details*

## 9A. Embedded ERD (Business View)

# Licensee/Satellite Class Count Details

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Class Count Details (SFC753CL / SFC753)
> **System:** Yamaha Music (Asia) AS/400
> **Source Library:** BIBASSRC (staged folder SFC753CL_LicenseeSatellite_Cls_Cnt_Details)
> **Physical Files:** SFCMST, SFRDTL, MENUCTL (read); SFC754RP (print override); SGM580 reads MENUPRF/SCHUSR/SCHUAL/SCHPAL on the controller's behalf; SFC753FM is a display file (not an entity)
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
| LICENSEE_SATELLITE | SFCMST (PF; DDS not staged) | 3-digit outlet id (CHAIN factor FID 3S0) | Existence check + outlet name SFFRDS shown on the panel |
| MONTHLY_CLASS_DATA | SFRDTL (PF; DDS not staged) | Key begins with year-month YYYYMM (CHAIN factor RYYMM 6S0) | Data-existence guard for the requested month |
| MENU_CONTROL | MENUCTL (PF) | Record 1 | Screen header/footer caption text (CTLCTR/CTLSCR) |
| USER_AUTHORIZATION | MENUPRF + SCHUSR + SCHUAL + SCHPAL (read inside SGM580) | User profile / user no / program name | Entry gate: SCH user, min level 1, program SFC753 |
| REPORT_REQUEST | (no physical file -- parameters FID + RYYMM + RTYPE handed to SFC754) | n/a | The one accepted run |
| REPORT_PRINT_OUTPUT | SFC754RP (PRTF; DDS not staged) | n/a | 180-column, 12-CPI, unbounded-page print stream (OVRPRTF) |

Note: this module is completely read-only -- it writes no database records. The
class-count listing itself is produced by SFC754, whose data access is not staged.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LICENSEE_SATELLITE ||--o{ MONTHLY_CLASS_DATA : "monthly rows per outlet -- inferred, unprovable from staged DDS"
    REPORT_REQUEST }o--|| LICENSEE_SATELLITE : "id chained in SFCMST before accept"
    REPORT_REQUEST }o--|| MONTHLY_CLASS_DATA : "year-month existence CHAIN in SFRDTL"
    USER_AUTHORIZATION ||--o| REPORT_REQUEST : "SGM580 gate must return OK"
    MENU_CONTROL ||--o| REPORT_REQUEST : "caption lines shown on the panel"
    REPORT_REQUEST ||--o| REPORT_PRINT_OUTPUT : "SFC754 prints via SFC754RP"

    LICENSEE_SATELLITE {
        numeric FID "3-digit licensee or satellite id"
        string SFFRDS "40-char outlet name shown on panel"
    }

    MONTHLY_CLASS_DATA {
        numeric YYMM "year-month, leading key part"
        string UNKNOWN "remaining fields -- DDS not staged"
    }

    USER_AUTHORIZATION {
        string USER_PROFILE "signed-on profile from RTVUSRPRF"
        numeric USRSCH "internal JDA user number"
        numeric USRLVL "access level from SCHUAL and SCHPAL"
        string CANCOD "OK or NO"
    }

    REPORT_REQUEST {
        numeric FID "outlet id"
        numeric RYYMM "processing year-month YYYYMM"
        string RTYPE "A P V or blank meaning all"
    }

    REPORT_PRINT_OUTPUT {
        numeric WIDTH "180 columns"
        numeric CPI "12"
        string PAGESIZE "no fixed page length"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "header caption"
        string CONTROL_LINE_2 "footer caption"
    }
```

## 3. Entity Definitions

### 3.1 LICENSEE_SATELLITE (SFCMST)

The franchise master: one row per licensee or satellite outlet, keyed by the
3-digit id the user types. This module chains it read-only (SFC753.RPG lines 32
and 84); a hit fills the name field SFFRDS (40A) shown in pink on the panel. The
full record layout and file key/DDS are "Unable to determine from source code."
(file not staged; the same file is used by sibling modules SFC703/SFC712/SFC752/
SFC809).

### 3.2 MONTHLY_CLASS_DATA (SFRDTL)

Monthly licensee/satellite data: rows are generated for a processing month by
the sibling module S672/SFC752 (which SETLL/READEs this file by YYMM) and
processed by S674/SFC707 (via logical SFRDTLL2). This module CHAINs it with the
6-digit year/month as the whole CHAIN key (line 102), proving the physical/
logical key begins with YYYYMM. Record layout and remaining key parts:
"Unable to determine from source code."

### 3.3 MENU_CONTROL (MENUCTL)

Record 1 supplies CTLCTR/CTLSCR caption lines for the panel (SFC753.RPG line 34;
DSPF REFFLD references). Layout maintenance happens outside this module.

### 3.4 USER_AUTHORIZATION (MENUPRF/SCHUSR/SCHUAL/SCHPAL via SGM580)

The controller's gate: SGM580 resolves the signed-on profile in MENUPRF to the
internal JDA user number, reads SCHUSR/SCHUAL for the user's access level and
SCHPAL for the program access level of 'SFC753', and answers with cancel code
'OK'/no. The four files are read inside SGM580 (staged), never by this module
directly.

### 3.5 REPORT_REQUEST (logical)

The parameter set handed to SFC754 on F7: outlet id (FID), processing year/month
(RYYMM) and report type (RTYPE: A/P/V/blank). There is no persistent request
record -- nothing survives the program.

### 3.6 REPORT_PRINT_OUTPUT (SFC754RP)

The print file used by SFC754; this module only overrides its attributes before
the call: PAGESIZE(*N 180) CPI(12) -- continuous 180-column lines at 12
characters-per-inch with no fixed page length (SFC753CL.CLP line 29). The DDS:
"Unable to determine from source code."

## 4. Relationship Descriptions

- LICENSEE_SATELLITE to MONTHLY_CLASS_DATA is an INFERRED 1-to-many (monthly
  data rows belong to an outlet). It cannot be proven from staged DDS because
  neither file's layout is staged; the panel validates the two independently
  (id in SFCMST, month in SFRDTL).
- A REPORT_REQUEST references exactly one LICENSEE_SATELLITE (validated id) and
  exactly one MONTHLY_CLASS_DATA month key (validated existence), and on accept
  produces one REPORT_PRINT_OUTPUT stream through SFC754.
- USER_AUTHORIZATION precedes any REPORT_REQUEST: without cancel code 'OK' from
  SGM580 the panel is never shown.
- MENU_CONTROL only decorates the panel.

## 5. Key Design Notes

1. The module is a pure reader: 3 input files, zero writes; all durability lives
   in the printed spool.
2. Existence checks are decoupled: outlet-exists and month-has-data are separate
   probes; the combination "this outlet has rows in this month" is only tested
   (if at all) inside SFC754 -- "Unable to determine from source code."
3. The print contract is attribute-level only (180 columns / 12 CPI override);
   the record layout of the listing belongs to the unstaged SFC754RP.

## 6. Known Gaps and Migration Notes

- SFC754, SFC754RP, SFCMST, SFRDTL are not staged: entity attributes, full keys
  and the class-count semantics of A/P/V are "Unable to determine from source
  code." Rebuild requirements must recover these from the live system.
- The two independent existence checks leave a small false-confidence window:
  a valid outlet + a month with data for OTHER outlets still dispatches the
  print (per-outlet emptiness is decided downstream).
- The dead user-number hand-off (SGM580 -> &INNBR -> INNUMB) hints at an early
  design that filtered per user; no such filter exists in the staged code.

## 7. Diagram File Index

| Figure | Mermaid block | Planned render |
|---|---|---|
| Figure 4 | erDiagram above | diagrams/fig4_erd.jpg (not rendered in this pass) |

## 8. Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | 2026-12-20 | Initial Business View ERD from staged sources (SFC753CL.CLP 32 lines, SFC753.RPG 128 lines, SFC753FM.DSPF 71 lines). |

## 10. Validation Rules

| # | Field | Test (source) | Failure | Indicator |
|---|---|---|---|---|
| V1 | Processing Yr/Mth | RYYMM # 0 (IFEQ 0 rejected) | ERR,1 Processing Yr/Mth must not be blank. | 21 |
| V2 | Yr/Mth month part | MOVE RYYMM CHKMM 2 0 takes the two rightmost digits; CHKMM #> 12 | ERR,4 Month cannot be greater than 12 ! | 21 |
| V3 | Yr/Mth month part | CHKMM #= 0 | ERR,5 Month cannot be equal to 0 ! | 21 |
| V4 | Id | FID #= 0 | ERR,6 Licensee/Satellite ID cannot be zero ! | 23 |
| V5 | Id | FID CHAIN SFCMST, result indicator 98 must be off | ERR,7 Licensee/Satellite ID doest not exist,pls check ! | 23 |
| V6 | Report Type | RTYPE in ('A','P','V',' ') else fail | ERR,3 Report Type must be A , P or V only ! | 22 |
| V7 | Processing Yr/Mth | RYYMM CHAIN SFRDTL, result indicator 98 must be off | ERR,8 Licensee/Satellite data not exist, please check ! | 21 |

Notes. (1) The YEAR part of RYYMM is never tested -- only nonzero-ness (V1) and
the month part (V2/V3). (2) V7 runs on every key pass that survives V1-V6, not
only on F7, because the `NKG GOTO START` gate sits after it (RPG line 109).
(3) V5 has a side effect on success: the SFCMST name SFFRDS is loaded into the
screen buffer. (4) The ERR E-list is declared with 15 elements but only 8 are
initialized; ERR,9..ERR,15 are blank (a MOVEL of a blank element would silently
clear the ERROR line -- never referenced).

## 11. Business Objects

| Business object | Where realised | Notes |
|---|---|---|
| Class count report request | FID + RYYMM + RTYPE panel fields | the panel is a form for this object |
| Licensee/Satellite outlet | SFCMST row (id + name SFFRDS) | existence-checked, never stored |
| Monthly data snapshot | SFRDTL rows for the YYYYMM key | existence-checked only |
| Class-count detail listing | produced by SFC754 on SFC754RP | out of staged scope |

## 12. Database Analysis

### 12.1 Files used

| File | Obj type | Access | Description |
|---|---|---|---|
| SFCMST | PF (DDS not staged) | IF, keyed CHAIN by 3-digit id | Licensee/Satellite master; supplies outlet name SFFRDS |
| SFRDTL | PF (DDS not staged) | IF, keyed CHAIN by 6-digit YYYYMM | monthly licensee/satellite data (generated by SFC752; processed by SFC707 via SFRDTLL2) |
| MENUCTL | PF (staged in _SUBPROGRAMS) | IF, CHAIN record 1 | caption lines CTLCTR/CTLSCR |
| SFC753FM | DSPF | EXFMT | screen |
| SFC754RP | PRTF (DDS not staged) | OVRPRTF in controller only | print file of SFC754 |
| MENUPRF, SCHUSR, SCHUAL, SCHPAL | PF | indirectly, inside SGM580 | authorization data |

No file is opened for update anywhere in this module.

### 12.2 Key relationships

See section 9A (embedded ERD): SFCMST is probed by outlet id, SFRDTL by
year/month, independently; the SGM580 gate precedes the panel; SFC754RP is
attribute-overridden before the dispatch.

### 12.3 Field usage provable from this module

| Field | Declared | Source | Use |
|---|---|---|---|
| RYYMM | 6Y 0 | SFC753FM line 54 | Processing Yr/Mth input, CHAIN key into SFRDTL |
| FID | 3Y 0 | SFC753FM line 60 | outlet id input, CHAIN key into SFCMST, parameter to SFC754 |
| RTYPE | 1A | SFC753FM line 68 | A/P/V/blank filter flag, parameter to SFC754 |
| SFFRDS | 40A output | SFC753FM line 64 | outlet name from the SFCMST chain (pink) |
| ERROR | 60A output | SFC753FM line 47 | in-program message line (red, row 19) |
| CTLCTR / CTLSCR | REFFLD MENUCTL | SFC753FM lines 24, 31 | header/footer captions |
| SCDATE | 8Y 0 output | SFC753FM line 42 | DAT508 date DD/MM/YYYY |
| ERR,1..ERR,8 | E-list 60-char elements | SFC753.RPG 15, 121-128 | message texts |

Record layouts of SFCMST, SFRDTL and SFC754RP: "Unable to determine from source
code." (not staged).

## 13. Data Flow

1. RTVUSRPRF -> signed-on profile -> SGM580 (MENUPRF/SCHUSR/SCHUAL/SCHPAL inside)
   -> cancel code + JDA user number (&INNBR -> INNUMB, then dropped).
2. MENUCTL record 1 -> CTLCTR/CTLSCR caption fields.
3. DAT508 -> SCDATE header field; TIME built-in -> clock field.
4. Panel fields -> validation chain V1-V6; FID hit -> SFFRDS name; RYYMM hit in
   SFRDTL -> permission to print.
5. F7 -> (FID, RYYMM, RTYPE) -> CALL SFC754 -> print stream on SFC754RP
   (180 columns, 12 CPI).

## 14. User Interface Analysis

SCRN1 (24x80 *DS3, KEEP, PRINT, MSGLOC(24), CHGINPDFT, ROLLUP(88)/ROLLDOWN(89))
is a classic green-screen form:

- Row 1: 'SFC753' literal (white), CTLCTR (reverse image, white), "Date:" +
  SCDATE (yellow, highlighted, DD/MM/YYYY edit word).
- Row 2: fixed title " Licensee/Satellite Class Count Details " (reverse
  image), "Time:" + TIME built-in (yellow).
- Row 6: "Process Yr/Mth:" + RYYMM (turquoise, zoned, EDTCDE(Z); RI+PC on 21).
- Row 8: "Id............:" + FID (turquoise, EDTCDE(Z); RI+PC on 23) + SFFRDS
  name (pink).
- Row 10: "Report Type...:" + RTYPE (yellow; RI+PC on 22) + legend
  " ( A=Active,P=Process,V=Voided,Blank=All )".
- Row 19: ERROR (60A, red). Row 21: CTLSCR control line (underline).
- Row 22: "Cmd 01 = Return" (white), "Cmd 07 = Accept" (red), "Roll keys To
  Page" (green, vestigial).
- Legacy note: the screen legend "Cmd 01/07" maps to F1/F7 (*INKA/*INGK); F2,
  F3, F5 and F9 (CF02/CF03/CF05/CF09) are accepted by the format but have no
  programmed action -- they re-display the panel after validation.

## 15. Reports

One report: the Licensee/Satellite Class Count Details listing, printed by
SFC754 through SFC754RP under the controller override PAGESIZE(*N 180) CPI(12)
-- continuous, 180 columns wide, compressed pitch, no fixed page length. Column
headings, totals and selection semantics of A/P/V are all inside the unstaged
SFC754/SFC754RP: "Unable to determine from source code."

## 16. External Interfaces

| Interface | Mechanism | Payload / return |
|---|---|---|
| SGM580 | CALL (CLP) | in: 'SCH', profile, min level 1, PRGNM 'SFC753'; out: JDA user no (into &INNBR), access level, CANCOD, special level |
| SFC754 | CALL (RPG, in-job, F7 only) | in: FID 3S0, RYYMM 6S0, RTYPE 1A; return behaviour "Unable to determine from source code." |
| SFC754RP | OVRPRTF (CLP) | PAGESIZE(*N 180) CPI(12) for the run |
| DAT508 | CALL (RPG) | out: system date DDMMYYYY (8S0) |

## 17. Error Handling

- All validation failures place one of ERR,1/3/4/5/6/7/8 in the 60-character
  ERROR line (row 19, red) and reverse-image + cursor-position the offending
  field via indicators 21/22/23; the panel re-displays (GOTO START).
- After every EXFMT the program blanks ERROR and clears indicators 21-27
  (`MOVEA '0000000' *IN,21`).
- No message file usage; all texts are the in-program ERR E-list (section 10 of
  the embedded wiki lists all 8 plus the dead ERR,2).
- The CLP has no monitor: an authorization denial exits quietly (no message
  here -- SGM580 itself may prompt or message); an escape inside SFC753/SFC754
  surfaces to the interactive job. Nothing needs cleanup because nothing is
  written.

## 18. Security

- **Entry gate**: SGM580 (class SCH, min access level 1, PRGNM 'SFC753' --
  exactly the program invoked; no cross-naming quirk). Any CANCOD other than
  'OK' terminates the controller before the print override or the panel
  (CLP 20-23).
- SGM580 internals (staged): MENUPRF maps the profile to the internal user
  number; SCHUSR + SCHUAL give the user's access rows; SCHPAL gives the program
  access level; SGM580FM may prompt for a password ('AP' convention -- not used
  by this caller, which passes no CANCOD input).
- **No per-outlet control**: once inside, any SFCMST id is printable; there is
  no school/region filter in the panel. Any filtering inside SFC754 is
  unprovable (unstaged).
- Directly CALLing SFC753 skips both the auth gate and the print override --
  the module is only correct through SFC753CL.

## 19. Program Call Hierarchy

```mermaid
flowchart TD
  M[Menu option S678] --> CLP[SFC753CL]
  CLP --> AUTH[SGM580 auth gate]
  AUTH --> AUTHF[(MENUPRF SCHUSR SCHUAL SCHPAL)]
  CLP --> OVR[OVRPRTF SFC754RP]
  CLP --> PGM[SFC753]
  PGM --> MCT[(MENUCTL)]
  PGM --> D508[DAT508]
  D508 --> DTC[DATCHG and DAT505 internals]
  PGM --> M1[(SFCMST)]
  PGM --> M2[(SFRDTL)]
  PGM -->|F7 only| DTL[SFC754 detail listing NOT STAGED]
  DTL -.-> PRN[(SFC754RP 180 columns 12 CPI)]
```

Figure 3 -- call hierarchy (render separately). DAT508's own dependencies
(INVDAT file, DATCHG, DAT505) are shown for completeness; DATCHG's staged copy
is a placeholder stub.

## 20. Component Dependency Diagram

```mermaid
flowchart LR
  subgraph S678c [S678 components]
    CLP[SFC753CL]
    PGM[SFC753]
    DSP[SFC753FM]
  end
  PGM --> DSP
  PGM --> MST[(SFCMST)]
  PGM --> RDT[(SFRDTL)]
  PGM --> MCT[(MENUCTL)]
  CLP --> AUTH[SGM580 over MENUPRF SCHUSR SCHUAL SCHPAL]
  PGM --> DTE[DAT508]
  CLP --> OVR[OVRPRTF override]
  OVR --> PRN[(SFC754RP)]
  PGM -->|CALL F7| DTL[SFC754 NOT STAGED]
  DTL --> PRN
```

Figure 2 -- component dependency (render separately).

## 21. Logical Architecture

A two-tier interactive print pattern: (1) CLP = security + print attributes --
it owns nothing else; (2) RPG = a pure validation/dispatch form that reads
master data only to certify the request, then delegates 100 percent of the
report logic to SFC754 in-process. The coupling to the report engine is by bare
parameter convention (three values, no return contract). This is the lightest
member of the S671-S680 franchise family: no work files, no job queues, no
dynamic state.

## 22. Diagram Index

| Figure | Content | Section | Status |
|---|---|---|---|
| Figure 1 | Process flow | 5 | mermaid only (not rendered this pass) |
| Figure 2 | Component dependency | 20 | mermaid only |
| Figure 3 | Call hierarchy | 19 | mermaid only |
| Figure 4 | ERD | 9A (embedded wiki repeats it) | mermaid only |

## 23. Technical Observations

### 23.1 Dead message ERR,2 conflicts with the design
ERR,2 "Report Type must not be blank !" is initialized in the E-list but never
moved into ERROR; the validation at lines 92-100 explicitly ACCEPTS blank
(OREQ ' ') because blank means "All" per the screen legend. The message is a
contradictory leftover; wiring it in would break the all-types report.

### 23.2 Dead-code inventory
- INNUMB (*ENTRY PLIST, line 25): the JDA user number supplied by SGM580 via
  &INNBR -- never referenced by any calculation.
- HAVREC (line 30): set to '0', never read, not in SCRN1.
- YM1/YM2/MM/CURYM/CURYM1 (lines 42-47): derive the current YYYYMM from SCDATE
  but are never displayed (not in SCRN1) or used; remnant of the pre-2015
  header. TTIME (line 41) likewise unused.
- QPROG/QPARMS/QJOBN/QUSER SDS subfields (lines 17-22): defined, never used.
- Pre-loop `FID CHAIN SFCMST` with FID = 0 (line 32): result indicator 98 not
  evaluated; effectively a no-op.
- CLP &FLAG and &NAME (lines 4, 7): declared, never used.

### 23.3 Year part of the processing month is unvalidated
Only "not zero" plus month-in-1..12 are checked; 000106 or 999901 reach the
SFRDTL probe. The data-existence check usually catches nonsense, but a month
key that exists in SFRDTL with an absurd year would print.

### 23.4 Four accepted-but-unprogrammed function keys
CF02/CF03/CF05/CF09 (DSPF lines 15-20) have no *INKB/*INKC/*INKE tests in the
RPG; they fall through validation and `NKG GOTO START` -- silent redraws.

### 23.5 Message wording artefacts (preserved verbatim)
ERR,7 "Licensee/Satellite ID doest not exist,pls check !" (typo "doest",
missing space after comma); ERR,8 "Licensee/Satellite data not exist, please
check !"; ERR,1 ends with a period while siblings end with "!".

### 23.6 Column-7 / byte-mark audit
SFC753.RPG (128 lines): 37 column-7 '*' comment lines, 0 column-7 '-' lines.
Eleven bytes above 127 exist -- 0x9A at column 5 on lines 1, 4, 5, 6, 7, 8, 9,
14, 16, 36 and 0x88 at column 2 on line 48 -- EBCDIC-derived change/debug marks
in the sequence-number area. Every affected line is a column-7 '*' comment, so
all active code was treated as active and no comment was misread as code.
Appendix B normalizes those bytes to '?'.

### 23.7 Vestigial paging aids
ROLLUP(88)/ROLLDOWN(89) and the green "Roll keys To Page" caption apply to a
single, non-paged KEEP format -- nothing to roll; harmless copy-paste from a
subfile-era template.

### 23.8 CLP parameter slot widths vs SGM580
CLP declares &STRNUM LEN(3 0) while SGM580's matching parameter is 1-digit
numeric; the staged SGM580 body never reads or writes STRNUM, so the mismatch
is inert here. Same conclusion for the never-touched &FLAG/&NAME slots in the
CLP.

### 23.9 Data-existence probe is not F7-scoped
The SFRDTL CHAIN runs before the F7 gate, so a plain Enter on a month without
data already reports ERR,8. Defensible UX, but it means ERR,8 can surprise a
user who is merely navigating keys after a valid-looking entry.

## Appendix A: Dependency Inventory

| Dependency | Type | Availability (staged set) | Use |
|---|---|---|---|
| SFC753CL | CLP | Available (staged folder) | controller |
| SFC753 | RPG | Available (staged folder) | selection panel |
| SFC753FM | DSPF | Available (staged folder) | screen |
| SGM580 | RPG | Available (_SUBPROGRAMS, SAVED; CTLSRC per project rule) | authorization gate |
| SGM580FM | DSPF | Available (_SUBPROGRAMS) | prompts used inside SGM580 |
| DAT508 | RPG | Available (_SUBPROGRAMS; CTLSRC per project rule) | system date with century |
| DAT505 | RPG | Available (_SUBPROGRAMS) | internal to DAT508 |
| DATCHG | RPG | Staged 3-line placeholder stub -> Not found | internal to DAT508 |
| INVDAT | PF | Not found (no staged copy) | date source read inside DAT508 |
| MENUCTL | PF | Available (_SUBPROGRAMS; CTLSRC per project rule) | screen captions |
| MENUPRF | PF | Available (_SUBPROGRAMS) | via SGM580 |
| SCHUSR | PF | Available (_SUBPROGRAMS) | via SGM580 |
| SCHUAL | PF | Available (_SUBPROGRAMS; LFs SCHUALL1/L2 also staged) | via SGM580 |
| SCHPAL | PF | Available (_SUBPROGRAMS) | program access level for SFC753 |
| SFCMST | PF | **Not found** (no staged DDS; used across SFC family) | licensee/satellite master |
| SFRDTL | PF | **Not found** (no staged DDS; generated by SFC752, read by SFC707 via SFRDTLL2) | monthly data existence probe |
| SFC754 | RPG | **Not found** | class-count detail listing generator |
| SFC754RP | PRTF | **Not found** | print file of SFC754 |

No live IBM i search was performed in this offline pass; availability reflects
the staged folders 01_SOURCE_FILE and 01_SOURCE_FILE\_SUBPROGRAMS. Shared
utilities in BIBASSRC/CTLSRC or BIBASSRC/MMSRC are marked Available per the
project classification rule.

## Appendix B: Source Code Listing

The three staged artifacts of this module are listed verbatim below (non-
printable EBCDIC-derived bytes normalized to '?'; trailing blanks trimmed).

### B.1 SFC753CL.CLP (controller, 32 lines)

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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC753')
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

             OVRPRTF    FILE(SFC754RP) PAGESIZE(*N 180) CPI(12)
             CALL       PGM(SFC753) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SFC753.RPG (selection panel, 128 lines)

```
    ?H****************************************************************
     H* Program Name : SFC753                                        *
     H* Written By   : TEECH                                         *
    ?H* Written On   : 18th oct 2011                                 *
    ?H* Description  : Licencees/Satellite Class Count Detail        *
    ?H*--------------------------------------------------------------*
    ?H* Date    Name   Description                                   *
    ?H* 050615  TAYLH  Chg Screen Header and id display              *
    ?H*--------------------------------------------------------------*
     FSFC753FMCF  E                    WORKSTN
     FSFCMST  IF  E           K        DISK
     FSFRDTL  IF  E           K        DISK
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
     C                     Z-ADD0         FID
     C                     Z-ADD0         RYYMM
     C                     MOVEL*BLANK    RTYPE
     C                     MOVEL*ZERO     HAVREC  1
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
     C           START     TAG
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
     C                     ENDIF
     C*
     C           FID       CHAINSFCMST               98
     C   98                DO
     C                     MOVEL*BLANKS   SFFRDS
     C                     MOVELERR,7     ERROR
     C                     SETON                     23
     C                     GOTO START
     C                     ENDDO
     C*
     C           RTYPE     IFEQ 'A'
     C           RTYPE     OREQ 'P'
     C           RTYPE     OREQ 'V'
     C           RTYPE     OREQ ' '
     C                     ELSE
     C                     MOVELERR,3     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*
     C           RYYMM     CHAINSFRDTL               98
     C   98                DO
     C                     MOVELERR,8     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C  NKG                GOTO START
     C*
     C                     CALL 'SFC754'
     C                     PARM           FID
     C                     PARM           RYYMM
     C                     PARM           RTYPE
     C*
     C           END       TAG
     C                     SETON                     LR
     O* T A B L E S
     O*=====================================================================
**
         Processing Yr/Mth must not be blank.               01
                  Report Type must not be blank !           02
          Report Type must be A , P or V only !             03
             Month cannot be greater than 12 !              04
             Month cannot be equal to 0 !                   05
    Licensee/Satellite ID cannot be zero !                  06
    Licensee/Satellite ID doest not exist,pls check !       07
 Licensee/Satellite data not exist, please check !          08
```

### B.3 SFC753FM.DSPF (screen, 71 lines)

```
     A*%%TS  SD  20150605  104139  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150605  104139  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF03
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      CF05
     A                                      CF09
     A                                      KEEP
     A                                  1  2'SFC753'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18' Licensee/Satellite Class Count De-
     A                                      tails '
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
     A                                  6 11'Process Yr/Mth:'
     A                                      COLOR(WHT)
     A                                 10 11'Report Type...:'
     A                                      COLOR(WHT)
     A            RYYMM          6Y 0B  6 28COLOR(TRQ)
     A                                      EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                  8 11'Id............:'
     A                                      COLOR(WHT)
     A            FID            3Y 0B  8 28COLOR(TRQ)
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A            SFFRDS        40A  O  8 32COLOR(PNK)
     A                                 10 30' ( A=Active,P=Process,V=Voided,Bla-
     A                                      nk=All )'
     A                                      COLOR(WHT)
     A            RTYPE          1A  B 10 28
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A                                      COLOR(YLW)
```

## Appendix C: Prompt Version History

| Version | Date | Notes |
|---|---|---|
| Business View v2 + S601-S765 build instructions, batch-8 prompt (col-7 comment rule included) | 2026-12-20 | Generated for S678 from staged sources; ASCII only, no rendered images; mermaid fenced blocks for all figures; markdown-only deliverables. |

## Appendix D: Program Call Matrix

| Caller | Callee | Via | Condition |
|---|---|---|---|
| Menu S678 | SFC753CL | CALL | entry |
| SFC753CL | RTVUSRPRF | CL command | always (profile retrieval) |
| SFC753CL | SGM580 | CALL | always, before anything else |
| SFC753CL | SFC754RP | OVRPRTF | only after SGM580 returns 'OK' |
| SFC753CL | SFC753 | CALL | only after SGM580 returns 'OK' |
| SFC753 | SFCMST | file CHAIN | start-up (no-op, ID 0) and per-pass ID validation |
| SFC753 | MENUCTL | file CHAIN rec 1 | start-up |
| SFC753 | DAT508 | CALL | start-up |
| SFC753 | SFRDTL | file CHAIN | every pass reaching V7 |
| SFC753 | SFC754 | CALL | F7 with all validations passed, then exit |
