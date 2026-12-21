# SWS541 -- Licencee New Class Schedule Entry

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S708 |
| Menu name | Licencee New Class Schedule Entry |
| Entry program (CLP) | SWS541CL |
| Interactive program | SWS541 |
| Display file | SWS541FM |
| Batch job program | none -- no job is submitted; the entry screen, the lookups and the dispatch to the downstream programs run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12.7 |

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

This module implements the "Licencee New Class Schedule Entry" menu option
(S708): the licencee (franchise) variant of the web new-class schedule
entry process. An authorized school user opens a single entry screen that
carries the web upload year/month (pre-loaded with the current month), the
Franchise ID and the licencee School/Store. The Franchise ID and school can
be keyed by hand or picked with the Cmd 02 store search (shared franchise
school search program SFC667). Cmd 03 (View Active Records) validates the
header and opens the schedule viewing program (SWS550). On Accept (Cmd 07
or plain Enter) the header is validated and the WMT Class Schedule file
(SGMWSD) is looked up by (month, franchise, school): if no schedule row
exists for the combination, the add program SWS542 is opened with the flag
'A'; if at least one row exists, the existing-record program SWS543 is
opened with the flag 'B'. After the downstream program returns, the entry
screen re-displays.

On the screen (SWS541) the user:

- sees the current date with century in the header (and a time area that is
  never filled);
- sees the Web Upload Yr/Mth pre-loaded with the current year-month, and
  can change it (valid calendar month, allowed year range, no past months);
- keys in or searches the Franchise ID (the franchise description is shown
  on a hit) and the School/Store (the school description is shown on a
  hit);
- views the active schedule with Cmd 03;
- accepts with Cmd 07 or Enter (dispatch to SWS542 or SWS543) or cancels
  with Cmd 01.

The CL wrapper (SWS541CL) first retrieves the signed-in user (RTVUSRPRF)
and performs the program access check via SGM580 with user group 'SCH',
minimum access level 1 and PRGNM = 'SWS541' -- the program's own name;
there is no cross-naming quirk in this CLP. On a cancel code other than
'OK' it ends silently without showing any screen. The access check's
internal user number (&INNBR) is passed to the screen program, where it is
handed on to every downstream program. The screen, the lookups and the
dispatch all run in the user's interactive job: there is no SBMJOB and no
MSGJOBQ anywhere in the staged controller -- this module does not submit a
batch job.

The staged screen program is read-only: it contains no UPDATE, INSERT or
DELETE. The schedule rows themselves (WMT Class Schedule, including the web
publish date and web remove date added 28 Sept 2007 and the class number
added 05 Dec 2023) are created or changed by SWS542/SWS543, whose source is
not staged: everything that actually writes schedule rows is Unable to
determine from source code. SWS550 (view) is also not staged: its screen is
Unable to determine from source code. SGM525 and DAT506 (month and
year-range checks) are not staged either. The staged source carries visible
copy/paste residue from the non-licencee sibling of the web schedule
family: three commented-out file declarations (BLSTR, CHUAL, GMCCUL1),
four unused error messages, commented-out parameter lines and a commented-
out former past-month block -- each item is flagged in section 23 and in
the embedded Known Gaps.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SWS541CL.CLP | 31 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541CL.CLP |
| SWS541.RPG | 274 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541.RPG |
| SWS541FM.DSPF | 72 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541FM.DSPF |
| SGMWSD.pf (companion definition) | 30 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf |
| SGMWSDL6.lf (companion logical file) | 2 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSDL6.lf |
| SFC667 source (called program, interface read) | 263 (RPG) | 01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry\ |

The downstream programs SWS542, SWS543 and SWS550, and the date-check
programs SGM525 and DAT506: Not found (no staged source anywhere in
01_SOURCE_FILE). The shared utilities SGM580, DAT507, DAT508 and MENUCTL
are known-available (CTLSRC) per the batch dependency rule; the SFCSTR and
SFCMST file definitions are Not found (not staged).

Staged-file byte note: the staged SWS541.RPG contains 30 non-ASCII bytes
(invalid high bytes in the sequence-number area and a few in-line columns
-- legacy SEU change markers, so they are not comment markers; ground truth
verified: 274 lines, 95 column-7 '*' comment lines, 0 column-7 '-' lines;
three of the column-7 '*' lines are the commented-out file declarations of
BLSTR, CHUAL and GMCCUL1). Those bytes are not reproduced in this document.
The staged CLP and DSPF are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive entry program, the display file,
the validation logic, and the dispatch to SWS542/SWS543/SWS550, all as
traceable from the staged source. Out of scope (marked "Unable to determine
from source code" where relevant): the downstream programs SWS542 (add),
SWS543 (existing record) and SWS550 (view) -- screens, checks, files
written, flag meanings -- the SGM525 month check internals, the DAT506
year-range boundaries and message text, SGM580's on-screen failure
presentation, and the internal layouts of the unstaged files SFCSTR and
SFCMST.

## 2. Program Overview

### 2.1 SWS541CL.CLP (CL wrapper, 31 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the entry program with the access check's internal user number; end on access failure |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SWS541', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, IF/GOTO, CALL SWS541 PARM(&INNBR) |

Declared variables: &FLAG (char 1), &INCNTR (dec 8, value 0), &MINLVL (1 0,
value 1), &NAME (char 30), &INNBR (5 0, value 0), &CMD (char 1), &STRNUM
(3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SWS541'),
&USRLVL (1 0), &CANCOD (char 2). Of these, &FLAG, &INCNTR, &NAME and &CMD
are never used (&STRNUM and &SPELVL are passed to SGM580 at their initial
zero values) (observation O3).

Flow (all in the user's interactive job; no SBMJOB, no MSGJOBQ): retrieve
the signed-in user (RTVUSRPRF RTNUSRPRF(&ASUSR), no qualifier -- the
current user); CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
&PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO CMDLBL(END);
otherwise CALL PGM(SWS541) PARM(&INNBR); the END label: ENDPGM.

There is no MONMSG and no result check around the access call beyond the
cancel code.

### 2.2 SWS541.RPG (interactive program, OPM RPG, 274 lines)

| Attribute | Value |
|---|---|
| Header | Program Name SWS541; Written By TEECH; Modified On 28 Sept 2007 (TeeCH: "Added Web Publish Date and Web Remove Date for user to ADD/Remove Web published record"); 051223 TAYLH "Recompile due to SGMWSD add class#"; Description "WMT New Classes Schedule Entry (LICENCEE)" (differs from the menu name -- O1) |
| Type | OPM RPG (fixed format); 274 lines, 95 column-7 '*' comment lines (three of them the commented-out file declarations of BLSTR, CHUAL, GMCCUL1), 0 column-7 '-' lines; 30 invalid high bytes in the staged copy are legacy change markers, not comment markers |
| Files (live) | SWS541FMCF (E WORKSTN), MENUCTL (IF E DISK), SFCSTR (IF E K DISK), SGMWSD (IF E K DISK), SFCMST (IF E K DISK); commented out in the staged source (column 7 = '*'): BLSTR, CHUAL, GMCCUL1 (O7) |
| Tables/structures | ERR E-table (1 x 15 x 60) of screen messages, referenced ERR,1..ERR,11 via comma notation (texts 1-12 defined); TEMDAT/TEMMM/TEMDD temporary date-build fields; ENDMSG (60A) + ERREND (1-6) structure, declared but never referenced (O3) |
| Special descriptions | *PROGRAM QPROG, *PARMS QPARMS, QJOBN (244-253), QUSER (254-263) -- all declared, none referenced (O3) |
| Entry parameters | INNUMB (5 0, the internal user number from SGM580) -- matching the CL wrapper |
| Calls | DAT508, DAT507, SGM525, DAT506, SFC667, SWS550, SWS542, SWS543 |
| Subroutines | CHKSTR (school existence), VALIDV (full header validation) |

Processing outline (all references to source lines of SWS541.RPG):

1. Lines 43-44: *ENTRY PLIST with PARM INNUMB (5 0).
2. Lines 46-47: zero the Web Upload Yr/Mth and School/Store fields.
3. Line 49: CHAIN MENUCTL on the literal key 1 (indicator 99 never tested
   -- not a gate, O4); on a hit the two screen control lines are filled by
   same-name merging (REFFLD) with the MENUCTL record.
4. Line 53: CALL 'DAT508' returns the current date with century into SCDATE
   (the screen Date field).
5. Line 56: TIME operation into TTIME (6 0) -- a program field with no
   D-spec in the staged member and no display-file counterpart; the screen
   Time area (the DSPF field TIME) is therefore never filled (O2).
6. Lines 58-65: CALL 'DAT507' converts SCDATE (DMY) to YMD into OTDATE;
   Z-ADD into CURDTE (8 0, no D-spec, O2-note); MOVEL of the first six
   characters (YYYYMM) into CURYM.
7. Line 67: Z-ADD CURYM into SCHPYM -- the screen month field is pre-loaded
   with the current year-month.
8. Line 71: Z-ADD 0 into FID (franchise starts blank).
9. Line 73: EXSR DEFSCH -- commented out (copy/paste residue, O7).
10. Line 75: TAG START. Line 76: EXFMT SCRN1. Line 77: MOVEA '0000000'
    *IN,21 clears indicators 21-27 (O15). Line 78: blank the error line.
11. Line 80: Cmd 01 (key KA): GOTO END (cancel).
12. Lines 85-104: Cmd 02 (key KB) DO block: key list KEYS1 (FID, SCHSTR; a
    former franchise work-ID member is commented out, line 88); CALL
    'SFC667' with PARM FID and PARM STR# (30; a former work-ID parameter is
    commented out, line 93); if STR# is not zero, copy it into SCHSTR;
    blank PSNAME; CHAIN SFCSTR by KEYS1 (hit, indicator 99 off: PSNAME =
    school description); ENDDO -- no GOTO START inside the block (O6).
13. Lines 108-123: Cmd 03 (key KC) DO block: EXSR VALIDV; CALL 'SWS550'
    with PARM INNUMB, PARM FID, PARM SCHSTR (the former month parameter is
    commented out, line 120); ENDDO -- no GOTO START inside the block
    (O6).
14. Line 127: EXSR VALIDV -- the common tail, reached after the Cmd 02
    block, after the Cmd 03 block, or directly on Enter/Cmd 07.
15. Line 129: NKG (no error indicator 15-24 set) GOTO START -- a validation
    failure has already GOTO START from inside VALIDV, so this line passes
    only when the header is valid.
16. Lines 131-134: key list KEYRTR (SCHPYM, FID, SCHSTR).
17. Line 136: CHAIN SGMWSD by KEYRTR, not-found indicator 96.
18. Lines 137-145: indicator 96 (no record found): set flag 'A'; CALL
    'SWS542' with PARM INNUMB, SCHPYM, FID, SCHSTR, FLAG; ENDDO.
19. Lines 146-153: indicator 96 off (record found): set flag 'B'; CALL
    'SWS543' with PARM INNUMB, SCHPYM, FID, SCHSTR; ENDDO.
20. Line 155: GOTO START (re-display the entry screen).
21. Line 157: second KA test (GOTO END) -- unreachable dead code (O5).
22. Lines 159-160: TAG END; SETON LR.
23. Lines 164-177: BEGSR CHKSTR: if SCHSTR not zero, blank PSNAME, CHAIN
    SFCSTR by KEYS1 (hit: PSNAME = school description; miss: message 4,
    school field lock indicator 22, GOTO START).
24. Lines 182-257: BEGSR VALIDV: month zero -> message 1, lock 21,
    re-display; otherwise build the first-day-of-month date (TEMDAT/TEMMM/
    TEMDD -> XYYMM in YMD form -> ZYYMM in DMY form, line 194; CALL
    'DAT507' YMD-to-DMY into ZYYMM, lines 195-199 -- redundant double
    conversion, O13); CALL 'SGM525' with the date and a 1-character flag
    (flag 'Y' -> message 2, lock 21, re-display; O8); CALL 'DAT506' with
    the date, the flag and the error field (flag 'Y' -> lock 21, re-display
    with the message written by DAT506; O9); month strictly before the
    current month -> message 9, lock 21, re-display (the commented-out
    lines 111-116 hold the former, stricter IFGE version with a past-month
    flag and message 12, O7); franchise zero -> blank franchise name,
    message 10, lock 23, re-display; blank franchise name, CHAIN SFCMST by
    FID (hit: franchise description into the name field; miss: message 11,
    lock 23, re-display); school zero -> blank school name, message 6, lock
    22, re-display; otherwise EXSR CHKSTR.
25. Lines 259-274: the message table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the twelve message texts listed in section
    17.

### 2.3 SWS541FM.DSPF (display file, 72 lines)

One record in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT, MSGLOC(24),
file-level PRINT attribute unused by any output specification,
ROLLUP(88)/ROLLDOWN(89) with no subfile to act on -- O14):

- SCRN1: CF01, CF02, CF07, CF03, KEEP. 'SWS541' (1,2, white); the CTLCTR
  control line (1,18, reverse video, filled from MENUCTL by name); the
  reverse-video title "LICENCEE Web New Classes Schedule-Entry" (2,18);
  'Date:' (1,65) and SCDATE (1,71, 8Y0 dd/mm/yyyy, yellow high intensity,
  edit word '  /  /    '); 'Time:' (2,65) and the TIME field (2,71, yellow)
  -- never filled by the program (O2); 'Web Upload Yr/Mth..:' (7,13) with
  SCHPYM (6Y0, B input, 7,34, EDTCDE(Z), cyan, reversed and protected under
  indicator 21) and '( YYYYMM )' (7,41); 'Franchise ID.......:' (9,13) with
  FID (3Y0, B input, 9,34, EDTCDE(Z), yellow, reversed and protected under
  indicator 23) and FNAME (40A, O, 9,38); 'School / Store ....:' (11,13)
  with SCHSTR (3Y0, B input, 11,34, EDTCDE(Z), cyan, reversed and protected
  under indicator 22) and PSNAME (35A, O, 11,38, blue); ERROR (60A, O,
  20,12, red); the CTLSCR control line (21,2, underlined, filled from
  MENUCTL by name); 'Cmd 01 = Return' (22,2), 'Cmd 02 = Srch Store'
  (22,27), 'Cmd 03 = View Active Records' (22,52, pink); 'Cmd 07 = Accept'
  (23,65, red).

Command functions: CF01 (F1 = Cmd 01 Return, key A), CF02 (F2 = Cmd 02
Srch Store, key B), CF03 (F3 = Cmd 03 View Active Records, key C), CF07
(F7 = Cmd 07 Accept, key in). Indicator usage: 21 (month field lock), 22
(school field lock), 23 (franchise field lock), 88/89 (roll-up/roll-down,
never set -- no subfile exists).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Enter the web upload month, franchise and licencee school for a new class schedule; on accept, open the add schedule screen when no WMT Class Schedule row exists for the combination, or the existing-record screen when one does |
| Trigger | Menu option "Licencee New Class Schedule Entry" (S708) |
| Entry | SWS541CL (access check via SGM580; calls SWS541 with the internal user number) |
| Inputs | Web Upload Yr/Mth (6-digit YYYYMM, defaulted to the current month), Franchise ID (3-digit), School/Store (3-digit, optionally via the Cmd 02 search); Cmd 03 view; Cmd 07/Enter accept |
| Outputs | On accept: a 4-parameter (plus flag 'A' on the add path) handoff to SWS542 or SWS543; no spooled report |
| Files written | none in the staged source |
| Files read | SGMWSD (chained by month/franchise/school on accept), SFCSTR (chained by franchise/school), SFCMST (chained by franchise), MENUCTL (chained once at start) |
| Programs called | SGM580 (controller); DAT508, DAT507, SGM525, DAT506, SFC667, SWS550, SWS542, SWS543 (screen) |
| Batch job | No -- no SBMJOB and no MSGJOBQ in the staged controller; the screen and the dispatch run synchronously in the user's interactive job |

Feature list:

- F1 -- Access gate: school-user check (SGM580, 'SCH', minimum level 1,
  'SWS541'); silent end on failure.
- F2 -- Entry screen with date header, pre-loaded current month, franchise
  and school fields with description fill.
- F3 -- Cmd 02: franchise school search (SFC667) writing back the selected
  franchise ID and school number; description fill on a hit.
- F4 -- Cmd 03: header validation then schedule view (SWS550).
- F5 -- Header validation on every pass: month (mandatory, YYYYMM calendar
  month, year range, no past months), franchise (mandatory, exists), school
  (mandatory, exists under the franchise); red error line + field lock.
- F6 -- Accept dispatch: SGMWSD existence test by (month, franchise,
  school); no record -> SWS542 with flag 'A'; record -> SWS543 with flag
  'B'; re-display on return.
- F7 -- Cmd 01: return to the menu at any time.

## 4. Logical Application Structure

| Component | Type | Responsibility |
|---|---|---|
| SWS541CL | CL wrapper | Owns the access gate and the hand-off of the internal user number; ends on access failure |
| SWS541 | Interactive RPG (screen loop) | Pre-load, validate, lookup (Cmd 02 / Cmd 03) and dispatch; read-only data access |
| SWS541FM | Display screen | One 24x80 record; four recognized commands; three field-lock indicators |
| VALIDV / CHKSTR | Subroutines inside SWS541 | The 8-check header validation and the school existence sub-check |
| SGM580 / DAT508 / DAT507 / SGM525 / DAT506 | Shared utilities | Access check, date with century, date conversion, month validity, year range |
| SFC667 | Shared search program | Franchise school search screen (Cmd 02) |
| SWS550 / SWS542 / SWS543 | Downstream web-schedule programs | View, add, existing-record handling (not staged) |
| SGMWSD / SFCSTR / SFCMST / MENUCTL | Data files | Schedule existence test, school master, franchise master, screen control |

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu option invokes SWS541CL. The wrapper retrieves the signed-in
   user (RTVUSRPRF, no qualifier) and calls SGM580 with user group 'SCH',
   minimum access level 1, program 'SWS541', and the user's internal number
   as the output parameter. If the cancel code is not 'OK', the wrapper
   ends (ENDPGM) without showing anything.
2. On success the wrapper calls SWS541 with the internal user number. The
   screen program zeros the month and school fields, chains the menu
   control record (miss not a gate; on a hit the two screen control lines
   fill by name), takes the current date with century (DAT508) for the
   header, computes the current time into a program field (the screen time
   area is never filled), converts the date to YMD (DAT507), derives the
   current year-month (YYYYMM) and pre-loads it into the Web Upload
   Yr/Mth field; the franchise field is zeroed.
3. The screen loop (TAG START) passes the screen to the user, clears the
   field-lock indicators (21-27) and blanks the error line.
4. Cmd 01 ends the module (SETON LR at TAG END).
5. Cmd 02 opens the franchise school search (SFC667) with the current
   franchise ID and a 30-digit work number. If a school was selected, its
   number is written into the School/Store field (the franchise ID is
   written back as well). The school master is chained by (franchise,
   school); on a hit the school description is shown. The block then falls
   into step 7 (as staged; see observation O6).
6. Cmd 03 first runs the full header validation (step 7); only if valid,
   the schedule viewing program SWS550 is opened with the internal user
   number, the franchise ID and the school. On return the block falls into
   step 7 as well (as staged; observation O6).
7. The common tail (reached after Cmd 02, after Cmd 03, or on plain
   Enter/Cmd 07): the header validation runs -- month mandatory, month a
   valid calendar month (SGM525), month within the year range (DAT506),
   month not a past month (strictly before the current month), franchise
   mandatory and present in the franchise master (description fill on a
   hit), school mandatory and present in the licensee school master under
   the keyed franchise (description fill on a hit). Any failure shows the
   red error message, locks the failing field and re-displays the screen.
8. If the header is valid, the WMT Class Schedule file is chained by
   (month, franchise, school). No record found: the flag 'A' is set and
   SWS542 is opened with the internal user number, the month, the
   franchise, the school and the flag. A record found: the flag 'B' is set
   and SWS543 is opened with the internal user number, the month, the
   franchise and the school.
9. After either downstream program returns, the loop re-displays the entry
   screen (GOTO START) and waits for the next key.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option Licencee New Class Schedule Entry S708"] --> B["SWS541CL controller"]
    B --> C["SGM580 access check: user group SCH, minimum level 1, program SWS541"]
    C --> D{"Access check returned OK"}
    D -->|not OK| E["End silently, no screen"]
    D -->|OK| F["SWS541 entry screen: pre-load date, current month, zero franchise and school"]
    F --> G{"User key"}
    G -->|Cmd 01 Return| H["End the module"]
    G -->|Cmd 02 Srch Store| I["SFC667 franchise school search: selected franchise ID and school number written back, school description filled on hit"]
    G -->|Cmd 03 View Active Records| J["Run header validation, then SWS550 view active schedule"]
    G -->|Enter or Cmd 07 Accept| K["Run header validation: month format, year range, past month, franchise exists, school exists"]
    I --> K
    J --> K
    K -->|month, franchise or school error| L["Red error message, failing field locked, re-display"]
    L --> G
    K -->|valid| M{"WMT Class Schedule record exists for month, franchise and school"}
    M -->|no record| N["Open SWS542 add program with flag A"]
    M -->|record exists| O["Open SWS543 existing-record program with flag B"]
    N --> P["Return to the entry screen"]
    O --> P
    P --> G
```

## 6. Decision Logic

| # | Decision | Where | True branch | False branch |
|---|---|---|---|---|
| D1 | Access check cancel code = 'OK'? | SWS541CL | CALL SWS541 with the internal user number | ENDPGM (silent end) |
| D2 | Cmd 01 (key A) pressed? | SWS541, after each screen pass | GOTO END (module over) | continue |
| D3 | Cmd 02 (key B) pressed? | SWS541 | SFC667 search; write back selection; description fill on hit; fall into D5 | continue |
| D4 | Cmd 03 (key C) pressed? | SWS541 | validate (D5-D12); if valid, SWS550 view; fall into D5 | continue |
| D5 | Month zero? | VALIDV | message 01, month locked, re-display | continue (D6) |
| D6 | SGM525 flag = 'Y' (month rejected)? | VALIDV | message 02, month locked, re-display | continue (D7) |
| D7 | DAT506 flag = 'Y' (year range rejected)? | VALIDV | DAT506's message, month locked, re-display | continue (D8) |
| D8 | Month < current year-month? | VALIDV | message 09, month locked, re-display | continue (D9) |
| D9 | Franchise zero? | VALIDV | message 10, franchise locked, re-display | continue (D10) |
| D10 | SFCMST chain found the franchise? | VALIDV | description fill | message 11, franchise locked, re-display |
| D11 | School zero? | VALIDV | message 06, school locked, re-display | continue (D12) |
| D12 | SFCSTR chain found the school under the franchise? | CHKSTR | description fill | message 04, school locked, re-display |
| D13 | No error indicator 15-24 set after validation? | common tail (NKG) | continue to D14 | (cannot happen -- VALIDV re-displays first) |
| D14 | SGMWSD chain found a row for (month, franchise, school)? | common tail | flag 'B', CALL SWS543 | flag 'A', CALL SWS542 |

After D14 either way: GOTO START (re-display the entry screen).

## 7. State Transitions

| State | Meaning | Entered from | Exits to |
|---|---|---|---|
| ACCESS | SGM580 check running | menu invocation | ENTRY (OK) / TERMINATED (not OK) |
| ENTRY | entry screen waiting for a key | ACCESS, ADD, EXIST, VIEW, SEARCH, VALIDATION | SEARCH (Cmd 02), VIEW (Cmd 03, if valid), VALIDATION (Cmd 03 if invalid / Enter / Cmd 07 / fall-through), TERMINATED (Cmd 01) |
| SEARCH | SFC667 franchise school search open | ENTRY | VALIDATION (on return, as staged) |
| VIEW | SWS550 schedule view open | ENTRY (header valid) | VALIDATION (on return, as staged) |
| VALIDATION | header validation running | ENTRY, SEARCH, VIEW | ENTRY (any error), ADD (valid, no record), EXIST (valid, record found) |
| ADD | SWS542 add schedule open (flag 'A') | VALIDATION | ENTRY (on return) |
| EXIST | SWS543 existing-record schedule open (flag 'B') | VALIDATION | ENTRY (on return) |
| TERMINATED | module over | ACCESS, ENTRY | (menu) |

The SEARCH and VIEW states flow into VALIDATION rather than back to ENTRY:
as staged, the DO/ENDDO blocks of Cmd 02 and Cmd 03 contain no GOTO START,
so control continues into the common tail after the called program
returns (observation O6; whether that was intended is Unable to determine
from source code).

## 8. Business Rules

# Licencee New Class Schedule Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licencee New Class Schedule Entry
module (menu S708: controller program SWS541CL, interactive program SWS541,
display file SWS541FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the entry screen for the licencee (franchise) variant of the
web new-class schedule entry process. An authorized school user opens the
screen with the current web upload year/month pre-loaded, then keys in the
Franchise ID and the licencee School/Store (either by hand or looked up with
the Cmd 02 store search, which opens the shared franchise school search
program SFC667). Cmd 03 validates the header and opens the schedule viewing
program (SWS550). On Accept (Cmd 07 or plain Enter), the program checks
whether a web class schedule record already exists for that month, franchise
and school in the WMT Class Schedule file: if none exists it hands over to
the add program (SWS542, flag 'A'); if one exists it hands over to the
existing-record program (SWS543, flag 'B'). SWS542, SWS543 and SWS550 are
not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

This module is the "Licencee" variant of the web schedule family; its
non-licencee sibling is menu S706 (Web New Classes Schedule Entry, program
SWS537), which is a separate module and is not documented here. The staged
source of SWS541 carries visible copy/paste residue from that family
(commented-out file declarations and unused error messages); each item is
flagged in Known Gaps.

Source basis: staged members SWS541CL.CLP (31 lines), SWS541.RPG (274 lines),
SWS541FM.DSPF (72 lines) in
01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry, plus the staged
file definitions SGMWSD.pf and SGMWSDL6.lf in
01_SOURCE_FILE\_SUBPROGRAMS and the staged source of the called program
SFC667 (01_SOURCE_FILE\SFC667CL_LicensesSatellite_School_Enquiry). No live
system access was used; wherever the staged source cannot prove a behaviour,
the statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (30 non-ASCII bytes in total, scattered in the sequence area and
a few in-line columns; each renders as a replacement character). Those
markers are not comment markers; a line is a comment only when column 7 is
'*' or '-'. Ground truth verified for SWS541.RPG: 274 lines, 95 comment
lines (column 7 = '*'), 0 commented-out code lines (column 7 = '-'). Of
these, three are file-declaration lines (the declarations of the BLSTR,
CHUAL and GMCCUL1 files, staged with column 7 = '*'), so those three files
are NOT declared as live in the staged source -- see Known Gaps.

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

The Licencee New Class Schedule Entry menu option is the front door of the
licencee web class schedule entry process. Licencee (franchise) schools
publish their new class schedules on the web: the schedule rows live in the
WMT Class Schedule file, keyed per schedule month, franchise, school, course
unit, schedule date and start time, and each row carries a web publish date
and a web remove date (both added on 28 Sept 2007, per the staged
modification history) that control whether the row is published.

The user is presented with a single entry screen (title "LICENCEE Web New
Classes Schedule-Entry"). The current date and a time area are shown in the
header. The Web Upload Yr/Mth field is pre-loaded with the current
year-month and must be a valid month in YYYYMM format, within the allowed
year range, and not a past month. The Franchise ID (3 digits) must exist in
the franchise master (the franchise description is then shown beside the
field). The School/Store number (3 digits) must exist in the licensee
school master for that franchise (the school description is then shown).
Both can be filled by the Cmd 02 store search, which opens the shared
franchise school search (SFC667, "Licenses/Satellite School Enquiry"
family) and writes the selected franchise ID and school number back into the
screen. Cmd 03 (View Active Records) validates the header and opens the
schedule viewing program SWS550. On Accept the program looks up the web
schedule file by month, franchise and school: no record yet, the add
program SWS542 is opened (flag 'A'); a record exists, the existing-record
program SWS543 is opened (flag 'B').

| Program | Type | Purpose |
|---|---|---|
| SWS541CL | CL controller | access check (SGM580); pass the internal user number to the screen program and run it; end on access failure |
| SWS541 | Interactive RPG | one entry screen: pre-load date and current month; validate month, franchise and school on every pass; Cmd 02 store search (SFC667); Cmd 03 view (SWS550); on accept dispatch to SWS542 (add) or SWS543 (existing record) |
| SWS541FM | Display file | the entry screen (title "LICENCEE Web New Classes Schedule-Entry"); legends Cmd 01 = Return, Cmd 02 = Srch Store, Cmd 03 = View Active Records, Cmd 07 = Accept |
| SFC667 | Franchise school search (called on Cmd 02) | shared search screen of licensee/satellite schools; returns the selected franchise ID and school number. Source staged (its own folder); documented here only as far as the interface proves |
| SWS550 | Schedule viewing (called on Cmd 03) | view the active schedule for the validated header. Source not staged: behaviour is Unable to determine from source code |
| SWS542 | Add schedule (called on accept when no web schedule record exists) | receives the internal user number, month, franchise, school and flag 'A'. Source not staged: behaviour is Unable to determine from source code |
| SWS543 | Existing-record schedule (called on accept when a web schedule record exists) | receives the internal user number, month, franchise and school. Source not staged: behaviour is Unable to determine from source code |

The staged screen program is read-only with respect to all files: it chains
the menu control, the franchise master, the licensee school master and the
WMT Class Schedule file, and reads the display file. It contains no UPDATE,
INSERT or DELETE. The schedule rows themselves are created or changed by
SWS542/SWS543, which are not staged.

## 2. How to Access This Module

This module is offered as menu option "Licencee New Class Schedule Entry"
(S No 708) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SWS541'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen, the store search, the view
and the dispatch to the add/existing-record programs -- runs in the same
interactive job: no batch job is submitted and no job-queue announcement is
made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 708) | (option number not confirmed from source) | SWS541CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SWS541-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licencee New Class Schedule Entry Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Set the Web Upload Year and Month | P0 | BR-004, BR-005, BR-006 |
| US-003 | Select the Franchise and the Licencee School | P0 | BR-007, BR-008 |
| US-004 | Search a Licencee School with Cmd 02 | P1 | BR-009 |
| US-005 | View the Active Schedule with Cmd 03 | P1 | BR-010 |
| US-006 | Accept and Open the Add or Existing-Record Schedule Screen | P0 | BR-011, BR-013 |
| US-007 | See Clear Validation Feedback | P0 | BR-004 to BR-008, BR-014 |
| US-008 | Return to the Menu | P0 | BR-012 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SWS541'. If the check does not return OK, the controller ends
immediately: no screen, no schedule work, and no message raised by the
controller itself (the failure presentation is the shared check program's
own). The program name passed to the check matches this module's own
program name -- no cross-naming quirk. The access check's internal user
number is then passed to the screen program, where it is handed on to the
view/add/existing-record programs.

Source: SWS541CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SWS541'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SWS541) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen, the store search, the
view and the dispatch to the add/existing-record programs all run in the
user's own job. There is no SBMJOB and no MSGJOBQ call anywhere in the
staged controller.

Source: SWS541CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SWS541) PARM(&INNBR), then ENDPGM.

### BR-003: The current date, time and the current month are pre-loaded at open

At start the screen program reads the menu control record (a miss does not
stop the run -- the result indicator is never tested; on a hit the two
screen control lines are filled from it by name). It takes the current date
with century for the screen header, computes the current time into a program
field (the screen time area is never filled -- see Known Gaps), converts the
date to year-month-day and pre-loads the Web Upload Yr/Mth field with the
current year-month (YYYYMM). The Franchise ID and the School/Store fields
start at zero (blank).

Source: SWS541.RPG -- CHAIN MENUCTL key 1 (indicator 99 never tested);
CALL 'DAT508' (screen date with century); TIME operation into a program
field; CALL 'DAT507' (DMY to YMD) into the system date; MOVEL of the first
six characters (YYYYMM) into SCHPYM (the Web Upload Yr/Mth screen field);
Z-ADD 0 into FID (Franchise ID) and SCHSTR (School/Store).

### BR-004: The Web Upload Yr/Mth must be a valid month in YYYYMM format

The Web Upload Yr/Mth is mandatory. If it is zero (blank), "Web Upload
Yr/Mth must not be blank !" is shown and the month field is locked. The
value is then treated as the first day of that month and checked as a
calendar month by the shared date-check program SGM525; if that check
rejects the value, "Web Upload Yr/Mth must be in YYYYMM format." is shown
and the month field is locked. (SGM525 is not staged: it is used here as a
flag-returning validity check -- its flag value 'Y' means "reject" in this
context; the program's own definition is Unable to determine from source
code.)

Source: SWS541.RPG -- VALIDV subroutine: SCHPYM IFEQ *ZERO: message 1,
field-lock indicator 21, re-display; otherwise build first-day-of-month
date and CALL 'SGM525' with the date and a 1-character flag; flag = 'Y':
message 2, indicator 21, re-display.

### BR-005: The Web Upload Yr/Mth must be within the allowed year range

After the format check, the month is passed to the shared year-range check
DAT506 together with the screen error line; if DAT506 rejects the value it
writes its own message into the error line and the screen re-displays with
the month field locked. The source comment reads "in valid year range".
DAT506 is not staged: the exact range boundaries and the exact message text
are Unable to determine from source code.

Source: SWS541.RPG -- VALIDV subroutine: MOVEL *BLANKS of the flag, CALL
'DAT506' with the date, the flag and the 60-character error field; flag =
'Y': field-lock indicator 21, re-display (message supplied by DAT506).

### BR-006: Past months are not allowed to view or input

The Web Upload Yr/Mth must not be earlier than the current month: a value
strictly less than the current year-month is rejected with "Past Month
Schedule not allowed to View/Input !" and the month field is locked. The
current month itself is allowed (the test is strictly-less-than). An older,
stricter version of this rule (which would have blocked the current month
too, using a "past-month" flag and message 12 "Only Past Upload Yr/Mth
records allowed to COPY/VIEW !") exists in the staged source only as
commented-out code and is inactive.

Source: SWS541.RPG -- VALIDV subroutine: SCHPYM IFLT CURYM (current
year-month computed at start): message 9, indicator 21, re-display.
Commented-out block (lines 111-116, column 7 = '*'): former IFGE test,
past-month flag and message 12 reference -- inactive.

### BR-007: The Franchise ID must be present and must exist in the franchise master

The Franchise ID is mandatory: if it is zero, "Franchise ID must not be
blank !" is shown and the franchise field is locked. Otherwise the
franchise master is looked up by the Franchise ID; on a miss "Franchise ID
not exist, please check !" is shown and the franchise field is locked; on a
hit the franchise description is shown beside the field.

Source: SWS541.RPG -- VALIDV subroutine: FID IFEQ 0: blank the franchise
name, message 10, indicator 23, re-display; otherwise CHAIN SFCMST by FID
(miss: message 11, indicator 23, re-display; hit: franchise description
field SFFRDS into the screen name field).

### BR-008: The School/Store must be present and must exist in the licensee school master

The School/Store is mandatory: if it is zero, "School must not be blanks !"
is shown and the school field is locked. Otherwise the licensee school
master is looked up by the key (Franchise ID, School/Store number); on a
miss "Licencee School/Store not exist, please check !" is shown and the
school field is locked; on a hit the school description is shown beside the
field. A school that exists under another franchise therefore fails the
check for the franchise that was keyed in.

Source: SWS541.RPG -- VALIDV subroutine: SCHSTR IFEQ 0: message 6,
indicator 22, re-display; otherwise EXSR CHKSTR: key list (FID, SCHSTR),
CHAIN SFCSTR (miss: message 4, indicator 22, re-display; hit: school
description field SFLOCD into the screen name field).

### BR-009: Cmd 02 searches a licencee school through the franchise school search

Cmd 02 (Srch Store) opens the shared franchise school search program
SFC667, passing the Franchise ID and a 30-digit work number. SFC667
displays a searchable list of licensee/satellite schools and returns the
selection: if a school number was selected it is written into the
School/Store field, and the Franchise ID is written back as well. The
program then looks up the licensee school master by (Franchise ID,
School/Store) and, on a hit, shows the school description; on a miss no
error is raised at that point (the store is re-validated on the next pass).
As staged, the DO/ENDDO search block has no GOTO to the screen after the
lookup -- control continues into the common tail (validation and dispatch,
BR-011); whether that fall-through was intended is Unable to determine from
source code (see Known Gaps).

Source: SWS541.RPG -- KB block: key list (FID, SCHSTR); CALL 'SFC667' with
FID and a 30-digit work number (one further parameter, the former franchise
work ID, is commented out); if the returned work number is not zero, copy it
into SCHSTR; blank the school name, CHAIN SFCSTR (hit: school description
into the name field); ENDDO -- no GOTO START inside the block. SFC667
staged source confirms the selection semantics (selected franchise/school
numbers returned to the caller).

### BR-010: Cmd 03 views the active schedule for the validated header

Cmd 03 (View Active Records) first runs the full header validation
(BR-004 to BR-008); only if the header is valid does it open the schedule
viewing program SWS550, passing the internal user number, the Franchise ID
and the School/Store (a former Web Upload Yr/Mth parameter to SWS550 is
commented out in the staged source and inactive). SWS550 is not staged: its
screen and its checks are Unable to determine from source code. As staged,
after SWS550 returns, control continues into the common tail (BR-011);
whether that fall-through was intended is Unable to determine from source
code.

Source: SWS541.RPG -- KC block: EXSR VALIDV; CALL 'SWS550' PARM INNUMB,
PARM FID, PARM SCHSTR (PARM SCHPYM commented out, line 120); ENDDO -- no
GOTO START inside the block.

### BR-011: Accept dispatches to the add program when no web schedule record exists, and to the existing-record program when one does

On Accept (Cmd 07, or plain Enter) the full header validation runs first
(BR-004 to BR-008). If valid, the WMT Class Schedule file is looked up by
the key prefix (Web Upload Yr/Mth, Franchise ID, School/Store). If no
schedule row exists for that combination, the flag 'A' is set and the add
program SWS542 is opened with the internal user number, the month, the
franchise, the school and the flag. If at least one row exists, the flag
'B' is set and the existing-record program SWS543 is opened with the
internal user number, the month, the franchise and the school. After either
program returns, the entry screen is re-displayed. The meaning of the 'A'/'B'
flag values and the screens of SWS542/SWS543 themselves are Unable to
determine from source code (both programs are not staged); the dispatch
condition (record absent versus present in SGMWSD) is provable from the
staged source.

Source: SWS541.RPG -- common tail after the command-key blocks: EXSR
VALIDV; if no error indicator is set, key list (SCHPYM, FID, SCHSTR) and
CHAIN SGMWSD; not-found indicator on: flag 'A', CALL 'SWS542' with INNUMB,
SCHPYM, FID, SCHSTR, FLAG; found: flag 'B', CALL 'SWS543' with INNUMB,
SCHPYM, FID, SCHSTR; GOTO START (re-display).

### BR-012: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return) ends the module on the first pass it is pressed: the
program sets the return flag and no validation, lookup or dispatch takes
place.

Source: SWS541.RPG -- KA test immediately after the screen pass: GOTO END;
END tag sets the return indicator. (A second, later KA test after the
dispatch tail is unreachable dead code -- see Known Gaps.)

### BR-013: The screen program is read-only; schedule rows are written by SWS542/SWS543

The staged screen program contains no UPDATE, INSERT or DELETE of any file:
it chains the menu control, the franchise master, the licensee school
master and the WMT Class Schedule file, and reads the display file. The
schedule rows (including the web publish date and web remove date) are
created or changed by SWS542 and SWS543, which are not staged: their file
updates are Unable to determine from source code.

Source: SWS541.RPG -- opcode inventory: EXFMT, CHAIN (MENUCTL, SFCSTR,
SFCMST, SGMWSD) and CALL only; no UPDATE/INSERT/DELETE in the staged member.

### BR-014: Validation runs on every screen pass, with the failing field locked

The header validation (month, franchise, school) is not gated on the Accept
key: it runs after Cmd 02, after Cmd 03, and on every Enter/Accept pass,
because the common tail follows all command-key blocks. When a check fails,
the red error line shows the message and the failing field is reversed and
protected (no further input on it) until the next screen pass, at which
point all locks are cleared and the error line is blanked.

Source: SWS541.RPG -- EXFMT at the START tag, then MOVEA of zeroes into
indicators 21-27 and blank of the error field on every pass; VALIDV is
reached from the KC block and from the common tail; field locks 21 (month),
22 (school), 23 (franchise) applied per failed check. SWS541FM.DSPF --
DSPATR(RI) and DSPATR(PC) on the month field under indicator 21, on the
school field under 22, on the franchise field under 23.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option Licencee New Class Schedule Entry S708"] --> B["SWS541CL controller"]
    B --> C["SGM580 access check: user group SCH, minimum level 1, program SWS541"]
    C --> D{"Access check returned OK"}
    D -->|not OK| E["End silently, no screen"]
    D -->|OK| F["SWS541 entry screen: pre-load date, current month, zero franchise and school"]
    F --> G{"User key"}
    G -->|Cmd 01 Return| H["End the module"]
    G -->|Cmd 02 Srch Store| I["SFC667 franchise school search: selected franchise ID and school number written back, school description filled on hit"]
    G -->|Cmd 03 View Active Records| J["Run header validation, then SWS550 view active schedule"]
    G -->|Enter or Cmd 07 Accept| K["Run header validation: month format, year range, past month, franchise exists, school exists"]
    I --> K
    J --> K
    K -->|month, franchise or school error| L["Red error message, failing field locked, re-display"]
    L --> G
    K -->|valid| M{"WMT Class Schedule record exists for month, franchise and school"}
    M -->|no record| N["Open SWS542 add program with flag A"]
    M -->|record exists| O["Open SWS543 existing-record program with flag B"]
    N --> P["Return to the entry screen"]
    O --> P
    P --> G
```

## 6. Validation Rules

All checks run in the VALIDV routine (and the CHKSTR sub-check) on the
passes described in BR-014. Order as coded:

| Order | Rule | Failure message (verbatim) | Failing field |
|---|---|---|---|
| 1 | Web Upload Yr/Mth not blank (zero) | Web Upload Yr/Mth must not be blank ! | Web Upload Yr/Mth |
| 2 | Web Upload Yr/Mth is a valid calendar month (SGM525 date check) | Web Upload Yr/Mth must be in YYYYMM format. | Web Upload Yr/Mth |
| 3 | Web Upload Yr/Mth within the allowed year range (DAT506) | (message written by DAT506 into the error line; text Unable to determine from source code) | Web Upload Yr/Mth |
| 4 | Web Upload Yr/Mth not a past month (strictly before current month) | Past Month Schedule not allowed to View/Input ! | Web Upload Yr/Mth |
| 5 | Franchise ID not blank (zero) | Franchise ID must not be blank ! | Franchise ID |
| 6 | Franchise ID exists in the franchise master (SFCMST) | Franchise ID not exist, please check ! | Franchise ID |
| 7 | School/Store not blank (zero) | School must not be blanks ! | School/Store |
| 8 | School/Store exists in the licensee school master for that franchise (SFCSTR by franchise + school) | Licencee School/Store not exist, please check ! | School/Store |

Each failure shows the message on the red error line, reverses and protects
the failing field, and re-displays the screen (input preserved). On every
new screen pass the locks are cleared and the error line blanked.

## 7. Data Entities

Business names; physical file names in parentheses.

| Business entity | Physical file | Role in this module |
|---|---|---|
| WMT Class Schedule (web class schedule rows) | SGMWSD | Looked up on accept by (schedule month, franchise ID, school number) to decide add (SWS542) versus existing record (SWS543). Definition staged (SGMWSD.pf). Read only. |
| Licencee school (franchisee school/store master) | SFCSTR | School existence check for the keyed/searched school under the keyed franchise; school description fill. Definition not staged. Read only. |
| Franchise (franchise master) | SFCMST | Franchise ID existence check; franchise description fill. Definition not staged. Read only. |
| Menu control | MENUCTL | Control lines of the screen, read once at start. Available (CTLSRC). Read only. |
| Entry request (logical) | (no physical file) | The accepted header handed to SWS542/SWS543: internal user number, month, franchise, school, and the A/B flag on the add path. |

Declared but commented out in the staged source (column 7 = '*'), therefore
not live declarations: BLSTR, CHUAL, GMCCUL1 -- copy/paste residue from the
non-licencee sibling (see Known Gaps).

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SWS541CL | Access check (user group 'SCH', minimum level 1, program 'SWS541') | Available (CTLSRC) |
| SWS541 | SWS541CL | The entry program (this module); receives the internal user number | Available (SCSRC) -- staged with this module |
| DAT508 | SWS541 | Current system date with century for the screen header | Available (CTLSRC) |
| DAT507 | SWS541 | Date format conversion (DMY to YMD at start) | Available (CTLSRC) |
| SGM525 | SWS541 | Calendar-month validity check of the Web Upload Yr/Mth (flag 'Y' = reject) | Not found |
| DAT506 | SWS541 | Year-range check of the Web Upload Yr/Mth (writes its own message on rejection) | Not found |
| SFC667 | SWS541 | Franchise school search (Cmd 02); returns the selected franchise ID and school number | Available (SCSRC) -- staged in its own folder (S708 comparison read) |
| SWS550 | SWS541 | View active schedule (Cmd 03) | Not found |
| SWS542 | SWS541 | Add schedule (accept, no existing record; flag 'A') | Not found |
| SWS543 | SWS541 | Existing-record schedule (accept, record present; flag 'B') | Not found |

### Database Files Used

| File | Purpose | Availability |
|---|---|---|
| SWS541FM | The entry screen (display file) | Available (SCSRC) -- staged with this module |
| MENUCTL | Screen control lines, read once at start | Available (CTLSRC) |
| SFCSTR | Licencee school master: school existence and description | Not found (definition not staged) |
| SFCMST | Franchise master: franchise existence and description | Not found (definition not staged) |
| SGMWSD | WMT Class Schedule: accept-time existence check (add vs existing) | Available; file definition staged (SGMWSD.pf in _SUBPROGRAMS); logical file SGMWSDL6 (keyed by Class#) also staged, not referenced by this module |
| BLSTR / CHUAL / GMCCUL1 | F-spec lines commented out in the staged source (column 7 = '*'); not live declarations, no reference in the active code | Not found (definitions not staged; declarations inactive) |

## 9. Security and Authorization

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SWS541' -- its own name, so there is no cross-naming quirk.
Failure = silent end of the controller (no screen, no message of its own).
The signed-in user id is retrieved with RTVUSRPRF immediately before the
check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in
the user's interactive job.

Layer 2 (data scope): the staged screen program performs no per-school user
authorization of its own -- the file declaration that would carry the user's
school access rows (CHUAL, the non-licencee sibling's user access level
control file) is commented out in the staged source, and the error message
"You are not authorised to access this school." (message 05) is defined but
never used. The practical scope control comes from (a) the SGM580 entry
check, (b) the franchise school search SFC667, whose staged source filters
the school list by the user's authorization data, and (c) the IBM i object
authority on the files and the downstream SWS542/SWS543 programs (not
staged: their own checks are Unable to determine from source code). A user
who keys an arbitrary school number is only checked for existence in the
licensee school master under the keyed franchise (BR-008) -- see Known Gaps
for the business risk.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 10. Error Messages

All messages come from the screen program's own message table (15 slots,
60 characters each). Message presentation: red line on row 20; the failing
field is reversed and protected.

| No | Message (verbatim) | Used in staged source? | Trigger |
|---|---|---|---|
| 01 | Web Upload Yr/Mth must not be blank ! | Yes | BR-004, month zero |
| 02 | Web Upload Yr/Mth must be in YYYYMM format. | Yes | BR-004, SGM525 rejects the month |
| 03 | School not exist, please check ! | No (unused) | copy/paste residue |
| 04 | Licencee School/Store not exist, please check ! | Yes | BR-008, SFCSTR lookup miss |
| 05 | You are not authorised to access this school. | No (unused) | residue of an authorization check not present in this variant |
| 06 | School must not be blanks ! | Yes | BR-008, school zero |
| 07 | Course Unit Code must not be blanks ! | No (unused) | residue from a course-unit-entry sibling |
| 08 | Course Unit Code not exist, please check ! | No (unused) | residue from a course-unit-entry sibling |
| 09 | Past Month Schedule not allowed to View/Input ! | Yes | BR-006, month before current month |
| 10 | Franchise ID must not be blank ! | Yes | BR-007, franchise zero |
| 11 | Franchise ID not exist, please check ! | Yes | BR-007, SFCMST lookup miss |
| 12 | Only Past Upload Yr/Mth records allowed to COPY/VIEW ! | No (referenced only in commented-out code) | former stricter past-month rule, inactive |

Messages 01-02 and 09 lock the month field; 04 and 06 lock the school
field; 10 and 11 lock the franchise field. The DAT506 year-range rejection
uses no table message: DAT506 writes its own text into the error line (text
Unable to determine from source code -- program not staged).

## 11. Known Gaps and Business Risks

- SWS542 (add schedule), SWS543 (existing-record schedule) and SWS550
  (view) are not staged. Their screens, validations, files written and the
  meaning of the 'A'/'B' flag are Unable to determine from source code. The
  entire second half of the module's user journey is therefore black-box.
- SGM525 and DAT506 are not staged. The month validity and year-range
  messages are proven only by usage; the exact year-range boundaries and
  the DAT506 message text are Unable to determine from source code.
- SFCSTR and SFCMST file definitions are not staged. Field meanings
  (school description, franchise description) are inferred from usage in
  the staged SFC667 source; the full layouts are Unable to determine from
  source code.
- No per-school user authorization in the staged screen program: the CHUAL
  declaration is commented out and message 05 ("You are not authorised to
  access this school.") is never used. A user may key any school number;
  only the existence check under the keyed franchise applies. Risk: a
  school user outside the intended scope could open the add screen for a
  school they should not touch, if the downstream programs (not staged) do
  not re-check. Flagged as a business risk; the live behaviour of the
  downstream programs is Unable to determine from source code.
- Fall-through after the lookup commands: as staged, the Cmd 02 and Cmd 03
  DO/ENDDO blocks have no GOTO to the screen after the called program
  returns; control continues into the common tail (validation + dispatch to
  SWS542/SWS543). Whether the user is meant to be re-displayed on the entry
  screen after a lookup instead is Unable to determine from source code.
- Copy/paste residue from the non-licencee sibling: three commented-out
  file declarations (BLSTR, CHUAL, GMCCUL1, column 7 = '*'), unused error
  messages 03, 05, 07, 08 (two of them about a Course Unit Code this module
  does not collect), a commented-out EXSR DEFSCH call, commented-out
  parameter lines (former franchise work ID to SFC667; former month to
  SWS550), and the commented-out former past-month block (message 12).
- The screen time area is never filled: the time is computed into a program
  field that is not the screen field, so the "Time:" area always displays
  blank. Cosmetic defect; as coded.
- Three different names for the module: program header description "WMT New
  Classes Schedule Entry (LICENCEE)", screen title "LICENCEE Web New
  Classes Schedule-Entry", menu name "Licencee New Class Schedule Entry".
  The expansion of "WMT" is Unable to determine from source code.
- The WMT Class Schedule rows for a (month, franchise, school) combination
  are not enumerated by this program; the add-vs-existing decision uses
  only the existence of at least one row. How SWS542/SWS543 handle multiple
  existing rows (different course units/dates/times) is Unable to determine
  from source code.

## 12. Considerations for Modernisation

- Replace the chained-existence pattern on four files with one validated
  service call (franchise + school + month in one transaction) so that the
  add/existing decision is atomic and the fall-through path can be made
  explicit.
- Make the dispatch condition visible to the user: the current design
  silently chooses between two different downstream screens depending on
  row existence; a confirm step ("no schedule exists for this month -- add
  new / view existing") would remove the surprise.
- Restore or explicitly remove the per-school authorization: either bring
  back the user-school access check (with its message 05) or document that
  downstream programs are the sole scope control.
- Consolidate the web schedule family (school SWS537 and licencee SWS541
  variants) around one shared validation component; the residue in the
  staged source (commented-out declarations, dead messages, dead KA test)
  shows the two variants have drifted apart by copy/paste.
- Replace the free-text message table (15 slots, 4 of them unused residue)
  with centrally managed messages keyed by code.
- Expose the WMT Class Schedule key prefix (month, franchise, school) as a
  real API with the class-number logical file (SGMWSDL6) for the web
  publish/remove date workflow added on 28 Sept 2007.
- Fill the screen time area or remove the "Time:" label (the value is
  computed but written to a non-screen field).
- Move the YYYYMM month format, year-range and past-month checks into one
  shared validated month picker; SGM525/DAT506/DAT507 are three separate
  legacy calls for what is one business rule.

## 9. User Stories

# Licencee New Class Schedule Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licencee
New Class Schedule Entry module (SWS541CL/SWS541) from the perspective of
the people who use it. Stories are written in plain business language,
grouped by theme, so that business stakeholders, product owners, and
testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must
be true for the story to be considered complete.

Where the staged source cannot prove a behaviour, the criteria say exactly
"Unable to determine from source code." (The add, existing-record and view
programs SWS542, SWS543 and SWS550 are not staged; their screens are
black-box here.)

---

## Metadata

| Field | Value |
|---|---|
| Module | Licencee New Class Schedule Entry (S708) |
| Primary Program | SWS541 |
| Controller | SWS541CL |
| Display file | SWS541FM |
| Batch job program | none -- no job is submitted; the entry screen, the lookups and the dispatch run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- web class schedule (licencee variant of the SWS5xx web schedule family) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SWS541CL.CLP, SWS541.RPG, SWS541FM.DSPF (staged); SGMWSD.pf and SGMWSDL6.lf (staged definitions); SFC667 source (staged, interface read only) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Selecting the Scope | US-002, US-003, US-004 | Web Upload Yr/Mth, franchise and licencee school, including the Cmd 02 store search |
| Epic 3: Viewing and Entering the Schedule | US-005, US-006 | Cmd 03 view of the active schedule; Accept dispatch to add or existing-record screen |
| Epic 4: Validation Feedback | US-007 | Clear error messages and field locks on every screen pass |
| Epic 5: Exiting | US-008 | Return to the menu at any time |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licencee New Class Schedule Entry" (S No 708; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SWS541').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SWS541CL |

---

## Epic 1: Access

---

### US-001 | Open the Licencee New Class Schedule Entry Screen

**As a** school administration user,
**I want to** open the "Licencee New Class Schedule Entry" screen,
**so that** I can enter or view a new class schedule for a licencee (franchise) school for web publication.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked
  against the school user group with minimum access level 1 for program
  'SWS541'; if the check does not return OK, the module ends immediately
  (the failure presentation is the shared check program's own; the
  controller itself shows nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job:
  no batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SWS541' at
  row 1, the reverse-video title "LICENCEE Web New Classes Schedule-Entry"
  at row 2, the current date beside "Date:", a "Time:" area (which is never
  filled -- see Known Gaps), the "Web Upload Yr/Mth..:" field, the
  "Franchise ID.......:" field, the "School / Store ....:" field, the red
  error line on row 20, and the legends 'Cmd 01 = Return',
  'Cmd 02 = Srch Store', 'Cmd 03 = View Active Records' (row 22) and
  'Cmd 07 = Accept' (row 23, red).
- Given the screen opens, then the Web Upload Yr/Mth field is pre-filled
  with the current year-month (YYYYMM); the Franchise ID and School/Store
  fields start blank; the franchise and school description areas start
  blank; the error line is blank.
- Given the screen opens, then the two control lines (rows 1 and 21) are
  filled from the menu control record (a miss does not stop the run).
- Given I am on the screen, then nothing is written to any master file by
  this screen itself: schedule rows are created or changed only on the
  downstream add/existing-record screens (SWS542/SWS543, not staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date and current month pre-loaded) -- Business Rules
Wiki sections 4 and 9

#### User Interface

**Screen:** Licencee New Class Schedule Entry (record SCRN1, 24 rows by 80
columns). (green-screen title: 'LICENCEE Web New Classes Schedule-Entry')

Row 1: 'SWS541' at column 2 (white), the control line at column 18 (reverse
video), "Date:" at column 65, the current date at column 71 (dd/mm/yyyy,
yellow high intensity). Row 2: the reverse-video title at column 18,
"Time:" at column 65 and the time area at column 71 (yellow; never filled).
Row 7: 'Web Upload Yr/Mth..:' at column 13, the 6-digit month field at
column 34 (zero-decimal, input, protected and reversed while the month
error is shown), '( YYYYMM )' at column 41. Row 9: 'Franchise ID.......:'
at column 13, the 3-digit franchise field at column 34 (yellow, protected
and reversed while the franchise error is shown), the franchise description
at column 38. Row 11: 'School / Store ....:' at column 13, the 3-digit
school field at column 34 (cyan, protected and reversed while the school
error is shown), the school description at column 38 (blue). Row 20: the
red error line at column 12 (60 characters). Row 21: the second control
line at column 2 (underlined). Row 22: 'Cmd 01 = Return' (column 2),
'Cmd 02 = Srch Store' (column 27), 'Cmd 03 = View Active Records' (column
52, pink). Row 23: 'Cmd 07 = Accept' at column 65 (red).

---

## Epic 2: Selecting the Scope

---

### US-002 | Set the Web Upload Year and Month

**As a** school administration user,
**I want to** set the web upload year/month for the schedule work,
**so that** the new class schedule is published against the correct month.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the Web Upload Yr/Mth field holds the
  current year-month, so the common case (entering this month's schedule)
  needs no keying.
- Given I leave the month blank (zero) and the header is validated, then
  "Web Upload Yr/Mth must not be blank !" is shown on the red error line,
  the month field is reversed and protected, and the screen re-displays.
- Given I key a value that is not a valid calendar month (for example a
  month part of 00 or 13), then "Web Upload Yr/Mth must be in YYYYMM
  format." is shown, the month field is locked and the screen re-displays.
  (The check is delegated to the shared date-check program SGM525, which is
  not staged; the rejection condition is proven by usage.)
- Given I key a month outside the allowed year range, then the year-range
  check (DAT506, not staged) rejects it and its own message is shown on the
  error line; the exact boundaries and the exact text are Unable to
  determine from source code.
- Given I key a month earlier than the current month, then "Past Month
  Schedule not allowed to View/Input !" is shown, the month field is locked
  and the screen re-displays.
- Given I key the current month, then the past-month check passes (only
  months strictly before the current month are rejected).
- Given any error is shown, then all field locks are cleared and the error
  line is blanked on the next screen pass.

**Business Rules Covered:** BR-004 (mandatory, YYYYMM format), BR-005
(year range), BR-006 (no past months), BR-014 (feedback on every pass) --
Business Rules Wiki section 4

---

### US-003 | Select the Franchise and the Licencee School

**As a** school administration user,
**I want to** key in (or search) the franchise and the licencee school the
schedule belongs to,
**so that** the schedule is attached to the correct franchisee school.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Franchise ID blank (zero) and the header is validated,
  then "Franchise ID must not be blank !" is shown, the franchise field is
  locked and the screen re-displays.
- Given I key a franchise ID that does not exist in the franchise master,
  then "Franchise ID not exist, please check !" is shown, the franchise
  field is locked and the screen re-displays.
- Given I key a valid franchise ID, then the franchise description is shown
  beside the field.
- Given I leave the School/Store blank (zero) and the header is validated,
  then "School must not be blanks !" is shown, the school field is locked
  and the screen re-displays.
- Given I key a school that does not exist in the licensee school master
  under the keyed franchise, then "Licencee School/Store not exist, please
  check !" is shown, the school field is locked and the screen re-displays.
- Given I key a school that exists only under a different franchise, then
  the same "not exist" rejection applies (the lookup is by the combination
  of franchise and school).
- Given I key a valid school under the keyed franchise, then the school
  description is shown beside the field.

**Business Rules Covered:** BR-007 (franchise present and exists), BR-008
(school present and exists under the franchise) -- Business Rules Wiki
section 4

---

### US-004 | Search a Licencee School with Cmd 02

**As a** school administration user,
**I want to** look up a licencee school with Cmd 02 instead of keying the
numbers,
**so that** I pick the right franchise and school from a searchable list.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd 02 (Srch Store), then the shared franchise school
  search screen (SFC667) opens, showing a searchable list of
  licensee/satellite schools; the current Franchise ID is passed to the
  search. (The search screen itself belongs to SFC667 and is documented in
  that module.)
- Given I select a school in the search and return, then the selected
  school number is written into the School/Store field, the selected
  franchise is written into the Franchise ID field, and -- if the school is
  found in the licensee school master -- its description is shown beside
  the field.
- Given the search returns without a selection, then the Franchise ID and
  School/Store fields keep their previous values.
- Given the selected school cannot be found in the licensee school master
  at that point, then no error is raised immediately; the store is
  re-validated on the next header validation (US-007).
- Given the search returns, then as staged the flow continues into the
  header validation and the Accept dispatch (US-006) rather than
  re-displaying the entry screen; whether that fall-through was intended is
  Unable to determine from source code (see Known Gaps).

**Business Rules Covered:** BR-009 (Cmd 02 store search) -- Business Rules
Wiki section 4

---

## Epic 3: Viewing and Entering the Schedule

---

### US-005 | View the Active Schedule with Cmd 03

**As a** school administration user,
**I want to** view the active schedule for the keyed month, franchise and
school with Cmd 03,
**so that** I can check what schedule data is already there before
entering or amending it.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given I press Cmd 03 (View Active Records) with an invalid header (month,
  franchise or school failing US-002/US-003), then the validation error is
  shown and the view screen is not opened.
- Given I press Cmd 03 with a valid header, then the schedule viewing
  program (SWS550) opens, receiving my internal user number, the Franchise
  ID and the School/Store. The contents and checks of the view screen are
  Unable to determine from source code (SWS550 is not staged).
- Given the view screen returns, then as staged the flow continues into the
  header validation and the Accept dispatch (US-006); whether the user
  should simply return to the entry screen instead is Unable to determine
  from source code (see Known Gaps).

**Business Rules Covered:** BR-010 (Cmd 03 view with prior validation) --
Business Rules Wiki section 4

---

### US-006 | Accept and Open the Add or Existing-Record Schedule Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) or Enter to proceed,
**so that** I reach the screen where the schedule for that month, franchise
and school is added or opened.

**Priority:** P0 -- Must Have | **Confidence:** High (dispatch rule) / Low
(downstream screens)

#### Acceptance Criteria

- Given I press Cmd 07 or Enter with an invalid header, then the first
  failing validation is shown (US-007) and no downstream screen is opened.
- Given I press Cmd 07 or Enter with a valid header, then the system looks
  up the WMT Class Schedule file by the combination of the Web Upload
  Yr/Mth, the Franchise ID and the School/Store.
- Given no schedule row exists for that combination, then the add program
  (SWS542) is opened, receiving my internal user number, the month, the
  franchise, the school and the flag 'A'. The add screen itself is Unable
  to determine from source code (SWS542 is not staged).
- Given at least one schedule row exists for that combination, then the
  existing-record program (SWS543) is opened, receiving my internal user
  number, the month, the franchise and the school. That screen is Unable to
  determine from source code (SWS543 is not staged).
- Given either downstream program is closed, then the entry screen is
  re-displayed with the same header values.
- Given this screen is in use, then the entry screen itself writes no data:
  all schedule row creation or amendment happens on the downstream screens
  (Unable to determine from source code -- programs not staged).

**Business Rules Covered:** BR-011 (accept dispatch), BR-013 (read-only
entry screen) -- Business Rules Wiki section 4

---

## Epic 4: Validation Feedback

---

### US-007 | See Clear Validation Feedback

**As a** school administration user,
**I want to** see exactly which field failed and why,
**so that** I can correct the entry without guessing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any header validation fails, then the message is shown on the red
  error line (row 20), only the failing field is reversed and protected
  (month for messages 01/02/09, franchise for 10/11, school for 04/06), and
  the screen re-displays with my input preserved.
- Given I correct the field and the screen is passed again, then all field
  locks are cleared and the error line is blanked before the next check
  runs.
- Given the validation is re-run, then the checks run in a fixed order:
  month blank, month format, month year range, month past, franchise blank,
  franchise exists, school blank, school exists -- the first failure is
  reported.
- Given I press a plain Enter (without Cmd 07), then the validation still
  runs, as do the Cmd 02 and Cmd 03 paths: errors are raised on every
  screen pass, not only on Accept.

**Business Rules Covered:** BR-004 to BR-008 (the checks and messages),
BR-014 (feedback on every pass) -- Business Rules Wiki sections 4, 6 and 10

---

## Epic 5: Exiting

---

### US-008 | Return to the Menu

**As a** school administration user,
**I want to** leave the module with Cmd 01,
**so that** I can get back to the menu without changing anything.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) at any point on the entry screen, then the
  module ends immediately and returns to the menu; no validation, lookup or
  downstream screen is triggered.
- Given the module ends, then no file has been written by the entry screen
  (US-006).

**Business Rules Covered:** BR-012 (Cmd 01 cancels) -- Business Rules Wiki
section 4

---

## Known Gaps and Business Risks

- The downstream screens (SWS542 add, SWS543 existing-record, SWS550 view)
  are not staged: everything after the Accept dispatch -- what the user
  sees, what is validated there, which schedule rows and web publish/remove
  dates are written -- is Unable to determine from source code.
- The 'A'/'B' flag passed to SWS542 is proven as wiring (set to 'A' on the
  no-record path only) but its business meaning is Unable to determine from
  source code.
- The SGM525 month check and the DAT506 year-range check are not staged:
  the exact year-range boundaries and the DAT506 message text are Unable to
  determine from source code.
- The staged screen program has no per-school user authorization (the user
  access file declaration is commented out and the "not authorised" message
  is never used): a user can key any school number and is checked only for
  existence under the keyed franchise. Whether the downstream programs
  re-check scope is Unable to determine from source code; flagged as a
  business risk.
- As staged, Cmd 02 and Cmd 03 fall through into the Accept dispatch
  instead of re-displaying the entry screen after the lookup/view returns;
  the intended behaviour is Unable to determine from source code.
- The SFCSTR and SFCMST file definitions are not staged; the franchise and
  school descriptions shown on the screen come from fields whose meanings
  are inferred from the staged SFC667 source.

## Considerations for Modernisation

- A guided month/franchise/school picker (calendar control + franchise and
  school dropdowns fed by the same search used in Cmd 02) would remove the
  free-keyed 3-digit numbers and the five separate legacy date calls.
- An explicit "add new schedule" versus "open existing schedule" choice on
  Accept would replace the silent existence-based dispatch and make the
  fall-through after the lookups impossible.
- Restoring the per-school authorization (or documenting the downstream
  scope control) would close the flagged business risk.
- One shared validation service for the web schedule family (school SWS537
  and licencee SWS541) would retire the copy/paste residue visible in the
  staged source (commented-out file declarations, unused messages, dead
  code).
- Exposing the WMT Class Schedule (with its web publish/remove dates and
  the class-number logical file) through a standard API would let the web
  publication workflow be driven without the green-screen dispatch chain.

## 9A. Embedded ERD (Business View)

# Licencee New Class Schedule Entry

## Entity Relationship Diagram (Business View)

> **Module:** Licencee New Class Schedule Entry (SWS541CL / SWS541)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SGMWSD, SFCSTR, SFCMST, MENUCTL (all read-only);
> SWS541FM (display file, not an entity); BLSTR, CHUAL, GMCCUL1 (F-spec
> lines commented out in the staged source -- not live declarations)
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
| WEB_CLASS_SCHEDULE | SGMWSD | (SGWMTH 6 0, SGWSID 3 0, SGWSTR 3 0, SGWCUN 8A, SGWDTE 8 0, SGWSTM 4 0) | WMT Class Schedule rows (the web-published new class schedule). Looked up on accept by the key prefix (schedule month, franchise ID, school number) to decide between the add program (no row) and the existing-record program (row present). Definition staged (SGMWSD.pf) |
| LICENCEE_SCHOOL | SFCSTR | (franchise ID, school number -- chained by the 2-part key list; definition not staged) | Licencee/satellite school master. School existence check under the keyed franchise; school description fill (field observed as SFLOCD in the staged SFC667 source) |
| FRANCHISE | SFCMST | franchise ID (chained by the 3-digit franchise field; definition not staged) | Franchise master. Franchise ID existence check; franchise description fill (field observed as SFFRDS in the staged SFC667 source) |
| SCHEDULE_ENTRY_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted header handed to SWS542/SWS543: internal user number, web upload year/month, franchise ID, school number, and the A/B flag on the add path |
| MENU_CONTROL | MENUCTL | chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate); on a hit the two screen control lines are filled from it by name |

Note: this module writes no master data file. The staged screen program
only chains and reads. The schedule rows themselves (including the web
publish date and web remove date) are created or changed by SWS542/SWS543,
which are not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE ||--o{ LICENCEE_SCHOOL : "one franchise runs many licensee schools"
    LICENCEE_SCHOOL ||--o{ WEB_CLASS_SCHEDULE : "one school has schedule rows per month, course unit, date and start time"
    SCHEDULE_ENTRY_REQUEST }o--|| FRANCHISE : "the keyed franchise must exist in the franchise master"
    SCHEDULE_ENTRY_REQUEST }o--|| LICENCEE_SCHOOL : "the keyed school must exist under the keyed franchise"
    SCHEDULE_ENTRY_REQUEST |o--o| WEB_CLASS_SCHEDULE : "the accepted month, franchise and school select the schedule rows"
    MENU_CONTROL ||--o| SCHEDULE_ENTRY_REQUEST : "control lines read once at start, not a gate"

    FRANCHISE {
        numeric FRANCHISE_ID_PK "FID 3 0, chained; definition not staged"
        string FRANCHISE_DESCRIPTION "SFFRDS, shown beside the Franchise ID field on a hit"
    }

    LICENCEE_SCHOOL {
        numeric FRANCHISE_ID_PK "first key part (observed in SFC667 as the franchise work id)"
        numeric SCHOOL_NO_PK "second key part (observed in SFC667 as the school location number)"
        string SCHOOL_SHORT_NAME "SFLOSN, 8A, observed in the staged SFC667 source"
        string SCHOOL_DESCRIPTION "SFLOCD, shown beside the School / Store field on a hit"
        numeric CREATED_BY "SFLCID, audit, observed in the staged SFC667 source"
        numeric UPDATED_BY "SFLUID, audit, observed in the staged SFC667 source"
    }

    WEB_CLASS_SCHEDULE {
        numeric SCHEDULE_MONTH_PK "SGWMTH 6 0, schedule YYYYMM, first key field"
        numeric FRANCHISE_ID_PK "SGWSID 3 0, second key field, matched by the Franchise ID"
        numeric SCHOOL_NO_PK "SGWSTR 3 0, third key field, matched by the School / Store"
        string COURSE_UNIT_CODE_PK "SGWCUN 8A, fourth key field"
        numeric SCHEDULE_DATE_PK "SGWDTE 8 0, fifth key field"
        numeric START_TIME_PK "SGWSTM 4 0, sixth key field"
        numeric END_TIME "SGWETM 4 0"
        decimal COURSE_FEE "SGWFEE 7 2"
        decimal GST_RATE "SGWGST 5 2"
        char SCHOOL_TYPE "SGWTYP 1A"
        char RECORD_STATUS "SGWSTS 1A"
        numeric CLASS_NO "SGWCLS 8 0, added 05 Dec 2023, key of logical file SGMWSDL6"
        numeric WEB_PUBLISH_DATE "SGWPDT 8 0, added 28 Sept 2007"
        numeric WEB_REMOVE_DATE "SGWRDT 8 0, added 28 Sept 2007"
        numeric CREATED_BY "SGWCID 5 0, audit"
        numeric UPDATED_BY "SGWUID 5 0, audit"
    }

    SCHEDULE_ENTRY_REQUEST {
        numeric INTERNAL_USER_NO "INNUMB 5 0, from the SGM580 access check"
        numeric SCHEDULE_MONTH "SCHPYM 6 0, the Web Upload Yr/Mth"
        numeric FRANCHISE_ID "FID 3 0"
        numeric SCHOOL_NO "SCHSTR 3 0"
        char DISPATCH_FLAG "1A, 'A' on the add path (no record), 'B' on the existing-record path"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR, fills the screen control line at row 1"
        string SCREEN_NAME "CTLSCR, fills the screen control line at row 21"
    }
```

## 3. Entity Definitions

### 3.1 WEB_CLASS_SCHEDULE (SGMWSD)

Physical file SGMWSD, record name RSGMWSD, text "WMT Class Schedule", input
(externally described, keyed), definition staged (SGMWSD.pf in
_SUBPROGRAMS). This is the master of the web-published new class schedule
rows. Key (6 fields): schedule month (SGWMTH, 6 0, "Schedule YYYYMM"),
franchise/school ID (SGWSID, 3 0, "School ID"), school number (SGWSTR, 3 0,
"School Number"), course unit code (SGWCUN, 8A, "Course Unit Code"),
schedule date (SGWDTE, 8 0) and start time (SGWSTM, 4 0). In this module the
file is CHAINed by the 3-field key prefix (month, franchise ID, school
number) on the accept path only: the not-found indicator routes to the add
program (flag 'A'), a hit routes to the existing-record program (flag 'B').
Other fields: end time (SGWETM, 4 0), course fee (SGWFEE, 7 2), GST rate
(SGWGST, 5 2), school type (SGWTYP, 1A), record status (SGWSTS, 1A),
creation and update audit pairs (SGWCDT/SGWCTI/SGWCID,
SGWUDT/SGWUTI/SGWUID), web publish date (SGWPDT, 8 0) and web remove date
(SGWRDT, 8 0) -- the latter two added on 28 Sept 2007 "for user to
ADD/Remove Web published record" per the staged modification history -- and
class number (SGWCLS, 8 0), added on 05 Dec 2023 ("Recompile due to SGMWSD
add class#"). A companion logical file SGMWSDL6 (staged, SGMWSDL6.lf) is
keyed on the class number (SGWCLS); it is not referenced by this module.

### 3.2 LICENCEE_SCHOOL (SFCSTR)

Physical file SFCSTR, input, externally described, keyed by a 2-part key
(franchise ID, school number), chained in this module by the key list
(FID, SCHSTR). The definition is Not found (not staged). Field meanings
observed from the staged SFC667 source: school short name (SFLOSN, 8A),
school description (SFLOCD, shown beside the School/Store field on a hit in
both this module and SFC667), school location (SFMLOC), creation/update
audit fields (SFLCDT, SFLCTI, SFLCID, SFLUDT, SFLUDI, SFLUID). In this
module: existence check for the keyed/searched school under the keyed
franchise (miss: "Licencee School/Store not exist, please check !") and
description fill on a hit. The same file is the school list behind the Cmd
02 search (SFC667 reads it sequentially, filtered by the user's
authorization data).

### 3.3 FRANCHISE (SFCMST)

Physical file SFCMST, input, externally described, keyed by the franchise
ID, chained in this module by the 3-digit franchise field. The definition
is Not found (not staged). Field observed: franchise description (SFFRDS,
shown beside the Franchise ID field on a hit; the same field is used by
SFC667). In this module: existence check for the keyed franchise (miss:
"Franchise ID not exist, please check !") and description fill on a hit.

### 3.4 SCHEDULE_ENTRY_REQUEST (no physical file -- logical parameter set)

The accepted header as passed out of the entry screen. Members: internal
user number (INNUMB, 5 0, from the SGM580 access check), web upload
year/month (SCHPYM, 6 0), franchise ID (FID, 3 0), school number (SCHSTR,
3 0) -- these four are passed to both downstream programs -- and the
dispatch flag (1A): 'A' when the WMT Class Schedule lookup found no row
(passed to SWS542 with the other four), 'B' when the lookup found a row
(the flag is set in the program, but only the four parameters are passed to
SWS543). The business meaning of the flag values is Unable to determine
from source code (SWS542/SWS543 not staged); the dispatch condition
(record absent versus present) is proven from the staged source.

### 3.5 MENU_CONTROL (MENUCTL)

Physical file MENUCTL, input, optionally declared (IF), unkeyed in the
staged F-spec. Chained once at start on the literal key 1; the miss
indicator (99) is never tested, so the chain is not a gate. On a hit the
same-named fields merge into the display file's two control lines (CTLCTR
at row 1, CTLSCR at row 21, both declared in the DSPF with REFFLD to
MENUCTL). The staged F-spec declares no key field; the chain key structure
is Unable to determine from source code. Available (CTLSRC).

## 4. Relationship Descriptions

- FRANCHISE 1..n LICENCEE_SCHOOL: the licensee school master is keyed by
  franchise ID plus school number, so each school row belongs to exactly
  one franchise, and a franchise can run many licensee schools (proven by
  the 2-part chain key used in this module and in SFC667).
- LICENCEE_SCHOOL 1..n WEB_CLASS_SCHEDULE: every WMT Class Schedule row
  carries the franchise ID (second key field) and the school number (third
  key field), so each row belongs to one school; one school accumulates
  many rows across months, course units, dates and start times.
- SCHEDULE_ENTRY_REQUEST n..1 FRANCHISE / LICENCEE_SCHOOL: the accepted
  header must resolve to one existing franchise and one existing school
  under that franchise; the validation checks (BR-007, BR-008) enforce
  these before the request is handed down.
- SCHEDULE_ENTRY_REQUEST 0..n WEB_CLASS_SCHEDULE: the accept-time lookup
  selects zero or more rows by the 3-field key prefix; zero rows route to
  the add program, one or more rows route to the existing-record program.
  How SWS542/SWS543 handle the selected rows is Unable to determine from
  source code.
- MENU_CONTROL 1..0..1 SCHEDULE_ENTRY_REQUEST: the control record is read
  once at start for the screen chrome; it carries no scheduling data and
  its miss does not stop the run.

## 5. Key Design Notes

- The accept-time decision is an existence test on a 3-field key prefix of
  a 6-field key: the program asks "does this school have any WMT Class
  Schedule row for this month under this franchise?" and branches on the
  answer. The row-level detail (course unit, date, time) is the domain of
  the downstream programs (not staged).
- The web publish date and web remove date on each schedule row (added 28
  Sept 2007) are the publication switches for the web site; this module
  only triggers the downstream screens that maintain the rows. The
  class-number field and its logical file (SGMWSDL6, key SGWCLS) were added
  05 Dec 2023.
- The entry screen is read-only: four CHAINs (menu control, franchise,
  school, schedule) and no update opcodes. All writes, if any, happen in
  SWS542/SWS543 (Unable to determine from source code).
- The non-licencee sibling (SWS537, menu S706) is documented separately;
  the three file declarations commented out in the staged SWS541 source
  (BLSTR, CHUAL, GMCCUL1) belong to that family's school-based variant and
  are not part of this module's data model.
- The MENUCTL chain is screen-chrome plumbing, not data: same-named field
  merging (REFFLD) fills the two control lines.

## 6. Known Gaps and Migration Notes

- SFCSTR and SFCMST definitions are not staged: key field names (beyond the
  observed 2-part and 1-part keys) and full field lists are Unable to
  determine from source code.
- The exact meaning of SGWSID ("School ID" per the staged COLHDG) in the
  licencee context -- it is matched by the program's Franchise ID field --
  is Unable to determine from source code; the field label in the staged
  definition says "School ID" while this module chains it with the
  franchise ID.
- SWS542/SWS543 file usage (which rows they insert or update, how they set
  the web publish/remove dates) is Unable to determine from source code.
- On migration: the 3-field-prefix existence branch is a candidate for an
  explicit "add" versus "open" user choice; the licencee school and
  franchise masters are shared with the SFC667 search and the whole SFC
  licensee family, so they must be modelled once.
- The commented-out CHUAL declaration means the user-school access entity
  of the non-licencee variant is intentionally (or by drift) absent here;
  restoring it would add a USER_SCHOOL relationship to this model.

## Diagram File Index

| Figure | File | Status | Mermaid source location |
|---|---|---|---|
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | section 2 of this document (and FS section 9A / 12.7) |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2; built from staged source SWS541CL.CLP, SWS541.RPG, SWS541FM.DSPF, SGMWSD.pf, SGMWSDL6.lf and the staged SFC667 source (interface read); entity names in business terms per the user mandate |

## 10. Validation Rules

| Order | Rule | Message (verbatim) | Locked field | Triggered by |
|---|---|---|---|---|
| 1 | Web Upload Yr/Mth not zero | Web Upload Yr/Mth must not be blank ! | month | every validation pass |
| 2 | Month is a valid calendar month (SGM525) | Web Upload Yr/Mth must be in YYYYMM format. | month | every validation pass |
| 3 | Month within allowed year range (DAT506) | (written by DAT506) | month | every validation pass |
| 4 | Month not strictly before the current month | Past Month Schedule not allowed to View/Input ! | month | every validation pass |
| 5 | Franchise ID not zero | Franchise ID must not be blank ! | franchise | every validation pass |
| 6 | Franchise ID in the franchise master (SFCMST) | Franchise ID not exist, please check ! | franchise | every validation pass |
| 7 | School/Store not zero | School must not be blanks ! | school | every validation pass |
| 8 | School/Store in the licensee school master under the franchise (SFCSTR) | Licencee School/Store not exist, please check ! | school | every validation pass |

Validation is not gated on the Accept key: it runs on every screen pass
that reaches the common tail (plain Enter, Cmd 07, and the fall-through
after Cmd 02 and Cmd 03). The first failing rule is reported; the error
line is red at row 20; the failing field is reversed and protected
(indicators 21/22/23); on the next screen pass all locks are cleared (MOVEA
into indicators 21-27) and the error line is blanked.

## 11. Business Objects

| Business object | Carried as | Members | Lifecycle in this module |
|---|---|---|---|
| Schedule entry request | parameter set to SWS542/SWS543 | internal user number, web upload year/month, franchise ID, school number (plus flag 'A' on the add path) | built on the screen, validated, handed down on accept |
| Schedule header | screen fields | web upload year/month (SCHPYM), franchise ID (FID), school number (SCHSTR) | pre-loaded (current month) at open, keyed or searched, validated every pass |
| Franchise | SFCMST row | franchise ID, franchise description (SFFRDS) | existence-checked; description shown on a hit |
| Licencee school | SFCSTR row | franchise ID + school number key, school description (SFLOCD) and other fields (definition not staged) | existence-checked under the franchise; description shown on a hit; searchable via SFC667 |
| WMT class schedule row | SGMWSD row | see ERD section 9A (16 fields including web publish/remove dates and class number) | existence-tested by key prefix on accept; rows themselves are the domain of SWS542/SWS543 |
| Screen control record | MENUCTL row | control line, screen name | read once at start (not a gate) |

## 12. Database Analysis

### 12.1 SWS541FM (display file)

Externally described workstation file, one record (SCRN1), 24x80. Fields:
SCDATE (screen date, O), TIME (screen time area, O -- never filled),
SCHPYM (B, 6Y0), FID (B, 3Y0), SCHSTR (B, 3Y0), FNAME (O, 40A), PSNAME (O,
35A), ERROR (O, 60A), CTLCTR and CTLSCR (O, filled from MENUCTL by
name). Command functions CF01/CF02/CF03/CF07; KEEP. Indicators 21/22/23
drive the field reversals and protections; 88/89 declared (ROLLUP/
ROLLDOWN) but no subfile exists. File-level PRINT attribute declared, no
output specification references it.

### 12.2 SGMWSD (WMT Class Schedule)

Physical file, record RSGMWSD, text "WMT Class Schedule". Key (6 fields):
SGWMTH (6 0, schedule YYYYMM), SGWSID (3 0, School ID), SGWSTR (3 0, School
Number), SGWCUN (8A, Course Unit Code), SGWDTE (8 0, Schedule Date),
SGWSTM (4 0, Schedule Start Time). Data: SGWETM (4 0, end time), SGWFEE
(7 2, course fee), SGWGST (5 2, GST rate), SGWTYP (1A, school type),
SGWSTS (1A, record status), SGWCDT/SGWCTI/SGWCID (creation audit),
SGWUDT/SGWUTI/SGWUID (update audit), SGWPDT (8 0, web publish date),
SGWRDT (8 0, web remove date), SGWCUN (8A, course unit code), SGWCLS (8 0,
class number). Companion logical file SGMWSDL6 keyed on SGWCLS. In this
module: one CHAIN by the 3-field key prefix on accept (existence test).
Definition staged (SGMWSD.pf, SGMWSDL6.lf in _SUBPROGRAMS).

### 12.3 SFCSTR (licensee school master)

Physical file, input, externally described, 2-part key (franchise ID,
school number). Chained in this module twice with the key list (FID,
SCHSTR): once in the Cmd 02 block (description fill on a hit, no error on
a miss) and once in CHKSTR (miss: message 04, school lock). Fields
observed from the staged SFC667 source: SFLOSN (8A, short name), SFLOCD
(description), SFMLOC, SFLCDT/SFLCTI/SFLCID (creation), SFLUDT/SFLUTI/
SFLUID (update). Definition not staged: Not found.

### 12.4 SFCMST (franchise master)

Physical file, input, externally described, keyed by the franchise ID.
Chained in this module once per validation pass (miss: message 11,
franchise lock; hit: SFFRDS franchise description into the screen). Field
SFFRDS also observed in the staged SFC667 source. Definition not staged:
Not found.

### 12.5 MENUCTL (menu control)

Physical file, input, optionally declared (IF), unkeyed in the staged F-
spec. Chained once at start on literal key 1; miss indicator 99 untested
(not a gate); on a hit the same-named fields CTLCTR and CTLSCR merge into
the display file's control lines (rows 1 and 21). Available (CTLSRC).

### 12.6 Commented-out file declarations (BLSTR, CHUAL, GMCCUL1)

The three F-spec lines for BLSTR (RPG line 18), CHUAL (line 19) and
GMCCUL1 (line 21) carry column 7 = '*' in the staged source and are
therefore comments, not live declarations. None of the three files is
referenced anywhere in the active code. They are copy/paste residue from
the non-licencee sibling of the web schedule family (the school master, the
user access level control and the course unit master of that variant).
Their definitions are not staged: Not found. No I/O to any of them occurs
in this module.

### 12.7 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    FRANCHISE ||--o{ LICENCEE_SCHOOL : "one franchise runs many licensee schools"
    LICENCEE_SCHOOL ||--o{ WEB_CLASS_SCHEDULE : "one school has schedule rows per month, course unit, date and start time"
    SCHEDULE_ENTRY_REQUEST }o--|| FRANCHISE : "the keyed franchise must exist in the franchise master"
    SCHEDULE_ENTRY_REQUEST }o--|| LICENCEE_SCHOOL : "the keyed school must exist under the keyed franchise"
    SCHEDULE_ENTRY_REQUEST |o--o| WEB_CLASS_SCHEDULE : "the accepted month, franchise and school select the schedule rows"
    MENU_CONTROL ||--o| SCHEDULE_ENTRY_REQUEST : "control lines read once at start, not a gate"

    FRANCHISE {
        numeric FRANCHISE_ID_PK "FID 3 0, chained; definition not staged"
        string FRANCHISE_DESCRIPTION "SFFRDS, shown beside the Franchise ID field on a hit"
    }

    LICENCEE_SCHOOL {
        numeric FRANCHISE_ID_PK "first key part (observed in SFC667 as the franchise work id)"
        numeric SCHOOL_NO_PK "second key part (observed in SFC667 as the school location number)"
        string SCHOOL_SHORT_NAME "SFLOSN, 8A, observed in the staged SFC667 source"
        string SCHOOL_DESCRIPTION "SFLOCD, shown beside the School / Store field on a hit"
        numeric CREATED_BY "SFLCID, audit, observed in the staged SFC667 source"
        numeric UPDATED_BY "SFLUID, audit, observed in the staged SFC667 source"
    }

    WEB_CLASS_SCHEDULE {
        numeric SCHEDULE_MONTH_PK "SGWMTH 6 0, schedule YYYYMM, first key field"
        numeric FRANCHISE_ID_PK "SGWSID 3 0, second key field, matched by the Franchise ID"
        numeric SCHOOL_NO_PK "SGWSTR 3 0, third key field, matched by the School / Store"
        string COURSE_UNIT_CODE_PK "SGWCUN 8A, fourth key field"
        numeric SCHEDULE_DATE_PK "SGWDTE 8 0, fifth key field"
        numeric START_TIME_PK "SGWSTM 4 0, sixth key field"
        numeric END_TIME "SGWETM 4 0"
        decimal COURSE_FEE "SGWFEE 7 2"
        decimal GST_RATE "SGWGST 5 2"
        char SCHOOL_TYPE "SGWTYP 1A"
        char RECORD_STATUS "SGWSTS 1A"
        numeric CLASS_NO "SGWCLS 8 0, added 05 Dec 2023, key of logical file SGMWSDL6"
        numeric WEB_PUBLISH_DATE "SGWPDT 8 0, added 28 Sept 2007"
        numeric WEB_REMOVE_DATE "SGWRDT 8 0, added 28 Sept 2007"
        numeric CREATED_BY "SGWCID 5 0, audit"
        numeric UPDATED_BY "SGWUID 5 0, audit"
    }

    SCHEDULE_ENTRY_REQUEST {
        numeric INTERNAL_USER_NO "INNUMB 5 0, from the SGM580 access check"
        numeric SCHEDULE_MONTH "SCHPYM 6 0, the Web Upload Yr/Mth"
        numeric FRANCHISE_ID "FID 3 0"
        numeric SCHOOL_NO "SCHSTR 3 0"
        char DISPATCH_FLAG "1A, 'A' on the add path (no record), 'B' on the existing-record path"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR, fills the screen control line at row 1"
        string SCREEN_NAME "CTLSCR, fills the screen control line at row 21"
    }
```

## 13. Data Flow

```
 Menu (S708)
   |
   v
 SWS541CL: RTVUSRPRF -> SGM580('SCH', user, min 1, 'SWS541')
   |  cancel code not OK  -->  ENDPGM (silent end)
   |  cancel code OK
   v
 SWS541(INNUMB)
   |  CHAIN MENUCTL (key 1) ----------> control lines (row 1, row 21)
   |  CALL DAT508 --------------------> screen date (with century)
   |  CALL DAT507 + YMD conversion --- > current month (YYYYMM) pre-load
   v
 ENTRY screen loop (SCHPYM, FID, SCHSTR, FNAME, PSNAME, ERROR)
   |
   |-- Cmd 02 --> SFC667(FID, STR#) -- selected school/franchise written
   |                back; CHAIN SFCSTR(FID, SCHSTR) --> PSNAME on hit
   |
   |-- Cmd 03 --> VALIDV --> SWS550(INNUMB, FID, SCHSTR)  [view]
   |
   |-- Enter / Cmd 07 / fall-through -->
   |        VALIDV:
   |          SGM525 (month) / DAT506 (year range) / SFCMST (franchise)
   |          / SFCSTR via CHKSTR (school)  --> ERROR + lock 21/22/23
   |        CHAIN SGMWSD(SCHPYM, FID, SCHSTR)
   |          | no record  --> SWS542(INNUMB, SCHPYM, FID, SCHSTR, 'A')
   |          | record     --> SWS543(INNUMB, SCHPYM, FID, SCHSTR)   ['B' set]
   |        GOTO START (re-display)
   |
   '-- Cmd 01 --> SETON LR (end)
```

No writes leave SWS541: every file access in the staged source is a CHAIN
(read). The rows written (if any) are written by SWS542/SWS543 (not
staged).

## 14. User Interface Analysis

Single screen (record SCRN1, 24 rows by 80 columns). Business language;
positions as staged.

| Row | Element | Type | Notes |
|---|---|---|---|
| 1 | Program reference 'SWS541' | display | column 2, white |
| 1 | Control line | display | column 18, reverse video, from the menu control record |
| 1 | "Date:" + current date | display | columns 65/71, dd/mm/yyyy, yellow |
| 2 | Title "LICENCEE Web New Classes Schedule-Entry" | display | column 18, reverse video |
| 2 | "Time:" + time area | display | columns 65/71, yellow; the value is never filled (see 23.2/O2) |
| 7 | "Web Upload Yr/Mth..:" + month field + "( YYYYMM )" | input | columns 13/34/41; 6-digit YYYYMM, pre-loaded with the current month; reversed and protected while the month error is shown |
| 9 | "Franchise ID.......:" + franchise field + franchise description | input/display | columns 13/34/38; 3 digits; description filled on a franchise master hit; reversed and protected while the franchise error is shown |
| 11 | "School / Store ....:" + school field + school description | input/display | columns 13/34/38; 3 digits; description filled on a school master hit; reversed and protected while the school error is shown |
| 20 | Error line | display | column 12, 60 characters, red |
| 21 | Control line | display | column 2, underlined, from the menu control record |
| 22 | 'Cmd 01 = Return', 'Cmd 02 = Srch Store', 'Cmd 03 = View Active Records' | legend | columns 2/27/52 (the last in pink) |
| 23 | 'Cmd 07 = Accept' | legend | column 65, red |
| 24 | Message location | display | MSGLOC(24) |

Command functions: F1 = Cmd 01 Return; F2 = Cmd 02 Srch Store; F3 = Cmd 03
View Active Records; F7 = Cmd 07 Accept. Field data is held across screen
passes (KEEP).

## 15. Reports

None. The staged source contains no printer file and no output
specification: the DSPF's file-level PRINT attribute is declared but
referenced by no O-spec. No spooled output of any kind is produced by this
module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SWS541CL | Access check (user group 'SCH', minimum level 1, program 'SWS541') | Available (CTLSRC) |
| SWS541 | SWS541CL | The entry program (this module); receives the internal user number | Available (SCSRC) -- staged with this module |
| DAT508 | SWS541 | Current system date with century for the screen header | Available (CTLSRC) |
| DAT507 | SWS541 | Date format conversion (DMY to YMD at start; YMD to DMY inside the month validation) | Available (CTLSRC) |
| SGM525 | SWS541 | Calendar-month validity check of the Web Upload Yr/Mth (flag 'Y' = reject) | Not found |
| DAT506 | SWS541 | Year-range check of the Web Upload Yr/Mth (writes its own message on rejection) | Not found |
| SFC667 | SWS541 | Franchise school search (Cmd 02); returns the selected franchise ID and school number | Available (SCSRC) -- staged in its own folder |
| SWS550 | SWS541 | View active schedule (Cmd 03) | Not found |
| SWS542 | SWS541 | Add schedule (accept, no existing record; flag 'A') | Not found |
| SWS543 | SWS541 | Existing-record schedule (accept, record present; flag 'B') | Not found |

### 16.2 Display Files

| File | Used by | Purpose |
|---|---|---|
| SWS541FM | SWS541 | The single entry screen (record SCRN1) |
| SFC667FM | SFC667 (Cmd 02 target) | The franchise school search screen (belongs to the SFC667 module; staged there) |

## 17. Error Handling

- Message presentation: every validation failure moves the message from the
  local E-table (ERR, referenced ERR,1..ERR,11) into the 60-character
  error field shown red at row 20, sets the field-lock indicator (21 month,
  22 school, 23 franchise) and re-displays the screen. The table is
  declared with 15 element slots but defines texts 1-12 only.
- Message inventory (verbatim, usage in parentheses): 01 "Web Upload
  Yr/Mth must not be blank !" (used); 02 "Web Upload Yr/Mth must be in
  YYYYMM format." (used); 03 "School not exist, please check !" (unused
  residue); 04 "Licencee School/Store not exist, please check !" (used);
  05 "You are not authorised to access this school." (unused residue); 06
  "School must not be blanks !" (used); 07 "Course Unit Code must not be
  blanks !" (unused residue); 08 "Course Unit Code not exist, please check
  !" (unused residue); 09 "Past Month Schedule not allowed to View/Input !"
  (used); 10 "Franchise ID must not be blank !" (used); 11 "Franchise ID
  not exist, please check !" (used); 12 "Only Past Upload Yr/Mth records
  allowed to COPY/VIEW !" (referenced only in commented-out code).
- Utility-supplied text: the DAT506 year-range rejection uses no table
  message -- DAT506 writes its own text into the error field (program not
  staged: text Unable to determine from source code). SGM580's rejection
  presentation is its own (not staged here).
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; the SFCSTR chain in the Cmd 02 block has no error branch (a miss is
  silent there and is caught by CHKSTR on the next validation); there is no
  file-status or program-status handling anywhere in the RPG; the CLP has
  no MONMSG.
- Recovery: no data is written by this program, so no recovery is required;
  every error path re-displays the screen with the input preserved.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SWS541' -- its own name, so there is no cross-naming quirk like
the SGM664/SGM664CL pattern seen in some sibling modules. Failure = silent
end of the controller. The signed-in user id is retrieved with RTVUSRPRF
(no qualifier, i.e. the current user) immediately before the check. No
batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in the
user's interactive job.

Layer 2 (data scope): the staged screen program performs no per-school user
authorization of its own. The file declaration that would carry the
user's school access rows (CHUAL) is commented out in the staged source,
and the message "You are not authorised to access this school." (05) is
never used. The practical scope control comes from (a) the SGM580 entry
check, (b) the franchise school search SFC667, whose staged source filters
the school list by the user's authorization data (menu preference, user
school authorization rows), and (c) the IBM i object authority on the files
and the downstream SWS542/SWS543 programs (not staged: their own checks are
Unable to determine from source code). A user who keys an arbitrary school
number is only checked for existence in the licensee school master under
the keyed franchise. Flagged as a business risk (see 23.2/O10).

Layer 3 (downstream screens): no password, ticket, or re-check visible in
the staged source; SWS542/SWS543 are not staged: Unable to determine from
source code.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S708"] --> CLP["SWS541CL controller"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SWS541 interactive RPG"]
    RPG --> DAT508["DAT508 date with century"]
    RPG --> DAT507["DAT507 date conversion"]
    RPG --> SGM525["SGM525 month validity check, not staged"]
    RPG --> DAT506["DAT506 year range check, not staged"]
    RPG --> SFC667["SFC667 franchise school search, Cmd 02"]
    RPG --> SWS550["SWS550 view active schedule, Cmd 03, not staged"]
    RPG --> SWS542["SWS542 add schedule, flag A, not staged"]
    RPG --> SWS543["SWS543 existing record schedule, flag B, not staged"]
```

| Level | Program | Role |
|---|---|---|
| 0 | Menu (S708) | Invokes the controller |
| 1 | SWS541CL | Access gate + entry call |
| 2 | SGM580 | Shared access check (called by level 1) |
| 2 | SWS541 | Interactive entry program |
| 3 | DAT508, DAT507, SGM525, DAT506 | Shared date/validity utilities |
| 3 | SFC667 | Franchise school search (Cmd 02) |
| 3 | SWS550 | Schedule view (Cmd 03) |
| 3 | SWS542 | Schedule add (accept, no record) |
| 3 | SWS543 | Schedule existing-record (accept, record found) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation S708"] --> CL["SWS541CL CL wrapper"]
    CL --> R["SWS541 interactive RPG"]
    CL --> U1["SGM580 access check"]
    R --> F1["SWS541FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["SFCMST franchise master"]
    R --> F4["SFCSTR licensee school master"]
    R --> F5["SGMWSD WMT class schedule"]
    R --> U2["Date and validity helpers: DAT508, DAT507, SGM525, DAT506"]
    R --> U3["SFC667 franchise school search, Cmd 02"]
    R --> U4["SWS550 view, Cmd 03, not staged"]
    R --> U5["SWS542 add, flag A, not staged"]
    R --> U6["SWS543 existing record, flag B, not staged"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SWS541FM) with four recognized
  commands (Cmd 01 Return, Cmd 02 Srch Store, Cmd 03 View Active Records,
  Cmd 07 Accept) and no subfile.
- Application logic: a single validated screen loop (SWS541) that turns the
  keyed/searched header into an accepted schedule entry request; all data
  access is read-only existence checking and display enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580) and passes
  the internal user number to the screen program; all of it runs in the
  user's interactive job.
- Downstream: the schedule work itself (view SWS550, add SWS542,
  existing-record SWS543) is owned by three sibling programs of the web
  schedule family, none of them staged: Unable to determine from source
  code.
- Lookup services: shared date utilities for the header and the month
  checks; MENUCTL for the screen control lines; SFC667 for the school
  search; SFCMST/SFCSTR/SFMWSD-family masters for existence checks.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.7 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop (274 staged lines, 95
  column-7 '*' comments, 0 column-7 '-' lines -- three of the '*' lines are
  commented-out file declarations), five live file references, two
  subroutines (CHKSTR, VALIDV) and eight program calls. Complexity is low;
  the densest logic is the VALIDV validation block (lines 182-257).
- The CL wrapper is the minimal Yamaha gate pattern (RTVUSRPRF, SGM580, IF
  cancel, CALL, ENDPGM) with no work-file or batch machinery.

### 23.2 Notable Patterns and Defects

- O1 (three names for one module): the RPG header description is "WMT New
  Classes Schedule Entry (LICENCEE)", the screen title is "LICENCEE Web New
  Classes Schedule-Entry" and the menu name is "Licencee New Class Schedule
  Entry". The expansion of "WMT" is Unable to determine from source code.
- O2 (time area never filled): the display file's row-2 time area is the
  field TIME (DSPF line 40). The TIME operation writes to the program field
  TTIME (6 0, no D-spec in the staged member), not to a screen field named
  TIME, so the area displays blank on every pass. Cosmetic defect; as
  coded.
- O3 (declared but unused): the special descriptions QPROG, QPARMS, QJOBN
  and QUSER are defined and never referenced (the user identity flows from
  the entry parameter INNUMB); the ENDMSG/ERREND structure is defined and
  never referenced; the CLP variables &FLAG, &INCNTR, &NAME and &CMD are
  declared and never used (&STRNUM and &SPELVL are passed to SGM580 at
  zero).
- O4 (MENUCTL chain not a gate): CHAIN MENUCTL key 1 sets indicator 99
  without testing it at start; on a hit the control lines fill by
  same-name merging (REFFLD). The F-spec declares no key and the chain key
  structure is Unable to determine from source code.
- O5 (unreachable KA test): the second "KA GOTO END" (line 157) follows an
  unconditional GOTO START (line 155) and can never execute; dead code.
- O6 (fall-through after the lookup blocks): the Cmd 02 (KB) and Cmd 03
  (KC) DO/ENDDO blocks contain no GOTO START after the called program
  returns; as staged, both lookups continue into the common tail
  (validation + SGMWSD chain + SWS542/SWS543 dispatch). The sibling module
  SPM990 of the same generation GOTO STARTs after its lookups, which makes
  the missing jump stand out; whether the fall-through here was intended is
  Unable to determine from source code.
- O7 (copy/paste residue from the non-licencee sibling): three file
  declarations commented out in the staged source (BLSTR line 18, CHUAL
  line 19, GMCCUL1 line 21 -- column 7 = '*'); unused error messages 03,
  05, 07, 08 (07/08 concern a Course Unit Code this module never collects;
  05 is a school-authorization message for a check this variant does not
  perform); a commented-out EXSR DEFSCH (line 73); commented-out key/param
  members (line 88 KFLD WFLINO, line 93 PARM WFLINO, line 120 PARM SCHPYM
  to SWS550); the commented-out former past-month block (lines 111-116:
  IFGE test, past-month flag, message 12); and a leftover comment on line
  221 referring to a field name (WFRMTH) that does not exist in the staged
  member.
- O8 (SGM525 flag semantics by usage): SGM525 returns a 1-character flag;
  flag 'Y' is treated as "reject" (message 02). The program is not staged;
  the meaning is inferred from the only usage. SGM525 internals: Unable to
  determine from source code.
- O9 (DAT506 writes its own message): the year-range check passes the
  program's error field to DAT506, which fills it on rejection; the exact
  range and the exact text are Unable to determine from source code
  (program not staged).
- O10 (no per-school authorization in this variant): the CHUAL declaration
  is commented out (O7) and message 05 is never used, so the screen
  program never checks the user against the school. Scope control relies on
  SGM580 at entry, on SFC667's own authorization filtering for the search
  path, and on the (unstaged) downstream programs. Business risk: keyed
  entries are only existence-checked.
- O11 (staged-file marker bytes): 30 non-ASCII bytes in SWS541.RPG
  (invalid high bytes in the sequence-number area and a few in-line
  columns) are legacy SEU change marks. Per the fixed-format rule they do
  not make any line a comment: column 7 governs (274 lines, 95 col-7 '*'
  comments, 0 col-7 '-' lines). This document does not reproduce them.
- O12 (two-digit chain result indicators): the staged chain lines carry
  their not-found indicators as two digits (99, 96, 98) and the two SFCSTR
  chain lines (102, 168) additionally show an 'N' marker in the result
  area. The semantics are confirmed by the immediately following
  conditional lines (indicator on = record not found; N-indicator =
  found): house staging style, no behavioural ambiguity in the traced
  branches.
- O13 (redundant double date conversion in VALIDV): the first-day-of-month
  date is converted to DMY form by a Z-ADD (line 194) and then converted
  YMD-to-DMY again by DAT507 (lines 195-199) before the SGM525/DAT506
  checks; the first conversion is superseded. Harmless; as coded.
- O14 (unused display-file attributes): the file-level PRINT attribute has
  no output specification to act on; ROLLUP(88)/ROLLDOWN(89) have no
  subfile (indicators 88/89 are never set).
- O15 (indicator hygiene): MOVEA '0000000' *IN,21 clears indicators 21-27
  after every EXFMT; 24-27 are never used.

### 23.3 Missing Documentation

- SWS542, SWS543, SWS550 (the downstream half of the module), SGM525 and
  DAT506 have no staged source: their screens, checks, files and message
  texts are undocumented here (Unable to determine from source code).
- SFCSTR and SFCMST have no staged file definition: field lists beyond the
  fields observed in the staged SFC667 source are undocumented.
- The menu definition (option number, menu panel name) is not staged; the
  S No 708 row comes from the batch CSV.

### 23.4 Commented-out / removed code

All column-7 '*' comment lines in the staged SWS541.RPG (95 in total, 0
column-7 '-' lines), grouped:

- Header/modification history (lines 1-15): program name, author, the 28
  Sept 2007 web publish/remove date change, the 05 Dec 2023 SGMWSD class#
  recompile.
- File declarations (lines 18, 19, 21): BLSTR, CHUAL, GMCCUL1 -- inactive
  declarations, copy/paste residue (O7).
- Section banners and inline notes (lines 7-12, 24-26, 33-38, 42, 50-52,
  64, 66, 69, 74, 79, 81, 84-84, 106-107, 124-126, 158, 162-165, 179-181,
  201, 211, 222, 229, 246-247, 258-261): descriptive only.
- Former logic, inactive (lines 73, 88, 93, 111-116, 120): EXSR DEFSCH;
  KFLD WFLINO in the Cmd 02 key list; PARM WFLINO to SFC667; the former
  past-month IFGE block (past-month flag + message 12); PARM SCHPYM to
  SWS550. Each is listed in section 23.2/O7 with its effect (none active).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SGMWSD | SWS541 | WMT Class Schedule: accept-time existence test (add vs existing record) | Available; definition staged (SGMWSD.pf in _SUBPROGRAMS) |
| SGMWSDL6 | (none in this module) | Logical file on SGMWSD keyed by Class# (added 05 Dec 2023) | Available; definition staged (SGMWSDL6.lf in _SUBPROGRAMS) |
| SFCSTR | SWS541 | Licencee school master: school existence (twice) and description fill | Not found (definition not staged) |
| SFCMST | SWS541 | Franchise master: franchise existence and description fill | Not found (definition not staged) |
| MENUCTL | SWS541 | Screen control lines, read once at start | Available (CTLSRC) |
| BLSTR | (none) | F-spec commented out in the staged source; no I/O | Not found (definition not staged; declaration inactive) |
| CHUAL | (none) | F-spec commented out in the staged source; no I/O | Not found (definition not staged; declaration inactive) |
| GMCCUL1 | (none) | F-spec commented out in the staged source; no I/O | Not found (definition not staged; declaration inactive) |

### A.2 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SWS541CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SWS541 | SWS541CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SWS541CL | Program access check ('SCH', minimum level 1, 'SWS541') | Available (CTLSRC) |
| DAT508 | SWS541 | Screen date with century | Available (CTLSRC) |
| DAT507 | SWS541 | Date format conversion (start and month validation) | Available (CTLSRC) |
| SGM525 | SWS541 | Calendar-month validity check | Not found |
| DAT506 | SWS541 | Year-range check (writes its own message) | Not found |
| SFC667 | SWS541 | Franchise school search (Cmd 02) | Available (SCSRC) -- staged in its own folder |
| SWS550 | SWS541 | View active schedule (Cmd 03) | Not found |
| SWS542 | SWS541 | Add schedule (accept, no record; flag 'A') | Not found |
| SWS543 | SWS541 | Existing-record schedule (accept, record found; flag 'B') | Not found |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SWS541FM | SWS541 | The single entry screen (record SCRN1) | Available (SCSRC) -- staged with this module |
| SFC667FM | SFC667 | The franchise school search screen (belongs to SFC667) | Available (SCSRC) -- staged with SFC667 |

### A.4 Printer Files

None. No printer file is declared or referenced by any staged member of
this module (the DSPF's file-level PRINT attribute is unused).

### A.5 Summary

- Staged with this module: SWS541CL.CLP, SWS541.RPG, SWS541FM.DSPF.
- Staged definitions consulted: SGMWSD.pf, SGMWSDL6.lf (_SUBPROGRAMS).
- Staged called-program source consulted (interface only): SFC667.
- Available per the batch dependency rule (CTLSRC): SGM580, DAT507, DAT508,
  MENUCTL.
- Not found (programs): SGM525, DAT506, SWS550, SWS542, SWS543.
- Not found (file definitions): SFCSTR, SFCMST, BLSTR, CHUAL, GMCCUL1.

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced
in the staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Lines | Staged Path |
|---|---|---|---|
| SWS541CL.CLP | CL | 31 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541CL.CLP |
| SWS541.RPG | RPG | 274 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541.RPG |
| SWS541FM.DSPF | DSPF | 72 | 01_SOURCE_FILE\SWS541CL_Licencee_New_Class_Schedule_Entry\SWS541FM.DSPF |
| SGMWSD.pf | PF DDS | 30 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSD.pf |
| SGMWSDL6.lf | LF DDS | 2 | 01_SOURCE_FILE\_SUBPROGRAMS\SGMWSDL6.lf |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 274 lines, 95 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 SWS541CL (controller)

| Target | Kind | Purpose | Where staged |
|---|---|---|---|
| SGM580 | Outbound call | Program access check ('SCH', minimum level 1, 'SWS541'); returns the internal user number and the cancel code | Available (CTLSRC) |
| SWS541 | Outbound call | Interactive entry program (this module); receives the internal user number | Staged with this module |

### D.2 SWS541 (main program)

| Target | Kind | Purpose | Where staged |
|---|---|---|---|
| DAT508 | Outbound call | Screen date with century | Available (CTLSRC) |
| DAT507 | Outbound call | Date format conversion (DMY to YMD at start; YMD to DMY in the month validation) | Available (CTLSRC) |
| SGM525 | Outbound call | Calendar-month validity check; flag 'Y' rejects the month | Not found in staging |
| DAT506 | Outbound call | Year-range check; writes its own message into the error field on rejection | Not found in staging |
| SFC667 | Outbound call | Franchise school search (Cmd 02); passes the franchise ID and a 30-digit work number, receives the selection | Staged (own folder) |
| SWS550 | Outbound call | View active schedule (Cmd 03); receives internal user number, franchise ID, school | Not found in staging |
| SWS542 | Outbound call | Add schedule (accept, no record); receives internal user number, month, franchise, school, flag 'A' | Not found in staging |
| SWS543 | Outbound call | Existing-record schedule (accept, record found); receives internal user number, month, franchise, school (flag 'B' set in the program) | Not found in staging |

No SBMJOB and no MSGJOBQ in this module: the screen and all dispatches run
synchronously in the user's interactive job.

### D.3 File I/O

| File | Program | Access |
|---|---|---|
| SWS541FM | SWS541 | EXFMT SCRN1 (single record) |
| MENUCTL | SWS541 | CHAIN (key 1) at start, indicator 99 untested |
| SFCSTR | SWS541 | CHAIN (key list FID + SCHSTR) in the Cmd 02 block (miss silent) and in CHKSR (miss: message 04) |
| SFCMST | SWS541 | CHAIN (franchise ID) per validation pass (miss: message 11) |
| SGMWSD | SWS541 | CHAIN (key list SCHPYM + FID + SCHSTR) on the accept tail (miss: SWS542 'A'; hit: SWS543 'B') |
| BLSTR / CHUAL / GMCCUL1 | (none) | F-spec lines commented out in the staged source; no I/O |

Total CALL statements traced: 2 in SWS541CL (SGM580, SWS541) and 8 in
SWS541 (DAT508, DAT507, SGM525, DAT506, SFC667, SWS550, SWS542, SWS543),
all synchronous; no asynchronous job submission.
