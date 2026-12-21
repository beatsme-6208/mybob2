# SPM990 -- Organization Studio Booking Entry

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S700 |
| Menu name | Organization Studio Booking Entry |
| Entry program (CLP) | SPM990CL |
| Interactive program | SPM990 |
| Display file | SPM990FM |
| Batch job program | none -- no job is submitted; the entry screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Source staged folder | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry |
| Document date | 2026-12-21 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12.10 |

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

This module implements the "Organization Studio Booking Entry" menu option
(S700): an authorized school user books a studio for an organization
customer. The booking is keyed in either by payer number (an organization
that has booked a studio before; the payer record carries the organization's
customer number) or by customer number (a first-time booking organization;
the customer must be of the organization type and must not already have a
studio booking record). Both numbers can be found with search commands
(Cmd 02 payer search via SPM064, Cmd 03 customer search via ARR830). On
accept, the resolved organization is handed to the studio booking detail
screen (program SPM999), where the booking itself is created.

On the screen (SPM990) the user:

- sees the current date with century (and a time area that is never filled);
- sees the school/store defaulted to the user's default school, and can
  change it;
- keys in the payer number (the payer name is filled from the organization
  payer master) or the customer number (the customer name is filled from the
  common customer file);
- reads the on-screen notes about the monthly billing and the debit note
  that must be printed and sent to the organization from the first day of
  the following month;
- accepts with Cmd 07 (handoff to SPM999) or cancels with Cmd 01.

The CL wrapper (SPM990CL) first retrieves the signed-in user (RTVUSRPRF) and
performs the program access check via SGM580 with user group 'SCH', minimum
access level 1 and PRGNM = 'SPM990' -- the program's own name; there is no
cross-naming quirk in this CLP. On a cancel code other than 'OK' it ends
silently without showing any screen. The access check's internal user number
(&INNBR) is passed to the screen program, where it drives the default-school
resolution and the per-school authorization on every pass. The screen and
the handoff to SPM999 all run in the user's interactive job: there is no
SBMJOB and no MSGJOBQ anywhere in the staged controller -- this module does
not submit a batch job.

The module writes no master data file: the staged source contains no UPDATE,
INSERT or DELETE. The studio booking records themselves are created by
SPM999, whose source is not staged: everything that actually creates the
booking is Unable to determine from source code. SPM064 (payer search) is
also not staged: its search screen is Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SPM990CL.CLP | 31 | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990CL.CLP |
| SPM990.RPG | 281 | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990.RPG |
| SPM990FM.DSPF | 103 | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990FM.DSPF |

The next-screen program SPM999 and the payer search SPM064: Not found (no
staged source anywhere in 01_SOURCE_FILE). The customer search ARR830 and
the shared utilities DAT508, DAT507 and SGM580 are staged with real content
in _SUBPROGRAMS.

Staged-file byte note: the staged SPM990.RPG contains 30 non-ASCII bytes
(invalid high bytes in the sequence-number area -- column 2 on 19 lines and
column 5 on 11 lines -- legacy SEU change markers, so they are not comment
markers; ground truth verified: 281 lines, 66 column-7 '*' comment lines, 0
column-7 '-' lines). Those bytes are not reproduced in this document; they
are the only deviation from the raw staged bytes. The staged CLP and DSPF
are byte-clean ASCII.

### 1.2 Scope

In scope: the CL wrapper, the interactive entry program, the display file,
the validation logic, and the handoff to SPM999, all as traceable from the
staged source. Out of scope (marked "Unable to determine from source code"
where relevant): the studio booking detail program SPM999 (screens, checks,
files written), the payer search program SPM064, SGM580's on-screen failure
presentation, and the internal layouts of the unstaged files SPMPAX,
SPMPAXL1/PAXL1 and INVDAT.

## 2. Program Overview

### 2.1 SPM990CL.CLP (CL wrapper, 31 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the entry program with the access check's internal user number; end on access failure |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL, &PRGNM='SPM990', &CANCOD, &STRNUM, &SPELVL); ends if &CANCOD not 'OK'. &PRGNM carries the program's own name -- no cross-naming quirk |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, IF/GOTO, CALL SPM990 PARM(&INNBR) |

Declared variables: &FLAG (char 1), &INCNTR (dec 8, value 0), &MINLVL (1 0,
value 1), &NAME (char 30), &INNBR (5 0, value 0), &CMD (char 1), &STRNUM
(3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SPM990'),
&USRLVL (1 0), &CANCOD (char 2). Of these, &FLAG, &INCNTR, &NAME, &CMD and
&STRNUM are never used (observation O2).

Flow (all in the user's interactive job; no SBMJOB, no MSGJOBQ): retrieve
the signed-in user (RTVUSRPRF RTNUSRPRF(&ASUSR)); CALL PGM(SGM580)
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL);
IF &CANCOD *NE 'OK' GOTO CMDLBL(END); otherwise CALL PGM(SPM990) PARM(&INNBR);
the END label: ENDPGM.

There is no MONMSG and no result check around the access call beyond the
cancel code.

### 2.2 SPM990.RPG (interactive program, OPM RPG, 281 lines)

| Attribute | Value |
|---|---|
| Header | Program Name SPM990; Written By TEECH; Written On 25 Apr 2011; Description "Studio Booking Payment Screen" (differs from the menu name -- O1) |
| Type | OPM RPG (fixed format); 281 lines, 66 column-7 '*' comment lines (two of them the commented-out former payer-master lookup, lines 167-168), 0 column-7 '-' lines; invalid high bytes in the sequence-number area of 30 lines are legacy change markers, not comment markers |
| Files | SPM990FMCF (E WORKSTN), MENUCTL (I E, unkeyed), INVDAT (I E UC), TBLSTR (I E K), '*PMPAY' (I E K; the staged spelling of SPMPAY -- O13), SPMPAX (I E K), SPMPAXL1 (I E K) with the KRENAME alias PAXL1 related to the SPMPAX name (line 14), CUSINF (I E K), SCHUAL (I E K) |
| Arrays/structures | E table ERR (1 x 15 x 60) of screen messages, referenced ERR,1..ERR,08 via comma notation; SDS QUSER (254-263, the job user id; never referenced -- O3) |
| Entry parameters | INNUMB (5 0, the internal user number from SGM580) -- matching the CL wrapper |
| Calls | DAT508, DAT507, SPM064, ARR830, SPM999 |

Processing outline (all references to source lines of SPM990.RPG):

1. Lines 26-27: *ENTRY PLIST with PARM INNUMB (5 0).
2. Line 29: CHAIN MENUCTL on the literal key 1 (indicator 99 never tested;
   the file is declared without a key specification) -- the menu control
   record read once at start; not a gate (O4).
3. Lines 31-33: OPEN/CHAIN(key 1, indicator 99 never tested)/CLOSE INVDAT --
   the system date record; no field of it is consumed (O5).
4. Lines 36-38: CALL 'DAT508' returns the current date with century into
   SCDATE (the screen's Date field); the TIME statement fills TTIME (6 0) --
   a program field with no D-spec in the staged member (O6) and no
   display-file counterpart, so the screen's Time area is never filled (O7).
5. Lines 40-45: CALL 'DAT507' converts SCDATE (DMY) to YMD into OTDATE and
   copies it to CURDTE (8 0) -- a second program field with no D-spec in the
   staged member (O6); CURDTE is never referenced again (dead computation,
   O5).
6. Line 47: SETOF 10 (indicators 10-19 cleared); no later logic tests them
   (O5).
7. Lines 51-54: TAG01: blank SCHNAM, SCHDES and CUSNAM (initialization only;
   the tag is never the target of a GOTO).
8. Lines 56-58: KLIST ACCKEY (INNUMB, STR#) -- the per-school authorization
   key.
9. Line 60: EXSR DEFSCH: SETLL/READE SCHUAL by the internal user number; the
   first row flagged as default (SCHDFS = 'Y') sets STR# = STRNUM and GOTO
   GETOUT (lines 252-263); the BEGSR then chains TBLSTR by STR# with the
   result untested (line 267).
10. Lines 62-70: CHAIN TBLSTR by STR#: on a hit fill SCHNAM = STSHRT and
    SCHDES = STRNAM; on a miss blank both.
11. Lines 72-75: START tag; EXFMT SCRN1; MOVEA '0000000' *IN,21 clears
    indicators 21-27; blank the error line.
12. Lines 77-80: Cmd 01 (key KA): KEY3 = 'KA', GOTO END (cancel).
13. Lines 84-95: Cmd 02 (key KB, Payer Search): CALL 'SPM064' PARM PAYNUM
    (8 0); CHAIN SPMPAX by PAYNUM; on a hit blank and fill PAYNAM from
    SPXNAM; GOTO START.
14. Lines 99-108: Cmd 03 (key KC, Customer Srch): zero CUS#; CALL 'ARR830'
    PARM QPSSNM (9 0), 'N' (allow not found), 0 (output, 8 0); if QPSSNM is
    zero GOTO START, otherwise CUS# = QPSSNM and the pass continues to the
    validations.
15. Lines 111-132: school validation on every pass: CHAIN TBLSTR by STR#
    (miss: blank the names, ERR,07 "School not valid, please check !", lock
    21); on a hit fill the names, then CHAIN SCHUAL by ACCKEY (miss: ERR,08
    "You're not authorised for transactions for SCHOOL specify!", lock 21).
16. Lines 134-146: the mutual-exclusion tests: both zero -> ERR,1 + locks 22
    and 23; both non-zero -> ERR,6 + locks 22 and 23.
17. Lines 148-162: payer path, first chain: if PAYNUM non-zero, blank
    PAYNAM, CHAIN SPMPAX (miss: blank PAYNAM, ERR,2 "Payer Number not exist,
    please check !", lock 22; hit: blank and fill PAYNAM from SPXNAM).
18. Lines 166-183: payer path, second chain: if PAYNUM non-zero, CHAIN
    SPMPAX again (miss: ERR,04 "This is not Organization Customer, please
    check !", lock 22 -- unreachable as staged because the first chain
    already proved the payer exists, O8; hit: blank and fill PAYNAM from
    SPXNAM, and ECUS# = SPXAR#, the linked organization customer number).
    The former payer-master lookup (CHAIN of the '*PMPAY' file, lines
    167-168) and its end marker (line 181) are commented out; line 182 is an
    orphaned factor line under indicator 88, the display file's roll-up
    indicator, which is never set (O8).
19. Lines 185-208: customer path: if CUS# non-zero, CHAIN CUSINF (miss:
    ERR,3 " Customer is not VALID, please check !", lock 23; hit: blank and
    fill CUSNAM from CUNAME; CUTOUR <> '5': ERR,4 "This is not Organization
    Customer, please check !", lock 23); then CHAIN PAXL1 by CUS# (a hit:
    ERR,5 " This customer has record in StudioBooking, key in by Payer!",
    lock 23 -- the customer already has a studio booking record).
20. Line 210: NKG (Cmd 07 not pressed) -> GOTO START (re-display).
21. Lines 214-227: the accept handoff: if CUS# is zero, CUS# = ECUS# (the
    payer's linked customer number); otherwise PAYNAM = CUSNAM; CALL 'SPM999'
    with CUS#, INNUMB, CUSNAM, SCHNAM, STR#, PAYNUM, PAYNAM, KEY3.
22. Lines 229-238: after SPM999 returns: KEY3 = 'KA' -> GOTO END; otherwise
    zero PAYNUM, blank PAYNAM, zero CUS#, blank CUSNAM, zero ECUS#, GOTO
    START (repeat).
23. Lines 240-243: KEY3 = 'TA' -> GOTO START: unreachable dead code after
    the ENDIF above (O9).
24. Lines 245-247: END tag: SETON LR, RETRN.
25. Lines 270-281: the message table block (the 'O* T A B L E S' banner and
    the '**' line are the structural markers of the E-table section, not
    commented-out code) holding the eight message strings listed in section
    17.

### 2.3 SPM990FM.DSPF (display file, 103 lines)

One record in a 24x80 file (DSPSIZ(24 80 *DS3), CHGINPDFT(CS), MSGLOC(24),
file-level PRINT attribute unused by any output specification, HELP(95),
REF(*LIBL/INVMST) -- a reference to an unrelated file, O10):

- SCRN1: CF01, CF02, CF03, CF07, ROLLUP(88), ROLLDOWN(89) (both dead: no
  subfile exists -- the SCRN2 record is commented out at DSPF lines 12-13),
  KEEP, BLINK. 'SPM990' (1,2); the CTLCTR control line (1,18, reverse video,
  40A, filled from MENUCTL by name); 'Date:' (1,65) and SCDATE (1,71, 8Y0
  dd/mm/yyyy, yellow high intensity); the reverse-video title "Organization
  Studio Booking Entry" (2,18); 'Time:' (2,65) and the TIME named space
  (2,71, yellow high intensity, never filled -- O7); 'School / Store#.:'
  (4,2) with STR# (3Y0, B, 4,20, EDTCDE(Z), cyan, lock 21) and SCHNAM (8A,
  O, 4,24); SCHDES (40A, O, 5,23, pink); 'If Organization Booked Studio
  Before, Retrieve Record By Payer Number:' (7,2, underline, green);
  'Payer Number....:' (8,2) with PAYNUM (8Y0, B, 8,20, EDTCDE(Z), yellow,
  lock 22) and PAYNAM (40A, O, 8,29, pink); 'CustomerNumber..:' (9,2, blue)
  with ECUS# (9Y0, O, 9,20, EDTCDE(Z)); 'For First Time Booking
  Organization:' (11,2, underline, green); 'Customer Number.:' (12,2) with
  CUS# (9Y0, B, 12,20, EDTCDE(Z), lock 23) and CUSNAM (40A, O, 12,30);
  'Notes:' (15,2, high intensity reverse video, green) and the billing notes
  at rows 16-19 (yellow: billing is on monthly basis; print the DEBIT NOTE
  and send it to the organization from the 1st day of the following month;
  proceed to cashiering with the DEBIT NOTE#; payment modes CASH, NETS,
  CHEQUE); ERROR (60A, O, 20,9, red, high intensity); the CTLSCR control
  line (21,3, 78A, filled from MENUCTL by name); 'Cmd 01 = Return' (22,3),
  'Cmd 02 = Payer Search' (22,30), 'Cmd 03 = Customer Srch' (22,59);
  'Cmd 07 = Accept' (23,66, red).

Command functions: CF01 (F1 = Cmd 01 Return, *INKA), CF02 (F2 = Cmd 02 Payer
Search, *INKB), CF03 (F3 = Cmd 03 Customer Srch, *INKC), CF07 (F7 = Cmd 07
Accept, *INK). Indicator usage: 21 (school lock), 22 (payer lock), 23
(customer lock), 88 (roll-up, never set), 89 (roll-back, never set).

## 3. Functional Specification

| Item | Value |
|---|---|
| Module function | Key in an organization studio booking by payer number (booked before) or by customer number (first-time organization) and hand the resolved organization to the studio booking detail screen |
| Trigger | Menu option "Organization Studio Booking Entry" (S700) |
| Entry | SPM990CL (authenticates via SGM580 and calls SPM990 with the internal user number) |
| Inputs | School/store number (3-digit, defaulted to the user's default school), payer number (8-digit, optional, via Cmd 02), customer number (9-digit, optional, via Cmd 03) -- exactly one of payer/customer |
| Outputs | On accept: the eight-parameter handoff to SPM999 (customer number, internal user number, customer name, school short name, school/store number, payer number, payer name, return key); no spooled report |
| Files written | none |
| Files read | TBLSTR, SCHUAL, SPMPAX (chained twice on the payer path), SPMPAXL1/PAXL1, CUSINF, MENUCTL, INVDAT (+ SPMPAY declared but referenced only by commented-out code) |
| Programs called | SGM580, SPM990 (controller); DAT508, DAT507, SPM064, ARR830, SPM999 (screen) |
| Batch job | No -- no SBMJOB and no MSGJOBQ in the staged controller; the screen and the handoff run synchronously in the user's interactive job |

Feature list:

1. Access-gated single entry screen (BR-001).
2. All work in-job, no batch job (BR-002).
3. Date, time and default school pre-loaded at open (BR-003).
4. School existence and per-school authorization on every pass (BR-004).
5. Exactly one of payer number or customer number (BR-005).
6. Cmd 02 payer search via SPM064 (BR-006).
7. Payer existence and linked customer number from the organization payer
   master (BR-007).
8. Customer existence, organization type and no-existing-booking checks
   (BR-008).
9. Cmd 03 customer search via ARR830 (BR-009).
10. Accept hands the resolved organization to SPM999 (BR-010).
11. The detail screen's return key decides between repeat and end (BR-011).
12. Cmd 01 cancels the module at any time (BR-012).
13. Read-only with respect to all master files (BR-013).

## 4. Logical Application Structure

Two-layer structure plus the unstaged next screen:

1. Controller layer -- SPM990CL: authentication (SGM580) and launch of the
   screen program with the internal user number; end on access failure.
2. Presentation/validation layer -- SPM990 + SPM990FM: one screen; all data
   reads are existence/authorization checks and display enrichment; no
   master-file writes.
3. Detail layer -- SPM999 (not staged): the studio booking detail screen;
   receives the resolved organization and creates the booking. Unable to
   determine from source code.

| Component | Kind | Responsibility |
|---|---|---|
| SPM990CL | CL | Gate, launch |
| SPM990 | OPM RPG | Screen loop, school/payer/customer validation, search calls, accept handoff, repeat/end handling |
| SPM990FM | DSPF | Screen layout, CF01/CF02/CF03/CF07, field locks 21-23 |
| SPM999 | detail screen | Creates the studio booking (not staged) |
| Shared utilities | CL/RPG | SGM580 auth; DAT508/DAT507 dates; SPM064 payer search (not staged); ARR830 customer search |

## 5. Process Flow

### 5.1 Numbered Flow

1. Menu invokes SPM990CL.
2. RTVUSRPRF + SGM580 ('SCH', level 1, 'SPM990'); a non-OK cancel ends the
   run silently.
3. CALL SPM990 with the internal user number: MENUCTL control read; INVDAT
   open/chain/close; DAT508/DAT507 date setup; the default school resolved
   from the user's school access rows; the school name looked up in the
   store table.
4. EXFMT SCRN1; the user optionally presses Cmd 02 (payer search, via
   SPM064) or Cmd 03 (customer search, via ARR830) and/or edits the
   school/store.
5. Every keypress: KA cancels first; otherwise the school,
   mutual-exclusion and payer/customer validations run in source order; on
   failure the message shows, the field(s) lock, the screen re-displays.
6. Cmd 07 (F7) after a clean pass: the handoff parameters are resolved
   (payer path: customer number from the payer's link; customer path: payer
   name from the customer name) and SPM999 is called with the eight
   parameters.
7. When SPM999 returns: a 'KA' return key ends the module; any other return
   clears the payer and customer fields and re-displays the first screen for
   the next booking.
8. Cmd 01 (F1) at any point ends the module without calling SPM999.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu S700: Organization Studio Booking Entry"] --> B["Controller SPM990CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM990"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no booking"]
    D -- "yes" --> F["Screen SPM990: date shown, default school pre-loaded"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search or Cmd 03 Customer Search"]
    I --> J["Validate school, payer, customer on every pass"]
    J -- "validation fails" --> K["Error message shown, affected field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM999 detail screen with the resolved parameters"]
    L --> M{"SPM999 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer and customer fields, re-display first screen"]
    N --> F
```

## 6. Decision Logic

Key conditional decisions, in execution order:

| Decision | Condition | True path | False path |
|---|---|---|---|
| Access granted | &CANCOD = 'OK' from SGM580 | run screen | end silently (END) |
| Default school found | a SCHUAL row with SCHDFS = 'Y' | STR# set from the row | STR# stays zero, manual entry forced |
| School exists | TBLSTR chain hit | names filled | ERR,07 + lock 21, re-display |
| User authorized for school | SCHUAL chain by (user, school) hit | continue | ERR,08 + lock 21, re-display |
| Payer or customer entered | not both zero | continue | ERR,1 + locks 22 and 23, re-display |
| Not both entered | not both non-zero | continue | ERR,6 + locks 22 and 23, re-display |
| Payer exists | SPMPAX chain hit | name filled | ERR,2 + lock 22, re-display |
| Payer is organization | second SPMPAX chain hit (unreachable as staged) | linked customer taken | ERR,04 + lock 22, re-display |
| Customer exists | CUSINF chain hit | name filled | ERR,3 + lock 23, re-display |
| Customer is organization type | CUTOUR = '5' | continue | ERR,4 + lock 23, re-display |
| No existing studio booking | PAXL1 chain miss | continue | ERR,5 + lock 23, re-display |
| Accepted | indicator KG (F7) set | resolve handoff, CALL SPM999 | re-display (START) |
| Detail screen outcome | return key 'KA' | end module | clear fields, re-display |

The validations run on every keypress, before the accept-key test; only the
KA (cancel) branch precedes them.

## 7. State Transitions

The module is a single-screen entry loop with a synchronous handoff; its
state model:

| State | Trigger | Next state |
|---|---|---|
| ENTRY | menu invocation | AUTH |
| AUTH | SGM580 cancel not OK | END (silent) |
| AUTH | SGM580 OK | SCREEN (defaults computed first) |
| SCREEN (awaiting input) | key KA (Cmd 01) | END (KEY3 = 'KA') |
| SCREEN | key KB (Cmd 02) | PAYER_SEARCH (SPM064) then SCREEN |
| SCREEN | key KC (Cmd 03) | CUSTOMER_SEARCH (ARR830) then SCREEN |
| SCREEN | any other key | VALIDATING |
| VALIDATING | validation error | SCREEN (message + field locks) |
| VALIDATING | valid, key KG (Cmd 07) | HANDOFF (parameters resolved) |
| VALIDATING | valid, other key | SCREEN |
| HANDOFF | SPM999 returns 'KA' | END |
| HANDOFF | SPM999 returns other | SCREEN (fields cleared) |
| PAYER_SEARCH | SPM064 returns | SCREEN (payer name filled on a hit) |
| CUSTOMER_SEARCH | ARR830 returns zero | SCREEN (field stays blank) |
| CUSTOMER_SEARCH | ARR830 returns a number | VALIDATING (customer field set) |

No persistent state is kept between runs: no master file is written and the
screen is fully re-displayed on every pass.

## 8. Business Rules

# Organization Studio Booking Entry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Organization Studio Booking Entry
module (menu S700: controller program SPM990CL, interactive program SPM990,
display file SPM990FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module is the entry screen for booking a studio for an organization
(customer) booking. An authorized school user opens the screen with their
default school pre-loaded, then keys in the booking either by payer number
(for an organization that has booked a studio before) or by customer number
(for a first-time booking organization). Both values can be looked up with
search commands. After the entry is validated, Accept hands the resolved
organization to the studio booking detail screen (program SPM999), which is
where the booking itself is created. SPM999 and the two search programs are
not staged, so their screens and checks are documented only as far as the
call wiring in the staged source proves.

Source basis: staged members SPM990CL.CLP (31 lines), SPM990.RPG (281 lines),
SPM990FM.DSPF (103 lines) in
01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers that are stored as invalid high bytes in the
staged copy (column 2 on 19 lines, column 5 on 11 lines; each renders as a
replacement character). Those markers are not comment
markers; a line is a comment only when column 7 is '*'. Ground truth
verified for SPM990.RPG: 281 lines, 66 comment lines (column 7 = '*'), 0
commented-out code lines (column 7 = '-'); two lines of the former payer
master lookup are marked '*' (see Known Gaps and BR-007).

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

The Organization Studio Booking Entry menu option is the front door of the
organization studio booking process. Organizations (corporate customers)
that book a studio are billed monthly; the screen carries on-screen notes
explaining that the debit note must be printed and sent to the organization
from the first day of the following month, and that payment is made at the
cashier against the debit note number (payment modes: cash, NETS, cheque).

The user is presented with a single entry screen. The current date and time
are shown. The school/store is defaulted to the user's default school (from
the user's school access records) and can be changed. The booking is then
keyed in exactly one of two ways:

- Payer Number (optionally found via the Cmd 02 payer search) -- used when
  the organization has booked a studio before; the payer record carries the
  organization's customer number; or
- Customer Number (optionally found via the Cmd 03 customer search) -- used
  for a first-time booking organization; the customer must be an
  organization customer and must not already have a studio booking record.

| Program | Type | Purpose |
|---|---|---|
| SPM990CL | CL controller | access check (SGM580); pass the user's internal number to the screen program and run it; end on access failure |
| SPM990 | Interactive RPG | one entry screen: default and validate school/store, payer and customer; on accept call the studio booking detail screen SPM999 and handle its return (repeat or end) |
| SPM990FM | Display file | the entry screen (title "Organization Studio Booking Entry"); legends Cmd 01 = Return, Cmd 02 = Payer Search, Cmd 03 = Customer Srch, Cmd 07 = Accept; the on-screen booking notes |
| SPM999 | Studio booking detail screen (called by SPM990) | the next screen where the studio booking itself is entered. Source not staged: behaviour is Unable to determine from source code |
| SPM064 | Payer search (called on Cmd 02) | returns a payer number into the screen. Source not staged: the search screen is Unable to determine from source code |
| ARR830 | Customer alpha index search (called on Cmd 03) | returns a customer number into the screen. Source staged in _SUBPROGRAMS; the search screen itself is not this module's screen |

The module performs no update to any master file: it is a select-and-hand
off module. The staged screen program is read-only with respect to all
master files; the booking records themselves are created by SPM999 (not
staged).

## 2. How to Access This Module

This module is offered as menu option "Organization Studio Booking Entry"
(S No 700) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SPM990'); a user who fails the check never sees the
screen. All subsequent work -- the entry screen and the studio booking
detail screen -- runs in the same interactive job: no batch job is
submitted and no job-queue announcement is made.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 700) | (option number not confirmed from source) | SPM990CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM990-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Organization Studio Booking Entry Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose the School or Store | P0 | BR-004 |
| US-003 | Key In the Booking by Payer Number | P0 | BR-005, BR-006, BR-007 |
| US-004 | Key In the Booking by Customer Number (First-Time Organization) | P0 | BR-005, BR-008, BR-009 |
| US-005 | See Clear Validation Feedback | P0 | BR-004 to BR-008 |
| US-006 | Accept and Proceed to the Studio Booking Detail Screen | P0 | BR-010 |
| US-007 | Enter Another Booking or Return | P0 | BR-011, BR-012 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SPM990'. If the check does not return OK, the controller ends
immediately: no screen, no booking, and no message raised by the controller
itself (the failure presentation is the shared check program's own). The
program name passed to the check matches this module's own program name --
no cross-naming quirk. The access check's internal user number is then
passed to the screen program, where it is used for the default-school and
per-school authorization checks (BR-003, BR-004).

Source: SPM990CL.CLP -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SPM990'; IF &CANCOD *NE 'OK' THEN GOTO END; CALL
PGM(SPM990) PARM(&INNBR).

### BR-002: All work runs in the user's interactive job (no batch job)

This controller never submits a job: the entry screen and the studio
booking detail screen all run in the user's own job. There is no SBMJOB and
no MSGJOBQ call anywhere in the staged controller.

Source: SPM990CL.CLP -- no SBMJOB/MSGJOBQ statements; RTVUSRPRF, CALL
PGM(SGM580), then CALL PGM(SPM990) PARM(&INNBR), then ENDPGM.

### BR-003: The current date, time and the user's default school are pre-loaded at open

At start the screen program reads the menu control record (a miss does not
stop the run -- the result indicator is never tested), reads the system date
record (same: not a gate), takes the current date with century for the
screen header, fills the screen time area, and converts the date to
year-month-day into an internal system date (which is then never used
again -- see Known Gaps). The user's default school is resolved from the
user access control file: the user's school access rows are read and the
first row flagged as default ('Y') supplies the school/store number; the
store table then provides the school short name and full description shown
on the screen. If no default flag is found, the school field stays blank
and the school validation (BR-004) forces a manual entry.

Source: SPM990.RPG -- CHAIN MENUCTL key 1 (indicator 99 never tested);
OPEN/CHAIN/CLOSE INVDAT key 1 (indicator 99 never tested); CALL 'DAT508'
(screens date with century); TIME statement for the time area; CALL 'DAT507'
(DMY to YMD) into the system date; EXSR DEFSCH: SETLL/READE the user access
control file by the internal user number, first row with default flag 'Y'
sets the store number, then CHAIN the store table.

### BR-004: The school/store must exist and the user must be authorized for it

On every screen pass the selected school/store number is checked twice:
first it must exist in the store table (a miss is rejected with "School not
valid, please check !" and the school field is locked); second, the
combination of the user's internal number and the school/store number must
have a row in the user access control file (a miss is rejected with "You're
not authorised for transactions for SCHOOL specify!" and the school field
is locked). A school that exists but is not in the user's access list
therefore cannot be used for an organization studio booking by that user.

Source: SPM990.RPG -- on every pass: CHAIN store table by store number
(miss: message 7, lock indicator 21); CHAIN user access control by the key
list (internal user number, store number) (miss: message 8, lock indicator
21).

### BR-005: Exactly one of Payer Number or Customer Number must be entered

The booking can be keyed in by payer number (organization that has booked a
studio before) or by customer number (first-time booking organization) --
but not both and not neither. If both are blank, "Please input either by
Payer Number or Customer Number only!" is shown and both number fields are
locked. If both are filled, "Input only allowed either by Payer or Customer
Number only !" is shown and both number fields are locked.

Source: SPM990.RPG -- payer zero AND customer zero: message 1 + lock
indicators 22 and 23; payer non-zero AND customer non-zero: message 6 +
lock indicators 22 and 23.

### BR-006: Cmd 02 searches the payer through the payer selection program

Cmd 02 (Payer Search, F2) calls the payer selection program SPM064, which
returns the payer number into the screen field; the payer name displayed
beside the field is then filled from the organization payer master when the
number is found there. SPM064 is not staged: the search screen it presents
is Unable to determine from source code.

Source: SPM990.RPG -- key KB block: CALL 'SPM064' PARM PAYNUM; CHAIN
organization payer master by the returned number; on a hit the payer name
field is filled from the master's payer name.

### BR-007: The payer number must exist in the organization payer master, which supplies the linked organization customer number

When a payer number is present, it is chained to the organization payer
master on every screen pass. A miss is rejected with "Payer Number not
exist, please check !" and the payer field is locked. A hit fills the payer
name shown on the screen and -- for the accept handoff -- the payer
record's linked organization customer number is taken into a screen field
displayed as the customer number of the organization. As staged, a second
"organization customer" chain runs on the same file with the same key; that
branch (which would show "This is not Organization Customer, please check !")
can only be reached via the customer-number path (BR-008), because the
payer path has already proved the payer exists in the same file. The
former payer master lookup (a different file, "Non-YAMAHA Payer Master") is
present in the staged source as '*' commented-out lines and one orphaned
factor line (see Known Gaps).

Source: SPM990.RPG -- payer non-zero: CHAIN organization payer master
(miss: message 2, lock indicator 22; hit: payer name filled, linked
customer number copied to the screen); second CHAIN of the same file by the
same key (miss branch message 4 unreachable as staged; the commented-out
former lookup is lines 167-168 and 181, the orphan factor line is 182).

### BR-008: The customer-number path is for first-time booking organizations only

When a customer number is present: the customer must exist in the common
customer file (a miss is rejected with " Customer is not VALID, please
check !" and the customer field is locked); the customer's type field must
hold the organization code '5' (otherwise "This is not Organization
Customer, please check !" is shown and the customer field is locked); and
the customer must not already have a studio booking record (the existing
studio booking customer table is chained by the customer number; a hit is
rejected with " This customer has record in StudioBooking, key in by
Payer!" and the customer field is locked -- the user must key in the
payer number instead). A customer that is valid, of organization type, and
not yet in the studio booking tables is accepted for the handoff. Note: the
staged definition of the customer file documents the type field as "Tourist
(Y/N)"; the business meaning of the value '5' is Unable to determine from
source code (the staged definition may not match the live file).

Source: SPM990.RPG -- customer non-zero: CHAIN common customer file (miss:
message 3, lock indicator 23; hit: customer name filled); customer type
not '5': message 4, lock indicator 23; CHAIN existing studio booking
customer table by customer number (hit: message 5, lock indicator 23).

### BR-009: Cmd 03 searches the customer through the customer alpha index search

Cmd 03 (Customer Srch, F3) first blanks the customer number, then calls the
customer alpha index search program ARR830 with the allow-not-found option
('N') and a zero "output invoice" parameter. If the search returns a blank
customer number (no selection or cancelled), the screen field simply stays
blank and the screen re-displays; otherwise the returned customer number
fills the screen field and is validated on the next pass (BR-008).

Source: SPM990.RPG -- key KC block: zero the customer number; CALL 'ARR830'
PARM (customer number 90, 'N' allow 1, 0 output 80); on a blank return
GOTO start; otherwise store the returned number into the customer field.

### BR-010: Accept (Cmd 07) hands the resolved organization to the studio booking detail screen

When every validation on the pass succeeds and Cmd 07 (Accept, F7) is
pressed, the program resolves the handoff parameters: on the payer path the
customer number field is set from the payer record's linked organization
customer number; on the customer path the customer name is copied into the
payer name field (so the detail screen shows a payer name). The studio
booking detail program SPM999 is then called with, in order: the customer
number, the user's internal number, the customer name, the school short
name, the school/store number, the payer number, the payer name, and a
two-character return key. SPM999 is not staged: what the detail screen
shows and what it writes is Unable to determine from source code.

Source: SPM990.RPG -- after the NKG (Cmd 07 not pressed) re-display test:
customer zero: take the linked customer number into the customer field,
else copy the customer name into the payer name; CALL 'SPM999' with the
eight parameters.

### BR-011: The detail screen's return key decides between repeat and end

When SPM999 returns: if the return key is 'KA', the module ends (the user
cancels out of the whole module). For any other return value, the payer
number, payer name, customer number, customer name and the linked customer
number are all cleared and the first screen re-displays so that the next
organization booking can be entered with the same school. A further return
key value ('TA', return to the first screen) is checked in the staged
source, but that branch is unreachable dead code because both outcomes of
the preceding check already leave the block (see Known Gaps).

Source: SPM990.RPG -- after CALL 'SPM999': return key 'KA': GOTO end (LR
set, return); else: zero payer number, blank payer name, zero customer
number, blank customer name, zero linked customer number, GOTO start; the
'TA' test (lines 240-243) follows two unconditional GOTOs and is never
reached.

### BR-012: Cmd 01 (Return) cancels the module at any time

Cmd 01 (Return, F1) at any time sets the return key to 'KA' and ends the
module: the studio booking detail screen is never called and nothing is
written.

Source: SPM990.RPG -- key KA block: set return key to 'KA', GOTO end;
end: SETON LR, RETRN.

### BR-013: The module is read-only with respect to all master files

The staged source contains no UPDATE, INSERT or DELETE: the screen program
only chains and reads (store table, user access control, organization
payer master, existing studio booking customer table, common customer
file, menu control, system date record). The studio booking records
themselves are created by the unstaged detail program SPM999.

Source: SPM990.RPG -- file references are all input (F-spec usage I);
operations are CHAIN/SETLL/READE only.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Organization Studio Booking Entry" from the menu; the
   controller SPM990CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SPM990'). If the check does not return OK, the run ends
   silently.
3. The screen program reads the control and system date records (neither is
   a gate), takes the current date and time, resolves the user's default
   school from the user access control file, and looks up the school name
   in the store table.
4. The entry screen is displayed: date, time, school/store (defaulted,
   editable), payer number, customer number, and the booking notes.
5. The user optionally presses Cmd 02 (payer search, via SPM064) or Cmd 03
   (customer search, via ARR830) to fill a number, and/or edits the
   school/store.
6. Every keypress runs the validation set in source order: school exists
   and is authorized for the user, exactly one of payer/customer is
   present, the payer exists in the organization payer master (payer
   path), the customer exists, is of organization type and has no existing
   studio booking record (customer path). On any failure the message shows,
   the affected field(s) lock, and the screen re-displays.
7. Cmd 07 (Accept) after a clean pass calls the studio booking detail
   program SPM999 with the resolved customer, user, school/store and payer
   values.
8. When SPM999 returns: a 'KA' return key ends the module; any other return
   clears the payer and customer fields and re-displays the first screen
   for the next booking. Cmd 01 (Return) at any point ends the module
   without calling SPM999.

```mermaid
flowchart TD
    A["Menu S700: Organization Studio Booking Entry"] --> B["Controller SPM990CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SPM990"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen, no booking"]
    D -- "yes" --> F["Screen SPM990: date and time shown, default school pre-loaded"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End module: detail screen never called"]
    G -- "no" --> I["Optionally Cmd 02 Payer Search or Cmd 03 Customer Search"]
    I --> J["Validate school, payer, customer on every pass"]
    J -- "validation fails" --> K["Error message shown, affected field locked, re-display"]
    K --> F
    J -- "pass, no accept key" --> F
    J -- "pass and Cmd 07 Accept" --> L["CALL SPM999 detail screen with resolved parameters"]
    L --> M{"SPM999 return key"}
    M -- "KA" --> H
    M -- "other" --> N["Clear payer and customer fields, re-display first screen"]
    N --> F
```

## 6. Validation Rules

All validations run in the screen program on every screen pass; a failure
loads the message onto the screen error line, locks the affected field(s),
and re-displays the screen. Accept (Cmd 07) takes effect only after a pass
in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | School/store exists | Store table chain miss | "School not valid, please check !"; school field locked |
| V2 | User authorized for the school | User access control chain miss (internal user number + school key) | "You're not authorised for transactions for SCHOOL specify!"; school field locked |
| V3 | Exactly one of payer/customer | Both blank | "Please input either by Payer Number or Customer Number only!"; both number fields locked |
| V4 | Exactly one of payer/customer | Both filled | "Input only allowed either by Payer or Customer Number only !"; both number fields locked |
| V5 | Payer exists (payer path) | Payer not in organization payer master | "Payer Number not exist, please check !"; payer field locked |
| V6 | Customer exists (customer path) | Customer not in common customer file | " Customer is not VALID, please check !"; customer field locked |
| V7 | Customer is organization type (customer path) | Customer type not '5' | "This is not Organization Customer, please check !"; customer field locked |
| V8 | No existing studio booking (customer path) | Customer present in existing studio booking customer table | " This customer has record in StudioBooking, key in by Payer!"; customer field locked |

The checks run in source order (V1/V2 on the school, then V3/V4, then V5 on
the payer path, then V6-V8 on the customer path) on every keypress after
the screen display -- not only for Cmd 07 -- and only then is the accept
key tested.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| Store table (TBLSTR) | School/store master: store number, store name, short name, and many other store attributes | school existence check and name fill (BR-003, BR-004); definition staged in _SUBPROGRAMS |
| User access level control (SCHUAL) | One row per user-school pair: user number, store number, access level, default flag | default school resolution (BR-003); per-school authorization on every pass (BR-004); definition staged in _SUBPROGRAMS |
| Organization payer master (SPMPAX) | Payer records for organizations that have booked a studio: payer number, payer name, linked customer number | payer validation (BR-006, BR-007); file definition not staged |
| Existing studio booking customer (SPMPAXL1, keyed view PAXL1) | Customer numbers that already have a studio booking record | first-time-booking check on the customer path (BR-008); file definition not staged |
| Common customer info (CUSINF) | Customer master: customer number, customer name, type field | customer validation (BR-008); definition staged in _SUBPROGRAMS (type field documented as "Tourist (Y/N)" -- see BR-008 note) |
| Non-YAMAHA payer master (SPMPAY) | Payer master (payer number, first/middle/last name, contacts) | declared in the file specs (as staged: '*PMPAY') but referenced only by commented-out code (BR-007); definition staged in _SUBPROGRAMS |
| Menu control (MENUCTL) | Control record read once at start | screen control line; not a gate (BR-003); definition staged in _SUBPROGRAMS |
| System date record (INVDAT) | Date table record read once at start (key 1) | date lookup support; not a gate (BR-003); definition not staged |

## 8. External Interfaces

### Programs Called by This Module

Controller (SPM990CL):

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | Access check (user group 'SCH', minimum level 1, program 'SPM990') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM990 | The entry program (this module) | Available (SCSRC) -- staged with this module |

Screen program (SPM990):

| Program | Purpose | Availability |
|---|---|---|
| DAT508 | Current system date with century for the screen header | Available (staged with real content in _SUBPROGRAMS) |
| DAT507 | Date format conversion (DMY to YMD at start) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | Payer selection (Cmd 02) | Not found |
| ARR830 | Customer alpha index search (Cmd 03) | Available (staged with real content in _SUBPROGRAMS) |
| SPM999 | Studio booking detail screen (accept handoff and repeat/end handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM990FM | SPM990 | The entry screen (display file; also declares a PRINT attribute that no staged output specification references) | Available (SCSRC) -- staged with this module |
| TBLSTR | SPM990 | Store table: school existence and name fill | Available; file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| SCHUAL | SPM990 | User access level control: default school and per-school authorization | Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| SPMPAX | SPM990 | Organization payer master (payer validation, payer name, linked customer number) | Not found (file definition not staged) |
| SPMPAXL1 / PAXL1 | SPM990 | Existing studio booking customer table (keyed view PAXL1 chained by customer number) | Not found (file definition not staged) |
| CUSINF | SPM990 | Common customer info (customer existence, name, type) | Available; file definition staged (CUSINF.pf in _SUBPROGRAMS) |
| SPMPAY (declared as '*PMPAY') | SPM990 | Non-YAMAHA payer master: declared in the file specs, referenced only by commented-out code | Available; file definition staged (SPMPAY.pf in _SUBPROGRAMS) |
| MENUCTL | SPM990 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM990 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Not found (file definition not staged) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SPM990' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Use a school/store | The user-school combination must have a row in the user access control file (SCHUAL) | The school field is locked on failure; any school without an access row for the user cannot be booked |
| The booking itself | No password, ticket, or re-check in the staged source | The detail program SPM999 is not staged: its internal checks are Unable to determine from source code |

Notes:

- The CLP auth pattern is SGM580 with the exact PRGNM 'SPM990' (the module's
  own program name; no cross-naming quirk), minimum level 1, group 'SCH'.
  The signed-in user ID is retrieved with RTVUSRPRF immediately before the
  check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs
  in the user's interactive job.
- The per-school authorization is enforced inside the screen program on
  every pass by chaining the user access control file on the key (internal
  user number, school/store number); the access check's internal user
  number is the value the controller passes in.
- The menu control chain and the system date record read on the screen are
  not gates (their miss indicators are never tested).
- Access is otherwise enforced by the calling menu and IBM i object
  authority.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
parentheses after the text in the source). Text is verbatim from the source,
including original spacing.

| # | Message (verbatim) | When Shown |
|---|---|---|
| 1 | Please input either by Payer Number or Customer Number only! | Both payer and customer are blank |
| 2 | Payer Number not exist, please check ! | Payer not in the organization payer master |
| 3 |  Customer is not VALID, please check ! | Customer not in the common customer file (leading space as in source) |
| 4 |  This is not Organization Customer, please check ! | Customer type not '5' on the customer path (reachable); the payer-path branch for this message is unreachable as staged (leading space as in source) |
| 5 |  This customer has record in StudioBooking, key in by Payer! | Customer already present in the existing studio booking customer table (leading space as in source) |
| 6 | Input only allowed either by Payer or Customer Number only ! | Both payer and customer are filled |
| 7 | School not valid, please check ! | School/store not in the store table |
| 8 | You're not authorised for transactions for SCHOOL specify!  | User has no access row for the selected school (trailing spaces as in source) |

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Detail screen not staged | SPM999 (the studio booking detail screen) is not staged; everything that actually creates the booking -- screens, fields, validations, files written -- is Unable to determine from source code | BR-010, BR-011; US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | BR-006; US-003 |
| Payer and booking-customer file definitions not staged | SPMPAX (organization payer master) and SPMPAXL1/PAXL1 (existing studio booking customer table) layouts and full keys are not in staging; field lists beyond the names referenced by this program cannot be documented | BR-007, BR-008; US-003, US-004 |
| Staged customer type field mismatch | The staged CUSINF definition documents the type field (1 char) as "Tourist (Y/N)", but the program requires it to equal '5' for an organization customer; the staged definition may not match the live file, and the business meaning of '5' is Unable to determine from source code | BR-008; US-004 |
| Staged file name artifact | The F-spec for the Non-YAMAHA payer master is staged with the leading character of the file name replaced by '*' ('*PMPAY'); SPMPAY.pf is staged and the commented-out code references the payer master chain, indicating the file is SPMPAY. The exact live file name declared: Unable to determine from source code | BR-007 |
| Payer-path "not Organization Customer" branch unreachable | As staged, the payer path chains the organization payer master twice with the same key; the payer-existence check (message 2) runs first, so the "not Organization Customer" message on the payer path (message 4) can never fire; the message is reachable only via the customer path. The original logic (payer master check first, organization check second) is partly preserved as commented-out lines and one orphaned factor line driven by the display file's roll-up indicator (never cleared) | BR-007; US-003 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return from the detail screen clears the fields and re-displays the first screen | BR-011; US-007 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | BR-004 to BR-008; US-005 |
| No default school means a forced manual entry | A user with no 'Y'-flagged row in the user access control file opens the screen with a blank school; the school validation then locks the field until a valid, authorized school is keyed | BR-003, BR-004; US-001, US-002 |
| CLP has no error handling | No MONMSG and no result check around the access call beyond the cancel code; the controller ends silently on a failed check | BR-001; US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the indicator clear (indicators 10-19) that follows serves no later logic | BR-003; US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 19 lines, column 5 on 11 lines) are invalid bytes in the staged copy (each renders as a replacement character); the logic was verified from column 7 onward (281 lines, 66 comment lines, 0 commented-out lines) | all |

## 12. Considerations for Modernisation

1. **Recover or rebuild SPM999 and SPM064** so the booking detail screen
   and the payer search can be documented and tested before any
   replacement is scoped.
2. **Resolve the customer type field**: align the customer file
   definition, the '5' organization code and the documentation; replace the
   undocumented code with a named organization-customer type.
3. **Remove the dead payer-path organization check** (or restore the
   intended two-file logic from the commented-out lines) and delete the
   orphaned roll-up factor line and the dead 'TA' branch.
4. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
5. **Add a message for the no-default-school case** at open (instead of
   relying on the school validation lock on the first pass).
6. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   OPEN/CHAIN/CLOSE of the date table with native IBM i date handling.
7. **Add controller error handling** (MONMSG) so a failed access check or
   an abnormal end of the screen program is visible to the user.

---

## 9. User Stories

# Organization Studio Booking Entry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Organization Studio Booking Entry module (SPM990CL/SPM990) from the
perspective of the people who use it. Stories are written in plain business
language, grouped by theme, so that business stakeholders, product owners,
and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Organization Studio Booking Entry (S700) |
| Primary Program | SPM990 |
| Controller | SPM990CL |
| Display file | SPM990FM |
| Batch job program | none -- no job is submitted; the entry screen and the handoff to the studio booking detail screen run in the user's interactive job |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- studio booking (organization studio booking entry) |
| Primary Users | School users (school user group 'SCH', minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SPM990CL.CLP, SPM990.RPG, SPM990FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check) |
| Epic 2: Choosing the School | US-002 | The school/store defaulted to the user's default school; per-school authorization |
| Epic 3: Keying the Booking | US-003, US-004 | Payer number (booked before) or customer number (first-time booking organization) |
| Epic 4: Validation Feedback | US-005 | Clear error messages and field locks on every keypress |
| Epic 5: Accept, Repeat, End | US-006, US-007 | Handoff to the studio booking detail screen; repeat for another booking or return |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Organization Studio Booking Entry" (S No 700; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SPM990').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SPM990CL |

---

## Epic 1: Access

---

### US-001 | Open the Organization Studio Booking Entry Screen

**As a** school administration user,
**I want to** open the "Organization Studio Booking Entry" screen,
**so that** I can book a studio for an organization customer.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SPM990'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then all work runs in my interactive job: no
  batch job is submitted and no job-queue announcement is made.
- Given the screen opens, then it shows the program reference 'SPM990' at
  row 1, the reverse-video title "Organization Studio Booking Entry" at row 2,
  the current date with century beside "Date:", a "Time:" area, the
  "School / Store#.:" field pre-filled with my default school, the payer and
  customer entry areas, the on-screen notes about monthly billing and the
  debit note, and the legends 'Cmd 01 = Return', 'Cmd 02 = Payer Search',
  'Cmd 03 = Customer Srch' (row 22) and 'Cmd 07 = Accept' (row 23).
- Given the screen opens, then the school/store field is pre-filled with my
  default school taken from my school access records (the row flagged as
  default); the school short name and description are shown beside it; the
  payer number, payer name, customer number, customer name and the linked
  customer number all start blank.
- Given the screen opens, then the control lines at rows 1 and 21 are filled
  from the menu control record (a miss does not stop the run); the current
  time is computed but the "Time:" area is never filled and always displays
  blank (see Known Gaps).
- Given I am on the screen, then nothing is written to any master file: this
  module only reads; the studio booking record itself is created on the next
  screen (program SPM999, not staged).

**Business Rules Covered:** BR-001 (entry access check), BR-002 (in-job, no
batch job), BR-003 (date, time and default school pre-loaded) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Organization Studio Booking Entry (record SCRN1, 24 rows by 80
columns). (green-screen title: 'Organization Studio Booking Entry')

Row 1: 'SPM990' at column 2, the control line at column 18 (reverse video),
"Date:" at column 65, the current date at column 71 (dd/mm/yyyy, yellow).
Row 2: the reverse-video title at column 18, "Time:" at column 65 and the
time area at column 71 (never filled, see Known Gaps). Row 4:
'School / Store#.:' at column 2, the 3-digit school/store field at column 20
(cyan under the lock), the school short name at column 24. Row 5: the school
description at column 23 (pink). Row 7: 'If Organization Booked Studio
Before, Retrieve Record By Payer Number:' (underlined, green) spanning rows
7-8. Row 8: 'Payer Number....:' at column 2, the 8-digit payer field at
column 20 (yellow, locked under the payer lock) and the payer name at column
29 (pink). Row 9: 'CustomerNumber..:' at column 2 (blue) and the linked
customer number at column 20 (9 digits). Row 11: 'For First Time Booking
Organization:' (underlined, green) spanning rows 11-12. Row 12:
'Customer Number.:' at column 2, the 9-digit customer field at column 20
(locked under the customer lock) and the customer name at column 30. Row 15:
'Notes:' and rows 16-19: the yellow billing notes (billing is on monthly
basis; print the DEBIT NOTE and send it to the organization from the 1st day
of the following month; proceed to cashiering with the DEBIT NOTE#; payment
modes CASH, NETS, CHEQUE). Row 20: the red error line at column 9. Row 21:
the second control line at column 3. Row 22: 'Cmd 01 = Return' (column 3),
'Cmd 02 = Payer Search' (column 30), 'Cmd 03 = Customer Srch' (column 59).
Row 23: 'Cmd 07 = Accept' at column 66 (red).

---

## Epic 2: Choosing the School

---

### US-002 | Choose the School or Store

**As a** school administration user,
**I want to** see my default school pre-filled and be able to change it to
any school I am authorized for,
**so that** the studio booking is entered against the correct school/store.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the screen opens, then the school/store field holds my default
  school: the first of my school access rows flagged as default supplies it.
- Given I have no default-flagged row in my school access records, then the
  school/store field opens blank and the first pass of validation locks the
  field with "School not valid, please check !" until I key a valid school.
- Given I key a school/store that does not exist in the store table, then
  "School not valid, please check !" is shown and the school field is locked.
- Given I key a school that exists but is not in my school access records,
  then "You're not authorised for transactions for SCHOOL specify!" is shown
  and the school field is locked.
- Given the school passes both checks, then the school short name and full
  description are filled beside the field.

**Business Rules Covered:** BR-003 (default school), BR-004 (school exists
and user authorized) -- Business Rules Wiki section 4

#### User Interface

'School / Store#.:' at row 4 column 2; the 3-digit field at column 20 with
reverse video and cursor under the school lock indicator (indicator 21); the
school short name (8 characters) at column 24; the school description (40
characters, pink) at row 5 column 23. The error line is row 20 (red, column
9).

---

## Epic 3: Keying the Booking

---

### US-003 | Key In the Booking by Payer Number

**As a** school administration user,
**I want to** key in the booking by payer number when the organization has
booked a studio before,
**so that** the system can find the existing organization record, including
its linked customer number.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I key a payer number, or press Cmd 02 (Payer Search, F2) to fill one
  through the payer selection program SPM064, then the payer name is looked
  up in the organization payer master and shown beside the field; the payer
  search screen itself is not staged: what it presents is Unable to determine
  from source code.
- Given I leave both payer and customer blank and press any key, then
  "Please input either by Payer Number or Customer Number only!" is shown
  and both number fields are locked.
- Given I fill both payer and customer and press any key, then "Input only
  allowed either by Payer or Customer Number only !" is shown and both
  number fields are locked.
- Given I key a payer number that does not exist in the organization payer
  master, then "Payer Number not exist, please check !" is shown and the
  payer field is locked.
- Given the payer is found, then the payer name is displayed and the payer
  record's linked organization customer number is shown in the
  "CustomerNumber.:" field; on accept this number becomes the customer number
  passed to the next screen.
- Note: as staged, the payer path runs the "organization customer" check a
  second time against the same file with the same key; the "This is not
  Organization Customer" message is unreachable on the payer path (see Known
  Gaps and BR-007).

**Business Rules Covered:** BR-005 (exactly one of payer/customer), BR-006
(Cmd 02 payer search), BR-007 (payer exists, linked customer number) --
Business Rules Wiki section 4

#### User Interface

'Payer Number....:' at row 8 column 2; the 8-digit field at column 20
(yellow, reverse video and cursor under the payer lock, indicator 22); the
payer name (40 characters, pink) at column 29. 'CustomerNumber..:' at row 9
column 2 (blue); the linked customer number (9 digits) at column 20. The
'Cmd 02 = Payer Search' legend is at row 22 column 30.

---

### US-004 | Key In the Booking by Customer Number (First-Time Organization)

**As a** school administration user,
**I want to** key in the booking by customer number when the organization is
booking a studio for the first time,
**so that** the booking can be created for the organization before a payer
record exists.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 03 (Customer Srch, F3), then the customer number is
  first blanked and the customer alpha index search program (ARR830) is
  called with the allow-not-found option; if the search returns nothing (or
  I cancel), the field simply stays blank and the screen re-displays;
  otherwise the returned customer number fills the field and is validated on
  the same pass.
- Given I key (or search) a customer number that does not exist in the
  common customer file, then " Customer is not VALID, please check !" is
  shown and the customer field is locked.
- Given the customer exists but is not of the organization type (the
  customer type field must hold the code '5'), then "This is not
  Organization Customer, please check !" is shown and the customer field is
  locked. (The staged customer file definition documents this field as
  "Tourist (Y/N)"; the business meaning of '5' is Unable to determine from
  source code.)
- Given the customer already has a studio booking record (the customer number
  is in the existing studio booking customer table), then " This customer has
  record in StudioBooking, key in by Payer!" is shown and the customer field
  is locked: I must key in the payer number instead.
- Given the customer is valid, of the organization type, and has no studio
  booking record yet, then the customer name is shown beside the field and
  the entry is accepted for the handoff; on accept the customer name is
  copied into the payer name field for the next screen.

**Business Rules Covered:** BR-005 (exactly one of payer/customer), BR-008
(customer validation set), BR-009 (Cmd 03 customer search) -- Business Rules
Wiki section 4

#### User Interface

'For First Time Booking Organization:' at rows 11-12 (underlined, green);
'Customer Number.:' at row 12 column 2; the 9-digit field at column 20
(reverse video and cursor under the customer lock, indicator 23); the
customer name (40 characters) at column 30. The 'Cmd 03 = Customer Srch'
legend is at row 22 column 59.

---

## Epic 4: Validation Feedback

---

### US-005 | See Clear Validation Feedback

**As a** school administration user,
**I want to** get a clear message and a locked field whenever my input is not
acceptable,
**so that** I know exactly what to correct before accepting.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any check fails, then the message is shown on the red error line at
  row 20 and the affected field is shown in reverse video with the cursor
  placed on it; the screen re-displays with my input preserved.
- Given I press a key, then all checks run in source order -- school exists,
  user authorized for the school, exactly one of payer/customer, payer exists
  (payer path), customer exists, customer is of the organization type and
  customer has no studio booking record (customer path) -- so an error can
  appear on a plain Enter without an accept attempt (see Known Gaps).
- Given all checks pass, then the error line is blank and the screen
  re-displays (or, if I pressed Cmd 07, proceeds to the handoff).
- Given I press Cmd 07 (Accept) on a pass in which every check succeeded,
  then the booking is handed to the studio booking detail screen (see
  US-006).

**Business Rules Covered:** BR-004 to BR-008 (the full validation set and its
messages) -- Business Rules Wiki section 6

#### User Interface

The error line is row 20 column 9 (60 characters, red, high intensity). Field
locks: the school field (indicator 21), the payer field (indicator 22) and
the customer field (indicator 23) show in reverse video with the cursor while
locked. The locks are cleared before every display pass, so a corrected
re-entry shows no stale locks.

---

## Epic 5: Accept, Repeat, End

---

### US-006 | Accept and Proceed to the Studio Booking Detail Screen

**As a** school administration user,
**I want to** press Cmd 07 (Accept) and be taken to the studio booking detail
screen with my organization resolved,
**so that** I can enter the booking details for that organization.

**Priority:** P0 -- Must Have | **Confidence:** Low-Medium (the detail
program SPM999 is not staged)

#### Acceptance Criteria

- Given all validations pass and I press Cmd 07 (F7), then the program
  resolves the handoff: on the payer path the customer number is set from the
  payer record's linked organization customer number; on the customer path
  the customer name is copied into the payer name (so the detail screen shows
  a payer name).
- Given the handoff resolves, then the studio booking detail program (SPM999)
  is called with, in order: the customer number, my internal user number, the
  customer name, the school short name, the school/store number, the payer
  number, the payer name, and a return key.
- Note: what the detail screen shows and what it writes (the studio booking
  record itself) is Unable to determine from source code (SPM999 not staged).

**Business Rules Covered:** BR-010 (accept handoff and parameter set) --
Business Rules Wiki section 4

#### User Interface

The 'Cmd 07 = Accept' legend is at row 23 column 66 (red). After a clean
pass, pressing F7 leaves the screen for the detail program; there is no
confirmation message in the staged source.

---

### US-007 | Enter Another Booking or Return

**As a** school administration user,
**I want to** stay in the module to enter the next organization booking, or
return to the menu when I am done,
**so that** I can process several bookings in one session without re-entering
the menu.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the detail screen returns with the "end" return key ('KA'), then the
  module ends: nothing more is displayed and nothing is written.
- Given the detail screen returns with any other key, then the payer number,
  payer name, customer number, customer name and the linked customer number
  are all cleared and the first screen re-displays with the same school,
  ready for the next booking.
- Given I press Cmd 01 (Return, F1) at any time, then the module ends without
  ever calling the detail screen.
- Note: a further return key value ('TA', return to the first screen) is
  checked in the staged source, but that branch is unreachable dead code; as
  coded, every non-'KA' return clears the fields and re-displays the first
  screen (see Known Gaps).

**Business Rules Covered:** BR-011 (detail screen return key: repeat or end),
BR-012 (Cmd 01 cancels) -- Business Rules Wiki section 4

#### User Interface

The 'Cmd 01 = Return' legend is at row 22 column 3. On repeat, the cleared
first screen re-displays with the school/store still filled; the error line
is blank.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Stories |
|---|---|---|
| Detail screen not staged | SPM999 (the studio booking detail screen) is not staged; everything that actually creates the booking -- screens, fields, validations, files written -- is Unable to determine from source code | US-006, US-007 |
| Payer search not staged | SPM064 (Cmd 02 payer search) is not staged; its search screen and checks cannot be documented | US-003 |
| Payer and booking-customer file definitions not staged | SPMPAX (organization payer master) and SPMPAXL1/PAXL1 (existing studio booking customer table) layouts and full keys are not in staging; field lists beyond the names referenced by this program cannot be documented | US-003, US-004 |
| Staged customer type field mismatch | The staged CUSINF definition documents the type field (1 char) as "Tourist (Y/N)", but the program requires it to equal '5' for an organization customer; the staged definition may not match the live file, and the business meaning of '5' is Unable to determine from source code | US-004 |
| Staged file name artifact | The F-spec for the Non-YAMAHA payer master is staged with the leading character of the file name replaced by '*' ('*PMPAY'); the commented-out code shows the file is the payer master SPMPAY; the exact live file name declared: Unable to determine from source code | US-003 |
| Payer-path "not Organization Customer" branch unreachable | As staged, the payer path chains the organization payer master twice with the same key; the payer-existence check runs first, so the "not Organization Customer" message on the payer path can never fire; the message is reachable only via the customer path | US-003 |
| Dead 'TA' branch | The return key 'TA' (return to first screen) is tested after two unconditional GOTOs and is never executed; as coded, every non-'KA' return clears the fields and re-displays the first screen | US-007 |
| Enter runs all validations | Every keypress (including plain Enter) runs the full validation set before re-display; errors can appear without an accept attempt | US-002 to US-005 |
| No default school means a forced manual entry | A user with no default-flagged row in the school access file opens the screen with a blank school; the school validation then locks the field until a valid, authorized school is keyed | US-001, US-002 |
| CLP has no error handling | No MONMSG and no result check beyond the access-check cancel code; the controller ends silently on a failed check | US-001 |
| Time area never filled | The "Time:" area on the screen is never written by the program and always displays blank (the computed time goes to a program field that no screen field shows) | US-001 |
| Dead date computation | The year-month-day system date is computed at start and never used again; the indicator clear (indicators 10-19) that follows serves no later logic | US-001 |
| Staged RPG sequence-area markers corrupted | Sequence-area change markers (column 2 on 19 lines, column 5 on 11 lines) are invalid bytes in the staged copy (each renders as a replacement character); the logic was verified from column 7 onward (281 lines, 66 comment lines, 0 commented-out lines) | all |

---

## Considerations for Modernisation

1. **Recover or rebuild SPM999 and SPM064** so the booking detail screen
   and the payer search can be documented and tested before any
   replacement is scoped.
2. **Resolve the customer type field**: align the customer file
   definition, the '5' organization code and the documentation; replace the
   undocumented code with a named organization-customer type.
3. **Remove the dead payer-path organization check** (or restore the
   intended two-file logic from the commented-out lines) and delete the
   orphaned roll-up factor line and the dead 'TA' branch.
4. **Run accept-only validations on accept**, so a plain Enter never
   produces error messages.
5. **Add a message for the no-default-school case** at open (instead of
   relying on the school validation lock on the first pass).
6. **Fill the time area** (or remove it) so the screen's "Time:" label is
   not misleading.
7. **Replace the shared date utilities** (DAT508, DAT507) and the manual
   OPEN/CHAIN/CLOSE of the date table with native IBM i date handling.
8. **Add controller error handling** (MONMSG) so a failed access check or an
   abnormal end of the screen program is visible to the user.

---

## 9A. Embedded ERD (Business View)

# Organization Studio Booking Entry

## Entity Relationship Diagram (Business View)

> **Module:** Organization Studio Booking Entry (SPM990CL / SPM990)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** TBLSTR, SCHUAL, SPMPAX, SPMPAXL1 (keyed view PAXL1),
> CUSINF, SPMPAY (declared as '*PMPAY'), MENUCTL, INVDAT (all read);
> SPM990FM (display file, not an entity)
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
| STORE | TBLSTR | STRNUM (3 0) | School/store master: existence check and name fill (short name, description) |
| USER_SCHOOL | SCHUAL | SCHNUM (5 0) + STRNUM (3 0) | One row per user-school pair: access level and default flag; source of the default school and of the per-school authorization |
| ORG_PAYER | SPMPAX | Payer number (8 0; the key field name is Unable to determine from source code -- definition not staged) | Organization payer master: payer name (SPXNAM) and the linked organization customer number (SPXAR#) |
| CUSTOMER | CUSINF | CUCUSN (customer number) | Customer master: customer name (CUNAME) and the type field (CUTOUR, must hold '5' for an organization customer) |
| STUDIO_BOOKING_CUSTOMER | SPMPAXL1 (keyed view PAXL1) | Customer number (chained by the 9-digit customer field) | Customer numbers that already have a studio booking record; the first-time-booking check of the customer path |
| PAYER_MASTER_LEGACY | SPMPAY (declared as '*PMPAY') | SPPNUM (8 0) | Non-YAMAHA payer master; declared in the file specs but referenced only by commented-out code |
| BOOKING_REQUEST | (no physical file -- logical parameter set) | n/a | The accepted entry handed to SPM999: customer number, internal user number, customer name, school short name, school/store number, payer number, payer name, return key |
| MENU_CONTROL | MENUCTL | Chain key 1 (staged definition has no keyed field) | Control record read once at start; miss indicator not tested (not a gate) |
| SYSTEM_DATE_RECORD | INVDAT | Chain key 1 | System date record OPENed/CHAINed/CLOSEd at start; not a gate; no field consumed by the program |
| USER | (no file access in this program) | n/a | The signed-in user's internal number (INNBR, 5 0) returned by the access check SGM580; entry parameter of the screen program |

Note: this module writes no master data file: the staged screen program only
chains and reads. The studio booking records themselves are created by SPM999,
which is not staged: Unable to determine from source code.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ USER_SCHOOL : "one user has one access row per school"
    USER_SCHOOL }o--|| STORE : "each access row points at a school"
    USER_SCHOOL ||--o| BOOKING_REQUEST : "the default flagged row pre-loads the school"
    STORE ||--o| BOOKING_REQUEST : "the selected school must exist in the store table"
    ORG_PAYER ||--o| BOOKING_REQUEST : "the payer path supplies the payer and the linked customer"
    CUSTOMER ||--o| BOOKING_REQUEST : "the customer path supplies the first-time organization"
    ORG_PAYER ||--|| CUSTOMER : "the payer record carries the linked organization customer number"
    CUSTOMER |o--o| STUDIO_BOOKING_CUSTOMER : "a customer with a studio booking record is rejected on the customer path"
    USER ||--o| BOOKING_REQUEST : "one request per accepted entry"
    MENU_CONTROL ||--o| BOOKING_REQUEST : "control record read once at start"
    SYSTEM_DATE_RECORD ||--o| BOOKING_REQUEST : "date record read once at start, not a gate"

    STORE {
        numeric STORE_NO_PK "STRNUM 3 0, chained as the school / store number"
        string SHORT_NAME "STSHRT 8A, shown beside the school field"
        string STORE_NAME "STRNAM, shown as the school description"
    }

    USER_SCHOOL {
        numeric USER_NO_PK "SCHNUM 5 0, first key part, matches the internal user number"
        numeric STORE_NO_PK "STRNUM 3 0, second key part, matches the school field"
        char ACCESS_LEVEL "SCHALN 1 0"
        char DEFAULT_FLAG "SCHDFS, the Y row pre-loads the school at open"
    }

    ORG_PAYER {
        numeric PAYER_NO_PK "8 0, chained by the payer number; definition not staged"
        string PAYER_NAME "SPXNAM, shown beside the payer field"
        numeric LINKED_CUSTOMER_NO "SPXAR# 9 0, the organization customer number, shown in the CustomerNumber field"
    }

    CUSTOMER {
        numeric CUSTOMER_NO_PK "CUCUSN, chained by the customer number"
        string CUSTOMER_NAME "CUNAME 44A, shown beside the customer field"
        char CUSTOMER_TYPE "CUTOUR 1A, must hold 5 for an organization customer"
    }

    STUDIO_BOOKING_CUSTOMER {
        numeric CUSTOMER_NO_PK "chained by the customer number; a hit rejects the customer path"
    }

    PAYER_MASTER_LEGACY {
        numeric PAYER_NO_PK "SPPNUM 8 0"
        string PAYER_NAMES "first, middle and last name fields; referenced only by commented-out code"
    }

    BOOKING_REQUEST {
        numeric CUSTOMER_NO "9 0, from the payer link or the customer entry"
        numeric INTERNAL_USER_NO "5 0, from the access check"
        string CUSTOMER_NAME "44A, shown on the detail screen"
        string SCHOOL_SHORT_NAME "8A, from the store table"
        numeric SCHOOL_NO "3 0, the selected school / store"
        numeric PAYER_NO "8 0, zero on the customer path"
        string PAYER_NAME "40A, the customer name on the customer path"
        char RETURN_KEY "2A, KA ends the module, other values re-display"
    }

    MENU_CONTROL {
        string CONTROL_LINE "CTLCTR 40A, fills the screen control line"
        string SCREEN_NAME "CTLSCR 78A, fills the screen legend line"
    }

    SYSTEM_DATE_RECORD {
        string CONTENT "definition not staged, no field consumed"
    }

    USER {
        numeric INTERNAL_USER_NO "INNBR 5 0, entry parameter from the controller"
    }
```

## 3. Entity Definitions

### 3.1 STORE (TBLSTR)

Physical file TBLSTR, input, externally described, keyed by STRNUM (3 0).
Chained by the school/store number at open (after the default-school
resolution, and again inside the DEFSCH subroutine with the result untested)
and on every screen pass. On a hit the short name (STSHRT, 8A) fills the
school name beside the field and the store name (STRNAM) fills the school
description line; on a miss the names are blanked and the school is rejected
("School not valid, please check !"). Definition staged (TBLSTR.pf in
_SUBPROGRAMS, "MMS Store Table").

### 3.2 USER_SCHOOL (SCHUAL)

Physical file SCHUAL, input, externally described, keyed by SCHNUM (5 0) +
STRNUM (3 0) ("User Access Level Control"). Used two ways: at open the file
is SETLL/READEd by the internal user number and the first row flagged as
default (SCHDFS = 'Y') supplies the store number; on every screen pass the
file is CHAINed on the key list (internal user number, store number) and a
miss rejects the school ("You're not authorised for transactions for SCHOOL
specify!"). Fields: SCHNUM (user number, 5 0), STRNUM (store number, 3 0),
SCHALN (access level, 1 0), SCHDFS (default flag, 1A). Definition staged
(SCHUAL.pf in _SUBPROGRAMS).

### 3.3 ORG_PAYER (SPMPAX)

Physical file SPMPAX, input, externally described, keyed (chained by the
payer number, 8 0). On the payer path the file is chained twice with the same
key: the first chain rejects a missing payer ("Payer Number not exist, please
check !") and fills the payer name (SPXNAM); the second chain's miss branch
(the "not Organization Customer" message) is unreachable as staged, because
the first chain already proved the payer exists. On a hit the linked
organization customer number (SPXAR#, 9 0) is copied into the screen's
CustomerNumber field and, on accept, becomes the customer number of the
handoff. The file is also chained after the Cmd 02 payer search to fill the
payer name. Definition Not found (file definition not staged).

### 3.4 CUSTOMER (CUSINF)

Physical file CUSINF, input, externally described, keyed by the customer
number (CUCUSN; "Common Customer Info File"). Chained on the customer path:
a miss rejects the customer (" Customer is not VALID, please check !"); a hit
fills the customer name (CUNAME, 44A) and requires the type field (CUTOUR,
1A) to hold '5', otherwise "This is not Organization Customer, please check
!". Note: the staged definition documents CUTOUR as "Tourist (Y/N)"; the
business meaning of '5' is Unable to determine from source code (the staged
definition may not match the live file). Definition staged (CUSINF.pf in
_SUBPROGRAMS).

### 3.5 STUDIO_BOOKING_CUSTOMER (SPMPAXL1, keyed view PAXL1)

Physical file SPMPAXL1, input, externally described, keyed; a KRENAME F-spec
(RPG line 14) provides the keyed view PAXL1. Chained by the customer number
on the customer path: a hit rejects the customer with " This customer has
record in StudioBooking, key in by Payer!" (the user must key in the payer
number instead); a miss passes. The file holds the customer numbers that
already have a studio booking record; its full layout and key are Unable to
determine from source code (definition not staged).

### 3.6 PAYER_MASTER_LEGACY (SPMPAY, declared as '*PMPAY')

Physical file SPMPAY, input, externally described, keyed by SPPNUM (8 0)
("Non-YAMAHA Payer Master"). Declared in the staged file specs with the
leading character of the file name replaced by '*' (staging artifact:
'*PMPAY'); the only references to it are commented-out lines (the former
payer chain, RPG lines 167-168, and its end marker at line 181) plus one
orphaned factor line (line 182) driven by the display file's roll-up
indicator (never set, no subfile exists). The file is effectively dead in
the staged program. Definition staged (SPMPAY.pf in _SUBPROGRAMS).

### 3.7 BOOKING_REQUEST (no physical file -- logical parameter set)

The accepted entry handed to the studio booking detail program SPM999, in
call order: the customer number (9 0; on the payer path from the payer
record's linked customer number, on the customer path as keyed), the user's
internal number (5 0), the customer name (44A), the school short name (8A),
the school/store number (3 0), the payer number (8 0; zero on the customer
path), the payer name (40A; on the customer path the customer name copied
over), and the return key (2A; 'KA' ends the module, any other value
re-displays the first screen with the fields cleared). SPM999 is not staged:
what it shows and writes is Unable to determine from source code.

### 3.8 MENU_CONTROL (MENUCTL)

Control file CHAINed once at start on the literal key 1 (miss indicator 99
never tested; the F-spec declares the file without a key specification and
the staged definition has no key field). Same-named fields merge into the
display file: CTLCTR (40A) fills the row-1 control line and CTLSCR (78A)
fills the row-21 line. Available (CTLSRC); definition staged (MENUCTL.pf in
_SUBPROGRAMS). Not a gate.

### 3.9 SYSTEM_DATE_RECORD (INVDAT)

Physical file INVDAT, input, externally described (UC), opened, CHAINed on
the literal key 1 (miss indicator 99 never tested) and closed at start. No
field of the record is consumed by the staged program (a dead read). Not a
gate. Definition Not found.

### 3.10 USER (no file access in this program)

The signed-in user is resolved by the controller's access check (SGM580),
which returns the internal user number (&INNBR, 5 0) passed as the screen
program's entry parameter INNUMB. The screen program uses INNUMB for the
default-school resolution and the per-school authorization (USER_SCHOOL);
the screen program itself performs no user-file lookup. SGM580 is staged in
_SUBPROGRAMS; its own file accesses are outside this module's scope.

## 4. Relationship Descriptions

- USER to USER_SCHOOL (one-to-many): one user has one access row per school;
  the rows carry the access level and the default flag.
- USER_SCHOOL to STORE (many-to-one): each access row's store number points
  at a school in the store table.
- USER_SCHOOL to BOOKING_REQUEST (one-to-zero-or-one): the user's
  default-flagged row pre-loads the school at open; every accepted entry uses
  a school that must be one of the user's rows.
- STORE to BOOKING_REQUEST (one-to-zero-or-one): the selected school must
  exist in the store table; the short name and description are taken from it.
- ORG_PAYER to BOOKING_REQUEST (one-to-zero-or-one): on the payer path the
  accepted entry carries the payer number and name; the payer is the identity
  of a repeat-booking organization.
- CUSTOMER to BOOKING_REQUEST (one-to-zero-or-one): on the customer path the
  accepted entry carries the first-time-booking organization's customer number
  and name.
- ORG_PAYER to CUSTOMER (one-to-one): the payer record's linked customer
  number (SPXAR#) points at the organization's customer record; it becomes the
  handoff customer number on the payer path.
- CUSTOMER to STUDIO_BOOKING_CUSTOMER (one-to-zero-or-one): a customer that
  already has a studio booking record appears in this file and is rejected on
  the customer path (key in by payer instead).
- USER to BOOKING_REQUEST (one-to-zero-or-many): one request per accepted
  entry by the signed-in user.
- MENU_CONTROL to BOOKING_REQUEST (one-to-zero-or-one): the control record is
  read once at start of every run.
- SYSTEM_DATE_RECORD to BOOKING_REQUEST (one-to-zero-or-one): the date record
  is read once at start of every run (not a gate, no field consumed).

## 5. Key Design Notes

- Read-only with respect to all master files: the staged screen program only
  CHAINs, SETLLs and READs; no UPDATE, INSERT or DELETE appears anywhere in
  the staged source. The studio booking records are created by SPM999 (not
  staged).
- The two entry paths are mutually exclusive (exactly one of payer number or
  customer number) and are resolved into one parameter set (BOOKING_REQUEST)
  before the handoff: the payer path derives the customer number from the
  payer record, the customer path derives the payer name from the customer
  name.
- The per-school authorization is enforced in the screen program on every
  pass by the USER_SCHOOL key (internal user number, store number); it is a
  second, data-level gate on top of the controller's SGM580 entry check.
- The default school is a derived value: the first default-flagged
  USER_SCHOOL row; there is no stored "current school" per user.
- The legacy payer master (SPMPAY) is declared but only referenced by
  commented-out code: the module's payer data lives in the organization payer
  master (SPMPAX).

## 6. Known Gaps and Migration Notes

- File definitions SPMPAX, SPMPAXL1/PAXL1 and INVDAT are not staged: field
  lists beyond the names referenced by this program (SPXNAM, SPXAR#, the
  SPMPAX payer key field, the PAXL1 key) and the full key structures are
  Unable to determine from source code.
- The staged CUSINF definition documents the type field CUTOUR (1A) as
  "Tourist (Y/N)", while the program requires the value '5' for an
  organization customer; the staged definition may not match the live file.
- The F-spec for SPMPAY is staged as '*PMPAY' (the leading character of the
  file name replaced by '*' in the sequence area); the exact live file name
  declared: Unable to determine from source code.
- SPM999 (the studio booking detail screen) and SPM064 (the payer search) are
  not staged: the booking creation and the payer search cannot be documented.
- The payer path's second organization chain (the ERR,04 branch) is
  unreachable as staged; the original two-file logic is partly preserved in
  the commented-out lines (RPG 167-168, 181) and the orphaned factor line
  (RPG 182).
- Migration to a relational schema would model USER_SCHOOL as a join entity
  between users and schools, ORG_PAYER as a payer table linked to CUSTOMER by
  the SPXAR# customer number, and STUDIO_BOOKING_CUSTOMER as an index of
  customers that already have studio bookings.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry); Business View v2 standard |

---

## 10. Validation Rules

All validations run in the screen program on every screen pass after EXFMT
(they are not gated on the accept key -- O11); a failure loads the message
onto the red error line (row 20), sets the affected field lock indicator,
and re-displays the screen. The field lock indicators (21 school, 22 payer,
23 customer) are cleared before each display pass (MOVEA '0000000' *IN,21
after every EXFMT; the error line is blanked at the same point).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | School/store exists | CHAIN TBLSTR by STR# | "School not valid, please check !" (ERR 7) | School (21) |
| V2 | User authorized for the school | CHAIN SCHUAL by (INNUMB, STR#) | "You're not authorised for transactions for SCHOOL specify!" (ERR 8) | School (21) |
| V3 | Payer or customer entered | both zero test | "Please input either by Payer Number or Customer Number only!" (ERR 1) | Payer and Customer (22, 23) |
| V4 | Not both entered | both non-zero test | "Input only allowed either by Payer or Customer Number only !" (ERR 6) | Payer and Customer (22, 23) |
| V5 | Payer exists (payer path) | CHAIN SPMPAX by PAYNUM | "Payer Number not exist, please check !" (ERR 2) | Payer (22) |
| V6 | Customer exists (customer path) | CHAIN CUSINF by CUS# | " Customer is not VALID, please check !" (ERR 3) | Customer (23) |
| V7 | Customer is organization type (customer path) | CUTOUR = '5' | "This is not Organization Customer, please check !" (ERR 4) | Customer (23) |
| V8 | No existing studio booking (customer path) | CHAIN PAXL1 by CUS#, a hit fails | " This customer has record in StudioBooking, key in by Payer!" (ERR 5) | Customer (23) |

After V8, the accept test runs: if Cmd 07 (KG) was not pressed, the screen
simply re-displays; if it was, the handoff parameters are resolved and
SPM999 is called. Cancel (Cmd 01 / KA) is handled before all of the above.
(The payer-path branch of ERR 4 is unreachable as staged -- O8.)

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Internal user number INNUMB (5 0) from the controller's SGM580 check; entry parameter of the screen program; SDS QUSER holds the job user id (never referenced) |
| School/store | STR# (3 0) on the screen; TBLSTR row (STSHRT short name, STRNAM description); defaulted from the first SCHUAL row with SCHDFS = 'Y' |
| Payer | PAYNUM (8 0) + PAYNAM (40A); SPMPAX row (SPXNAM, linked customer SPXAR#) |
| Linked organization customer | ECUS# (9 0) on the screen; the SPXAR# value taken on the payer path and passed as the customer number on accept |
| Customer | CUS# (9 0) + CUSNAM (44A); CUSINF row (CUNAME, CUTOUR type) |
| Booking identity | exactly one of (PAYNUM) or (CUS#); the mutual-exclusion pair (BR-005) |
| Run outcome | KEY3: 'KA' (cancel) or the return key from SPM999 |
| Booking request | the eight-parameter handoff to SPM999: CUS#, INNUMB, CUSNAM, SCHNAM, STR#, PAYNUM, PAYNAM, KEY3 |
| Menu control record | MENUCTL record read at start; same-named fields fill the screen control lines (O4) |

## 12. Database Analysis

The staged source reads eight files and writes none (SPMPAY is declared but
referenced only by commented-out code).

### 12.1 SPM990FM (display file)

Workstation display file (F-spec E WORKSTN, file reference SPM990FMCF). One
record: SCRN1 (the SCRN2 record is commented out at DSPF lines 12-13, and
the ROLLUP/ROLLDOWN commands attached to it are dead). The file-level PRINT
attribute is referenced by no output specification in the staged program;
REF(*LIBL/INVMST) points at an unrelated file (O10).

### 12.2 TBLSTR (store table)

Input, externally described, keyed by STRNUM (3 0). Chained by STR# at open
(after the default-school resolution, and again inside the DEFSCH
subroutine with the result untested) and on every screen pass (school
existence). On a hit STSHRT (8A) and STRNAM fill the screen names; on a miss
the names are blanked and the school is rejected. Definition staged
(TBLSTR.pf in _SUBPROGRAMS).

### 12.3 SCHUAL (user access level control)

Input, externally described, keyed by SCHNUM (5 0) + STRNUM (3 0). Two
accesses: at open, SETLL/READE by the internal user number to find the
default-flagged row (DEFSCH); on every pass, CHAIN by the key list
(INNUMB, STR#) as the per-school authorization. Referenced fields: STRNUM
(3 0), SCHDFS (1A, the 'Y' default flag). Definition staged (SCHUAL.pf in
_SUBPROGRAMS).

### 12.4 SPMPAX (organization payer master)

Input, externally described, keyed (chained by the payer number, 8 0).
Chained after the Cmd 02 payer search, and twice on the payer path of every
pass (the payer-existence check, then the unreachable organization check).
Referenced fields: SPXNAM (payer name), SPXAR# (9 0, the linked
organization customer number). Definition Not found (file definition not
staged).

### 12.5 SPMPAXL1 / PAXL1 (existing studio booking customer)

Input, externally described, keyed; the KRENAME F-spec (line 14) provides
the keyed view PAXL1. Chained by CUS# on the customer path: a hit rejects
the customer (ERR,5). Referenced fields: the customer number (the key field
name is Unable to determine from source code -- definition not staged).

### 12.6 CUSINF (common customer info)

Input, externally described, keyed by the customer number (CUCUSN). Chained
on the customer path. Referenced fields: CUNAME (44A), CUTOUR (1A; must be
'5' for an organization customer; the staged definition documents it as
"Tourist (Y/N)" -- see O12). Definition staged (CUSINF.pf in _SUBPROGRAMS).

### 12.7 SPMPAY (declared as '*PMPAY'; Non-YAMAHA payer master)

Input, externally described, keyed by SPPNUM (8 0). Declared in the file
specs (staged spelling '*PMPAY' -- staging artifact, O13) but referenced
only by commented-out lines (167-168) and one orphaned factor line (182).
Effectively dead. Definition staged (SPMPAY.pf in _SUBPROGRAMS).

### 12.8 MENUCTL (menu control file)

Input, externally described (unkeyed in the F-spec; the staged definition
has no key field), CHAINed on the literal key 1 at start (indicator 99 not
tested). Same-named CTLCTR / CTLSCR fields fill the screen control lines
(O4). Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS).

### 12.9 INVDAT (system date record)

Input, externally described (UC), OPEN/CHAIN(key 1, indicator 99 not
tested)/CLOSE at start. No field of the record is consumed by the staged
program (O5). Not a gate. Definition Not found.

### 12.10 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SPM990CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SPM990', ...) -> &INNBR, &USRLVL, &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no booking)
  |
  |  CALL SPM990 (&INNBR)
  v
SPM990 (screen loop)
  |  reads:  SPM990FM (display), MENUCTL (control lines), INVDAT
  |          (open/chain/close, no field consumed), SCHUAL (default school,
  |          per-school authorization), TBLSTR (school existence, names)
  |  writes: (none)
  |  calls:  DAT508 (date with century), DAT507 (DMY to YMD, result unused),
  |          SPM064 (payer search, Cmd 02), ARR830 (customer search, Cmd 03)
  |  on accept: CALL SPM999 (CUS#, INNUMB, CUSNAM, SCHNAM, STR#, PAYNUM,
  |             PAYNAM, KEY3)
  |  on SPM999 return: KEY3 = 'KA' -> end; other -> clear fields, re-display
  v
SPM999 (detail screen, not staged)
      -> studio booking creation:
         Unable to determine from source code
```

## 14. User Interface Analysis

Screen SPM990FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT(CS), MSGLOC(24),
PRINT attribute unused, REF(*LIBL/INVMST) unrelated -- O10). Key mapping:
*INKA = F1 = "Cmd 01 = Return", *INKB = F2 = "Cmd 02 = Payer Search",
*INKC = F3 = "Cmd 03 = Customer Srch", *INK = F7 = "Cmd 07 = Accept".
Green-screen title: 'Organization Studio Booking Entry'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SPM990' (col 2, white); CTLCTR control line (reverse video, col 18, from MENUCTL); 'Date:' (col 65); SCDATE 8Y0 dd/mm/yyyy (col 71, yellow high intensity) |
| 2 | title reverse video (col 18); 'Time:' (col 65); TIME named space (col 71, yellow high intensity) -- never written by the program (O7) |
| 4 | 'School / Store#.:' (col 2); STR# 3Y0 (col 20, EDTCDE(Z), cyan, reverse video + cursor under indicator 21); SCHNAM 8A (col 24) |
| 5 | SCHDES 40A school description (col 23, pink) |
| 7 | 'If Organization Booked Studio Before, Retrieve Record By Payer Number:' (col 2, underline, green) |
| 8 | 'Payer Number....:' (col 2); PAYNUM 8Y0 (col 20, EDTCDE(Z), yellow, reverse video + cursor under indicator 22); PAYNAM 40A (col 29, pink) |
| 9 | 'CustomerNumber..:' (col 2, blue); ECUS# 9Y0 (col 20, EDTCDE(Z)) |
| 11 | 'For First Time Booking Organization:' (col 2, underline, green) |
| 12 | 'Customer Number.:' (col 2); CUS# 9Y0 (col 20, EDTCDE(Z), reverse video + cursor under indicator 23); CUSNAM 40A (col 30) |
| 15-19 | 'Notes:' (col 2, high intensity reverse video, green); the yellow billing notes (monthly billing; DEBIT NOTE to be printed and sent from the 1st day of the following month; payment at the cashier against the DEBIT NOTE#; modes CASH, NETS, CHEQUE) |
| 20 | ERROR 60A message line (col 9, red, high intensity) |
| 21 | CTLSCR control line (col 3, from MENUCTL) |
| 22 | 'Cmd 01 = Return' (col 3); 'Cmd 02 = Payer Search' (col 30); 'Cmd 03 = Customer Srch' (col 59) |
| 23 | 'Cmd 07 = Accept' (col 66, red) |

Behaviour notes: KEEP and BLINK are set on the screen, so entered values
stay displayed across passes. The ROLLUP(88)/ROLLDOWN(89) commands have no
subfile to act on (SCRN2 is commented out) and are dead. Error indicators
are cleared after every EXFMT, so a corrected re-entry shows no stale locks.

## 15. Reports

This module produces no report of its own: the display file's PRINT
attribute is unused, and the program contains no printer file and no output
specifications other than the message table block (section 17). The output
of the module is the eight-parameter handoff to the detail program SPM999;
what SPM999 shows and writes (the studio booking record, and any debit note
preparation) is Unable to determine from source code (SPM999 not staged).
The on-screen notes instruct the user that the billing is on a monthly
basis and that the DEBIT NOTE must be printed and sent to the organization
from the first day of the following month, with payment at the cashier
against the DEBIT NOTE# in CASH, NETS or CHEQUE.

## 16. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM990CL | Access check (user group 'SCH', minimum level 1, program 'SPM990') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM990 | SPM990CL | The entry program (this module) | Available (SCSRC) -- staged with this module |
| DAT508 | SPM990 | Current system date with century for the screen header | Available (staged with real content in _SUBPROGRAMS) |
| DAT507 | SPM990 | Date format conversion (DMY to YMD at start; result unused) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | SPM990 | Payer selection (Cmd 02) | Not found |
| ARR830 | SPM990 | Customer alpha index search (Cmd 03) | Available (staged with real content in _SUBPROGRAMS) |
| SPM999 | SPM990 | Studio booking detail screen (accept handoff and repeat/end handling) | Not found |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM990FM | SPM990 | The entry screen (display file; also declares a PRINT attribute that no staged output specification references and a REF to the unrelated INVMST file) | Available (SCSRC) -- staged with this module |
| TBLSTR | SPM990 | Store table: school existence and name fill | Available; file definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| SCHUAL | SPM990 | User access level control: default school and per-school authorization | Available; file definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| SPMPAX | SPM990 | Organization payer master (payer validation, payer name, linked customer number) | Not found (file definition not staged) |
| SPMPAXL1 / PAXL1 | SPM990 | Existing studio booking customer table (keyed view PAXL1 chained by customer number) | Not found (file definition not staged) |
| CUSINF | SPM990 | Common customer info (customer existence, name, type) | Available; file definition staged (CUSINF.pf in _SUBPROGRAMS) |
| SPMPAY (declared as '*PMPAY') | SPM990 | Non-YAMAHA payer master: declared in the file specs, referenced only by commented-out code | Available; file definition staged (SPMPAY.pf in _SUBPROGRAMS) |
| MENUCTL | SPM990 | Control record read once at start | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM990 | System date record: OPEN/CHAIN(key 1)/CLOSE at start | Not found (file definition not staged) |

## 17. Error Handling

- Message presentation: all validation failures MOVEL the message from the
  ERR E-table (block at RPG lines 270-281; the 'O* T A B L E S' and '**'
  lines are the structural markers of the table section, not commented-out
  code) into the 60-char ERROR field shown red on row 20, then SETON the
  field lock indicator(s) and GOTO START. The message table holds 15 element
  slots but defines texts 1-8 only.
- Message inventory (verbatim, item number in parentheses): 1 "Please input
  either by Payer Number or Customer Number only!"; 2 "Payer Number not
  exist, please check !"; 3 " Customer is not VALID, please check !"; 4
  " This is not Organization Customer, please check !"; 5 " This customer
  has record in StudioBooking, key in by Payer!"; 6 "Input only allowed
  either by Payer or Customer Number only !"; 7 "School not valid, please
  check !"; 8 "You're not authorised for transactions for SCHOOL specify!".
  All eight are referenced, but the payer-path reference of 4 is unreachable
  as staged (O8).
- Utility-supplied text: none -- every message on this screen comes from the
  local E-table; SGM580's rejection presentation is its own (not staged
  here).
- Unchecked conditions: the MENUCTL chain sets indicator 99 without testing
  it; the INVDAT chain does the same; the TBLSTR chain inside the DEFSCH
  subroutine (line 267) is untested; there is no file-status or
  program-status handling anywhere in the RPG.
- Controller: no MONMSG and no return-code check around SGM580 or SPM990; a
  failed access check ends the run silently.
- Recovery: no data is written, so no recovery is required; every error path
  re-displays the screen with the input preserved.

## 18. Security

Layer 1 (menu entry): SGM580 with user group 'SCH', minimum access level 1,
program 'SPM990' -- its own name, so there is no cross-naming quirk like the
SWS556/SGM664 pattern seen in some sibling modules. Failure = silent end.
The signed-in user id is retrieved with RTVUSRPRF immediately before the
check. No batch job is involved (no SBMJOB, no MSGJOBQ); everything runs in
the user's interactive job.

Layer 2 (data scope): per-school authorization is enforced in the screen
program on every pass: the combination of the internal user number and the
selected school/store must have a row in the user access control file
(SCHUAL); on a miss the school field is locked with "You're not authorised
for transactions for SCHOOL specify!". Any school without an access row for
the user cannot be used for an organization studio booking by that user. The
menu-control chain is not a gate (its miss indicator is never tested).

Layer 3 (booking step): no password, ticket, or re-check in the staged
source; the detail program SPM999 is not staged, and its internal checks are
Unable to determine from source code.

Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU["Music School Administration menu S700"] --> CLP["SPM990CL"]
    CLP --> SGM580["SGM580 access check"]
    CLP --> RPG["SPM990 interactive RPG"]
    RPG --> DAT508["DAT508 date with century"]
    RPG --> DAT507["DAT507 date conversion, result unused"]
    RPG --> SPM064["SPM064 payer search, not staged"]
    RPG --> ARR830["ARR830 customer search"]
    RPG --> SPM999["SPM999 studio booking detail, not staged"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu invocation"] --> CL["SPM990CL CL wrapper"]
    CL --> R["SPM990 interactive RPG"]
    CL --> U1["SGM580 access check"]
    R --> F1["SPM990FM display screen"]
    R --> F2["MENUCTL control record"]
    R --> F3["INVDAT date record, unused read"]
    R --> F4["SCHUAL user school access"]
    R --> F5["TBLSTR store table"]
    R --> F6["SPMPAX organization payer master"]
    R --> F7["SPMPAXL1 / PAXL1 studio booking customers"]
    R --> F8["CUSINF common customer info"]
    R --> U2["Date helpers: DAT508, DAT507"]
    R --> U3["SPM064 payer search, not staged / ARR830 customer search"]
    R --> U4["SPM999 detail screen, not staged"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SPM990FM) with four recognized
  commands (Cmd 01 Return, Cmd 02 Payer Search, Cmd 03 Customer Srch,
  Cmd 07 Accept) and no subfile.
- Application logic: a single validated screen loop (SPM990) that turns user
  input into an accepted booking request (the eight-parameter handoff); all
  data access is read-only existence/authorization checking and display
  enrichment.
- Orchestration: the CL wrapper owns the access gate (SGM580) and passes the
  internal user number to the screen program. All of it runs in the user's
  interactive job.
- Detail: the studio booking itself is created in SPM999 (not staged):
  Unable to determine from source code.
- Lookup services: shared date utilities for the header; MENUCTL for the
  screen control lines; SPM064/ARR830 for the payer and customer searches.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.10 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single screen loop (281 staged lines, 66
  column-7 '*' comments, 0 column-7 '-' lines -- two of the '*' lines are
  the commented-out former payer lookup), eight file references, one
  subroutine (DEFSCH) and five utility calls. Complexity is low; the densest
  logic is the per-pass validation block (lines 111-208).
- The CL wrapper is the minimal Yamaha gate pattern (RTVUSRPRF, SGM580, IF
  cancel, CALL, ENDPGM) with no work-file or batch machinery.

### 23.2 Notable Patterns and Defects

- O1 (description vs menu name): the RPG header description is "Studio
  Booking Payment Screen" while the menu name and the screen title are
  "Organization Studio Booking Entry"; the staged description does not match
  the menu option it serves.
- O2 (unused CLP variables): &FLAG, &INCNTR, &NAME, &CMD and &STRNUM are
  declared and never used; the "Business Table" comment block (lines 25-27)
  has no code under it.
- O3 (SDS QUSER unused): the QUSER SDS field (254-263) is defined and never
  referenced; the user identity flows from the entry parameter INNUMB.
- O4 (MENUCTL chain populates the screen control lines): MENUCTL is CHAINed
  under the literal key 1 with failure indicator 99 (not tested) at start;
  same-named CTLCTR / CTLSCR fields merge into the display file's control
  lines (rows 1 and 21). The F-spec declares the file without a key and the
  staged definition has no key field; the chain key structure is Unable to
  determine from source code.
- O5 (dead INVDAT read + dead date): INVDAT is OPENed, CHAINed (key 1,
  indicator 99 not tested) and CLOSEd with no field consumed; the DAT507
  conversion result CURDTE is never referenced; the SETOF 10 that clears
  indicators 10-19 serves no later logic.
- O6 (undeclared program fields): TTIME (line 38) and CURDTE (line 45) are
  used without any D-spec in the staged member; they are not fields of any
  staged file definition (presumed to be fields of the unstaged INVDAT, or
  staging artifacts): Unable to determine from source code.
- O7 (Time area never filled): the display file's row-2 time area is the
  named space TIME (DSPF line 36). The TIME operation writes to TTIME (O6),
  not to a screen field named TIME, so the area displays blank on every
  pass. Cosmetic defect; as-coded.
- O8 (unreachable payer-path organization check + commented-out legacy
  lookup): the payer path chains SPMPAX twice with the same key; the
  payer-existence chain (ERR,2) runs first, so the "not Organization
  Customer" branch of the second chain (ERR,04) can never fire. The former
  payer-master lookup (CHAIN of the '*PMPAY' file, lines 167-168) and its
  end marker (line 181) are commented out, and line 182 is an orphaned
  factor line under indicator 88 (the display file's roll-up indicator,
  never set because no subfile exists).
- O9 (dead 'TA' branch): the KEY3 = 'TA' test (lines 240-243) follows the
  ENDIF of the 'KA' test, whose both arms GOTO, so it is never executed; as
  coded, every non-'KA' return from SPM999 clears the fields and re-displays.
- O10 (unrelated display-file reference + dead commands): the DSPF declares
  REF(*LIBL/INVMST) (an invoice master, unrelated to this module), HELP(95)
  and the file-level PRINT attribute, none of which is used; ROLLUP(88) and
  ROLLDOWN(89) have no subfile to act on (SCRN2 is commented out at lines
  12-13).
- O11 (validations run on every keypress): the accept-key test (NKG at line
  210) sits after all validations; only the KA (cancel) branch precedes
  them. A plain Enter on an invalid screen therefore raises errors even
  though the user did not request acceptance.
- O12 (customer type field mismatch): the staged CUSINF definition documents
  CUTOUR (1A) as "Tourist (Y/N)", but the program requires the value '5' for
  an organization customer; the staged definition may not match the live
  file, and the business meaning of '5' is Unable to determine from source
  code.
- O13 (staged file name artifact): the F-spec at line 11 is staged as
  F*PMPAY -- the leading character of the file name is replaced by a '*' in
  the sequence area; the commented-out code and the staged SPMPAY.pf
  indicate the file is SPMPAY. The exact live file name declared: Unable to
  determine from source code.
- O14 (staged-file marker bytes): 30 non-ASCII bytes in SPM990.RPG (invalid
  high bytes in the sequence-number area -- column 2 on 19 lines and column
  5 on 11 lines) are legacy SEU change marks. Per the fixed-format rule they
  do not make any line a comment: column 7 governs (281 lines, 66 col-7 '*'
  comments, 0 col-7 '-' lines). This document does not reproduce them.
- O15 (indicator hygiene): MOVEA '0000000' *IN,21 clears indicators 21-27
  after every EXFMT; 24-27 are never used.
- O16 (KRENAME F-spec): line 14 (F RSPMPAX KRENAME PAXL1) provides the keyed
  view PAXL1 of the SPMPAXL1 file; the view's key is the customer number
  (observed from the CHAIN PAXL1 by CUS# at line 196).

## Appendix A: Dependency Inventory

### A.1 Programs

| Program | Called from | Purpose | Availability |
|---|---|---|---|
| SPM990CL | Menu | CL controller (this module) | Available (SCSRC) -- staged with this module |
| SPM990 | SPM990CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| SGM580 | SPM990CL | Program access check ('SCH', minimum level 1, 'SPM990') | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT508 | SPM990 | Screen date with century | Available (staged with real content in _SUBPROGRAMS) |
| DAT507 | SPM990 | Date format conversion (result unused) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SPM064 | SPM990 | Payer selection (Cmd 02) | Not found |
| ARR830 | SPM990 | Customer alpha index search (Cmd 03) | Available (staged with real content in _SUBPROGRAMS) |
| SPM999 | SPM990 | Studio booking detail screen (accept handoff) | Not found |

### A.2 Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SPM990FM | SPM990 | Entry screen (display file) | Available (SCSRC) -- staged with this module |
| TBLSTR | SPM990 | Store table (school existence, names) | Available; definition staged (TBLSTR.pf in _SUBPROGRAMS) |
| SCHUAL | SPM990 | User access level control (default school, per-school authorization) | Available; definition staged (SCHUAL.pf in _SUBPROGRAMS) |
| SPMPAX | SPM990 | Organization payer master (payer validation, linked customer number) | Not found (definition not staged) |
| SPMPAXL1 / PAXL1 | SPM990 | Existing studio booking customer table (first-time-booking check) | Not found (definition not staged) |
| CUSINF | SPM990 | Common customer info (customer validation) | Available; definition staged (CUSINF.pf in _SUBPROGRAMS) |
| SPMPAY (declared as '*PMPAY') | SPM990 | Non-YAMAHA payer master (declared, commented-out references only) | Available; definition staged (SPMPAY.pf in _SUBPROGRAMS) |
| MENUCTL | SPM990 | Screen control lines | Available (CTLSRC); definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| INVDAT | SPM990 | System date record (unused read) | Not found (definition not staged) |

### A.3 Not-found summary

SPM999 (the studio booking detail screen -- the next half of this module's
flow), SPM064 (the payer search) and the file definitions SPMPAX,
SPMPAXL1/PAXL1 and INVDAT are not staged. Everything else this module calls
or reads is staged with real content or a staged definition (SGM580, DAT507,
DAT508 and ARR830 in _SUBPROGRAMS; TBLSTR, SCHUAL, CUSINF, SPMPAY and
MENUCTL definitions in _SUBPROGRAMS).

## Appendix B: Source Code Listing

Per the build standard for this batch, the full staged text is reproduced
in the staged source folder rather than embedded here:

### B.1 Source File Index

| File | Type | Staged Path |
|---|---|---|
| SPM990CL.CLP | CL | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990CL.CLP |
| SPM990.RPG | RPG | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990.RPG |
| SPM990FM.DSPF | DSPF | 01_SOURCE_FILE\SPM990CL_Organization_Studio_Booking_Entry\SPM990FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard | Notes |
|---|---|---|---|
| 1.0 | earlier project sessions | Original technical prompt series (RPG-Reverse-Engineering-Prompt.md, prompt-user-stories.txt, DB2_ERD_Generation_Prompt.md, prompt-convert-logical-v2.txt) | Superseded by v2 for this batch |
| 2.0 | December 2026 | BUSINESS_VIEW_PROMPT.md (v2 Business View) + S601_S765_DOC_BUILD_INSTRUCTIONS.md sections 1-10 | Business View v2: menu name as title, no RPG field names in prose, markdown-only build (mermaid blocks, no images, no docx), ASCII-only, "Unable to determine from source code." rule, fixed-format col-7 comment rule (this module: 281 lines, 66 col-7 '*', 0 col-7 '-') |

## Appendix D: Program Call Matrix

### D.1 Outbound calls

| Target | Caller | Kind | Notes |
|---|---|---|---|
| SGM580 | SPM990CL | Outbound call | Program access check ('SCH', minimum level 1, 'SPM990') |
| SPM990 | SPM990CL | Outbound call | Interactive entry program (this module); receives the internal user number |
| DAT508 | SPM990 | Outbound call | Screen date with century |
| DAT507 | SPM990 | Outbound call | Date format conversion (DMY to YMD); the result is never used |
| SPM064 | SPM990 | Outbound call | Payer selection (Cmd 02). Program Not found in staging |
| ARR830 | SPM990 | Outbound call | Customer alpha index search (Cmd 03) |
| SPM999 | SPM990 | Outbound call | Studio booking detail screen; receives the eight handoff parameters and returns the key. Program Not found in staging |

No SBMJOB and no MSGJOBQ in this module: the screen and the handoff run
synchronously in the user's interactive job.

### D.2 File I/O

| File | Program(s) | Access |
|---|---|---|
| SPM990FM | SPM990 | EXFMT SCRN1 (single record) |
| MENUCTL | SPM990 | CHAIN (key 1) at start |
| INVDAT | SPM990 | OPEN / CHAIN (key 1) / CLOSE at start |
| TBLSTR | SPM990 | CHAIN (default school, per-pass school check; one untested chain inside DEFSCH) |
| SCHUAL | SPM990 | SETLL + READE (user number) in DEFSCH; CHAIN (key list user + school) on every pass |
| SPMPAX | SPM990 | CHAIN (payer number) after Cmd 02 and twice on the payer path |
| SPMPAXL1 / PAXL1 | SPM990 | CHAIN (customer number) on the customer path |
| CUSINF | SPM990 | CHAIN (customer number) on the customer path |
| SPMPAY ('*PMPAY') | SPM990 | declared; referenced only by commented-out lines |

Total CALL statements traced: 2 in SPM990CL (SGM580, SPM990) and 5 in
SPM990 (DAT508, DAT507, SPM064, ARR830, SPM999), all synchronous; no
asynchronous job submission.
