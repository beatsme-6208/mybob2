# SFC703 -- Licensee/Satellite Tch Payroll Lst

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S676 |
| Menu name | Licensee/Satellite Tch Payroll Lst |
| Entry program (CLP) | SFC703CL |
| Interactive program | SFC703 |
| Display file | SFC703FM |
| Batch report program | SFC704JQ (submitted job name SFC704JQ) |
| Source staged folder | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst |
| Document date | 2026-12-20 |
| Document standard | v2 Business View (Business Rules embedded in section 8, User Stories in section 9, ERD in section 9A) |

## Diagram Files

| Figure | File | Status | Mermaid source location in this document |
|---|---|---|---|
| fig1 process flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| fig2 component dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| fig3 call hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| fig4 ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (embedded ERD) and section 12.8 |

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

This module implements the "Licensee/Satellite Tch Payroll Lst" menu option
(S676). A user opens a single selection screen where they choose:

- the range of Licensee/Satellite (franchise) Ids to report on (Id From and
  Id To, both pre-filled from the first and last Id on the user's authorized
  list held in SFRUAL),
- the Teacher Payroll YYYYMM month (mandatory; not later than the current
  month),
- optionally a Teacher# to narrow the run to one teacher ("Blank for all"
  when left at 0),
- optionally the Additional Feature flag 'X' to receive the report in PDF
  format through an e-mail attachment -- this option block is displayed only
  when the shared e-mail check (SGM670) confirms the signed-in user has an
  e-mail address.

The CL wrapper (SFC703CL) first performs the program access check (SGM580,
school user type 'SCH', minimum level 1, program 'SFC703'); on a cancel code
other than 'OK' it ends silently without showing any screen. On success it
runs the interactive program (SFC703). The interactive program validates
every selection on every screen pass (including the user's authorization for
both Id endpoints against SFRUAL, franchise existence in SFCMST, month
calendar validity, year range and no-future-month, teacher existence in
STCMSX, flag character, and the existence of at least one payroll/royalty
record in SFLPRD for the chosen month and Id range) and loops until the user
cancels (Cmd 01, key KA) or accepts (Cmd 07, key KG). On accept the CL
wrapper looks up the print job queue name from system option 8228 (via
MENU16) and submits the batch payroll listing program SFC704JQ as job
SFC704JQ to that queue, passing Id From, Id To, the month, the Teacher# and
the Additional Feature flag -- always immediately (no scheduling capability
exists in this module) -- then notifies the user via MSGJOBQ. The module
writes no data file: all seven physical files it reads are inputs. The
batch job receives no user identity at all (observation O2). The actual
listing is produced by SFC704JQ, whose source is not staged for this module.

### 1.1 Source Files Analyzed

| File | Lines | Staged path |
|---|---|---|
| SFC703CL.CLP | 71 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703CL.CLP |
| SFC703.RPG | 302 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703.RPG |
| SFC703FM.DSPF | 76 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703FM.DSPF |

Companion batch member SFC704JQ: Not found (no staged source anywhere in
01_SOURCE_FILE).

### 1.2 Scope

In scope: the CL wrapper, the interactive selection program, the display
file, the validation logic, and the job submission logic, all as traceable
from the staged source. Out of scope (marked "Unable to determine from
source code" where relevant): the batch listing program SFC704JQ (report
content, layout, per-teacher filtering, PDF e-mail behaviour, and any
server-side scoping of the run), SGM580's on-screen failure presentation,
and the layouts of the database files SFRUAL, SFCMST and SFLPRD (their
definitions are not staged; only the fields the program references can be
attested).

## 2. Program Overview

### 2.1 SFC703CL.CLP (CL wrapper, 71 lines)

| Attribute | Value |
|---|---|
| Function | Access gate; run the selection program; resolve job queue; submit the batch job immediately; announce submission |
| Type | CL program (OPM) |
| Authorization | SGM580 with PARM('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM, &CANCOD, &STRNUM, &SPELVL) with &MINLVL = 1 and &PRGNM = 'SFC703' (the program name matches this module's interactive program exactly -- no cross-naming variation); ends if &CANCOD not 'OK' |
| Files | none |
| Commands/programs | RTVUSRPRF, CALL SGM580, CALL SFC703, IF/GOTO, CHGVAR, CALL MENU16, SBMJOB (SFC704JQ, no SCDDATE/SCDTIME), CALL MSGJOBQ |
| Header comment | "160415 TAYLH Add ID From and ID to" |

Declared variables: &MINLVL (1 0, value 1), &INNBR (DEC LEN(5)), &STRNUM
(3 0), &SPELVL (1 0), &ASUSR (char 10), &PRGNM (char 8, value 'SFC703'),
&USRLVL (1 0), &CANCOD (char 2), &KEY1 (char 2), &PYYMM (6 0), &TCH# (5 0),
&TCH#C (char 5), &JOBQ (char 10), &PYYMMC (char 6), &ADDFLG (char 1),
&CTLQS (4 0), &CTLQDS (char 60), &CTLQST (char 1), &CTLQNV (10 3), &CTLQED
(char 1), &CTLQAL (char 10), &FIDFR (3 0), &FIDFRC (char 3), &FIDTO (3 0),
&FIDTOC (char 3). Note: &INNBR (the internal user number returned by
SGM580) is never referenced by any later statement (observation O2).

### 2.2 SFC703.RPG (interactive program, 302 lines)

| Attribute | Value |
|---|---|
| Function | Single selection screen: resolve the user's internal user number and authorized Licensee/Satellite Ids, collect and validate Id range, payroll month, optional Teacher#, Additional Feature flag; verify payroll data exists |
| Type | OPM RPG (fixed format; H-spec header dated 12/01/2011, modified 06 Oct 2011; change history through 160419/290116 entries, see observation O10) |
| Display file | SFC703FM (F-spec CF E WORKSTN; also declares a PRINT attribute not referenced by any output operation in the program -- observation O5) |
| Other files | SFCMST, SFRUAL, MENUPRF, STCMSX, SFLPRD (all F-spec IF E K DISK, externally described keyed); MENUCTL (F-spec IF E DISK UC -- observation O1) |
| Calls | DAT508, DAT507 (x2), SGM670, SGM525, DAT506 |
| Output | none (the only O-spec usage is the DSC/ERR table entries) |

H-spec header (content lines, verbatim):

    PROGRAM NAME  :  SFC703
    DATE WRITTEN  :  12/01/2011
    WRITTEN BY    :  TeeCH
    DESCRIPTION   :  Licensee/Satellite Teacher Payroll Listing
    MODIFIED By   :  TeeCH
    MODIFIED ON   :  06 Oct 2011  -- Added Class# field (the screen field is
                     labelled Teacher#; see observation O10)
    Change history (Date / Name / Description):
    160415  TAYLH  Add Franchise Id for Licensee & Satellite
                   Lookup user access licensee id by user#
    050615  TAYLH  Chg Screen/Rpt Header and id display
    290116  TAYLH  To check user has email address, if no email
                   address then not allow to download data
    200516         Add fields in SFLPRD
    160419  TAYLH  Add WTCHN in screen, allow to specific Tch#

### 2.3 SFC703FM.DSPF (display file, 76 lines)

24 x 80 (DSPSIZ 24 80 *DS3), CHGINPDFT(CS), file-level PRINT attribute
(unused -- observation O5), one record format SCRN1, control functions CF01
and CF07 only. Fields: SCDATE (8Y 0 O row 1 col 70, underlined yellow,
EDTWRD dd/mm/yyyy style -- the system date with century fetched by DAT508),
CTLCTR (40A O row 1 col 18, reverse video), TIME (O row 2 col 70, underlined
yellow -- program side stores the system time in TTIME, no field of this
name is written by the RPG, observation O6), WFIDFR (3Y 0 B row 7 col 32,
zero-suppressed, indicator 23 = reverse video + protected), WFRDSC (40A O
row 7 col 36), WFIDTO (3Y 0 B row 9 col 32, indicator 24), WTODSC (40A O row
9 col 36), PYYMM (6Y 0 B row 11 col 43, zero-suppressed, indicator 21),
WTCHN (5Y 0 B row 13 col 32, indicator 25), WTCHT (40A O row 13 col 39),
ADD1 (1A B row 17 col 18, displayed on indicator 18, indicator 22 = reverse
video + protected), ERROR (60A O row 20 col 11, high intensity red), CTLSCR
(78A O row 21 col 2). Fixed text: 'SFC703' (row 1 col 2), "Date.:" (row 1
col 63), title " Licensee/Satellite Teacher Payroll List" (row 2 col 18,
reverse video), "Time.:" (row 2 col 63), "Id From.....:" (row 7 col 18),
"Id To.......:" (row 9 col 18), "Teacher Payroll YYYYMM.:" (row 11 col 18),
"Teacher#....:" (row 13 col 18), "Additional Feature:" (row 15 col 18, pink
underlined, on indicator 18), "To receive report in PDF format through
E-mail attachment" (row 17 col 20, on indicator 18), "Cmd 01 = Return" (row
22 col 2) and "Cmd 07 = Accept Print" (row 22 col 59, red).

Parameter handoff (CL wrapper to interactive program):

| # | Name (RPG) | CLP variable | Type | Meaning |
|---|---|---|---|---|
| 1 | WFIDFR | &FIDFR | numeric 3 0 | Licensee/Satellite Id From (pre-filled by the RPG from the user's authorized list; validated value returned) |
| 2 | WFIDTO | &FIDTO | numeric 3 0 | Licensee/Satellite Id To |
| 3 | PYYMM | &PYYMM | numeric 6 0 | Teacher Payroll month (yyyymm) as entered |
| 4 | WTCHN | &TCH# | numeric 5 0 | Teacher# (0 = all teachers) |
| 5 | ADD1 | &ADDFLG | char 1 | Additional Feature flag (blank or X) |
| 6 | XCMDKY | &KEY1 | char 2 | Command key result: KA = cancel, KG = accept |

No user identity is passed in either direction (the SGM580 internal user
number never reaches the RPG -- observation O2).

Batch handoff (CL wrapper to SFC704JQ, as job SFC704JQ): Id From (character
3), Id To (character 3), payroll month (character 6), Teacher# (character
5), Additional Feature flag (char 1). The job queue name selects the target
queue only; it is not a program parameter. The job receives no user identity
and no schedule attributes (the SBMJOB has no SCDDATE/SCDTIME).

## 3. Functional Specification

### 3.1 Purpose

Let an authorized school user request the Licensee/Satellite Teacher Payroll
List -- a monthly payroll listing for Yamaha's licensee and satellite
(franchise) teaching network -- for a chosen payroll month and a chosen
range of franchise Ids, optionally narrowed to a single teacher, with the
option to receive the report as a PDF e-mail attachment. See section 8
(Business Rules wiki, section 1) for the full purpose statement.

### 3.2 Selection screen

One screen (SFC703FM, 24 x 80, green-screen title 'Licensee/Satellite
Teacher Payroll List'): program reference 'SFC703' top left, system date top
right, Id From / Id To with their franchise descriptions, the Teacher
Payroll YYYYMM field, the Teacher# field with its name/hint area, the
e-mail-gated Additional Feature block, the error line (row 20), the control
lines (row 1, row 21), and the command help line "Cmd 01 = Return / Cmd 07 =
Accept Print".

### 3.3 User commands

| Cmd | Key | On-screen prompt | Action |
|---|---|---|---|
| Cmd 01 | KA | 'Cmd 01 = Return' | Cancel: command key KA returned; controller ends; no job submitted |
| Cmd 07 | KG | 'Cmd 07 = Accept Print' | Run full validation; on success command key KG returned; controller submits the payroll job |

The display file defines control functions CF01 and CF07 only (no other
function key is defined), and the RPG reacts to the KA and KG key
indicators they drive (CHGINPDFT CS).

### 3.4 What the module does with the selections

On accept (Cmd 07) with all validations passing:

- The interactive program returns command key KG together with the validated
  Id From, Id To, payroll month, Teacher# and Additional Feature flag.
- The controller looks up system option 8228 (MENU16) for the job queue
  name (the value returned by the staged MENU16 is the OPTIONS field CTLQAL,
  column heading "Alpha Value").
- The controller converts month and Ids and Teacher# to character and
  submits SFC704JQ as job SFC704JQ to that queue, passing &FIDFRC, &FIDTOC,
  &PYYMMC, &TCH#C and &ADDFLG. The SBMJOB carries no SCDDATE/SCDTIME: the
  job is always released immediately.
- The controller displays the job-queued confirmation (MSGJOBQ 'SFC704JQ').

No file is written or updated by any staged part of this module.

### 3.5 Cancel behaviour

On Cmd 01 the interactive program returns command key KA; the controller
ends the program immediately. There is nothing to clean up: the module
creates no working files, sets no file overrides, and writes no other data.

## 4. Logical Application Structure

### 4.1 CL wrapper SFC703CL (step sequence)

1. RTVUSRPRF: read the current user id (&ASUSR).
2. CALL SGM580 PARM('SCH', &ASUSR, &MINLVL, &INNBR, &USRLVL, &PRGNM,
   &CANCOD, &STRNUM, &SPELVL) with &MINLVL = 1 and &PRGNM = 'SFC703' (the
   program name matches this module's interactive program; no variation).
3. If &CANCOD is not 'OK': GOTO END (silent end; no screen, no job).
4. CALL SFC703 PARM(&FIDFR &FIDTO &PYYMM &TCH# &ADDFLG &KEY1).
5. If &KEY1 = 'KA' (cancel): GOTO END (no job, no cleanup needed).
6. Else (accept): CHGVAR &CTLQS = 8228; CALL MENU16 PARM(&CTLQS &CTLQDS
   &CTLQST &CTLQNV &CTLQED &CTLQAL); job queue = &CTLQAL (&JOBQ).
7. Convert &PYYMM to &PYYMMC (char 6), &FIDFR to &FIDFRC (char 3), &FIDTO
   to &FIDTOC (char 3), &TCH# to &TCH#C (char 5).
8. SBMJOB CMD(CALL PGM(SFC704JQ) PARM(&FIDFRC &FIDTOC &PYYMMC &TCH#C
   &ADDFLG)) JOB(SFC704JQ) JOBQ(&JOBQ) -- immediate, no schedule attributes.
9. CALL MSGJOBQ PARM('SFC704JQ'); END.

### 4.2 Interactive program SFC703 (structure)

- Startup: resolve the job's user profile (SDS QUSER, offsets 254-263)
  against MENUPRF; not found (indicator 99) -> internal user number INUSR#
  = 0, otherwise INUSR# = MENUSR. OPEN MENUCTL; CHAIN MENUCTL under the
  indicator condition 1 with failure indicator 99 (not tested); CLOSE
  MENUCTL (observation O1). Fetch the screen date with century (CALL DAT508
  -> SCDATE, DDMMYYYY) and the system time (TIME -> TTIME; see observation
  O6). Convert SCDATE DMY -> YMD (CALL DAT507 -> CURDTE) and take the first
  six digits as the current month CURYM (YYYYMM). Initialize: WFIDFR = 0,
  WFIDTO = 0, descriptions WFRDSC/WTODSC blank. If INUSR# <> 0: SETLL/READE
  scan of SFRUAL by user number -- first authorized Id -> WFIDFR, each later
  Id -> WFIDTO (so the fields end up with the first and last authorized Id);
  CHAIN SFCMST for both ends to display the franchise descriptions
  (WFRDSC/WTODSC from SFFRDS). Then (observation O7 context): SETOF 18;
  CALL SGM670 (e-mail address check for the job user) -- returned flag 'Y'
  -> SETON 18, which displays the Additional Feature block. Initialize
  WTCHT = table entry DSC,1 ("Blank for all") and WTCHN = 0.
- Screen loop (tag START; EXFMT on SCRN1): clear the field-highlight
  indicator group 21-26 (MOVEA '000000' *IN,21) and blank the error line;
  then, in source order:
  - Cmd 01 (KA): set command key KA, GOTO END.
  - Validate Id From: zero -> message 05 + lock 23; CHAIN SFRUAL on key
    list KUAL1 (user number + Id) not found -> message 08 + lock 23; CHAIN
    SFCMST not found -> blank description + message 07 + lock 23 (found ->
    WFRDSC = SFFRDS).
  - Validate Id To (mirror image): zero -> message 06 + lock 24; KUAL2 not
    in SFRUAL -> message 08 + lock 24; not in SFCMST -> blank WTODSC +
    message 07 + lock 24.
  - Ordering: Id To < Id From -> message 09 + locks 23 and 24.
  - Validate payroll month: PYYMM = 0 -> message 03 + lock 21; otherwise
    build the first-of-month date (yyyymm + day 01), convert YMD -> DMY via
    DAT507 into ZYYMM, check calendar validity via SGM525 (failure ->
    message 02 + lock 21) and year range via DAT506 (failure -> utility
    message written into the error line + lock 21). Then PYYMM > CURYM ->
    message 01 + lock 21 (future month not allowed).
  - Validate Teacher#: zero -> WTCHT = DSC,1 ("Blank for all"); otherwise
    CHAIN STCMSX (failure indicator 91) not found -> blank name + message 11
    + lock 25; found -> WTCHT = STASNM (teacher alias name).
  - Validate flag: ADD1 not blank and not 'X' -> message 04 + lock 22.
  - Payroll data existence: SETOF 11; SETLL SFLPRD on key list KLPRD (month
    + Id From); READE loop over the month (search argument PYYMM) with
    failure indicator 98; each record with SFLLID > WFIDTO stops the scan
    (tag ENDPRD); any record inside the range sets indicator 11. After the
    loop: no record found (N11) -> message 10 + lock 21. The legacy
    single-record CHAIN check is commented out (lines 258, 259, 271 --
    section 23.4).
  - If the Cmd 07 key (KG) is not set, GOTO START (re-display). Note:
    every check above already ran on this pass, whatever key was pressed
    (observation O8).
  - Cmd 07 (KG): set command key KG; tag END: set the return indicator and
    RETURN. The accepted values travel back in the parameter fields.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. User selects "Licensee/Satellite Tch Payroll Lst" from the menu;
   SFC703CL starts.
2. SFC703CL checks access via SGM580 ('SCH', level 1, 'SFC703'). A cancel
   code other than 'OK' ends the run silently.
3. SFC703 resolves the user's internal user number (MENUPRF) and pre-fills
   Id From / Id To from the first and last authorized franchise Id (SFRUAL),
   shows the franchise descriptions (SFCMST), decides whether the Additional
   Feature block appears (SGM670 e-mail check), and shows the screen with
   Teacher# 0 = "Blank for all".
4. The user adjusts the Id range, enters the payroll month, optionally a
   Teacher#, optionally marks the Additional Feature flag X.
5. The user presses Cmd 07 (Accept Print).
6. SFC703 validates everything (authorization endpoints, franchise and
   teacher existence, ordering, month validity/range/futurity, flag
   character, payroll-data existence); on any failure it shows the message,
   locks the affected field(s) and re-displays the screen.
7. On a fully passing accept SFC703 returns command key KG with the
   validated values.
8. SFC703CL retrieves the job queue from option 8228 (MENU16), converts the
   parameters, submits SFC704JQ as job SFC704JQ immediately on that queue,
   and sends the MSGJOBQ notification.
9. The batch job SFC704JQ later produces the Licensee/Satellite teacher
   payroll listing (content and layout not in staged source).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite Tch Payroll Lst"] --> B["Controller SFC703CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC703"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Selection screen: Id From and Id To pre-filled from authorized list, Payroll YYYYMM, Teacher#, Additional Feature shown when user has email"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "no" --> J["Screen re-displayed"]
    J --> F
    I -- "yes" --> K{"All validations pass"}
    K -- "no" --> L["Error message shown, affected field locked"]
    L --> J
    K -- "yes" --> M["Accept outcome returned to controller"]
    M --> N["Print job queue read from system option 8228"]
    N --> O["Submit batch job SFC704JQ immediately on that queue"]
    O --> P["Job-queued confirmation shown via MSGJOBQ"]
    P --> Q["End; batch job produces the payroll listing"]
```

## 6. Decision Logic

| # | Condition (as written in source) | Outcome |
|---|---|---|
| D1 | SGM580 cancel code not 'OK' (CLP) | Silent end; no screen, no job |
| D2 | Cmd 01 (KA) | Command key KA; controller ends; no job |
| D3 | WFIDFR = 0 | Message 05, lock 23, re-display |
| D4 | KUAL1 (user number + Id From) not in SFRUAL | Message 08, lock 23, re-display |
| D5 | WFIDFR not in SFCMST | Blank description, message 07, lock 23, re-display |
| D6 | WFIDTO = 0 | Message 06, lock 24, re-display |
| D7 | KUAL2 (user number + Id To) not in SFRUAL | Message 08, lock 24, re-display |
| D8 | WFIDTO not in SFCMST | Blank description, message 07, lock 24, re-display |
| D9 | WFIDTO < WFIDFR | Message 09, locks 23 and 24, re-display |
| D10 | PYYMM = 0 | Message 03, lock 21, re-display |
| D11 | SGM525 flags the derived first-of-month date | Message 02, lock 21, re-display |
| D12 | DAT506 flags the derived month date | Utility message, lock 21, re-display |
| D13 | PYYMM > CURYM (current month) | Message 01, lock 21, re-display |
| D14 | WTCHN entered and not in STCMSX | Blank name, message 11, lock 25, re-display |
| D15 | ADD1 not blank and not 'X' | Message 04, lock 22, re-display |
| D16 | No SFLPRD record for the month with SFLLID within the Id range | Message 10, lock 21, re-display |
| D17 | Cmd 07 (KG) not set after validation (any other input) | Re-display |
| D18 | Cmd 07 (KG) set after full validation | Command key KG; controller submits job (D18 path only reaches the CLP after D3-D16 all passed) |

There is no scheduling branch in the CLP: the accepted path always submits
immediately (contrast the sibling listing modules that carry
SCDDATE/SCDTIME).

## 7. State Transitions

| State | Event | Next state |
|---|---|---|
| CLP_AUTH | SGM580 cancel code 'OK' | SCREEN |
| CLP_AUTH | SGM580 cancel code not 'OK' | END |
| SCREEN (AWAITING INPUT) | Cmd 01 (KA) | END (cancel, no job) |
| SCREEN (AWAITING INPUT) | any other input, Cmd 07 not pressed | SCREEN (validations run, message/lock possible, re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation failed | SCREEN (message + field lock, re-display) |
| SCREEN (AWAITING INPUT) | Cmd 07, validation passed | JOB_SUBMIT (command key KG) |
| JOB_SUBMIT | SBMJOB done (always immediate) | NOTIFY |
| NOTIFY | MSGJOBQ done | END |

## 8. Business Rules

The complete standalone Business Rules Wiki (SFC703-Business-Rules-Wiki.md)
is embedded verbatim below.

# Licensee/Satellite Tch Payroll Lst

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Licensee/Satellite Tch Payroll Lst
module (menu S676: controller program SFC703CL, interactive program SFC703,
display file SFC703FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module lets an authorized user request the Licensee/Satellite Teacher
Payroll List for a chosen payroll month. The user picks the range of
Licensee/Satellite (franchise) Ids -- pre-filled from the Ids the user is
authorized for -- optionally narrows the run to one teacher, optionally
marks the Additional Feature flag to receive the report as a PDF e-mail
attachment, and accepts. The controller then submits the batch payroll
listing job SFC704JQ to the configured print job queue and announces the
submission. The screen only collects and validates the selection; the actual
payroll listing is produced by the batch job.

Source basis: staged members SFC703CL.CLP (71 lines), SFC703.RPG (302 lines),
SFC703FM.DSPF (76 lines) in
01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst. No live system
access was used; wherever the staged source cannot prove a behaviour, the
statement reads exactly "Unable to determine from source code."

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

The Licensee/Satellite Tch Payroll Lst menu supports the monthly payroll
cycle for Yamaha's Licensee and Satellite (franchise) teaching network. The
user chooses the Licensee/Satellite Id range to report on (Id From and Id
To), the payroll month (Teacher Payroll YYYYMM), optionally a single Teacher#
to produce the payroll list for one teacher only, and optionally marks the
Additional Feature flag 'X' to receive the report in PDF format through an
e-mail attachment. On Accept the controller submits the batch listing
program SFC704JQ to the print job queue configured in system option 8228,
and the user is told the job was queued.

| Program | Type | Purpose |
|---|---|---|
| SFC703CL | CL controller | Access check (SGM580, program name 'SFC703'); run the selection screen; resolve the print job queue from system option 8228; submit the batch listing job SFC704JQ immediately; announce the submission (MSGJOBQ) |
| SFC703 | Interactive RPG | One selection screen: resolve the user's internal user number and authorized Licensee/Satellite Ids, pre-fill and validate Id From / Id To / payroll month / Teacher# / Additional Feature flag, verify that payroll data exists for the selection, return the accept or cancel outcome |
| SFC703FM | Display file | The selection screen (green-screen title: 'Licensee/Satellite Teacher Payroll List') |
| SFC704JQ | Batch listing program (job) | Produces the actual teacher payroll listing (spool; PDF e-mail when the flag is marked -- Unable to determine from source code). Source not staged: content, layout and data scope are Unable to determine from source code |

The module performs no updates to any master or working file: all seven of
its data files are read-only inputs; it is a pure request-and-submit module.
Unlike sibling listing modules such as S651 (Month-End Exam Receipt
Listing), this screen offers no schedule date/time: the job is always
submitted for immediate processing.

## 2. How to Access This Module

This module is offered as menu option "Licensee/Satellite Tch Payroll Lst"
(S No 676) in the Music School Administration menu. Entry is protected by
the standard school-user access check (user group 'SCH', minimum access
level 1, program name 'SFC703'); a user who fails the check never sees the
screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 676) | (option number not confirmed from source) | SFC703CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SFC703-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Licensee/Satellite Teacher Payroll Selection Screen | P0 | BR-001, BR-002, BR-003 |
| US-002 | Choose the Licensee/Satellite Id Range | P0 | BR-003 to BR-010 |
| US-003 | Choose the Payroll Month | P0 | BR-011 to BR-014 |
| US-004 | Optionally Narrow the Run to One Teacher | P1 | BR-015 |
| US-005 | Opt to Receive the Report as a PDF E-mail Attachment | P1 | BR-016, BR-017 |
| US-006 | Accept the Selection or Cancel the Run | P0 | BR-018, BR-019, BR-020 |
| US-007 | Have the Payroll Job Submitted and Announced Automatically | P0 | BR-019, BR-021 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
access check with user group 'SCH' (school), minimum access level 1, and
program name 'SFC703'. If the check does not return OK, the controller ends
immediately: no screen, no job, and no message raised by the controller
itself (the failure presentation is the shared check program's own).

Source: SFC703CL.CLP -- RTVUSRPRF followed by CALL SGM580 with PARM('SCH'
&ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL), &MINLVL = 1,
&PRGNM = 'SFC703'; IF &CANCOD *NE 'OK' THEN GOTO END.

### BR-002: The screen re-resolves the user's internal number from the user profile table

Independently of the entry access check, the screen program resolves the
signed-in job's user profile against the user profile table MENUPRF. If the
profile is found, the table's user number is used; if it is not found, the
internal user number is taken as 0. The access check's own user number is
returned to the controller but is never used there and is never passed to
the screen program or to the batch job.

Source: SFC703.RPG -- SDS user profile (offsets 254-263) CHAINed to MENUPRF;
not-found indicator 99 sets user number 0, otherwise MENUSR is taken. The
CLP's &INNBR from SGM580 appears in no later CLP statement.

### BR-003: Id From and Id To are pre-filled from the user's authorized Licensee/Satellite list

When the user has a non-zero internal user number, the screen reads the
Licensee user-access file SFRUAL for every Licensee/Satellite Id the user is
authorized for. Id From is pre-filled with the first entry and Id To with
the last entry of that list, and both franchise descriptions are displayed
next to the Id fields from the master SFCMST. If the user number is 0 (user
profile not in MENUPRF), the fields are pre-filled as 0 (no authorized Id
record is found).

Source: SFC703.RPG -- user number non-zero block: SETLL/READE loop over
SFRUAL; first SFRUAL Id stored to WFIDFR, each subsequent Id stored to
WFIDTO; CHAIN SFCMST fills WFRDSC and WTODSC descriptions.

### BR-004: A Licensee/Satellite Id From must be entered

If Id From is left at zero, "Licensee/Satellite Id From must be entered."
is shown and the field is locked.

Source: SFC703.RPG -- WFIDFR zero test, message 05, field lock indicator 23.

### BR-005: The Id From must be an Id the user is authorized for

The user number plus the entered Id From must exist in the Licensee
user-access file SFRUAL. If the pair is not found, "You are not authorised
to access this Id.Pls check." is shown and the field is locked.

Source: SFC703.RPG -- key list KUAL1 (user number + WFIDFR) CHAIN SFRUAL,
not-found -> message 08, lock 23.

### BR-006: The Id From must exist in the Licensee/Satellite master

The entered Id From must exist in the Licensee/Satellite (franchise) master
SFCMST; its description is displayed beside the field. If it does not
exist, "Licensee/Satellite Id not valid Id." is shown and the field is
locked.

Source: SFC703.RPG -- CHAIN SFCMST on WFIDFR; found -> WFRDSC = SFFRDS;
not found -> blank description, message 07, lock 23.

### BR-007: A Licensee/Satellite Id To must be entered

If Id To is left at zero, "Licensee/Satellite Id To must be entered." is
shown and the field is locked.

Source: SFC703.RPG -- WFIDTO zero test, message 06, field lock indicator 24.

### BR-008: The Id To must be an Id the user is authorized for

The user number plus the entered Id To must exist in SFRUAL; otherwise
"You are not authorised to access this Id.Pls check." is shown and the
field is locked.

Source: SFC703.RPG -- key list KUAL2 (user number + WFIDTO) CHAIN SFRUAL,
not-found -> message 08, lock 24.

### BR-009: The Id To must exist in the Licensee/Satellite master

The entered Id To must exist in SFCMST (description displayed); otherwise
"Licensee/Satellite Id not valid Id." is shown and the field is locked.

Source: SFC703.RPG -- CHAIN SFCMST on WFIDTO; not found -> blank
description, message 07, lock 24.

### BR-010: The Id To must not be lower than the Id From

If Id To is less than Id From, the run is rejected with the message
"Licensee/Satellite Id To must >= Licensee/Satellite Id To." (the message
text repeats "Id To" twice -- it means to require Id To >= Id From) and
both Id fields are locked. Only the two endpoints of the range are checked
against the user's authorized list; Licensee/Satellite Ids lying between
the endpoints are not individually authorization-checked on the screen.

Source: SFC703.RPG -- WFIDTO < WFIDFR test, message 09, locks 23 and 24.

### BR-011: A payroll month must be entered

The Teacher Payroll YYYYMM field is mandatory. If it is left at zero,
"Printing Year / Month must not be blank !" is shown and the field is
locked.

Source: SFC703.RPG -- PYYMM zero test, message 03, field lock indicator 21.

### BR-012: The payroll month must form a real calendar month

The entered six-digit value is read as year-month: day 01 is appended to
form a full date, converted to day/month/year form, and its calendar
validity is checked by the shared date-validity program SGM525. An
impossible month (for example month 13) is rejected with "Year/Month must
be in YYYYMM format." and the field is locked.

Source: SFC703.RPG -- YYYYMM + day 01 built into an 8-digit date, DAT507
YMD-to-DMY conversion, SGM525 validity call, message 02, lock 21.

### BR-013: The payroll year must fall within the allowed year range

The derived month date is also checked by the shared year-range utility
(DAT506). Outside the allowed range, the utility's own message text is
shown on the error line and the field is locked.

Source: SFC703.RPG -- DAT506 called with the DMY month date and the screen
error line as its message parameter; on failure lock 21 is set and the
screen re-displays.

### BR-014: A future payroll month is not allowed

The payroll month must not be later than the current system month. The
current month is allowed. A later month is rejected with "Payroll YYYYMM
not allow for future month !" and the field is locked.

Source: SFC703.RPG -- PYYMM compared with the current YYYYMM derived from
the system date (strictly-greater test), message 01, lock 21.

### BR-015: The Teacher# is optional; when entered it must be a valid teacher

Teacher# 0 (blank) means all teachers -- the description line then shows
"Blank for all". When a Teacher# is entered it must exist in the teacher
master extension file STCMSX; the teacher's alias name is displayed beside
the field. An unknown Teacher# is rejected with "Teacher# is not valid."
and the field is locked. The presence check of payroll data (BR-018) does
not take the Teacher# into account.

Source: SFC703.RPG -- WTCHN zero branch resets the hint "Blank for all"
(table entry DSC 01); otherwise CHAIN STCMSX, not-found -> message 11,
lock 25; found -> WTCHT = STASNM (44-character alias name, displayed in a
40-character field).

### BR-016: The PDF-by-e-mail option is offered only to users with an e-mail address

The "Additional Feature" block (label, option box and the explanation "To
receive report in PDF format through E-mail attachment") is shown on the
screen only when the shared e-mail check program SGM670 reports that the
signed-in user has an e-mail address (check indicator 18). SGM670 itself
looks the user up in the user profile table and tests the employee master
e-mail field. Without an e-mail address the option is not displayed and
cannot be marked.

Source: SFC703.RPG -- indicator 18 switched off, SGM670 called, indicator
18 switched on when the returned flag is 'Y'; SFC703FM.DSPF -- the label
(row 15), the ADD1 option box (row 17) and the explanation (row 17) are
conditionally displayed on indicator 18. SGM670 is staged (Available).

### BR-017: The Additional Feature flag can only be marked X

The Additional Feature field accepts blank or 'X' only; anything else is
rejected with "Please select by 'X' only." and the field is locked. The
flag value is handed unchanged to the controller and on to the batch job;
what the job does with it is Unable to determine from source code.

Source: SFC703.RPG -- ADD1 not-blank-and-not-'X' test, message 04, lock 22;
SFC703CL.CLP -- &ADDFLG passed to SBMJOB PARM.

### BR-018: Payroll data must exist for the chosen month and Id range

Before the run can be accepted, the Licensee/Satellite payroll data file
SFLPRD must contain at least one payroll/royalty record for the chosen
month whose Licensee/Satellite Id falls within the entered Id range. If no
such record exists, "Payroll/Royalty records not found, please check !" is
shown and the payroll month field is locked. The check uses only month and
the Id range -- the Teacher# does not narrow it.

Source: SFC703.RPG -- SETLL on key month + Id From against SFLPRD, read-equal
loop over the month, records with Id greater than Id To stop the scan; when
no qualifying record was found, message 10, lock 21.

### BR-019: Accept hands the selections to the batch payroll job

On accept (Cmd 07) with all validations passing, the controller looks up the
configured print job queue name from system option 8228 (via the shared
option-lookup program MENU16) and submits the batch payroll listing program
SFC704JQ as job SFC704JQ on that queue, passing Id From, Id To, the payroll
month, the Teacher# and the Additional Feature flag (all in character
form). The job is always submitted immediately -- there is no scheduling
capability in this module -- and no user identity is passed to the job.

Source: SFC703CL.CLP -- CHGVAR &CTLQS = 8228, CALL MENU16, job queue taken
from the option's alpha value; SBMJOB CMD(CALL PGM(SFC704JQ) PARM(&FIDFRC
&FIDTOC &PYYMMC &TCH#C &ADDFLG)) JOB(SFC704JQ) JOBQ(&JOBQ); no SCDDATE or
SCDTIME on the SBMJOB.

### BR-020: Return cancels without submitting anything

Cmd 01 (Return) at any time ends the module. The interactive program returns
the cancel outcome to the controller, which ends the program immediately; no
job is submitted. The module holds no temporary data that needs cleaning up
(no files are written anywhere in the module).

Source: SFC703.RPG -- Cmd 01 handler sets the command key to KA and returns;
SFC703CL.CLP -- IF &KEY1 *EQ 'KA' THEN GOTO END.

### BR-021: The submission is announced to the user

After submission, the controller calls the shared job-queue message program
(MSGJOBQ) with the job reference 'SFC704JQ', so the user sees a
confirmation that the job was queued.

Source: SFC703CL.CLP -- CALL MSGJOBQ PARM('SFC704JQ') after the SBMJOB,
before ENDPGM.

## 5. Process Flow

Numbered walkthrough:

1. The user selects "Licensee/Satellite Tch Payroll Lst" from the menu; the
   controller SFC703CL starts.
2. The controller checks access (SGM580: user group 'SCH', minimum level 1,
   program 'SFC703'). If the check does not return OK, the run ends
   silently.
3. The screen program resolves the job's user profile in the user profile
   table, reads the screen control record, fetches the system date and time
   for the screen header, and asks SGM670 whether the user has an e-mail
   address (this decides whether the Additional Feature block appears).
4. Id From and Id To are pre-filled with the first and last of the user's
   authorized Licensee/Satellite Ids; the Teacher# hint shows "Blank for
   all".
5. The user adjusts the Id range, enters the payroll month (YYYYMM),
   optionally a Teacher#, optionally marks the Additional Feature flag X,
   and presses Cmd 07 (Accept Print).
6. The screen validates everything (Id range authorization and existence,
   ordering, month validity/range/futurity, teacher existence, flag
   character, payroll-data existence); on any failure the message is shown,
   the affected field is locked, and the screen is re-displayed.
7. On a fully passing accept, the screen returns the accept outcome with the
   validated values to the controller.
8. The controller reads system option 8228 for the print job queue name,
   submits job SFC704JQ immediately on that queue (Id range, month,
   Teacher#, flag), and displays the job-queued confirmation.
9. The batch job SFC704JQ later produces the Licensee/Satellite teacher
   payroll listing (content and layout: Unable to determine from source
   code -- SFC704JQ not staged).

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A["Menu option: Licensee/Satellite Tch Payroll Lst"] --> B["Controller SFC703CL starts"]
    B --> C["Access check SGM580: user group SCH, minimum level 1, program SFC703"]
    C --> D{"Access check returned OK"}
    D -- "no" --> E["End: no screen shown, no job submitted"]
    D -- "yes" --> F["Selection screen: Id From and Id To pre-filled from authorized list, Payroll YYYYMM, Teacher#, Additional Feature shown when user has email"]
    F --> G{"Cmd 01 Return pressed"}
    G -- "yes" --> H["End: no job submitted"]
    G -- "no" --> I{"Cmd 07 Accept Print pressed"}
    I -- "no" --> J["Screen re-displayed"]
    J --> F
    I -- "yes" --> K{"All validations pass"}
    K -- "no" --> L["Error message shown, affected field locked"]
    L --> J
    K -- "yes" --> M["Accept outcome returned to controller"]
    M --> N["Print job queue read from system option 8228"]
    N --> O["Submit batch job SFC704JQ immediately on that queue"]
    O --> P["Job-queued confirmation shown via MSGJOBQ"]
    P --> Q["End; batch job produces the payroll listing"]
```

## 6. Validation Rules

All validations run in the interactive program; they execute on every
screen return (plain Enter as well as Cmd 07), not only on the accept key.
Any failure loads the message onto the screen error line, locks the
affected field(s), and re-displays the screen. Accept is processed only
after a pass in which every check succeeds.

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V1 | Id From must be entered | Id From = 0 | "Licensee/Satellite Id From must be entered."; Id From locked |
| V2 | Id From authorized for this user | user number + Id From not in user-access file | "You are not authorised to access this Id.Pls check."; Id From locked |
| V3 | Id From exists in Licensee master | Id From not in franchise master | "Licensee/Satellite Id not valid Id."; Id From locked |
| V4 | Id To must be entered | Id To = 0 | "Licensee/Satellite Id To must be entered."; Id To locked |
| V5 | Id To authorized for this user | user number + Id To not in user-access file | "You are not authorised to access this Id.Pls check."; Id To locked |
| V6 | Id To exists in Licensee master | Id To not in franchise master | "Licensee/Satellite Id not valid Id."; Id To locked |
| V7 | Id To not lower than Id From | Id To < Id From | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." (verbatim, source typo); both Id fields locked |
| V8 | Payroll month must be entered | Payroll YYYYMM = 0 | "Printing Year / Month must not be blank !"; month locked |
| V9 | Month forms a real calendar month | year/month + day 01 validity (SGM525) | "Year/Month must be in YYYYMM format."; month locked |
| V10 | Month year within allowed range | DAT506 on the derived month date | message supplied by the shared year-range program; month locked |
| V11 | Month not in the future | Payroll YYYYMM later than current month | "Payroll YYYYMM not allow for future month !"; month locked |
| V12 | Teacher# exists when entered | Teacher# not in teacher master extension | "Teacher# is not valid."; Teacher# locked |
| V13 | Additional Feature flag blank or X | flag other than blank or X | "Please select by 'X' only."; flag locked |
| V14 | Payroll data exists for the selection | no payroll/royalty record for month with Id inside range | "Payroll/Royalty records not found, please check !"; payroll month locked |

Note: when the Additional Feature block is not displayed (user without an
e-mail address), the flag cannot be marked and passes V13 as blank.

## 7. Data Entities

| Entity (physical file) | Description | Rule |
|---|---|---|
| User profile (MENUPRF) | Maps the signed-in AS/400 profile to the internal user number (and default menu, job queue, GL company); read at screen start | drives the pre-fill and the authorization checks; user number 0 when the profile is absent |
| User access / authorized Licensee list (SFRUAL, file definition not staged) | Licensee/Satellite Ids the internal user number is authorized for | pre-fill (BR-003) and authorization (BR-005, BR-008) |
| Licensee/Satellite master (SFCMST, file definition not staged) | Licensee/Satellite (franchise) master; holds the 3-digit Id and its 40-character description (SFFRDS) | existence check and description display (BR-006, BR-009) |
| Teacher master extension (STCMSX) | Teacher master extension file: teacher number (5-digit key), alias name (44), citizenship | Teacher# existence and alias display (BR-015) |
| Licensee/Satellite payroll data (SFLPRD, file definition not staged) | Monthly Licensee/Satellite payroll/royalty records keyed by month and Licensee/Satellite Id (Id field SFLLID); which program populates this file is outside this module's source: Unable to determine from source code | existence check (BR-018); read by this module only |
| Menu control (MENUCTL) | Control record read once at start; its two same-named control lines fill the screen control lines | its broader contribution is Unable to determine from source code |
| System option (OPTIONS, read via MENU16) | Option 8228 names the print job queue for the listing job | read-only lookup |
| Report job request (no physical file -- parameter set) | Id From, Id To, payroll month, Teacher#, Additional Feature flag, job queue | passed to SFC704JQ on accept; nothing is written to disk by this module |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SFC703CL | Access check (user group 'SCH', minimum level 1, program 'SFC703') | Available (staged, _SUBPROGRAMS - SAVED) |
| SFC703 | SFC703CL | The selection program (this module) | Available -- staged with this module |
| MENU16 | SFC703CL | System option 8228 lookup (print job queue name) | Available (staged, SST930 module folder - real content) |
| SFC704JQ | SFC703CL (SBMJOB) | Batch licensee/satellite teacher payroll listing job | Not found |
| MSGJOBQ | SFC703CL | Job-queued confirmation message | Available (CTLSRC; staged copy in _SUBPROGRAMS) |
| DAT508 | SFC703 | Screen date with century | Available (CTLSRC; staged, _SUBPROGRAMS) |
| DAT507 | SFC703 (twice) | Date format conversion (DMY to YMD at start; YMD to DMY in the month check) | Available (CTLSRC; staged, _SUBPROGRAMS) |
| SGM670 | SFC703 | E-mail address check for the signed-in user (drives the Additional Feature display) | Available (staged, _SUBPROGRAMS - SAVED; its own file SYSEMP is Not found) |
| SGM525 | SFC703 | Calendar date validity check (payroll month) | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SFC703 | Date year-range validation (supplies its own message) | Available (staged, _SUBPROGRAMS - real content) |

### Database Files Used

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC703FM | SFC703 | The selection screen (file-level PRINT attribute, no output specification in the RPG references it) | Available -- staged with this module |
| MENUPRF | SFC703 (directly), SGM670 (inside) | User profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC703 | Control record read once at start; the two same-named control lines fill the screen control lines | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SFRUAL | SFC703 | Authorized Licensee/Satellite Ids per user (pre-fill + authorization) | Not found (file definition not staged; used by the program as an externally described keyed file) |
| SFCMST | SFC703 | Licensee/Satellite (franchise) master -- Id descriptions and existence | Not found (file definition not staged) |
| STCMSX | SFC703 | Teacher master extension -- teacher alias name | Available; file definition staged (STCMSX.pf in the SST930 module folder) |
| SFLPRD | SFC703 | Monthly Licensee/Satellite payroll/royalty data (existence check) | Not found (file definition not staged) |
| OPTIONS | MENU16 (called by SFC703CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | School user group ('SCH'), minimum access level 1, program 'SFC703' (SGM580) | Failure ends the run silently; the failure presentation is SGM580's own |
| Enter an Id From / Id To | The Id must be on the user's authorized Licensee/Satellite list (SFRUAL, keyed by the internal user number from MENUPRF) | Only the two endpoints of the range are checked; Ids between them are not individually checked on the screen (see Known Gaps) |
| PDF-by-e-mail option | Signed-in user must have an e-mail address (SGM670) | The block is hidden without an e-mail address |
| Run the job | No additional in-program check in the staged source | The batch job receives no user identity at all; any per-user restriction of the listing itself is Unable to determine from source code (SFC704JQ not staged) |

Risk note: the listing covers Licensee/Satellite teacher payroll (salary)
data. The screen enforces authorization only on the two entered Id
endpoints, and the job parameter set carries no user number, so whether the
batch listing is restricted to the user's authorized Ids is Unable to
determine from source code. Flagged in Known Gaps.

## 10. Error Messages

On-screen messages held in the program's message table (item number in
brackets). All eleven entries are used by active code:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Payroll YYYYMM not allow for future month ! | Payroll month later than the current month |
| 02 | Year/Month must be in YYYYMM format. | The year/month does not form a real calendar month |
| 03 | Printing Year / Month must not be blank ! | Payroll month left at zero |
| 04 | Please select by 'X' only. | Additional Feature flag holds something other than blank or X |
| 05 | Licensee/Satellite Id From must be entered. | Id From left at zero |
| 06 | Licensee/Satellite Id To must be entered. | Id To left at zero |
| 07 | Licensee/Satellite Id not valid Id. | The entered Id does not exist in the Licensee master |
| 08 | You are not authorised to access this Id.Pls check. | The user number + Id pair is not on the authorized list |
| 09 | Licensee/Satellite Id To must >= Licensee/Satellite Id To. | Id To less than Id From (message text contains a source typo: the second "Id To" should read "Id From") |
| 10 | Payroll/Royalty records not found, please check ! | No payroll/royalty record exists for the month within the Id range |
| 11 | Teacher# is not valid. | The entered Teacher# does not exist in the teacher master extension |

In addition, the shared year-range utility (DAT506) supplies its own
message text for year-range failures; that text is displayed verbatim on
the screen when it flags the month. The screen also uses a one-entry
description table whose entry 01 is "Blank for all", shown as the Teacher#
description when no teacher is specified.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Rules / Stories |
|---|---|---|
| Batch payroll job not staged | SFC704JQ is not in staging: the payroll listing content, layout, per-teacher data sources, and the exact meaning of the Additional Feature (PDF e-mail) flag inside the job cannot be documented. The whole report-generation half of this module is Unable to determine from source code. | BR-017, BR-019; US-007 |
| Range-endpoint-only authorization | The screen checks only the entered Id From and Id To against the user's authorized list. A user authorized for, say, Id 101 and Id 901 can submit the range 101-901, and every Id in between passes the screen. The job receives no user identity, so any remaining restriction must live inside the non-staged batch job. | BR-005, BR-008, BR-010; US-002, US-007 |
| Users not in the profile table | The screen resolves the internal user number from MENUPRF by the job profile; a profile not in MENUPRF yields user number 0, for which an authorization record in SFRUAL is highly unlikely -- such a user cannot pass the Id authorization checks (message 08). | BR-002, BR-005; US-001, US-002 |
| Payroll data files not defined in staging | SFRUAL, SFCMST and SFLPRD file definitions are not staged; only the fields the program references can be attested. The population path of SFLPRD (monthly payroll data) is outside this module's source. | BR-003, BR-006, BR-018 |
| Data-existence check ignores the teacher filter | The "records found" pre-check (BR-018) tests only month + Id range. A valid Teacher# inside a month that has payroll data for other teachers passes the pre-check; whether the batch job then produces an empty or teacher-filtered list is Unable to determine from source code. | BR-015, BR-018; US-004 |
| Source typo in message 09 | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." repeats Id To; the check itself (Id To >= Id From) is correct. Reported as-is. | BR-010 |
| Commented-out legacy check | The original single-record month existence check (CHAIN on month + one old error text) is commented out and replaced by the range scan that is active today -- noted here so the change is not mistaken for dead behaviour. | BR-018 |
| Payroll data visible without century-safe month | The month is a free numeric YYYYMM; validity comes only from the calendar and year-range checks above. | BR-012, BR-013 |

## 12. Considerations for Modernisation

1. **Recover or rebuild SFC704JQ** (the batch payroll listing generator, and
   its PDF/e-mail behaviour for the Additional Feature flag) so the
   end-to-end report behaviour, including per-user scoping, is known.
2. **Move the range authorization into the data layer.** Check every Id in
   the requested range against the user's authorized list (or pass the
   authorized Id list to the job) instead of validating only the endpoints.
3. **Pass the user identity to the batch job.** The job currently receives
   only Ids, month, teacher and flag; carrying the internal user number
   would allow server-side scoping and audit.
4. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   and the SGM670 e-mail check with native IBM i / platform services.
5. **Fix message 09 text** ("Id To must >= Licensee/Satellite Id From") and
   stage the SFRUAL, SFCMST and SFLPRD file definitions.
6. **Consider a schedule option** (as in sibling listing modules) or drop
   the assumption that payroll runs are always immediate.

## 9. User Stories

The complete standalone User Stories document (SFC703-User-Stories.md) is
embedded verbatim below.

# Licensee/Satellite Tch Payroll Lst

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the
Licensee/Satellite Tch Payroll Lst module (SFC703CL/SFC703) from the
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
| Module | Licensee/Satellite Tch Payroll Lst (S676) |
| Primary Program | SFC703 |
| Controller | SFC703CL |
| Batch report generator | SFC704JQ (submitted as job SFC704JQ; source not staged) |
| Menu | Music School Administration (option number not confirmed from source) |
| Business Area | Music School Administration -- Licensee/Satellite (franchise) teacher payroll |
| Primary Users | School administration users in charge of franchise payroll (school user group, minimum access level 1) |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SFC703CL.CLP, SFC703.RPG, SFC703FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access | US-001 | Opening the selection screen (with the standard entry access check and the user's authorized Id pre-fill) |
| Epic 2: Choosing the Criteria | US-002, US-003, US-004, US-005 | Licensee/Satellite Id range, payroll month, optional teacher, optional PDF-by-e-mail flag |
| Epic 3: Accepting or Cancelling | US-006 | Accept after full validation (including the payroll-data existence check), or cancel |
| Epic 4: Job Submission | US-007 | Controller submission of the batch payroll job and announcement |

---

## How to Access This Module

This module is accessed from the Music School Administration menu as option
"Licensee/Satellite Tch Payroll Lst" (S No 676; option number not confirmed
from source). Entry is protected by the standard school-user access check
(user group 'SCH', minimum access level 1, program name 'SFC703').

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | (option number not confirmed from source) | SFC703CL |

---

## Epic 1: Access

---

### US-001 | Open the Licensee/Satellite Teacher Payroll Selection Screen

**As a** school administration user in charge of franchise payroll,
**I want to** open the "Licensee/Satellite Teacher Payroll List" screen,
**so that** I can arrange a licensee/satellite teacher payroll listing run.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I am signed in and open the module, then my entry is checked against
  the school user group with minimum access level 1 for program 'SFC703'; if
  the check does not return OK, the module ends immediately (the failure
  presentation is the shared check program's own; the controller itself shows
  nothing and the screen is never opened).
- Given the entry check passes, then the screen shows the program reference
  'SFC703', the title "Licensee/Satellite Teacher Payroll List", the header
  date (with century) at the top right, my authorized Licensee/Satellite Id range pre-filled into
  Id From (first authorized Id) and Id To (last authorized Id) with the
  franchise descriptions beside them, an empty Teacher Payroll YYYYMM field,
  Teacher# 0 with the hint "Blank for all", and the command help line.
- Given my sign-on profile has an e-mail address (checked by the shared
  e-mail check program), then the "Additional Feature" block -- option box
  and the explanation "To receive report in PDF format through E-mail
  attachment" -- is displayed; otherwise it is not displayed at all.
- Given I am on the screen, then nothing is printed until I press Cmd 07
  (Accept Print) with a fully valid selection.

**Business Rules Covered:** BR-001 (entry access check), BR-002 (user number
resolution), BR-003 (Id pre-fill), BR-016 (e-mail-gated option) -- Business
Rules Wiki sections 4 and 9

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (record
SCRN1, 24 rows by 80 columns). (green-screen title: 'Licensee/Satellite
Teacher Payroll List')

Header row 1 shows the program reference 'SFC703' at column 2, a control line
at column 18, "Date.:" at column 63 and the current system date at column 70
(dd/mm/yyyy display). Row 2 shows the title " Licensee/Satellite Teacher
Payroll List" at column 18, "Time.:" at column 63 and an underlined yellow
time display area at column 70. Command labels: 'Cmd 01 = Return' at row 22
column 2 and
'Cmd 07 = Accept Print' at row 22 column 59 (red). The red error line is at
row 20.

---

## Epic 2: Choosing the Criteria

---

### US-002 | Choose the Licensee/Satellite Id Range

**As a** school administration user,
**I want to** set the Id From and Id To range of Licensee/Satellite
(franchise) Ids the payroll list must cover,
**so that** the run reports exactly the licensees and satellites I am
responsible for.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave Id From at 0 and press Cmd 07, then
  "Licensee/Satellite Id From must be entered." is shown and the field is
  locked; the same applies to Id To with "Licensee/Satellite Id To must be
  entered.".
- Given I enter an Id that is not on my authorized Licensee/Satellite list,
  then "You are not authorised to access this Id.Pls check." is shown and
  that Id field is locked. (Only the two entered endpoints are checked; the
  screen does not check the Ids lying between them -- see Known Gaps.)
- Given I enter an Id that does not exist in the Licensee/Satellite master,
  then "Licensee/Satellite Id not valid Id." is shown and that field is
  locked; when the Id exists, its description is displayed beside the field.
- Given I enter an Id To lower than my Id From, then
  "Licensee/Satellite Id To must >= Licensee/Satellite Id To." is shown
  (verbatim -- the source text repeats "Id To") and both Id fields are
  locked.

**Business Rules Covered:** BR-003 to BR-010 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Id From.....:" label at
row 7 column 18 with the 3-digit Id From field at row 7 column 32 (zero
suppression) and a 40-character description area at column 36;
"Id To.......:" label at row 9 column 18 with the Id To field at row 9
column 32 and its description area at column 36.

---

### US-003 | Choose the Payroll Month

**As a** school administration user,
**I want to** enter the Teacher Payroll YYYYMM month the listing must cover,
**so that** the payroll list reports the month I am closing.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the month at 0 and press Cmd 07, then "Printing Year / Month
  must not be blank !" is shown and the field is locked.
- Given I enter a value that cannot form a real calendar month (for example
  a month number above 12), then "Year/Month must be in YYYYMM format." is
  shown and the field is locked.
- Given the year is outside the allowed range, then the message supplied by
  the shared year-range program is shown and the field is locked.
- Given I enter a month later than the current system month, then "Payroll
  YYYYMM not allow for future month !" is shown and the field is locked; the
  current month is accepted.

**Business Rules Covered:** BR-011, BR-012, BR-013, BR-014 (Business Rules
Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Teacher Payroll
YYYYMM.:" label at row 11 column 18 with the 6-digit month field at row 11
column 43 (zero suppression).

---

### US-004 | Optionally Narrow the Run to One Teacher

**As a** school administration user,
**I want to** optionally enter a Teacher#,
**so that** the payroll listing can be produced for a single teacher instead
of every teacher in the Id range.

**Priority:** P1 -- Should Have | **Confidence:** Low for the downstream
effect (the batch job SFC704JQ is not staged; how it uses the Teacher# is
Unable to determine from source code)

#### Acceptance Criteria

- Given I leave Teacher# at 0, then the description beside the field reads
  "Blank for all" (meaning all teachers).
- Given I enter a Teacher# that does not exist in the teacher master, then
  "Teacher# is not valid." is shown and the field is locked.
- Given I enter a valid Teacher#, then the teacher's alias name is displayed
  beside the field. (The name column is 44 characters wide and the screen
  area 40 characters, so a long alias name is displayed truncated.)
- Given I enter a Teacher#, then the screen's "payroll data exists" check
  still only tests the month and Id range -- it does not verify that the
  specific teacher has payroll records; the outcome of such a run is
  Unable to determine from source code.

**Business Rules Covered:** BR-015, BR-018 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Teacher#....:" label at
row 13 column 18 with the 5-digit Teacher# field at row 13 column 32 (zero
suppression) and the 40-character name/hint area at row 13 column 39.

---

### US-005 | Opt to Receive the Report as a PDF E-mail Attachment

**As a** school administration user with an e-mail address on file,
**I want to** mark the Additional Feature flag,
**so that** the payroll report comes to me as a PDF file attached to an
e-mail instead of only as a spool on the print queue.

**Priority:** P1 -- Should Have | **Confidence:** Low for the downstream
effect (the flag is passed to the batch job SFC704JQ; the e-mailing itself
is Unable to determine from source code)

#### Acceptance Criteria

- Given my sign-on profile has an e-mail address (checked against the
  employee master when the screen starts), then the "Additional Feature:"
  block with the explanation "To receive report in PDF format through
  E-mail attachment" is displayed and the option box can be typed.
- Given my profile has no e-mail address, then the whole block is not
  displayed and the option cannot be used.
- Given I mark the box with anything other than 'X', then "Please select by
  'X' only." is shown and the box is locked.
- Given I mark it with 'X' and accept, then the flag is passed to the batch
  job; what the job then does (PDF conversion, addressee) is Unable to
  determine from source code.

**Business Rules Covered:** BR-016, BR-017 (Business Rules Wiki, section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). "Additional Feature:"
label at row 15 column 18 (pink, underlined, only when the e-mail check
passes), 1-character option box at row 17 column 18, explanation "To receive
report in PDF format through E-mail attachment" at row 17 column 20.

---

## Epic 3: Accepting or Cancelling

---

### US-006 | Accept the Selection or Cancel the Run

**As a** school administration user,
**I want to** accept my selection to start the payroll listing run, or
return to discard it,
**so that** I control whether the payroll job is submitted.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a payroll/royalty record exists for the chosen month within the
  chosen Id range and I press Cmd 07 (Accept Print), then the screen closes
  and the selections (Id From, Id To, month, Teacher#, flag) are handed to
  the controller for job submission.
- Given no payroll/royalty record exists for the month within the Id range,
  then "Payroll/Royalty records not found, please check !" is shown and the
  month field is locked; the job is not submitted.
- Given I press Cmd 07 while any validation is failing, then the screen
  re-displays the relevant error with the affected field(s) locked; Accept
  is processed only after a pass in which every check succeeds. (Validations
  also run when I press plain Enter without a function key.)
- Given I press Cmd 01 (Return) at any time, then the module closes, no job
  is submitted, and no temporary data is left behind (this module writes no
  files).

**Business Rules Covered:** BR-018, BR-019, BR-020 (Business Rules Wiki,
section 4)

#### User Interface

**Screen:** Licensee/Satellite Tch Payroll Lst -- selection screen (green-screen
title: 'Licensee/Satellite Teacher Payroll List'). Command labels at row 22:
'Cmd 01 = Return' at column 2, 'Cmd 07 = Accept Print' at column 59 (red).
The error line (red, high intensity) is at row 20; affected fields are shown
reverse video and locked until the error is cleared.

---

## Epic 4: Job Submission

---

### US-007 | Have the Payroll Job Submitted and Announced Automatically

**As a** school administration user,
**I want to** the accepted selection to be turned into a batch job
automatically,
**so that** I do not need any further steps and I am informed that the job
has been queued.

**Priority:** P0 -- Must Have | **Confidence:** Low (the payroll listing
program SFC704JQ is not staged; report contents, layout, teacher filtering
and e-mail behaviour cannot be documented)

#### Acceptance Criteria

- Given the module accepted my selection, then the controller looks up the
  configured print job queue name from system option 8228 (via the shared
  option-lookup program) and submits the batch payroll listing program
  SFC704JQ as batch job SFC704JQ on that queue, passing Id From, Id To, the
  month, the Teacher# and the Additional Feature flag as character values.
- Given the job is submitted, then a confirmation message about the
  submitted job is displayed (shared job-queue message program, message
  source 'SFC704JQ').
- Given this module offers no schedule date or time, then the job is always
  released to the job queue for immediate processing.
- Given the job runs, then it produces the Licensee/Satellite teacher
  payroll listing for the requested month, Id range and (optionally)
  teacher; report contents, layout, and the PDF e-mail behaviour: Unable to
  determine from source code (SFC704JQ not staged).
- Given the listing covers salary data, then whether the listing is
  restricted to exactly the licensees I am authorized for (not just the two
  endpoints I typed) is: Unable to determine from source code (no user
  identity is passed to the job; the batch program is not staged).

**Business Rules Covered:** BR-019, BR-021 (Business Rules Wiki, section 4)

#### User Interface

None -- the submission happens after the screen closes; the user returns to
the menu and sees the job-queued announcement.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Payroll job not staged | SFC704JQ is not in staging; payroll report contents, layout, teacher filtering and PDF e-mail behaviour cannot be documented. The entire report-generation half of the module is Unable to determine from source code. | US-007 |
| Range-endpoint-only authorization | Only the typed Id From and Id To are checked against my authorized list; Ids between them are not individually checked on the screen, and no user identity reaches the batch job. | US-002, US-007 |
| Users not in the profile table | The screen resolves my internal user number from the user profile table by my sign-on profile; if the profile is absent, the number is 0 and no Id can pass the authorization check ("You are not authorised..."). | US-001, US-002 |
| Payroll data files not defined in staging | SFRUAL (user access), SFCMST (franchise master) and SFLPRD (monthly payroll data) definitions are not staged; only the fields the program uses can be attested. | US-002, US-006 |
| Data-existence check ignores the teacher filter | The "payroll/royalty records not found" check tests only month + Id range; a single-teacher run is not pre-checked for that teacher's records. | US-004, US-006 |
| Message 09 typo | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." repeats Id To (should read Id From); the check logic itself is correct. Reported as-is. | US-002 |
| Option 8228 undocumented | The job queue for the payroll job comes from system option 8228; the option's description is not staged. | US-007 |

---

## Considerations for Modernisation

1. **Recover or rebuild SFC704JQ** (the batch payroll listing generator,
   including the PDF/e-mail path of the Additional Feature flag) so the
   end-to-end behaviour is known.
2. **Enforce the full range authorization** (every Id in the range against
   the user's authorized list, or pass the authorized Id list to the job)
   and **pass the user identity to the batch job** for server-side scoping
   and audit.
3. **Replace the shared date utilities** (DAT508, DAT507, SGM525, DAT506)
   and the SGM670 e-mail check with native platform services.
4. **Fix message 09 text** and stage the SFRUAL, SFCMST and SFLPRD file
   definitions.
5. **Pre-check the teacher filter** when a Teacher# is entered, or remove
   the assumption that the generic existence check covers it.

---

*Document standard: Business View v2 | Source session: December 2026*
*DDS screen references confirmed from local read of 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703FM.DSPF*

## 9A. Embedded ERD (Business View)

The complete standalone ERD document (SFC703-ERD.md) is embedded verbatim
below.

# Licensee/Satellite Tch Payroll Lst

## Entity Relationship Diagram (Business View)

> **Module:** Licensee/Satellite Tch Payroll Lst (SFC703CL / SFC703)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC (as applicable)
> **Physical Files:** MENUPRF, MENUCTL, STCMSX, OPTIONS (read via MENU16),
> SFRUAL, SFCMST, SFLPRD; SFC703FM (display file, not an entity)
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
| USER | MENUPRF (profile table) | MENPRF (user profile, 10) | The signed-in job profile resolved to the internal user number (MENUSR) that drives the pre-fill and the Id authorization checks |
| LICENSEE_MASTER | SFCMST (definition not staged) | Unable to determine from source code (chained with a 3-digit Id) | Licensee/Satellite (franchise) master: existence check and 40-character description (SFFRDS) for Id From / Id To |
| LICENSEE_USER_ACCESS | SFRUAL (definition not staged) | Internal user number + Licensee/Satellite Id (per the program's key lists) | The Ids the user is authorized for: pre-fill (first/last) and endpoint authorization |
| TEACHER | STCMSX | STCNUM (teacher number, 5 0) | Teacher master extension: validates the optional Teacher# and displays the alias name |
| PAYROLL_MONTHLY_DATA | SFLPRD (definition not staged) | Month (YYYYMM) + Licensee/Satellite Id (per the program's key list) | Monthly licensee/satellite payroll-royalty records: existence check for month + Id range |
| MENU_CONTROL | MENUCTL | Unable to determine from source code | Control record read once at start; the two same-named control lines fill the screen control lines |
| SYSTEM_OPTION | OPTIONS | Option number | Option 8228 names the print job queue for the payroll job |
| REPORT_JOB_REQUEST | (no physical file -- parameter set handed to the batch job) | n/a | The accepted selection: Id From, Id To, month, Teacher#, PDF-e-mail flag, job queue |

Note: this module writes no data file. All seven physical files it reads are
inputs. The only "record" it creates is the parameter set
(REPORT_JOB_REQUEST) handed to the batch job SFC704JQ.

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    USER ||--o{ LICENSEE_USER_ACCESS : "internal user number keys the authorized rows"
    LICENSEE_MASTER ||--o{ LICENSEE_USER_ACCESS : "authorized Licensee Id per user row"
    USER ||--o{ REPORT_JOB_REQUEST : "submits one request per accept"
    LICENSEE_MASTER ||--o{ REPORT_JOB_REQUEST : "Id From and Id To endpoints of the range"
    TEACHER ||--o{ REPORT_JOB_REQUEST : "optional single-teacher narrowing"
    REPORT_JOB_REQUEST ||--o{ PAYROLL_MONTHLY_DATA : "month and Id range scope the checked records"
    SYSTEM_OPTION ||--o| REPORT_JOB_REQUEST : "option 8228 names the target job queue"
    USER ||--o| MENU_CONTROL : "menu control record chained at entry"

    USER {
        string USER_PROFILE_PK "MENPRF, char 10"
        numeric INTERNAL_USER_NO "MENUSR, 5 0"
    }

    LICENSEE_MASTER {
        numeric LICENSEE_ID_PK "3 0, key field name not staged"
        string DESCRIPTION "SFFRDS, char 40"
    }

    LICENSEE_USER_ACCESS {
        numeric USER_NO "key component"
        numeric LICENSEE_ID "SFULID, 3 0"
    }

    TEACHER {
        numeric TEACHER_NO_PK "STCNUM, 5 0"
        string ALIAS_NAME "STASNM, char 44"
        string CITIZENSHIP "STCITZ, char 1"
    }

    PAYROLL_MONTHLY_DATA {
        numeric PAYROLL_MONTH "YYYYMM, first key component"
        numeric LICENSEE_ID "SFLLID, in-range component"
    }

    MENU_CONTROL {
        string CONTROL_LINE_1 "CTLCTR, char 40"
        string CONTROL_LINE_2 "CTLSCR, char 78"
    }

    SYSTEM_OPTION {
        numeric OPTION_NO_PK "CTLQS number, 4 0"
        string ALPHA_VALUE "CTLQAL, char 10"
    }

    REPORT_JOB_REQUEST {
        string ID_FROM "char 3"
        string ID_TO "char 3"
        string PAYROLL_MONTH "char 6 yyyymm"
        string TEACHER_NO "char 5"
        string PDF_EMAIL_FLAG "char 1, X or blank"
        string JOB_QUEUE "char 10"
    }
```

The entity definitions of SFCMST, SFRUAL and SFLPRD show only the fields and
key components the staged program references: their full layouts are not
staged (see section 6).

## 3. Entity Definitions

### 3.1 USER (MENUPRF -- user profile table)

The signed-in AS/400 job profile, resolved at screen start to the internal
user number used for the licensee access checks. The entry access check
(SGM580: user group 'SCH', minimum access level 1, program name 'SFC703')
gates the run in the controller before the screen opens; the screen itself
re-resolves the user through this table. Available (CTLSRC); file definition
staged (MENUPRF.pf in _SUBPROGRAMS).

| Field | Type | Business meaning |
|---|---|---|
| USER_PROFILE (MENPRF) | char 10 (key) | AS/400 user profile |
| INTERNAL_USER_NO (MENUSR) | numeric 5 0 | Internal user number (0 when the profile is absent from the table) |
| (other fields: MENDEF, MENJBD, MENPRQ, MENUJQ, MENCMP) | as staged | Default menu / job description / outq / jobq / GL company -- present in the staged definition but not referenced by this module |

### 3.2 LICENSEE_MASTER (SFCMST -- Licensee/Satellite franchise master)

One row per Licensee/Satellite (franchise) Id. Chained with the entered
3-digit Id; the 40-character description SFFRDS is displayed beside Id From
and Id To. File definition Not found (not staged); behaviour documented from
the program's references only.

| Field | Type | Business meaning |
|---|---|---|
| LICENSEE_ID | numeric 3 0 (key; name Unable to determine from source code) | Licensee/Satellite Id |
| SFFRDS | char 40 | Franchise description |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.3 LICENSEE_USER_ACCESS (SFRUAL -- licensee user access list)

Rows pairing an internal user number with one authorized Licensee/Satellite
Id (the program's key lists are user number + Id). Scanned at start to
pre-fill Id From (first row) and Id To (last row); chained to authorize each
entered endpoint. File definition Not found (not staged).

| Field | Type | Business meaning |
|---|---|---|
| USER_NO (key component) | numeric | Internal user number (from MENUPRF) |
| SFULID | numeric 3 0 | Authorized Licensee/Satellite Id |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.4 TEACHER (STCMSX -- teacher master extension file)

Teacher master extension: validates the optional Teacher# and supplies the
alias name shown beside the field (44-character name displayed in a
40-character screen area). Definition staged (STCMSX.pf in the SST930 module
folder).

| Field | Type | Business meaning |
|---|---|---|
| STCNUM | numeric 5 0 (key) | Teacher number |
| STASNM | char 44 | Teacher alias name |
| STCITZ | char 1 | Citizenship (not referenced by this module) |

### 3.5 PAYROLL_MONTHLY_DATA (SFLPRD -- licensee/satellite payroll data)

Monthly Licensee/Satellite payroll/royalty records. The program's key list
positions on (month, Id From) and reads on, so the key starts with the
payroll month followed by the Licensee/Satellite Id; a record's Id field
SFLLID is compared against Id To while scanning. Which program populates
this file is outside this module's source: Unable to determine from source
code. File definition Not found (not staged).

| Field | Type | Business meaning |
|---|---|---|
| PAYROLL_MONTH | numeric 6 0 (first key component) | Payroll month YYYYMM |
| SFLLID | numeric 3 0 | Licensee/Satellite Id on the payroll record |
| (other fields) | Unable to determine from source code | Definition not staged |

### 3.6 MENU_CONTROL (MENUCTL)

Menu control file. Read once at program start (open, chain key 1, close);
the file's two same-named control lines (CTLCTR 40A, CTLSCR 78A) are merged
with the same-named display-file fields and fill the two screen control
lines. Available (CTLSRC); file definition staged (MENUCTL.pf in
_SUBPROGRAMS).

### 3.7 SYSTEM_OPTION (OPTIONS)

System options table, read via the shared option-lookup program MENU16
(staged in the SST930 module folder; the staged definition's parameter names
match the OPTIONS fields). Option 8228's alpha value (CTLQAL, "Alpha Value"
column heading) is stored into the controller's 10-character job-queue
variable. Available (CTLSRC); file definition staged (OPTIONS.pf in
_SUBPROGRAMS).

### 3.8 REPORT_JOB_REQUEST (no physical file -- logical parameter set)

The accepted selection handed from the controller to the batch job SFC704JQ.
No record is written to any file; the values travel as the five character
job parameters. The user's identity is not part of the request.

| Field | Type | Business meaning |
|---|---|---|
| ID_FROM | char 3 | Licensee/Satellite Id From (numeric-to-character conversion in the controller) |
| ID_TO | char 3 | Licensee/Satellite Id To |
| PAYROLL_MONTH | char 6 | The payroll month as entered (yyyymm) |
| TEACHER_NO | char 5 | Teacher# (0 = all teachers) |
| PDF_EMAIL_FLAG | char 1 | Additional Feature: report as PDF e-mail attachment (X or blank) |
| JOB_QUEUE | char 10 | Target print job queue name (from option 8228) |

## 4. Relationship Descriptions

| Relationship | Type | Description |
|---|---|---|
| USER -- LICENSEE_USER_ACCESS | One-to-many | Every authorized Licensee/Satellite Id of the user is one row keyed by the internal user number; the start-up scan reads them all |
| LICENSEE_MASTER -- LICENSEE_USER_ACCESS | One-to-many | Each access row points at one franchise Id in the master; the same master validates both entered endpoints and supplies their descriptions |
| USER -- REPORT_JOB_REQUEST | One-to-many | Each Accept creates one report job request; the request carries no user identity beyond the act of submission |
| LICENSEE_MASTER -- REPORT_JOB_REQUEST | One-to-many | The accepted Id From / Id To endpoints define the franchise range the payroll job reports on |
| TEACHER -- REPORT_JOB_REQUEST | Zero-or-one to many | An accepted Teacher# narrows the request to one teacher; blank/0 means all teachers |
| REPORT_JOB_REQUEST -- PAYROLL_MONTHLY_DATA | One-to-many | Month + Id range must match at least one payroll/royalty record before the request is accepted; the same scope presumably drives the listing (batch job not staged) |
| SYSTEM_OPTION -- REPORT_JOB_REQUEST | One-to-many | Option 8228 (one configured row) names the job queue onto which every request is submitted |
| USER -- MENU_CONTROL | One-to-one (at entry) | The menu control record is read once when the screen starts; its two same-named control lines populate the screen control lines |

## 5. Key Design Notes

1. **Pure request-and-submit module.** This module writes no data file at
   all: all seven physical files are read-only inputs. The only "record" is
   the five-parameter set handed to the batch job (plus the job queue
   resolution). There is no scheduling: the SBMJOB has no SCDDATE/SCDTIME.
2. **Two independent identity lookups.** The controller authenticates via
   SGM580 and receives an internal user number, but never uses it; the
   screen independently re-resolves the job profile through MENUPRF. The
   batch job receives neither.
3. **Endpoint-only range authorization.** LICENSEE_USER_ACCESS rows authorize
   the two typed endpoints only; franchises between the endpoints are not
   individually checked on screen, and the job carries no user identity --
   server-side scoping, if any, would be inside the non-staged SFC704JQ.
4. **Existence gate on live payroll data.** The accept path proves month +
   range against SFLPRD before submitting, so a run is never queued for an
   empty month -- but the check ignores the Teacher# narrowing.
5. **No foreign-key enforcement anywhere.** All lookups (profile, access
   rows, franchise master, teacher master, options) are application-level
   reads; the payroll data relationship is implicit through the shared month
   and franchise Id conventions.

## 6. Known Gaps and Migration Notes

- **SFC704JQ is not staged.** The physical payroll files the listing reads,
  the layout of the report, and any further scoping of the run cannot be
  documented; the downstream half of the REPORT_JOB_REQUEST relationship is
  Unable to determine from source code.
- **SFCMST, SFRUAL and SFLPRD definitions are not staged.** Their diagrams
  show only the fields and key components the staged program references
  (SFFRDS; user number + SFULID; month + SFLLID); all other attributes are
  Unable to determine from source code.
- **STCMSX, MENUPRF, MENUCTL, OPTIONS definitions are staged** (SST930
  module folder / _SUBPROGRAMS) and match the field names the program uses.
- **SYSEMP (inside SGM670):** the e-mail check chains the employee master
  for the e-mail field; SYSEMP's definition is not staged -- this is a
  dependency of a dependency, noted for completeness.
- **Menu control key:** MENUCTL is chained under the indicator condition 1;
  the file is externally described and the key definition is not part of
  this module's staged source.
- **Migration notes:** on a modern platform this module becomes a thin
  request form (Id range from the user's authorized list, month, optional
  teacher, PDF-e-mail flag) plus an immediate job submission; the shared
  date utilities (DAT508, DAT507, SGM525, DAT506) map to native date/time
  handling, SGM670 to a user-profile e-mail query, and the option-8228
  job-queue lookup to a configuration setting.

## Diagram File Index

| Figure | File | Source location |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | mermaid erDiagram block in section 2 of this document |

No rendered images are produced for this module (markdown-only build).

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial build from staged source (01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst); Business View v2 standard |

## 10. Validation Rules

All validations run in the interactive program on every screen pass (plain
Enter as well as Cmd 07 -- observation O8); a failure loads the message
into the error line (row 20), sets the affected field lock indicator
(reverse video + protected per the display file), and re-displays the
screen. The field indicators (21 payroll month, 22 Additional Feature flag,
23 Id From, 24 Id To, 25 Teacher#) are cleared before each processing pass
(MOVEA '000000' *IN,21 resets indicators 21-26 after every EXFMT).

| # | Field / condition | Check | Screen message (verbatim) | Field lock (indicator) |
|---|---|---|---|---|
| V1 | Id From blank (zero) | Zero test | "Licensee/Satellite Id From must be entered." (ERR 05) | Id From (23) |
| V2 | Id From authorized for this user | Key list KUAL1 (user number + Id From) CHAIN SFRUAL | "You are not authorised to access this Id.Pls check." (ERR 08) | Id From (23) |
| V3 | Id From exists in franchise master | CHAIN SFCMST | "Licensee/Satellite Id not valid Id." (ERR 07) | Id From (23) |
| V4 | Id To blank (zero) | Zero test | "Licensee/Satellite Id To must be entered." (ERR 06) | Id To (24) |
| V5 | Id To authorized for this user | Key list KUAL2 (user number + Id To) CHAIN SFRUAL | "You are not authorised to access this Id.Pls check." (ERR 08) | Id To (24) |
| V6 | Id To exists in franchise master | CHAIN SFCMST | "Licensee/Satellite Id not valid Id." (ERR 07) | Id To (24) |
| V7 | Id To not lower than Id From | IFLT compare | "Licensee/Satellite Id To must >= Licensee/Satellite Id To." (ERR 09; verbatim, source typo -- the second "Id To" should read "Id From") | Id From and Id To (23, 24) |
| V8 | Payroll month blank (zero) | Zero test | "Printing Year / Month must not be blank !" (ERR 03) | Payroll month (21) |
| V9 | Month forms a real calendar month | First-of-month date built, DAT507 to DMY, checked by SGM525 | "Year/Month must be in YYYYMM format." (ERR 02) | Payroll month (21) |
| V10 | Month year within allowed range | DAT506 on the derived month date | Utility message written into the error line: "Year MUST be within      and     ." (the from/to years from the shared year-range option file are embedded in the 34-character text) | Payroll month (21) |
| V11 | Month not in the future | PYYMM greater than current YYYYMM (CURYM) | "Payroll YYYYMM not allow for future month !" as shown: "Payroll YYYYMM not allow for future month !" (ERR 01) | Payroll month (21) |
| V12 | Teacher# exists when entered | CHAIN STCMSX (indicator 91) | "Teacher# is not valid." (ERR 11) | Teacher# (25) |
| V13 | Additional Feature flag blank or X | Character test | "Please select by 'X' only." (ERR 04) | Additional Feature flag (22) |
| V14 | Payroll data exists for the selection | SETLL month + Id From on SFLPRD, READE scan of the month until SFLLID passes Id To; no qualifying record | "Payroll/Royalty records not found, please check !" (ERR 10) | Payroll month (21) |

All eleven ERR message-table entries (01-11) are used by active code; the
E-spec reserves 15 slots, so items 12-15 are blank and unreferenced. The DSC
table has a single entry (01, "Blank for all"), shown as the Teacher#
description when no teacher is specified. The payroll-data check (V14)
ignores the Teacher# narrowing (observation O9). When the Additional
Feature block is not displayed (user without an e-mail address), the flag
stays blank and passes V13.

## 11. Business Objects

| Business object | Representation |
|---|---|
| User | Job user id (SDS QUSER, system); internal user number INUSR# resolved by chaining MENUPRF (0 when the profile is absent); the SGM580 internal number returned to the CLP is never used (observation O2) |
| Authorized franchise list | SFRUAL rows keyed by user number; first/last row pre-fill Id From/Id To; each endpoint re-checked by CHAIN |
| Licensee/Satellite (franchise) | SFCMST row; 3-digit Id and 40-character description SFFRDS |
| Teacher | STCMSX row (teacher number 5 0, alias name STASNM 44); optional single-teacher narrowing |
| Payroll month | PYYMM (numeric 6 0, yyyymm as entered); current month CURYM derived from the system date |
| Payroll/royalty record | SFLPRD row for a month with franchise Id SFLLID; read only to prove existence for month + range |
| Additional Feature request | ADD1 (char 1, X or blank): report as PDF via e-mail attachment; displayed only when SGM670 reports an e-mail address |
| Run outcome | Command key KA = cancel, KG = accept |
| Report job | Job SFC704JQ running SFC704JQ on the option-8228 job queue, with Id From/Id To (char 3 each), month (char 6), Teacher# (char 5) and flag (char 1) as parameters; no user identity |
| Menu control record | MENUCTL record read at start; same-named CTLCTR/CTLSCR fields fill the screen control lines (observation O1) |
| System option 8228 | OPTIONS row read via MENU16; value stored into the 10-char job-queue variable |

## 12. Database Analysis

This module reads seven physical files plus its display file; no file is
written or updated.

### 12.1 SFC703FM (display file)

Workstation display file (F-spec CF E WORKSTN), one record format SCRN1.
The F-spec also declares the PRINT attribute, which no output operation in
the staged selection program references (observation O5).

### 12.2 MENUCTL (menu control file)

Input file, externally described (UC). OPEN, CHAIN (indicator condition 1,
failure indicator 99 not tested), CLOSE at program start (observation O1).
The file's same-named CTLCTR (40A) and CTLSCR (78A) fields are what fill the
two screen control lines. Available (CTLSRC); file definition staged
(MENUCTL.pf in _SUBPROGRAMS).

### 12.3 MENUPRF (user profile table)

CHAIN with the SDS user profile (offsets 254-263); failure indicator 99
handled (user number 0), found -> MENUSR into INUSR#. Drives the pre-fill
scan and both authorization checks. Also used inside SGM670. Available
(CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS).

### 12.4 SFRUAL (licensee user access list)

Read-only. Startup SETLL/READE scan by user number to pre-fill the first
and last authorized Id; validation CHAINs on key lists KUAL1/KUAL2 (user
number + Id). Only the field SFULID (the authorized franchise Id) is named
in the program. File definition Not found (not staged); key structure
inferred from the program's key lists.

### 12.5 SFCMST (Licensee/Satellite franchise master)

CHAIN four times with the 3-digit Id (two startup description lookups, two
validation checks); only the description field SFFRDS (40A) is named.
Exists-check for both endpoints. File definition Not found (not staged).

### 12.6 STCMSX (teacher master extension file)

CHAIN with the entered Teacher# (failure indicator 91); STASNM (alias name,
44A -- displayed in a 40-character field, truncated on long names) fills
WTCHT. Definition staged (STCMSX.pf in the SST930 module folder): STCNUM
(key), STASNM, STCITZ.

### 12.7 SFLPRD (licensee/satellite payroll data)

Read-only existence gate. SETLL on key list KLPRD (month + Id From); READE
loop with search argument PYYMM keeps reading the month; SFLLID > Id To
ends the scan. The key therefore begins month, then franchise Id. Which
program populates this file is outside this module's source: Unable to
determine from source code. File definition Not found (not staged).

### 12.8 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

The full entity relationship diagram and entity definitions are in section
9A (Embedded ERD), which is the complete standalone ERD embedded verbatim.

## 13. Data Flow

```
Menu
  |
  v
SFC703CL
  |  RTVUSRPRF -> &ASUSR (user id)
  |  SGM580 ('SCH', &ASUSR, 1, 'SFC703', ...) -> &INNBR (unused), &CANCOD
  |  &CANCOD <> 'OK' -> end (no screen, no job)
  |
  |  CALL SFC703 (&FIDFR, &FIDTO, &PYYMM, &TCH#, &ADDFLG, &KEY1)
  v
SFC703 (screen loop)
  |  reads:  SFC703FM (display), MENUPRF (user number), MENUCTL (chain at
  |          start - O1), SFRUAL (pre-fill scan + endpoint checks),
  |          SFCMST (descriptions + existence), STCMSX (teacher existence),
  |          SFLPRD (payroll data existence)
  |  writes: (none)
  |  calls:  DAT508, TIME, DAT507 (startup)
  |          SGM670 (email check -> Additional Feature display)
  |          SGM525, DAT507, DAT506 (month checks)
  |  returns: &KEY1 = KA (cancel) / KG (accept), &FIDFR, &FIDTO, &PYYMM,
  |           &TCH#, &ADDFLG
  |
  v
SFC703CL (continued)
  |  &KEY1 = 'KA' -> end (no job, no cleanup)
  |  MENU16 option 8228 -> job queue name (&JOBQ)
  |  character conversion of &PYYMM, &FIDFR, &FIDTO, &TCH#
  |  SBMJOB CMD(CALL PGM(SFC704JQ)
  |           PARM(&FIDFRC &FIDTOC &PYYMMC &TCH#C &ADDFLG))
  |         JOB(SFC704JQ) JOBQ(&JOBQ)      [always immediate]
  |  MSGJOBQ ('SFC704JQ')
  |  end
  v
SFC704JQ (batch, not staged) -> spooled licensee/satellite teacher payroll
  listing; PDF e-mail attachment when the flag is X (behaviour Unable to
  determine from source code)
```

## 14. User Interface Analysis

Screen SFC703FM (24 x 80, DSPSIZ 24 80 *DS3, CHGINPDFT CS, file-level PRINT
attribute unused; control functions CF01/CF07 only). Green-screen title:
'Licensee/Satellite Teacher Payroll List'.

Layout:

| Row | Content |
|---|---|
| 1 | 'SFC703' label (col 2), control-centre display field (CTLCTR, 40A, reverse video, col 18), "Date.:" (col 63) and the system date with century (SCDATE, col 70, underlined yellow, dd/mm/yyyy edit word) |
| 2 | Title " Licensee/Satellite Teacher Payroll List" (reverse video, col 18), "Time.:" (col 63) and the TIME output area (col 70, underlined yellow -- see observation O6) |
| 7 | "Id From.....:" (col 18)  Id From (3-digit numeric, Z edit, col 32)  franchise description (WFRDSC, 40A, col 36) |
| 9 | "Id To.......:" (col 18)  Id To (3-digit numeric, Z edit, col 32)  franchise description (WTODSC, 40A, col 36) |
| 11 | "Teacher Payroll YYYYMM.:" (col 18)  payroll month (6-digit numeric, Z edit, col 43) |
| 13 | "Teacher#....:" (col 18)  Teacher# (5-digit numeric, Z edit, col 32)  teacher alias / "Blank for all" hint (WTCHT, 40A, col 39) |
| 15 | "Additional Feature:" (col 18, pink underlined; displayed only when indicator 18 is on, i.e. the user has an e-mail address) |
| 17 | Additional Feature option box (ADD1, 1 char, col 18) + "To receive report in PDF format through E-mail attachment" (col 20; both on indicator 18) |
| 20 | Error message line (ERROR, 60A, high intensity red) |
| 21 | Second control line (CTLSCR, 78A) |
| 22 | "Cmd 01 = Return" (col 2, white) / "Cmd 07 = Accept Print" (col 59, red) |

Fields and indicators:

| Field | Type | Mode | Highlight / lock indicator(s) |
|---|---|---|---|
| Id From (WFIDFR) | 3Y 0 | Input | 23 (reverse video + protected) |
| Id To (WFIDTO) | 3Y 0 | Input | 24 (reverse video + protected) |
| Payroll month (PYYMM) | 6Y 0 | Input | 21 (reverse video + protected) |
| Teacher# (WTCHN) | 5Y 0 | Input | 25 (reverse video + protected) |
| Additional Feature (ADD1) | 1A | Input | displayed on 18; 22 (reverse video + protected); N18 protected/blue attributes are redundant (observation O7) |
| Descriptions (WFRDSC, WTODSC, WTCHT) | 40A | Output | rows 7, 9, 13 |
| System date (SCDATE) | 8Y 0 | Output | row 1, underlined yellow |
| TIME area | (DDS output field) | Output | row 2 (observation O6) |
| Error line (ERROR) | 60A | Output | row 20, high intensity red |
| Control lines (CTLCTR, CTLSCR) | 40A / 78A | Output | reverse video / white; populated by the MENUCTL chain (observation O1) |

Key map:

| Key indicator | On-screen command | Program effect |
|---|---|---|
| KA | Cmd 01 Return | Cancel (command key KA) |
| KG | Cmd 07 Accept Print | Validate; on success command key KG |

No other control function is defined in the display file.

## 15. Reports

| Item | Value |
|---|---|
| Report job name | SFC704JQ |
| Report program | SFC704JQ (source not staged) |
| Job queue | From system option 8228 (MENU16 lookup; the staged MENU16 returns the OPTIONS field CTLQAL, column heading "Alpha Value") |
| Timing | Always immediate (the SBMJOB carries no SCDDATE/SCDTIME; this module offers no scheduling) |
| Input parameters | Id From (char 3), Id To (char 3), payroll month (char 6, yyyymm), Teacher# (char 5), Additional Feature flag (char 1, X or blank) |
| User identity | None passed to the job (observation O2) |
| Report scope (as requested) | Licensee/Satellite Id range Id From - Id To, payroll month, all teachers or one Teacher# |
| Delivery | Spool on the option-8228 queue; when the flag is X, "report in PDF format through E-mail attachment" per the screen text -- execution inside the job: Unable to determine from source code |
| Spool files / layout | Unable to determine from source code (SFC704JQ not staged) |

## 16. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| Menu (invokes SFC703CL) | Inbound | Entry point |

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Direction | Purpose |
|---|---|---|---|
| SGM580 | SFC703CL | Outbound call | Program access check (type 'SCH', minimum level 1, program 'SFC703') |
| SFC703 | SFC703CL | Outbound call | The interactive selection program |
| MENU16 | SFC703CL | Outbound call | Option 8228 lookup (job queue name) |
| SFC704JQ | SFC703CL (SBMJOB) | Outbound command | Submits the batch payroll listing job (always immediate) |
| MSGJOBQ | SFC703CL | Outbound call | User notification that job SFC704JQ was submitted |
| DAT508 | SFC703 | Outbound call | Screen date with century (DDMMYYYY) |
| DAT507 | SFC703 (x2) | Outbound call | Date format conversion (DMY to YMD at startup; YMD to DMY in the month check) |
| SGM670 | SFC703 | Outbound call | E-mail address check for the signed-in user (drives the Additional Feature display) |
| SGM525 | SFC703 | Outbound call | Calendar date validity (derived first-of-month date) |
| DAT506 | SFC703 | Outbound call | Year-range check (supplies its own message text into the error line) |

### 16.2 Display Files

| Display file | Used by | Purpose |
|---|---|---|
| SFC703FM | SFC703 | The single selection screen (SCRN1); declares an unused PRINT attribute (observation O5) |

No printer files are referenced by any staged member of this module (the
listing spool is produced by the non-staged SFC704JQ).

## 17. Error Handling

- Screen-level: all user-entry errors are handled in the validation loop
  (section 10): message on the error line (row 20), affected field(s)
  locked, re-display. No message is spooled or logged by the interactive
  program.
- MENUPRF chain failure (indicator 99): handled -- the internal user number
  becomes 0; such a user then fails every Id authorization check
  (observation O4).
- MENUCTL chain failure (indicator 99): no explicit handling in the active
  code; the program continues. Effect Unable to determine from source code
  (observation O1).
- DAT506 failures replace the error line with the utility's own message
  text before the lock and re-display.
- Job submission: the CLP does not test SBMJOB completion status; the
  MSGJOBQ call informs the user. (MSGJOBQ is a CTLSRC utility; behaviour
  Unable to determine from source code beyond the call.)
- Cancel path: nothing to clean up (no working files, no overrides, no
  scratch data). Accept path: likewise no cleanup.
- No error recovery or retry logic exists in the staged source.

## 18. Security

- CL wrapper: authorization is performed up front via SGM580 with
  PARM('SCH', user id, minimum level 1, 'SFC703', ...) -- the program name
  passed matches this module's interactive program name exactly (no
  cross-naming variation, and not the GETUSR/USRGRP=EDU pattern used by the
  SGM672CL/IU family). On a cancel code other than 'OK' the wrapper ends
  silently (no message, no screen, no job). This is the only program-access
  gate in the module.
- In-program: the Id From and Id To endpoints are checked against the
  user's authorized franchise list (SFRUAL keyed by the internal user
  number resolved from MENUPRF). Only the two endpoints are checked;
  franchises lying between them are not individually authorization-checked
  on the screen (observation O3). The PDF-by-e-mail option is displayed
  only to users with an e-mail address (SGM670).
- Batch job: the job parameter set carries no user number or profile, so
  any per-user restriction of the listing itself would have to live inside
  SFC704JQ, which is not staged: Unable to determine from source code.
- Data sensitivity: the listing covers Licensee/Satellite teacher payroll
  (salary) data. Flagged as a business risk in the embedded Business Rules
  wiki (section 8, section 9 and section 11) and in the User Stories
  (section 9, Known Gaps).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M["Menu"] --> CL["SFC703CL (CL entry)"]
    CL --> S1["RTVUSRPRF (current user id)"]
    CL --> S2["SGM580 (access check: SCH, level 1, SFC703)"]
    CL --> R["SFC703 (interactive RPG)"]
    R --> R1["MENUPRF chain by job user; OPEN / CHAIN / CLOSE MENUCTL (O1)"]
    R --> R2["INIT: DAT508, TIME, DAT507"]
    R --> R3["SGM670 (email check drives Additional Feature display)"]
    R --> R4["SFRUAL pre-fill scan; SFCMST description lookups"]
    R --> R5["VALIDATE: SFRUAL, SFCMST, SGM525, DAT507, DAT506, STCMSX, SFLPRD scan"]
    CL --> S3["MENU16 (option 8228 to job queue)"]
    CL --> S4["SBMJOB: SFC704JQ (job SFC704JQ, always immediate)"]
    CL --> S5["MSGJOBQ (user notification)"]
```

Hierarchy table:

| Level | Program | Called by | Purpose |
|---|---|---|---|
| 0 | SFC703CL | Menu | Entry / orchestration |
| 1 | SGM580 | SFC703CL | Access check |
| 1 | SFC703 | SFC703CL | Selection screen |
| 1 | MENU16 | SFC703CL | Option 8228 lookup |
| 1 | SFC704JQ | SFC703CL (SBMJOB, job) | Batch payroll listing (not staged) |
| 1 | MSGJOBQ | SFC703CL | Job-queued notification |
| 2 | DAT508 | SFC703 | Screen date with century |
| 2 | DAT507 (x2) | SFC703 | Date format conversion |
| 2 | SGM670 | SFC703 | E-mail address check |
| 2 | SGM525 | SFC703 | Calendar date validity |
| 2 | DAT506 | SFC703 | Year-range check |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M["Menu (invocation)"] --> CL["SFC703CL (CL wrapper)"]
    CL --> R["SFC703 (interactive RPG)"]
    CL --> U1["SGM580 (access check)"]
    CL --> U2["MENU16 (option 8228)"]
    CL --> U3["MSGJOBQ (notification)"]
    CL --> J["SBMJOB: SFC704JQ (batch payroll listing, not staged)"]
    R --> F1["SFC703FM (display screen)"]
    R --> F2["MENUCTL (control record)"]
    R --> F3["MENUPRF (internal user number)"]
    R --> F4["SFRUAL (authorized franchise ids)"]
    R --> F5["SFCMST (franchise master)"]
    R --> F6["STCMSX (teacher master extension)"]
    R --> F7["SFLPRD (payroll data existence)"]
    R --> U4["Date utilities: DAT508, DAT507, SGM525, DAT506"]
    R --> U5["SGM670 (email check)"]
```

## 21. Logical Architecture

- Presentation: one OPM display screen (SFC703FM) with two key commands
  (Cmd 01 Return, Cmd 07 Accept Print) and an e-mail-gated conditional
  block.
- Application logic: a validated screen loop (SFC703) that resolves the
  user's franchise authorization, converts user input into a normalized
  report request (Id range, month, teacher, flag, outcome key), and refuses
  the request when no payroll data exists for it.
- Orchestration: the CL wrapper owns the access gate (SGM580), job queue
  resolution (option 8228 via MENU16), immediate job submission, and the
  user notification (MSGJOBQ).
- Batch: the payroll listing is produced asynchronously by SFC704JQ in job
  SFC704JQ (not staged).
- Lookup services: shared date utilities provide the screen header date and
  all date validation; SGM670 provides the e-mail check; MENUPRF/MENUCTL
  provide the user number and screen control lines.

## 22. Diagram Index

| # | Diagram | Location |
|---|---|---|
| 1 | Process flow (mermaid flowchart TD) | Section 5.2 (also embedded Business Rules wiki section 5) |
| 2 | Component dependency diagram (mermaid flowchart TD) | Section 20 |
| 3 | Program call hierarchy (mermaid flowchart TD) | Section 19 |
| 4 | Entity relationship diagram (mermaid erDiagram) | Section 9A (embedded ERD) and Section 12.8 |
| 5 | Data flow | Section 13 (ASCII) |

No rendered images (markdown-only build).

## 23. Technical Observations

Recorded from the staged source; business intent for items the source does
not explain is marked accordingly.

### 23.1 Code Complexity

- The interactive program is a single linear screen loop (302 staged lines,
  71 of them full-line comments with '*' in column 7, 0 with '-') containing
  the startup resolution/prefill block, one long validation chain, the
  SFLPRD existence scan and two exit keys. No subroutines. Complexity is
  moderate (more files and checks than the sibling listing modules, but all
  logic is in one loop).
- The CL wrapper is the standard SFC/SPM listing-module pattern (SGM580
  gate, MENU16 option 8228, SBMJOB, MSGJOBQ) without any scheduling branch
  and without passing the user number.

### 23.2 Notable Patterns

- O1 (MENUCTL chain populates the screen control lines): the menu-control
  file is OPENed, CHAINed under the indicator condition 1 with failure
  indicator 99 (not tested), and CLOSEd at start. The staged file definition
  (MENUCTL.pf) carries fields CTLCTR (40A) and CTLSCR (78A); the display
  file defines output fields with the same names and sizes (CTLCTR row 1,
  CTLSCR row 21). In OPM, same-named fields of program files are merged into
  one program field, so this chain is what fills the two screen control
  lines; no other field of the chained record is referenced.
- O2 (SGM580 user number unused; job has no identity): the CLP receives the
  internal user number in &INNBR from SGM580 but never references it again;
  unlike sibling listing modules it is not even passed to the interactive
  program. The RPG independently re-resolves the job profile through MENUPRF
  (INUSR#), and the batch job receives neither number nor profile -- any
  server-side scoping inside SFC704JQ is Unable to determine from source
  code.
- O3 (endpoint-only range authorization): SFRUAL authorizes exactly the two
  typed endpoints (KUAL1/KUAL2 chains). A user authorized for Id 101 and Id
  901 can submit the range 101-901 and every franchise between the endpoints
  passes the screen. Combined with O2, the staged source contains no check
  that limits the listing to the user's authorized franchises beyond the
  endpoints.
- O4 (user number 0 dead end): when the job profile is absent from MENUPRF,
  INUSR# = 0; a pre-fill finds no SFRUAL rows and every entered Id fails the
  authorization chain with message 08. Such a user can never accept a run.
- O5 (unused PRINT attribute): the display file F-spec declares PRINT, but
  no output operation in the staged selection program writes to it (the
  O-spec area holds only the DSC/ERR table entries); actual listings are
  produced by the batch program SFC704JQ.
- O6 (TIME display field not written by the program): the DDS defines the
  output field TIME (row 2 col 70, underlined yellow) next to the "Time.:"
  label; the program computes the system time into its own field TTIME (TIME
  opcode) but never references a field named TIME, and the DDS field has no
  ERPDT/RTVVAL initialization. What actually appears in that screen position
  is Unable to determine from source code (name mismatch; the intent is
  plainly to show the clock time).
- O7 (redundant protected attributes on ADD1): the Additional Feature box is
  displayed only under indicator 18, yet the DDS also applies
  DSPATR(PR)/COLOR(BLU) under N18; when indicator 18 is off the field is not
  displayed at all, so the N18 attributes are unreachable. Reported as found.
- O8 (validation on every Enter): the key test (NKG GOTO START) sits AFTER
  the full validation chain, so every plain Enter runs all checks --
  including the SFRUAL/SFCMST/STCMSX chains and the SFLPRD scan -- and can
  display errors and lock fields without the user touching Cmd 07. Recorded
  as written.
- O9 (existence scan ignores the teacher; legacy check commented out): the
  "Payroll/Royalty records not found" check scans SFLPRD for month + Id
  range only; an entered Teacher# does not narrow it, so a single-teacher
  run is accepted whenever any franchise in the range has payroll data that
  month. The original single-record existence check is commented out at
  lines 258-259 ("PYYMM CHAIN SFLPRD" / "98 DO") and line 271 ("MOVEL
  ERR,5 ERROR") -- note that message item 05 has since been redefined to
  mean "Id From must be entered", so the dead line 271 would today show the
  wrong text.
- O10 (stale comments and header drift): the ENDIF on line 228 carries the
  comment "WFRMTH<>0", a field name not used anywhere in this program; the
  06 Oct 2011 header entry says "Added Class# field" although the screen
  field is labelled Teacher#; and the change-history date stamps mix
  readings (160415 / 050615 / 200516 / 160419 read naturally as YYMMDD, but
  290116 only reads as DDMMYY, and the sequence-area markers 16045 / 16049 /
  29016 in the source match those stamps). Dates reported as found.
- O11 (non-printable staging markers in the sequence area): 38 non-printable
  bytes in the staged RPG (0x9A at column 5 of 36 comment/divider lines and
  0x98 at column 1 of the two active TAG lines -- START on line 125 and END
  on line 282) plus 1 in the staged DSPF (0x9A at column 5 of line 6). All
  sit in the sequence-number/option area (columns 1-5) and mark active or
  header lines, not commented code; they are staging artifacts shown as '?'
  in the Appendix B listings. The specification letter sits in column 6 and
  the comment flag in column 7 throughout, consistent with standard fixed
  format.

### 23.3 Missing Documentation

- SFC704JQ: no staged source; report content, layout, teacher filtering,
  PDF e-mail behaviour, and any scoping of the run are undocumented
  (Unable to determine from source code).
- SFRUAL / SFCMST / SFLPRD: file definitions not staged; only the fields the
  program references (SFULID, SFFRDS, SFLLID and the key structures) can be
  attested.
- Option 8228: description not staged.
- MENUCTL chain key: the file is externally described; the key used for the
  entry chain is not visible in the staged source.
- Files of staged helper programs that are themselves not defined in
  staging: SYSEMP (inside SGM670, the employee e-mail field) and OPTIONX
  (inside DAT506, the year-range option rows 9911/9912). GLCNTL (SGM670)
  and INVDAT (DAT508) definitions are staged.

### 23.4 Commented-out / removed code

Column-7 audit of SFC703.RPG: 0 lines have '-' in column 7; 71 lines have
'*' in column 7 (program header block and inline explanatory comments).
Three of the comment lines are commented-out CODE (the C*** lines noted in
O9): line 258 "PYYMM CHAIN SFLPRD 98", line 259 "98 DO", and line 271
"MOVEL ERR,5 ERROR" -- the superseded single-record existence check that
the active SETLL/READE range scan replaced. They are recorded here so the
change is not mistaken for dead behaviour. The CLP contains only /* */ and
/****/ comment banners (header change note "160415 TAYLH Add ID From and ID
to"); no commented-out CL statements.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC703FM | SFC703 | Selection screen (unused PRINT attribute - O5) | Available (SCSRC) - this module, staged |
| MENUPRF | SFC703 (direct), SGM670 (inside) | Profile to internal user number | Available (CTLSRC); file definition staged (MENUPRF.pf in _SUBPROGRAMS) |
| MENUCTL | SFC703 | Control record read at start (fills screen control lines - O1) | Available (CTLSRC); file definition staged (MENUCTL.pf in _SUBPROGRAMS) |
| SFRUAL | SFC703 | Authorized franchise Ids per user (pre-fill + endpoint authorization) | Not found (file definition not staged; program usage attests user-number key + SFULID) |
| SFCMST | SFC703 | Franchise master (existence + SFFRDS description) | Not found (file definition not staged) |
| STCMSX | SFC703 | Teacher master extension (alias name) | Available; file definition staged (STCMSX.pf in the SST930 module folder) |
| SFLPRD | SFC703 | Monthly payroll/royalty data (existence check) | Not found (file definition not staged) |
| OPTIONS | MENU16 (called by SFC703CL) | Option 8228 = print job queue name | Available (CTLSRC); file definition staged (OPTIONS.pf in _SUBPROGRAMS) |
| SYSEMP | SGM670 (called by SFC703) | Employee master e-mail field (Additional Feature gate) | Not found (file definition not staged; dependency of a staged helper) |
| GLCNTL | SGM670 (called by SFC703) | Control file read inside SGM670 | File definition staged (GLCNTL.pf in _SUBPROGRAMS) |
| OPTIONX | DAT506 (called by SFC703) | Year-range option rows (chains 9911 / 9912) | Not found (file definition not staged; dependency of a staged helper) |
| INVDAT | DAT508 (called by SFC703) | System/inventory date record chained at start inside DAT508 | File definition staged (INVDAT.pf in the SST930 module folder) |

### A.2 Programs

| Program | Used by | Purpose | Availability |
|---|---|---|---|
| SFC703CL | Menu | CL wrapper (auth, job submission) | Available (SCSRC) - this module, staged |
| SFC703 | SFC703CL | Interactive selection program | Available (SCSRC) - this module, staged |
| SGM580 | SFC703CL | Program access check | Available (staged, _SUBPROGRAMS - SAVED) |
| MENU16 | SFC703CL | Option 8228 lookup (job queue) | Available (staged, SST930 module folder - real content) |
| SFC704JQ | SFC703CL (SBMJOB) | Batch licensee/satellite teacher payroll listing job | Not found |
| MSGJOBQ | SFC703CL | User job-queue notification | Available (CTLSRC; staged copy in _SUBPROGRAMS) |
| DAT508 | SFC703 | Screen date with century (DDMMYYYY) | Available (CTLSRC; staged with real content; internally calls DATCHG -- Not found, 3-line placeholder -- and DAT505 -- Available, staged) |
| DAT507 | SFC703 (x2) | Date format conversion | Available (CTLSRC; staged with real content) |
| SGM670 | SFC703 | E-mail address check (Additional Feature display gate) | Available (staged, _SUBPROGRAMS - SAVED; its file SYSEMP is Not found) |
| SGM525 | SFC703 | Calendar date validity check | Available (staged, _SUBPROGRAMS - real content) |
| DAT506 | SFC703 | Year-range check (supplies its own message) | Available (staged, _SUBPROGRAMS - real content; reads OPTIONX, Not found) |

### A.3 Display Files

| File | Used by | Purpose | Availability |
|---|---|---|---|
| SFC703FM | SFC703 | Selection screen (unused PRINT portion - O5) | Available (SCSRC) - this module, staged |

### A.4 Printer Files

None referenced by any staged member of this module. The listing spool is
produced by SFC704JQ, which is not staged: its printer file(s) are
Unable to determine from source code.

### A.5 Summary

- Staged and available: SFC703CL, SFC703, SFC703FM (this module); SGM580,
  MENU16, DAT508, DAT507, SGM670, SGM525, DAT506, DAT505, MENUPRF
  (definition), MENUCTL (definition), OPTIONS (definition), STCMSX
  (definition), GLCNTL (definition), INVDAT (definition); MSGJOBQ (CTLSRC).
- Not found: SFC704JQ (batch payroll listing job); file definitions SFRUAL,
  SFCMST, SFLPRD; helper-internal file definitions SYSEMP and OPTIONX;
  DATCHG (3-line placeholder, called inside the staged DAT508).

Not-found items for this module: **SFC704JQ** (the batch payroll listing
program), the **SFRUAL / SFCMST / SFLPRD** file definitions, **SYSEMP** and
**OPTIONX** (file definitions inside staged helpers), and **DATCHG**
(staged only as a 3-line placeholder; called inside DAT508).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SFC703CL.CLP | 71 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703CL.CLP |
| SFC703.RPG | 302 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703.RPG |
| SFC703FM.DSPF | 76 | 01_SOURCE_FILE\SFC703CL_LicenseeSatellite_Tch_Payroll_Lst\SFC703FM.DSPF |

The full listings follow in B.2 to B.4, reproduced from the staged files.
Sanitization notes: the source files use CRLF line endings (shown here as
plain line breaks); 39 non-printable staging bytes in the sequence-number /
option area (columns 1-5) of the RPG and DSPF (observation O11) are shown
as '?' in the listings. No other byte was altered.

### B.2 SFC703CL.CLP (71 lines)

```
/*===================================================================*/
/* Date    Name    Description                                       */
/* 160415  TAYLH   Add ID From and ID to                             */
/*===================================================================*/
             PGM

             DCL        VAR(&MINLVL) TYPE(*DEC) LEN(1 0) VALUE(1)
             DCL        VAR(&INNBR) TYPE(*DEC) LEN(5) VALUE(0)
             DCL        VAR(&STRNUM) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&SPELVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&ASUSR) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PRGNM) TYPE(*CHAR) LEN(8) VALUE('SFC703')
             DCL        VAR(&USRLVL) TYPE(*DEC) LEN(1 0)
             DCL        VAR(&CANCOD) TYPE(*CHAR) LEN(2)
             DCL        VAR(&KEY1) TYPE(*CHAR) LEN(2)
             DCL        VAR(&PYYMM) TYPE(*DEC) LEN(6 0)
             DCL        VAR(&TCH#)  TYPE(*DEC) LEN(5 0)
             DCL        VAR(&TCH#C)  TYPE(*CHAR) LEN(5)
             DCL        VAR(&JOBQ) TYPE(*CHAR) LEN(10)
             DCL        VAR(&PYYMMC) TYPE(*CHAR) LEN(6)
             DCL        VAR(&ADDFLG) TYPE(*CHAR) LEN(1)

             DCL        VAR(&CTLQS) TYPE(*DEC) LEN(4 0)
             DCL        VAR(&CTLQDS) TYPE(*CHAR) LEN(60)
             DCL        VAR(&CTLQST) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQNV) TYPE(*DEC) LEN(10 3)
             DCL        VAR(&CTLQED) TYPE(*CHAR) LEN(1)
             DCL        VAR(&CTLQAL) TYPE(*CHAR) LEN(10)

             DCL        VAR(&FIDFR) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDFRC) TYPE(*CHAR) LEN(3)
             DCL        VAR(&FIDTO) TYPE(*DEC) LEN(3 0)
             DCL        VAR(&FIDTOC) TYPE(*CHAR) LEN(3)

/*===================================================================*/
/*  Retrieve School User ID                                          */
/*===================================================================*/
             RTVUSRPRF  RTNUSRPRF(&ASUSR)
             CALL       PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR +
                          &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL)
             IF         COND(&CANCOD *NE 'OK') THEN(GOTO CMDLBL(END))
/*                                                                   */
/*===================================================================*/
/*   Call initial program                                            */
/*===================================================================*/

             CALL       PGM(SFC703) PARM(&FIDFR &FIDTO &PYYMM +
                        &TCH# &ADDFLG &KEY1)

             IF         COND(&KEY1 *EQ 'KA') THEN(GOTO CMDLBL(END))
      /*************************************************************/
      /****  Get Option Value to determine the Name of the JOBQ ****/
      /*************************************************************/
             CHGVAR     VAR(&CTLQS) VALUE(8228)

             CALL       PGM(MENU16) PARM(&CTLQS &CTLQDS &CTLQST +
                          &CTLQNV &CTLQED &CTLQAL)

             CHGVAR     VAR(&JOBQ) VALUE(&CTLQAL)

             CHGVAR     VAR(&PYYMMC) VALUE(&PYYMM)
             CHGVAR     VAR(&FIDFRC) VALUE(&FIDFR)
             CHGVAR     VAR(&FIDTOC) VALUE(&FIDTO)
             CHGVAR     VAR(&TCH#C) VALUE(&TCH#)

             SBMJOB     CMD(CALL PGM(SFC704JQ) PARM(&FIDFRC &FIDTOC +
                     &PYYMMC &TCH#C &ADDFLG)) JOB(SFC704JQ) JOBQ(&JOBQ)

             CALL       PGM(MSGJOBQ) PARM('SFC704JQ')

 END:        ENDPGM
```

### B.3 SFC703.RPG (302 lines; non-printable staging bytes shown as ?)

```
    ?H*****************************************************************
    ?H*  PROGRAM NAME  :  SFC703                                      *
    ?H*  DATE WRITTEN  :  12/01/2011                                  *
    ?H*  WRITTEN BY    :  TeeCH                                       *
    ?H*  DESCRIPTION   :  Licensee/Satellite Teacher Payroll Listing  *
    ?H*---------------------------------------------------------------*
    ?H* MODIFIED By  : TeeCH                                          *
    ?H* MODIFIED ON  : 06 Oct 2011                                    *
    ?H* Description  : Added Class# field                             *
    ?H*---------------------------------------------------------------*
    ?H* Date    Name   Description                                    *
    ?H* 160415  TAYLH  Add Franchise Id for Licensee & Satellite      *
    ?H*                Lookup user access licensee id by user#        *
    ?H* 050615  TAYLH  Chg Screen/Rpt Header and id display           *
    ?H* 290116  TAYLH  To check user has email address, if no email   *
    ?H*                address then not allow to download data        *
    ?H* 200516          Add fields in SFLPRD                          *
    ?H* 160419  TAYLH   Add WTCHN in screen, allow to specific Tch#   *
    ?H*---------------------------------------------------------------*
     FSFC703FMCF  E                    WORKSTN
16045FSFCMST  IF  E           K        DISK
  |  FSFRUAL  IF  E           K        DISK
16045FMENUPRF IF  E           K        DISK
     FSTCMSX  IF  E           K        DISK
     FSFLPRD  IF  E           K        DISK
     FMENUCTL IF  E                    DISK                           UC
     C*
    ?F*****************************************************************
    ?F******Calculation Specifications*********************************
    ?F*****************************************************************
16049E                    DSC     1   1 60               Description
     E                    ERR     1  15 60               ERROR MESSAGE
    ?E*******************************************************
     I           SDS
     I*           PROGRAM DATA STRUCTURE
     I                                     *PROGRAM QPROG                 Screen
     I                                     *PARMS   QPARMS                Number
     I                                      244 253 QJOBN                 System
     I                                      254 263 QUSER                 System
    ?I***** Input Specification ***************************************
     I            DS
     I                                        1   60YYMM1
     I                                        1   40INYY1
     I                                        5   60INMM1
    ?I** DATE - YYYYMMDD
     I            DS
     I                                        1   80TEMDAT
     I                                        1   60TEMMM
     I                                        7   80TEMDD
     C*
     I*=====================================================================
     C           *ENTRY    PLIST
16045C                     PARM           WFIDFR  30
16045C                     PARM           WFIDTO  30
     C                     PARM           PYYMM   60
     C                     PARM           WTCHN   50
     C                     PARM           ADD1    1
     C                     PARM           XCMDKY  2
     C*
16045C           KUAL1     KLIST
  |  C                     KFLD           INUSR#
  |  C                     KFLD           WFIDFR
  |  C*
  |  C           KUAL2     KLIST
  |  C                     KFLD           INUSR#
16045C                     KFLD           WFIDTO
  |  C*
  |  C           KLPRD     KLIST
  |  C                     KFLD           PYYMM
16045C                     KFLD           WFIDFR
     C*
     C           QUSER     CHAINMENUPRF              99
     C   99                Z-ADD0         INUSR#
     C  N99                Z-ADDMENUSR    INUSR#  50
     C                     OPEN MENUCTL
     C           1         CHAINMENUCTL              99
     C                     CLOSEMENUCTL
     C*
    ?C* Get the screen system date with the century inclusive
     C*
     C                     CALL 'DAT508'
     C                     PARM           SCDATE  80       With Century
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
16045C                     Z-ADD0         WFIDFR
  |  C                     Z-ADD0         WFIDTO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVEL*BLANK    WTODSC
  |  C           INUSR#    IFNE 0
  |  C           INUSR#    SETLLSFRUAL
  |  C           INUSR#    READESFRUAL                   98
  |  C           *IN98     DOWEQ'0'
  |  C           WFIDFR    IFEQ 0
  |  C                     Z-ADDSFULID    WFIDFR
  |  C                     ENDIF
  |  C                     Z-ADDSFULID    WFIDTO
  |  C           INUSR#    READESFRUAL                   98
  |  C                     ENDDO
  |  C*
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
16045C                     ENDIF                           INUSR#<>0
      *
29016C                     SETOF                     18
29016C                     MOVE *BLANKS   QDWNYN  1
  |  C                     CALL 'SGM670'
  |  C                     PARM           QDWNYN
  |  C           QDWNYN    IFEQ 'Y'
  |  C                     SETON                     18
29016C                     ENDIF
16049C                     MOVEL*BLANK    WTCHT
  |  C                     MOVELDSC,1     WTCHT
16049C                     Z-ADD0         WTCHN
     C*
?    C           START     TAG
     C*
     C                     EXFMTSCRN1
     C                     MOVEA'000000'  *IN,21
     C                     MOVEL*BLANKS   ERROR  60
     C*
    ?C* Cmd 01 = Return
     C   KA                DO
     C                     MOVE 'KA'      XCMDKY
     C                     GOTO END
     C                     ENDDO                           KA
     C*
    ?C* Validate Frachise/Licensee Id from
16045C           WFIDFR    IFEQ 0
  |  C                     MOVELERR,05    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL1     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C           WFIDFR    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WFRDSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WFRDSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     23
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  | ?C* Validate Frachise/Licensee Id to
  |  C           WFIDTO    IFEQ 0
  |  C                     MOVELERR,06    ERROR
  |  C                     SETON                     24
  |  C                     GOTO START
  |  C                     ELSE
  |  C           KUAL2     CHAINSFRUAL               98
  |  C   98                DO
  |  C                     MOVELERR,08    ERROR
  |  C                     SETON                     24
  |  C                     GOTO START
  |  C                     ENDDO
  |  C*
  |  C           WFIDTO    CHAINSFCMST               98
  |  C  N98                MOVELSFFRDS    WTODSC
  |  C   98                DO
  |  C                     MOVEL*BLANK    WTODSC
  |  C                     MOVELERR,07    ERROR
  |  C                     SETON                     24
  |  C                     GOTO START
  |  C                     ENDDO
  |  C                     ENDIF
  |  C*
  | ?C* Validate Licensee Id From >= Licensee To
  |  C           WFIDTO    IFLT WFIDFR
  |  C                     MOVELERR,09    ERROR
  |  C                     SETON                     2324
  |  C                     GOTO START
16045C                     ENDIF
    ?C*
    ?C* Validate Generate Yr/Mth
     C           PYYMM     IFEQ *ZERO
     C                     MOVELERR,3     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ELSE
     C                     Z-ADD0         TEMDAT
     C                     Z-ADD0         TEMMM
     C                     Z-ADD0         TEMDD
     C                     Z-ADDPYYMM     TEMMM
     C                     Z-ADD01        TEMDD
     C                     Z-ADDTEMDAT    XYYMM   80        YMD
     C                     Z-ADD0         ZYYMM   80        DMY
     C                     CALL 'DAT507'
     C                     PARM XYYMM     INDATE  80
     C                     PARM 'YMD'     INFORM  3
     C                     PARM 'DMY'     OTFORM  3
     C           ZYYMM     PARM           OTDATE  80        DMY
     C*
    ?C*  In valid DDMMYYYY format
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'SGM525'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C           ERRFDT    IFEQ 'Y'
     C                     MOVELERR,2     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
    ?C*  in valid year range
     C                     MOVEL*BLANKS   ERRFDT
     C                     CALL 'DAT506'
     C                     PARM ZYYMM     INDATE  80       DMY
     C                     PARM           ERRFDT  1
     C                     PARM           ERROR
     C           ERRFDT    IFEQ 'Y'
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C                     ENDIF                           WFRMTH<>0
     C*
     C           PYYMM     IFGT CURYM
     C                     MOVELERR,1     ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDIF
     C*
    ?C* Validate Teacher#
16049C           WTCHN     IFEQ 0
  |  C                     MOVEL*BLANK    WTCHT
  |  C                     MOVELDSC,1     WTCHT
  |  C                     ELSE
  |  C           WTCHN     CHAINSTCMSX               91
  |  C   91                DO
  |  C                     MOVEL*BLANK    WTCHT
  |  C                     MOVELERR,11    ERROR
  |  C                     SETON                     25
  |  C                     GOTO START
  |  C                     ENDDO
  |  C  N91                MOVELSTASNM    WTCHT
16049C                     ENDIF
     C*
     C           ADD1      IFNE *BLANK
     C           ADD1      ANDNE'X'
     C                     MOVELERR,4     ERROR
     C                     SETON                     22
     C                     GOTO START
     C                     ENDIF
     C*
16045C***        PYYMM     CHAINSFLPRD               98
  |  C***98                DO
  |  C                     SETOF                     11
  |  C           KLPRD     SETLLSFLPRD
  |  C           PYYMM     READESFLPRD                   98
  |  C           *IN98     DOWEQ'0'
  |  C           SFLLID    IFGT WFIDTO
  |  C                     GOTO ENDPRD
  |  C                     ENDIF
  |  C                     SETON                     11
  |  C           PYYMM     READESFLPRD                   98
  |  C                     ENDDO
  |  C           ENDPRD    TAG
  |  C***                  MOVELERR,5     ERROR
  |  C  N11                DO
16045C                     MOVELERR,10    ERROR
     C                     SETON                     21
     C                     GOTO START
     C                     ENDDO
     C*
     C  NKG                GOTO START
     C*                                                                -----
     C                     MOVE 'KG'      XCMDKY
     C*                                                                -----
?    C           END       TAG
     C                     SETON                     LR
     C                     RETRN
     C*
     O* T A B L E S
     O*=====================================================================
**
Blank for all                                               01
**
           Payroll YYYYMM not allow for future month !      01
            Year/Month must be in YYYYMM format.            02
          Printing Year / Month must not be blank !         03
               Please select by 'X' only.                   04
 Licensee/Satellite Id From must be entered.                05
 Licensee/Satellite Id To must be entered.                  06
 Licensee/Satellite Id not valid Id.                        07
 You are not authorised to access this Id.Pls check.        08
 Licensee/Satellite Id To must >= Licensee/Satellite Id To. 09
     Payroll/Royalty records not found, please check !      10
 Teacher# is not valid.                                     11
    ? *****************************************************************
```

### B.4 SFC703FM.DSPF (76 lines)

```
     A*%%TS  SD  20190416  114147  TAYLH       REL-V7R3M0  5770-WDS
     A*%%EC
     A                                      DSPSIZ(24 80 *DS3)
     A                                      CHGINPDFT(CS)
     A                                      PRINT
    ?A*****************************************************************
     A          R SCRN1
     A*%%TS  SD  20190416  114147  TAYLH       REL-V7R3M0  5770-WDS
     A                                      CF01
     A                                      CF07
     A                                  1  2'SFC703'
     A                                      COLOR(WHT)
     A            CTLCTR        40A  O  1 18DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  1 63'Date.:'
     A                                      COLOR(WHT)
     A                                  2 18' Licensee/Satellite Teacher Payrol-
     A                                      l List'
     A                                      DSPATR(RI)
     A                                      COLOR(WHT)
     A                                  2 63'Time.:'
     A                                      COLOR(WHT)
     A                                  2 70TIME
     A                                      DSPATR(UL)
     A                                      COLOR(YLW)
     A            ERROR         60A  O 20 11DSPATR(HI)
     A                                      COLOR(RED)
     A            CTLSCR        78A  O 21  2COLOR(WHT)
     A                                 22  2'Cmd 01 = Return'
     A                                      COLOR(WHT)
     A                                 22 59'Cmd 07 = Accept Print'
     A                                      COLOR(RED)
     A            SCDATE         8Y 0O  1 70DSPATR(UL)
     A                                      COLOR(YLW)
     A                                      EDTWRD('  /  /    ')
     A                                  7 18'Id From.....:'
     A                                      COLOR(WHT)
     A            WFIDFR         3Y 0B  7 32
     A  23                                  DSPATR(RI)
     A  23                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WFRDSC        40A  O  7 36
     A            WFIDTO         3Y 0B  9 32
     A  24                                  DSPATR(RI)
     A  24                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WTODSC        40A  O  9 36
     A                                 11 18'Teacher Payroll YYYYMM.:'
     A                                      COLOR(WHT)
     A            PYYMM          6Y 0B 11 43EDTCDE(Z)
     A  21                                  DSPATR(RI)
     A  21                                  DSPATR(PC)
     A  18                             15 18'Additional Feature:'
     A  18                                  DSPATR(UL)
     A                                      COLOR(PNK)
     A  18        ADD1           1A  B 17 18
     A  22                                  DSPATR(RI)
     A  22                                  DSPATR(PC)
     A  18                                  DSPATR(UL)
     A N18                                  DSPATR(PR)
     A N18                                  COLOR(BLU)
     A  18                                  COLOR(TRQ)
     A  18                             17 20'To receive report in PDF format th-
     A                                      rough E-mail attachment'
     A                                  9 18'Id To.......:'
     A                                      COLOR(WHT)
     A                                 13 18'Teacher#....:'
     A                                      COLOR(WHT)
     A            WTCHN          5Y 0B 13 32
     A  25                                  DSPATR(RI)
     A  25                                  DSPATR(PC)
     A                                      EDTCDE(Z)
     A                                      COLOR(TRQ)
     A            WTCHT         40   O 13 39
```
## Appendix C: Prompt Version History

| Version | Date | Prompt / standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (00_PROMPTS\BUSINESS_VIEW_PROMPT.md) + S401-S450 shared standard (sections 1-8) + S601-S765 batch rules (sections 9-11); markdown-only build (no images, no docx) |

## Appendix D: Program Call Matrix

### D.1 Calls made by SFC703CL

| Call target | Type | Purpose | Where staged |
|---|---|---|---|
| SGM580 | CALL | Access check ('SCH', level 1, 'SFC703') | _SUBPROGRAMS (SGM580.rpg, SAVED) |
| SFC703 | CALL | Interactive selection program | this module |
| MENU16 | CALL | Option 8228 lookup (job queue) | SST930 module folder (MENU16.rpg, real content) |
| SFC704JQ | SBMJOB (job) | Batch payroll listing, always immediate | Not found |
| MSGJOBQ | CALL | Job-queued notification | CTLSRC (staged copy in _SUBPROGRAMS) |
| RTVUSRPRF | command | Read current user id | system command |
| CHGVAR | command | Numeric-to-character conversions for the job parameters only (no file overrides in this CLP) | system command |

### D.2 Calls made by SFC703 (RPG CALLs)

| Call target | Count | Purpose | Where staged |
|---|---|---|---|
| DAT508 | 1 | Screen date with century (DDMMYYYY) | _SUBPROGRAMS (real content) |
| DAT507 | 2 | Startup DMY to YMD (CURDTE/CURYM); month check YMD to DMY (ZYYMM) | _SUBPROGRAMS (real content) |
| SGM670 | 1 | E-mail address check for the job user (indicator 18) | _SUBPROGRAMS (SAVED, real content) |
| SGM525 | 1 | Calendar validity of the derived first-of-month date | _SUBPROGRAMS (real content) |
| DAT506 | 1 | Year-range check (error flag + message text into ERROR) | _SUBPROGRAMS (real content) |

### D.3 File access by SFC703

| File | Access | Where |
|---|---|---|
| SFC703FM | Workstation display (EXFMT SCRN1) | screen loop |
| MENUPRF | CHAIN with SDS QUSER (failure indicator 99 -> user number 0) | startup |
| MENUCTL | OPEN, conditional CHAIN (failure indicator 99 not tested), CLOSE | startup (observation O1) |
| SFRUAL | SETLL + READE loop by user number; CHAIN KUAL1 / KUAL2 | startup pre-fill; validation |
| SFCMST | CHAIN with WFIDFR / WFIDTO (four chains total) | startup descriptions; validation |
| STCMSX | CHAIN with WTCHN (failure indicator 91) | validation |
| SFLPRD | SETLL KLPRD (month + Id From) + READE loop (search argument PYYMM, break when SFLLID > WFIDTO) | payroll-data existence check |

