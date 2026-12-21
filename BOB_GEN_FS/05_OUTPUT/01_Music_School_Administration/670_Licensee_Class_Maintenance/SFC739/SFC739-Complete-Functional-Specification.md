# SFC739 -- Licensee Class Maintenance

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S670 |
| Menu name | Licensee Class Maintenance |
| Entry program (CLP) | SFC739CL |
| Interactive program | SFC739 |
| Display file | SFC739FM (record SCRN1) |
| Helper programs | SFC746 (class search, staged), SFC738 (add, Not found), SFC748 (change, Not found) |
| Database files | SFRCLS (Licensee Class Master), SFRUAL (Licensee User Access List), MENUCTL (Menu Control) |
| Source staged folder | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component graph | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD, section 2 of it) |

This is a markdown-only build: no images are rendered and no .docx files are
produced for this module. The mermaid sources above are the authoritative
diagram definitions.

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules (embedded wiki, verbatim)
9. User Stories (embedded, verbatim)
9A. Embedded ERD (Business View, verbatim)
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
- Appendix A: Dependency Inventory
- Appendix B: Source Code Listing
- Appendix C: Prompt Version History
- Appendix D: Program Call Matrix

## 1. Executive Summary

Licensee Class Maintenance is the entry point for maintaining the class
master of Yamaha's licensee and satellite music schools. An authorized user
opens the entry screen, finds a class either through the licensee class
search helper or by typing its 8-digit class number, and is then handed to
the class-change helper; a separate command opens the add-class helper for
registering a new licensee class.

The program carries two security gates. The first is the standard
school-user access check at entry (user group 'SCH', minimum access level 1,
program name 'SFC739'). The second, added in April 2015, is a per-licensee
gate: the user's internal user number must be listed in the Licensee User
Access List for the licensee that owns the class being opened. A class can
only be opened while it is ACTIVE; a class that is being voided (status 'V')
or in any other status is refused with a dedicated message.

The entry program itself writes nothing: it is a dispatcher and gatekeeper.
All adds and changes happen inside the helper programs. The add helper
(SFC738) and the change helper (SFC748) are not staged, so their internals
are Unable to determine from source code. A former "Cmd 08 Void Class + All
detail" function is fully commented out of the source and no longer
reachable.

### 1.1 Source Files Analyzed

| Member | Type | Lines | Staged path |
|---|---|---|---|
| SFC739CL.CLP | CL controller | 31 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739CL.CLP |
| SFC739.RPG | OPM RPG interactive program | 199 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739.RPG |
| SFC739FM.DSPF | Display file (record SCRN1) | 58 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739FM.DSPF |
| SFC746.RPG | Class search helper (callee contract only) | 342 | 01_SOURCE_FILE\SFC746CL_LicenseeSatellite_Class_Info_Enq\SFC746.RPG (module S681) |

Line counts are exact (byte-verified). In SFC739.RPG, 98 lines carry the
column-7 '*' comment marker and no line carries the column-7 '-'
commented-code marker; two blocks with sequence-number-area markers that
look like comments (the old Cmd 02 call at line 74 and the Cmd 08 block at
lines 98-140) are genuinely commented, while lines 42, 75-77 and 81-91
carry only sequence-area marks with a blank column 7 and are active code.

### 1.2 Scope

In scope: everything the staged members demonstrably do -- the entry access
check, the screen, the search handoff and its loop, the class verification
gates (existence, licensee access, status), the maintenance handoff, the
add handoff, the message table, and the retired void block (documented as
removed, not as behaviour).

Out of scope (not staged): SFC738 (add helper), SFC748 (change helper),
SFC750 (retired void helper), SFC749 (retired search helper), and the file
definitions of SFRCLS and SFRUAL. Statements about those are marked
"Unable to determine from source code."

## 2. Program Overview

### 2.1 SFC739CL.CLP (CL controller, 31 lines)

Standard family controller template (identical shape to sibling controllers
such as SST741CL of S669, differing only in the program name and the
business call target):

| Step | Line(s) | What it does |
|---|---|---|
| Declare 12 variables | 4-15 | Only 5 of them matter: &MINLVL=1, &PRGNM='SFC739', &ASUSR, &INNBR, &CANCOD |
| RTVUSRPRF RTNUSRPRF(&ASUSR) | 20 | Read the signed-in AS/400 user ID |
| CALL PGM(SGM580) | 21-22 | Access check: PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL) -- user group SCH, minimum level 1, program name 'SFC739' (its own program); returns the internal user number &INNBR |
| IF &CANCOD *NE 'OK' THEN GOTO END | 23 | Access refused: end silently -- the failure presentation is SGM580's own |
| CALL PGM(SFC739) PARM(&INNBR) | 29 | Run the interactive program, passing the internal user number |
| END: ENDPGM | 31 | End |

There is no batch submission (no SBMPGM/SBMJOB) and no GETUSR variant: this
CLP uses the standard SGM580 pattern with PRGNM set to its own program's
name (no program-name quirk in this module). &FLAG, &INCNTR, &NAME and
&CMD are declared but never referenced (observation O7).

### 2.2 SFC739.RPG (interactive program, 199 lines)

OPM RPG (cycle-less interactive: EXFMT + TAG/GOTO). Header: "Add Licencee
Class Master", author TEECH, written 22 Jul 2011. Modification history in
the header: 170415 TAYLH "Check user authority to access class"; 190815
TAYLH "Change screen title"; 060516 TAYLH "Add fields in SFRCLS"; 291216
TAYLH "Chg display msg".

File specifications (lines 13-18):

| Line | File | Type | Role | Status |
|---|---|---|---|---|
| 13 | SFC739FM | CF E WORKSTN | The entry screen | active |
| 14 | MENUCTL | IF E DISK | Menu control record, chained at key 1 (line 45, indicator 99 not tested) | active |
| 15 | *FRDTLL1 | IF E K DISK | Class-detail logical of the retired void check | commented out (column-7 '*') |
| 16 | SFRUAL | IF E K DISK | Licensee User Access List (added 170415) | active |
| 17 | SFRCLS | IF E K DISK | Licensee Class Master | active |
| 18 | *FCMST | IF E K DISK | Company master (legacy) | commented out (column-7 '*') |

Note: in lines 15 and 18 the column-7 comment marker replaced the first
character of the original file names, so the true names are shown as
"*FRDTLL1" and "*FCMST" (originally likely <C>FRDTLL1 and <C>FCMST --
Unable to determine from source code).

Other structures:

- ERR table (line 20, E 1 15 60): 7 messages numbered 01-07 (lines 193-199), verbatim text in section 17.
- *ENTRY PLIST (lines 38-39): one parameter, INNUMB numeric 5 0 -- the internal user number supplied by the controller.
- KLIST KUAL1 (lines 41-43): INNUMB + SFCLID, the composite key for every SFRUAL chain. SFCLID (the owning licensee) is implicitly retrieved from the just-chained SFRCLS record.
- SDS overlay (lines 22-27): QPROG, QPARMS, QJOBN, QUSER -- never referenced (observation O7).
- Work data structures TEMDAT/TEMMM/TEMDD (29-32) and ENDMSG/ERREND (34-36): never referenced (observation O7).
- Control blocks: Cmd 01 return (68); Cmd 02 search loop (73-93); Cmd 08 void block, fully commented (96-140); Cmd 09 add loop (144-149); typed-class verification (151-177); GETREC maintenance handoff (178-184); END (186-187).

The program performs no WRITE, UPDATE or DELETE operation on any file.

### 2.3 SFC739FM.DSPF (display file, 58 lines)

File-level keywords: DSPSIZ(24 80 *DS3), CHGINPDFT, MSGLOC(24), PRINT,
ROLLUP(88), ROLLDOWN(89). The PRINT keyword supports a print image that no
staged program uses; MSGLOC(24) is inoperative because the program never
sends message records (errors go to the ERROR output field); ROLLUP(88) is
the F8 key and the program never tests it (observation O7).

Record SCRN1: function keys CF01, CF02, CF07, CF09; KEEP. Fields:

| Row/Col | Content | Attributes |
|---|---|---|
| 1/2 | 'SFC739' | white |
| 1/18 | CTLCTR (REFFLD CTLCTR MENUCTL) | reverse image, white -- module control line |
| 2/18 | 'Licensee/Satellite Class Mainten-' + 'ance' (two literals, joined at column 39) | reverse image, white -- screen title |
| 21/2 | CTLSCR (REFFLD CTLSCR MENUCTL) | underlined, white -- screen description line |
| 1/65 | 'Date:' label | white |
| 1/71 | SCDATE 8Y 0 output, EDTWRD('  /  /    ') | highlighted, yellow -- date with century |
| 2/65 | 'Time:' label | white |
| 2/71 | TIME keyword | yellow -- 5250 clock display (no program field involved) |
| 10/15 | 'Class Number.:' label | white |
| 10/30 | CLS# 8Y 0 input, EDTCDE(Z) | yellow; under indicator 21: reverse image + position cursor (error state) |
| 10/39 | CRSE 8A output | never written by the program -- always blank (observation O3) |
| 20/12 | ERROR 60A output | red error line |
| 22/2 | 'Cmd 01=Return' | white |
| 22/31 | 'Cmd 02=SrchClass' | white |
| 22/67 | 'Cmd 07=Accept' | red |
| 23/67 | 'Cmd 09=AddRec' | green, highlighted, reverse image |

Source history stamps: originally created 91/05/15 (VINCENT), last saved
2015-08-19 15:10 by TAYLH (REL-V7R1M0) -- matching the 190815 "Change
screen title" header entry.

## 3. Functional Specification

### 3.1 Purpose

Provide a single gated doorway from which an authorized user can find a
licensee/satellite class (search or direct class number), be checked
against that class's licensee for access, be blocked unless the class is
ACTIVE, and be handed to the class-change helper; and can start the
add-class helper for new licensee classes. The screen itself never writes
data.

### 3.2 The entry screen

One screen (SCRN1): program reference, module control line and title, date
with century and clock, the class number entry field (8-digit,
zero-suppressed) with a never-filled course display area beside it, the red
error line, the screen description line, and the four command labels
'Cmd 01=Return', 'Cmd 02=SrchClass', 'Cmd 07=Accept', 'Cmd 09=AddRec'.
Full layout in section 14.

### 3.3 User commands

| Command | Key | Effect (from staged source) |
|---|---|---|
| Cmd 01 = Return | F1 | End the program back to the menu; nothing is written |
| Cmd 02 = SrchClass | F2 | Open the licensee class search helper (SFC746) with no franchise/location pre-filter; loop until a class that exists and whose licensee the user is entitled to comes back; an entitled, active class goes straight to the change helper |
| Cmd 07 = Accept | F7 | After a successful verification of the typed class number, hand the internal user number and class number to the class-change helper (SFC748) |
| Cmd 09 = AddRec | F9 | Invoke the add-class helper (SFC738) with the internal user number and the class number |
| Enter (no key) | - | Run the same verification as Cmd 07 on the typed class number, then redraw the screen; the class is not opened |
| (Cmd 08 void) | F8-adjacent | Retired: the whole block is commented out; F8 itself (roll-up) is never processed |

### 3.4 What the module does with the class

- Read: chains the Licensee Class Master (SFRCLS) on the class number -- on the search path (line 80) and on the typed path (line 151).
- Verify: licensee access via the Licensee User Access List (SFRUAL, key = internal user number + owning licensee of the just-read class; lines 82 and 158), then status ('V' refused with its own message, any non-'A' refused separately; lines 164-174).
- Hand off: change helper SFC748 (search path success, or Cmd 07 after a clean verification); add helper SFC738 (Cmd 09).
- Write: nothing. No file is ever updated by this program.

### 3.5 Cancel behaviour

Cmd 01 ends immediately; the controller has no steps after the program
call, so the user is back at the menu. There is no confirmation because
nothing can be in progress on this screen itself. The search helper's own
exit does not provide a clean "back to the entry screen": its return key
leaves the class number at 0, the caller's chain fails, and the search
re-opens (see BR-004/BR-005 and Known Gaps).

## 4. Logical Application Structure

### 4.1 CL controller SFC739CL (step sequence)

1. Read the signed-in user ID (RTVUSRPRF).
2. CALL SGM580 -- access check ('SCH', minimum level 1, 'SFC739'); receives the internal user number.
3. Cancel code not 'OK' -> END (silent; SGM580 presents its own message).
4. CALL SFC739 with the internal user number.
5. END.

### 4.2 Interactive program SFC739 (structure)

```
INIT
  CHAIN MENUCTL key 1 (ind 99 unchecked)        -- control lines -> screen
  CALL DAT508 -> SCDATE (screen date, century)
  TIME TTIME (not displayed by the program; the screen shows its own clock)
  CALL DAT507 (DMY -> YMD) -> CURDTE; CURYM copy (unused)
START:
  EXFMT SCRN1
  reset indicators 21-27 (MOVEA '0000000' *IN,21); ERROR = blanks
  IF Cmd 01 (KA) -> END
  IF Cmd 02 (KB):                      DO
      CALL SFC746 (FID#=0, SCHSTR=0, CLS# returned)
      CHAIN SFRCLS on returned CLS# (N98)
        IF found:
          CHAIN SFRUAL on KUAL1 (ind 97)
            IF not authorised -> ERR 06, SETON 21, GOTO START
          IF status = 'A' -> GOTO GETREC
        (not found / not active) -> loop: search again
      ENDDO
  (Cmd 08 void block: entirely commented out)
  IF Cmd 09 (KI):                      DO
      CALL SFC738 (INNUMB, CLS#)        -- no visible exit in this program
      ENDDO
  CHAIN SFRCLS on typed CLS# (N98)
    IF not found -> ERR 01, SETON 21, GOTO START
    CHAIN SFRUAL on KUAL1 (ind 97)
      IF not authorised -> ERR 06, SETON 21, GOTO START
    IF status = 'V' -> ERR 05, SETON 21, GOTO START
    IF status <> 'A' -> ERR 07, SETON 21, GOTO START
  IF NOT Cmd 07 (NKG) -> GOTO START   -- Enter only verifies
GETREC:
  CALL SFC748 (INNUMB, CLS#)
  GOTO START
END:  SETON LR
```

The DO/ENDDO pairs used as IF/ENDIF are the standard OPM idiom (the source
pre-dates ILE structured IF at this level of nesting); indicator logic is
described in section 6.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User picks "Licensee Class Maintenance" on the Music School
   Administration menu; SFC739CL runs the entry access check and starts
   SFC739 with the internal user number.
2. The entry screen appears (control lines, date, clock, class number
   field, command labels).
3. Return path: Cmd 01 ends the module.
4. Search path: Cmd 02 opens the class search helper (module S681's SFC746,
   no pre-filters). The user marks a class 'X' and confirms. The caller
   re-reads the class: if it no longer exists or is not ACTIVE, the search
   simply re-opens; if the user is not entitled to the class's licensee,
   the access message appears on the entry screen; otherwise the
   class-change helper opens.
5. Add path: Cmd 09 invokes the add-class helper (internals not staged).
6. Typed path: the user enters a class number and presses Enter and/or
   Cmd 07. Verification runs in order -- exists, licensee entitlement, not
   voiding, active -- each failure putting its message on the red line and
   highlighting the field. Only Cmd 07 after a clean verification opens
   the class in the change helper.
7. When any helper returns, the entry screen redraws for the next action.
8. Nothing in this program writes a file; all data changes live in the
   helpers.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be rendered separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee Class Maintenance"] --> B["Controller SFC739CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC739"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown"]
    D -- "yes" --> F["Entry screen: class number entry, control lines, date and time"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: nothing was written"]
    G -- "no" --> K{"Cmd 02 SearchClass pressed"}
    K -- "yes" --> L["Class search helper opens over the licensee class master"]
    L --> M{"Selected class exists and user is linked to its licensee"}
    M -- "access refused" --> N["Access error on red line, field highlighted, back to entry screen"]
    N --> F
    M -- "yes" --> P{"Class status is ACTIVE"}
    P -- "no" --> L
    P -- "yes" --> Q["Class-change helper opens for the selected class"]
    Q --> F
    K -- "no" --> R{"Cmd 09 AddRec pressed"}
    R -- "yes" --> S["Add-class helper opens, class number returned -- internals not staged"]
    S --> F
    R -- "no" --> T["Entered class number verified: exists, licensee access, not voiding, active"]
    T --> U{"Verification failed"}
    U -- "yes" --> V["Error on red line, class number highlighted, screen redrawn"]
    V --> F
    U -- "no" --> W{"Cmd 07 Accept pressed"}
    W -- "no" --> F
    W -- "yes" --> Q
```

## 6. Decision Logic

Command dispatch (indicators set by the 5250 data stream for the function
keys defined on the record):

| Condition | Indicator | Line(s) | Result |
|---|---|---|---|
| Cmd 01 (F1) | KA | 68 | GOTO END (seton LR) |
| Cmd 02 (F2) | KB | 73-93 | Search loop (see below) |
| Cmd 09 (F9) | KI | 144-149 | CALL SFC738 loop (see below) |
| Cmd 07 (F7) pressed | KG | 177 | falls through to GETREC (maintenance handoff) |
| Cmd 07 not pressed | NKG | 177 | GOTO START (redraw) |

Typed-path verification chain (runs for every key that is not F1, F2 or
F9; order matters -- first failing gate wins):

| Order | Test | Operation | Fail result |
|---|---|---|---|
| 1 | Class exists | CHAIN SFRCLS on typed CLS# (line 151, ind 98) | ERR 01 "Class not exits, please check !" ; ind 21 (field highlighted + cursor) ; GOTO START |
| 2 | Licensee entitlement | CHAIN SFRUAL on KUAL1 = INNUMB + SFCLID of the read class (line 158, ind 97) | ERR 06 "You are not authorised to access this class.Pls check." ; ind 21 ; GOTO START |
| 3 | Not voiding | SFCSTS = 'V' (line 165) | ERR 05 "Class record BEING VOIDED......." ; ind 21 ; GOTO START |
| 4 | Active | SFCSTS <> 'A' (line 170) | ERR 07 "Class record not in ACTIVE status." ; ind 21 ; GOTO START |
| 5 | Accept key | NKG (line 177) | plain Enter: silent redraw |

Search-path logic (Cmd 02, lines 73-93):

| Step | Test | Result |
|---|---|---|
| 1 | CALL SFC746 with FID#=0 and SCHSTR=0 (no pre-filters); CLS# returned by the helper | continue |
| 2 | CHAIN SFRCLS on returned CLS# (line 80, ind 98); not found (e.g. helper returned 0) | DO exits, loop repeats the search |
| 3 | CHAIN SFRUAL (line 82, ind 97); not authorised | ERR 06, ind 21, GOTO START (leaves the loop to the entry screen) |
| 4 | SFCSTS = 'A' (line 88) | GOTO GETREC -- open the change helper |
| 5 | any other status | loop repeats the search |

The status re-check is defensive: the search helper only lists classes of
the requested status, so a returned row is normally already ACTIVE.

Indicator reset: after every EXFMT, `MOVEA '0000000' *IN,21` clears
indicators 21-27 and ERROR is blanked (lines 65-66); indicator 21 alone
carries the error/highlight state into the next display.

## 7. State Transitions

This program changes no state; it gates on the class status stored in the
Licensee Class Master (SFRCLS field SFCSTS). Statuses observable from the
staged source:

| Status | Meaning (business) | This module's treatment |
|---|---|---|
| 'A' | ACTIVE -- class open for maintenance | Only status that may be opened (both search and typed paths) |
| 'V' | Being voided | Refused with ERR 05; never opened |
| other values | exist (ERR 07 proves it) -- full set Unable to determine from source code | Refused with ERR 07 on the typed path; search path silently re-searches |

State changes (activation, voiding, etc.) happen outside this module: the
retired Cmd 08 block proves voiding was once initiated from here (CALL
'SFC750'), and the change helper SFC748's effect on status is Unable to
determine from source code.

## 8. Business Rules

The complete Business Rules Wiki (SFC739-Business-Rules-Wiki.md) is
embedded below verbatim.

# Licensee Class Maintenance

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee Class Maintenance module
(menu S670: controller program SFC739CL, interactive program SFC739) in plain
business language. It is one of four module documents; the companion
documents are the User Stories, the ERD, and the Complete Functional
Specification (which embeds this wiki in full).

The module is the front door for maintaining classes belonging to Yamaha's
licensee and satellite music schools. From a single entry screen an
authorized user finds a licensee class (by search or by typing its class
number), is checked against the licensee-access list for that class, and is
then handed either to the class-change helper or to the add-class helper.
The entry program itself only looks data up: it writes nothing. What the
class can actually be changed to is decided inside the helper programs.

Source basis: staged members SFC739CL.CLP (31 lines), SFC739.RPG (199
lines, of which 98 are full comment lines and none are commented-out code
via the '-' column-7 marker), SFC739FM.DSPF (58 lines) in
01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance, plus the staged source
of the search helper SFC746. No live system access was used; wherever the
staged source cannot prove a behaviour, the statement reads exactly "Unable
to determine from source code."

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

The Licensee Class Maintenance menu (on-screen title "Licensee/Satellite
Class Maintenance") is the entry point of a three-program family that looks
after the class master for licensee and satellite schools:

| Program | Type | Purpose |
|---|---|---|
| SFC739CL | CL controller | Access check (SGM580); resolves the user's internal number; runs the entry program |
| SFC739 | Interactive RPG | Entry screen: read a class number (typed or found via search), verify it exists, verify the user's access to its licensee, verify its status, then hand the user to the right helper. Reads only -- it never updates a file |
| SFC739FM | Display file | The single entry screen (title "Licensee/Satellite Class Maintenance") with Cmd 01/02/07/09 |
| SFC746 | Class search helper | Pops up a selectable list of licensee classes (this is also the stand-alone "Licensee/Satellite Class Info Enq" menu, S681); returns the class the user marks for selection |
| SFC738 | Add-class helper | Invoked by Cmd 09 to add a new licensee class. Source not staged: behaviour Unable to determine from source code |
| SFC748 | Class-change helper | Invoked by Cmd 07 on a validated, active, authorised class. Source not staged: behaviour Unable to determine from source code |
| SFC750 | Void helper (retired) | Was invoked by the former Cmd 08 "Void Class + All detail"; the whole Cmd 08 block is commented out in the source and is not reachable |

A "licensee" is a franchised/satellite school operator; each class belongs to
one licensee. On top of the school-user access check at entry, the module
enforces per-licensee access: the user's internal number must appear in the
licensee user access list for the licensee that owns the class.

The entry program performs no adds, changes or deletes itself; every update
path leads into a helper program.

## 2. How to Access This Module

This module is offered as menu option "Licensee Class Maintenance" (S No
670) in the Music School Administration menu. Entry is protected by the
standard school-user access check (user group 'SCH', minimum access level 1,
program name 'SFC739'); a user who fails the check never sees the screen.
After that gate, every class read is additionally checked against the
licensee user access list (see BR-006).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 670) | (option number not confirmed from source) | SFC739CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC739-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee Class Maintenance Entry Screen | P0 | BR-001, BR-002, BR-015 |
| US-002 | Find a Licensee Class by Search | P0 | BR-004, BR-005, BR-006 |
| US-003 | Enter a Class Number Directly and Have It Verified | P0 | BR-006, BR-007, BR-008, BR-009, BR-011 |
| US-004 | Only Touch Classes of My Own Licensee | P0 | BR-002, BR-006 |
| US-005 | Open an Active Class for Maintenance | P0 | BR-009, BR-010 |
| US-006 | Add a New Licensee Class | P0 | BR-012 |
| US-007 | Leave the Module; Voiding Is No Longer Offered | P0 | BR-003, BR-013, BR-014 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC739'. If the check does not return OK, the controller ends
immediately: no screen and no message raised by the controller itself (the
failure presentation is the shared check program's own).

Source: SFC739CL.CLP lines 20-23 -- RTVUSRPRF followed by CALL SGM580 with
PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL),
&MINLVL = 1, &PRGNM = 'SFC739'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The user's internal number travels with every action

The access check converts the signed-in user into an internal user number,
and the controller passes that number to the entry program as its only
input. Every per-class access decision in this module is made against that
number (unlike some sibling enquiry modules, which receive the number and
never use it).

Source: SFC739CL.CLP line 29 (CALL PGM(SFC739) PARM(&INNBR)); SFC739.RPG
*ENTRY PLIST PARM INNUMB (line 39); INNUMB is a key part of both access-list
lookups (lines 41-43 KLIST, 82 and 158 CHAIN SFRUAL).

### BR-003: This entry screen changes nothing itself

The entry program only reads: the menu control record, the licensee class
master, and the licensee user access list. It contains no file write,
update or delete of any kind. All actual adding and changing of class data
happens inside the helper programs (BR-010, BR-012).

Source: SFC739.RPG -- file specifications lines 13-18 (SFC739FM workstation
file; MENUCTL, SFRUAL, SFRCLS read-only input files); the only CALLs to
helper programs are at lines 75 (SFC746), 145 (SFC738) and 180 (SFC748); no
WRITE/UPDATE/DELETE operation appears in the active code.

### BR-004: Cmd 02 searches the licensee classes

Cmd 02 (SrchClass) opens the licensee class search helper over the licensee
class master. The user narrows and marks a class there; when a class is
confirmed for selection, control returns here with that class number. If no
usable class comes back, the search is simply offered again: the search
cycles until a class passes the existence, access and active-status checks,
or the user's access is refused (BR-006).

Source: SFC739.RPG lines 73-93 -- Cmd 02 (indicator KB) loop: CALL 'SFC746'
with a zero franchise filter, a zero location filter and the class number
returned by the helper; CHAIN SFRCLS; go to the maintenance handoff only on
a found, authorised, active class; otherwise the loop repeats the CALL.
SFC746.RPG lines 208-213 -- a row marked 'X' with the helper started in
selection mode returns its licensee, location and class number to the
caller.

### BR-005: A searched class must be active before it can be maintained

From the search path, only a class whose status is 'A' (active) proceeds to
maintenance. A class found but not active, or a class that no longer exists
when it is re-read, sends the user back to the search screen; a class whose
licensee the user is not entitled to produces the access error (BR-006).

Source: SFC739.RPG lines 80-93 -- after the search returns: CHAIN SFRCLS
(indicator 98); if found, access-list check then test class status equals
'A' (line 88) with the handoff on success; every non-success path falls
through to the loop-end at lines 91-93, re-invoking the search helper.

### BR-006: A class may only be opened when the user is linked to its licensee

Before any class is read for maintenance (search path or typed path), the
user's internal number is checked against the licensee user access list for
the licensee that owns the class. No access-list entry means the message
"You are not authorised to access this class.Pls check." on the red error
line, the class number field highlighted, and control back to the entry
screen. This per-licensee gate was added on 17/04/2015.

Source: SFC739.RPG key list KUAL1 (internal number + licensee of the read
class, lines 41-43), CHAIN SFRUAL at lines 82-90 (search path) and 158-163
(typed path); not-found produces message 06 (table entry line 198) with the
error flag; the SFRUAL file specification (line 16) and the typed-path
chain (line 158) carry the sequence-area marker '17045', matching the
170415 history entry "Check user authority to access class".

### BR-007: The class number must name an existing class

On the typed path (class number entered on the entry screen), the class
must exist in the licensee class master. A missing class produces "Class
not exits, please check !" (source wording kept verbatim, including the
spelling) on the red error line with the class number field highlighted.

Source: SFC739.RPG lines 151-156 -- CHAIN SFRCLS on the entered class
number; not-found loads message 01 (table entry line 193) and returns to
the entry screen.

### BR-008: A class that is being voided is locked out

A class whose status is 'V' (being voided) is refused with "Class record
BEING VOIDED......." and cannot be opened for maintenance.

Source: SFC739.RPG lines 164-169 -- class status equals 'V' loads message
05 (table entry line 197); the history entry 291216 "Chg display msg" and
the sequence markers '29126' show this replaced the former single
not-active test (the older check is still visible, commented, on line 164).

### BR-009: Only an active class can be maintained

After the voiding check, a class whose status is not 'A' (active) is refused
with "Class record not in ACTIVE status." Only active classes reach the
maintenance handoff.

Source: SFC739.RPG lines 170-174 -- class status not equal to 'A' loads
message 07 (table entry line 199); active status is also the gate on the
search path (BR-005).

### BR-010: Cmd 07 opens the chosen class in the class-change helper

Once the entered class passes existence, licensee-access and status checks,
Cmd 07 (Accept) hands the user's internal number and the class number to
the class-change helper, which presents the class itself for maintenance.
What the helper allows to be changed and which files it writes is Unable to
determine from source code (SFC748 not staged). When the helper returns,
the entry screen re-appears.

Source: SFC739.RPG line 177 (without Cmd 07 the verified entry just
re-displays) and lines 178-184 -- GETREC: CALL 'SFC748' with the internal
number and the class number, then return to the entry screen.

### BR-011: Pressing Enter only verifies

With a class number typed but no function key, the entry program runs the
same verifications (exists, licensee access, not voiding, active) and then
redraws the screen. The class is only opened in the change helper through
Cmd 07 (BR-010).

Source: SFC739.RPG lines 151-177 -- the verification block runs for every
key that is not Cmd 01, Cmd 02 or Cmd 09; line 177 sends a screen redraw
whenever Cmd 07 was not pressed.

### BR-012: Cmd 09 adds a new licensee class through the add-class helper

Cmd 09 (AddRec) invokes the add-class helper, passing the user's internal
number and receiving the class number involved. The add screen itself, the
fields captured and the files written are Unable to determine from source
code (SFC738 not staged).

Source: SFC739.RPG lines 144-149 -- Cmd 09 (indicator KI) block: CALL
'SFC738' with the internal number and the class number (8-digit); the
loop-exit mechanism for this block is not visible in SFC739 itself
(see Known Gaps).

### BR-013: Voiding a class is no longer offered from this screen

The module once offered a Cmd 08 "Void Class + All detail" that checked the
class existed, was active and had no processed detail records, then called
a void helper (SFC750). The entire Cmd 08 block is commented out in the
source and cannot be triggered; its three messages remain in the message
table but are never shown. No class deletion or void path exists in the
active code of this module.

Source: SFC739.RPG lines 96-140 (whole block carries the column-7 comment
marker, including the call to 'SFC750' at lines 136-138); messages 02-04 at
table lines 194-196 are referenced only from that commented block.

### BR-014: Cmd 01 leaves the module at any time

Cmd 01 (Return) from the entry screen ends the entry program and, with it,
the controller. Nothing is written, so there is nothing to undo.

Source: SFC739.RPG line 68 (Cmd 01, indicator KA, branches to the end of
the program at lines 186-187); SFC739CL.CLP has no further steps after the
program call.

### BR-015: The screen shows the shared control lines, the date and the time

At start the module reads the shared menu control record; its two control
lines fill the screen's header line and description line. The screen also
shows the current date (day/month/year, century included) and the current
time.

Source: SFC739.RPG line 45 (chain of MENUCTL record 1 -- the same-named
control fields flow to the display file), lines 49-52 (date-with-century
utility and clock read); SFC739FM.DSPF lines 20-41 (control lines on rows 1 and
21, the 'Date:' label with the day/month/year display mask at row 1 columns
65-78, and the 'Time:' label with its display area at row 2 columns 65-75).

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee Class Maintenance" from the menu; the
   controller SFC739CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC739'). If the check does not return OK, the run ends
   silently; otherwise the user's internal number is passed to the entry
   program.
3. The entry screen appears: class number field (blank), program reference,
   module/screen control lines, date and time.
4. The user either:
   - presses Cmd 01 (Return) to leave;
   - presses Cmd 02 (SrchClass): the class search helper opens; the user
     marks a class and confirms it. Only a class that exists, belongs to a
     licensee the user is authorised for, and is active leads on; anything
     else repeats the search (a failed licensee check bounces to the entry
     screen with the access error);
   - presses Cmd 09 (AddRec): the add-class helper opens (its internals are
     not staged);
   - or types a class number and presses Enter and/or Cmd 07 (Accept): the
     class is verified (exists, licensee access, not voiding, active);
     errors appear on the red line with the field highlighted; on a clean
     verification Cmd 07 opens the class in the class-change helper.
5. When a helper returns, the entry screen re-appears for the next action.
6. This module itself never writes a file; all class adds and changes are
   made inside the helpers.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee Class Maintenance"] --> B["Controller SFC739CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC739"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown"]
    D -- "yes" --> F["Entry screen: class number entry, control lines, date and time"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: nothing was written"]
    G -- "no" --> K{"Cmd 02 SearchClass pressed"}
    K -- "yes" --> L["Class search helper opens over the licensee class master"]
    L --> M{"Selected class exists and user is linked to its licensee"}
    M -- "access refused" --> N["Access error on red line, field highlighted, back to entry screen"]
    N --> F
    M -- "yes" --> P{"Class status is ACTIVE"}
    P -- "no" --> L
    P -- "yes" --> Q["Class-change helper opens for the selected class"]
    Q --> F
    K -- "no" --> R{"Cmd 09 AddRec pressed"}
    R -- "yes" --> S["Add-class helper opens, class number returned -- internals not staged"]
    S --> F
    R -- "no" --> T["Entered class number verified: exists, licensee access, not voiding, active"]
    T --> U{"Verification failed"}
    U -- "yes" --> V["Error on red line, class number highlighted, screen redrawn"]
    V --> F
    U -- "no" --> W{"Cmd 07 Accept pressed"}
    W -- "no" --> F
    W -- "yes" --> Q
```

## 6. Validation Rules

All validations of the typed class number run inside the entry program; any
failure loads the message onto the screen error line (red, row 20),
highlights the class number field, and redraws the screen.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Class number must name an existing licensee class | Class Number (typed path) | "Class not exits, please check !"; class number highlighted |
| V2 | User must be linked to the licensee that owns the class | Internal user number + class licensee (both typed and search paths) | "You are not authorised to access this class.Pls check."; class number highlighted; search path returns to the entry screen |
| V3 | Class must not be voiding | Class status 'V' | "Class record BEING VOIDED......."; class number highlighted |
| V4 | Class must be active | Class status not 'A' | Typed path: "Class record not in ACTIVE status."; search path: no message, the search screen simply re-opens |
| V5 | Maintenance handoff requires Cmd 07 | Verification result + Cmd 07 | Without Cmd 07 the verified class is not opened; the screen redraws (no message) |

Search-path note: the search loop repeats until a class that exists, is
authorised and is active comes back from the helper; only a licensee-access
refusal leaves the loop, and it lands back on the entry screen.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User (resolved by SGM580; no file in this module) | The signed-in user, resolved at entry into an internal user number, a user level and a school number | gate at entry; the internal number drives every licensee-access check |
| Licensee Class Master (SFRCLS) | One record per licensee/satellite class: class number, owning licensee, status, and the class details maintained by the helpers | read here to verify and open a class; written by the helpers (not staged) -- Unable to determine from source code |
| Licensee User Access List (SFRUAL) | Which internal user numbers are entitled to which licensee's classes | read for every class access; no maintenance screen exists in this module |
| Menu Control (MENUCTL) | Shared control record (key 1) holding the module and screen description lines | read once at start |
| Class Detail (logical file referenced only from the commented-out void block) | Per-date class detail records the retired void check scanned for processed entries | no longer read by active code |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC739CL | Access check (user group 'SCH', minimum level 1, program 'SFC739') | Available (staged, _SUBPROGRAMS) |
| SFC739 | SFC739CL | The entry program (this module) | Available (SCSRC) -- staged with this module |
| SFC746 | SFC739 (Cmd 02) | Licensee class search helper; returns the class marked for selection | Available (staged in the SFC746CL_LicenseeSatellite_Class_Info_Enq module folder) |
| SFC738 | SFC739 (Cmd 09) | Add-class helper | Not found |
| SFC748 | SFC739 (Cmd 07) | Class-change helper | Not found |
| SFC750 | (commented-out Cmd 08 only) | Void helper of the retired void function | Not found |
| SFC749 | (commented-out call only) | Earlier search helper replaced by SFC746 | Not found |
| DAT508 | SFC739 | Current date with century (day/month/year) for the screen | Available (CTLSRC; staged with real content) |
| DAT507 | SFC739 | Date format conversion (day-month-year to year-month-day) | Available (CTLSRC; staged with real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC739FM | SFC739 | The entry screen (single display record) | Available (SCSRC) -- staged with this module |
| MENUCTL | SFC739 | Shared control record read once at start; its two control lines fill the screen header and description lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SFRCLS | SFC739 (read), SFC746 (read) | Licensee Class Master | Not found (file definition not staged; the file is used by many staged SFC-family programs) |
| SFRUAL | SFC739 | Licensee User Access List for the licensee-access check | Not found (file definition not staged; used by many staged SFC-family programs) |
| Commented-out file references (shown as "*FRDTLL1" and "*FCMST" in the source; the leading character of the original file names was replaced by the comment marker) | none -- both file specifications are commented out | Former class-detail and company-master reads | Not found |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC739' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Read/open a class | The user's internal number must be listed in the Licensee User Access List for the licensee owning the class | Enforced on both the search path and the typed path; refusal shows the access message (BR-006) |
| Add a class (Cmd 09) | Entry-level school-user check only in the staged source | Any further restriction inside the add helper is Unable to determine from source code (SFC738 not staged) |
| Change a class (Cmd 07) | Entry check + licensee-access check + class status checks | What the change helper itself permits or further restricts is Unable to determine from source code (SFC748 not staged) |

The controller passes program name 'SFC739' -- its own program's name -- to
the access check; there is no program-name variation in this CLP (contrast
the known family quirks elsewhere in the batch). The CLP is the same
standard template also used by sibling controller SFC/SST programs (for
example SST741CL of S669), differing only in the program-name value and the
business call target.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). Messages 02, 03 and 04 belong to the retired void function and
are no longer reachable; the table still carries them:

| # | Message (verbatim) | When Shown | Status |
|---|---|---|---|
| 01 | Class not exits, please check ! | Typed class number not found in the licensee class master | Active |
| 02 | Please specify CLASS# to Void ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 03 | Class not in 'ACTIVE' status, not allowed to VOID ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 04 | Class record had PROCESSED, not allowed to VOID ! | (void function retired) | Dormant -- referenced only from commented-out code |
| 05 | Class record BEING VOIDED....... | Selected class status is 'V' | Active |
| 06 | You are not authorised to access this class.Pls check. | User is not linked to the class's licensee in the access list | Active |
| 07 | Class record not in ACTIVE status. | Typed-path class status is neither 'V' nor 'A' | Active |

The message area is the red line at row 20; on every error the class number
field is shown highlighted/protected until the next entry.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Add helper not staged | SFC738 is not in staging: which fields a new licensee class needs, which files the add writes, and what further validation it applies cannot be documented. | BR-012; US-006 |
| Change helper not staged | SFC748 is not in staging: what may be changed on an open class, and which files it writes, cannot be documented. | BR-010; US-005 |
| Cmd 09 loop exit not visible | The Cmd 09 block calls the add helper inside a loop with no visible exit in this program; how control comes back to the entry screen after an add session depends on internals of the unstaged helper: Unable to determine from source code. | BR-012; US-006 |
| Void function silently retired | Cmd 08 and its void helper call are fully commented out; three message-table entries remain. A modern replacement should decide explicitly whether licensee classes still need a void-with-detail capability. | BR-013; US-007 |
| File definitions not staged | Neither the Licensee Class Master (SFRCLS) nor the Licensee User Access List (SFRUAL) definitions are staged; field lists for the ERD come from usage across staged programs only. | BR-006, BR-007 to BR-009 |
| Search cannot be refused outright | The search loop re-opens until a valid, authorised, active class comes back or the licensee check refuses; a "cancel back to the entry screen" path from the search helper is not visible (the helper's exit key returns a class number of 0, which re-triggers the search). | BR-004, BR-005; US-002 |
| Course display field never filled | The entry screen shows a course-code display area beside the class number, but the staged entry program never populates it: it always displays blank. | US-003 |
| Access list maintenance lives elsewhere | There is no screen in this module to maintain who may access which licensee; entitlement changes must be made wherever the Licensee User Access List is maintained (not found in this module's scope). | BR-006; US-004 |

## 12. Considerations for Modernisation

1. **Stage or rebuild SFC738 and SFC748** (add and change helpers). They
   hold the actual class maintenance rules; without them the module's
   update behaviour cannot be specified.
2. **Decide the fate of voiding.** The Cmd 08 "Void Class + All detail"
   function (and its SFC750 helper) was removed by commenting out. Either
   restore an explicitly documented void/cancel workflow or delete the dead
   block and its three dormant messages.
3. **Model the licensee-access rule natively.** The per-licensee gate (user
   number plus class licensee against the Licensee User Access List) is the
   module's core security rule; it maps directly to a role/scope check in a
   modern authorisation framework. Publish an admin path for maintaining
   that list.
4. **Make the search a proper cancellable lookup.** In a modern UI the
   class picker should allow return without selection; today the caller
   re-opens the picker until a usable class is returned.
5. **Replace the shared utilities** (SGM580 gate, DAT508, DAT507, MENUCTL
   header lines) with platform-native identity, date and screen-label
   facilities.
6. **Remove dead artefacts:** the two commented-out file references, the
   unused course display area, the unprocessed roll-up key definition, and
   the never-used work fields (date/time work areas, job/user system
   fields) all date from earlier designs.

## 9. User Stories

The complete User Stories document (SFC739-User-Stories.md) is embedded below verbatim.

# Licensee Class Maintenance

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Licensee
Class Maintenance module (SFC739CL/SFC739) from the perspective of the
people who use it. Stories are written in plain business language, grouped
by theme, so that business stakeholders, product owners, and testers can
review them without needing to understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something]
so that [I get a business outcome]. Acceptance criteria describe what must be
true for the story to be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee Class Maintenance (S670) |
| Primary Program | SFC739 |
| Controller | SFC739CL |
| Helper programs | SFC746 (class search, staged), SFC738 (add, not staged), SFC748 (change, not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee / Satellite Class Administration |
| Primary Users | Authorized school administration users maintaining licensee/satellite classes (school user group, minimum access level 1, plus a licensee-access entitlement per class) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC739CL.CLP, SFC739.RPG, SFC739FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 5 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the entry screen (with the standard entry access check and user identification) |
| Epic 2: Locating the Class | US-002, US-003 | Finding a licensee class by search or by typed class number, with verification |
| Epic 3: Licensee Scope | US-004 | Only touching classes of licensees the user is entitled to |
| Epic 4: Maintenance Actions | US-005, US-006 | Opening an active class in the change helper; adding a new class |
| Epic 5: Leaving the Module | US-007 | Returning to the menu; the retired void function |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee Class Maintenance" (S No 670; option number not confirmed from
source). Entry is protected by the standard school-user access check (user
group 'SCH', minimum access level 1, program name 'SFC739'). After entry,
each class is additionally checked against the licensee user access list.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC739CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee Class Maintenance Entry Screen

**As a** school administration user authorized for licensee work,
**I want to** open the "Licensee/Satellite Class Maintenance" entry screen,
**so that** I can start finding, opening or adding a licensee class.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC739'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then my internal user number is resolved and
  carried into the entry screen, where it drives every later
  licensee-access check.
- Given the screen opens, then it shows the program reference 'SFC739', the
  module control line and the title "Licensee/Satellite Class Maintenance",
  the current date (day/month/year, century included) and time, the class
  number entry field, the red error line, the screen description line, and
  the command labels 'Cmd 01=Return', 'Cmd 02=SrchClass', 'Cmd 07=Accept'
  and 'Cmd 09=AddRec'.
- Given I am on the screen, then nothing is created or changed by simply
  being there: the entry program writes nothing itself.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (internal
user number), BR-003 (entry screen changes nothing), BR-015 (control lines,
date and time) -- Business Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen (record SCRN1, 24
rows by 80 columns). (green-screen title: "Licensee/Satellite Class
Maintenance")

Row 1 shows the program reference 'SFC739' at column 2, the module control
line at column 18 (reverse video), "Date:" at column 65 and the current
system date at column 71 (yellow, dd/mm/yyyy display). Row 2 shows the title
at column 18 (reverse video) and "Time:" with the current time at columns 65
and 71 (yellow). Row 10 carries "Class Number.:" at column 15, the class
number entry field (8-digit, zero-suppressed, yellow) at column 30 and a
course display area at column 39. The red error line is at row 20 column 12.
Row 21 shows the screen description line (underlined) from column 2. Command
labels: 'Cmd 01=Return' (row 22 column 2), 'Cmd 02=SrchClass' (row 22 column
31), 'Cmd 07=Accept' (row 22 column 67, red) and 'Cmd 09=AddRec' (row 23
column 67, green).

---

## Epic 2: Locating the Class

---

### US-002 | Find a Licensee Class by Search

**As a** school administration user,
**I want to** search the licensee classes in a picker screen instead of
remembering a class number,
**so that** I can open the class I need reliably.

**Priority:** P0 -- Must Have | **Confidence:** Medium (the search helper
itself is documented from its staged source; its full filter layout belongs
to module S681)

#### Acceptance Criteria

- Given I press Cmd 02 (SrchClass) on the entry screen, then the licensee
  class search helper opens over the licensee class master with no
  franchise and no location pre-filter.
- Given I mark a class row for selection and confirm it in the helper, then
  the entry program re-reads that class; if the class exists, I am entitled
  to its licensee and its status is ACTIVE, the class-change helper opens
  for it directly.
- Given the class that came back does not exist any more, or it exists but
  is not ACTIVE, then the search screen simply re-opens and I must choose
  again (no message is raised on the entry screen for these two cases).
- Given the chosen class belongs to a licensee I am not entitled to, then
  the search loop ends and the entry screen re-appears with "You are not
  authorised to access this class.Pls check." on the red error line.
- Given I try to leave the search helper without selecting a usable class,
  then the caller receives no usable class number and re-opens the search:
  a plain "cancel back to the entry screen" is not visible in the staged
  source (see Known Gaps).

**Business Rules Covered:** BR-004 (search invocation and loop), BR-005
(active-only gate on the search path), BR-006 (licensee-access check) --
Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee class search helper (the SFC746 picker, documented in
full under module S681 "Licensee/Satellite Class Info Enq"). From this
module's side only the contract is visible: it is opened with no pre-set
filters and returns the licensee, location and class number of the row the
user marks for selection.

---

### US-003 | Enter a Class Number Directly and Have It Verified

**As a** school administration user,
**I want to** type a known class number on the entry screen and have it
checked immediately,
**so that** I can see straight away whether the class can be opened.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I type a class number and press Enter, then the class is verified
  and the screen redraws; the class is not opened until I press Cmd 07
  (Accept).
- Given the class number does not exist in the licensee class master, then
  "Class not exits, please check !" is shown on the red error line and the
  class number field is highlighted.
- Given the class exists but I am not entitled to its licensee, then
  "You are not authorised to access this class.Pls check." is shown and the
  field is highlighted.
- Given the class exists, is mine to touch, but its status is 'V'
  (voiding), then "Class record BEING VOIDED......." is shown.
- Given the class status is anything other than 'A' (active) or 'V', then
  "Class record not in ACTIVE status." is shown.
- Given a course display area sits beside the class number field, then note
  that this module never populates it: it always shows blank (see Known
  Gaps).

**Business Rules Covered:** BR-006, BR-007, BR-008, BR-009, BR-011 --
Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen. "Class Number.:" at
row 10 column 15; the 8-digit entry field at row 10 column 30 (zero-
suppressed, yellow; shown highlighted and cursor-positioned after an error);
the (never-filled) course display area at row 10 column 39; the red 60-
character error line at row 20 column 12.

---

## Epic 3: Licensee Scope

---

### US-004 | Only Touch Classes of My Own Licensee

**As a** franchise/satellite operations user,
**I want to** be blocked from classes of licensees I do not look after,
**so that** each licensee's class data stays under its own administrators.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given any class is about to be read for maintenance -- whether found via
  the search helper or typed directly -- then my internal user number and
  the owning licensee of that class are checked against the licensee user
  access list.
- Given no access-list entry links me to that licensee, then the class is
  not opened and "You are not authorised to access this class.Pls check."
  is shown on the red error line.
- Given an access-list entry exists, then the check passes silently and the
  status rules (voiding/active) decide whether the class can be opened.
- Given I need access to another licensee, then this module offers no way
  to grant it: the licensee user access list is maintained elsewhere
  (outside this module).

**Business Rules Covered:** BR-002 (internal number carried everywhere),
BR-006 (the access rule itself) -- Business Rules Wiki sections 4 and 9

#### User Interface

No dedicated screen: the entitlement check runs behind the entry screen and
the search path; the only visible effect is the access error message.

---

## Epic 4: Maintenance Actions

---

### US-005 | Open an Active Class for Maintenance

**As a** school administration user,
**I want to** open a verified, active class in the class-change screen,
**so that** the class itself can be updated.

**Priority:** P0 -- Must Have | **Confidence:** Low (the change helper
SFC748 is not staged; what can be changed there cannot be documented)

#### Acceptance Criteria

- Given my entered class number passed all verification (exists, licensee
  access, not voiding, active) and I press Cmd 07 (Accept), then my
  internal user number and the class number are handed to the class-change
  helper, which presents the class for maintenance.
- Given I came via the search helper and the class passed the same checks,
  then the change helper opens for it directly without a further Cmd 07 on
  the entry screen.
- Given the class is not active (or is voiding), then it is never opened;
  the corresponding error message explains why.
- Given the change helper finishes, then I return to the entry screen.
- Given what the change helper lets me edit and which files it writes,
  that is Unable to determine from source code (SFC748 not staged).

**Business Rules Covered:** BR-009 (active-only), BR-010 (change handoff) --
Business Rules Wiki section 4

#### User Interface

**Screen:** class-change helper (SFC748) -- not staged: Unable to determine
from source code. This module's part is the entry screen handoff described
above.

---

### US-006 | Add a New Licensee Class

**As a** school administration user,
**I want to** add a new licensee class through the add screen,
**so that** new licensee/satellite classes can be registered.

**Priority:** P0 -- Must Have | **Confidence:** Low (the add helper SFC738
is not staged; its screens, fields and written files cannot be documented)

#### Acceptance Criteria

- Given I press Cmd 09 (AddRec) on the entry screen, then the add-class
  helper is invoked with my internal user number and a class number
  (received back from the helper).
- Given the add session ends, then control is meant to return to the entry
  screen; the exact hand-back mechanism is not visible in this program's
  source (the add-program is called from inside a loop with no visible
  exit): Unable to determine from source code.
- Given which fields a new class needs and which files the add writes, that
  is Unable to determine from source code (SFC738 not staged).
- Given the original program name of this module in its own header is "Add
  Licencee Class Master", the add function was this screen's founding
  purpose; the change and search routes were layered on afterwards.

**Business Rules Covered:** BR-012 (add handoff) -- Business Rules Wiki
section 4

#### User Interface

**Screen:** add-class helper (SFC738) -- not staged: Unable to determine
from source code. On this module's screen the command label 'Cmd 09=AddRec'
(row 23 column 67, green and highlighted) is the visible entry to the
function.

---

## Epic 5: Leaving the Module

---

### US-007 | Leave the Module; Voiding Is No Longer Offered

**As a** school administration user,
**I want to** leave the module cleanly, and to know that voiding a licensee
class is no longer available here,
**so that** I do not look for a retired function.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd 01 (Return) on the entry screen, then the module ends
  and I am back at the menu; nothing was written, so nothing needs undoing.
- Given I look for a void or delete function on this screen, then there is
  none: the former Cmd 08 "Void Class + All detail" block is commented out
  of the program and its three messages ("Please specify CLASS# to Void !",
  "Class not in 'ACTIVE' status, not allowed to VOID !", "Class record had
  PROCESSED, not allowed to VOID !") can no longer be displayed.
- Given a class record is in 'V' (voiding) status, then this module only
  reports it ("Class record BEING VOIDED.......") and refuses to open it;
  whatever process drives voiding lives outside this module.

**Business Rules Covered:** BR-003 (entry program writes nothing), BR-013
(retired void), BR-014 (return) -- Business Rules Wiki section 4

#### User Interface

**Screen:** Licensee Class Maintenance -- entry screen. 'Cmd 01=Return' at
row 22 column 2 ends the module. No void key or void label exists on the
screen.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Add helper not staged | SFC738 is not in staging; the add-class screens, fields and written files cannot be documented. | US-006 |
| Change helper not staged | SFC748 is not in staging; what may be changed on an open class cannot be documented. | US-005 |
| Cmd 09 loop exit not visible | The add-program is invoked inside a loop with no visible exit in this program; how control comes back after an add session depends on the unstaged helper. | US-006 |
| Search cannot be refused outright | The caller re-opens the search helper until a valid, authorised, active class is returned; a plain cancel path is not visible. | US-002 |
| Void function silently retired | The former Cmd 08 void path is commented out; three message-table entries remain dormant. Modern replacement must decide the void requirement explicitly. | US-007 |
| Course display area never filled | The course-code display area beside the class number field is never populated by this program; it always shows blank. | US-003 |
| Entitlement maintenance lives elsewhere | Nothing in this module grants or removes licensee access; the licensee user access list is maintained outside it. | US-004 |
| Roll-up key defined but unhandled | The screen file defines a roll-up key (F8) that the program never processes; its effect is Unable to determine from source code. | US-001 |

---

## Considerations for Modernisation

1. **Stage or rebuild SFC738 and SFC748** so the add and change behaviour
   behind US-005 and US-006 can be specified and tested.
2. **Decide the fate of voiding** (retired Cmd 08) rather than leaving it
   commented out: either restore a documented void workflow or remove the
   dead code and its three dormant messages.
3. **Make lookups cancellable**: class search should allow returning
   without selection instead of looping.
4. **Expose entitlements as an admin function**: licensee access
   (who touches which licensee) deserves a supported maintenance path.
5. **Clean the screen**: remove the never-filled course display area and
   the unprocessed roll-up key; keep the command labels consistent with the
   four processed keys.
6. **Replace shared utilities** (SGM580, DAT508, DAT507, MENUCTL header
   text) with platform-native identity, date and label handling.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739FM.DSPF*

## 9A. Embedded ERD (Business View)

The complete ERD document (SFC739-ERD.md) is embedded below verbatim.

# Licensee Class Maintenance

## Entity Relationship Diagram (Business View)

> **Module:** Licensee Class Maintenance (SFC739CL / SFC739)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** SFRCLS (Licensee Class Master), SFRUAL (Licensee User Access List), MENUCTL (Menu Control) -- SFC739FM is the display file, not an entity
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
| USER | (resolved by SGM580; no file in this module) | User ID | Signed-in user; entry access gate; internal user number drives every licensee-access check |
| LICENSEE_CLASS | SFRCLS | Class number (8-digit numeric; see section 6) | The licensee/satellite class being found, verified and opened; read-only in this program |
| LICENSEE_USER_ACCESS | SFRUAL | Internal user number + licensee ID (composite key used for lookup) | The licensee-scoping entitlement list: which user may access which licensee's classes |
| MENU_CONTROL | MENUCTL | Record key 1 (chain in this program) | Shared control record read once at start; its two control lines fill the screen header and description lines |
| CLASS_DETAIL | Unable to determine from source code (referenced only through a commented-out logical file) | Unable to determine from source code | Per-date class detail records; the retired void check scanned them for processed entries; no active code here reads them |

Note: this module writes no data file. Both update routes (add, change) are
delegated to helper programs whose sources are not staged, so the write side
of LICENSEE_CLASS is not observable from this module.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ LICENSEE_USER_ACCESS : "entitled per licensee"
    LICENSEE_USER_ACCESS }o--o{ LICENSEE_CLASS : "same licensee id links user to class"
    LICENSEE_CLASS ||--o{ CLASS_DETAIL : "class has detail records -- detail read only by retired void check"
    USER ||--o| MENU_CONTROL : "control record read once at entry"

    USER {
        string USER_ID PK
        numeric INTERNAL_USER_NO
        numeric USER_LEVEL
        numeric SCHOOL_NO
    }

    LICENSEE_CLASS {
        numeric CLASS_NUMBER PK
        numeric LICENSEE_ID
        string STATUS
    }

    LICENSEE_USER_ACCESS {
        numeric INTERNAL_USER_NO
        numeric LICENSEE_ID
    }

    MENU_CONTROL {
        numeric RECORD_KEY PK
        string CONTROL_LINE_1
        string CONTROL_LINE_2
    }

    CLASS_DETAIL {
        string RECORD_LAYOUT
    }
```

Notes on the attributes shown: LICENSEE_CLASS and LICENSEE_USER_ACCESS
layouts are not staged; the attributes listed are exactly the elements this
module and its staged search helper demonstrably use (class number, owning
licensee, status; internal number and licensee). CLASS_DETAIL carries a
single placeholder attribute because neither its file nor its layout is
staged -- no field names are claimed (see section 6).

## 3. Entity Definitions

### 3.1 USER (resolved by SGM580; no physical file in this module)

The signed-in AS/400 user. Resolved at entry by the access check SGM580
(user group 'SCH', minimum access level 1, program name 'SFC739'), which
returns the internal user number that every licensee-access lookup in this
module is keyed on.

| Field | Type | Business meaning |
|---|---|---|
| USER_ID | char 10 | Signed-in AS/400 user ID (read by the controller) |
| INTERNAL_USER_NO | numeric 5 0 | Internal user number returned by the access check; passed into the entry program and used as the first key half of every licensee-access lookup |
| USER_LEVEL | numeric 1 0 | User access level returned by the access check (not used further by this module) |
| SCHOOL_NO | numeric 3 0 | School number returned by the access check (not used further by this module) |

### 3.2 LICENSEE_CLASS (SFRCLS)

The Licensee Class Master: one record per licensee/satellite class. Read by
this program (chain by class number) and by the staged search helper
(SFC746), which lists and selects from it. Its file definition is not
staged; the fields below are those demonstrably used by the staged programs
(SFC739 and SFC746).

| Field | Type | Business meaning |
|---|---|---|
| CLASS_NUMBER (SFCCL#) | numeric 8 0 | Class number -- the key this module chains on and the helper returns from a selection |
| LICENSEE_ID (SFCLID) | numeric | Owning licensee identifier -- second key half of the licensee-access lookup |
| STATUS (SFCSTS) | char 1 | Class status; 'A' = active (only active classes may be opened), 'V' = being voided (locked out); other statuses exist -- full set Unable to determine from source code |
| (class detail fields, e.g. course code, location, start/end dates, teacher) | as used by SFC746 | Present on the record (the search helper displays and filters on them) but not defined in staged DDS; this program does not reference them |

### 3.3 LICENSEE_USER_ACCESS (SFRUAL)

The Licensee User Access List: which internal user numbers are entitled to
which licensee's data. Used across the whole SFC (licensee/satellite)
program family -- this module reads it as the per-class licensee gate
(chained with internal user number + owning licensee of the just-read
class). Its file definition is not staged.

| Field | Type | Business meaning |
|---|---|---|
| INTERNAL_USER_NO | numeric 5 0 | Internal user number (from the entry access check) -- first key half |
| LICENSEE_ID (SFCLID) | numeric | Licensee the entitlement belongs to -- second key half; matched against the class's owning licensee |
| (other fields) | Unable to determine from source code | Sibling programs read further keys against this file (e.g. a second key list); not visible from this module |

### 3.4 MENU_CONTROL (MENUCTL)

Shared menu control file, chained at program start under key 1; the two
same-named control fields (CTLCTR, CTLSCR) merge with the display file and
fill the screen's module line (row 1) and screen description line (row 21).
Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| RECORD_KEY | numeric | Chain key used by this program (1) |
| CONTROL_LINE_1 (CTLCTR) | char 40 | Module/control line (row 1, reverse video) |
| CONTROL_LINE_2 (CTLSCR) | char 78 | Screen description line (row 21, underlined) |
| (other fields, e.g. CTLNAM, CTLSHT, CTLUS1-5) | as staged | Present in the staged file definition but not referenced by this module |

### 3.5 CLASS_DETAIL (physical file Unable to determine from source code)

Per-date class detail records. The only trace in this module is the
commented-out void block, which scanned detail records for this class
through a logical file (shown in the commented file specification as
"*FRDTLL1"; the leading character of the original name was replaced by the
comment marker) looking for detail status 'P' (processed). No active code
reads or writes this entity. Its name and layout are Unable to determine
from source code; the single diagram attribute RECORD_LAYOUT is a
placeholder, not a field claim.

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- LICENSEE_USER_ACCESS | One-to-many | Each user (by internal number) has zero, one or many entitlement rows, one per authorised licensee |
| LICENSEE_USER_ACCESS -- LICENSEE_CLASS | Many-to-many (via licensee ID) | A class is reachable by exactly those users holding an entitlement row for the class's owning licensee; enforced by a chained lookup of internal number + licensee of the just-read class |
| LICENSEE_CLASS -- CLASS_DETAIL | One-to-many (retired) | Detail records exist per class (keyed by class number and date in the retired check); only the commented-out void block consulted them |
| USER -- MENU_CONTROL | One-to-one (at entry) | The shared control record is read once when the program starts and populates the two screen control lines |

## 5. Key Design Notes

1. **Read-only dispatcher.** This module performs no WRITE, UPDATE or
   DELETE on any file. It chains LICENSEE_CLASS twice (search path, typed
   path) and LICENSEE_USER_ACCESS once per class read, and delegates every
   update to the unstaged add/change helpers.
2. **The licensee gate is a two-key existence check.** Access is decided by
   a successful chain of (internal user number, class licensee ID) into
   LICENSEE_USER_ACCESS immediately after the class record is read -- so
   the check always uses the licensee of the actual class record, not a
   user-entered value.
3. **Status is the second gate.** After entitlement, status 'V' is refused
   with a dedicated message and any non-'A' status is refused separately
   (29/12/2016 split of an earlier single check, whose older form is still
   visible commented out).
4. **No licence/school filtering via the school number.** The school number
   returned by the entry access check is not used; scoping is done purely
   through the licensee user access list (unlike some sibling modules that
   filter by authorised schools).
5. **No referential integrity anywhere.** All links are application-level
   chained lookups; nothing on the database enforces the user-licensee or
   class-licensee links.

## 6. Known Gaps and Migration Notes

- **SFRCLS definition not staged.** The Licensee Class Master layout comes
  from usage evidence only (this module plus the staged search helper
  SFC746); full field list, key build and any logical files are Unable to
  determine from source code.
- **SFRUAL definition not staged.** Same situation: composite key
  membership demonstrated, layout unknown; who maintains this list is
  outside this module.
- **Write side invisible.** Which files the add helper (SFC738) and the
  change helper (SFC748) write -- presumably at least SFRCLS -- is Unable
  to determine from source code (neither is staged).
- **CLASS_DETAIL placeholder.** The commented-out void block shows that a
  detail file and a date-keyed logical over it exist (and that detail rows
  carry a status with 'P' = processed), but their names are only partially
  recoverable (the comment marker replaced the leading character: the
  staged text reads "*FRDTLL1").
- **Staged file definitions:** MENUCTL.pf is staged in _SUBPROGRAMS;
  SFC739FM.DSPF is staged with this module. No other file definitions are
  involved in the staged source.
- **Migration notes:** on a modern platform the licensee gate becomes a
  scope/role membership check against the entitlement table (SFRUAL), the
  status checks become a documented class lifecycle (active, voiding,
  other), and the read-only dispatcher collapses into a class-detail page
  whose edit/add actions call the (to be recovered) update services.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance); Business View v2 standard |

## 10. Validation Rules

All validation lives in the interactive program; a failing rule writes its
message to the red ERROR line (row 20), sets indicator 21 (class number
field reverse-image + cursor position) and redraws the screen.

| # | Rule | Where | Message on failure |
|---|---|---|---|
| V1 | Entry access: user group 'SCH', minimum level 1, program 'SFC739' | controller (SGM580) | none from this module -- SGM580's own presentation, then silent end |
| V2 | Typed class number must name an existing class | line 151 (CHAIN SFRCLS, ind 98) | ERR 01 |
| V3 | User's internal number must be linked to the class's licensee | lines 82 (search path) and 158 (typed path) (CHAIN SFRUAL, ind 97) | ERR 06 |
| V4 | Class must not be voiding (status 'V') | line 165 | ERR 05 |
| V5 | Class must be ACTIVE (status 'A') | typed path line 170 (ERR 07); search path line 88 (no message -- search re-opens) | ERR 07 / none |
| V6 | Maintenance handoff requires Cmd 07 | line 177 (NKG -> redraw) | none (silent) |

There is no field-level validation beyond the 8Y 0 numeric, zero-suppressed
edit on the class number: a blank class number chains as 0 and fails V2
(ERR 01).

## 11. Business Objects

| Business object | Physical basis | Lifecycle in this module |
|---|---|---|
| Signed-in user / internal user number | resolved by SGM580 (no file here) | resolved once at entry; drives every entitlement check |
| Licensee class | SFRCLS (Licensee Class Master) | read and verified only; created by SFC738, changed by SFC748 (both not staged) |
| Licensee user entitlement | SFRUAL (Licensee User Access List) | read-only existence check of (internal number, licensee) |
| Menu control lines | MENUCTL record 1 | read once at start; fills the two screen control lines |
| Class detail | file name not recoverable (commented logical "*FRDTLL1") | retired void check only; no active use |

## 12. Database Analysis

### 12.1 SFC739FM (display file)

Single record SCRN1 (24x80). Details in section 2.3. PRINT attribute unused;
MSGLOC(24) unused; ROLLUP/ROLLDOWN keys unprocessed.

### 12.2 MENUCTL (menu control file, Available CTLSRC)

Chained at key 1 (line 45). Indicator 99 is NOT tested -- a missing control
record would leave the two control lines blank rather than fail. The fields
CTLCTR and CTLSCR flow to the screen via REFFLD. Definition staged
(MENUCTL.pf in _SUBPROGRAMS).

### 12.3 SFRCLS -- Licensee Class Master (definition Not found)

Key-chained by CLS# (8-digit numeric) at lines 80 and 151. Fields provably
used by staged programs: class number (SFCCL#), owning licensee (SFCLID,
via KUAL1), status (SFCSTS, values 'A' and 'V' proven); SFC746 additionally
filters/displays course code, location, franchise, teacher and dates --
evidence of more fields, full layout Unable to determine from source code.
Header history "060516 Add fields in SFRCLS" confirms the file was extended.

### 12.4 SFRUAL -- Licensee User Access List (definition Not found)

Chained via KUAL1 (INNUMB + SFCLID) at lines 82 and 158. Existence-only
usage: no field of the retrieved record is read in this module. Maintained
outside this module. Used across the SFC family (SFC742/763/707/712/752
etc. chain it too, per staged sources), so it is the licensee-scope
entitlement table for the whole family.

### 12.5 ERD Diagram

See section 9A (embedded ERD) -- figure 4, mermaid source there.

## 13. Data Flow

| Data | Origin | Path | Destination |
|---|---|---|---|
| Signed-in user ID | RTVUSRPRF (controller) | SGM580 input | consumed by SGM580 |
| Internal user number INNUMB | SGM580 output &INNBR | controller CALL -> *ENTRY PLIST | KUAL1 key half; parameters to SFC746/SFC738/SFC748 |
| Cancel code / user level / school no / special level | SGM580 outputs | CLP variables | not passed on; never used |
| Menu control lines CTLCTR/CTLSCR | MENUCTL record 1 | implicit field merge -> REFFLD | screen rows 1 and 21 |
| Screen date SCDATE | DAT508 | program variable -> output field (EDTWRD) | screen row 1 col 71 |
| Clock | DSPF TIME keyword | 5250 | screen row 2 col 71 |
| System date CURDTE | DAT507 (SCDATE DMY -> YMD) | program variable | never displayed (observation O7) |
| Class number CLS# | user typing, or SFC746 return | CHAIN key SFRCLS; parameter to helpers | SFC748 / SFC738 |
| Owning licensee SFCLID | SFRCLS record (implicit retrieve) | KUAL1 key half | SFRUAL chain |
| Error message ERROR | ERR table entry | output field | red line row 20 |
| Course code CRSE | never set | output field | blank on screen (observation O3) |

No data leaves the job: this program writes no file and spools nothing.

## 14. User Interface Analysis

Screen "Licensee/Satellite Class Maintenance" (SCRN1), 24 rows x 80
columns, KEEP (fields retained across redisplay):

```
 1 SFC739  <module control line CTLCTR>            Date:<dd/mm/yyyy>
 2         Licensee/Satellite Class Mainten-       Time:<hh:mm>
           ance
10         Class Number.: <CLS#    > <CRSE->
20         <red error line ERROR, 60 chars, col 12>
21         <screen description line CTLSCR, underlined>
22 Cmd 01=Return              Cmd 02=SrchClass    Cmd 07=Accept (red)
23                                                Cmd 09=AddRec (green)
```

| Field | I/O | Format | Behaviour |
|---|---|---|---|
| CLS# | input | 8Y 0, EDTCDE(Z), yellow | entry point for the typed path; on error (ind 21) reverse-image with cursor positioned |
| CRSE | output | 8A | never written -- always blank |
| SCDATE | output | 8Y 0 + EDTWRD('  /  /    '), yellow highlighted | date with century from DAT508 |
| TIME | (DDS keyword) | yellow | 5250 clock; no program involvement |
| ERROR | output | 60A red | the only error channel; program never uses SGM580-style message send |
| CTLCTR / CTLSCR | output | REFFLD from MENUCTL | control/description lines |

Function keys offered: F1, F2, F7, F9 (labels above). F8/F9 roll-up/
roll-down keywords exist at file level; only F9 acts as a command key
(Cmd 09) and F8 is unprocessed. Cursor defaults: nothing else is input-capable,
so with CHGINPDFT the cursor lands on CLS# -- the only input field.

## 15. Reports

This module produces no report, spool file or print output. The PRINT
keyword on the display file is a leftover (no staged program uses the
print image). Batch printouts of licensee class data belong to other
modules.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| SGM580 | SFC739CL | Outbound call | Access check ('SCH', minimum level 1, 'SFC739'); returns internal user number |
| SFC739 | SFC739CL | Outbound call | The interactive entry program |
| DAT508 | SFC739 | Outbound call | Screen date with century |
| DAT507 | SFC739 | Outbound call | Date format conversion (DMY -> YMD) |
| SFC746 | SFC739 (Cmd 02) | Outbound call | Licensee class search helper; returns the selected class |
| SFC738 | SFC739 (Cmd 09) | Outbound call | Add-class helper (Not found) |
| SFC748 | SFC739 (Cmd 07 / search success) | Outbound call | Class-change helper (Not found) |
| SFC750 | (commented-out Cmd 08 only) | Outbound call | Retired void helper (Not found) |
| SFC749 | (commented-out call at line 74 only) | Outbound call | Superseded search helper (Not found) |
| Menu (invokes SFC739CL) | Inbound | Entry point | Music School Administration menu, S No 670 |

### 16.2 Display Files

| File | Used by | Purpose |
|---|---|---|
| SFC739FM | SFC739 (EXFMT SCRN1) | the entry screen |

## 17. Error Handling

Error channel: a program-entry ERR table is loaded into ERROR (red row 20);
indicator 21 highlights and cursor-positions the class number field; the
screen redraws. There is no escape/RCVF error handling, no *PSSR, no
message send (CPF) usage, and no logging of any kind.

Message table (verbatim, item numbers per source lines 193-199):

| # | Message text (verbatim) | Trigger | State |
|---|---|---|---|
| 01 | Class not exits, please check ! | typed CLS# not in SFRCLS (line 153) | active |
| 02 | Please specify CLASS# to Void ! | retired void block only (commented line 100) | dormant |
| 03 | Class not in 'ACTIVE' status, not allowed to VOID ! | retired void block only (commented line 112) | dormant |
| 04 | Class record had PROCESSED, not allowed to VOID ! | retired void block only (commented line 131) | dormant |
| 05 | Class record BEING VOIDED....... | status 'V' (line 166) | active |
| 06 | You are not authorised to access this class.Pls check. | SFRUAL chain fails (lines 84, 160) | active |
| 07 | Class record not in ACTIVE status. | status not 'A' (line 171) | active |

The entry access failure is not an on-screen error here: the controller
ends silently and SGM580 presents its own message. The spelling "exits"
(in 01) is kept verbatim from source.

## 18. Security

| Layer | Mechanism | Enforced at |
|---|---|---|
| Program access | SGM580: user group 'SCH', minimum access level 1, program name 'SFC739' | controller, before any screen |
| Licensee scope | SFRUAL existence check: (internal user number, owning licensee of the read class) | every class read, both search and typed paths (added 17/04/2015) |
| Status gate | only ACTIVE classes openable | both paths |
| Menu security | the menu option itself (external to this module) | menu |

Notes: the school number and user level returned by SGM580 are not used --
licensee scoping is entirely SFRUAL-driven. PRGNM passed to SGM580 is the
program's own name (no cross-program name quirk). Entitlement maintenance
(add/remove users on licensees) happens outside this module.

## 19. Program Call Hierarchy

```
Menu (S670 Licensee Class Maintenance)
  SFC739CL
    RTVUSRPRF (command)
    SGM580                      -- access check
    SFC739
      SFC739FM (EXFMT)
      MENUCTL  (CHAIN key 1)
      SFRCLS   (CHAIN, 2 sites)
      SFRUAL   (CHAIN, 2 sites)
      DAT508                    -- screen date
      DAT507                    -- date conversion
      SFC746                    -- Cmd 02 search helper (also menu S681)
      SFC738                    -- Cmd 09 add helper (Not found)
      SFC748                    -- change helper (Not found)
      [SFC750 / SFC749]         -- commented out, not callable
```

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be rendered separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Music School Administration menu, S No 670"] --> CLP["SFC739CL controller"]
    CLP --> A["SGM580 access check"]
    CLP --> P["SFC739 entry program"]
    P --> D1["SFC739FM screen"]
    P --> F1["MENUCTL control record"]
    P --> F2["SFRCLS licensee class master"]
    P --> F3["SFRUAL licensee user access list"]
    P --> U1["DAT508 date with century"]
    P --> U2["DAT507 date conversion"]
    P --> H1["SFC746 class search helper, shared with menu S681"]
    P --> H2["SFC738 add helper, not staged"]
    P --> H3["SFC748 change helper, not staged"]
    P -. "commented out" .-> H4["SFC750 void helper and SFC749 old search helper"]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be rendered separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    subgraph Entry["Entry layer"]
        CLP["SFC739CL: controller, auth"]
    end
    subgraph Core["Dispatcher layer"]
        RPG["SFC739: gates and handoff, writes nothing"]
        DSP["SFC739FM: entry screen"]
    end
    subgraph Helpers["Helper layer"]
        SRCH["SFC746 search, staged, menu S681"]
        ADD["SFC738 add, Not found"]
        CHG["SFC748 change, Not found"]
    end
    subgraph Data["Data layer"]
        CLSM["SFRCLS licensee class master, def Not found"]
        UAL["SFRUAL licensee user access, def Not found"]
        MNU["MENUCTL control record"]
    end
    subgraph Shared["Shared services"]
        AUTH["SGM580 access check"]
        D1["DAT508"]
        D2["DAT507"]
    end
    CLP --> AUTH
    CLP --> RPG
    RPG --> DSP
    RPG --> SRCH
    RPG --> ADD
    RPG --> CHG
    RPG --> CLSM
    RPG --> UAL
    RPG --> MNU
    RPG --> D1
    RPG --> D2
    SRCH --> CLSM
```

## 21. Logical Architecture

| Layer | Components | Notes |
|---|---|---|
| Presentation | SFC739FM (5250 screen) | single record; colors and attributes carry the workflow cues |
| Controller | SFC739CL | auth gate + program launch only |
| Application / dispatcher | SFC739 | gates (existence, entitlement, status) + handoff; zero persistence of its own |
| Application / helpers | SFC746 (staged), SFC738, SFC748 (not staged) | hold the actual enquiry and update logic |
| Data | SFRCLS, SFRUAL, MENUCTL (plus unstaged file definitions) | flat files, application-level keying only |
| Shared services | SGM580, DAT508, DAT507, MENUCTL header text | family-wide utilities |

## 22. Diagram Index

| Figure | Content | Section | Rendered file (pending) |
|---|---|---|---|
| Figure 1 | Process flow | 5.2 | diagrams/fig1_process_flow.jpg |
| Figure 2 | Component dependency graph | 20 | diagrams/fig2_component_graph.jpg |
| Figure 3 | Program call hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| Figure 4 | ERD | 9A (embedded ERD section 2) | diagrams/fig4_erd.jpg |

All four figures exist as mermaid source in this document set; no images
are rendered in this markdown-only build.

## 23. Technical Observations

### 23.1 Code Complexity

Small program (199 source lines, 98 of them comments) with no subroutines:
a TAG/GOTO main loop plus DO-as-IF blocks nested up to three deep (search
loop lines 73-93). The search path nests a DO loop inside a DO loop inside
a DO loop; readability depends on the sequence-area markers, several of
which are inconsistent with the header history (section 23.2 O6).

### 23.2 Notable Patterns

- O1 DO-as-IF idiom: every conditional block is a `DO ... ENDDO` around a
  GOTO, the standard OPM RPG III/400 workaround before structured IF.
- O2 Inverted chain indicator: line 80 chains SFRCLS under N98 so that
  "found" enters the following DO -- the negation flips the usual idiom
  used at line 151; behaviour is equivalent but reads in reverse.
- O3 Dead screen field: CRSE (course code, row 10 col 39) is output-only
  and never assigned -- permanently blank.
- O4 CALL inside DO with no exit (lines 144-149): the Cmd 09 block can
  only terminate through the callee (SFC738) ending the caller's job step;
  no ENDDO path exists. Loop-exit mechanism Unable to determine from
  source code.
- O5 Defensive re-read on the search path: the class returned by SFC746 is
  re-chained and re-gated (lines 80-91) although the helper already
  filtered by status; harmless, and it protects against a 0 return
  (helper cancel) by re-opening the search.
- O6 Sequence-area anomalies: date-like markers in columns 1-5 do not all
  agree with the header history -- the KUAL1 KLIST (line 41) carries
  '16045' while the SFRUAL file spec (line 16) and the typed-path chain
  (line 158) carry '17045' (the 170415 change); lines 80/91 carry '22084'.
  Column-1-5 marks with a blank column 7 (lines 42, 75-77, 81-91) are
  active code, not comments.
- O7 Declared-but-unused artefacts: SDS overlays QPROG/QPARMS/QJOBN/QUSER;
  TEMDAT/TEMMM/TEMDD; ENDMSG/ERREND; CURYM; TTIME (the screen's clock comes
  from the DSPF TIME keyword, not the program field); CLP variables
  &FLAG/&INCNTR/&NAME/&CMD; SGM580 outputs USRLVL/STRNUM/SPELVL; DSPF
  PRINT and MSGLOC(24); ROLLUP(88) untested.
- O8 Implicit field retrieval: SFCLID and SFCSTS are used without local
  definitions -- they arrive via the externally-described SFRCLS chain
  (implicit retrieval); likewise CTLCTR/CTLSCR merge to the screen via
  REFFLD. A layout change in SFRCLS ripples silently into this program
  (the 060516 "Add fields in SFRCLS" history entry is exactly such a
  change made elsewhere in the family).
- O9 29 JDA-style marker bytes: the staged RPG contains 29 non-ASCII bytes
  (0x9A/0x88) in the sequence-number area of comment/banner lines (source
  management metadata, same pattern seen in module S649). Appendix B
  shows them as '.' to keep the document ASCII-only; column alignment is
  preserved.

### 23.3 Missing Documentation

- No I-spec for SFRCLS/SFRUAL: field meanings beyond what section 12
  infers from usage are undocumented (definitions not staged).
- SFC738/SFC748 contracts: only the parameter lists at the call sites are
  visible (INNUMB, CLS#); semantics inside are Unknown.
- The two commented-out file references cannot have their original file
  names recovered from the staged text (leading character overwritten by
  the comment marker).

### 23.4 Commented-out / removed code

Per the house rule, commented code is recorded here rather than described
as behaviour:

| Lines | Content | Note |
|---|---|---|
| 15 | F-spec "*FRDTLL1" (K DISK) | detail logical of the retired void check |
| 18 | F-spec "*FCMST" (K DISK) | legacy company master read |
| 74 | `C*** CALL 'SFC749'` | superseded search helper, replaced by active CALL 'SFC746' (line 75) |
| 96-140 | Whole Cmd 08 "Void Class + All detail" block (KH) | checked CLS# not 0, chained SFRCLS, scanned "*FRDTLL1" for detail status 'P', then CALL 'SFC750' (INNUMB, CLS#); messages ERR 02/03/04. Sequence markers '02025' around the block |
| 164 | `C*** SFCSTS IFNE 'A'` | the pre-291216 single not-active check, replaced by the active 'V' test (line 165) plus non-'A' test (line 170) |

No line in SFC739.RPG carries the column-7 '-' marker (byte-verified: 98
'*' comment lines, 0 '-' lines).


## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFRCLS | SFC739 (CHAIN x2), SFC746 (read) | Licensee Class Master | Not found (file definition not staged anywhere in the batch; heavily used across the staged SFC-family sources) |
| SFRUAL | SFC739 (CHAIN x2) | Licensee User Access List (licensee-scope entitlements) | Not found (file definition not staged; same family-wide usage) |
| MENUCTL | SFC739 (CHAIN key 1) | Shared control record; screen header/description lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| "*FRDTLL1" (leading character replaced by the comment marker) | none -- commented-out F-spec only | Class-detail logical scanned by the retired void check | Not found |
| "*FCMST" (leading character replaced by the comment marker) | none -- commented-out F-spec only | Legacy company master | Not found |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SFC739 | SFC739CL | Interactive entry program (this module) | Available (SCSRC) -- staged with this module |
| SFC739CL | Menu | CL controller (auth + launch) | Available (SCSRC) -- staged with this module |
| SGM580 | SFC739CL | Program access check ('SCH', level 1, 'SFC739') | Available (staged, _SUBPROGRAMS -- real content) |
| DAT508 | SFC739 | Screen date with century | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| DAT507 | SFC739 | Date format conversion (DMY -> YMD) | Available (CTLSRC; staged with real content in _SUBPROGRAMS) |
| SFC746 | SFC739 (Cmd 02) | Licensee class search helper (stand-alone as menu S681) | Available -- staged in 01_SOURCE_FILE\SFC746CL_LicenseeSatellite_Class_Info_Enq (shared with sibling module S681; cross-referenced, not duplicated here) |
| SFC738 | SFC739 (Cmd 09) | Add-class helper | Not found |
| SFC748 | SFC739 (Cmd 07 / search success) | Class-change helper | Not found |
| SFC750 | commented-out Cmd 08 only | Retired void helper | Not found |
| SFC749 | commented-out call (line 74) only | Superseded search helper | Not found |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC739FM | SFC739 | Entry screen (record SCRN1) | Available (SCSRC) -- staged with this module |

### A.4 Printer Files

None referenced by any staged member of this module. The module produces
no print output.

### A.5 Summary

- Staged and available: SFC739CL, SFC739, SFC739FM (this module); SFC746
  (staged under the S681 folder); SGM580, DAT507, DAT508 (staged with real
  content, CTLSRC); MENUCTL (definition staged, CTLSRC).
- Not found: SFC738, SFC748, SFC750 (commented call), SFC749 (commented
  call), file definitions of SFRCLS and SFRUAL, the commented-out
  "*FRDTLL1" and "*FCMST" references.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SFC739CL.CLP | 31 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739CL.CLP |
| SFC739.RPG | 199 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739.RPG |
| SFC739FM.DSPF | 58 | 01_SOURCE_FILE\SFC739CL_Licensee_Class_Maintenance\SFC739FM.DSPF |

Listing fidelity: the listings below are the full staged text with two
mechanical adjustments only -- CRLF line endings converted to LF, and the
29 non-ASCII JDA marker bytes in SFC739.RPG's sequence-number area
(0x9A/0x88, see observation O9) replaced one-for-one by '.' so this
document stays pure ASCII. Column alignment, sequence numbers and all
printable characters are unchanged.

### B.2 SFC739CL.CLP (31 lines)

`````clp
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
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC739')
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

             CALL       PGM(SFC739) PARM(&INNBR)

 END:        ENDPGM
`````

### B.3 SFC739.RPG (199 lines)

`````rpg
    .H*****************************************************************
     H* Program Name : SFC739                                         *
     H* Written By   : TEECH                                          *
    .H* Written Date : 22nd Jul 2011                                  *
    .H* Description  : Add Licencee Class Master                      *
    .H*---------------------------------------------------------------*
    .H* Date    Name   Description                                    *
    .H* 170415  TAYLH  Check user authority to access class           *
    .H* 190815  TAYLH  Change screen title                            *
    .H* 060516  TAYLH  Add fields in SFRCLS                           *
    .H* 291216  TAYLH  Chg display msg                                *
    .H*---------------------------------------------------------------*
     FSFC739FMCF  E                    WORKSTN
     FMENUCTL IF  E                    DISK
02025F*FRDTLL1IF  E           K        DISK
17045FSFRUAL  IF  E           K        DISK
     FSFRCLS  IF  E           K        DISK
     F*FCMST  IF  E           K        DISK
    .F*******************************************************
     E                    ERR     1  15 60               ERROR MESSAGE
    .E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    .I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
    .I** Class End Date - YYYYMM
     I            DS
     I                                        1  60 ENDMSG
     I                                        1   6 ERREND
     I*=====================================================================
     C           *ENTRY    PLIST
     C                     PARM           INNUMB  50
     C*
16045C           KUAL1     KLIST
  |  C                     KFLD           INNUMB
16045C                     KFLD           SFCLID
     C*
     C           1         CHAINMENUCTL              99
     C***
    .C* Get the screen system date with the century inclusive
     C***
     C                     CALL 'DAT508'
     C                     PARM           SCDATE           With Century
     C*
     C                     TIME           TTIME   60
     C*
     C                     CALL 'DAT507'
     C                     PARM SCDATE    INDATE  80
     C                     PARM 'DMY'     INFORM  3
     C                     PARM 'YMD'     OTFORM  3
     C                     PARM           OTDATE  80
     C                     Z-ADDOTDATE    CURDTE  80       System Date
     C*
     C                     MOVELCURDTE    CURYM   60
 .   C*
     C           START     TAG
     C                     EXFMTSCRN1
     C                     MOVEA'0000000' *IN,21
     C                     MOVEL*BLANKS   ERROR
 .   C*
     C   KA                GOTO END                        CMD 01
 .   C*
    .C*===========================================
     C*CMD 02 = Search LICENCEEE Class
    .C*===========================================
     C   KB                DO
05025C***                  CALL 'SFC749'
  |  C                     CALL 'SFC746'
  |  C                     PARM 0         FID#    30
05025C                     PARM 0         SCHSTR  30
     C                     PARM           CLS#
     C*
22084C           CLS#      CHAINSFRCLS              N98
  |  C  N98                DO
  |  C           KUAL1     CHAINSFRUAL               97
  |  C   97                DO
  |  C                     MOVELERR,06    ERROR
  |  C                     SETON                     21
  |  C                     GOTO START
  |  C                     ENDDO
  |  C           SFCSTS    IFEQ 'A'
  |  C                     GOTO GETREC
  |  C                     ENDIF
22084C                     ENDDO
     C*
     C                     ENDDO
 .   C*
    .C*===========================================
02025C*CMD 08 = Void Class + All detail
    .C*===========================================
     C** KH                DO
     C*          CLS#      IFEQ 0
     C*                    MOVELERR,02    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDIF
     C*          CLS#      CHAINSFRCLS              N96
     C*  96                DO
     C*                    MOVELERR,01    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDDO
     C* N96                DO
     C*          SFCSTS    IFNE 'A'
     C*                    MOVELERR,03    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDIF
     C*                    MOVEL*BLANKS   GOTREC  1
     C*          CLS#      SETLL*FRDTLL1
     C*          NXTDTL    TAG
     C*          CLS#      READE*FRDTLL1                 95
     C* N95                DO
     C*          SFRSTS    IFEQ 'P'
     C*                    MOVEL'Y'       GOTREC
     C*                    GOTO OUTREC
     C*                    ENDIF
     C*                    GOTO NXTDTL
     C*                    ENDDO
     C*                    ENDDO
     C*
     C*          OUTREC    TAG
     C*          GOTREC    IFEQ 'Y'
     C*                    MOVELERR,04    ERROR
     C*                    SETON                     21
     C*                    GOTO START
     C*                    ENDIF
     C*------------------------------------------------
     C*                    CALL 'SFC750'
     C*                    PARM           INNUMB
     C*                    PARM           CLS#
     C*                    GOTO START
02025C***                  ENDDO
    .C*===========================================
     C*CMD 09 = Add CLASS RECORD
    .C*===========================================
     C   KI                DO
     C                     CALL 'SFC738'
     C                     PARM           INNUMB
     C                     PARM           CLS#    80
     C*
     C                     ENDDO
     C*
     C           CLS#      CHAINSFRCLS              N98
     C   98                DO
     C                     MOVELERR,01    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C  N98                DO
17045C           KUAL1     CHAINSFRUAL               97
  |  C   97                DO
  |  C                     MOVELERR,06    ERROR
  |  C                     SETON                     21
  |  C                     GOTO START
17045C                     ENDDO
29126C***        SFCSTS    IFNE 'A'
29126C           SFCSTS    IFEQ 'V'
     C                     MOVELERR,05    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
29126C           SFCSTS    IFNE 'A'
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     21
  |  C                     GOTO START
29126C                     ENDIF
     C                     ENDDO
    .C*
     C  NKG                GOTO START
 .   C           GETREC    TAG
    .C*
     C                     CALL 'SFC748'
     C                     PARM           INNUMB  50
     C                     PARM           CLS#    80
     C*
     C                     GOTO START
     C*
     C           END       TAG
     C                     SETON                     LR
    .C*
     C*================================================================
     O* T A B L E S
     O*=====================================================================
**
  Class not exits, please check !                           01
  Please specify CLASS# to Void !                           02
  Class not in 'ACTIVE' status, not allowed to VOID !       03
  Class record had PROCESSED, not allowed to VOID !         04
  Class record BEING VOIDED.......                          05
 You are not authorised to access this class.Pls check.     06
  Class record not in ACTIVE status.                        07
`````

### B.4 SFC739FM.DSPF (58 lines)

`````dspf
     A*%%TS  SD  20150819  151003  TAYLH       REL-V7R1M0  5770-WDS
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
     A*%%TS  SD  20150819  151003  TAYLH       REL-V7R1M0  5770-WDS
     A                                      CF01
     A                                      CF02
     A                                      CF07
     A                                      CF09
     A                                      KEEP
     A                                  1  2'SFC739'
     A                                      COLOR(WHT)
     A            CTLCTR    R        O  1 18REFFLD(CTLCTR MENUCTL)
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 18'  Licensee/Satellite Class Mainten-
     A                                      ance  '
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A            CTLSCR    R        O 21  2REFFLD(CTLSCR MENUCTL)
     A                                      COLOR(WHT)
     A                                      DSPATR(UL)
     A                                 22 31'Cmd 02=SrchClass'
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
     A                                 22  2'Cmd 01=Return'
     A                                      COLOR(WHT)
     A            ERROR         60A  O 20 12COLOR(RED)
     A                                 22 67'Cmd 07=Accept'
     A                                      COLOR(RED)
     A                                 10 15'Class Number.:'
     A                                      COLOR(WHT)
     A            CLS#           8Y 0B 10 30EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A                                      COLOR(YLW)
     A            CRSE           8A  O 10 39
     A                                 23 67'Cmd 09=AddRec'
     A                                      COLOR(GRN)
     A                                      DSPATR(HI)
     A                                      DSPATR(RI)
`````

## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SFC739CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| RTVUSRPRF | command | Read signed-in user ID | system command |
| SGM580 | CALL | Access check ('SCH', level 1, 'SFC739'); returns internal user number | _SUBPROGRAMS (SGM580.rpg, real content) |
| SFC739 | CALL | Interactive entry program, PARM(&INNBR) | this module |

### D.2 Calls made by SFC739 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DAT508 | 1 | Screen date with century (line 49) | _SUBPROGRAMS (real content) |
| DAT507 | 1 | Screen date DMY -> YMD (line 54) | _SUBPROGRAMS (real content) |
| SFC746 | 1 | Cmd 02 class search (line 75) | S681 module folder (SFC746CL_LicenseeSatellite_Class_Info_Enq) |
| SFC738 | 1 | Cmd 09 add class (line 145) | Not found |
| SFC748 | 1 | Maintenance handoff (line 180) | Not found |
| SFC749 | 0 (commented, line 74) | Superseded search helper | Not found |
| SFC750 | 0 (commented, line 136) | Retired void helper | Not found |

### D.3 File access by SFC739

| File | Access | Where |
|---|---|---|
| SFC739FM | EXFMT SCRN1 (workstation) | screen loop (line 64) |
| MENUCTL | CHAIN key 1, indicator 99 not tested | startup (line 45) |
| SFRCLS | CHAIN on CLS# (N98 idiom), search path | line 80 |
| SFRCLS | CHAIN on CLS# (ind 98), typed path | line 151 |
| SFRUAL | CHAIN on KUAL1 (INNUMB + SFCLID), search path | line 82 |
| SFRUAL | CHAIN on KUAL1, typed path | line 158 |
| "*FRDTLL1" | SETLL/READE -- commented-out void block only | commented lines 117-119 |

No WRITE / UPDATE / DELETE anywhere in the active code.

---

*Document standard: Business View v2 | Built December 2026 | Session: S661-S670 batch, module S670**
