# SFC763 -- Maintain CPC/CVC Class

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S671 |
| Menu name | Maintain CPC/CVC Class |
| Entry program (CLP) | SFC763CL |
| Interactive program | SFC763 (OPM RPG, fixed format) |
| Display file | SFC763FM |
| Batch program / submitted job | NONE -- this module never submits a job |
| Programs called out for the real work | SFC765 (class-control search), SFC764 (class control maintenance) -- both Not found (no staged source) |
| Source staged folder | 01_SOURCE_FILE\SFC763CL_Maintain_CPCCVC_Class |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | not rendered (markdown-only build) | section 5.2 (and section 8, wiki section 5) |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | not rendered (markdown-only build) | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | not rendered (markdown-only build) | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | not rendered (markdown-only build) | section 9A (embedded ERD) and section 12.5 |

No rendered images are produced for this module (markdown-only build). No
.docx output and no mermaid.ink calls were made.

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

This module implements the "Maintain CPC/CVC Class" menu option (S671). It is
an interactive, single-panel class picker and gate-keeper for licensee/satellite
class control. The panel (headed "Maintain Licensee Class Control" on the
screen, "Liceesee Class Control Maintenance" in the program header -- sic) has
one keyable field, the class number, and three ways of obtaining a class:

- typing the class number;
- stepping through the class-control list (file SFRFCL) with the Roll Up key
  (next record, wrapping at the end) and the Roll Down key (previous record,
  wrapping at the last record);
- pressing Cmd 02 (ViewClassInControl), which calls the class-control search
  program SFC765 and takes back the class number the operator chose.

On Cmd 07 (Accept) the program runs four checks against the class master file
SFRCLS: the class number must be present, the class must exist, the class must
not carry the being-voided status 'V', and the class must not have ended (end
date not zero and not later than the date captured when the panel was opened).
A failure writes one of four messages to the red error line, puts the cursor
back in the class number field and redisplays.

When a class is accepted -- and also when the search returns a class, without
any of those checks -- the program calls SFC764, the class control maintenance
program, with the class number and the operator's internal user number. That
program is where the class-control record is actually maintained; its source is
not staged. After it returns, the panel is shown again, so the operator can
work through a run of classes. Cmd 01 (Return) ends the module.

Authorisation and job behaviour, stated explicitly:

- **Authorisation pattern: SGM580.** The CL controller reads the signed-on user
  id (RTVUSRPRF) and calls SGM580 with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL
  &PRGNM &CANCOD &STRNUM &SPELVL) where &MINLVL = 1 and **&PRGNM = 'SFC763'**.
  There is no GETUSR call in this controller, and there is **no cross-naming
  quirk**: the program name passed to the authority check is the same as the
  interactive program that is subsequently called (unlike, for example, the
  SGM664CL pattern that passes 'SWS556'). If &CANCOD is not 'OK' the controller
  jumps to END, so an unauthorized user sees no panel and no message.
- **No batch job.** The controller contains no SBMJOB, no job-queue lookup
  (MENU16/OPTIONS 8228), no MSGJOBQ call, no OVRDBF and no spooled output.
  Everything -- authority check, panel, licensee class reads, the search and the
  maintenance program -- runs inside the user's interactive job.

The module writes nothing: all three disk files are declared input-only and are
only ever read.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SFC763CL.CLP | 31 | 01_SOURCE_FILE\SFC763CL_Maintain_CPCCVC_Class\SFC763CL.CLP |
| SFC763.RPG | 133 | 01_SOURCE_FILE\SFC763CL_Maintain_CPCCVC_Class\SFC763.RPG |
| SFC763FM.DSPF | 54 | 01_SOURCE_FILE\SFC763CL_Maintain_CPCCVC_Class\SFC763FM.DSPF |

Not staged anywhere in 01_SOURCE_FILE (verified by name search): **SFC764**
(class control maintenance program), **SFC765** (class-control search program),
the physical or logical file definitions of **SFRFCL** and **SFRCLS**. All
behaviour of those four objects is "Unable to determine from source code."

### 1.2 Scope

In scope: the CL controller, the interactive program, the display file, the
authority hand-off, the roll and search mechanics, the four acceptance checks and
the handover to the maintenance program -- all as traceable from the three
staged members.

Out of scope, marked "Unable to determine from source code." wherever it would
otherwise be asserted: what SFC764 does with a class; what SFC765 lists, how it
filters by user, and how the operator interacts with it; the record layouts,
keys and full status domains of SFRFCL and SFRCLS; SGM580's internal
presentation of a refused user; the expansion of the menu terms CPC and CVC.

## 2. Program Overview

### 2.1 SFC763CL.CLP (CL controller, 31 lines)

| Attribute | Value |
|---|---|
| Function | Authority gate, then run the interactive program; nothing else |
| Type | OPM CL program (no PGM-level monitoring, no cleanup section) |
| Authorization | SGM580 with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); &MINLVL = 1, &PRGNM = 'SFC763'; ends if &CANCOD *NE 'OK' |
| GETUSR variant | Not used by this controller |
| Files | none (no OVRDBF, no work file, no printer file) |
| Commands / programs | RTVUSRPRF, CALL SGM580, CALL SFC763, GOTO/ENDPGM only |
| Batch submission | none: no SBMJOB, no JOBQ lookup, no MSGJOBQ |

Declared variables (line numbers of the staged CLP): &FLAG (char 1, line 4),
&INCNTR (dec 8, value 0, line 5), &MINLVL (dec 1 0, value 1, line 6), &NAME
(char 30, line 7), &INNBR (dec 5, value 0, line 8), &CMD (char 1, line 9),
&STRNUM (dec 3 0, line 10), &SPELVL (dec 1 0, line 11), &ASUSR (char 10, line
12), &PRGNM (char 8, value 'SFC763', line 13), &USRLVL (dec 1 0, line 14),
&CANCOD (char 2, line 15).

Three of them are never used after declaration: &FLAG, &NAME, &CMD (and
&INCNTR, which is not even referenced by the two calls). The controller returns
&INNBR -- filled by SGM580 -- to the interactive program as its only parameter.

### 2.2 SFC763.RPG (interactive program, 133 lines)

| Attribute | Value |
|---|---|
| Function | Single panel loop: obtain a class number, validate it against the class master, hand it to SFC764 |
| Type | OPM RPG (fixed format). Header written 14 Mar 2014 by TEECH; change notes 060215, 200516, 231017 by TAYLH |
| Display file | SFC763FM (F-spec: type C, designation F, externally described, WORKSTN) |
| Other files | MENUCTL (input, full procedural, externally described, DISK -- no keyed-access marking), SFRFCL (input, keyed), SFRCLS (input, keyed). All input-only; nothing is written |
| Calls | DAT508 (screen date with century), DAT507 (date format conversion), SFC765 (search), SFC764 (maintenance) |
| Program status data structure | SDS with QPROG, QPARMS, QJOBN, QUSER -- none of the four is referenced in the calculations (observation O21) |
| Message table | E-spec ERR: 1 entry per record, 15 entries, 60 characters each, comment "ERROR MESSAGE"; four entries initialized after the "**" compile-time data divider |
| Output specifications | none (the only O lines are two comment lines, 127-128) |
| Column audit | 133 lines; 34 lines with '*' in column 7 (all comments); 0 lines with '-' in column 7 (no commented-out code) |

H-spec header block (lines 1-11, shown with the five leading blanks and the
column-5 marker byte removed -- the exact bytes are in Appendix B.2; note the
misspelling "Liceesee" in the source):

    H****************************************************************
    H* Program Name : SFC763
    H* Written By   : TEECH
    H* Written On   : 14 Mar 2014                                   *
    H* Description  : Liceesee Class Control Maintenance            *
    H*---------------------------------------------------------------*
    H* Date    Name   Description                                    *
    H* 060215  TAYLH  Recompile due to SFRCLS add fields             *
    H* 200516  TAYLH  Add fields in SFRCLS(SFCLLV, SFCLCC)           *
    H* 231017  TAYLH  Issue err if class status='V'                  *

There are no active H-spec entries (every line of the header block has '*' in
column 7), so the program compiles with default OPM RPG options.

F-specifications (lines 12-15, leading blanks removed; exact bytes in
Appendix B.2):

    FSFC763FMCF  E                    WORKSTN
    FMENUCTL IF  E                    DISK
    FSFRFCL  IF  E           K        DISK
    FSFRCLS  IF  E           K        DISK

Entry parameter list:

| # | RPG field | Type | Origin | Use |
|---|---|---|---|---|
| 1 | INNUMB | numeric 5 0 | CLP &INNBR (returned by SGM580) | Passed straight to SFC765 (line 55) and SFC764 (line 118); never used for any decision in this program |

### 2.3 SFC763FM.DSPF (display file, 54 lines)

24 x 80 (DSPSIZ(24 80 *DS3)), CHGINPDFT, MSGLOC(24), PRINT, ROLLUP(88),
ROLLDOWN(89). One record format, SCRN1, with CF01, CF02, CF07 and KEEP. Two
header constants ('SFC763' and the title), the two menu control fields
(CTLCTR, CTLSCR, both referencing MENUCTL by REFFLD), the date and time block,
the red error line (ERROR, 60A, row 19 col 11), the label 'Class#..:', the
single input field CLS# (8Y 0, EDTCDE(Z), yellow, with reverse-image and
cursor-positioning highlights driven by indicator 21) and the output course
unit CRSU (8A, pink). Full layout, field table and key map are in section 14.

The title is coded as two adjacent constants -- '    Maintain Licensee Class
Contro-' at row 2 column 18, continued on the next keyword line by 'l     '. The
first string is left unterminated and the '&' continuation marker that this DDS
idiom normally uses is not coded, and the hyphen is part of the source text, so
the panel title as built reads "Maintain Licensee Class Contro-l" (observation
O14).

## 3. Functional Specification

### 3.1 Purpose

Let an authorized licensee/satellite administration user select exactly one
class and hand it to the class control maintenance program, with a small set of
guard rails (class present, class exists, class not being voided, class not
already ended). See the Business Rules Wiki (embedded as section 8, section 1)
for the purpose statement in business language.

### 3.2 The panel

One screen (SFC763FM, 24 x 80). Program reference 'SFC763' and the licensee
system name at the top, the date and clock time at the top right, "Class#..:"
with the keyable class number and the course unit beside it, a red error line,
the underlined menu control line near the bottom, and the three command legends
"Cmd 01 = Return", "Cmd 02 = ViewClassInControl" and "Cmd 07 = Accept".

### 3.3 User commands

| Cmd | Key indicator tested | On-screen prompt | Action |
|---|---|---|---|
| Cmd 01 | *INKA (line 50) | 'Cmd 01 = Return' | Branch to END: set on the return indicator and hand back to the controller, which then ends. No cleanup, no job, no message |
| Cmd 02 | *INKB (line 53) | 'Cmd 02 = ViewClassInControl' | CALL SFC765 with (INNUMB, CLS#); if the returned class number is 0, redisplay; otherwise branch to ADDREC and CALL SFC764 |
| Cmd 07 | *INGK (line 114) | 'Cmd 07 = Accept' | Run the four acceptance checks; if all pass, CALL SFC764 with (CLS#, INNUMB), then redisplay |
| Roll Up | indicator 88 (line 65, DDS ROLLUP(88)) | (no on-screen legend) | READ next SFRFCL record (wrapping to the first record at end of file); put its class number and course unit on the panel |
| Roll Down | indicator 89 (line 76, DDS ROLLDOWN(89)) | (no on-screen legend) | READP previous SFRFCL record (wrapping to the last record at beginning of file); put its class number and course unit on the panel |

The display file defines exactly three command functions (CF01, CF02, CF07) and
the two roll keys; the program tests exactly those five indicators. The screen
legends "Cmd 01/02/07" are the project's names for the F1/F2/F7 keys, and this
document uses the same convention: KA = Cmd 01 = F1, KB = Cmd 02 = F2, KG = Cmd
07 = F7. The program tests no other key: no exit is possible through any key
other than Cmd 01.

### 3.4 What the module does with the class number

- Accept (Cmd 07) with a valid class: SFC764 is called with the class number
  and the internal user number. The maintenance program does the work; nothing
  in this module changes, and no result is examined when it returns.
- Search (Cmd 02) that returns a class: the same call to SFC764 is made, but
  the four acceptance checks are bypassed entirely.
- Roll keys: they only decorate the panel. They never call anything and never
  validate anything.
- Every route ends back at the panel; only Cmd 01 leaves it.

### 3.5 Cancel behaviour

Cmd 01 sets the return indicator and the program returns. The controller falls
through to ENDPGM. Nothing needs cleaning up: the module creates no work file,
sets no file or printer override, spools nothing and submits no job. If the
authority check fails at the very start, the user is never shown anything at all
(observation O9 in section 23 and BR-002).

## 4. Logical Application Structure

### 4.1 CL controller SFC763CL (step sequence)

1. DCL twelve variables; &MINLVL = 1, &INCNTR = 0, &INNBR = 0, &PRGNM =
   'SFC763'.
2. RTVUSRPRF RTNUSRPRF(&ASUSR): read the signed-on user id.
3. CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
   &STRNUM &SPELVL): the authority check. The literal 'SCH' is the user-group
   argument; &MINLVL is the minimum access level (1); &PRGNM is the program name
   being authorized ('SFC763').
4. IF COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END)): silent refusal.
5. CALL PGM(SFC763) PARM(&INNBR): the panel; control returns here when the
   operator presses Cmd 01.
6. END: ENDPGM. No message, no job, no override removal.

### 4.2 Interactive program SFC763 (structure, with staged line numbers)

**Start-up (lines 26-43)**

1. *ENTRY PLIST: receive INNUMB (5 0).
2. Z-ADD *ZERO to CLS# (29): the panel class number starts empty.
3. CHAIN MENUCTL with the literal key '1', not-found indicator 99 (31): loads the
   system name and screen text shown on the panel header and control line. The
   99 result is never tested (observation O1).
4. CALL 'DAT508' returning SCDATE (34-35): today's date with century, for the
   panel date field.
5. TIME into TTIME (36): a 6-digit time field that the panel does not use -- the
   screen shows the DDS TIME built-in instead (observation O3).
6. CALL 'DAT507' with SCDATE, 'DMY' and 'YMD' (38-42) then Z-ADD OTDATE to
   CURDTE (43): the same date as an 8-digit year-month-day number, which is the
   value used by the ended-class test.
7. Note: start-up runs once. Neither the header date nor CURDTE is refreshed
   inside the screen loop (observations O2, O9).

**Screen loop (tag START, line 45)**

1. EXFMT SCRN1 (46): display and wait for a command key.
2. MOVEA '0000000' to *IN starting at indicator 21 (47): clears indicators
   21-27; only 21 is ever used.
3. MOVEL *BLANKS to ERROR (48): clears the previous refusal.
4. Cmd 01 (KA) -> GOTO END (50).
5. Cmd 02 (KB) group (53-62): CALL 'SFC765' PARM INNUMB, PARM CLS#; if CLS#
   equals 0 -> GOTO START; otherwise -> GOTO ADDREC.
6. Roll Up (88) group (65-74): SETOF 55; READ SFRFCL with indicator 55; if 55 is
   on (end of file) then CLS# = 0, SETLL SFRFCL on CLS# (i.e. to the start of
   the file) and READ again; then, unconditionally, CLS# = SFFCLS, CRSU =
   SFFCRU and GOTO START.
7. Roll Down (89) group (76-85): SETOF 55; READP SFRFCL with indicator 55; if 55
   is on (beginning of file) then CLS# = *HIVAL, SETGT SFRFCL on CLS# (i.e. past
   the last record) and READP again; then, unconditionally, CLS# = SFFCLS, CRSU =
   SFFCRU and GOTO START.
8. Acceptance checks, which every non-roll, non-Cmd 01 pass reaches:
   - CLS# = *ZERO -> ERROR = ERR,1, SETON 21, GOTO START (87-91).
   - CHAIN SFRCLS on CLS# with indicator 99 (93); 99 on -> ERROR = ERR,2, SETON
     21, GOTO START (94-98).
   - 99 off (class found, 99-112): CRSU = SFFCRU (100, from the SFRFCL buffer --
     observation O4); if SFCSTS = 'V' -> ERROR = ERR,4, SETON 21, GOTO START
     (101-105); if SFCCED is not 0 and SFCCED is less than or equal to CURDTE ->
     ERROR = ERR,3, SETON 21, GOTO START (106-111).
9. If Cmd 07 (KG) is not set -> GOTO START (114).
10. Tag ADDREC (115): CALL 'SFC764' PARM CLS#, PARM INNUMB (116-118), then GOTO
    START (119).
11. Lines 121-123 (if CLS# is not zero, GOTO START) are unreachable: both routes
    into ADDREC leave through the GOTO at line 119, and the non-Accept route
    leaves at line 114 (observation O6).
12. Tag END (125): SETON LR; the program returns.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The operator chooses menu option "Maintain CPC/CVC Class"; SFC763CL starts.
2. SFC763CL checks the operator with SGM580 (group 'SCH', minimum level 1,
   program 'SFC763'). Any result other than 'OK' ends the run with no screen and
   no message.
3. SFC763 chains the menu control record (key '1') for the header and control
   text, gets today's date (DAT508) and converts it to a year-month-day number
   (DAT507), then displays the panel.
4. The operator types a class number, uses the Roll Up / Roll Down keys to step
   through the class-control list, or presses Cmd 02 to search.
5. Cmd 02: SFC765 is called with the user number and the current class number
   and returns the selected class number. Zero redisplays the panel; any other
   value jumps straight to step 8 (the acceptance checks are skipped).
6. Any other key (including Cmd 07): the program checks that the class number is
   present, that the class exists in the class master, that it is not being
   voided, and that it has not ended. On any failure it shows the matching
   message, highlights the class number field and redisplays.
7. If Cmd 07 was not the key pressed, the program redisplays: the checks above
   run on every pass, so the operator can also "test" a typed number with an
   unrelated key.
8. Cmd 07 (or a successful search) calls SFC764 with the class number and the
   internal user number. What that program does is not in staged source.
9. Control returns to the panel (step 4); the operator repeats for the next
   class.
10. Cmd 01 ends the program and the controller. No job is submitted at any point
    and nothing is spooled.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Not rendered (markdown-only build); this mermaid source is the deliverable.

```mermaid
flowchart TD
    A["Menu option S671 Maintain CPC/CVC Class"] --> B["SFC763CL starts"]
    B --> C["RTVUSRPRF then SGM580 with group SCH, minimum level 1, program SFC763"]
    C --> D{"Cancel code is OK"}
    D -- "no" --> E["End silently: no panel, no message, no job"]
    D -- "yes" --> F["CALL SFC763 with the internal user number"]
    F --> G["Chain MENUCTL on key 1, read date with DAT508 and DAT507"]
    G --> H["EXFMT panel: class number, course unit, error line"]
    H --> I{"Which key was pressed"}
    I -- "Cmd 01 KA" --> J["SETON LR and return; controller ends"]
    I -- "Cmd 02 KB" --> K["CALL SFC765 with user number and class number"]
    K --> L{"Class number returned is not zero"}
    L -- "no" --> H
    L -- "yes" --> Q["Tag ADDREC: CALL SFC764 with class number and user number"]
    I -- "Roll Up indicator 88" --> M["READ next SFRFCL record, wrap to first at end"]
    M --> N["Class number and course unit from that record"]
    N --> H
    I -- "Roll Down indicator 89" --> O["READP previous SFRFCL record, wrap to last at start"]
    O --> P["Class number and course unit from that record"]
    P --> H
    I -- "Cmd 07 KG or any other key" --> R{"Class number present"}
    R -- "no" --> S["Message 01 blank class number"]
    R -- "yes" --> T["CHAIN SFRCLS on the class number"]
    T --> U{"Class found"}
    U -- "no" --> V["Message 02 class does not exist"]
    U -- "yes" --> W{"Status is V, being voided"}
    W -- "yes" --> X["Message 04 record being voided"]
    W -- "no" --> Y{"End date not zero and not later than the session date"}
    Y -- "yes" --> Z["Message 03 class is ENDED"]
    Y -- "no" --> AA{"Cmd 07 KG was pressed"}
    AA -- "no" --> H
    AA -- "yes" --> Q
    S --> H
    V --> H
    X --> H
    Z --> H
    Q --> H
```

## 6. Decision Logic

Conditions exactly as written in the staged source; the line numbers refer to
SFC763.RPG unless marked CLP.

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | CLP line 23: &CANCOD *NE 'OK' | GOTO END: controller ends, no panel, no message, no job |
| D2 | Line 50: KA on | GOTO END: return indicator on, program ends |
| D3 | Line 53: KB on | Enter the search group (54-62) |
| D4 | Line 57: CLS# = 0 after CALL SFC765 | GOTO START (nothing chosen, redisplay) |
| D5 | Line 59-60: CLS# not 0 after the search | GOTO ADDREC (hand over without the acceptance checks) |
| D6 | Line 65: indicator 88 on | SETOF 55; READ SFRFCL (67) |
| D7 | Line 68-70: indicator 55 on after READ | CLS# = 0; SETLL SFRFCL on CLS#; READ SFRFCL again |
| D8 | Lines 71-73 (unconditional after the roll-up group) | CLS# = SFFCLS; CRSU = SFFCRU; GOTO START |
| D9 | Line 76: indicator 89 on | SETOF 55; READP SFRFCL (78) |
| D10 | Line 79-81: indicator 55 on after READP | CLS# = *HIVAL; SETGT SFRFCL on CLS#; READP SFRFCL again |
| D11 | Lines 82-84 (unconditional after the roll-down group) | CLS# = SFFCLS; CRSU = SFFCRU; GOTO START |
| D12 | Line 87: CLS# IFEQ *ZERO | ERROR = ERR,1; SETON 21; GOTO START |
| D13 | Line 93-94: CLS# CHAIN SFRCLS, indicator 99 on | ERROR = ERR,2; SETON 21; GOTO START |
| D14 | Line 99: indicator 99 off (class found) | CRSU = SFFCRU; run the status and end-date tests |
| D15 | Line 101: SFCSTS IFEQ 'V' | ERROR = ERR,4; SETON 21; GOTO START |
| D16 | Line 106-107: SFCCED IFNE 0 ANDLE CURDTE | ERROR = ERR,3; SETON 21; GOTO START |
| D17 | Line 114: NKG (Cmd 07 not pressed) | GOTO START (redisplay) |
| D18 | Line 114 fall-through: KG on | Tag ADDREC: CALL SFC764 PARM CLS#, PARM INNUMB; GOTO START |
| D19 | Line 121: CLS# IFNE *ZERO | GOTO START -- dead code, unreachable (observation O6) |

Notes on two source idioms that matter for the table above:

- The function-key branches are written as `C   <ind>   DO` ... `ENDDO` / `END`
  groups (lines 53, 65, 76, 94, 99). Every group ends with a GOTO, so no group
  ever iterates: the construct is being used as an if-block. If the controlling
  indicator is off, the group is skipped (observation O16).
- The end-date test is a paired extended conditional: `SFCCED IFNE 0` immediately
  followed by `SFCCED ANDLE CURDTE`. Both must hold for the refusal, i.e. a class
  with no end date recorded (zero) is never refused on this rule.

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_AUTH | SGM580 cancel code 'OK' | STARTUP |
| CLP_AUTH | SGM580 cancel code not 'OK' | END (silent) |
| STARTUP | menu control chained (or not), date prepared | SCREEN |
| SCREEN (awaiting key) | Cmd 01 (KA) | END (return indicator on) |
| SCREEN | Roll Up (88) | ROLL_FORWARD -> SCREEN |
| SCREEN | Roll Down (89) | ROLL_BACKWARD -> SCREEN |
| SCREEN | Cmd 02 (KB), search returns 0 | SCREEN (unchanged) |
| SCREEN | Cmd 02 (KB), search returns a class | MAINTENANCE (checks skipped) |
| SCREEN | Cmd 07 (KG), a check fails | SCREEN (message + class number highlighted) |
| SCREEN | Cmd 07 (KG), all checks pass | MAINTENANCE |
| SCREEN | any other key, a check fails | SCREEN (message + class number highlighted) |
| SCREEN | any other key, all checks pass | SCREEN (checks are silent when they pass) |
| MAINTENANCE | SFC764 returns | SCREEN (same class number still displayed) |
| END | return indicator set | CLP ENDPGM |

## 8. Business Rules

# Maintain CPC/CVC Class

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | Menu option "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 |
Screen SFC763FM
Version 2.0 | December 2026

This wiki states, in business terms, every rule that the staged source of the
"Maintain CPC/CVC Class" module enforces, and every place where it enforces
nothing at all. It is written for business analysts, testers and
modernisation designers, not for programmers: no RPG field names, no
indicator numbers and no file names are used in the rule statements. The
technical traceability for each rule is in the Complete Functional
Specification for this module.

---

## About This Document

**What this module is.** One green-screen panel ("Maintain Licensee Class
Control") that lets an authorized user point at one licensee/satellite class
and hand that class to the class-control maintenance program. This module
finds the class, checks that the class may be worked on, and passes it on. It
does not itself change any class data.

**Source basis.** Three staged members, read end to end:

| Member | Type | Lines |
|---|---|---|
| SFC763CL | CL controller | 31 |
| SFC763 | OPM RPG (fixed format) interactive program | 133 |
| SFC763FM | OPM display file | 54 |

**What is not provable from source.** The two programs this module calls to do
the real work -- the class-control search program (SFC765) and the class
control maintenance program (SFC764) -- are not staged anywhere in
01_SOURCE_FILE, and the physical layouts of the class-control list, the
licensee class master and the menu control file are not staged. Anything
about their internal behaviour is marked "Unable to determine from source
code." rather than guessed.

**Reading conventions.** Rule numbers (BR-nnn) are stable within this wiki and
are referenced from the User Stories and the functional specification. Where a
key on the screen is quoted, the on-screen legend is quoted exactly ("Cmd 01 =
Return", "Cmd 02 = ViewClassInControl", "Cmd 07 = Accept").

---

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

---

## 1. System Overview

The module is the menu route for maintaining the class-control record of a
single licensee/satellite class ("CPC/CVC Class" in menu terms; the panel
itself is headed "Maintain Licensee Class Control" and the program header
calls it "Liceesee Class Control Maintenance").

The panel has exactly one keyable field: the class number. Everything else on
it is display-only: the licensee system name, the system date and time, the
course unit that belongs to the class shown, a red error line and the two
menu control lines.

The user reaches a class in one of three ways:

- typing the class number directly;
- stepping through the class-control list with the Roll Up and Roll Down keys;
- pressing Cmd 02 (ViewClassInControl), which calls a separate search program
  that returns the class the operator picked.

Once a class number is on the panel, Cmd 07 (Accept) checks it -- the class
must exist, must not be in the process of being voided, and must not have
already ended -- and then calls the class control maintenance program for that
class. When that program returns, the panel is shown again, so the operator
can work through a run of classes without leaving the module. Cmd 01 (Return)
closes it.

Nothing in this module writes to a file. The class-control list and the
licensee class master are both opened read-only; all updating is inside the
maintenance program, which is outside this module.

The whole module runs interactively in the user's own job. No batch job is
submitted, no report is printed and no work is queued.

---

## 2. How to Access This Module

| Step | What happens |
|---|---|
| 1 | The user chooses menu option S671 "Maintain CPC/CVC Class". |
| 2 | The controller takes the signed-on user id and asks the shared school-user authority program to check it, as an education/school user (user group 'SCH'), minimum level 1, for program 'SFC763'. |
| 3 | If the authority check does not come back with 'OK', the module ends immediately: no panel, no message, no explanation. |
| 4 | On 'OK', the controller passes the internal user number it was given to the interactive program, which shows the panel and stays on it until Cmd 01. |

The signed-on user's own IBM i object authority to the programs, the screen
and the licensee class files is a second, separate gate that this module does
not control.

---

## 3. User Stories

The full stories, with acceptance criteria, are in the User Stories document
for this module (SFC763-User-Stories.md).

| ID | Story |
|---|---|
| US-001 | Open the Maintain CPC/CVC Class panel as an authorized user |
| US-002 | Move through the class-control list with the Roll Up and Roll Down keys |
| US-003 | Use View Class In Control (Cmd 02) to pick the class from a list |
| US-004 | Have the class checked before it is accepted |
| US-005 | Hand the class to the class control maintenance program with Cmd 07 |
| US-006 | Return from the module (Cmd 01) with nothing left running |

---

## 4. Business Rules

### BR-001: Entry is restricted to authorized school (education) users

Before anything is shown, the signed-on user is checked against the shared
school-user authority program as an education user (user group 'SCH') with a
minimum user level of 1, for program 'SFC763'. Only a check that returns the
result 'OK' lets the module continue.

The minimum level required is the lowest one (1); the module asks for no
special or store-level permission beyond that.

### BR-002: A rejected user sees nothing at all

If the authority check returns anything other than 'OK', the controller ends
straight away. No panel is displayed, no message is sent to the user and no
job is started. From the operator's point of view the menu option simply does
nothing. Whether the authority program itself shows an explanation is outside
this module: Unable to determine from source code.

### BR-003: The panel header names the licensee system from the menu control record

When the panel is prepared, the module reads one menu control record (using
the fixed key value 1) and shows its system name at the top of the panel and
its screen text on the bottom control line. If that record cannot be read,
the module does not report it and does not stop; the two control lines are
simply left without their values.

### BR-004: The header date is captured once, when the panel is first prepared

The date shown at the top right of the panel is fetched once, before the panel
is first displayed, and is not refreshed afterwards; the clock time next to it
is refreshed every time the panel is shown. The same one-time date value is
also the "today" used by the ended-class test (BR-009, BR-010).

### BR-005: The class number is the only thing the user can type

The panel offers one keyable field, the class number (up to 8 digits). Every
other value on the panel -- system name, date, time, course unit, error line,
control lines -- is display-only. The screen itself applies no format, range
or value test to the class number; all tests are made when a command key is
pressed.

### BR-006: A class number must be present to Accept

Pressing Cmd 07 (Accept) with no class number on the panel is refused with
"Class# cannot be blank !" and the cursor is thrown back to the class number
field. The same test also rejects the value 0, because the class number is
held as a number and a blank keying result is zero.

### BR-007: The class must exist in the licensee class master

The class number on the panel is looked up in the licensee class master. If
there is no such class, the module refuses with "Class# is not exist, please
check !" and the cursor is thrown back to the class number field.

### BR-008: A class that is being voided cannot be worked on

If the class's status is the voided-in-progress status 'V', the module refuses
with "Class record BEING VOIDED......." and the cursor is thrown back to the
class number field. This is the newest rule in the program (change note
231017).

### BR-009: A class that has already ended cannot be worked on

If the class carries an end date (the end date is not zero) and that end date
is the same as, or earlier than, today's date, the module refuses with
"Class# is ENDED, please check !" and the cursor is thrown back to the class
number field. A class with no end date recorded (zero) is treated as never
ending and is allowed through.

### BR-010: The "today" used for the ended-class test is the date the panel was opened

The comparison date is fixed once at the start of the session (BR-004) and is
never recomputed. A panel left open across midnight is therefore tested
against the previous day. This is a minor precision defect, not a business
rule change.

### BR-011: Roll Up steps forward through the class-control list, and wraps

The Roll Up key reads the next record of the class-control list and puts that
record's class number on the panel, together with its course unit. When the
end of the list is reached, the module wraps round to the first record, so the
operator can keep pressing the key in a circle.

### BR-012: Roll Down steps back through the class-control list, and wraps

The Roll Down key reads the previous record of the class-control list and puts
that record's class number and course unit on the panel. When the start of the
list is reached, the module wraps round to the last record.

Note on direction: as coded, Roll Up moves forward through the list and Roll
Down moves back, which is the opposite of the way operators normally read
"roll up" (towards earlier records) and "roll down". Reported as found.

### BR-013: Rolling follows the list's own position, not the typed class number

Rolling never repositions the list to the class number that is on the panel.
The list keeps its own read position from the last roll, so the first Roll Up
after entering the module returns the first record of the list, whatever
number the operator had typed. A class number typed by the operator and a roll
key pressed immediately afterwards therefore do not connect.

### BR-014: The course unit shown beside the class number comes from the class-control list

The course unit in pink next to the class number is filled from the
class-control list record. After a roll operation that is the record just
rolled to. After the operator types a class number and presses a key other
than a roll key, the value shown is still whatever the class-control list
record last held -- for a session in which no roll key has been pressed, that
is blank. The class master record that the module checks is not used to fill
this display.

### BR-015: View Class In Control (Cmd 02) searches the class-control list

Cmd 02 calls a separate search program, passing it the operator's internal
user number and the class number currently on the panel; the search program
returns the class number the operator selected (zero when nothing was
selected). What the search shows, and how it limits the classes offered to
this operator, is outside this module: Unable to determine from source code.

### BR-016: A class found by the search goes straight to maintenance, unchecked

When the search returns a class number other than zero, the module jumps
directly to the handover to the class control maintenance program. The blank,
does-it-exist, being-voided and already-ended checks (BR-006 to BR-009) are
made only on the Cmd 07 route, so a class reached through the search is not
re-tested by this module.

### BR-017: Accept hands a checked class to the class control maintenance program

When Cmd 07 is pressed and all four checks pass, the module calls the class
control maintenance program with two values: the class number and the
operator's internal user number. What that program does to the class-control
record -- and what it shows or asks -- is outside this module: Unable to
determine from source code.

### BR-018: The module itself never changes class data

The class-control list and the licensee class master are both opened read-only
and are only ever read. The module writes, updates, adds and deletes nothing.
All maintenance happens inside the called program (BR-017).

### BR-019: The panel comes back after the maintenance program finishes

After the maintenance program returns -- whether it changed anything or not --
the panel is shown again with the same class number on it, and the operator
can continue. The module keeps the panel's previous appearance on screen, so
the redisplay is fast and does not flash.

### BR-020: Return is the only key that ends the module

Cmd 01 (Return) ends the interactive program at any point, with no confirmation
and no cleanup, because the module holds nothing: no work file, no printed
output, no queued job, no file overrides. No other key is tested by the
program, and the screen defines no other command key, so the module stays open
however many other keys the operator presses.

### BR-021: Everything runs in the user's own job

The authority check, the panel, the reads of the licensee class files, the
search and the maintenance program all run inside the interactive job. There
is no job submission, no job queue lookup and no "job queued" notification
anywhere in this module.

---

## 5. Process Flow

Narrative:

1. Menu option S671 starts the controller.
2. The controller checks the user (education group, level 1, program 'SFC763').
   Not 'OK' -> end silently.
3. The interactive program reads the menu control record (key 1) for the header
   and footer text, reads today's date once, and shows the panel.
4. The operator either types a class number, rolls through the class-control
   list (Roll Up = next record with wrap; Roll Down = previous record with
   wrap), or presses Cmd 02 to search.
5. Cmd 02 route: the search returns a class number. Zero -> panel again.
   Otherwise -> go straight to step 8.
6. Cmd 07 route: the module checks the class number is present, the class
   exists, is not being voided and has not ended. Any failure -> red message,
   cursor back to the class number, panel again.
7. All four checks pass -> step 8.
8. The class control maintenance program is called with the class number and
   the operator's internal user number.
9. It returns -> panel again (step 4), so a run of classes can be worked
   through.
10. Cmd 01 -> the interactive program ends and the controller ends. Nothing is
    submitted, nothing is printed.

```mermaid
flowchart TD
    A["Menu option S671 Maintain CPC/CVC Class"] --> B["Controller starts and checks the user"]
    B --> C{"Authority result is OK"}
    C -- "no" --> D["End silently: no panel, no message"]
    C -- "yes" --> E["Read menu control record and today date, show panel"]
    E --> F{"Which key"}
    F -- "Cmd 01 Return" --> G["End module, nothing left running"]
    F -- "Roll Up" --> H["Read next class-control record, wrap at end"]
    F -- "Roll Down" --> I["Read previous class-control record, wrap at last"]
    H --> E
    I --> E
    F -- "Cmd 02 ViewClassInControl" --> J["Search program returns a class number"]
    J --> K{"A class was selected"}
    K -- "no" --> E
    K -- "yes" --> P["Call class control maintenance program"]
    F -- "Cmd 07 Accept" --> L{"Class number present"}
    L -- "no" --> M["Class number cannot be blank, cursor back to class number"]
    L -- "yes" --> N{"Class exists, not being voided, not ended"}
    N -- "no" --> O["Show the matching refusal, cursor back to class number"]
    M --> E
    O --> E
    N -- "yes" --> P
    P --> E
```

---

## 6. Validation Rules

All validation happens when a command key is pressed; nothing is tested while
the operator is keying.

| # | Test | Result when it fails | Which route |
|---|---|---|---|
| V1 | Authority check for the signed-on user | Module ends silently, no panel | Before the panel |
| V2 | Class number present (not blank, not zero) | "Class# cannot be blank !" | Cmd 07 only |
| V3 | Class exists in the licensee class master | "Class# is not exist, please check !" | Cmd 07 only |
| V4 | Class is not being voided (status 'V') | "Class record BEING VOIDED......." | Cmd 07 only |
| V5 | Class end date is zero, or later than the session date | "Class# is ENDED, please check !" | Cmd 07 only |

Every failure behaves the same way: the refusal is written to the red error
line, the class number field is highlighted and the cursor is placed back in
it, and the panel is shown again. The previous error message is cleared each
time the panel is prepared, so an old refusal can never be mistaken for a new
one.

There is no validation at all on the Cmd 02 search route (BR-016), and no test
of the search program's result beyond "is the returned class number zero".

---

## 7. Data Entities

| Business object | Where it lives | How this module uses it |
|---|---|---|
| Licensee/satellite class control record (the CPC/CVC class entry being maintained) | Class-control list file SFRFCL (definition not staged) | Read only: roll through it, take the class number and course unit from it |
| Licensee class (the class master) | File SFRCLS (definition not staged) | Read only: existence, status and end-date checks |
| Menu control record | File MENUCTL (partially staged) | Read once, key 1: supplies the header system name and the bottom control line |
| Course unit | Course unit code held on the class-control record | Display only, next to the class number |
| Authorized user | Resolved by the shared authority program | Internal user number passed to the search and maintenance programs |
| Maintenance request | No file: two values in memory (class number, internal user number) | Passed to the class control maintenance program |
| Refusal message | Built-in message table (15 places, 4 used) | Shown on the red error line |

The entity names, keys and relationships between these objects are set out in
the ERD document for this module.

---

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| SGM580 | School-user authority check ('SCH', level 1, 'SFC763') | Available (shared utility, staged source) |
| SFC763 | The interactive panel itself, called by the controller | Available (this module) |
| DAT508 | Today's date with century, for the panel header | Available (shared utility) |
| DAT507 | Date format conversion (display date to year-month-day) | Available (shared utility) |
| SFC765 | View Class In Control search, returns the selected class number | Not found (no staged source) |
| SFC764 | Class control maintenance program, called with the class number and user number | Not found (no staged source) |

### Database Files Used

| File | Use | Read/write |
|---|---|---|
| SFC763FM | The panel | Display only |
| MENUCTL | Header system name and bottom control line | Read only |
| SFRFCL | Class-control list (roll up / roll down, class number and course unit) | Read only |
| SFRCLS | Licensee class master (existence, status, end date) | Read only |

No printer file, no work file and no data queue is used by this module.

---

## 9. Security and Authorization

- **Front gate:** one call to the shared school-user authority program, as
  education group 'SCH', minimum level 1, program name 'SFC763'. This is the
  only authorization decision inside the module. A non-'OK' result ends the
  module with no message.
- **Inside the panel:** none. The interactive program never re-checks the
  user's level, and it does not restrict which licensee or which school a class
  belongs to: any class number the operator can think of is checked against the
  whole licensee class master.
- **Pass-through:** the operator's internal user number is handed to the search
  program (Cmd 02) and to the maintenance program (Cmd 07). Any licensee-by-
  licensee restriction is therefore enforced -- or not enforced -- inside those
  two programs, which are not staged: Unable to determine from source code.
- **Platform authority:** normal IBM i object authority to the programs, the
  display file and the two licensee class files still applies and is not
  managed here.

---

## 10. Error Messages

The panel has one red error line (row 19). The four messages below are the
complete message set of this module; all four are used, and the table holds
eleven unused places.

| # | Message, exactly as stored | Raised when | Follow-up |
|---|---|---|---|
| 1 | "Class# cannot be blank !" | Accept with no class number | Cursor back to class number |
| 2 | "Class# is not exist, please check !" | Class number not in the licensee class master | Cursor back to class number |
| 3 | "Class# is ENDED, please check !" | Class end date is today or earlier | Cursor back to class number |
| 4 | "Class record BEING VOIDED......." | Class status is 'V' | Cursor back to class number |

Each message is stored with leading blanks, so the four refusals start at
slightly different columns on the error line.

Messages the module does **not** produce: no refusal message when the menu
control record cannot be read, no message when the authority check fails, no
message when the search program returns nothing, and no confirmation after the
maintenance program has been called.

---

## 11. Known Gaps and Business Risks

| # | Gap or risk | Impact |
|---|---|---|
| G1 | The Cmd 02 search route skips all four class checks (BR-016) | A class that is blank-in-name-only, non-existent, being voided or already ended can be handed to the maintenance program through the search without this module objecting. Whether the maintenance program makes the same checks is unknown (not staged). |
| G2 | The maintenance program is called after every Accept, and the module has no notion of "add" versus "change" | The module cannot tell the operator what the maintenance program did; there is no success or failure return value tested after the call. |
| G3 | No licensee/school restriction inside the module | Any authorized user may attempt any class number. Data scoping, if it exists, depends entirely on the two unstaged programs. |
| G4 | The course unit shown beside a typed class number is stale (BR-014) | The operator can see a course unit that does not belong to the class number in front of them. |
| G5 | Roll keys ignore the typed class number (BR-013) | The first Roll Up after entering the module jumps to the first record of the list, which can be far from the class the operator was looking at. |
| G6 | Roll Up / Roll Down directions are reversed from the usual convention (BR-011, BR-012) | Operators stepping the "wrong way" can miss classes; wrap-around makes it hard to tell where the list starts. |
| G7 | The session date is captured once (BR-010) | A panel open across midnight tests the end date against yesterday. |
| G8 | A failed menu control read is silent (BR-003) | The header can be blank, which makes it impossible to prove which system the operator was in from a screen print. |
| G9 | Authority refusal is silent (BR-002) | Help desk cannot tell "not authorized" from "program broken". |
| G10 | No dead-time protection: nothing is written by this module | Any damage window is entirely inside the maintenance program; this module cannot log who pointed at which class. |

---

## 12. Considerations for Modernisation

- **Replace the three ways of reaching a class with one.** Typed number, roll
  keys and the search all arrive at the same place, but only one of them is
  checked and only two of them fill the course unit consistently. A single
  searchable class list, with the class and its course unit always read
  together, removes G4, G5 and G6 and makes G1 structurally impossible.
- **Move the four checks into the handover step.** Blank / exists / being
  voided / ended must apply to every route, including the search route, and
  the checks should run against the record that is about to be changed, not
  against a value captured at panel open time.
- **Make the return from the maintenance program meaningful.** The current
  design has no status coming back, so a modern replacement should return a
  result (updated, unchanged, rejected, locked) and show it.
- **Decide the authorization question explicitly.** Today the module knows the
  operator's internal user number but uses it only as a pass-through
  parameter. Modernisation should state which licensees a given user may
  maintain, and enforce it before the class is displayed, not inside an
  undocumented called program.
- **Keep the read-only contract.** This module is a safe place to put a new
  user interface: it changes nothing, so it can be re-pointed at a new
  maintenance service without data-migration risk.
- **Retire the silent failure modes** (authority refusal, missing menu control
  record) with real messages; they are cheap to fix and remove two of the
  reported "the option did nothing" support cases.
- **Naming:** the menu says "CPC/CVC Class", the panel says "Maintain
  Licensee Class Control" and the program header says "Liceesee Class Control
  Maintenance". The expansion of CPC and CVC is not stated anywhere in the
  staged source: Unable to determine from source code. A modern screen set
  should pick one business name for the object.

## 9. User Stories

# Maintain CPC/CVC Class

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 | Screen
SFC763FM
Version 2.0 | December 2026

Every story below is traced from the staged source of the module (the CL
controller, the interactive program and the display file). Behaviour that the
source does not prove -- principally what the two called programs, the class
search and the class control maintenance programs, do -- is stated as
"Unable to determine from source code." rather than assumed.

---

## Metadata

| Field | Value |
|---|---|
| Module | Maintain CPC/CVC Class (S671) |
| Primary Program | SFC763 (OPM RPG, 133 staged lines) |
| Controller | SFC763CL (CL, 31 staged lines) |
| Display file | SFC763FM (24 x 80, one record format) |
| Called out for the real work | SFC765 (View Class In Control search), SFC764 (class control maintenance) -- both Not found (no staged source) |
| Batch job | None: the module never submits a job |
| Menu | Music School Administration, option S671 "Maintain CPC/CVC Class" (option number not confirmed from source) |
| Business Area | Licensee / Satellite operations -- class control |
| Primary Users | Licensee and satellite administration users (school user group 'SCH', minimum access level 1) |
| Data written by this module | Nothing: all files are read-only |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC763CL.CLP, SFC763.RPG, SFC763FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the class control panel (with the entry access check) |
| Epic 2: Getting To The Right Class | US-002, US-003 | Rolling through the class-control list; searching with View Class In Control |
| Epic 3: Accepting A Class For Maintenance | US-004, US-005 | The four checks before acceptance; handing the class to the maintenance program |
| Epic 4: Leaving The Module | US-006 | Return, and what is (not) left behind |

---

## How to Access This Module

The module is reached from the Music School Administration menu as option
"Maintain CPC/CVC Class" (S No 671; option number not confirmed from source).
The controller checks the signed-on user with the shared school-user authority
program before anything is displayed: education/school group 'SCH', minimum
access level 1, program name 'SFC763'. A result other than 'OK' ends the
module silently -- no panel and no message.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Maintain CPC/CVC Class (S671) | SFC763CL |

Panel once open (green-screen headings, exactly as coded): 'SFC763' at row 2
column 2, the licensee system name at row 1 column 18, the title "Maintain
Licensee Class Control" at row 2 column 18, "Date:" and the date at the top
right, "Time:" and the time below it, the "Class#..:" label at row 9 column 22
with the keyable class number next to it and the course unit in pink beside
that, a red error line at row 19, the control line at row 21, and the command
legends at row 22: "Cmd 01 = Return", "Cmd 02 = ViewClassInControl" and, in
red, "Cmd 07 = Accept".

---

## Epic 1: Access

---

### US-001 | Open the Maintain CPC/CVC Class Panel

**As a** licensee or satellite administration user,
**I want to** open the "Maintain Licensee Class Control" panel,
**so that** I can select one class and open its class control record for
maintenance.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed on and choose menu option "Maintain CPC/CVC Class", then
  my user id is checked with the shared school-user authority program as group
  'SCH', minimum level 1, program 'SFC763'.
- Given that check returns anything other than 'OK', then the module ends
  immediately and nothing is displayed by this module; any explanation the
  operator sees comes from the authority program itself: Unable to determine
  from source code.
- Given the check passes, then the panel is displayed with the licensee system
  name and the bottom control line taken from the menu control record (key
  value 1), the date captured once at open time, and the clock time.
- Given the menu control record cannot be read, then no message is issued and
  the panel is still displayed, with those two control lines without their
  values.
- Given the panel is displayed, then the class number field is the only field
  I can key in, and no data has been changed by merely opening the module.
- Given I open the panel and press no command key, then the module keeps
  showing the panel; there is no time-out and no automatic exit.

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-005, BR-021 --
Business Rules Wiki section 4.

#### User Interface

**Screen:** SFC763FM, record SCRN1, 24 rows by 80 columns, with the Roll Up and
Roll Down keys enabled, the panel kept on screen between passes so that
redisplay does not flicker, and the panel marked printable although nothing in
this module prints.

Row 1: 'SFC763' (col 2, white), system name (col 18, reverse image), "Date:"
(col 65) and the century-inclusive date (col 71, yellow, high intensity).
Row 2: title "Maintain Licensee Class Control" (col 18), "Time:" (col 65) and
the time (col 71, yellow). Row 9: "Class#..:" (col 22), the class number field
(col 32, 8 digits, zero-suppressed display, yellow) and the course unit (col
42, pink). Row 19: the 60-character red error line. Row 21: the control line
(underlined). Row 22: "Cmd 01 = Return" (col 2), "Cmd 02 =
ViewClassInControl" (col 29), "Cmd 07 = Accept" (col 65, red, high intensity).

---

## Epic 2: Getting To The Right Class

---

### US-002 | Step Through The Class-Control List With The Roll Keys

**As a** licensee or satellite administration user,
**I want to** step class by class through the class-control list,
**so that** I can work along a run of classes without having to remember their
numbers.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given the panel is displayed, then pressing the Roll Up key puts the next
  class number from the class-control list in the class number field and the
  course unit belonging to that record beside it.
- Given the end of the class-control list is reached, then Roll Up wraps round
  and shows the first record of the list.
- Given the panel is displayed, then pressing the Roll Down key puts the
  previous class number and its course unit on the panel.
- Given the start of the class-control list is reached, then Roll Down wraps
  round and shows the last record of the list.
- Given I have typed a class number and then press a roll key, then the roll
  starts from the list's own position, not from the number I typed; the first
  roll after entering the module shows the first record of the list.
- Given the list is empty or a read fails, then no message is shown: the class
  number field simply keeps or receives the last value read from the list.
- Given a roll key has been used, then the class number on the panel is a real
  class-control entry, but the four acceptance checks are not run at that
  point; they only run on Accept.

Note on direction: Roll Up moves forward through the list and Roll Down moves
back, which is the opposite of the usual reading of those two keys (Business
Rules BR-011, BR-012). Reported exactly as the source behaves.

**Business Rules Covered:** BR-011, BR-012, BR-013, BR-014 -- Business Rules
Wiki section 4.

---

### US-003 | Pick The Class With View Class In Control (Cmd 02)

**As a** licensee or satellite administration user,
**I want to** search for the class instead of typing or scrolling for it,
**so that** I can find the right class quickly when I do not know its number.

**Priority:** P1 -- Should Have | **Confidence:** Medium

#### Acceptance Criteria

- Given the panel is displayed, then pressing Cmd 02 ("Cmd 02 =
  ViewClassInControl") calls the class-control search program, passing it my
  internal user number and the class number currently on the panel.
- Given the search returns zero (nothing chosen), then the panel is redisplayed
  unchanged and nothing else happens.
- Given the search returns a class number, then that number is placed on the
  panel and the module hands the class straight to the class control
  maintenance program -- the blank / exists / being-voided / already-ended
  checks are not run on this route.
- Given the search program is running, then what it lists, how it filters the
  classes for my user and whether it can be cancelled: Unable to determine from
  source code (the search program is not staged).
- Given the search route was used, then the course unit beside the class number
  is whatever the class-control list last supplied, because this module does
  not refresh it from the search result.

**Business Rules Covered:** BR-015, BR-016, BR-014 -- Business Rules Wiki
section 4.

---

## Epic 3: Accepting A Class For Maintenance

---

### US-004 | Have The Class Checked Before It Is Accepted

**As a** licensee or satellite administration user,
**I want to** be told when the class I pointed at cannot be maintained,
**so that** I do not waste time trying to maintain a class that is missing,
being voided or already finished.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 07 (Accept) with no class number on the panel, then I see
  "Class# cannot be blank !" on the red line, the class number field is
  highlighted, the cursor is put back in it and the class is not sent for
  maintenance.
- Given I press Cmd 07 with a class number that is not in the licensee class
  master, then I see "Class# is not exist, please check !" and the same
  follow-up.
- Given I press Cmd 07 with a class whose status is the being-voided status,
  then I see "Class record BEING VOIDED......." and the same follow-up.
- Given I press Cmd 07 with a class whose end date is today or earlier, then I
  see "Class# is ENDED, please check !" and the same follow-up.
- Given the class has no end date recorded, then it counts as not ended and is
  allowed through.
- Given the checks pass, then no success message is shown; the class is simply
  sent for maintenance.
- Given the panel has been open since before midnight, then "today" for the
  ended-class test is still the date the panel was opened.
- Given an earlier refusal is on the screen and I press a key that passes, then
  the old refusal is cleared before the panel is shown again.

**Business Rules Covered:** BR-005, BR-006, BR-007, BR-008, BR-009, BR-010 --
Business Rules Wiki section 4.

---

### US-005 | Hand The Class To The Class Control Maintenance Program

**As a** licensee or satellite administration user,
**I want to** open the chosen class's class control record for maintenance
from this panel,
**so that** I can change it without hunting for another menu option.

**Priority:** P0 -- Must Have | **Confidence:** Medium

#### Acceptance Criteria

- Given Cmd 07 is pressed and all four checks pass, then the class control
  maintenance program is called with the class number and my internal user
  number.
- Given Cmd 02 returns a class number, then the same maintenance program is
  called with the same two values, without the four checks being run first.
- Given the maintenance program returns, then the panel is shown again with the
  class number still on it, so I can carry straight on with the next class;
  the panel keeps its previous appearance instead of being rebuilt.
- Given the maintenance program changes (or refuses to change) the class, then
  this module reports nothing about the outcome and tests no return value; what
  the program actually does is Unable to determine from source code.
- Given I have been working in the module, then it has itself written, updated
  or deleted no class data: every file it opens is read-only.

**Business Rules Covered:** BR-016, BR-017, BR-018, BR-019 -- Business Rules
Wiki section 4.

---

## Epic 4: Leaving The Module

---

### US-006 | Return From The Module With Nothing Left Running

**As a** licensee or satellite administration user,
**I want to** leave the module with one key at any point,
**so that** I can be sure nothing has been started, printed or queued behind
my back.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 ("Cmd 01 = Return") at any point, then the panel closes,
  the controller ends and I am back at the menu.
- Given I leave with Cmd 01, then no confirmation is asked for, because the
  module holds nothing to lose: no work file, no override, no printed output.
- Given I leave at any point, then no batch job was ever submitted by this
  module and no "job queued" message was ever sent.
- Given I press a key that is not Cmd 01, Cmd 02, Cmd 07, Roll Up or Roll Down,
  then the module does not treat it as an exit: the panel is redisplayed (with
  the acceptance checks run if the class number is present).
- Given the maintenance program was the last thing called, then Cmd 01 still
  works normally after returning from it.

**Business Rules Covered:** BR-019, BR-020, BR-021 -- Business Rules Wiki
section 4.

---

## Known Gaps and Business Risks

| # | Gap or risk | Affects |
|---|---|---|
| G1 | The Cmd 02 search route goes straight to maintenance without the four checks (US-003 vs US-004) | A class that is missing, being voided or already ended can reach the maintenance program |
| G2 | No outcome is reported after the maintenance program runs (US-005) | Operators cannot tell whether anything changed; no support trail |
| G3 | The course unit beside a typed class number can belong to a different class (US-002, US-003) | Wrong-looking data on screen next to the class being maintained |
| G4 | Roll keys ignore the typed class number, and the two roll directions are reversed from convention (US-002) | Missed classes in a run; operator confusion |
| G5 | The ended-class test uses the date the panel was opened (US-004) | A class that ends today can still be opened on a panel left open overnight |
| G6 | No licensee/school restriction inside the module; the user number is only passed through (US-001, US-005) | Any authorized user can attempt any class; protection, if any, is inside unstaged programs |
| G7 | A missing menu control record, a refused authority check and an empty search result are all silent (US-001, US-003) | "The option did nothing" support cases with no diagnostic |
| G8 | The screen shows no legend for the two roll keys and no legend for what happens after Accept | Trainability of the panel |

---

## Considerations for Modernisation

- **One route to a class, with the same checks on every route.** The panel's
  three ways of arriving at a class (typed number, roll keys, search) produce
  three different levels of checking and two different levels of data
  freshness. A single class picker that always reloads the class and its course
  unit together closes G1, G3 and G4 in one change.
- **Report the outcome of the maintenance step.** The story that matters to
  the operator -- "did the class change?" -- is currently unanswered. A
  returned status should be shown on the panel.
- **Say why access was refused.** Two of the three silent paths (authority
  refusal, missing menu control record) are one-line fixes with a large support
  benefit.
- **Scope the class list to the user's licensees explicitly**, and state in the
  design whether that scoping belongs in the panel or in the picker service.
- **Preserve the good parts:** the module writes nothing, so it can be lifted
  onto a new front end without touching data; and it keeps the operator in the
  panel between classes, which is the workflow users actually want when they
  maintain a run of classes.
- **Naming:** "CPC/CVC Class" (menu), "Maintain Licensee Class Control"
  (screen) and "Liceesee Class Control Maintenance" (program header) describe
  the same thing three ways, and the expansion of CPC and CVC is nowhere in the
  staged source: Unable to determine from source code.

## 9A. Embedded ERD (Business View)

# Maintain CPC/CVC Class

## Entity Relationship Diagram (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S671 | "Maintain CPC/CVC Class" | Programs SFC763CL / SFC763 | Screen
SFC763FM
Version 2.0 | December 2026

This ERD shows the business objects that the Maintain CPC/CVC Class module
touches, the keys it uses to move between them, and -- just as important --
which of them have no staged physical definition. No attribute is shown unless
the staged program or the staged display file actually refers to it.

---

## Table of Contents

1. Entity Overview
2. ERD Diagram
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes

---

## 1. Entity Overview

| # | Entity | Physical file | Staged? | Role in this module |
|---|---|---|---|---|
| 1 | USER | none (resolved by the shared authority program) | n/a | Operator identity; internal user number passed to the search and maintenance programs |
| 2 | MENU_CONTROL | MENUCTL | Definition partially staged | Supplies the panel header system name and the bottom control line; read once on key value 1 |
| 3 | LICENSEE_CLASS_CONTROL | SFRFCL | Not staged | The class-control list the operator rolls through; source of the class number and course unit shown on the panel |
| 4 | LICENSEE_CLASS | SFRCLS | Not staged | Licensee class master; checked for existence, void-in-progress status and end date |
| 5 | COURSE_UNIT | not referenced by file in this module | Not staged | Course unit code held on the class-control record and shown beside the class number |
| 6 | CLASS_CONTROL_MAINTENANCE_REQUEST | none (in-memory parameter pair) | n/a | The handover to the class control maintenance program: class number plus internal user number |
| 7 | REFUSAL_MESSAGE | none (in-program message table) | n/a | The four refusals shown on the red error line |
| 8 | PANEL_HEADER_TEXT | none (panel fields fed from MENU_CONTROL) | n/a | The system name at the top of the panel and the control line at the bottom |

Entities 6 and 7 are program-local: they exist only while the panel is open and
are not stored anywhere by this module.

---

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`. This is a
> markdown-only build: the mermaid source below is the deliverable.

```mermaid
erDiagram
    MENU_CONTROL ||--|| PANEL_HEADER_TEXT : "read once on key value 1"
    USER ||--o{ CLASS_CONTROL_MAINTENANCE_REQUEST : "raises"
    LICENSEE_CLASS ||--o{ LICENSEE_CLASS_CONTROL : "class number"
    COURSE_UNIT ||--o{ LICENSEE_CLASS_CONTROL : "course unit code"
    LICENSEE_CLASS ||--o{ CLASS_CONTROL_MAINTENANCE_REQUEST : "identified by class number"
    REFUSAL_MESSAGE ||--o| CLASS_CONTROL_MAINTENANCE_REQUEST : "refused with"

    MENU_CONTROL {
        char SYSTEM_NAME_40 "CTLNAM not used here"
        char SYSTEM_NAME_CENTERED_40 "CTLCTR panel header line"
        char SCREEN_TEXT_78 "CTLSCR panel control line"
        char SHORT_NAME_10 "CTLSHT not used here"
    }
    LICENSEE_CLASS_CONTROL {
        numeric CLASS_NUMBER_8 "SFFCLS class number, rolled through"
        char COURSE_UNIT_8 "SFFCRU course unit shown on panel"
    }
    LICENSEE_CLASS {
        numeric CLASS_NUMBER_KEY "chain key, field name not staged"
        char CLASS_STATUS "SFCSTS V means being voided"
        numeric CLASS_END_DATE_8 "SFCCED yyyymmdd, 0 means no end date"
        char ADDED_FIELD_1 "SFCLLV history note only, unused here"
        char ADDED_FIELD_2 "SFCLCC history note only, unused here"
    }
    COURSE_UNIT {
        char COURSE_UNIT_CODE_8 "code only, no file in this module"
    }
    USER {
        char USER_ID_10 "signed-on user id"
        numeric INTERNAL_USER_NUMBER_5 "returned by the authority program"
        numeric USER_LEVEL_1 "minimum level 1 required"
    }
    CLASS_CONTROL_MAINTENANCE_REQUEST {
        numeric CLASS_NUMBER_8 "class handed to the maintenance program"
        numeric INTERNAL_USER_NUMBER_5 "operator who raised it"
    }
    REFUSAL_MESSAGE {
        numeric MESSAGE_NUMBER "1 to 4 of 15 places"
        char MESSAGE_TEXT_60 "shown on the red error line"
    }
    PANEL_HEADER_TEXT {
        char SYSTEM_NAME_SHOWN "row 1 of the panel"
        char CONTROL_LINE_SHOWN "row 21 of the panel"
    }
```

Cardinality note: the class-number link between LICENSEE_CLASS and
LICENSEE_CLASS_CONTROL is drawn one-to-many only in the sense that every
class-control record carries a class number and every accepted class number
must exist in the class master. Whether one class may have more than one
class-control record cannot be determined from source code, because neither
file's key structure is staged.

---

## 3. Entity Definitions

### 3.1 USER (no physical file in this module)

The operator who opens the module. The signed-on user id is read by the
controller and handed to the shared school-user authority program, which
returns the internal user number, the user's access level and the
authorisation result. The module requires the education/school user group with
minimum level 1. The internal user number is not used for any decision inside
this module: it is only passed on to the search program and to the class
control maintenance program.

Key: internal user number (5 digits). Definition of the user master is not part
of this module: Unable to determine from source code.

### 3.2 MENU_CONTROL (MENUCTL)

A shared control file holding the system name, a centred system name, a short
name, the screen text and five fast-path user names. This module reads one
record -- the one whose key is the fixed value 1 -- and displays the centred
system name at the top of the panel and the screen text on the bottom control
line. Nothing else from the record is used, and a read failure is not reported.

The staged definition of this file lists no key field, so the name and type of
the key field used by the read cannot be determined from source code.

### 3.3 LICENSEE_CLASS_CONTROL (SFRFCL)

The list of classes under class control -- the objects this module maintains
through the called program. This module reads it sequentially in both
directions (next record, previous record, wrapping at both ends) and takes two
values from each record: the class number and the course unit. It is opened
read-only, and its read position -- not the class number on the panel -- is
what the roll keys move along.

Known attributes (only those the program touches):

| Attribute | Source field | Evidence |
|---|---|---|
| Class number | SFFCLS | copied to the panel class number field after each roll |
| Course unit | SFFCRU | copied to the panel course unit field after each roll, and again after the class master read |

### 3.4 LICENSEE_CLASS (SFRCLS)

The licensee class master. This module reads one record of it, by class number,
and uses three of its attributes to decide whether the class may be maintained:
whether the record exists at all, the class status (value 'V' means the class
record is being voided), and the class end date (zero means no end date, any
other value is compared with the date the panel was opened). The program header
records that two further fields were added to this file in 2005 and again that
the program was recompiled for them in 2015; neither field is referenced by the
active code of this program.

Known attributes (only those the program touches):

| Attribute | Source field | Evidence |
|---|---|---|
| Class number (chain key) | name not visible in source | the panel class number is the search argument |
| Class status | SFCSTS | compared with 'V' |
| Class end date | SFCCED | compared with zero and with the session date |
| Two later additions | SFCLLV, SFCLCC | named in the change history only, never used here |

### 3.5 COURSE_UNIT (no file read by this module)

The course unit that a class belongs to. This module never reads a course unit
file: it displays the course unit code that is stored on the class-control
record. It is shown in pink beside the class number, without a label of its
own, and is never validated.

### 3.6 CLASS_CONTROL_MAINTENANCE_REQUEST (logical entity)

The handover object: two values -- the class number and the operator's internal
user number -- passed to the class control maintenance program when the class
is accepted (or when the search program returns a class). It has no storage, no
status and no history: nothing records who pointed at which class, and no
result comes back.

### 3.7 REFUSAL_MESSAGE (logical entity)

A built-in message table of 15 places, of which four are filled and all four
are used: 1 class number blank, 2 class does not exist, 3 class already ended,
4 class record being voided. Each is a 60-character text line, displayed on the
single red error line of the panel.

---

## 4. Relationship Descriptions

| # | Relationship | How the module uses it |
|---|---|---|
| R1 | MENU_CONTROL to panel header text | One read, fixed key value 1, at panel preparation time; failure silent |
| R2 | USER to CLASS_CONTROL_MAINTENANCE_REQUEST | The operator's internal user number travels with every handover, and with the search |
| R3 | LICENSEE_CLASS_CONTROL to LICENSEE_CLASS | The class number on the class-control record must exist in the class master before the class can be accepted |
| R4 | COURSE_UNIT to LICENSEE_CLASS_CONTROL | The course unit code is stored on, and read from, the class-control record; it is display information for the operator |
| R5 | LICENSEE_CLASS to CLASS_CONTROL_MAINTENANCE_REQUEST | The accepted class number identifies the class the maintenance program is asked to work on |
| R6 | REFUSAL_MESSAGE to CLASS_CONTROL_MAINTENANCE_REQUEST | A failed check attaches one refusal message to the attempt and returns the operator to the class number field |

There is no relationship from this module to any transaction, fee, receipt or
teacher entity: the module touches only the licensee class objects above.

---

## 5. Key Design Notes

- **Two files, two different identities for the same business key.** The
  class-control list stores the class number in a field prefixed one way and
  the class master stores it in a field prefixed another way (and the class
  master's key field name never appears in the program). Any migration mapping
  must be built from the physical definitions, not from this program.
- **The class number is the only key that crosses the boundary.** Everything
  the module passes to the maintenance program is a class number and a user
  number; the maintenance program is expected to re-read the class itself.
- **Read-only access to both licensee files.** Both licensee files are opened
  for input only and are only ever read, so the entity model of this module
  contains no state change at all. The state change happens in an entity
  service outside this module.
- **The course unit is denormalised onto the class-control record.** The
  program never joins to a course unit file, so a modern service that normalises
  the course unit must supply it explicitly, or the panel will show a stale or
  empty value.
- **The class master read does not refresh the course unit.** After the class
  master is read for the checks, the program copies the course unit from the
  class-control record area, not from the class master, which is why the value
  shown beside a typed class number can belong to a previously rolled record.
- **The menu control record is a singleton in practice.** It is read with the
  fixed key value 1, so the model treats it as one shared system-name record
  rather than one per licensee.

---

## 6. Known Gaps and Migration Notes

| # | Gap | Migration consequence |
|---|---|---|
| E1 | The physical definitions of SFRFCL and SFRCLS are not staged | Attribute list, key structure, field lengths and file relationships are limited to what the program touches: Unable to determine from source code |
| E2 | The key field of LICENSEE_CLASS is not named in the program | The migration mapping must be taken from the file, not from the code |
| E3 | The class-control list's own key is unknown; the program reads it positionally | Whether the roll order is the physical key order or a logical-file order cannot be established |
| E4 | Cardinality between class and class-control record is unprovable | A target model must confirm whether one class can have several class-control entries |
| E5 | The class status domain is only evidenced by the value 'V' | The full status code list is Unable to determine from source code and must be extracted from the data or the maintenance program |
| E6 | The class end date format is only implied | The program converts the panel date to year-month-day before comparing, so the stored format must be an 8-digit year-month-day number; not confirmable without the file definition |
| E7 | The search program may expose further entities | SFC765 is not staged: whatever list it shows, and any entity behind it, is outside this model |
| E8 | No history of class-control maintenance is kept by this module | Audit and lineage requirements must be met by the maintenance program or by a new service |

---

## Diagram File Index

| Figure | Content | Location |
|---|---|---|
| fig4 | Entity relationship diagram (mermaid erDiagram) | section 2 of this document; embedded in section 9A of the functional specification |
| fig1 | Process flow | functional specification section 5.2 |
| fig2 | Component dependency | functional specification section 20 |
| fig3 | Program call hierarchy | functional specification section 19 |

No rendered images are produced for this module (markdown-only build).

---

## Version History

| Version | Date | Notes |
|---|---|---|
| 2.0 | December 2026 | Business View v2 ERD for module S671, built from the three staged members only; no live IBM i access; markdown-only build |



## 10. Validation Rules

Every validation is inside the screen loop; a failure writes one of the four
messages from the ERR table into the 60-character ERROR field (row 19), sets
indicator 21 -- which the display file uses to give the class number field
reverse video and to place the cursor in it -- and jumps back to START. The
error line and indicators 21-27 are cleared immediately after each EXFMT, so a
refusal never survives a further pass.

| # | Field / condition | Check (source line) | Screen message (verbatim from the message table) | Field lock / highlight |
|---|---|---|---|---|
| V1 | Class number blank or zero | `CLS# IFEQ *ZERO` (87) | "Class# cannot be blank !" (ERR entry 1) | Class number (indicator 21) |
| V2 | Class does not exist | `CLS# CHAIN SFRCLS 99` then indicator 99 on (93-94) | "Class# is not exist, please check !" (ERR entry 2) | Class number (21) |
| V3 | Class is being voided | `SFCSTS IFEQ 'V'` (101) | "Class record BEING VOIDED......." (ERR entry 4) | Class number (21) |
| V4 | Class has ended | `SFCCED IFNE 0` + `SFCCED ANDLE CURDTE` (106-107) | "Class# is ENDED, please check !" (ERR entry 3) | Class number (21) |
| V5 | Search returned nothing | `CLS# IFEQ 0` after CALL SFC765 (57) | (no message: silent redisplay) | none |
| V6 | Menu control record missing | CHAIN indicator 99 (31), never tested | (no message: header lines stay blank) | none |

Order of evaluation on the Cmd 07 route is strictly V1, V2, V3, V4, and the
first failure wins: the class number is never tested for existence, status and
end date in one pass once a check has failed.

Two coverage facts that matter for testing:

- The search route (Cmd 02 with a non-zero result) reaches `ADDREC` directly, so
  V1 to V4 are NOT applied to a class obtained through the search (observation
  O5).
- There is no validation anywhere in the module of the class number's format or
  length beyond its numeric picture, no authorization check per class, and no
  check of what SFC764 returns.

## 11. Business Objects

| Business object | Representation in the module |
|---|---|
| Authorized school user | &ASUSR (signed-on user id, CLP) resolved by SGM580 into &INNBR (internal user number, 5 0), &USRLVL, &STRNUM, &SPELVL, &CANCOD |
| Menu control record | MENUCTL record chained on the literal key '1'; only CTLCTR (system name, centred) and CTLSCR (screen text) are used |
| Licensee class control record | SFRFCL record; the module uses SFFCLS (class number) and SFFCRU (course unit) |
| Licensee class master record | SFRCLS record chained on the class number; the module uses SFCSTS (class status) and SFCCED (class end date) |
| Class number on the panel | CLS#, 8Y 0, zero-suppressed display, the single input field and the only key that leaves the module |
| Course unit on the panel | CRSU, 8A, display only, pink, filled from SFFCRU |
| Session date | CURDTE, 8 0 year-month-day, derived from the DAT508 screen date through DAT507; fixed for the whole session |
| Screen date | SCDATE, 8Y 0, century-inclusive, yellow, high intensity, edited with EDTWRD('  /  /    ') |
| Class maintenance request | No physical object: the parameter pair (CLS#, INNUMB) handed to SFC764 |
| Refusal message | ERR table entry, moved left into the ERROR screen field |

## 12. Database Analysis

Three disk files are declared, all input-only; nothing is written by this
module. The display file is the only output object.

### 12.1 SFRFCL (licensee class control list)

F-spec: `FSFRFCL  IF  E           K        DISK` -- input, full procedural,
externally described, keyed, disk. Used only through sequential access: SETLL /
SETGT to position, READ (roll up) and READP (roll down), all with end-of-file
indicator 55. Fields referenced: SFFCLS (class number) and SFFCRU (course unit).
Because the file is keyed but the program never positions it to the typed class
number, the roll sequence follows the file's own read pointer (observation O8).
File definition: Not found in 01_SOURCE_FILE. Record length, key fields and the
complete field list are Unable to determine from source code.

### 12.2 SFRCLS (licensee class master)

F-spec: `FSFRCLS  IF  E           K        DISK` -- input, full procedural,
externally described, keyed, disk. Used only with `CHAIN` on the class number
(indicator 99). Fields referenced: SFCSTS (status; 'V' = being voided) and
SFCCED (end date, compared with the 8-digit year-month-day session date). The
program history notes record that SFCLLV and SFCLCC were added to this file
(2005-16) and that the program was recompiled for them (2006-02-15); neither
field appears in the active code (observation O13). File definition: Not found.

### 12.3 MENUCTL (menu control file)

F-spec: `FMENUCTL IF  E DISK` -- input, full procedural, externally described,
disk, with no keyed-access option even though it is chained (observation O18).
Chained once, before the first EXFMT, on the literal key '1' with indicator 99
(untested). The staged MENUCTL.pf in 01_SOURCE_FILE\_SUBPROGRAMS contains one
record format RMENUCTL with CTLNAM, CTLCTR, CTLSHT, CTLSCR and CTLUS1-CTLUS5 and
shows no key field, so the key actually used by the CHAIN is Unable to determine
from source code. The display file binds CTLCTR and CTLSCR to MENUCTL by REFFLD,
which is what puts the system name and the screen text on the panel.

### 12.4 SFC763FM (display file)

One record format (SCRN1); see section 14. Declared PRINT and
DSPSIZ(24 80 *DS3), MSGLOC(24), CHGINPDFT, ROLLUP(88), ROLLDOWN(89), KEEP.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Not rendered (markdown-only build).

The complete entity overview, mermaid erDiagram, entity definitions,
relationship descriptions and key design notes are in section 9A, which embeds
the standalone ERD document verbatim.

## 13. Data Flow

```
Menu option S671 Maintain CPC/CVC Class
  |
  v
SFC763CL  (CL controller, 31 lines)
  |  RTVUSRPRF -> &ASUSR (signed-on user id)
  |  CALL SGM580 ('SCH', &ASUSR, &MINLVL=1, &INNBR, &USRLVL,
  |               &PRGNM='SFC763', &CANCOD, &STRNUM, &SPELVL)
  |  &CANCOD <> 'OK'  ->  END (no panel, no message, no job)
  |  CALL SFC763 PARM(&INNBR)
  v
SFC763  (OPM RPG, 133 lines)
  |  reads   : MENUCTL  (CHAIN on key '1', once, result untested)
  |            SFRFCL   (SETLL/SETGT + READ/READP, end-of-file 55)
  |            SFRCLS   (CHAIN on the class number, 99)
  |  writes  : nothing at all
  |  screen  : SFC763FM -- in: CLS# ; out: CTLCTR CTLSCR SCDATE ERROR CRSU
  |  calls   : DAT508 (session date), DAT507 (date to YMD)
  |            SFC765 (search)  <- Not found, params INNUMB, CLS#
  |            SFC764 (maintain)<- Not found, params CLS#, INNUMB
  |  loops   : EXFMT SCRN1 until Cmd 01 (KA)
  |  returns : nothing (the CLP passes no result variable back)
  v
SFC763CL  continued
  |  no SBMJOB, no JOBQ lookup, no MSGJOBQ, no DLTOVR
  v
ENDPGM  -- interactive job finishes the option; no spooled output, no job

SFC765 (search, not staged)  -> selected class number back into CLS#
SFC764 (maintenance, not staged) -> maintains the class control record
                                     (behaviour Unable to determine from source)
```

## 14. User Interface Analysis

Screen SFC763FM, record format SCRN1. 24 rows x 80 columns (DSPSIZ(24 80 *DS3)),
CHGINPDFT (default indicators on change), MSGLOC(24) (reference messages on the
bottom line), PRINT (the panel can be printed with the standard print-screen
request; nothing in the module prints), ROLLUP(88) and ROLLDOWN(89), KEEP (the
formatted screen is retained between EXFMT calls). Command functions: CF01,
CF02, CF07.

Layout:

| Row | Column | Content |
|---|---|---|
| 1 | 18 | CTLCTR -- system name (centred) from MENUCTL, white, reverse image |
| 1 | 65 | 'Date:' |
| 1 | 71 | SCDATE -- 8Y 0, yellow, high intensity, edited '  /  /    ' |
| 2 | 2 | 'SFC763' (white) |
| 2 | 18 | Title constant: '    Maintain Licensee Class Contro-' + 'l     ' (two constants, reverse image, white -- see observation O14) |
| 2 | 65 | 'Time:' |
| 2 | 71 | TIME (DDS built-in current time, yellow) |
| 9 | 22 | 'Class#..:' (white) |
| 9 | 32 | CLS# -- the only input field: 8Y 0, EDTCDE(Z), yellow; on indicator 21 also DSPATR(PC) and DSPATR(RI) |
| 9 | 42 | CRSU -- course unit, 8A output, pink |
| 19 | 11 | ERROR -- 60A output, red |
| 21 | 2 | CTLSCR -- screen text from MENUCTL, white, underlined |
| 22 | 2 | 'Cmd 01 = Return' (white) |
| 22 | 29 | 'Cmd 02 = ViewClassInControl' (white) |
| 22 | 65 | 'Cmd 07 = Accept' (red, high intensity) |

Fields and indicators:

| Field | Type | Mode | Attributes / indicators |
|---|---|---|---|
| CLS# (class number) | 8Y 0 | Input (B) | EDTCDE(Z) zero-suppressed, yellow; indicator 21 adds protected-cursor and reverse image |
| CRSU (course unit) | 8A | Output | pink; filled from SFFCRU |
| ERROR (error line) | 60A | Output | red, row 19 col 11 |
| SCDATE (date) | 8Y 0 | Output | yellow, high intensity, EDTWRD('  /  /    ') |
| TIME (time) | built-in | Output | DDS TIME keyword, yellow (the program's own TTIME field is unused -- observation O3) |
| CTLCTR | R/O, REFFLD(CTLCTR MENUCTL) | Output | reverse image, white |
| CTLSCR | R/O, REFFLD(CTLSCR MENUCTL) | Output | white, underline |

Key map:

| Key | Indicator tested by the program | On-screen prompt | Effect |
|---|---|---|---|
| Cmd 01 | *INKA | 'Cmd 01 = Return' | End the module (the only exit) |
| Cmd 02 | *INKB | 'Cmd 02 = ViewClassInControl' | Call SFC765; a returned class is handed straight to SFC764 |
| Cmd 07 | *INGK | 'Cmd 07 = Accept' | Run the four checks; on success call SFC764 |
| Roll Up | 88 (DDS ROLLUP(88)) | (not shown on screen) | Next SFRFCL record, wrapping at end of file |
| Roll Down | 89 (DDS ROLLDOWN(89)) | (not shown on screen) | Previous SFRFCL record, wrapping at beginning of file |
| Any other key | none | -- | Checks run silently, then redisplay |

Notes: the two roll keys are not advertised on the panel, and the panel has no
F3/F12 exit legend either -- the program tests no exit indicator other than KA.
There are no error prompts on the fields themselves (no ERRID or COMP/RANGE
keyword anywhere in the DSPF); the only messaging channel is the single ERROR
line.

## 15. Reports

This module produces no report. There is no printer file, no O-spec output and
no spooled file. The display file's PRINT keyword only enables the standard
5250 print-screen function.

| Item | Value |
|---|---|
| Reports produced | none |
| Printer files | none |
| Submitted jobs | none |
| Related output | produced by SFC764 / SFC765, if any: Unable to determine from source code |

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| (menu) | -- | Inbound | Invokes SFC763CL |
| SGM580 | SFC763CL | Outbound call | Authority check: group 'SCH', minimum level 1, program 'SFC763' |
| SFC763 | SFC763CL | Outbound call | The interactive panel; receives &INNBR |
| DAT508 | SFC763 (line 34) | Outbound call | Screen date with century into SCDATE |
| DAT507 | SFC763 (line 38) | Outbound call | Convert SCDATE from DMY to YMD (output into OTDATE, then CURDTE) |
| SFC765 | SFC763 (line 54) | Outbound call | Class-control search; PARM INNUMB, PARM CLS# (CLS# returned) |
| SFC764 | SFC763 (line 116) | Outbound call | Class control maintenance; PARM CLS#, PARM INNUMB |

No CL command other than RTVUSRPRF is used in the controller; there is no
SBMJOB, no OVRDBF/OVRPRTF, no SNDPGMMSG and no job-queue lookup.

### 16.2 Display Files

| Display file | Used by | Purpose |
|---|---|---|
| SFC763FM | SFC763 | The single panel (SCRN1), one EXFMT |

SFC764 and SFC765 may open their own display files: Unable to determine from
source code.

### 16.3 Printer Files

None.

## 17. Error Handling

- **Refusals shown to the user:** the four ERR messages described in section 10,
  each with the class number field highlighted and the cursor returned to it.
  They are the only diagnostics this module can produce.
- **Silent failures (no message at all):**
  - SGM580 returns a cancel code other than 'OK' -> the controller ends without
    displaying anything (CLP line 23).
  - The MENUCTL chain fails (indicator 99 set at line 31 and never tested) ->
    the two control lines stay blank and the program continues.
  - The search returns 0 -> the panel is simply redisplayed (line 57).
  - An end-of-file on SFRFCL is caught by indicator 55 only to implement the
    wrap-around (lines 66-70, 77-81); if the second read also hits the end of
    file, CLS# and CRSU are filled from the record buffer anyway, so an empty
    class-control list produces a class number of 0 rather than a message.
- **No error handling around the two unstaged calls.** Neither CALL is
  monitored; if SFC764 or SFC765 escapes, the message propagates to the
  interactive job. The controller has no MONMSG of any kind, so a failure in
  SGM580 or SFC763 ends the CL program with an error.
- **No result checking:** SFC764 returns nothing that the program examines
  (observation O7), so a failed maintenance attempt is indistinguishable from a
  successful one at this layer.
- **No logging:** nothing is written to a log, work file or message queue.

## 18. Security

- **The single authorization gate** is in the controller: RTVUSRPRF + SGM580
  with PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
  &MINLVL = 1 and &PRGNM = 'SFC763'. The program name passed matches the
  interactive program exactly -- there is no cross-naming quirk in this module.
- **This module does NOT use the GETUSR / USGRP('EDU') MINLVL('C') pattern**
  that the SGM672CL family uses; the SGM580 route is used here.
- **Failure behaviour is silent:** any cancel code other than 'OK' ends the
  controller before the panel is ever built (BR-002). The user sees the menu
  again with no explanation from this module.
- **No in-program authorization.** SFC763 tests no user level, no store number
  (&STRNUM) and no special level (&SPELVL): both values are returned to the
  controller and then discarded. The internal user number INNUMB is used only as
  a parameter to SFC765 and SFC764.
- **Per-class / per-licensee restriction is therefore out of this module.**
  Whether SFC765 filters the list and whether SFC764 re-authorizes the class is
  Unable to determine from source code (neither program is staged).
- **Platform security still applies:** object authority to SFC763CL, SFC763,
  SFC763FM, SFRFCL and SFRCLS governs what the job can actually read. The files
  are opened input-only, so the module itself cannot change class data.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Not rendered (markdown-only build); this mermaid source is the deliverable.

```mermaid
flowchart TD
    M["Menu option S671"] --> CL["SFC763CL CL entry"]
    CL --> A1["RTVUSRPRF: signed-on user id"]
    CL --> A2["SGM580: authority check SCH level 1 SFC763"]
    CL --> R["SFC763 interactive RPG"]
    R --> B1["CHAIN MENUCTL on key 1"]
    R --> B2["DAT508 screen date with century"]
    R --> B3["DAT507 date conversion DMY to YMD"]
    R --> B4["EXFMT SCRN1 screen loop"]
    R --> C1["SFC765 class control search on Cmd 02, not staged"]
    R --> C2["SFC764 class control maintenance on Cmd 07, not staged"]
    R --> D1["SFRFCL read and readp with wrap"]
    R --> D2["SFRCLS chain on class number"]
```

Hierarchy table:

| Level | Program | Called by | Purpose | Staged |
|---|---|---|---|---|
| 0 | SFC763CL | Menu option S671 | Entry / authority gate | Yes (this module) |
| 1 | SGM580 | SFC763CL | Authority check | Available (_SUBPROGRAMS, SAVED) |
| 1 | SFC763 | SFC763CL | Panel and validation | Yes (this module) |
| 2 | DAT508 | SFC763 | Screen date with century | Available (CTLSRC utility) |
| 2 | DAT507 | SFC763 | Date format conversion | Available (CTLSRC utility) |
| 2 | SFC765 | SFC763 | Class-control search (Cmd 02) | Not found |
| 2 | SFC764 | SFC763 | Class control maintenance (Cmd 07) | Not found |

There is no sub-file of batch jobs under this module: no SBMJOB appears at any
level.

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Not rendered (markdown-only build); this mermaid source is the deliverable.

```mermaid
flowchart TD
    M["Menu option S671 Maintain CPC/CVC Class"] --> CL["SFC763CL CL controller"]
    CL --> U1["SGM580 authority check"]
    CL --> R["SFC763 interactive RPG"]
    R --> F1["SFC763FM display file, one panel"]
    R --> F2["MENUCTL menu control file"]
    R --> F3["SFRFCL class control list, read and readp"]
    R --> F4["SFRCLS class master, chain"]
    R --> U2["DAT508 and DAT507 date utilities"]
    R --> U3["SFC765 class control search, not staged"]
    R --> U4["SFC764 class control maintenance, not staged"]
    U3 -.-> X1["search screen and files, unknown"]
    U4 -.-> X2["class control update logic and files, unknown"]
```

## 21. Logical Architecture

- **Presentation:** one 24x80 OPM panel with three advertised commands (Cmd 01,
  Cmd 02, Cmd 07) and two unadvertised roll keys; one input field; all feedback
  through a single error line.
- **Application logic:** a single linear EXFMT loop with four acceptance checks
  and two sequential-access "roll" blocks. No subroutines (no EXSR/BEGSR), no
  arrays in the calculations, no subfile.
- **Orchestration:** the controller does nothing except authorize and call. It
  owns no queue lookup, no job submission and no file override.
- **Delegation:** the module's two real functions -- finding a class and
  maintaining it -- are delegated to SFC765 and SFC764, neither of which is
  staged. SFC763 is, in effect, a validated launcher.
- **Data access:** read-only; one chained control file, one keyed master and one
  sequentially read list with wrap-around.
- **Batch layer:** absent by design (this is an interactive maintenance entry
  point, not a listing module).

## 22. Diagram Index

| # | Diagram | Type | Location |
|---|---|---|---|
| 1 | Process flow | mermaid flowchart TD | Section 5.2 (also embedded wiki section 5) |
| 2 | Component dependency | mermaid flowchart TD | Section 20 |
| 3 | Program call hierarchy | mermaid flowchart TD | Section 19 |
| 4 | Entity relationship diagram | mermaid erDiagram | Section 9A (embedded ERD) and section 12.5 |
| 5 | Data flow | ASCII | Section 13 |

No rendered images exist for this module (markdown-only build).

## 23. Technical Observations

All observations are read off the staged source. Where intent is not provable,
that is stated.

### 23.1 Code Complexity

- SFC763.RPG is 133 lines, of which 34 have '*' in column 7
(full-line comments: the header block, the F/E/I/C banner lines and the C*
separators) and 0 have '-' in column 7 -- there is no commented-out code in the
program. The calculation section contains 84 active C-specification statements.
- No subroutines, no arrays used in the calculations, no dynamic logic. Cognitive
  complexity is low; the risk lies in the delegation to unstaged programs, not in
  this code.
- The controller is 31 lines, of which 4 are comments, and contains no branch
  other than the cancel-code test.

### 23.2 Notable Patterns and Defects

- **O1 (untested menu-control chain):** line 31 `1 CHAIN MENUCTL 99` chains
  MENUCTL on the literal key '1' and sets indicator 99 on a miss, but indicator
  99 is not tested before it is reused at line 93 for the SFRCLS chain. A missing
  menu control record leaves the panel header and control line blank with no
  message.
- **O2 (date captured once):** SCDATE and CURDTE are built once, before the
  first EXFMT (lines 34-43), and are never refreshed in the loop. A panel held
  open across midnight keeps the previous day's date, both in the header and in
  the ended-class test.
- **O3 (dead time field):** line 36 `TIME TTIME` fills a 6-digit field that no
  screen field or calculation uses; the panel shows the DDS TIME built-in
  instead. Harmless dead code.
- **O4 (course unit comes from the wrong buffer on the chain route):** line 100,
  inside the "class found" branch of the SFRCLS chain, executes
  `MOVEL SFFCRU CRSU`. SFFCRU is an SFRFCL field, not an SFRCLS field, so the
  course unit shown beside a chained class is whatever SFRFCL's record buffer
  last held -- blank when the operator has only ever typed a class number, and
  the previous rolled record otherwise. Either the wrong file is being read here
  or the statement is left over from the roll logic: the intent is Unable to
  determine from source code.
- **O5 (search route bypasses all validation):** lines 57-60 send a non-zero
  search result straight to `ADDREC`, so V1-V4 (blank / exists / voided / ended)
  are never applied to a class obtained with Cmd 02, while every Cmd 07 class is
  checked. The same handover therefore has two different levels of control.
- **O6 (unreachable dead code):** lines 121-123 (`CLS# IFNE *ZERO -> GOTO
  START`) cannot be reached: the only fall-through into tag ADDREC (line 115) is
  followed by `GOTO START` at line 119, and the non-Accept path leaves at line
  114. The block is dead.
- **O7 (no result handling for the maintenance call):** SFC764 is called with
  two parameters and nothing is inspected afterwards; the loop simply
  redisplays. Neither success, nor failure, nor "operator backed out" can be
  distinguished.
- **O8 (roll keys ignore the typed class number):** the roll blocks never
  position SFRFCL to the value on the panel -- they continue from the file's own
  read pointer, and on end-of-file they reset to the start (SETLL with a zero
  key) or to the end (SETGT with *HIVAL). The first Roll Up after entering the
  module therefore shows the first record in the file, not the record after the
  class the operator typed.
- **O9 (roll direction is inverted relative to the names):** ROLLUP(88) reads the
  NEXT record (READ) and ROLLDOWN(89) reads the PREVIOUS record (READP). On 5250
  screens roll-up normally moves the operator towards earlier records. Also,
  neither key has a legend on the screen.
- **O10 (end-of-file handling fills the fields anyway):** in both roll blocks the
  second read (lines 70, 81) also sets indicator 55 and the program does not
  test it again; lines 71-72 / 82-83 copy SFFCLS and SFFCRU unconditionally. With
  an empty file, CLS# ends up 0 (roll up) or *HIVAL-derived (roll down) and the
  operator is left to discover it through message 01 or 02.
- **O11 (indicators):** indicator 21 is the only field-highlight indicator and is
  used for all four refusals; line 47 clears indicators 21-27 with `MOVEA
  '0000000' *IN,21` although only 21 is ever set. Indicators 55, 88, 89 and 99
  carry the file and key logic; *INKA, *INKB and *INGK carry the three commands.
- **O12 (DO used as IF):** lines 53, 65, 76, 94 and 99 use `DO ... ENDDO` /
  `END` guarded by an indicator as a conditional block. Each block ends in a
  GOTO, so none can ever iterate; the construct is a stylistic choice, but it
  makes the nesting of the 99 / N99 pair (lines 94-112) easy to misread.
- **O13 (change markers on active lines, and marker bytes on comment lines):**
  the change marks of the 2023-10-17 fix sit in columns 1-5 of lines 101 and 105
  (`23107`) and in column 3 of lines 102-104 (`|`). Column 7 is blank on all five
  of those lines, so per the fixed-format rule they are ACTIVE code -- and they
  are exactly the being-voided check and its message. Separately, lines 44, 51
  and 64 are ordinary C* comment lines (column 6 = 'C', column 7 = '*') that
  carry one extra marker byte at column 2. Fifteen bytes in the staged file are
  non-graphic: hex 9A at column 5 of lines 1, 4-11, 16, 18 and 33 (the H/F/E/C
  banner and comment lines, i.e. the position immediately before the format
  character, which is in column 6) and hex 88 at column 2 of lines 44, 51 and 64. They
  are EBCDIC-derived artefacts of the transfer and are shown as '?' in
  Appendix B; the character originally intended at column 2 of lines 44, 51 and
  64 is Unable to determine from source code. No line has '-' in column 7, so
  none of these marks comments out any code.
- **O14 (title rendering defect):** the title is coded as two adjacent constants
  -- '    Maintain Licensee Class Contro-' (row 2 col 18) and 'l     ' -- without
  the '&' continuation character on the first string, so the hyphen is part of
  the displayed text: "Maintain Licensee Class Contro-l". Cosmetic only.
- **O15 (only one exit key):** the program tests no exit indicator other than
  *INKA. With no F3/F12 handling in either the DSPF (no CF03/CF12 or CA03/CA12)
  or the program, the panel cannot be left by any key except Cmd 01.
- **O16 (screen attributes and messaging):** the display file carries no ERRID,
  COMP, RANGE or DSPATR-based field checks; all validation is in the program and
  all messaging is on the single ERROR line. KEEP keeps the panel between calls,
  and PRINT is declared but never used by the program.
- **O17 (CL variable hygiene):** &FLAG, &NAME, &CMD and &INCNTR are declared and
  never used; &USRLVL, &STRNUM and &SPELVL are filled by SGM580 and never
  inspected. The controller's only meaningful outputs are &CANCOD (tested) and
  &INNBR (passed to the RPG).
- **O18 (MENUCTL chained without the keyed option):** the F-spec for MENUCTL has
  no 'K' option although the program CHAINs it, while SFRFCL and SFRCLS do carry
  'K'. It works (the CHAIN supplies its own key), but it is an inconsistency and
  it hides the fact that MENUCTL is being used as a keyed file.
- **O19 (message table):** the E-spec declares ERR as 1 entry per record, 15
  entries, 60 characters each. Only four entries are initialized, after the '**'
  compile-time data divider (lines 130-133), and all four are used. The
  two-digit suffix at the end of each staged line is a programmer annotation
  outside the 60-character entry; each line also carries leading blanks, which
  the screen shows, so the four messages start at different columns.
- **O20 (staged column alignment):** the staged members read with the format
  character in column 6 as expected for fixed format, but with the C-spec factor
  1 field starting at column 18 and the operation code at column 28, i.e. shifted
  relative to the classic layout. All logic in this document was traced on the
  staged text exactly as it is stored; the statements are unambiguous once the
  factor/opcode/result positions of this file are known.
- **O21 (unused program status data structure):** lines 19-24 define an SDS with
  QPROG, QPARMS, QJOBN (244-253) and QUSER (254-263). Not one of them is
  referenced in the calculations; they are leftovers from a template.
- **O22 (SFRCLS history fields):** the header notes record the addition of SFCLLV
  and SFCLCC to SFRCLS and a recompile for them; the active code of this program
  references neither field, which is consistent with a change made for another
  program sharing the same file.
- **O23 (menu naming versus program naming):** the menu text is "Maintain
  CPC/CVC Class", the panel title is "Maintain Licensee Class Control", and the
  program header reads "Liceesee Class Control Maintenance" (misspelled in the
  source). The expansion of CPC and CVC is not stated in any staged member:
  Unable to determine from source code.

### 23.3 Missing Documentation

| Item | Status | Consequence |
|---|---|---|
| SFC764 | Not found (no staged source) | The actual class control maintenance behaviour, its own validation, its screens and its files are undocumented |
| SFC765 | Not found (no staged source) | The search criteria, the list presented, its filtering by user and its return contract are undocumented |
| SFRFCL | No physical/logical definition staged | Field list, key and access path unknown |
| SFRCLS | No physical/logical definition staged | Field list, key, status domain and date format unknown |
| MENUCTL key | Staged PF shows no key field | The chain key field name is unknown |
| SGM580 internals | Staged copy is the SAVED utility | Presentation of a refused user is not asserted here |
| CPC / CVC | Not defined in any staged member | Business expansion of the menu term unknown |

### 23.4 Commented-out / Removed Code

None. Column-7 audit of the staged SFC763.RPG: 133 lines, 34 with '*' in column 7
(documentation, banner lines and C* separators), 0 with '-' in column 7. The
change markers described in observation O13 sit in columns 1-5 and 3 on lines
101-105, which are ACTIVE code, and in column 2 on three C* comment lines; none
of them comments code out. In the CLP, the only comments are the /* */ banner
blocks (lines 1, 17-19 and 24-27); there is no commented-out command, and the
'Business Table' banner at lines 25-27 introduces no code at all.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| MENUCTL | SFC763 (CHAIN, line 31) | Menu control record: system name and screen text for the panel | Available (CTLSRC); definition staged as MENUCTL.pf in _SUBPROGRAMS (no key field shown) |
| SFRFCL | SFC763 (SETLL/SETGT/READ/READP) | Licensee class control list -- the object being maintained | Not found (no definition staged) |
| SFRCLS | SFC763 (CHAIN, line 93) | Licensee class master -- status and end-date checks | Not found (no definition staged) |
| (files of SFC764 / SFC765) | SFC764 / SFC765 | Unknown | Not found -- Unable to determine from source code |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SFC763CL | Menu option S671 | CL controller (authority gate + call) | Available -- this module, staged |
| SFC763 | SFC763CL | Interactive panel | Available -- this module, staged |
| SGM580 | SFC763CL | Authority check ('SCH', level 1, 'SFC763') | Available (staged, _SUBPROGRAMS -- SAVED) |
| DAT508 | SFC763 | Screen date with century | Available (CTLSRC utility; staged with real content in _SUBPROGRAMS and the SST930 folder) |
| DAT507 | SFC763 | Date format conversion DMY to YMD | Available (CTLSRC utility; staged with real content in _SUBPROGRAMS) |
| SFC765 | SFC763 (line 54) | View Class In Control search | Not found (no source anywhere in 01_SOURCE_FILE) |
| SFC764 | SFC763 (line 116) | Class control maintenance | Not found (no source anywhere in 01_SOURCE_FILE) |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC763FM | SFC763 | The module's only panel (SCRN1) | Available -- this module, staged |
| SGM580FM | SGM580 (not this module) | Authority-check screens | Available (staged with SGM580) |

### A.4 Printer Files

None referenced by any staged member of this module. No spooled output is
produced by SFC763 or SFC763CL.

### A.5 Summary

- Staged and available: SFC763CL, SFC763, SFC763FM (this module); SGM580,
  DAT507, DAT508 (shared utilities); MENUCTL (file definition, no key shown).
- Not found: **SFC764** (class control maintenance program), **SFC765** (class
  control search program), **SFRFCL** and **SFRCLS** (file definitions).
- No job-queue, notification or date-validation helper other than DAT508/DAT507
  is used: this module has no MSGJOBQ, no MENU16/OPTIONS lookup and no SBMJOB,
  because it submits no batch job.


## Appendix B: Source Code Listing

Complete verbatim listings of the three staged members of this module, as stored in
$root\01_SOURCE_FILE\SFC763CL_Maintain_CPCCVC_Class. Trailing blanks have been trimmed
and CRLF line endings normalised; no other change has been made. The source text is
reproduced so that every statement quoted in sections 2 to 23 can be checked against
it. Fixed-format rule for reading these listings: a line is a comment only when
column 7 holds '*' or '-'; marks that sit in columns 1-6 while column 7 is blank
(the '23107' and '|' change marks on lines 101-105 of SFC763.RPG) are therefore
ACTIVE code. Fifteen bytes of SFC763.RPG are non-graphic in the staged copy and
are shown here as '?': hex 9A at column 5 of lines 1, 4-11, 16, 18 and 33, and
hex 88 at column 2 of lines 44, 51 and 64 (see observation O13). SFC763CL.CLP and
SFC763FM.DSPF contain only ASCII bytes.


### B.1 SFC763CL.CLP -- CL controller (31 lines)

```text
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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC763')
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

             CALL       PGM(SFC763) PARM(&INNBR)

 END:        ENDPGM
```

### B.2 SFC763.RPG -- interactive program (133 lines)

```text
    ?H****************************************************************
     H* Program Name : SFC763
     H* Written By   : TEECH
    ?H* Written On   : 14 Mar 2014                                   *
    ?H* Description  : Liceesee Class Control Maintenance            *
    ?H*---------------------------------------------------------------*
    ?H* Date    Name   Description                                    *
    ?H* 060215  TAYLH  Recompile due to SFRCLS add fields             *
    ?H* 200516  TAYLH  Add fields in SFRCLS(SFCLLV, SFCLCC)           *
    ?H* 231017  TAYLH  Issue err if class status='V'                  *
    ?H*---------------------------------------------------------------*
     FSFC763FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
     FSFRFCL  IF  E           K        DISK
     FSFRCLS  IF  E           K        DISK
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
     C***
     C                     Z-ADD*ZERO     CLS#
     C***
     C           1         CHAINMENUCTL              99
     C***
    ?C* Get the screen system date with the century inclusive
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
 ?   C*
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
     C*
     C   KA                GOTO END                        CMD 01
 ?   C*
      *CMD 02 = SEARCH RECORD
     C   KB                DO
     C                     CALL 'SFC765'
     C                     PARM           INNUMB  50
     C                     PARM           CLS#
     C           CLS#      IFEQ 0
     C                     GOTO START
     C                     ELSE
     C                     GOTO ADDREC
     C                     ENDIF
     C                     ENDDO
     C*
 ?   C*
     C   88                DO
     C                     SETOF                     55
     C                     READ SFRFCL                   55
     C   55                Z-ADD*ZERO     CLS#
     C   55      CLS#      SETLLSFRFCL
     C   55                READ SFRFCL                   55
     C                     Z-ADDSFFCLS    CLS#
     C                     MOVELSFFCRU    CRSU
     C                     GOTO START
     C                     END
     C*
     C   89                DO
     C                     SETOF                     55
     C                     READPSFRFCL                   55
     C   55                Z-ADD*HIVAL    CLS#
     C   55      CLS#      SETGTSFRFCL
     C   55                READPSFRFCL                   55
     C                     Z-ADDSFFCLS    CLS#
     C                     MOVELSFFCRU    CRSU
     C                     GOTO START
     C                     END
     C*
     C           CLS#      IFEQ *ZERO
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
     C           CLS#      CHAINSFRCLS               99
     C   99                DO
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C  N99                DO
     C                     MOVELSFFCRU    CRSU
23107C           SFCSTS    IFEQ 'V'
  |  C                     MOVELERR,4     ERROR
  |  C                     SETON                     21
  |  C                     GOTO START
23107C                     ENDIF
     C           SFCCED    IFNE 0
     C           SFCCED    ANDLECURDTE
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDDO
     C*
     C  NKG                GOTO START
     C           ADDREC    TAG
     C                     CALL 'SFC764'
     C                     PARM           CLS#
     C                     PARM           INNUMB
     C                     GOTO START
     C*
     C           CLS#      IFNE *ZERO
     C                     GOTO START
     C                     ENDIF
     C*
     C           END       TAG
     C                     SETON                     LR
     O* T A B L E S
     O*=====================================================================
**
                Class# cannot be blank !                    01
            Class# is not exist, please check !             02
            Class# is ENDED, please check !                 03
  Class record BEING VOIDED.......                          04
```

### B.3 SFC763FM.DSPF -- display file (54 lines)

```text
     A*%%TS  SD  20150206  084618  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150206  084618  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF02
     A                                      CF07
     A                                      CF01
     A                                      KEEP
     A                                  2  2'SFC763'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'    Maintain Licensee Class Contro-
     A                                      l     '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 29'Cmd 02 = ViewClassInControl'
     A                                      COLOR(WHT)
     A                                  1 65'Date:'
     A                                      COLOR(WHT)
     A                                  2 65'Time:'
     A                                      COLOR(WHT)
     A                                  2 71TIME
     A                                      COLOR(YLW)
     A            SCDATE         8Y 0O  1 71DSPATR(HI)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                 22 65'Cmd 07 = Accept'
     A                                      DSPATR(HI)
     A                                      COLOR(RED)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 19 11COLOR(RED)
     A                                  9 22'Class#..:'
     A                                      COLOR(WHT)
     A            CLS#           8Y 0B  9 32EDTCDE(Z)
     A  21                                  DSPATR(PC)
     A  21                                  DSPATR(RI)
     A                                      COLOR(YLW)
     A            CRSU           8A  O  9 42COLOR(PNK)
```



## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no image rendering, no mermaid.ink calls, no .docx) |
| 2.0 | December 2026 | Sources: three staged members only (SFC763CL.CLP, SFC763.RPG, SFC763FM.DSPF). No live IBM i connection was used; nothing was read back from BIBASSRC during this build |
| 2.0 | December 2026 | Deliverables for this module: SFC763-Business-Rules-Wiki.md, SFC763-User-Stories.md, SFC763-ERD.md and this functional specification; sections 8, 9 and 9A embed those three documents verbatim |

## Appendix D: Program Call Matrix

### D.1 Calls made by SFC763CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| RTVUSRPRF | CL command | Read the signed-on user id into &ASUSR | system command |
| SGM580 | CALL | Authority check: PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1, &PRGNM = 'SFC763' | Available (_SUBPROGRAMS, SGM580.rpg, SAVED) |
| SFC763 | CALL | Run the interactive panel, PARM(&INNBR) | this module |
| SBMJOB | -- | NOT USED: this controller submits no batch job | -- |
| MSGJOBQ / MENU16 | -- | NOT USED: no job-queue lookup and no job-queued notification, because nothing is queued | -- |
| OVRDBF / OVRPRTF / DLTOVR | -- | NOT USED: the module owns no file or printer override | -- |
| SNDPGMMSG / MONMSG | -- | NOT USED: no message is sent and no exception is monitored; a non-'OK' cancel code simply GOTOs END | -- |

### D.2 Calls made by SFC763 (RPG CALL statements)

| Call target | Line | Parameters (in order) | Purpose | Where staged |
|---|---|---|---|---|
| 'DAT508' | 34 | SCDATE | Screen date with century, for the panel date field | Available (CTLSRC utility; real content in _SUBPROGRAMS) |
| 'DAT507' | 38 | SCDATE, 'DMY', 'YMD', OTDATE | Convert the screen date to an 8-digit year-month-day number (source format, target format, result) | Available (CTLSRC utility; real content in _SUBPROGRAMS) |
| 'SFC765' | 54 | INNUMB, CLS# | View Class In Control search; returns the class number the operator chose (0 = nothing chosen) | Not found |
| 'SFC764' | 116 | CLS#, INNUMB | Class control maintenance for the accepted class (note: the parameter order is reversed relative to the SFC765 call) | Not found |

### D.3 File access by SFC763

| File | Access | Where |
|---|---|---|
| SFC763FM | EXFMT SCRN1 (one record format, the screen loop) | line 46 |
| MENUCTL | CHAIN on the literal key '1' once, before the first EXFMT; not-found indicator 99 not tested | line 31 (observation O1) |
| SFRFCL | SETLL / SETGT + READ / READP with end-of-file indicator 55, wrap-around at both ends; input only | lines 66-70 (Roll Up), 77-81 (Roll Down) |
| SFRCLS | CHAIN on the class number, indicator 99; input only | line 93 |
| (printer files) | none | -- |

### D.4 Inbound calls

| Caller | Target | Notes |
|---|---|---|
| Music School Administration menu, option S671 "Maintain CPC/CVC Class" | SFC763CL | The menu option number itself is not stated in the staged source |
| SFC763CL | SFC763 | Single call, after the authority check passes |
| SFC763 | SFC765 / SFC764 | Both outside this module; neither returns a status that SFC763 examines |

### D.5 Call-matrix summary

- Programs in this module: 2 (SFC763CL, SFC763). Programs called: 5 (SGM580 from
  the controller; DAT508, DAT507, SFC765 and SFC764 from the RPG). SGM580,
  DAT508 and DAT507 are available; SFC765 and SFC764 are Not found.
- Files opened: 4 (SFC763FM display file, MENUCTL, SFRFCL, SFRCLS). All disk
  files are input-only; the module writes nothing.
- Jobs submitted: 0. Spooled output produced: 0.
