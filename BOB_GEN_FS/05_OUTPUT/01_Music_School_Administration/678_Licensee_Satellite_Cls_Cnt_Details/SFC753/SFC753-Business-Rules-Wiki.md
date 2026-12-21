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
