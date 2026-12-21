# SPM073 -- View Organization Booking Detail

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S701 |
| Menu name | View Organization Booking Detail |
| Entry program (CLP) | SPM073CL |
| Interactive program | SPM073 |
| Display file | SPM073FM |
| Batch job program | none -- no job is submitted; the selection screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12.6 |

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

This module implements the "View Organization Booking Detail" menu option
(S701): an authorized clerk selects an organization payer -- by number, or
via the payer search (Cmd 02, program SPM064) -- and confirms the selection.
The module validates the payer against the organization payer master
(SPMPAX), displays the payer's name and the linked customer number, and then
hands the operator over to the booking detail screen (program SPM076) for
the actual viewing. The module itself shows no booking detail: it is a
single-screen validation gateway.

On the screen (SPM073) the user:

- sees the current date (word-form date with century) and a time area (the
  time is taken at start but the area is never filled -- O7);
- keys in the payer number (or finds one with Cmd 02) and sees the payer
  name and the linked customer number filled from the payer master;
- gets a clear red error line and a locked payer field when the payer is
  blank or unknown;
- accepts with Cmd 07 (handoff to SPM076 with exactly two values: the
  internal user number and the payer number) or cancels with Cmd 01.

The CL wrapper (SPM073CL) first retrieves the signed-in user (RTVUSRPRF) and
performs the program access check via SGM580 with user group 'SCH', minimum
access level 1 and PRGNM = 'SPM073' -- the program's own name; there is no
cross-naming quirk in this CLP. On a cancel code other than 'OK' it ends
silently without showing any screen. The access check's internal user number
(&INNBR) is passed to the screen program and forwarded unchanged to the
detail screen. The screen and the handoff run in the user's interactive job:
there is no SBMJOB and no MSGJOBQ anywhere in the staged controller -- this
module does not submit a batch job.

The module writes no master data file: the staged source contains no UPDATE,
INSERT or DELETE (BR-13). The staged source also carries substantial
twin-family residue: a disabled open-booking check (BR-11), dead messages 04
and 05 (BR-12), an unreachable second blank-payer guard (BR-07), a dead 'TA'
key branch, and dead start-up date computation (BR-03). The principal
anomaly is the staged display file / program key mismatch (BR-15, O16): the
staged DSPF's CF01/CF02/CF07 set indicators 1/2/7 while the program tests
KA/KB/KG (indicators 11/12/17) -- with the two staged files exactly as they
stand, none of the three commands can be recognised; the live display file
may differ, which cannot be verified from the staged source.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM073CL.CLP | 31 | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073CL.CLP |
| SPM073.RPG | 160 | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073.RPG |
| SPM073FM.DSPF | 57 | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073FM.DSPF |

The next-screen program SPM076 (booking detail) and the payer search SPM064:
Not found (no staged source anywhere in 01_SOURCE_FILE). The payer master
SPMPAX: Not found (file definition not staged; only the referenced fields
SPXNAM and SPXAR# are documented). The shared utilities DAT508, DAT507 and
SGM580 are staged with real content in _SUBPROGRAMS; MENUCTL.pf,
SPMIVHL1.lf are staged in _SUBPROGRAMS; INVDAT.pf is staged with the SST930
print module.

Staged-file byte note: the staged SPM073.RPG contains 22 non-ASCII bytes
(invalid high bytes in the sequence-number area -- column 2 on 14 lines and
column 5 on 8 lines -- legacy SEU change markers, so they are not comment
markers; ground truth verified: 160 lines, 66 column-7 '*' comment lines, 0
column-7 '-' lines). Those bytes are not reproduced in this document; they
are the only deviation from the raw staged bytes. The staged CLP and DSPF
are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive screen program, the display file,
the validation logic, and the handoff to SPM076, all as traceable from the
staged source. Out of scope (marked "Unable to determine from source code"
where relevant): the booking detail screen program SPM076 (what the operator
sees, what it reads, which of its keys signal exit), the payer search
program SPM064, SGM580's on-screen failure presentation, and the internal
layout of the unstaged file SPMPAX.

## 2. Program Overview

### 2.1 SPM073CL.CLP (CL wrapper, 31 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the screen program with the access check's internal user number; end on access failure |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SPM073', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, IF/GOTO, CALL SPM073 PARM(&INNBR) |

Declared variables: &FLAG (char 1), &INCNTR (dec 8, value 0), &MINLVL (1 0,
value 1), &NAME (char 30), &INNBR (5 0, value 0), &CMD (char 1), &STRNUM
(3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SPM073'),
&USRLVL (1 0), &CANCOD (char 2). Of these, &FLAG, &INCNTR, &NAME and &CMD
are never used; the SGM580 outputs &USRLVL, &STRNUM and &SPELVL are returned
but never read (O2).

Flow (all in the user's interactive job; no SBMJOB, no MSGJOBQ): retrieve
the signed-in user (RTVUSRPRF RTNUSRPRF(&ASUSR)); CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL);
IF &CANCOD *NE 'OK' GOTO CMDLBL(END); otherwise CALL PGM(SPM073) PARM(&INNBR);
the END label: ENDPGM. The "Business Table" comment block (lines 25-27) has
no code under it. There is no MONMSG and no result check around the access
call beyond the cancel code.

### 2.2 SPM073.RPG (interactive program, OPM RPG, 160 lines)

| Attribute | Value |
|---|---|
| Header | Program Name SPM073; Written By TEECH; Written On 21 Jun 2011; Description "View Organization Studio Booking Detail" (differs slightly from the menu name -- O1) |
| Type | OPM RPG (fixed format); 160 lines, 66 column-7 '*' comment lines, 0 column-7 '-' lines; invalid high bytes in the sequence-number area of 22 lines are legacy change markers, not comment markers |
| Files | SPM073FMCF (E WORKSTN), MENUCTL (I E, unkeyed), INVDAT (I E UC), SPMPAX (I E K); the SPMIVHL1 declaration (line 11) is a column-7 comment (O8) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,1 and ERR,2 in active code (ERR,3 only in commented-out code; ERR,04/05 never referenced -- O12); SDS QPROG/QPARMS/QUSER (QUSER 254-263) -- never referenced (O3) |
| Entry parameters | INNUMB (5 0, the internal user number from SGM580) -- matching the CL wrapper |
| Calls | DAT508, DAT507, SPM064, SPM076 |

Processing outline (all references to source lines of SPM073.RPG):

1. Lines 21-22: *ENTRY PLIST with PARM INNUMB (5 0).
2. Line 24: CHAIN MENUCTL on the literal key 1 (indicator 99 never tested;
   the file is declared without a key specification) -- the menu control
   record read once at start; not a gate (O4).
3. Lines 26-28: OPEN/CHAIN(key 1, indicator 99 never tested)/CLOSE INVDAT --
   the system date record; no field of it is consumed (O5).
4. Lines 31-33: CALL 'DAT508' returns the current date with century into
   SCDATE (the screen's Date field); the TIME statement fills TTIME (6 0) --
   a program field with no D-spec in the staged member (O6) and no
   display-file counterpart named TTIME, so the screen's Time area is never
   filled (O7).
5. Lines 35-40: CALL 'DAT507' converts SCDATE (DMY) to YMD into OTDATE and
   copies it to CURDTE (8 0) -- a program field never referenced again (dead
   computation, O5/O6; BR-03).
6. Line 42: MOVEL '0' STYPE -- the student-type constant for the (disabled)
   invoice-view key list.
7. Lines 44-46: KLIST RTRKEY (PAYNUM, STYPE) -- used only by the
   commented-out SPMIVHL1 chains (lines 74, 118; O8).
8. Line 50: START tag.
9. Lines 51-53: EXFMT SCRN1; MOVEA '0000000' *IN,21 clears indicators 21-27
   (the payer field lock); blank the error line.
10. Lines 55-58: Cmd 01 (key KA): KEY3 = 'KA', GOTO END (cancel).
11. Lines 62-85: Cmd 02 (key KB, Payer Search): CALL 'SPM064' PARM PAYNUM
    (8 0); CHAIN SPMPAX by PAYNUM (indicator 86); on the found branch
    refresh ECUS# (= SPXAR#) and PAYNAM (= SPXNAM); the not-found branch
    takes no corrective action of its own -- control falls through to the
    mandatory-payer check (lines 87-92). The commented-out "Check any O/S"
    block (lines 72-83) would chain SPMIVHL1 by RTRKEY and reject with ERR,3;
    fully commented out (O8, BR-11). The commented-out factor line
    SURNAM ANDEQ *BLANK (line 88) was the former payer-name blank test.
12. Lines 87-92: mandatory-payer check: PAYNUM = 0 -> MOVEL ERR,1 ("Payer
    Number cannot be blank !") to ERROR, SETON 21, GOTO START.
13. Lines 96-114: payer existence check: PAYNUM non-zero -> CHAIN SPMPAX by
    PAYNUM (indicator 88); on the found branch refresh ECUS# and PAYNAM from
    SPXAR#/SPXNAM; on the not-found branch blank PAYNAM, MOVEL ERR,2 ("Payer
    Number not exist, please check !"), SETON 21, GOTO START. The ELSE
    branch (zero payer) repeats ERR,1 + SETON 21 + GOTO START -- unreachable,
    because the IFEQ 0 test already redirected on zero (O14; documented as
    found per BR-07).
14. Lines 116-123: the second commented-out "Check any O/S" block (same as
    the first; O8).
15. Line 125: NKG (Cmd 07 not pressed) -> GOTO START (re-display).
16. Lines 129-132: NXTSCR tag: CALL 'SPM076' PARM INNUMB (5 0) PARM PAYNUM
    -- the handoff to the booking detail screen: exactly two values, in this
    order.
17. Lines 134-141: after SPM076 returns: KEY3 = 'KA' -> GOTO END; otherwise
    zero PAYNUM, blank PAYNAM, zero ECUS#, GOTO START (clear and re-display).
18. Lines 143-146: KEY3 = 'TA' -> GOTO START: unreachable dead code after
    the ENDIF above (O9).
19. Lines 148-150: END tag: SETON LR, RETRN.
20. Lines 153-160: the message table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the five message strings listed in section
    17.

### 2.3 SPM073FM.DSPF (display file, 57 lines)

One record in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24),
file-level PRINT attribute unused by any output specification, HELP(95
'help text') unused, REF(*LIBL/INVMST) -- a reference to an unrelated file,
O10):

- SCRN1: CF01, ROLLUP(88), ROLLDOWN(89), CF02, CF07, KEEP, BLINK (the R
  SCRN2 record is commented out at DSPF line 13, so the roll commands are
  dead -- no subfile exists). 'SPM073' (1,2); the CTLCTR control line (1,18,
  reverse video, 40A, filled from MENUCTL by name); 'Date:' (1,65) and SCDATE
  (1,71, 8Y0, word-form date with century, yellow high intensity, EDTWRD
  '  /  /    '); the reverse-video title "View Organization StudioBooking
  Detail" (2,18, staged text 'View Organization StudioBooking De-' +
  'tail'); 'Time:' (2,65) and the TIME named space (2,71, yellow high
  intensity, never filled -- O7); ERROR (20,9, 60A, red, high intensity);
  the CTLSCR control line (21,3, 78A, filled from MENUCTL by name); 'Cmd 01
  = Return' (22,3), 'Cmd 02 = Payer Search' (22,30), 'Cmd 07 = Accept'
  (22,66, red); 'Payer Number.:' (8,8); PAYNUM (8Y0, B, 8,23, EDTCDE(Z),
  yellow, locked under indicator 21: DSPATR(RI) + DSPATR(PC)); PAYNAM (40A,
  O, 8,32, pink); ECUS# (9Y0, O, 9,32, EDTCDE(Z) -- the staged DSPF carries
  no adjacent label for it).

Command functions: CF01 (F1), CF02 (F2), CF07 (F7), per the staged display
file. Indicator usage: 21 (payer field lock: reverse video + cursor), 88/89
(roll-up/roll-back, never set -- no subfile), 96 (the disabled invoice-view
chain indicator), 99 (MENUCTL/INVDAT chain miss, never tested). Key
mismatch (BR-15, O16): the staged DSPF's CF01/CF02/CF07 set indicators
1/2/7, while the staged program tests KA/KB/KG (indicators 11/12/17); with
the two staged files exactly as they stand, none of the three commands can
ever be recognised.

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Select an organization payer (by number or via payer search), confirm the selection against the payer master, and hand over to the studio booking detail screen |
| Trigger | Menu option "View Organization Booking Detail" (S701) |
| Entry | SPM073CL (authenticates via SGM580 and calls SPM073 with the internal user number) |
| Inputs | Payer number (8-digit, keyed or via Cmd 02 payer search) -- mandatory |
| Outputs | On accept: the two-parameter handoff to SPM076 (internal user number, payer number); no spooled report |
| Files written | none |
| Files read | SPMPAX (chained after search and on every pass), MENUCTL, INVDAT (+ SPMIVHL1 declared only in a column-7 comment, referenced only by commented-out code) |
| Programs called | SGM580, SPM073 (controller); DAT508, DAT507, SPM064, SPM076 (screen) |
| Batch job | No -- no SBMJOB and no MSGJOBQ in the staged controller; the screen and the handoff run synchronously in the user's interactive job |

Feature list:

1. Access-gated single selection screen (BR-01).
2. The internal user number is carried through the whole session (BR-02).
3. The screen date and time are set once, at start (BR-03).
4. The screen is a fixed three-command screen (BR-04).
5. A payer number is mandatory before the detail screen can open (BR-05).
6. The payer must exist in the organization payer master (BR-06).
7. Payer details are always re-derived from the payer master (BR-07).
8. Cmd 02 opens the payer search and re-validates the result (BR-08).
9. Cmd 07 (Accept) hands over to the booking detail screen with exactly two
   values (BR-09).
10. After the detail screen returns, the session either ends or restarts
    clean (BR-10).
11. The open-booking (O/S) check is disabled in the staged source (BR-11).
12. The organization-customer checks are dead code (BR-12).
13. The module is strictly read-only (BR-13).
14. Menu control and current date files are read at start, and their
    results are not acted on (BR-14).
15. As staged, the display file and the program disagree on the command
    keys (BR-15).
16. There is no batch, print, or report activity (BR-16).

## 4. Logical Application Structure

Two-layer structure plus the unstaged detail screen:

1. Controller layer -- SPM073CL: authentication (SGM580) and launch of the
   screen program with the internal user number; end on access failure.
2. Presentation/validation layer -- SPM073 + SPM073FM: one screen; all data
   reads are existence checks and display enrichment; no master-file writes.
3. Detail layer -- SPM076 (not staged): the booking detail screen; receives
   the internal user number and the payer number and shows the booking
   information. Unable to determine from source code.

| Component | Kind | Responsibility |
|---|---|---|
| SPM073CL | CL | Gate, launch |
| SPM073 | OPM RPG | Screen loop, payer validation, search call, accept handoff, repeat/end handling |
| SPM073FM | DSPF | Screen layout, CF01/CF02/CF07, payer field lock 21 |
| SPM076 | detail screen | Shows the booking detail (not staged) |
| Shared utilities | CL/RPG | SGM580 auth; DAT508/DAT507 dates; SPM064 payer search (not staged) |

## 5. Process Flow

### 5.1 Numbered Flow

1. Menu invokes SPM073CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SPM073'); a non-OK cancel ends the
   run silently.
3. CALL SPM073 with the internal user number: MENUCTL control read; INVDAT
   open/chain/close; DAT508/DAT507 date setup; the student-type constant '0'
   and the (disabled) invoice-view key list are built.
4. EXFMT SCRN1; the user optionally presses Cmd 02 (payer search, via
   SPM064) and/or edits the payer number.
5. Every keypress: KA cancels first; otherwise the blank-payer check and the
   payer-existence check run in source order; on failure the message shows,
   the payer field locks, the screen re-displays.
6. Cmd 07 (F7) after a clean pass: SPM076 is called with exactly two
   parameters: the internal user number, then the payer number.
7. When SPM076 returns: a 'KA' exit signal ends the module; any other return
   clears the payer number, payer name and linked customer number and
   re-displays the selection screen for the next payer.
8. Cmd 01 (F1) at any point ends the module without calling SPM076.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S701: View Organization Booking Detail"] --> B["Controller SPM073CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM073"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, silent"]
    D -- "yes" --> F["Screen SPM073: date shown, payer fields blank"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search via SPM064"]
    I --> J["Validate payer on every pass"]
    J -- "blank or unknown payer" --> K["Error message shown, payer field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM076 detail screen with user number and payer number"]
    L --> M{"Detail screen return key"}
    M -- "KA exit signal" --> H
    M -- "other" --> N["Clear payer number, name and linked customer number, re-display"]
    N --> F
```

Note on the diagram: it represents the behaviour defined by the staged
program logic. The staged display file mismatch (BR-15, O16) means the
command branches are not reachable with the two staged files exactly as they
stand.

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run screen | end silently (END) |
| Cancel key | KA (Cmd 01) | KEY3 = 'KA', end module | continue |
| Payer search key | KB (Cmd 02) | call SPM064, re-validate the returned number, fall through to the payer checks | continue |
| Payer number mandatory | PAYNUM = 0 | ERR,1 "Payer Number cannot be blank !", lock 21, re-display | existence check |
| Payer exists | SPMPAX chain hit | refresh ECUS# and PAYNAM from the payer record | ERR,2 "Payer Number not exist, please check !", blank PAYNAM, lock 21, re-display |
| Accept key | KG (Cmd 07) set | call SPM076 with (INNUMB, PAYNUM) | re-display (START) |
| Detail screen outcome | KEY3 = 'KA' | end module | clear PAYNUM/PAYNAM/ECUS#, re-display |
| Dead 'TA' branch | KEY3 = 'TA' | never executes (both arms of the preceding IF/ELSE GOTO; O9) | n/a |

The validations run on every keypress, before the accept-key test; only the
KA (cancel) branch precedes them (O11). The second blank-payer guard (the
ELSE branch of the IFNE 0 test) is unreachable (O14).

## 7. State Transitions

The module is a single-screen selection loop with a synchronous handoff; its
state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (date/time set first) |
| SCREEN (awaiting input) | key KA (Cmd 01) | END (KEY3 = 'KA') |
| SCREEN | key KB (Cmd 02) | PAYER_SEARCH (SPM064) then the payer checks |
| SCREEN | any other key | VALIDATING |
| VALIDATING | blank payer | SCREEN (message + field lock) |
| VALIDATING | unknown payer | SCREEN (message + name cleared + field lock) |
| VALIDATING | valid, key KG (Cmd 07) | HANDOFF (two parameters) |
| VALIDATING | valid, other key | SCREEN |
| HANDOFF | SPM076 returns 'KA' | END |
| HANDOFF | SPM076 returns other | SCREEN (fields cleared) |
| PAYER_SEARCH | SPM064 returns | VALIDATING (returned number re-validated) |

No persistent state is kept between runs: no master file is written and the
screen is fully re-displayed on every pass.

## 8. Business Rules

# View Organization Booking Detail

## Business Rules Wiki (Business View)

> **Module:** View Organization Booking Detail (SPM073CL / SPM073)
> **Module (S No):** S701
> **System:** Yamaha Music (Asia) AS/400 -- Music School Administration
> **Source staged folder:** 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail
> **Staged source files:** SPM073CL (CL, 31 lines), SPM073 (RPG, 160 lines), SPM073FM (DSPF, 57 lines)
> **Document Standard:** Business View v2 -- business terms only; no program field names or indicator numbers in prose
> **Version:** 2.0 | December 2026 | Document date: 2026-12-21

## About This Document

This wiki describes, in business terms, how the **View Organization Booking Detail**
module works: who may use it, what it does on each screen pass, what it checks,
which files it reads, which programs it calls, and where the staged source shows
gaps, dead code, or anomalies.

The description is written **exactly as found** in the staged source. Where the
source is inconsistent (for example, the staged display file does not define the
same command keys the staged program tests), the document records both facts and
flags the mismatch instead of silently choosing one over the other. Where a
behaviour cannot be proven from the staged source, it is written as:
"Unable to determine from source code."

The module is a **single-screen gateway**. It does not itself show the studio
booking detail. It validates the payer the operator selects, displays the
payer's name and linked customer number, and then hands the operator over to the
booking detail screen (a separate program) for the actual viewing.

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

The module belongs to the **Music School Administration** system of Yamaha Music
(Asia) on the AS/400 (IBM i). It is part of the **organization studio booking
family**:

| S No | Menu name | Role in the family |
|---|---|---|
| S700 | Organization Studio Booking Entry (SPM990) | Key new organization studio bookings |
| S701 | View Organization Booking Detail (SPM073) -- this module | Select a payer, then view the studio booking detail |
| S702 | Print StudioBooking Debit Note (SPM068 family) | Print the debit note (twin family; see section 11) |

Business purpose: an authorized clerk selects an organization payer (by number,
or via the payer search) and confirms the selection. The module then opens the
studio booking detail screen for that payer, where the operator reads the
booking information.

Operating characteristics, as found in the staged source:

- One screen only. Three commands: **Cmd 01 = Return**, **Cmd 02 = Payer Search**, **Cmd 07 = Accept**.
- The screen shows the current date (word-form date with century) and the current time.
- The screen shows the payer number, the payer name, and the linked customer number once a valid payer is selected.
- The module is **read-only** against every file it opens: it never creates, changes, or deletes a record.
- No batch jobs are submitted. No reports are printed. Everything runs inside the operator's interactive job.
- A disabled (commented-out) part of the source originally checked whether the
  payer had any open bookings before allowing the detail view. As staged, this
  check is not active (see rule BR-11 and section 11).

## 2. How to Access This Module

1. The operator chooses the **View Organization Booking Detail** menu option.
   The menu system starts the entry program (SPM073CL) and passes the
   operator's internal user number to it.
2. The entry program first establishes the operating user ID, then calls the
   central authorization program (SGM580) with:
   - user group **SCH**
   - the operating user ID
   - minimum authorization level **1**
   - the program name **'SPM073'** (the module's own name -- no name substitution)
3. If the authorization result is not **OK**, the entry program stops silently.
   No message is displayed and the screen never appears.
4. If authorized, the entry program starts the screen program (SPM073) and
   passes the internal user number. The selection screen is displayed.

There is no other entry path in the staged source. The module is not called by
any other staged program (the detail screen program SPM076 is not staged, so
what calls it cannot be proven -- see section 11).

## 3. User Stories

A complete user-story set (with acceptance criteria) is maintained in
**SPM073-User-Stories.md** (embedded in section 9 of the functional
specification). The principal stories in one line each:

- As an authorized clerk I choose the module from the menu so that I can look at an organization's studio bookings.
- As an authorized clerk I am stopped (silently) if I am not authorized for this program, so that only trained users reach the screen.
- As a clerk I key a payer number so that I can identify the organization whose bookings I want to see.
- As a clerk I use the payer search (Cmd 02) so that I can find a payer number I do not have memorized.
- As a clerk I see the payer name and linked customer number next to the payer number so that I can confirm I have the right organization.
- As a clerk I press Accept (Cmd 07) so that the booking detail screen opens for that payer.
- As a clerk I am returned to the payer selection screen with the fields cleared after I finish viewing a payer, so that I can check the next payer.
- As a clerk I press Return (Cmd 01) so that I can leave the module.
- As a clerk I see a red error line telling me exactly what is wrong (blank payer, unknown payer) so that I can correct my entry.

## 4. Business Rules

Rules are numbered BR-xx. Each rule states the behaviour as found in the staged
source. "Indicator" and field-level detail is deliberately excluded from the
prose per the Business View standard; the mapping to code is kept in the
functional specification (section 23, Technical Observations).

### BR-01 Authorization is checked once, at entry

The entry program calls SGM580 once with user group **SCH**, minimum level
**1**, and program name **'SPM073'**. Any result other than OK ends the module
before the screen is shown. No re-check happens on later screen passes.

### BR-02 The internal user number is carried through the whole session

The internal user number received from the menu is stored in the screen program
and is later passed unchanged to the booking detail screen. The module never
re-reads or re-validates it after entry.

### BR-03 The screen date and time are set once, at start

At program start the current date is formatted into a word-form date including
the century (via the date utility DAT508) and the current time is taken. A
second date conversion (DAT507, day-month-year to year-month-day) is performed
into a working field that is never used anywhere later in the program -- it is
a dead computation left in the source.

### BR-04 The screen is a fixed three-command screen

Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 07 = Accept (as printed on the
screen legend). The screen also carries the program ID in the top-left corner,
a control centre reference, the date, the time, a red error line (row 20), and
a control-script field.

### BR-05 A payer number is mandatory before the detail screen can open

If the payer number is zero (blank) when the operator tries to proceed, the
module shows **"Payer Number cannot be blank !"**, locks the payer field for
editing (the lock is released on the next screen pass), and redisplays the
screen. The detail screen is not opened.

### BR-06 The payer must exist in the organization payer master

If the payer number entered (or returned by the payer search) is not found in
the payer master (SPMPAX), the module shows **"Payer Number not exist, please
check !"**, clears the displayed payer name, locks the payer field, and
redisplays the screen. The detail screen is not opened.

### BR-07 Payer details are always re-derived from the payer master

Whenever a payer number is accepted as non-zero, the module chains the payer
master and refreshes both displayed values from it: the payer name and the
linked customer number (the customer number stored on the payer record). The
displayed values are never trusted from the screen. A second, defensive check
for the blank-payer case exists in the code but is unreachable because rule
BR-05 already redirects the program; it is documented here as found, not as
behaviour.

### BR-08 Cmd 02 opens the payer search and re-validates the result

On Cmd 02 the module calls the payer search program (SPM064), passing the payer
number field. When the search returns, the module chains the payer master with
the returned number; if found, the payer name and linked customer number are
refreshed on the screen. If the returned number is not found in the payer
master, the search block takes no corrective action of its own; control falls
through to the mandatory-payer check (BR-05) and, if the number is non-zero and
unknown, to the existence check (BR-06). The search program itself is not in
the staged source; its exact interaction is "Unable to determine from source
code."

### BR-09 Cmd 07 (Accept) hands over to the booking detail screen

Only when the Accept command is given does control leave the validation block.
The module then calls the booking detail screen program (SPM076), passing
exactly two values in this order: (1) the internal user number, (2) the payer
number. Nothing else is passed.

### BR-10 After the detail screen returns, the session either ends or restarts clean

When SPM076 returns control:

- If it signals exit (the program's exit key code), this module terminates immediately and returns to the menu.
- Otherwise the module clears the payer number, payer name, and linked customer number and redisplays the selection screen, ready for the next payer.

The exit signal is a two-character key code field shared with the detail
screen; the detail program is not staged, so which of its keys produce the exit
signal is "Unable to determine from source code."

### BR-11 The open-booking (O/S) check is disabled in the staged source

In two places (after the payer search result, and after the direct
validation) the source contains a fully commented-out block that would chain
the student invoice view (SPMIVHL1) keyed by payer number and student type and,
if a record is found, reject the operator with **"Payer has no Booking to View,
please check !"** and relock the payer field. A further commented-out factor
would have combined the payer name with a blank test. Because all of these
lines are column-7 commented out, **message 03 can never fire**, and the
module does not check whether the payer actually has anything to view before
opening the detail screen. This is twin-family residue: the same commented-out
block appears in the sibling studio booking programs. The original business
intent (do not open the detail screen for a payer with no open booking) is
preserved here for the record.

### BR-12 The organization-customer checks are dead code

Two more error messages exist in the message table --
**"This is not Organization Customer, please check !"** (04) and
**"This customer has record in StudioBooking, key in by Payer!"** (05) -- but
no active line of code references them. They have no trigger as staged. They
belong to the same commented-out/removed organization-customer verification
logic and are documented as dead (twin-family residue).

### BR-13 The module is strictly read-only

The screen program opens the payer master, the student invoice view, the menu
control file, and the current date file in input-only mode. No update, insert,
or delete operation exists anywhere in the staged source. The module can never
damage master data.

### BR-14 Menu control and current date files are read at start, and their results are not acted on

At start the program chains the menu control file and then opens, chains, and
closes the current date file. Both chains use a not-found indicator, and that
indicator is **never tested anywhere** in the program. If either file is
missing its record, the program simply continues; no message is shown. The
purpose of these two reads cannot be proven from the staged source (Unable to
determine from source code) -- they appear to be family boilerplate.

### BR-15 As staged, the display file and the program disagree on the command keys

The staged display file (SPM073FM) defines screen keys Cmd 01, Cmd 02 and
Cmd 07 that set indicators 1, 2 and 7. The staged program tests key indicators
11, 12 and 17 (the KA/KB/KG family) for Return, Payer Search and Accept
respectively. **As the two staged files stand, none of the three commands can
ever be recognised by the program**, and the program's "not-Accept" guard would
redisplay the screen on every pass. This document records the intended
behaviour from the program logic (the three commands above) and flags the
staged-file mismatch as the module's principal anomaly. The live display file
in the production library may differ from the staged copy; this cannot be
verified from the staged source (Unable to determine from source code).

### BR-16 There is no batch, print, or report activity

The entry program contains no job submission (no SBMJOB, no SBMPGM), no message
queue signalling (no MSGJOBQ), and no call to the shared job-submit utility.
The display file carries a print keyword, but no output procedure exists in
the staged display file, so nothing can be printed from this module.

## 5. Process Flow

Narrative: the entry program authenticates the user and starts the screen
program with the internal user number. The screen program performs its start-up
reads (menu control, current date file, date/time formatting), then enters its
main loop. Each loop pass displays the selection screen, clears the previous
field lock and error message, and waits for a command.

- **Cmd 01 (Return):** the program records the exit code and ends.
- **Cmd 02 (Payer Search):** the payer search program is called; the returned
  number is re-validated against the payer master and the name and linked
  customer number are refreshed when found.
- **No command / other:** the blank-payer check and the payer-existence check
  run in order; on failure an error message is shown, the payer field is
  locked, and the screen is redisplayed.
- **Cmd 07 (Accept), with a valid payer:** the detail screen program is called
  with the internal user number and the payer number. On return, an exit
  signal from the detail screen ends the module; any other return clears the
  payer fields and restarts the selection loop.

```mermaid
flowchart TD
    A[Menu option selected] --> B[Entry program starts]
    B --> C[Authorization check via SGM580]
    C --> D{Authorized}
    D -- not OK --> Z1[Module ends silently]
    D -- OK --> E[Screen program starts with internal user number]
    E --> F[Start-up reads: menu control, current date file, date and time]
    F --> G[Display selection screen, clear lock and error line]
    G --> H{Command}
    H -- Cmd 01 Return --> Z2[Record exit code and end module]
    H -- Cmd 02 Payer Search --> I[Call payer search program]
    I --> J{Returned payer found in payer master}
    J -- found --> K[Refresh payer name and linked customer number]
    J -- not found --> L[Fall through to payer checks]
    K --> L
    L --> M{Payer number non-zero}
    M -- zero --> E1[Error: Payer Number cannot be blank, lock field, redisplay]
    M -- non-zero --> N{Payer exists in payer master}
    N -- not exist --> E2[Error: Payer Number not exist, clear name, lock field, redisplay]
    N -- exist --> O[Refresh payer name and linked customer number]
    E1 --> G
    E2 --> G
    O --> P{Accept command given}
    P -- no --> G
    P -- yes --> Q[Call booking detail screen with user number and payer number]
    Q --> R{Detail screen returned exit signal}
    R -- yes --> Z3[End module, return to menu]
    R -- no --> S[Clear payer number, name, customer number]
    S --> G
```

Note on the diagram: it represents the behaviour defined by the staged program
logic. The staged display file mismatch (BR-15) means the command branches are
not reachable with the two staged files exactly as they stand.

## 6. Validation Rules

All checks run in the screen program on every screen pass, after the screen is
displayed. The field lock (payer field) is cleared before each display pass and
the error line is blanked at the same point; a failed check locks the payer
field for the next pass and redisplays the screen.

| # | Condition checked | Result when it fails | Screen message (verbatim) |
|---|---|---|---|
| V1 | Payer number is not zero | Lock payer field, redisplay | "Payer Number cannot be blank !" |
| V2 | Payer number exists in the payer master | Clear payer name, lock payer field, redisplay | "Payer Number not exist, please check !" |
| V3 (disabled) | Payer has an open booking record in the invoice view | Would lock payer field and redisplay | "Payer has no Booking to View, please check !" -- **unreachable, block is commented out (BR-11)** |

Messages 04 and 05 have no check attached to them at all (BR-12).

## 7. Data Entities

Business terms only. The full physical layout is in the ERD document
(SPM073-ERD.md).

| Business entity | Physical file | How this module uses it |
|---|---|---|
| Organization Payer | SPMPAX | Chained (read) by payer number, after payer search and before accept. Supplies the payer name and the linked customer number displayed on screen. File definition is not staged; layout is known only from the fields the program references. |
| Student Invoice View | SPMIVHL1 (view on SPMIVH) | Declared, keyed by payer number plus a student-type constant. Used only in commented-out code (BR-11); the staged layout confirms it is a view of active invoices only. |
| Menu Control | MENUCTL | Chained once at start. The not-found result is never acted on (BR-14). Definition not staged. |
| Current Date | INVDAT | Opened, chained, and closed at start. The not-found result is never acted on (BR-14). Definition is staged (single-record date control file). |
| Studio Booking Detail screen | (program SPM076, not a file) | Called on accept with the user number and payer number. Not staged. |
| Payer Search | (program SPM064, not a file) | Called on Cmd 02 with the payer number. Not staged. |

The display file SPM073FM is a screen definition, not a data entity. It
references the INVMST file by name only (screen reference clause); no program
opens INVMST.

## 8. External Interfaces

| Interface | Type | Direction | Details as found |
|---|---|---|---|
| Menu system | Caller | In | Passes the internal user number to the entry program. |
| SGM580 | Program call | In/Out | Authorization: group SCH, user ID, minimum level 1, program 'SPM073'; returns a cancel code (OK or not), user level, school number, special level. |
| SPM064 | Program call | In/Out | Payer search (Cmd 02); the payer number field is passed. Program not staged. |
| SPM076 | Program call | Out | Booking detail screen (Accept); receives the internal user number, then the payer number. Program not staged. |
| DAT508 | Subprogram call | In/Out | Formats the current date into the screen date with century. Available (CTLSRC/_SUBPROGRAMS). |
| DAT507 | Subprogram call | In/Out | Converts a date day-month-year to year-month-day into a working field that is never used (BR-03). Available (CTLSRC/_SUBPROGRAMS). |
| MENUCTL file | File read | In | One chain at start, result untested (BR-14). |
| INVDAT file | File read | In | Open, chain, close at start, result untested (BR-14). |
| SPMPAX file | File read | In | Chained by payer number for existence and display refresh. |
| SPMIVHL1 view | File read | In | Declared; referenced only by commented-out code (BR-11). |

No outbound messages, no batch jobs, no spooled files.

## 9. Security and Authorization

- **Single authorization point:** SGM580 in the entry program, group **SCH**, minimum level **1**, program name **'SPM073'** (its own name; the module has no name-substitution quirk).
- **Silent denial:** a non-OK cancel code ends the module with no message. The operator simply does not get a screen.
- **User identification:** the operating user ID is retrieved from the system profile (RTVUSRPRF) and passed to SGM580; the internal user number from the menu is what the screen program carries and forwards.
- **No secondary checks:** the screen program performs no further authorization, no school-level validation of the operator (the school number returned by SGM580 is not used by this module), and no record-level security.
- **Data exposure:** the screen displays payer name, payer number and linked customer number. The detail screen (not staged) controls what else is seen.
- **Read-only guarantee:** the module cannot alter any record (BR-13), so the blast radius of a mis-authorized user is limited to viewing.

## 10. Error Messages

All messages are displayed on the red error line (row 20, column 9, up to 60
characters) at position 15 from the left.

| No | Message (verbatim) | Trigger as staged |
|---|---|---|
| 01 | Payer Number cannot be blank ! | Payer number is zero when the operator proceeds (V1); also defined as the fallback of a second, unreachable blank-payer guard. |
| 02 | Payer Number not exist, please check ! | Payer number not found in the payer master (V2). |
| 03 | Payer has no Booking to View, please check ! | **No trigger -- the only code that raises it is commented out (BR-11).** |
| 04 | This is not Organization Customer, please check ! | **No trigger -- dead message (BR-12).** |
| 05 | This customer has record in StudioBooking, key in by Payer! | **No trigger -- dead message (BR-12).** |

No messages are written to any message queue. There are no informational or
success messages; a successful accept simply moves to the detail screen.

## 11. Known Gaps and Business Risks

1. **Staged display file / program key mismatch (principal anomaly).** SPM073FM
   defines keys that set indicators 1/2/7; the program tests 11/12/17 (BR-15).
   With the staged files exactly as they stand, no command works. The live
   display file may differ; it cannot be verified from the staged source.
   Business risk: any recompile or rebuild from the staged sources only would
   produce a screen with dead keys.
2. **Payer search program (SPM064) not staged.** The exact behaviour of Cmd 02
   beyond the call and the re-validation is unprovable.
3. **Booking detail program (SPM076) not staged.** What the operator actually
   sees after Accept, and which of its keys signal exit back here (BR-10), is
   unprovable.
4. **Payer master definition (SPMPAX) not staged.** The key definition and full
   layout are unprovable; only the fields the program references (payer name,
   linked customer number) are documented.
5. **Open-booking check disabled (BR-11).** The business rule "do not open the
   detail screen for a payer with no open booking" is not enforced as staged.
   Operators can open the detail screen for any valid payer, including payers
   with nothing to view.
6. **Organization-customer verification removed (BR-12).** Whether the payer is
   an organization customer is not verified; the two messages that used to
   guard this are dead.
7. **Untested chain results (BR-14).** Missing menu-control or current-date
   records fail silently; there is no audit trail of the failure.
8. **Twin-family residue.** This module belongs to the same source family as
   the S702 print module (the staged sibling SPM068.RPG is the same size with a
   small number of differing bytes). Commented-out blocks, dead messages, and
   the dead 'TA' key branch (a fourth, unused key code) are inherited residue
   and are candidates for cleanup on any modernisation.
9. **Dead 'TA' branch.** After the detail screen returns, the code contains a
   final branch on a key code 'TA' that can never execute because the preceding
   if/else already redirects on every path. Documented as found; no behaviour
   depends on it.
10. **Corrupted change-marker bytes.** The staged RPG contains 22 high bytes
    (rendered as replacement characters) in the sequence-number columns of
    otherwise active lines. They are change markers from the source maintenance
    system, not comments; none of the affected lines is inactive.

## 12. Considerations for Modernisation

- **Rebuild the key contract in one place.** A modern UI would define the
  commands (Return / Search / Accept) once, bound to both the screen and the
  handler, eliminating the whole class of BR-15 mismatch.
- **Payer pick-list.** Replace free entry plus a separate search program with
  an autocomplete picker against the payer master, which makes BR-05/BR-06
  failures essentially impossible and removes the need for the field lock.
- **Decide the business position on BR-11/BR-12.** Either restore the
  open-booking and organization-customer checks (if the business still wants
  them) or formally delete the dead messages and commented blocks. The current
  state -- messages present, logic absent -- is the worst of both.
- **Drop the untested start-up chains (BR-14)** or give them a defined failure
  message; silent tolerance of missing control records hides environment
  problems.
- **Remove dead code paths** (the unreachable blank-payer fallback, the dead
  'TA' branch, the unused date conversion) during any rewrite so that the
  business rule set in this wiki matches the code one-to-one.
- **Carry the handoff contract explicitly.** The two-value handoff to the
  detail screen (user number, payer number) should become a documented, typed
  interface so that the detail screen can be modernised independently.

---

## 9. User Stories

# View Organization Booking Detail

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
View Organization Booking Detail module (SPM073CL/SPM073) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

The module is a single-screen gateway: it does not itself show the studio
booking detail. It validates the payer the operator selects, displays the
payer's name and linked customer number, and then hands the operator over to
the booking detail screen (a separate program, SPM076, not staged) for the
actual viewing.

---

## Metadata

| Field | Value |
|---|---|
| Module | View Organization Booking Detail (S701) |
| Primary Program | SPM073 |
| Controller | SPM073CL |
| Display file | SPM073FM |
| Batch job program | none -- no job is submitted; the selection screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization booking detail view) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM073CL.CLP, SPM073.RPG, SPM073FM.DSPF (staged) |

---

## Story Map Overview

The 8 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check) |
| Epic 2: Payer Selection | US-002, US-003, US-004 | Payer number by key or by search (Cmd 02); confirmation via payer name and linked customer number |
| Epic 3: Validation Feedback | US-005 | Clear error messages and the payer field lock on every keypress |
| Epic 4: Accept | US-006 | Handoff to the studio booking detail screen |
| Epic 5: Repeat and End | US-007, US-008 | Repeat for the next payer; end with Cmd 01 (Return) |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"View Organization Booking Detail" (S No 701; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM073').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM073CL |

The entry program (SPM073CL) retrieves the signed-in user ID, calls the
central authorization program (SGM580) with user group 'SCH', the operating
user ID, minimum level 1 and program name 'SPM073' (the module's own name;
there is no name substitution), and the internal user number returned by the
check. If the authorization result is not OK, the module ends silently: no
message is displayed and the screen never appears. If authorized, the entry
program starts the screen program (SPM073) with the internal user number and
the selection screen is displayed. There is no other entry path in the staged
source; the module is not called by any other staged program.

---

## Epic 1: Access

---

### US-001 | Open the View Organization Booking Detail Screen

**As a** school administration user,
**I want to** open the "View Organization Booking Detail" screen,
**so that** I can look at an organization's studio bookings.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM073'; if
  the check does not return OK, the module ends immediately and silently --
  no message is displayed and the screen is never shown.
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted, no job-queue announcement is made, and nothing is
  printed.
- Given the screen opens, then it shows the program reference 'SPM073' at
  row 1, the reverse-video title "View Organization StudioBooking Detail" at
  row 2, the current date (word-form date with century) beside "Date:" at row
  1, a "Time:" area at row 2 (never filled -- see Known Gaps), the payer
  entry area at row 8, the control lines at rows 1 and 21, the red error line
  at row 20, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search' and
  'Cmd 07 = Accept' at row 22.
- Given the screen opens, then the payer number, the payer name and the
  linked customer number all start blank.
- Given I am on the screen, then nothing is written to any master file: this
  module only reads; the studio booking detail itself is shown on the next
  screen (program SPM076, not staged).

**Business Rules Covered:** BR-01 (authorization checked once, at entry),
BR-02 (the internal user number is carried through the whole session), BR-03
(the screen date and time are set once, at start), BR-04 (the fixed
three-command screen), BR-13 (the module is strictly read-only), BR-16 (no
batch, print, or report activity) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** View Organization Booking Detail (record SCRN1, 24 rows by 80
columns). (green-screen title: 'View Organization StudioBooking Detail')

Row 1: 'SPM073' at column 2, the control line at column 18 (reverse video,
filled from the menu control record), "Date:" at column 65, the current date
at column 71 (8Y 0, word-form date with century, yellow high intensity).
Row 2: the reverse-video title at column 18, "Time:" at column 65 and the
time area at column 71 (never filled, see Known Gaps). Row 8: 'Payer
Number.:' at column 8, the 8-digit payer number field at column 23 (yellow,
EDTCDE(Z), reverse video with the cursor under the payer lock, indicator 21)
and the payer name at column 32 (40 characters, pink). Row 9: the linked
customer number at column 32 (9 digits, output only; the staged display file
carries no adjacent label for it). Row 20: the red error line at column 9 (60
characters). Row 21: the second control line at column 3. Row 22: 'Cmd 01 =
Return' (column 3), 'Cmd 02 = Payer Search' (column 30), 'Cmd 07 = Accept'
(column 66, red).

---

## Epic 2: Payer Selection

---

### US-002 | Key In the Payer Number

**As a** school administration user,
**I want to** key in a payer number,
**so that** I can identify the organization whose bookings I want to see.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a payer number on the selection screen, then the number is the
  only identity the module needs: on the next screen pass the module checks
  it against the organization payer master.
- Given the payer number is zero (blank) when the operator tries to proceed,
  then "Payer Number cannot be blank !" is shown on the red error line, the
  payer field is locked for editing (the lock is released on the next screen
  pass) and the screen is re-displayed; the detail screen is not opened.
- Given the payer number exists in the organization payer master, then the
  payer name and the linked customer number are refreshed from the payer
  record (the displayed values are never trusted from the screen).
- Given the payer number does not exist in the organization payer master,
  then "Payer Number not exist, please check !" is shown, the displayed payer
  name is cleared, the payer field is locked and the screen is re-displayed.
- Given the payer passes both checks, then the selection is ready for
  Accept (see US-006).

**Business Rules Covered:** BR-05 (a payer number is mandatory), BR-06 (the
payer must exist in the organization payer master), BR-07 (payer details are
always re-derived from the payer master) -- Business Rules Wiki sections 4
and 6

#### User Interface

'Payer Number.:' at row 8 column 8; the 8-digit field at column 23 (yellow,
EDTCDE(Z), reverse video and cursor under the payer lock, indicator 21). The
error line is row 20 (red, column 9). The field lock is cleared before every
display pass, so a corrected re-entry shows no stale lock.

---

### US-003 | Use the Payer Search (Cmd 02)

**As a** school administration user,
**I want to** use the payer search command so that I can find a payer number
I do not have memorized,
**so that** I can select the organization without keying its number.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the payer search
program SPM064 is not staged)

#### Acceptance Criteria

- Given I press Cmd 02 (Payer Search), then the payer search program (SPM064)
  is called with the payer number field; the search screen itself is not
  staged: what it presents is Unable to determine from source code.
- Given the search returns a payer number that exists in the organization
  payer master, then the payer name and the linked customer number are
  refreshed on the screen from the payer record.
- Given the search returns a number that is not in the payer master, then the
  search block takes no corrective action of its own: control falls through
  to the mandatory-payer check (blank number: "Payer Number cannot be blank
  !") and, if the number is non-zero and unknown, to the existence check
  ("Payer Number not exist, please check !").
- Given the search returns nothing usable, then the screen simply
  re-displays with the fields as they stand.

**Business Rules Covered:** BR-08 (Cmd 02 opens the payer search and
re-validates the result) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 02 = Payer Search' legend is at row 22 column 30. The payer number
field is row 8 column 23; the payer name is row 8 column 32 (pink); the
linked customer number is row 9 column 32.

---

### US-004 | Confirm the Organization (Payer Name and Linked Customer Number)

**As a** school administration user,
**I want to** see the payer name and linked customer number next to the
payer number,
**so that** I can confirm I have the right organization before opening the
detail screen.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid payer number (keyed or returned by the search), then the
  payer name (40 characters, pink) is displayed beside the field and the
  linked customer number (the customer number stored on the payer record, 9
  digits) is displayed on the next line.
- Given the displayed values, then they are always re-derived from the payer
  master on every accepting pass: they are never trusted from the screen.
- Given the payer number is cleared or the screen re-displays after an error,
  then the displayed name is cleared with it (the existence-error path blanks
  the payer name explicitly).
- Note: the staged display file carries no printed label beside the linked
  customer number field (see Known Gaps); the field shows the 9-digit number
  taken from the payer record.

**Business Rules Covered:** BR-07 (payer details are always re-derived from
the payer master) -- Business Rules Wiki sections 4 and 7

#### User Interface

Row 8: the payer number field (column 23) and the payer name (column 32,
pink). Row 9: the linked customer number (column 32, 9 digits, output only).

---

## Epic 3: Validation Feedback

---

### US-005 | See Clear Validation Feedback

**As a** school administration user,
**I want to** get a clear message and a locked payer field whenever my input
is not acceptable,
**so that** I know exactly what to correct before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any check fails, then the message is shown on the red error line at
  row 20 (60 characters) and the payer field is shown in reverse video with
  the cursor placed on it (the payer lock, indicator 21); the screen
  re-displays with my input preserved.
- Given I press a key, then the checks run in source order: blank-payer check
  ("Payer Number cannot be blank !"), then payer-existence check ("Payer
  Number not exist, please check !") -- so an error can appear on a plain
  Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given the open-booking check, then it is disabled in the staged source: the
  message "Payer has no Booking to View, please check !" exists in the
  message table but can never fire, and the module does not check whether the
  payer has anything to view before opening the detail screen (BR-11, see
  Known Gaps).

**Business Rules Covered:** BR-05, BR-06 (the two live checks and their
messages), BR-11 (the disabled open-booking check) -- Business Rules Wiki
sections 4 and 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). The
payer field lock (indicator 21) shows reverse video with the cursor while
locked. The lock and the error line are cleared before every display pass
(MOVEA '0000000' from indicator 21; the error line is blanked at the same
point), so a corrected re-entry shows no stale lock or message.

---

## Epic 4: Accept

---

### US-006 | Accept and Open the Studio Booking Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the studio booking detail
screen for the payer I selected,
**so that** I can read the organization's studio booking information.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM076 is not staged)

#### Acceptance Criteria

- Given the Accept command is given with a valid payer, then the module calls
  the booking detail screen program (SPM076) with exactly two values, in
  this order: (1) the internal user number, (2) the payer number. Nothing
  else is passed.
- Given only the Accept command, then control leaves the validation block:
  every other key (including plain Enter) simply re-displays the selection
  screen.
- Note: what the detail screen shows, which of its keys signal exit back to
  this module, and everything else about the viewing itself is Unable to
  determine from source code (SPM076 not staged).

**Business Rules Covered:** BR-09 (Cmd 07 hands over to the booking detail
screen), BR-02 (the internal user number is carried unchanged) -- Business
Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 22 column 66 (red). After a clean
pass, pressing the Accept key leaves the screen for the detail program; there
is no confirmation message in the staged source.

---

## Epic 5: Repeat and End

---

### US-007 | View Another Payer or End After the Detail Screen

**As a** school administration user,
**I want to** be returned to a clean payer selection screen after I finish
viewing a payer, or to end the module when the detail screen signals exit,
**so that** I can check the next payer or leave in one step.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM076 is not staged)

#### Acceptance Criteria

- Given the detail screen returns with the program's exit signal (the shared
  two-character exit key code field, 'KA'), then this module terminates
  immediately and returns to the menu; nothing more is displayed and nothing
  is written.
- Given the detail screen returns with any other result, then the payer
  number, the payer name and the linked customer number are all cleared and
  the selection screen re-displays, ready for the next payer.
- Note: the detail program is not staged, so which of its keys produce the
  exit signal is Unable to determine from source code. A further key-code
  branch ('TA', return to the selection screen) exists in the staged source
  but is unreachable dead code: as coded, every non-'KA' return clears the
  fields and re-displays the selection screen (see Known Gaps).

**Business Rules Covered:** BR-10 (after the detail screen returns, the
session either ends or restarts clean) -- Business Rules Wiki section 4

#### User Interface

On repeat, the cleared selection screen re-displays with the error line
blank; the payer fields are empty and unlocked.

---

### US-008 | Return to the Menu (Cmd 01)

**As a** school administration user,
**I want to** press Return at any time,
**so that** I can leave the module without viewing any payer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) on the selection screen, then the module
  records the exit code and ends: the detail screen is never called and
  nothing is written.
- Given the module ends, then control returns to the Music School
  Administration menu.

**Business Rules Covered:** BR-04 (the fixed three-command screen) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Staged display file / program key mismatch (principal anomaly) | The staged display file defines the screen keys Cmd 01/Cmd 02/Cmd 07 setting indicators 1/2/7, while the staged program tests the key indicators 11/12/17 (KA/KB/KG). As the two staged files stand, none of the three commands can ever be recognised and the program's "not-Accept" guard re-displays the screen on every pass. The live display file may differ; this cannot be verified from the staged source | US-001 to US-008 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Detail screen not staged | SPM076 (the booking detail screen) is not staged; what the operator sees after Accept, and which of its keys signal exit, is Unable to determine from source code | US-006, US-007 |
| Payer master definition not staged | SPMPAX (organization payer master) layout and full key are not in staging; only the fields the program references (payer name, linked customer number) are documented | US-002, US-004 |
| Open-booking check disabled | The rule "do not open the detail screen for a payer with no open booking" is not enforced as staged: the checking code is fully commented out and its message ("Payer has no Booking to View, please check !") can never fire. Operators can open the detail screen for any valid payer, including payers with nothing to view | US-005, US-006 |
| Organization-customer verification removed | Two more messages ("This is not Organization Customer, please check !" and "This customer has record in StudioBooking, key in by Payer!") exist in the message table with no trigger at all -- dead twin-family residue | US-005 |
| Untested start-up reads | The menu control record and the current date record are read at start and the not-found results are never tested: missing control records fail silently with no message and no audit trail | US-001 |
| Dead 'TA' branch | The key-code 'TA' branch after the detail screen is unreachable dead code; as coded, every non-'KA' return clears the fields and re-displays | US-007 |
| Time area never filled | The "Time:" area on the screen is never written by the program (the current time is taken into a program field that no screen field shows) and always displays blank; the screen date, by contrast, is filled and displayed | US-001 |
| No label beside the linked customer number | The staged display file shows the linked customer number (row 9, column 32) with no adjacent printed label | US-004 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Staged RPG sequence-area markers corrupted | 22 non-ASCII bytes (14 in column 2, 8 in column 5) are invalid high bytes in the sequence-number area of otherwise active lines -- legacy change markers from the source maintenance system, not comment markers; the logic was verified from column 7 onward (160 lines, 66 column-7 '*' comment lines, 0 column-7 '-' lines) | all |

---

## Considerations for Modernisation

1. **Rebuild the key contract in one place.** Define the commands
   (Return / Payer Search / Accept) once, bound to both the screen and the
   handler, eliminating the whole class of staged-file key mismatch.
2. **Payer pick-list.** Replace free entry plus a separate search program
   with an autocomplete picker against the payer master; the blank/unknown
   payer failures then become essentially impossible and the field lock can
   go.
3. **Decide the business position on the disabled checks.** Either restore
   the open-booking and organization-customer checks (if the business still
   wants them) or formally delete the dead messages and commented blocks;
   the current state -- messages present, logic absent -- is the worst of
   both.
4. **Recover or rebuild SPM076 and SPM064** so the booking detail screen and
   the payer search can be documented and tested before any replacement is
   scoped.
5. **Give the untested start-up chains a defined failure message** (or drop
   them): silent tolerance of missing control records hides environment
   problems.
6. **Remove dead code paths** (the unreachable second blank-payer guard, the
   dead 'TA' branch, the unused date conversion, the unused key list and
   student-type constant) during any rewrite so that the documented business
   rules and the code match one-to-one.
7. **Carry the handoff contract explicitly.** The two-value handoff to the
   detail screen (internal user number, payer number) should become a
   documented, typed interface, including the exit-signal mechanism, so that
   the detail screen can be modernised independently.
8. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   open/chain/close of the date table with native IBM i date handling, and
   fill or remove the "Time:" area so the label is not misleading.

---

## 9A. Embedded ERD (Business View)

# View Organization Booking Detail

## Entity Relationship Diagram (Business View)

> **Module:** View Organization Booking Detail (SPM073CL / SPM073)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SPMPAX, MENUCTL, INVDAT (all read); SPMIVHL1 (view on
> SPMIVH) referenced only by commented-out code; SPM073FM (display file, not
> an entity)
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
| ORG_PAYER | SPMPAX | Payer number (8 0; the key field name is Unable to determine from source code -- definition not staged) | Organization payer master: existence check and display refresh; supplies the payer name (SPXNAM) and the linked customer number (SPXAR#) |
| LINKED_CUSTOMER | (no file access in this module) | n/a | The customer number stored on the payer record; displayed on screen and carried through the session, never validated against a customer file here |
| STUDENT_INVOICE_VIEW | SPMIVHL1 (view on SPMIVH) | Disabled code keys it by payer number plus student type; the staged LF key parts are STNUMB/STTYPE/SCLNUM/SIHCSD with select/omit SIHSTS = 'A' | Open-booking check; fully disabled in the staged source -- the file declaration and both check blocks are column-7 comments |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator never tested (not a gate); same-named fields fill the screen control lines |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record opened/chain-referenced/closed at start; not a gate; no field consumed by the program |
| VIEW_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted selection handed to SPM076: internal user number, payer number |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter, forwarded unchanged |

Note: this module writes no master data file: the staged screen program only
chains and reads. The studio booking detail itself is shown by SPM076, which
is not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o| VIEW_REQUEST : "one view request per accepted payer selection"
    ORG_PAYER ||--o| VIEW_REQUEST : "the selected payer identifies the detail view"
    ORG_PAYER ||--o| LINKED_CUSTOMER : "the payer record carries the linked customer number"
    ORG_PAYER ||--o| STUDENT_INVOICE_VIEW : "the disabled open-booking check keyed the view by payer"
    MENU_CONTROL ||--o| VIEW_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| VIEW_REQUEST : "date record read once at start, not a gate"

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, chained by the payer number; definition not staged"
        string PAYER_NAME "SPXNAM, shown beside the payer number"
        numeric LINKED_CUSTOMER_NO "SPXAR# 9 0, shown as the linked customer number"
    }

    LINKED_CUSTOMER {
        numeric CUSTOMER_NO_REF "the SPXAR# value displayed on screen; no customer file access in this module"
    }

    STUDENT_INVOICE_VIEW {
        numeric PAYER_NO "keyed by the payer number in the disabled check; key field name Unable to determine from source code"
        char STUDENT_TYPE "keyed by the student-type constant in the disabled check"
        char INVOICE_STATUS "select/omit: active invoices only, SIHSTS must equal A"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR 40A, fills the screen control line"
        string SCREEN_NAME "CTLSCR 78A, fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "single-record date control file; no field consumed by this module"
    }

    VIEW_REQUEST {
        numeric INTERNAL_USER_NO "5 0, from the controller's access check"
        numeric PAYER_NO "8 0, the selected payer"
    }

    USER {
        numeric INTERNAL_USER_NO "INNBR 5 0, entry parameter from the controller"
    }
```

## 3. Entity Definitions

### 3.1 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed (chained by the
payer number, 8 0). Chained by the payer number after the payer search
returns and again on every screen pass (existence check and display
refresh). On a hit the payer name (SPXNAM) fills the screen's payer name
field and the linked customer number (SPXAR#, 9 0) fills the screen's linked
customer number field; on a miss the payer name is cleared and the payer is
rejected ("Payer Number not exist, please check !"). The displayed values
are never trusted from the screen: they are always re-derived from this
file. Definition Not found (file definition not staged); only the two
referenced fields (SPXNAM, SPXAR#) are documented.

### 3.2 LINKED_CUSTOMER (reference only -- no file access)

The customer number stored on the payer record (SPXAR#). This module
displays it and carries the session forward, but it never opens the customer
master itself: the common customer file is not declared in this program.
The customer record's existence, type or contents are therefore not checked
here, and the business meaning of the link beyond "the organization's
customer number" is Unable to determine from source code.

### 3.3 STUDENT_INVOICE_VIEW (SPMIVHL1, view on SPMIVH)

Logical file SPMIVHL1, input, externally described, keyed. A keyed view on
the student invoice header file (SPMIVH), restricted to active invoice
records: the staged LF definition (SPMIVHL1.lf in _SUBPROGRAMS, "Invoice
View By Student/Class/StartDate -- Active invoices only") keys the view on
STNUMB/STTYPE/SCLNUM/SIHCSD with a select/omit condition requiring the
invoice status field (SIHSTS) to equal 'A'. In this module the view is fully
dead: the file declaration (RPG line 11) is a column-7 comment, and both
"Check any O/S" blocks (lines 72-83 and 116-123) that would chain it by the
payer number plus the student-type constant '0' are column-7 comments. The
module does not check whether the payer has anything to view before opening
the detail screen. How the payer number maps onto the LF key parts is
Unable to determine from source code.

### 3.4 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.5 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition staged (INVDAT.pf, staged with the SST930 print module): a
single-record date control file (DATCUR, DATCEN, DATPER, DATWKP, DATWKY,
DATCYR, DATCDY, DATLIT, DATDAY, DATNAM, DATN01-10).

### 3.6 VIEW_REQUEST (no physical file -- logical parameter set)

The accepted selection handed to the booking detail screen program SPM076,
in call order: the user's internal number (5 0) and the payer number (8 0).
Nothing else is passed. The module also tests a shared two-character exit
key code field (KEY3) after the detail screen returns -- 'KA' ends the
module, any other value clears the payer fields and re-displays the
selection screen -- but that field is not among the two handoff parameters;
how the detail screen signals exit is Unable to determine from source code
(SPM076 not staged). SPM076 is not staged: what it shows and writes is
Unable to determine from source code.

### 3.7 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter INNUMB. The screen program forwards that number
unchanged to the detail screen and performs no user-file lookup and no
further authorization. SGM580 is staged in _SUBPROGRAMS (SGM580.rpg,
SGM580FM.dspf); its own file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to VIEW_REQUEST (one-to-zero-or-one): one view request per accepted
  payer selection by the signed-in user; the internal user number is passed
  unchanged from the controller to the detail screen.
- ORG_PAYER to VIEW_REQUEST (one-to-zero-or-one): the selected payer
  identifies the detail view; the payer must exist in the payer master
  before the handoff.
- ORG_PAYER to LINKED_CUSTOMER (one-to-zero-or-one): the payer record
  carries the linked customer number (SPXAR#); it is displayed and carried
  through the session, but no customer file is opened here.
- ORG_PAYER to STUDENT_INVOICE_VIEW (one-to-zero-or-one, disabled): the
  open-booking check would have chained the active-invoice view by the
  payer number plus student type; as staged this relationship is dead code.
- MENU_CONTROL to VIEW_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run; the result is never acted on.
- SYSTEM_DATE_RECORD to VIEW_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all files: the staged screen program only
  CHAINs and reads; no UPDATE, INSERT or DELETE appears anywhere in the
  staged source. The module can never damage master data.
- Single identity path: unlike the sibling entry module (S700), this module
  has only one way in -- the payer number (keyed or via the payer search).
  It is a validation gateway, not a data-entry screen.
- The displayed payer details (payer name, linked customer number) are
  always re-derived from the payer master; screen values are never trusted.
- The open-booking check is dead: the student invoice view is referenced
  only by commented-out code, so the module opens the detail screen for any
  valid payer, including payers with nothing to view.
- The start-up reads (menu control, current date record) are family
  boilerplate: their not-found indicators are never tested.
- Twin-family residue: the same commented-out blocks, dead messages (03/04/05)
  and dead 'TA' key branch appear in the sibling studio booking programs
  (S702 print twin); they are inherited, not module-specific.

## 6. Known Gaps and Migration Notes

- File definition SPMPAX is not staged: the key field name, the full layout
  and any other fields are Unable to determine from source code; only
  SPXNAM (payer name) and SPXAR# (linked customer number, 9 0) are referenced
  by this program.
- SPM076 (the booking detail screen) and SPM064 (the payer search) are not
  staged: the handoff target and the payer search cannot be documented; the
  exit-signal mechanism (the shared key code field KEY3, which is not among
  the two handoff parameters) cannot be proven either.
- SPMIVHL1: the staged LF confirms the active-invoices-only view; the full
  key structure, the field meanings beyond the select/omit condition, and
  the mapping of the disabled code's payer-number key onto the LF key parts
  (STNUMB/STTYPE/SCLNUM/SIHCSD) are Unable to determine from source code.
- INVDAT: definition staged (INVDAT.pf with the SST930 print module) but no
  field is consumed by this module.
- Migration to a relational schema would model ORG_PAYER as a payer table
  linked to the customer table by the linked customer number, VIEW_REQUEST
  as a two-value query parameter (user, payer), and the disabled
  open-booking check as an existence query for active studio bookings of the
  selected payer.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the screen program on every screen pass after EXFMT
(they are not gated on the accept key -- O11); a failure loads the message
onto the red error line (row 20), sets the payer field lock indicator (21),
and re-displays the screen. The field lock indicator (21) is cleared before
each display pass (MOVEA '0000000' *IN,21 after every EXFMT; the error line
is blanked at the same point).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Payer number entered | PAYNUM = 0 test | "Payer Number cannot be blank !" (ERR 1) | Payer (21) |
| V2 | Payer exists in the payer master | CHAIN SPMPAX by PAYNUM | "Payer Number not exist, please check !" (ERR 2) | Payer (21) |
| V3 (disabled) | Payer has an open booking record | would CHAIN SPMIVHL1 by (PAYNUM, STYPE) | "Payer has no Booking to View, please check !" (ERR 3) -- unreachable, block is commented out (BR-11) | Payer (21) -- would have |

After V2, the accept test runs: if Cmd 07 (KG) was not pressed, the screen
simply re-displays; if it was, SPM076 is called with the two parameters
(INNUMB, PAYNUM). Cancel (Cmd 01 / KA) is handled before all of the above.
The second blank-payer guard (the ELSE branch of the IFNE 0 test, lines
109-113) repeats ERR,1 but is unreachable (O14). Messages 04 and 05 have no
check attached to them at all (BR-12).

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Internal user number INNUMB (5 0) from the controller's SGM580 check; entry parameter of the screen program, forwarded unchanged to SPM076; SDS QUSER holds the job user id (never referenced) |
| Payer | PAYNUM (8 0) + PAYNAM (40A); SPMPAX row (SPXNAM, linked customer SPXAR#) |
| Linked customer number | ECUS# (9 0) on the screen; the SPXAR# value taken from the payer record (display only; no customer file access in this module) |
| View identity | the single payer number (keyed or via the Cmd 02 payer search) |
| Run outcome | KEY3: 'KA' (cancel) or the exit key code from the detail screen |
| View request | the two-parameter handoff to SPM076: INNUMB, PAYNUM |
| Menu control record | MENUCTL record read at start; same-named fields fill the screen control lines (O4) |

## 12. Database Analysis

The staged source reads four files and writes none (the SPMIVHL1 view
declaration is itself a column-7 comment).

### 12.1 SPM073FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SPM073FMCF). One
record: SCRN1 (the R SCRN2 record is commented out at DSPF line 13, and the
ROLLUP/ROLLDOWN commands attached to the record are dead). The file-level
PRINT attribute is referenced by no output specification in the staged
program; REF(*LIBL/INVMST) points at an unrelated file (O10).

### 12.2 SPMPAX (organization payer master)

Input, externally described, keyed (chained by the payer number, 8 0).
Chained after the Cmd 02 payer search and on every screen pass (existence
check and display refresh). Referenced fields: SPXNAM (payer name), SPXAR#
(9 0, the linked customer number). Definition Not found (file definition not
staged).

### 12.3 SPMIVHL1 (student invoice view)

Input, externally described, keyed. A keyed view on SPMIVH restricted to
active invoices (select/omit: SIHSTS must equal 'A'; the staged LF key parts
are STNUMB/STTYPE/SCLNUM/SIHCSD). The declaration (RPG line 11) and both
reference blocks (lines 72-83, 116-123) are column-7 comments: the view is
fully dead in the staged program (O8, BR-11). Definition staged
(SPMIVHL1.lf in _SUBPROGRAMS).

### 12.4 MENUCTL (menu control file)

Input, externally described (unkeyed in the F-spec; the staged definition
has no key field), CHAINed on the literal key 1 at start (indicator 99 not
tested). Same-named CTLCTR / CTLSCR fields fill the screen control lines
(O4). Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS).

### 12.5 INVDAT (system date record)

Input, externally described (UC), OPEN/CHAIN(key 1, indicator 99 not
tested)/CLOSE at start. No field of the record is consumed by the staged
program (O5). Not a gate. Definition staged (INVDAT.pf, staged with the
SST930 print module): single-record date control file.

### 12.6 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SPM073CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SPM073', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, silent)
  |
  |  CALL SPM073 (&INNBR)
  v
SPM073 (screen loop)
  |  reads:  SPM073FM (display), MENUCTL (control lines), INVDAT
  |          (open/chain/close, no field consumed), SPMPAX (payer
  |          existence check, payer name, linked customer number)
  |  writes: (none)
  |  calls:  DAT508 (date with century), DAT507 (DMY to YMD, result unused),
  |          SPM064 (payer search, Cmd 02)
  |  on accept: CALL SPM076 (INNUMB, PAYNUM)
  |  on SPM076 return: KEY3 = 'KA' -> end; other -> clear payer fields,
  |          re-display
  v
SPM076 (detail screen, not staged)
      -> studio booking detail viewing:
         Unable to determine from source code
```

## 14. User Interface Analysis

Screen SPM073FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT(CS), MSGLOC(24),
PRINT attribute unused, REF(*LIBL/INVMST) unrelated -- O10). Key mapping
per the staged display file: CF01 (F1), CF02 (F2), CF07 (F7); the staged
program tests KA/KB/KG -- mismatch, BR-15/O16. Green-screen title:
'View Organization StudioBooking Detail'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SPM073' (col 2, white); CTLCTR control line (reverse video, col 18, from MENUCTL); 'Date:' (col 65); SCDATE 8Y0 word-form date with century (col 71, yellow high intensity) |
| 2 | title reverse video (col 18); 'Time:' (col 65); TIME named space (col 71, yellow high intensity) -- never written by the program (O7) |
| 8 | 'Payer Number.:' (col 8); PAYNUM 8Y0 (col 23, EDTCDE(Z), yellow, reverse video + cursor under indicator 21); PAYNAM 40A (col 32, pink) |
| 9 | ECUS# 9Y0 (col 32, EDTCDE(Z), output only; no adjacent label in the staged DSPF) |
| 20 | ERROR 60A message line (col 9, red, high intensity) |
| 21 | CTLSCR control line (col 3, from MENUCTL) |
| 22 | 'Cmd 01 = Return' (col 3); 'Cmd 02 = Payer Search' (col 30); 'Cmd 07 = Accept' (col 66, red) |

Behaviour notes: KEEP and BLINK are set on the screen, so entered values
stay displayed across passes. The ROLLUP(88)/ROLLDOWN(89) commands have no
subfile to act on (R SCRN2 is commented out at line 13) and are dead. The
field lock (indicator 21) is cleared after every EXFMT, so a corrected
re-entry shows no stale lock. Error indicators 22-27 are never used (O15).
The staged display file / program key mismatch (BR-15) means the command
branches are not reachable with the two staged files exactly as they stand.

## 15. Reports

This module produces no report of its own: the display file's PRINT
attribute is unused, and the program contains no printer file and no output
specifications other than the message table block (section 17). The output
of the module is the two-parameter handoff to the detail program SPM076;
what SPM076 shows (the studio booking detail) is Unable to determine from
source code (SPM076 not staged).

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM073CL | Access check (user group 'SCH', minimum level 1, program 'SPM073') | Available (CTLSRC; staged, _SUBPROGRAMS: SGM580.rpg, SGM580FM.dspf) |
| SPM073 | SPM073CL | The screen program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SPM073 | Current system date with century for the screen header | Available (staged with real content in _SUBPROGRAMS: DAT508.rpg) |
| DAT507 | SPM073 | Date format conversion (DMY to YMD at start; result unused) | Available (CTLSRC; staged, _SUBPROGRAMS: DAT507.rpg) |
| SPM064 | SPM073 | Payer search (Cmd 02) | Not found |
| SPM076 | SPM073 | Booking detail screen (accept handoff and return handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM073FM | SPM073 | The selection screen (display file; also declares a PRINT attribute that no staged output specification references, HELP(95) and a REF to the unrelated INVMST file) | Available (SCSRC) -- staged with this module |
| SPMPAX | SPM073 | Organization payer master (payer validation, payer name, linked customer number) | Not found (file definition not staged) |
| SPMIVHL1 | SPM073 | Student invoice view: declared in a column-7 comment, referenced only by commented-out code | Available; file definition staged (SPMIVHL1.lf in _SUBPROGRAMS) |
| MENUCTL | SPM073 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM073 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Available; file definition staged (INVDAT.pf, staged with the SST930 print module) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 153-160; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red on row 20, then SETON the
  payer field lock indicator (21) and GOTO START. The table is 1 x 15 x 60
  but defines texts 01-05 only.
- Message inventory (verbatim, item number in parentheses): 01 "Payer
  Number cannot be blank !"; 02 "Payer Number not exist, please check !"; 03
  "Payer has no Booking to View, please check !" (referenced only by
  commented-out code -- unreachable, BR-11); 04 " This is not Organization
  Customer, please check !" (never referenced -- dead, BR-12); 05 " This
  customer has record in StudioBooking, key in by Payer!" (never referenced
  -- dead, BR-12). Items 04 and 05 carry a leading space in the staged table
  text.
- No messages are written to any message queue; there are no informational
  or success messages -- a successful accept simply moves to the detail
  screen.
- Utility-supplied text: none -- every message on this screen comes from the
  local E-table; SGM580's rejection presentation is its own (not staged
  here).
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; the INVDAT chain does the same; there is no file-status or
  program-status handling anywhere in the RPG.
- Controller: no MONMSG and no return-code check around SGM580 or SPM073; a
  failed access check ends the run silently.
- Recovery: no data is written, so no recovery is required; every error path
  re-displays the screen with the input preserved.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SPM073' -- its own name, so there is no cross-naming quirk like the
SWS556/SGM664 pattern seen in some sibling modules. Failure = silent end.
The signed-in user id is retrieved with RTVUSRPRF immediately before the
check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in
the user's interactive job.

Layer 2 (data scope): none beyond the payer existence check -- the module
performs no school-level or record-level authorization of its own; the
school number returned by SGM580 is not used. Any valid payer can be viewed
by any user who passes the entry check.

Layer 3 (view step): no password, ticket, or re-check in the staged source;
the detail program SPM076 is not staged, and its internal checks are Unable
to determine from source code.

Read-only guarantee (BR-13): the module cannot alter any record, so the
blast radius of a mis-authorized user is limited to viewing. Access is
otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S701"] --> CLP["SPM073CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SPM073 interactive RPG"]
    RPG --> DAT508["DAT508 date with century"]
    RPG --> DAT507["DAT507 date conversion, result unused"]
    RPG --> SPM064["SPM064 payer search, not staged"]
    RPG --> SPM076["SPM076 booking detail screen, not staged"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SPM073CL CL wrapper"]
    CL --> R["SPM073 interactive RPG"]
    CL --> U1["SGM580 access check"]
    R --> F1["SPM073FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["INVDAT date record, unused read"]
    R --> F4["SPMPAX organization payer master"]
    R --> F5["SPMIVHL1 student invoice view, dead code only"]
    R --> U2["Date helpers: DAT508, DAT507"]
    R --> U3["SPM064 payer search, not staged"]
    R --> U4["SPM076 detail screen, not staged"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM073FM) with three printed
  commands (Cmd 01 Return, Cmd 02 Payer Search, Cmd 07 Accept) and no
  subfile.
- Application logic: a single validated screen loop (SPM073) that turns user
  input into an accepted view request (the two-parameter handoff); all data
  access is read-only existence checking and display enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580) and passes the
  internal user number to the screen program. All of it runs in the user's
  interactive job.
- Detail: the booking viewing itself happens in SPM076 (not staged):
  Unable to determine from source code.
- Lookup services: shared date utilities for the header; MENUCTL for the
  screen control lines; SPM064 for the payer search.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.6 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop (160 staged lines, 66
  column-7 '*' comments, 0 column-7 '-' lines), four active file references,
  one key list (used only by commented-out code) and four utility/program
  calls. Complexity is low; the densest logic is the per-pass validation
  block (lines 87-125).
- The CL wrapper is the minimal Yamaha gate pattern (RTVUSRPRF, SGM580, IF
  cancel, CALL, ENDPGM) with no work-file or batch machinery.

### 23.2 Notable Patterns and Defects

- O1 (descriptions vs menu name): the RPG header description is "View
  Organization Studio Booking Detail" and the display-file title is "View
  Organization StudioBooking Detail" ("StudioBooking" as one word, DSPF
  lines 29-30); the menu name and this document's title are "View
  Organization Booking Detail". Three renderings of one name; the Business
  View standard keeps the menu name as the title.
- O2 (unused CLP variables): &FLAG, &INCNTR, &NAME and &CMD are declared and
  never used; the SGM580 outputs &USRLVL, &STRNUM and &SPELVL are returned
  but never read; the "Business Table" comment block (lines 25-27) has no
  code under it.
- O3 (SDS fields unused): the QPROG/QPARMS/QUSER SDS fields (lines 15-19;
  QUSER 254-263) are defined and never referenced; the user identity flows
  from the entry parameter INNUMB.
- O4 (MENUCTL chain populates the screen control lines): MENUCTL is CHAINed
  under the literal key 1 with failure indicator 99 (not tested) at start;
  same-named CTLCTR / CTLSCR fields merge into the display file's control
  lines (rows 1 and 21). The F-spec declares the file without a key and the
  staged definition has no key field; the chain key structure is Unable to
  determine from source code.
- O5 (dead INVDAT read + dead date): INVDAT is OPENed, CHAINed (key 1,
  indicator 99 not tested) and CLOSEd with no field consumed; the DAT507
  conversion result (OTDATE copied to CURDTE, line 40) is never referenced
  again (BR-03).
- O6 (undeclared program fields): TTIME (line 33), STYPE (line 42), KEY3
  (lines 56, 134, 143), INDATE/OTDATE (lines 36-40) and CURDTE (line 40)
  are used without any D-spec in the staged member; they are not fields of
  any staged file definition: Unable to determine from source code.
- O7 (Time area never filled): the display file's row-2 time area is the
  named space TIME (DSPF line 35). The TIME operation (line 33) writes to
  TTIME (O6), not to a screen field named TIME, so the area displays blank
  on every pass. Cosmetic defect; as-coded.
- O8 (disabled open-booking check + dead key list): the two "Check any O/S"
  blocks (lines 72-83, 116-123) are fully column-7 commented out; message 03
  can never fire and the module never checks whether the payer has anything
  to view (BR-11). The SPMIVHL1 declaration (line 11) is itself a comment;
  the RTRKEY KLIST (lines 44-46: PAYNUM + STYPE) and the student-type
  constant '0' (line 42) exist only for the disabled chains. The
  commented-out factor line SURNAM ANDEQ *BLANK (line 88) was the former
  payer-name blank test. Twin-family residue: the same blocks appear in the
  sibling studio booking programs (S702 print twin).
- O9 (dead 'TA' branch): the KEY3 = 'TA' test (lines 143-146) follows the
  ENDIF of the 'KA' test, whose both arms GOTO, so it is never executed; as
  coded, every non-'KA' return from SPM076 clears the fields and re-displays.
- O10 (unrelated display-file reference + dead commands): the DSPF declares
  REF(*LIBL/INVMST) (an invoice master, unrelated to this module), HELP(95
  'help text') and the file-level PRINT attribute, none of which is used;
  ROLLUP(88) and ROLLDOWN(89) have no subfile to act on (R SCRN2 is
  commented out at line 13).
- O11 (validations run on every keypress): the accept-key test (NKG at line
  125) sits after all validations; only the KA (cancel) branch precedes
  them. A plain Enter on an invalid screen therefore raises errors even
  though the user did not request acceptance.
- O12 (message table holds 5 slots, 2 are live): the E-table ERR (1 x 15 x
  60, line 13) defines items 01-05; active code references only ERR,1 and
  ERR,2; ERR,3 only in commented-out code (O8); ERR,04 and ERR,05 are never
  referenced (dead messages, BR-12). Items 04/05 carry a leading space in
  the staged table text.
- O13 (staged-file marker bytes): 22 non-ASCII bytes in SPM073.RPG (invalid
  high bytes in the sequence-number area -- column 2 on 14 lines, column 5
  on 8 lines) are legacy SEU change marks. Per the fixed-format rule they
  do not make any line a comment: column 7 governs (160 lines, 66 col-7 '*'
  comments, 0 col-7 '-' lines). This document does not reproduce them.
- O14 (unreachable second blank-payer guard): the ELSE branch of the IFNE 0
  test (lines 109-113) repeats ERR,1 + lock 21 + GOTO START; it is
  unreachable because the IFEQ 0 test (lines 87-92) already redirected on
  zero. Documented as found (BR-07).
- O15 (indicator hygiene): MOVEA '0000000' *IN,21 clears indicators 21-27
  after every EXFMT; 22-27 are never used. Indicator 21 is the only active
  lock (payer field, DSPATR(RI) + DSPATR(PC)).
- O16 (staged display file / program key mismatch -- BR-15, principal
  anomaly): the staged DSPF's CF01/CF02/CF07 set indicators 1/2/7; the
  program tests KA/KB/KG (indicators 11/12/17). With the two staged files
  exactly as they stand, none of the three commands can ever be recognised,
  and the program's not-Accept guard (NKG) re-displays the screen on every
  pass. The live display file in the production library may differ; Unable
  to determine from source code.

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SPM073CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SPM073 | SPM073CL | Interactive screen program (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SPM073CL | Program access check ('SCH', minimum level 1, 'SPM073') | Available (CTLSRC; staged, _SUBPROGRAMS: SGM580.rpg, SGM580FM.dspf) |
| DAT508 | SPM073 | Screen date with century | Available (staged with real content in _SUBPROGRAMS: DAT508.rpg) |
| DAT507 | SPM073 | Date format conversion (result unused) | Available (CTLSRC; staged, _SUBPROGRAMS: DAT507.rpg) |
| SPM064 | SPM073 | Payer selection (Cmd 02) | Not found |
| SPM076 | SPM073 | Booking detail screen (accept handoff) | Not found |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM073FM | SPM073 | Selection screen (display file) | Available (SCSRC) -- staged with this module |
| SPMPAX | SPM073 | Organization payer master (payer validation, linked customer number) | Not found (definition not staged) |
| SPMIVHL1 | SPM073 | Student invoice view (declaration + references commented out) | Available; definition staged (SPMIVHL1.lf in _SUBPROGRAMS) |
| MENUCTL | SPM073 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM073 | System date record (unused read) | Available; definition staged (INVDAT.pf, staged with the SST930 print module) |

### A.3 Not-found summary

SPM076 (the booking detail screen -- the next half of this module's flow),
SPM064 (the payer search) and the file definition SPMPAX are not staged.
Everything else this module calls or reads is staged with real content or a
staged definition (SGM580, DAT507, DAT508 and MENUCTL.pf in _SUBPROGRAMS;
SPMIVHL1.lf in _SUBPROGRAMS; INVDAT.pf staged with the SST930 module).

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced
in the staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SPM073CL.CLP | CL | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073CL.CLP |
| SPM073.RPG | RPG | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073.RPG |
| SPM073FM.DSPF | DSPF | 01_SOURCE_FILE\SPM073CL_View_Organization_Booking_Detail\SPM073FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 160 lines, 66 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SPM073CL | Outbound call | Program access check ('SCH', minimum level 1, 'SPM073') |
| SPM073 | SPM073CL | Outbound call | Interactive screen program (this module); receives the internal user number |
| DAT508 | SPM073 | Outbound call | Screen date with century |
| DAT507 | SPM073 | Outbound call | Date format conversion (DMY to YMD); the result is never used |
| SPM064 | SPM073 | Outbound call | Payer selection (Cmd 02). Program Not found in staging |
| SPM076 | SPM073 | Outbound call | Booking detail screen; receives the internal user number and the payer number, and returns control. Program Not found in staging |

No SBMJOB and no MSGJOBQ in this module: the screen and the handoff run
synchronously in the user's interactive job.

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SPM073FM | SPM073 | EXFMT SCRN1 (single record) |
| MENUCTL | SPM073 | CHAIN (key 1) at start |
| INVDAT | SPM073 | OPEN / CHAIN (key 1) / CLOSE at start |
| SPMPAX | SPM073 | CHAIN (payer number) after Cmd 02 and on every pass |
| SPMIVHL1 | SPM073 | declared only in a column-7 comment; referenced only by commented-out lines -- no active I/O |

Total CALL statements traced: 2 in SPM073CL (SGM580, SPM073) and 4 in
SPM073 (DAT508, DAT507, SPM064, SPM076), all synchronous; no asynchronous
job submission.
