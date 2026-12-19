# SGM732 -- LMS Course Unit ID Maintenance
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 / 12.7 |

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

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SGM732.RPG | 529 | Main maintenance program: two screens, add/update with validation, change log, batch print submission |
| SGM732CL.clp | 26 | CL controller: SGM580 School User auth check (MINLVL=1, PRGNM='SGM732'), then CALL SGM732 |
| SGM732FM.DSPF | 155 | Display file: SCRN1 (LMS Course Unit ID entry), SCRN2 (detail + audit trail) |

All files are staged in `01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\`.

### 1.2 Scope

This specification covers the S577 menu entry (LMS Course Unit ID Maintenance): the
CL controller SGM732CL and the OPM RPG program SGM732 with its display file SGM732FM.
The module maintains the LMS Course Unit Table (SLMCCT): one 8-character LMS Course
Unit ID per record, mapped to a standard Course Unit, with description, abbreviation,
LMS Class Type, and Active/Inactive status. Records can be added and updated but not
deleted. A guard blocks setting a record Inactive while an Active LMS Course Unit Book
exists for it. Every add/update writes change log entries through the shared change log
writer CHG001. Cmd05 submits the LMS Course Unit listing report (SGM734) to batch via
SBMPGM. The search popups used by this module are separate programs documented in
their own packages (SGM733 in S581, SGM551 in S572); the LMS Course Unit Book records
used by the Inactive guard are maintained in S578 (SGM736).

## 2. Program Overview

### 2.1 SGM732CL.clp (CL controller)

- Declares: &MINLVL = 1, &INNBR = 0, &PRGNM = 'SGM732', plus work variables (&ASUSR,
  &USRLVL, &CANCOD, &STRNUM, &SPELVL).
- RTVUSRPRF RTNUSRPRF(&ASUSR) retrieves the calling IBM i user profile.
- CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
  &SPELVL) -- School User authority check, School User group ('SCH'), minimum level 1,
  program name 'SGM732'.
- IF &CANCOD *NE 'OK' THEN GOTO END -- on failure the program ends silently with no
  message.
- CALL PGM(SGM732); then ENDPGM.
- No date override or other setup.

### 2.2 SGM732.RPG (main program)

- Header comment: Program Name SGM732, Created On 11/08/2026 by Janice Tay, Notes "LMS
  Course Unit Maintenance". No subsequent dated changes in the header.
- File specifications:
  - SGM732FM (CF, E, WORKSTN) -- display file.
  - MENUPRF (IF, E, K, DISK) -- keyed input, user preference by user profile.
  - MENUCTL (IF, E, DISK) -- system control record.
  - SCHUSR (IF, E, K, DISK) -- School User Master, keyed input.
  - SGMCCUL1 (IF, E, K, DISK) -- Course Unit logical file, keyed input.
  - SLMCCBL1 (IF, E, K, DISK) -- LMS Course Unit Book logical file, keyed input (guard).
  - SLMCCT (UF, E, K, DISK, A) -- LMS Course Unit Table, update with auto-lock.
- Error table: ERR (12 elements x 60 characters), declared on the display file
  specification line ("ERR 1 20 60").
- Subroutines: PRINT (batch print submission), INITS2 (blank SCRN2 work fields), PRPLOG
  (build the 40-character before/after image from Course Unit master fields), WRTLOG
  (write the change log entries via CHG001).
- Tags: SCR01 (entry screen loop), GETREC (chain record + lock handling), SCR02
  (detail screen loop), END.
- External calls: DATE10, DAT507, SGM733, SGM551, TBLF03, TBLF04, DEV500, SBMPGM,
  CHG001.

### 2.3 SGM732FM.DSPF (display file)

- 24 x 80 display (DSPSIZ(24 80 *DS3)); input default is cursor-select (CHGINPDFT(CS));
  ERR table at line 1 with max display line 20 and 60-character messages; PRINT
  keyword present (no print records used by the program).
- SCRN1 ("SGM732-1", header title "LMS Course Unit Maintenance- "):
  - Header: centred system name (CTLCTR) row 1; "Date:" + system date (SCDATE,
    edited  /  /    ) and "Time:" rows 1-2.
  - Row 10: "LMS Course Unit ID:" + WLCNID (8A) -- the only entry field.
  - Row 19: ERROR message line (60A).
  - Row 21: control line (CTLSCR).
  - Keys: CF01 (Return), ROLLUP(88 'roll up'), ROLLDOWN(89 'roll backward'), CF03
    (Search LMS Course Unit), CF04, CF05 (Print File), CF07 (Accept), CF09 (Add Rec),
    CF08; KEEP and BLINK.
- SCRN2 ("SGM732-2", header title "LMS Course Unit Maintenanc-e     "):
  - Row 4: "Course Unit ID:" + WLCNID (8A) -- red/blink when new record not yet entered
    (indicators 23 / not-51), turquoise in new-record mode.
  - Row 6: "Description...:" + WLCDSC (60A, green) with course unit description
    WLCUDS (40A, yellow) alongside.
  - Row 8: "Course Unit...:" + WLCUSM (8A, blue) with course unit number WLCUNM (6,0)
    alongside.
  - Row 10: "Abbreviation..:" + WLCABM (8A, green).
  - Row 12: "LMS Class Type:" + WLCCTY (10A) with a "?" hint (TBLBYR reference) and
    class type description WLCCTT (35A).
  - Row 14: "Status........:" + WLMSTS (1A) with a "?" hint and status description
    WLMSTT (35A, pink).
  - Rows 17-18 (existing records only, N51): "Last Updated By..:" + WLMUID (5,0) +
    WLMUIT (30A name); "Last Updated Date:" + VLMUDT (8,0, DMY) + WLMUTI (6,0,
    HH:MM:SS).
  - Row 21: ERROR message line (60A).
  - Row 22: control line (CTLSCR).
  - Keys: CF01 (Return), CF03 (Search Course Unit), CF07 (Accept); KEEP and BLINK.
- DDS change history header shows earlier generations (1991 VINCENT, R03M00; R08M00);
  the current generation is 20260814 by TAYLH (V7R4M0).

## 3. Functional Specification

### 3.1 Start and authentication (SGM732CL)
The controller retrieves the IBM i user profile and calls SGM580 with the School User
group 'SCH', the user profile, minimum level 1, and program name 'SGM732'. If the
cancel code is not 'OK' the program ends without displaying anything. Otherwise it
calls SGM732, which runs to completion and the controller ends.

### 3.2 Initial setup (SGM732)
Before the first screen display, SGM732:
1. Chains MENUCTL (control record) to obtain the centred system name and the control
   line text; on failure (record missing) it terminates (indicator 99).
2. Chains MENUPRF by the IBM i user ID (from the job descriptor); if found, the
   5-digit user number (MENUSR) is kept for the audit trail, otherwise the user number
   is set to 0.
3. Calls DATE10 to fetch the current date with century (for the header) and calls
   DAT507 to convert it from day-month-year to year-month-day for storage in the audit
   date. It also takes the current time (for the audit time and the header).
4. Blanks the entry-screen work ID, initialises the SCRN2 work area (INITS2), and
   displays SCRN1.

### 3.3 SCRN1 -- entry screen and key routing
SCRN1 shows the LMS Course Unit ID entry field. On each screen refresh the key
indicators are reset and the error line is cleared.

- Cmd01 (Return): the program ends (LR set) and control returns to the menu.
- Cmd03 (Search LMS Course Unit): calls the SGM733 search popup with the work ID and
  mode 'X'; if the user selects a value it is loaded into the ID field and SCRN1
  re-displays; if nothing is selected the key is re-offered (loop).
- Cmd05 (Print File): runs the PRINT subroutine -- submits the SGM734 listing to batch
  via SBMPGM -- then re-displays SCRN1.
- Cmd09 (Add Rec): blanks the work ID, initialises SCRN2, sets the new-record flag
  (indicator 51), and goes to GETREC (which, with a blank ID, does not chain, so the
  detail screen opens in new-record mode with blank fields and no audit trail).
- Roll keys: the roll-up key pages forward through all records and, at the end of the
  file, wraps back to the first record. The roll-down key pages backward and, at the
  start of the file, wraps to the last record. The current record's ID is loaded into
  the entry field and SCRN1 re-displays.
- Enter: if the ID is blank, error 1 ("LMS course unit ID must be entered.") is shown
  and SCRN1 re-displays. Otherwise SLMCCT is chained by the ID; if not found, error 2
  ("LMS course unit ID does not exist.") is shown and SCRN1 re-displays. If found, the
  GETREC tag is entered (record load + lock handling, then SCRN2).
- Cmd07 on SCRN1 has no effect: when Cmd07 is not the key pressed, control returns to
  SCRN1 (re-display only).

### 3.4 GETREC -- record load, lock handling, reference resolution
- CHAIN SLMCCT by the entered ID, with "in use" (locked) handling:
  - If the record is locked by another user (in-use condition 98): SGM732 calls the
    shared record-lock handler DEV500 with program name 'SGM732', file name 'SLMCCT',
    the "allow return" flag on, and the warning text of error 3 ("Determine who is
    using LMS course id before pressing Cmd 05."). DEV500 prompts the user; if the user
    chooses to return, control goes back to SCRN1; otherwise the chain is retried.
  - If not found (condition 9998): the chain is simply not satisfied; for a new record
    (blank ID after Cmd09) this is the normal path, and for an unknown ID entered on
    Enter the error path in 3.3 handles it first.
- When the record is found, SGM732 loads into the work area: description, course unit
  code, abbreviation, LMS class type, status; then resolves display references:
  - Chains SGMCCUL1 by the course unit code: the course unit description and course
    unit number are loaded for display (blank if no course unit is on the record).
  - Calls TBLF04 on the class type table 'SLCCTY' with the record's class type: if
    valid, the class type description is shown.
  - Calls TBLF04 on the status table 'SZSTSF' with the record's status: if valid and
    not blank, the status description is shown.
  - Calls DAT507 to convert the stored update date (year-month-day) to day-month-year
    for display, and copies the update time and update user number.
  - Chains SCHUSR by the update user number: the user name is loaded for the "Last
    Updated By" display (blank if the user no longer exists).
- SCRN2 is then displayed.

### 3.5 SCRN2 -- detail screen and Cmd03
On each SCRN2 refresh the key indicators are reset and the error line is cleared.

- Cmd01 (Return): if a record is open (not a new record), the SLMCCT record lock is
  released, and SCRN1 re-displays. All unsaved changes are discarded.
- Cmd03 (Search Course Unit): blanks the search work field, calls the SGM551 Course
  Unit search popup; if the user selects a course unit, its short name is loaded into
  the Course Unit field and its description and number are resolved from SGMCCUL1;
  SCRN2 re-displays. If nothing is selected the key is re-offered.
- Cmd07 (Accept): the validation sequence in 3.6 runs; if all pass, the save in 3.7 or
  3.8 runs and control returns to SCRN1. If Cmd07 is not pressed, SCRN2 simply
  re-displays.

### 3.6 Cmd07 -- validation sequence (order of execution)
The following checks run in this order; the first failure displays the error on SCRN2
and re-displays the screen (no save):

1. (New record only) LMS Course Unit ID must not be blank -- error 1.
2. (New record only) The ID must not already exist in SLMCCT -- error 5 ("LMS course
   ID already exist.").
3. Description must not be blank -- error 6.
4. Course Unit must not be blank -- error 7; and it must exist in the Course Unit
   Master (chain SGMCCUL1) -- error 8 ("Course unit code is not valid."). On success
   the course unit description and number are refreshed for display.
5. Abbreviation must not be blank -- error 9.
6. LMS Class Type must not be blank -- error 10. If the value is '?', TBLF03 is
   called on table 'SLCCTY' to fetch the first valid value and the field is
   auto-filled. The (possibly auto-filled) value must then be a valid table value per
   TBLF04 -- error 11 otherwise. The description is loaded for display.
7. Status must not be blank -- error 4. If the value is '?', TBLF03 on table 'SZSTSF'
   fetches the first valid value and auto-fills. The value must be valid per TBLF04 --
   error 4 otherwise ("Status  must be 'A'- Active or 'I' - Inactive."). The
   description is loaded for display.
8. Inactive guard: if the status being saved is 'I', SLMCCBL1 is positioned at the
   current LMS Course Unit ID and read forward; if any book record has status 'A',
   error 12 ("Active LMS cours unit book exist, not allow to set inactive.") is shown
   and the save is blocked.

### 3.7 New record save (Cmd07, new-record flag set)
- The work fields are copied to the record: ID, description, course unit code,
  abbreviation, class type, status.
- Audit fields set: creation time = current time; created by = user number (from
  MENUPRF or 0); update date = current date (year-month-day); update time = current
  time; updated by = user number. The creation DATE field is initialised to zero and
  is NOT assigned (see BR-012).
- WRITER SLMCCT writes the record.
- Change log: PRPLOG builds the 40-character image (Course Unit master fields: course
  unit number, course number, level, class type, short name, next course unit,
  certificate type); the before image is blanked, the after image is the built image,
  the log field marker is '*ADD '; WRTLOG calls CHG001 with file 'SLMCCT  ', key = the
  LMS Course Unit ID, program 'SGM732', the field marker, and the before/after images;
  a second CHG001 call writes the terminating record with file marker '*END    ' and a
  blank field marker.
- Control returns to SCRN1.

### 3.8 Update save (Cmd07, existing record)
- SLMCCT is chained again by the ID (re-locking the record; if the record no longer
  exists the update is skipped -- this cannot happen while the auto-lock is held).
- Change log: PRPLOG builds the image from the Course Unit master fields as loaded
  when the record was read (see Technical Observations 23.2 for the consequence); the
  before image is that built image, the record fields are then overwritten from the
  work fields (description, course unit, abbreviation, class type, status, update
  date/time/by), UPDATR SLMCCT writes the update, the after image is rebuilt and the
  '*CHG ' change log entries are written exactly as in 3.7, including the '*END'
  record.
- Control returns to SCRN1.

### 3.9 Subroutine PRINT (Cmd05)
Calls the shared batch submission utility SBMPGM with the report program name 'SGM734'
as the only parameter. SBMPGM submits SGM734 as a background batch print job; the user
is not blocked (see the S584 package for SGM734's report logic).

## 4. Logical Application Structure

```
SGM732CL (CL)
  +-- SGM580   (School User authority check, MINLVL=1, PRGNM='SGM732')
  +-- SGM732   (RPG main)
       |   Files: SGM732FM (display), MENUCTL, MENUPRF, SCHUSR,
       |          SGMCCUL1, SLMCCBL1 (read/guard), SLMCCT (update, auto-lock)
       |   +-- DATE10   (current date with century)
       |   +-- DAT507   (date conversion YMD <-> DMY)
       |   +-- SGM733   (Cmd03 SCRN1: LMS Course Unit ID search popup)
       |   +-- SGM551   (Cmd03 SCRN2: Course Unit search popup)
       |   +-- TBLF03   (reference table: first valid value for '?')
       |   +-- TBLF04   (reference table: validation + description)
       |   +-- DEV500   (record lock handler)
       |   +-- SBMPGM   (batch submission of SGM734, Cmd05)
       |   +-- CHG001   (change log writer)
       +-- subroutines: PRINT, INITS2, PRPLOG, WRTLOG
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects LMS Course Unit ID Maintenance (S577) from the menu. SGM732CL
   performs the SGM580 School User check (minimum level 1, program 'SGM732'); on
   failure the program ends silently, on success it calls SGM732.
2. SGM732 chains MENUCTL (screen header), chains MENUPRF (audit user number; 0 if not
   found), fetches the system date (DATE10, converted YMD for storage) and time, and
   displays SCRN1.
3. On SCRN1 the user can: Cmd01 to exit; Cmd03 to pick an ID from the SGM733 search
   popup; Cmd05 to submit the SGM734 listing to batch (SBMPGM); Cmd09 to start a new
   record; roll keys to page through all IDs (wrapping at both ends); or Enter to open
   the detail screen for an existing ID (blank or unknown IDs produce errors).
4. GETREC chains SLMCCT (with DEV500 lock prompting on contention) and, for a found
   record, loads the fields and resolves the course unit description/number, class
   type description, status description, formatted update date, and the update user
   name, then displays SCRN2.
5. On SCRN2 the user edits the fields (Cmd03 opens the SGM551 course unit search
   popup) and presses Cmd07. All validations run in sequence; the first failure shows
   the error and stays on SCRN2.
6. If valid, a new record is written (WRITER) or the existing record is updated
   (UPDATR), the update audit fields are refreshed, change log entries (*ADD / *CHG,
   plus *END) are written via CHG001, and control returns to SCRN1.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: LMS Course Unit ID Maintenance] --> B[SGM732CL: SGM580 auth check MINLVL 1]
    B -->|Not authorised| C[Exit silently to menu]
    B -->|Authorised| D[SGM732: load user number, system date, screen header]
    D --> E[SCRN1: enter or search or roll through LMS Course Unit IDs]
    E --> F{Which key was pressed}
    F -->|Cmd01| G[Exit to menu]
    F -->|Cmd03| H[SGM733 search popup fills the ID]
    H --> E
    F -->|Cmd05| I[SBMPGM submits SGM734 batch print]
    I --> E
    F -->|Cmd09 Add Rec| J[Blank ID, open SCRN2 in new-record mode]
    F -->|Roll Up or Roll Down| E
    F -->|Enter with existing ID| K[Open SCRN2 with record loaded, locked, audit trail shown]
    F -->|Enter with blank ID| L[Error: ID must be entered]
    L --> E
    F -->|Enter with unknown ID| M[Error: ID does not exist]
    M --> E
    J --> N[SCRN2: enter description, course unit, abbreviation, class type, status]
    K --> N
    N --> O{Cmd07 Accept}
    O -->|Validation fails| P[Error shown on SCRN2, stay on screen]
    P --> N
    O -->|Valid new record| Q[Write SLMCCT record, write ADD change log entry]
    O -->|Valid existing record| R[Update SLMCCT record, write CHG change log entries]
    R --> S{Status set to Inactive}
    S -->|Active LMS Course Unit Book exists| T[Error: cannot set inactive, stay on screen]
    S -->|No active book| U[Save complete]
    Q --> U
    U --> V[Return to SCRN1]
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SGM580 cancel code = 'OK'? | No: controller ends silently (GOTO END). Yes: CALL SGM732. | SGM732CL lines 16-24 |
| D-2 | MENUCTL control record found? | No: program terminates (indicator 99). Yes: header loaded. | SGM732.RPG CHAIN MENUCTL 99 |
| D-3 | MENUPRF found for the user ID? | Yes: audit user number = MENUSR. No: audit user number = 0. | SGM732.RPG CHAIN MENUPRF 97 |
| D-4 | SCRN1: Cmd01? | End program. | SGM732.RPG KA |
| D-5 | SCRN1: Cmd03? | Call SGM733; on selection load ID and re-display; on no selection re-offer. | SGM732.RPG KC loop |
| D-6 | SCRN1: Cmd05? | Run PRINT subroutine (SBMPGM 'SGM734'), re-display. | SGM732.RPG KE |
| D-7 | SCRN1: Cmd09? | Blank ID, initialise SCRN2, new-record flag on, go to GETREC. | SGM732.RPG KI |
| D-8 | SCRN1: roll-up key? | READ forward; at end of file wrap to first record (SETLL *LOVAL); load ID, re-display. | SGM732.RPG indicator 88 |
| D-9 | SCRN1: roll-down key? | READP backward; at start of file wrap to last record (SETGT *HIVAL); load ID, re-display. | SGM732.RPG indicator 89 |
| D-10 | SCRN1: Enter with blank ID? | Error 1, re-display. | SGM732.RPG WLCNID IFEQ *BLANK |
| D-11 | SCRN1: Enter with ID not in SLMCCT? | Error 2, re-display. | SGM732.RPG CHAIN SLMCCT N99 |
| D-12 | SCRN1: Enter with ID found (or after Cmd09)? | GETREC: chain with in-use handling; on lock, DEV500 prompt (return or retry). | SGM732.RPG GETREC tag, condition 98 |
| D-13 | SCRN2: Cmd01? | Release lock if existing record, back to SCRN1. | SGM732.RPG KA / UNLCK |
| D-14 | SCRN2: Cmd03? | Call SGM551; on selection load course unit + description + number; re-display. | SGM732.RPG KC on SCR02 |
| D-15 | SCRN2: Cmd07? | Run the validation sequence (3.6); first failure stops with an error. | SGM732.RPG validation block, NKG re-display |
| D-16 | New record: ID already exists? | Error 5. | SGM732.RPG CHAIN SLMCCT N97 |
| D-17 | Class type or status = '?'? | TBLF03 fetches first valid value, auto-fills the field. | SGM732.RPG IFEQ '?' branches |
| D-18 | Class type valid per TBLF04? | No: error 11. | SGM732.RPG TBLYN IFEQ 'Y' |
| D-19 | Status valid per TBLF04? | No: error 4. | SGM732.RPG TBLYN IFNE 'Y' |
| D-20 | Status being saved = 'I' and any SLMCCBL1 book with SLBSTS='A' for this ID? | Error 12, save blocked. | SGM732.RPG SETLL/READE guard |
| D-21 | Save: new-record flag set? | Yes: WRITER + *ADD log. No: re-CHAIN, UPDATR + *CHG log. | SGM732.RPG 51 / N51 |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| SCRN1 idle | Program start; after any SCRN1 re-display | Cmd01 (end), Cmd03 (popup), Cmd05 (print), Cmd09 (new record), roll keys (page), Enter (open detail or error) |
| SCRN2 new record | Cmd09 on SCRN1 | Cmd01 (discard, back to SCRN1), Cmd03 (popup), Cmd07 (validate and write, or error) |
| SCRN2 existing record (locked) | Enter on SCRN1 with an existing ID | Cmd01 (release lock, discard, back to SCRN1), Cmd03 (popup), Cmd07 (validate and update, or error) |
| Record in use (another user holds lock) | CHAIN SLMCCT in-use condition on GETREC | DEV500 prompt: user returns to SCRN1 or retries the chain |

Persistent record states (SLMCCT): a record is created with status Active or Inactive
and can be changed between the two on update; Inactive is blocked while an Active LMS
Course Unit Book exists (D-20). No deletion transition exists.

## 8. Business Rules

Full list from `SGM732-Business-Rules-Wiki.md` (embedded in full):

### BR-001: School User Authentication Required
Only users with a registered School User account can open this module. The CL controller (SGM732CL) retrieves the IBM i user profile and calls SGM580 with the School User group, the user profile, and program name 'SGM732' before showing any screen. If the check fails (cancel code not 'OK'), the program ends silently with no message. Pass: SCRN1 opens. Fail: the program exits silently and the user returns to the calling menu.
Source: SGM732CL lines 16-19 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Access Level Minimum of 1 Required
The minimum access level required to use this module is 1. The threshold (&MINLVL) is fixed at 1 in the controller and cannot be changed without a source code change and recompile.
Source: SGM732CL line 3 (DCL &MINLVL VALUE(1)).

### BR-003: LMS Course Unit ID Is an 8-Character Unique Identifier
The LMS Course Unit ID is an 8-character alphanumeric code and the unique identifier for each record in the LMS Course Unit Table. The entry field on SCRN1 enforces the length; a duplicate ID cannot be created -- attempting to add an existing ID is rejected.
Source: SGM732FM SCRN1 WLCNID (8A); SGM732 SCRN2 new-record validation -- CHAIN SLMCCT found leads to ERR,5 "LMS course ID already exist."

### BR-004: New Records Are Created Only via the Add Rec Key
A new record is started only by pressing Cmd09 (Add Rec) on the entry screen. Pressing Enter on the entry screen with an ID that does not exist produces an error, not a new-record prompt. Cmd09 blanks the ID and opens the detail screen in new-record mode; an unknown ID entered on Enter shows "LMS course unit ID does not exist."
Source: SGM732 -- KI (Cmd09) sets indicator 51 (new record) and tags GETREC; Enter path CHAIN SLMCCT not found leads to ERR,2.

### BR-005: LMS Course Unit ID Must Not Be Blank
The LMS Course Unit ID cannot be blank on the entry screen (Enter) or on the detail screen (new record save). Fail: "LMS course unit ID must be entered." is shown and the user must enter an ID.
Source: SGM732 -- WLCNID IFEQ *BLANK checks (entry path and new-record path) leading to ERR,1.

### BR-006: Description Is Mandatory
The Description field must not be blank when saving. Fail: "Description must be entered." is shown on SCRN2.
Source: SGM732 -- WLCDSC IFEQ *BLANKS check leading to ERR,6.

### BR-007: A Valid Course Unit Must Be Selected
The Course Unit field must not be blank and must refer to an existing Course Unit in the Course Unit Master. The course unit number and description are displayed read-only next to the entry and are resolved from the Course Unit Master. Fail (blank): "Course unit code must be entered." Fail (not in master): "Course unit code is not valid." The user can press Cmd03 on the detail screen to open the Course Unit search popup (SGM551) and pick a valid unit.
Source: SGM732 -- WLCUSM blank check (ERR,7); CHAIN SGMCCUL1 not found (ERR,8); KC on SCRN2 calls SGM551 and loads SGUDSC/SGUNUM.

### BR-008: Abbreviation Is Mandatory
The LMS Course Abbreviation must not be blank when saving. Fail: "LMS course abbreviation must be entered." is shown on SCRN2.
Source: SGM732 -- WLCABM IFEQ *BLANK check leading to ERR,9.

### BR-009: LMS Class Type Must Be Entered and Must Be a Valid Class Type
The LMS Class Type must not be blank and must be a valid value in the shared reference table for LMS class types; the description is displayed read-only. The user may enter '?' in the field; the system then fills it with the first valid class type. An invalid (non-'?') value is rejected. Fail (blank): "LMS Class type must be entered." Fail (invalid): "LMS Class type is not valid class type."
Source: SGM732 -- WLCCTY blank check (ERR,10); WLCCTY IFEQ '?' calls TBLF03 on table 'SLCCTY'; TBLF04 validation (TBLYN not 'Y') leads to ERR,11; description loaded into WLCCTT.

### BR-010: Status Must Be Active or Inactive and Must Be a Valid Status
The Status must not be blank and must be a valid value in the shared status reference table; per the error message the expected values are 'A' (Active) or 'I' (Inactive). The description is displayed read-only. '?' auto-fills with the first valid value; any other invalid value is rejected. Fail (blank or invalid): "Status  must be 'A'- Active or 'I' - Inactive."
Source: SGM732 -- WLMSTS blank check (ERR,4); WLMSTS IFEQ '?' calls TBLF03 on table 'SZSTSF'; TBLF04 validation (TBLYN not 'Y') leads to ERR,4; description loaded into WLMSTT.

### BR-011: Cannot Set Inactive While an Active LMS Course Unit Book Exists
When the status being saved is 'I' (Inactive), the system scans the LMS Course Unit Book records for the same LMS Course Unit ID; if any book record has status 'A' (Active), the save is blocked with "Active LMS cours unit book exist, not allow to set inactive." The user must deactivate or remove the active books first (LMS Course Unit Book Maintenance module, S578). Otherwise the save proceeds with status 'I'.
Source: SGM732 -- WLMSTS IFEQ 'I': SETLL SLMCCBL1 at WLCNID; READE loop; SLBSTS IFEQ 'A' leads to ERR,12.

### BR-012: Creation Date Is Not Set on New Records
When a new record is written, the update audit fields (date, time, by) and the creation time and created-by fields are populated, but the creation DATE field is not set -- it remains zero from initialisation. New records therefore show a zero/blank creation date while creation time and created by are populated: a data-integrity gap in the current implementation.
Source: SGM732 -- INITS2 zeroes SLMCDT, SLMCTI, SLMCID; the WRITER path sets SLMCTI (time), SLMCID (user number) and SLMUDT, SLMUTI, SLMUID, but SLMCDT is never assigned.

### BR-013: Update Audit Trail Recorded on Every Save
Every time a record is saved, the system records the current date, time, and the saving user's number. On an existing record the update audit fields are refreshed and the creation audit fields are preserved. The audit trail on SCRN2 (Last Updated By number and name, Last Updated Date, Last Updated Time) always reflects the most recent save; the display name is resolved from the School User Master, and if the user account no longer exists only the number is shown.
Source: SGM732 -- WRITER/UPDATR paths set SLMUDT (WSYSD8), SLMUTI (TTIME), SLMUID (INUSR#); SCRN2 load resolves SLMUID to SCHNAM via CHAIN SCHUSR.

### BR-014: The Saving User Number Comes From the Menu User Preference
The user number recorded in the audit trail is not the IBM i user profile; it is the 5-digit user number looked up from the Menu User Preference file by the IBM i user ID. If the user ID has no preference record, the number is recorded as zero, which cannot later be resolved to a name.
Source: SGM732 -- CHAIN MENUPRF by USERID; found: INUSR# = MENUSR, else INUSR# = 0.

### BR-015: Every Add and Change Is Written to a Change Log
Each save writes change log entries through the shared change log writer (CHG001): one entry of type '*ADD ' for a new record, '*CHG ' entries for an update. Each entry carries the file name ('SLMCCT'), the record key (LMS Course Unit ID), the program name ('SGM732'), and before/after images built from the related Course Unit master fields (course unit number, course number, level, class type, short name, next course unit, certificate type). A terminating '*END' entry follows each save. Note: the image is the Course Unit master snapshot, not the LMS record's own fields (see Technical Observations).
Source: SGM732 -- PRPLOG/WRTLOG subroutines; CALL CHG001 with LOGFIL 'SLMCCT  ', LOGKEY SLCNID, LOGFLD '*ADD '/'*CHG ', LOGPGM 'SGM732', LBF, LAF; final CALL CHG001 with LOGFIL '*END    '.

### BR-016: Record Lock Protection While the Detail Screen Is Open
The LMS Course Unit Table is opened with auto-lock; when the detail screen is displayed for an existing record, the record is locked. If another user has the same record locked, the record-lock handler (DEV500) prompts with the message "Determine who is using LMS course id before pressing Cmd 05." and offers to return to the entry screen or retry. Two users cannot edit the same LMS Course Unit ID simultaneously. The prompt text is a mismatch (it refers to Cmd 05 / printing) -- a cosmetic defect.
Source: SGM732 -- F-spec SLMCCT with A (auto-lock); GETREC: CHAIN 98 (in use) leads to CALL DEV500 with WRNMSG ERR,3.

### BR-017: Roll-Up Wraps from Last to First; Roll-Down Wraps from First to Last
On the entry screen, the roll-up key pages forward through all records and wraps to the first record at the end of the file; the roll-down key pages backward and wraps to the last record at the beginning of the file. Users can browse continuously in both directions.
Source: SGM732 -- indicator 88 (roll up): READ SLMCCT, on EOF (55) SETLL *LOVAL and READ; indicator 89 (roll down): READP SLMCCT, on BOF (55) SETGT *HIVAL and READP.

### BR-018: Cmd05 Prints via a Batch Job
Pressing Cmd05 (Print File) on the entry screen submits the LMS Course Unit report (SGM734) to run as a background batch job through the shared batch submission utility (SBMPGM). The user is not blocked and can continue working immediately.
Source: SGM732 PRINT subroutine -- CALL SBMPGM PARM('SGM734', PGNAME).

### BR-019: Cmd03 Search Popups for ID and Course Unit
On the entry screen, Cmd03 opens the LMS Course Unit ID search popup (SGM733); selecting an entry fills the LMS Course Unit ID field. On the detail screen, Cmd03 opens the Course Unit search popup (SGM551); selecting an entry fills the Course Unit field and refreshes the displayed course unit number and description. Users who do not remember exact IDs or course units can pick them from a list.
Source: SGM732 -- KC on SCRN1: CALL SGM733 with WLCNID and mode 'X'; KC on SCRN2: CALL SGM551, loads XLCUSM into WLCUSM and resolves SGUDSC/SGUNUM.

### BR-020: Dates Stored as Plain Numeric in YYYYMMDD Format
Audit dates are stored internally as 8-digit numeric values in year-month-day order. The detail screen displays the updated date converted to day-month-year format (via DAT507). In a migration or data extract, audit date fields appear as 8-digit numbers unless converted.
Source: SGM732 -- DAT507 calls: startup converts SCDATE DMY to YMD (WSYSD8) for storage; SCRN2 load converts SLMUDT YMD to DMY (VLMUDT) for display.

## 9. User Stories

Full list from `SGM732-User-Stories.md` (embedded in full):

### US-001 | Secure Access to LMS Course Unit ID Maintenance
As a **School Administrator**, I want to be sure that only authorised school staff can open the LMS Course Unit ID Maintenance module, so that the LMS course unit mapping data is protected from unauthorised changes.

Acceptance Criteria:
- Given a staff member opens the LMS Course Unit ID Maintenance module, when the system checks the user's identity against the registered School Users with minimum access level 1 for program 'SGM732', then only authorised users are allowed in; everyone else is turned away before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and the user is returned to the previous menu without an error message.

Business Rules Covered: BR-001 (access check required), BR-002 (minimum access level 1 applies)

### US-002 | Find and Browse LMS Course Unit IDs
As a **School Administrator**, I want to quickly find a specific LMS Course Unit ID -- either by typing the 8-character ID, searching from a popup, or paging through the list with the roll keys -- so that I can get to the record I need without wasting time, regardless of whether I remember the exact ID.

Acceptance Criteria:
- Given I know the ID: I can type the 8-character LMS Course Unit ID into the entry screen and press Enter; the system loads that record into the detail screen.
- Given I type a blank ID and press Enter: the system shows "LMS course unit ID must be entered." and stays on the entry screen.
- Given I type an ID that does not exist and press Enter: the system shows "LMS course unit ID does not exist." and stays on the entry screen.
- Given I do not know the ID: I can press Cmd03 to open the search popup, browse, and select an ID; the system fills in the ID for me.
- Given I want to browse: I can page forward or backward through all records one at a time using the roll keys; the list wraps around at the beginning and the end.
- Given I press the Exit key at any time on the entry screen: the module closes and I return to the menu.

Business Rules Covered: BR-005 (ID must not be blank), BR-017 (roll keys wrap at both ends), BR-019 (Cmd03 search popup)

### US-003 | Create a New LMS Course Unit ID
As a **School Administrator**, I want to create a new LMS Course Unit ID mapped to a Course Unit, with a description, abbreviation, class type, and status, so that the LMS can reference this course unit.

Acceptance Criteria:
- Given I press Cmd09 (Add Rec) on the entry screen: the ID is blanked and the detail screen opens in new-record mode with blank fields and no audit trail shown.
- Given I enter a new (not yet existing) 8-character ID, a description, a valid Course Unit, an abbreviation, a valid LMS class type, and a status, then press Cmd07: the system creates the record and records who created it and when.
- Given I try to use an ID that already exists: the system shows "LMS course ID already exist." and I must choose a different ID.
- Given I leave any mandatory field blank or enter an invalid Course Unit, class type, or status: the system shows the matching error and waits for me to correct it before saving.
- Given I press Cmd01 (Return) instead of saving: nothing is created and I return to the entry screen.

Business Rules Covered: BR-003 (8-char unique ID), BR-004 (new record via Cmd09 only), BR-005 (ID not blank), BR-006 (description mandatory), BR-007 (valid course unit), BR-008 (abbreviation mandatory), BR-009 (valid class type), BR-010 (valid status)

### US-004 | Edit an Existing LMS Course Unit ID
As a **School Administrator**, I want to update the description, Course Unit mapping, abbreviation, class type, or status of an existing record, so that the mapping stays accurate as courses change.

Acceptance Criteria:
- Given I enter an existing ID and press Enter: the detail screen shows the current description, course unit, abbreviation, class type, status, and the audit trail -- who last updated it, the date, and the time.
- Given I edit any field and press Cmd07: the system saves the change, records who made this update and when, and writes a change log entry with before and after images.
- Given I press Cmd01: my changes are discarded and the original record is unchanged; the record lock is released.
- Given another user already has the same record open for editing: the system prompts me to determine who is using the record before continuing; I may return to the entry screen or retry.

Business Rules Covered: BR-013 (update audit recorded), BR-014 (user number from menu preference), BR-015 (change log written), BR-016 (record lock protection)

### US-005 | Prevent Inactivating a Course Unit With Active Books
As a **School Administrator**, I want to be stopped from setting a record Inactive while an Active LMS Course Unit Book still references it, so that active LMS course unit books are never left pointing at an inactive course unit.

Acceptance Criteria:
- Given I set the status to 'I' (Inactive) and press Cmd07: when an Active LMS Course Unit Book record exists for this LMS Course Unit ID, then the system shows "Active LMS cours unit book exist, not allow to set inactive." and I cannot save the Inactive status.
- Given I set the status to 'I' and no Active LMS Course Unit Book exists: the system saves the record with status Inactive.
- Given I set the status to 'A' (Active): no book guard applies and the save proceeds normally (subject to the other validations).

Business Rules Covered: BR-011 (cannot set Inactive while an Active book exists)

Important Note for Business Owners: The guard only checks LMS Course Unit Book records with status 'A'. If the LMS Course Unit ID is referenced anywhere else in the system, those references are not checked.

### US-006 | Print the LMS Course Unit Listing
As a **School Administrator or Manager**, I want to produce a printed listing of the LMS Course Unit records, so that management can review the mapping library on paper and verify it is correct and up to date.

Acceptance Criteria:
- Given I press Cmd05 (Print File) on the entry screen: the system submits a batch job to print the LMS Course Unit listing (report program SGM734).
- Given the job is submitted: I do not have to wait for it to finish; I can continue working immediately.
- Given the report runs: it shows the LMS Course Unit records.

Business Rules Covered: BR-018 (batch print submits SGM734 to background via SBMPGM)

Note for Business Owners: The print function depends on the shared batch job submission utility (SBMPGM) and the report program SGM734 (documented in S584). If these are not available in the target environment, the print function will not work.

## 9A. Embedded ERD (Business View)

Full content of `SGM732-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Six database files are accessed by the SGM732 module. The central entity is the **LMS Course Unit** record (SLMCCT). The other files play supporting, reference, or guard roles.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit | SLMCCT | SLCNID (8A) | Central -- created, read, updated by SGM732 on SCRN2 (auto-locked on edit) |
| Course Unit | SGMCCU (via SGMCCUL1) | SGUNUM (6,0) | Reference -- the standard course unit that each LMS Course Unit ID maps to; read-only |
| LMS Course Unit Book | SLMCCB (via SLMCCBL1) | (not staged; accessed by LMS Course Unit ID) | Guard -- an Active book for the same ID blocks setting the record Inactive |
| School User | SCHUSR | SCHNUM (5,0) | Access control (via SGM580) and audit name resolution on SCRN2 |
| Menu User Preference | MENUPRF | MENPRF (10A, IBM i user ID) | Resolves the IBM i user ID to the 5-digit user number recorded in the audit trail |
| System Control | MENUCTL | (positional, chain on 1) | Screen header text shown on SCRN1 and SCRN2 |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT {
        string LmsCourseUnitId PK
        string Description
        string CourseUnitCode FK
        string Abbreviation
        string LmsClassType
        char Status
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedByUserNo
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedByUserNo FK
    }
    COURSE_UNIT {
        numeric CourseUnit PK
        numeric CourseNumber
        numeric LevelNumber
        char ClassType
        string Description
        string ShortName
        numeric NextCourseUnit
        char CertificateType
    }
    LMS_COURSE_UNIT_BOOK {
        string LmsCourseUnitId FK
        char BookStatus
    }
    SCHOOL_USER {
        numeric UserNumber PK
        string UserName
        string Password
    }
    MENU_USER_PREFERENCE {
        string UserProfile PK
        numeric UserNumber FK
        string DefaultMenu
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has unit books"
    LMS_COURSE_UNIT }o--|| COURSE_UNIT : "maps to course unit"
    LMS_COURSE_UNIT }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE }o--o| SCHOOL_USER : "resolves to user number"
```

Note: The LMS Course Unit Book link is a status guard, not a cascade -- an Active book
(BookStatus 'A') for the same LMS Course Unit ID prevents the parent record from being
set Inactive. There is no delete of books from this module.

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit (SLMCCT)

Purpose: The central data store for LMS Course Unit IDs. Each record maps one 8-character LMS Course Unit ID to a standard Course Unit and carries the LMS-specific attributes. Maintained on SCRN2. Source: physical file definition NOT staged; fields confirmed from SGM732.RPG usage and SGM732FM.DSPF field definitions.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (SLCNID) | Character 8 (PK) | Unique identifier; entered on SCRN1; displayed/editable on SCRN2 |
| Description (SLCDSC) | Character 60 | Full description; mandatory |
| Course Unit Code (SLCUSM) | Character 8 (FK) | Maps to Course Unit (SGMCCU.SGUSNM via SGMCCUL1); mandatory, must exist |
| Abbreviation (SLCABM) | Character 8 | Short LMS course abbreviation; mandatory |
| LMS Class Type (SLCCTY) | Character 10 | Class type code; validated against reference table 'SLCCTY' |
| Status (SLMSTS) | Character 1 | 'A' Active / 'I' Inactive; validated against reference table 'SZSTSF' |
| Created Date (SLMCDT) | Numeric 8,0 | YYYYMMDD; NOT set on new records (remains zero) |
| Created Time (SLMCTI) | Numeric 6,0 | HHMMSS; set on new records |
| Created By (SLMCID) | Numeric 5,0 | User number (from Menu User Preference); set on new records |
| Updated Date (SLMUDT) | Numeric 8,0 | YYYYMMDD; updated on every save; displayed on SCRN2 |
| Updated Time (SLMUTI) | Numeric 6,0 | HHMMSS; displayed on SCRN2 |
| Updated By (SLMUID) | Numeric 5,0 | User number; name resolved from School User and shown on SCRN2 |

Key design facts:
- File opened with auto-lock (A) in SGM732 F-spec -- record locked while SCRN2 is displayed.
- No delete operation exists in this module.
- Creation date is never assigned -- audit gap (see BR-012).

#### 9A.3.2 Course Unit (SGMCCU)

Purpose: The standard Course Unit Master. Each LMS Course Unit ID maps to one Course Unit by the 8-character short name (SGUSNM). Read-only in this module (chained via logical file SGMCCUL1). Source: `01_SOURCE_FILE\_SUBPROGRAMS\SGMCCU.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| Course Unit (SGUNUM) | Numeric 6,0 (PK) | Course unit number; displayed on SCRN2 |
| Course Number (SGCNUM) | Numeric 6,0 | Parent course number |
| Level Number (SGULVL) | Numeric 2,0 | Course level |
| Class Type (SGUTYP) | Character 1 | Standard class type |
| Description (SGUDSC) | Character 40 | Course unit description; displayed on SCRN2 |
| Short Name (SGUSNM) | Character 8 | The value stored as the LMS Course Unit's Course Unit code |
| Next Course Unit (SGUNCU) | Numeric 6,0 | Next unit in the sequence |
| Certificate Type (SGUCTY) | Character 1 | Certificate type |
| Maximum Size (SGUMAX) | Numeric 3,0 | Max class size |
| Minimum Size (SGUMIN) | Numeric 3,0 | Min class size |
| Created/Updated audit fields (SGUCDT...SGUUID) | Numeric | Standard audit trail |

Key design facts:
- Logical file SGMCCUL1 is keyed on SGUSNM (the short name) -- SGM732 chains it by the 8-character course unit code entered on SCRN2.
- The Course Unit fields (SGUNUM, SGCNUM, SGULVL, SGUTYP, SGUSNM, SGUNCU, SGUCTY) are the content of the change-log before/after images written by SGM732.

#### 9A.3.3 LMS Course Unit Book (SLMCCB)

Purpose: LMS course unit book records (maintained by the LMS Course Unit Book Maintenance module, S578). Read-only in this module: SGM732 scans the books for the same LMS Course Unit ID and blocks an Inactive save when any book has status 'A'. Source: physical/logical definitions NOT staged; fields confirmed from SGM732.RPG usage (SLCNID key, SLBSTS status).

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (key part) | Character 8 (PK part) | Links the book to its LMS Course Unit ID; SETLL/READE key in the guard |
| Book Status (SLBSTS) | Character 1 | 'A' Active triggers the inactivation guard |
| (other fields) | -- | Unable to determine from source code (definition not staged) |

#### 9A.3.4 School User (SCHUSR)

Purpose: Register of authorised school staff. Used by the authentication check (via SGM580) before SCRN1 opens, and to resolve the "Updated By" user number into a display name on SCRN2. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM) | Numeric 5,0 (PK) | Unique identifier for the school user |
| User Name (SCHNAM) | Character 30 | Display name shown in the audit trail on SCRN2 |
| User Password (SCHPAS) | Character 12 | Stored as plain text -- critical security risk |
| Created/Updated audit fields (SCHCDT...SCHUID) | Numeric | Standard audit trail |

#### 9A.3.5 Menu User Preference (MENUPRF)

Purpose: Maps each IBM i user profile to a default menu, job description, and a 5-digit school user number. SGM732 chains it by the IBM i user ID to obtain the user number recorded in the LMS Course Unit audit trail. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Profile (MENPRF) | Character 10 (PK) | IBM i user ID |
| Default Menu (MENDEF) | Character 6 | Default menu |
| Default Job Desc (MENJBD) | Character 10 | Default job description |
| Override OutQ (MENPRQ) | Character 10 | Output queue override |
| Users Override JobQ (MENUJQ) | Character 10 | Job queue override |
| Default G/L Company (MENCMP) | Numeric 3,0 | Default company |
| User Number (MENUSR) | Numeric 5,0 | The 5-digit school user number used in audit trails |

#### 9A.3.6 System Control (MENUCTL)

Purpose: Provides the system name and screen title text shown in the header and footer of both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source library: BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the DSPF REFFLD references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in SCRN1/SCRN2 header row 1 |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on SCRN1 row 21 and SCRN2 row 22 |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS Course Unit | Course Unit | SLMCCT -> SGMCCU | Many-to-one, validation | Confirmed | SLCUSM (8A) stores the Course Unit short name (SGUSNM). SGM732 chains SGMCCUL1 by SLCUSM on load and on save; the course unit must exist (ERR,8 otherwise). |
| R-002 | LMS Course Unit | LMS Course Unit Book | SLMCCT -> SLMCCB | One-to-many, status guard | Confirmed | SGM732 does SETLL/READE on SLMCCBL1 keyed by the LMS Course Unit ID. If any book has SLBSTS='A', saving status 'I' on the parent is blocked (ERR,12). Books are maintained in the S578 module. |
| R-003 | LMS Course Unit | School User | SLMCCT -> SCHUSR | Many-to-one, optional | Confirmed | Updated By (SLMUID) stores a School User number. SGM732 chains SCHUSR at SCRN2 load time to resolve the number into a display name (name shown only if found). |
| R-004 | Menu User Preference | School User | MENUPRF -> SCHUSR | Many-to-one, optional | Confirmed | MENUPRF.MENUSR stores a School User number. The number is the value written into SLMCID/SLMUID on save. |
| R-005 | LMS Course Unit | System Control | SLMCCT -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and screen title (CTLSCR). Chained once at program startup. No writes. |
| R-006 | LMS Course Unit | (change log) | SLMCCT -> (CHG001 log file) | Write-on-save | Partially confirmed | CHG001 is called with file 'SLMCCT  ', key SLCNID, program 'SGM732', field '*ADD '/'*CHG ', before/after images, plus a '*END' record. The physical log file name is Unable to determine from source code (CHG001 staged as placeholder only). |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| No surrogate key | The LMS Course Unit ID (SLCNID, 8A) is the only identifier. Renaming would require delete and recreate -- but no delete exists in this module, so an ID cannot be renamed at all. |
| Creation date gap | SLMCDT is zeroed in initialisation and never assigned. New records carry creation time and created by, but no creation date. |
| Change log images | The before/after images logged by CHG001 are built from the Course Unit master fields (SGUNUM, SGCNUM, SGULVL, SGUTYP, SGUSNM, SGUNCU, SGUCTY), not from the LMS record's own fields. |
| Guard scope is narrow | The Inactive guard checks LMS Course Unit Books only. Other possible references to the LMS Course Unit ID are not checked. |
| No delete function | The module supports add and update only. Records are retired by setting status Inactive. |
| Record locking | Auto-lock on SLMCCT; the DEV500 prompt (with a mismatched message text) handles contention. |
| Audit user number source | The audit user number comes from MENUPRF (by IBM i user ID), not from SGM580's output. Users without a MENUPRF record get user number 0. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLMCCT physical definition not staged | Field list derived from program usage and the DSPF. Exact key structure, uniqueness enforcement, and any additional fields are Unable to determine from source code. | Migration mapping of the primary table is partial |
| SLMCCB physical/logical definitions not staged | Only the key usage (LMS Course Unit ID) and the SLBSTS field are confirmed. | Guard behaviour documented from program usage only |
| CHG001 staged as placeholder | The change log writer's internal behaviour (log file name, retention, message handling) cannot be confirmed. | Change log migration detail missing |
| Creation date not written | SLMCDT is never set. | Incomplete audit trail in production data |
| Plain-text password in School User (SCHUSR) | SCHPAS stores plain-text passwords (12 chars). | Critical security risk (system-wide) |
| Date and reference utilities are external | DATE10, DAT507 (CTLSRC), TBLF03/TBLF04 (MMSRC) are required for display and validation. | Display/validation dependency on shared libraries |
| No FK constraints at database level | All referential integrity (course unit exists, no active books) is application-enforced. | Migration and integration risk |

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | LMS Course Unit ID (Enter) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-002 | SCRN1 | LMS Course Unit ID (Enter) | Must exist in SLMCCT | ERR,2 "LMS course unit ID does not exist." |
| V-003 | SCRN2 | LMS Course Unit ID (new record) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-004 | SCRN2 | LMS Course Unit ID (new record) | Must not already exist | ERR,5 "LMS course ID already exist." |
| V-005 | SCRN2 | Description | Must not be blank | ERR,6 "Description must be entered." |
| V-006 | SCRN2 | Course Unit | Must not be blank | ERR,7 "Course unit code must be entered." |
| V-007 | SCRN2 | Course Unit | Must exist in Course Unit Master | ERR,8 "Course unit code is not valid." |
| V-008 | SCRN2 | Abbreviation | Must not be blank | ERR,9 "LMS course abbreviation must be entered." |
| V-009 | SCRN2 | LMS Class Type | Must not be blank | ERR,10 "LMS Class type must be entered." |
| V-010 | SCRN2 | LMS Class Type | Must be a valid value in the class type reference table | ERR,11 "LMS Class type is not valid class type." |
| V-011 | SCRN2 | Status | Must not be blank and must be a valid status ('A' or 'I') | ERR,4 "Status  must be 'A'- Active or 'I' - Inactive." |
| V-012 | SCRN2 | Status = 'I' | No Active LMS Course Unit Book may exist for this ID | ERR,12 "Active LMS cours unit book exist, not allow to set inactive." |
| V-013 | SCRN2 (existing) | Record lock | Record must not be locked by another user | DEV500 prompt with ERR,3 text; user may return or retry |

## 11. Business Objects

| Business object | Description |
|---|---|
| LMS Course Unit Record | One 8-character LMS Course Unit ID mapped to a Course Unit, with description, abbreviation, class type, status, and create/update audit |
| Search Position | The current record position in SLMCCT for the entry screen (typed ID, popup selection, or roll key position, wrapping at both ends) |
| Save Result | The outcome of a Cmd07 Accept: new record written, existing record updated, or blocked with an error |
| Change Log Entry | A CHG001 record: file marker, record key, program, field marker (*ADD / *CHG / *END), before image, after image |
| Print Request | A Cmd05 action submitted as a background batch job (SGM734 via SBMPGM) |

## 12. Database Analysis

### 12.1 SLMCCT (LMS Course Unit Table)
- Access: CHAIN by SLCNID (Enter path, GETREC, update re-lock); SETLL/READ and
  SETGT/READP with wrap (roll keys); WRITER (new); UPDATR (update); UNLCK on Cmd01.
- Opened UF (update) with keyed access and auto-lock (A).
- Definition not staged: field names/types are from RPG/DSPF usage; see 9A.3.1. Marked
  "Not found" in Appendix A.

### 12.2 SGMCCU / SGMCCUL1 (Course Unit Master, logical view)
- Access: CHAIN by the 8-character course unit code (SCRN2 load and Cmd07
  validation). Read-only.
- Logical file SGMCCUL1 keyed on SGUSNM (staged in _SUBPROGRAMS).

### 12.3 SLMCCB / SLMCCBL1 (LMS Course Unit Book, logical view)
- Access: SETLL by the LMS Course Unit ID followed by READE loop (Inactive guard).
  Read-only.
- Definitions not staged; only the key part (LMS Course Unit ID) and SLBSTS are
  confirmed from usage.

### 12.4 SCHUSR (School User Master)
- Access: CHAIN by user number (SCRN2 load, "Last Updated By" name). Read-only.

### 12.5 MENUPRF (Menu User Preference)
- Access: CHAIN by IBM i user ID at startup (audit user number). Read-only.

### 12.6 MENUCTL (System Control)
- Access: CHAIN of the control record at startup (screen header). Read-only.

### 12.7 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S577) --> SGM732CL: user profile (RTVUSRPRF)
SGM732CL --> SGM580: group SCH, user, MINLVL 1, PRGNM SGM732 -> cancel code
SGM732CL --> SGM732: (no parameters)
MENUCTL --> SGM732: centred system name, control line text
MENUPRF --> SGM732: audit user number (or 0)
DATE10/DAT507 --> SGM732: system date for header and for audit date storage
SLMCCT --> SGM732: record by ID (Enter/GETREC), pages (roll keys)
SGMCCUL1 --> SGM732: course unit number + description (SCRN2 load, Cmd03, Cmd07)
TBLF03/TBLF04 --> SGM732: class type and status validation + descriptions ('?' auto-fill)
SCHUSR --> SGM732: "Last Updated By" name
SLMCCBL1 --> SGM732: book scan for the Inactive guard
SGM732 --> SLMCCT: WRITER (new) / UPDATR (update), audit fields refreshed
SGM732 --> CHG001: *ADD/*CHG log entries + *END (file SLMCCT, key SLCNID, pgm SGM732)
SGM732 --> SBMPGM: report program name SGM734 (Cmd05, background batch)
SGM733 --> SGM732: selected LMS Course Unit ID (Cmd03 SCRN1)
SGM551 --> SGM732: selected course unit (Cmd03 SCRN2)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- LMS Course Unit ID entry (SGM732FM, record format: SCRN1)
- Header row 1: centred system name (CTLCTR); "Date:" + system date (DDMMYYYY) and
  "Time:" at row 1-2 right.
- Row 2: title "LMS Course Unit Maintenance- " (inverse video).
- Row 10: "LMS Course Unit ID:" + 8-character entry field (underlined).
- Row 19: error message line (blue/highlight, 60 characters).
- Row 21: control line text (CTLSCR); row 22: "Cmd 01 = Return" and "Cmd 05 = Print
  File"; row 23: "Cmd 03 = Search LMS Course Unit", "Cmd 07 = Accept", "Cmd 09 = Add
  Rec", "Roll keys to Page".
- Function keys: F01 Return, F03 Search LMS Course Unit, F05 Print File, F07 Accept
  (no effect on this screen), F09 Add Rec, plus roll-up/roll-down for paging.

### 14.2 SCRN2 -- LMS Course Unit detail (SGM732FM, record format: SCRN2)
- Row 4: "Course Unit ID:" + 8-character field (red/blink when new-record ID not yet
  entered; turquoise in new-record mode).
- Row 6: "Description...:" + 60-character description (green); course unit description
  (40 characters, yellow) shown alongside from column 36.
- Row 8: "Course Unit...:" + 8-character code (blue) with course unit number (6,0) at
  column 29.
- Row 10: "Abbreviation..:" + 8-character abbreviation (green).
- Row 12: "LMS Class Type:" + 10-character code with a "?" hint and the class type
  description (35 characters) alongside.
- Row 14: "Status........:" + 1-character status with a "?" hint and the status
  description (35 characters, pink) alongside.
- Rows 17-18 (existing records only): "Last Updated By..:" + user number (5,0) + name
  (30 characters); "Last Updated Date:" + date (DDMMYYYY) + time (HH:MM:SS).
- Row 21: error message line (red/highlight, 60 characters).
- Row 22: control line text (CTLSCR); row 23: "Cmd 01 = Return", "Cmd 03 = Search
  Course Unit", "Cmd 07 = Accept".
- Function keys: F01 Return (releases the record lock on existing records), F03 Search
  Course Unit, F07 Accept (validate and save).

## 15. Reports

Cmd05 (Print File) on SCRN1 submits the LMS Course Unit listing report program SGM734
to run as a background batch job via SBMPGM. The display file carries the PRINT
keyword (standard) but the program itself writes no print records. SGM734's selection
and report logic is documented in the S584 package; its printer file is not part of
this module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM732 | Main program | this module's folder | Available |
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SGM732') | _SUBPROGRAMS | Available |
| DATE10 | Current date with century | _SUBPROGRAMS | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY and vice versa) | _SUBPROGRAMS | Available (CTLSRC) |
| SGM733 | LMS Course Unit ID search popup (Cmd03 SCRN1) | SGM733CL_LMS_Course_Unit_ID_Enquiry | Available |
| SGM551 | Course Unit search popup (Cmd03 SCRN2) | SGM551_Course_Unit_Search | Available |
| TBLF03 | Reference table lookup: first valid value for '?' | _SUBPROGRAMS | Available (MMSRC) |
| TBLF04 | Reference table validation and description | _SUBPROGRAMS | Available (MMSRC) |
| DEV500 | Record lock handler (prompt when record in use) | _SUBPROGRAMS | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print of SGM734) | _SUBPROGRAMS | Available (CTLSRC) |
| SGM734 | Batch print of LMS Course Unit listing (submitted by SBMPGM) | SGM734_Print_LMS_Course_Unit_List | Available |
| CHG001 | Change log writer (ADD/CHG/END entries) | _SUBPROGRAMS (placeholder only, 156 bytes) | Not found (placeholder; internal behaviour Unable to determine from source code) |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SGM732FM | SCRN1 (ID entry), SCRN2 (detail + audit trail) |

## 17. Error Handling

- 12 error messages are stored in the compile-time ERR table (60 characters each) and
  displayed on the screen error line (max display line 20 per the DSPF ERR
  specification). All messages are quoted verbatim in the Business Rules Wiki
  section 10, including original spelling (e.g. ERR,12 "Active LMS cours unit book
  exist, not allow to set inactive.").
- Record contention: the CHAIN in-use condition (98) on SLMCCT is handled by the
  DEV500 handler, which prompts the user with ERR,3 text and offers return (to SCRN1)
  or retry. Note the text mismatch (ERR,3 refers to Cmd 05 / printing).
- File not found on the startup MENUCTL chain terminates the program (indicator 99);
  not-found conditions on MENUPRF, SCHUSR, and SGMCCUL1 are handled by defaults
  (user number 0, blank name/description, error on validation).
- No explicit error recovery beyond the above; unexpected file errors fall to default
  OPM behaviour.

## 18. Security

- Entry gate: SGM580 called with MINLVL=1 and PRGNM='SGM732' from SGM732CL (School
  User group 'SCH'). Failure exits silently.
- Access level: hardcoded as 1 in SGM732CL; requires a source change to modify.
- Record locking: SLMCCT opened with auto-lock; the record is locked while SCRN2 is
  displayed for an existing record; contention is handled by DEV500.
- Delete protection: there is no delete function in this module -- records are only
  added or updated; obsolete records are retired by status 'I' (with the Active-book
  guard).
- Audit: every add/update writes change log entries (CHG001) with before/after images
  and the saving user number (from MENUPRF).
- Known risk: the School User Master stores passwords as plain text (system-wide risk,
  not specific to this module).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S577: LMS Course Unit ID Maintenance] --> CL[SGM732CL]
    CL --> A580[SGM580 auth check]
    CL --> P[SGM732]
    P --> D10[DATE10]
    P --> D507[DAT507]
    P --> P733[SGM733 search popup]
    P --> P551[SGM551 search popup]
    P --> T3[TBLF03]
    P --> T4[TBLF04]
    P --> D500[DEV500 lock handler]
    P --> SB[SBMPGM]
    SB --> R734[SGM734 batch report]
    P --> C1[CHG001 change log]
    P --> F1[SLMCCT chain/read/write]
    P --> F2[SGMCCUL1 chain]
    P --> F3[SLMCCBL1 SETLL/read]
    P --> F4[SCHUSR chain]
    P --> F5[MENUPRF chain]
    P --> F6[MENUCTL chain]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S577) | SGM732CL | Entry |
| SGM732CL | SGM580 | School User auth check (MINLVL=1, PRGNM='SGM732') |
| SGM732CL | SGM732 | Main maintenance program |
| SGM732 | DATE10 | Current date with century |
| SGM732 | DAT507 | Date conversion YMD to DMY and DMY to YMD |
| SGM732 | SGM733 | ID search popup (Cmd03 SCRN1) |
| SGM732 | SGM551 | Course Unit search popup (Cmd03 SCRN2) |
| SGM732 | TBLF03 | First valid value for '?' (class type, status) |
| SGM732 | TBLF04 | Validation and description (class type, status) |
| SGM732 | DEV500 | Record lock prompt (in-use record) |
| SGM732 | SBMPGM | Submit SGM734 batch print (Cmd05) |
| SGM732 | CHG001 | Change log entries (*ADD / *CHG / *END) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SGM732CL] --> RPG[SGM732.RPG]
    CLP --> A580[SGM580]
    RPG --> DSPF[SGM732FM display file]
    RPG --> F1[SLMCCT physical file]
    RPG --> F2[SGMCCUL1 logical file / SGMCCU]
    RPG --> F3[SLMCCBL1 logical file / SLMCCB]
    RPG --> F4[SCHUSR physical file]
    RPG --> F5[MENUPRF physical file]
    RPG --> F6[MENUCTL physical file]
    RPG --> U1[DATE10 / DAT507 date utilities]
    RPG --> U2[TBLF03 / TBLF04 reference table utilities]
    RPG --> U3[DEV500 lock handler]
    RPG --> U4[SBMPGM batch submission]
    RPG --> U5[CHG001 change log writer]
    RPG --> P733[SGM733]
    RPG --> P551[SGM551]
    U4 --> R734[SGM734 batch report]
```

## 21. Logical Architecture

Classic OPM two-screen maintenance pattern: a thin CL wrapper with an SGM580 School
User gate, one indicator-driven RPG program with an entry screen (ID + roll-key
browsing with wrap) and a detail screen (edit + sequential validation + save), a
shared change log writer for the audit trail, shared reference-table utilities for
code validation with '?' auto-fill, a record-lock handler for contention, and a batch
print submission for the listing. All referential integrity (course unit exists, no
active books) is application-enforced; there are no database-level constraints. The
module is part of the LMS family (SGM732/733/734/735/736/737) that maintains the
SLMCCT and SLMCCB libraries for the Learning Management System interface.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Moderate. One 529-line OPM RPG with four subroutines (PRINT, INITS2, PRPLOG, WRTLOG),
an indicator-driven mainline with three tags (SCR01, GETREC, SCR02), a 12-entry
compile-time error table, and seven different database files. The validation block on
Cmd07 is long but linear. No nested loops beyond the Inactive-guard READE loop.

### 23.2 Notable Patterns
- Shared LMS family pattern: SGM732 (maintain), SGM733 (enquiry/search), SGM734 (print)
  operate on the same SLMCCT library; SGM736/735/737 do the same for SLMCCB (S578,
  S582, S585).
- The change log before/after images (PRPLOG) are built from the Course Unit master
  fields (SGUNUM, SGCNUM, SGULVL, SGUTYP, SGUSNM, SGUNCU, SGUCTY) loaded via SGMCCUL1,
  not from the LMS record's own fields. On the update path the images reflect the
  Course Unit as it was when the record was first read, so a change of the Course Unit
  mapping itself is not captured in the log.
- The '?' auto-fill idiom: entering '?' fetches the first valid reference-table value
  via TBLF03 instead of validating.
- The audit user number is taken from MENUPRF (by IBM i user ID), not from the SGM580
  result; users without a MENUPRF record produce audit entries with user number 0.
- The creation DATE field (SLMCDT) is initialised to zero and never assigned -- only
  creation time and created by are set on new records.
- The DEV500 lock prompt text (ERR,3) refers to "Cmd 05" and printing, but is used for
  the record-lock situation -- a copied message that was never updated.
- The DSPF carries DDS change history from an earlier program (1991, R03M00
  generation), indicating the screen definition was copied from an older module and
  adapted.

### 23.3 Missing Documentation
- No DDS definitions for SLMCCT, SLMCCB, or SLMCCBL1 in staging (marked Not found);
  field lists are derived from program and display file usage.
- CHG001 is staged as a placeholder only (156 bytes); the change log file name,
  retention, and error behaviour are Unable to determine from source code.
- No menu definition staged, so the exact menu position of S577 cannot be verified
  from source.
- The contents of reference tables 'SLCCTY' and 'SZSTSF' are not staged; the valid
  class type and status values are those held in the shared reference table at run
  time (the error message indicates 'A'/'I' for status).

### 23.4 Commented-out / removed code
- No commented-out executable code (column 7 = '-') was found in the staged SGM732
  members; the RPG contains only normal comment lines. The CLP has no commented
  statements.
- The DSPF header retains old-generation change history (1991 VINCENT R03M00; R08M00)
  as DDS archive lines, not code.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SLMCCT | LMS Course Unit Table (primary) | Not found (definition not staged; usage confirmed in RPG/DSPF) |
| SGMCCU | Course Unit Master | Available |
| SGMCCUL1 | Course Unit logical file (keyed SGUSNM) | Available |
| SLMCCB | LMS Course Unit Book (guard) | Not found (definition not staged; usage confirmed in RPG) |
| SLMCCBL1 | LMS Course Unit Book logical file | Not found (definition not staged) |
| SCHUSR | School User Master (audit name, SGM580 reference) | Available |
| MENUPRF | Menu User Preference (audit user number) | Available |
| MENUCTL | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SGM732 | Main program | Available |
| SGM732CL | CLP (this entry) | Available |
| SGM580 | School User auth check | Available |
| DATE10 | Date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SGM733 | ID search popup | Available |
| SGM551 | Course Unit search popup | Available |
| TBLF03 | Reference table first value | Available (MMSRC) |
| TBLF04 | Reference table validation/description | Available (MMSRC) |
| DEV500 | Record lock handler | Available (CTLSRC) |
| SBMPGM | Batch submission | Available (CTLSRC) |
| SGM734 | Batch print report (submitted by SBMPGM) | Available |
| CHG001 | Change log writer | Not found (staged as placeholder only) |

### A.3 Display Files

| File | Mark |
|---|---|
| SGM732FM | Available |

### A.4 Printer Files
None in this module (SGM734's printer file belongs to the S584 package).

### A.5 Summary
- Staged and read: 3 files (RPG, CLP, DSPF) plus shared definitions in
  _SUBPROGRAMS (SGMCCU.pf, SGMCCUL1.lf, SCHUSR.pf, MENUPRF.pf, MENUCTL.pf,
  SGM580.rpg, DATE10.rpg, DAT507.rpg, DEV500.rpg, TBLF03.rpg, TBLF04.rpg, CHG001.rpg
  placeholder).
- Not found: SLMCCT, SLMCCB, SLMCCBL1 definitions; CHG001 (placeholder only).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM732.RPG | 529 | 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732.RPG |
| SGM732CL.clp | 26 | 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732CL.CLP |
| SGM732FM.DSPF | 155 | 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\SGM732FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S577 from staged source |

## Appendix D: Program Call Matrix

### From SGM732CL.clp
| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth check ('SCH', MINLVL=1, PRGNM='SGM732') | _SUBPROGRAMS |
| SGM732 | Main program | this module's folder |

### From SGM732.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DATE10 | Current date with century | _SUBPROGRAMS |
| DAT507 | Date conversion (startup DMY to YMD; SCRN2 YMD to DMY) | _SUBPROGRAMS |
| SGM733 | ID search popup (Cmd03 SCRN1, mode 'X') | SGM733CL_LMS_Course_Unit_ID_Enquiry |
| SGM551 | Course Unit search popup (Cmd03 SCRN2) | SGM551_Course_Unit_Search |
| TBLF03 | First valid value for '?' (tables SLCCTY, SZSTSF) | _SUBPROGRAMS |
| TBLF04 | Validation and description (tables SLCCTY, SZSTSF) | _SUBPROGRAMS |
| DEV500 | Record lock prompt (SLMCCT in use) | _SUBPROGRAMS |
| SBMPGM | Submit SGM734 to batch (Cmd05) | _SUBPROGRAMS |
| CHG001 | Change log entries (*ADD / *CHG / *END) | _SUBPROGRAMS (placeholder) |

### Summary Statistics
- Total external calls from SGM732: 9 (some called more than once at run time:
  DAT507 x2, TBLF03 up to x2, TBLF04 up to x2, CHG001 x2 per save).
- Database files opened: 7 (SGM732FM workstation + 6 physical/logical DISK files).

---
*End of SGM732 Complete Functional Specification -- Business View v2.0*
*Sources: 01_SOURCE_FILE\SGM732CL_LMS_Course_Unit_ID_Maintenance\ (SGM732.RPG, SGM732CL.CLP, SGM732FM.DSPF); shared definitions in 01_SOURCE_FILE\_SUBPROGRAMS\*
*Business rules and user stories embedded in full from SGM732-Business-Rules-Wiki.md and SGM732-User-Stories.md; ERD embedded in full from SGM732-ERD.md*
