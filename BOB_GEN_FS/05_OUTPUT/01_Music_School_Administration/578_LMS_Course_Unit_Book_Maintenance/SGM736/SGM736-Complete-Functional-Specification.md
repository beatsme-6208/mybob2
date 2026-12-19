# SGM736 -- LMS Course Unit Book Maintenance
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
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 / 12.6 |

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
| SGM736.RPG | 501 | Main maintenance program: two screens, add/update with validation, blue print space check, change log, batch print submission |
| SGM736CL.clp | 26 | CL controller: SGM580 School User auth check (MINLVL=1, PRGNM='SGM736'), then CALL SGM736 |
| SGM736FM.DSPF | 153 | Display file: SCRN1 (LMS Course Unit ID + Start Month entry), SCRN2 (detail + audit trail) |

All files are staged in `01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\`.

### 1.2 Scope

This specification covers the S578 menu entry (LMS Course Unit Book Maintenance): the
CL controller SGM736CL and the OPM RPG program SGM736 with its display file
SGM736FM. The module maintains the LMS Course Unit Book file (SLMCCB, accessed via
logical file SLMCCBL1): one book per LMS Course Unit ID + Start Month (1 to 10), with
a Book #, a Blue Print (40-character layout string), and an Active/Inactive status.
Records can be added and updated but not deleted. New records are always created with
status Active. Every add/update writes change log entries through the shared change
log writer CHG001. Cmd05 submits the LMS Course Unit Book listing report (SGM737) to
batch via SBMPGM. The search popups used by this module are separate programs
documented in their own packages (SGM735 in S582, SGM733 in S581); the LMS Course
Unit IDs that books must reference are maintained in S577 (SGM732).

## 2. Program Overview

### 2.1 SGM736CL.clp (CL controller)

- Declares: &MINLVL = 1, &INNBR = 0, &PRGNM = 'SGM736', plus work variables (&ASUSR,
  &USRLVL, &CANCOD, &STRNUM, &SPELVL).
- RTVUSRPRF RTNUSRPRF(&ASUSR) retrieves the calling IBM i user profile.
- CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM
  &SPELVL) -- School User authority check, School User group ('SCH'), minimum level 1,
  program name 'SGM736'.
- IF &CANCOD *NE 'OK' THEN GOTO END -- on failure the program ends silently with no
  message.
- CALL PGM(SGM736); then ENDPGM.
- No date override or other setup.

### 2.2 SGM736.RPG (main program)

- Header comment: Program Name SGM736, Created On 12/08/2026 by Janice Tay, Notes "LMS
  Course Unit Book Maintenance". No subsequent dated changes in the header.
- File specifications:
  - SGM736FM (CF, E, WORKSTN) -- display file.
  - MENUCTL (IF, E, DISK) -- system control record.
  - MENUPRF (IF, E, K, DISK) -- keyed input, user preference by user profile.
  - SCHUSR (IF, E, K, DISK) -- School User Master, keyed input.
  - SLMCCT (IF, E, K, DISK) -- LMS Course Unit Master, keyed input (validation +
    description).
  - SLMCCBL1 (UF, E, K, DISK, A) -- LMS Course Unit Book logical file, update keyed
    access with the A flag (record locked while the detail screen is displayed).
- Key list: KCCB = (WLBUSM, WLBMTH) -- the LMS Course Unit ID + Start Month key used
  for all CHAIN/SETLL/SETGT operations on SLMCCBL1 (and, at startup, for the MENUCTL
  chain).
- Error table: ERR (10 elements x 60 characters), declared on the display file
  specification line ("ERR 1 20 60").
- Subroutines: PRINT (batch print submission), INITS2 (blank SCRN2 work fields),
  PRPLOG (build the 40-character before/after image from the book record's own
  fields), WRTLOG (write the change log entries via CHG001), CHKSPC (blue print
  internal-space check).
- Tags: SCR01 (entry screen loop), GETREC (chain record + lock handling), SCR02
  (detail screen loop), ENDCHK (inside CHKSPC), END.
- External calls: DATE10, DAT507, SGM735, SGM733, TBLF03, TBLF04, DEV500, SBMPGM,
  CHG001.

### 2.3 SGM736FM.DSPF (display file)

- 24 x 80 display (DSPSIZ(24 80 *DS3)); input default is cursor-select
  (CHGINPDFT(CS)); message position row 24 (MSGLOC(24)); ERR table at line 1 with max
  display line 20 and 60-character messages; PRINT keyword present (no print records
  used by the program); REF(*LIBL/TBLBYR).
- SCRN1 ("SGM736-1", header title "LMS Course Unit Book Maintenan- ce    "):
  - Header: centred system name (CTLCTR) row 1; "Date:" + system date (SCDATE, edited
    '  /  /    ') at row 1 column 71 and "Time:" + TIME at row 2 column 71.
  - Row 10: "LMS Course Unit ID:" + WLBUSM (8A, underlined; attribute changes on
    indicator 21).
  - Row 12: "Start Month.......:" + WLBMTH (2Y0, EDTCDE(Z); attribute changes on
    indicator 22).
  - Row 19: ERROR message line (60A, blue/highlight).
  - Row 21: control line (CTLSCR).
  - Row 22: "Cmd 01 = Return" (column 3) and "Cmd 05 = Print File" (column 62).
  - Row 23: "Cmd 03 = Search LMS CrseUnit Book" (column 3), "Cmd 07 = Accept" and
    "Cmd 09 = Add Rec" (column 39), "Roll keys to Page" (column 62, green).
  - Keys: CF01 (Return), ROLLUP(88 'roll up'), ROLLDOWN(89 'roll backward'), CF03
    (Search), CF05 (Print File), CF07 (Accept), CF09 (Add Rec); KEEP and BLINK.
- SCRN2 ("SGM736-2", header title "LMS Course Unit Book Maintenance   "):
  - Row 4: "Course Unit ID:" + WLBUSM (8A) -- positioned (not input) in existing mode
    (N51), underlined/turquoise in new-record mode (51); attribute changes on
    indicator 23.
  - Row 5: course unit description WLCDSC (60A, yellow).
  - Row 7: "Start Month...:" + WLBMTH (2Y0, EDTCDE(Z)) -- positioned in existing mode,
    underlined in new mode; attribute changes on indicator 24.
  - Row 9: "Book #........:" + WLBBKN (2A) -- attribute changes on indicator 25;
    underlined when indicator 52 is off, positioned/red when 52 is on (indicator 52 is
    never set by the RPG -- see Technical Observations).
  - Row 12: "Blue Print....:" + WLBBPD (40A) -- attribute changes on indicator 26;
    positioned/blue when indicator 52 is on.
  - Row 14: "Status........:" + WLBSTS (1A) with a "?" hint (column 23, blue) and
    status description WLBSTT (35A, pink, column 26); attribute changes on indicator
    27; underlined in new-record mode.
  - Rows 17-18 (existing records only, N51): "Last Updated By..:" + WLBUID (5Y0) +
    WLBUIT (30A name); "Last Updated Date:" + VLBUDT (8Y0, DMY) + WLBUTI (6Y0,
    '  :  :  ').
  - Row 21: ERROR message line (60A, red/highlight).
  - Row 22: control line (CTLSCR).
  - Row 23: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 37).
  - Row 24 (new-record mode only, 51): "Cmd 03 = Search LMS Course Unit" (column 2).
  - Keys: CF01 (Return), CF07 (Accept), CF03 (Search, new-record mode only); KEEP and
    BLINK.
- DDS change history header shows earlier generations (1991/05/17 VINCENT R03M00;
  QPGMR R08M00); the current generation is 20260813 by TAYLH (V7R4M0).

## 3. Functional Specification

### 3.1 Start and authentication (SGM736CL)
The controller retrieves the IBM i user profile and calls SGM580 with the School User
group 'SCH', the user profile, minimum level 1, and program name 'SGM736'. If the
cancel code is not 'OK' the program ends without displaying anything. Otherwise it
calls SGM736, which runs to completion and the controller ends.

### 3.2 Initial setup (SGM736)
Before the first screen display, SGM736:
1. Chains MENUCTL (key list KCCB holds the not-yet-entered blank ID and zero month)
   to obtain the centred system name and the control line text. The not-found
   indicator (99) is set but NOT tested -- if the control record is missing, the
   header displays blank (unlike the sibling S577 module, which terminates).
2. Chains MENUPRF by the IBM i user ID (from the job descriptor); if found, the
   5-digit user number (MENUSR) is kept for the audit trail, otherwise the user number
   is set to 0.
3. Calls DATE10 to fetch the current date with century (for the header) and calls
   DAT507 to convert it from day-month-year to year-month-day for storage in the audit
   date. It also takes the current time (for the header and the audit time).
4. Blanks the entry-screen work key fields (WLBUSM, WLBMTH) and displays SCRN1 (which
   also re-initialises the SCRN2 work area via INITS2 on every display).

### 3.3 SCRN1 -- entry screen and key routing
SCRN1 shows the LMS Course Unit ID and Start Month entry fields. On each screen
refresh the key indicators (51-54) and the error indicators (21-22) are reset and the
error line is cleared.

- Cmd01 (Return): the program ends (LR set) and control returns to the menu.
- Cmd03 (Search LMS CrseUnit Book): calls the SGM735 book search popup with the work
  key fields and mode 'X'; if the user selects a book, its LMS Course Unit ID and
  Start Month are loaded into the entry fields and SCRN1 re-displays; if nothing is
  selected, control returns to SCRN1.
- Cmd05 (Print File): runs the PRINT subroutine -- submits the SGM737 listing to batch
  via SBMPGM -- then re-displays SCRN1.
- Cmd09 (Add Rec): blanks the work ID and Start Month, initialises SCRN2 (INITS2),
  sets the new-record flag (indicator 51), and goes to GETREC (which, with a blank
  key, does not find a record, so the detail screen opens in new-record mode with
  blank fields and no audit trail).
- Roll keys: the roll-up key pages forward through all book records and, at the end
  of the file, wraps back to the first record (SETLL on the blank/zero key). The
  roll-down key pages backward and, at the start of the file, wraps to the last
  record (SETGT *HIVAL). The current record's ID and Start Month are loaded into the
  entry fields and SCRN1 re-displays.
- Enter or Cmd07: the entry-path validation in 3.4 runs; on success GETREC is entered
  (record load + lock handling, then SCRN2). When Cmd07 is not the key pressed after
  the validations, control simply re-displays SCRN1.

### 3.4 Entry path -- validation before opening the detail screen
On Enter/Cmd07 at SCRN1 the following checks run in order; the first failure displays
the error on SCRN1 and re-displays the screen:
1. LMS Course Unit ID must not be blank -- error 1 ("LMS course unit ID must be
   entered."), indicator 21.
2. The ID must exist in the LMS Course Unit Master (CHAIN SLMCCT) -- error 10
   ("LMS course unit ID does not exist in LMS Course Unit Master."), indicator 21.
3. CHAIN SLMCCBL1 by the ID + Start Month:
   - Record found: the new-record flag is cleared (existing-record mode) and GETREC
     is entered.
   - Record not found: error 2 ("LMS course unit book already exist.") is shown -- a
     MISMATCHED message: the text says "already exist" but is displayed when the book
     does NOT exist. The user stays on SCRN1 and must use Cmd09 to create the book.
     Indicator 21.
4. Start Month must be between 1 and 10 -- error 4 ("Start month must be between 1
   and 10."), indicator 22.

### 3.5 GETREC -- record load, lock handling, reference resolution
- CHAIN SLMCCBL1 by the ID + Start Month, with "in use" (locked) handling:
  - If the record is locked by another user (in-use condition 98): SGM736 calls the
    shared record-lock handler DEV500 with program name 'SGM736', file name 'SLMCCB',
    the "allow return" flag on ('Y'), and the warning text of error 3 ("Determine who
    is using LMS course id before pressing Cmd 05."). DEV500 prompts the user; if the
    user chooses to return, control goes back to SCRN1; otherwise the chain is
    retried.
  - If not found (condition 99): normal path for the Cmd09 new-record flow; no record
    is loaded and SCRN2 opens in new-record mode.
- When the record is found, SGM736 loads into the work area: Book # (WLBBKN), Blue
  Print (WLBBPD), status (WLBSTS); then resolves display references:
  - Chains SLMCCT by the LMS Course Unit ID: the course unit description (SLCDSC) is
    loaded for display on row 5 (blank if the master record disappeared).
  - Calls TBLF04 on the status table 'SZSTSF' with the record's status: if valid and
    not blank, the status description is shown on row 14.
  - Calls DAT507 to convert the stored update date (year-month-day) to day-month-year
    for display, and copies the update time and update user number.
  - Chains SCHUSR by the update user number: the user name is loaded for the "Last
    Updated By" display (blank if the user no longer exists).
- SCRN2 is then displayed.

### 3.6 SCRN2 -- detail screen and key routing
On each SCRN2 refresh the key indicators (22-29, 30-36) are reset and the error line
is cleared.

- Cmd01 (Return): if a record is open (not a new record), the SLMCCBL1 record lock is
  released (UNLCK), and SCRN1 re-displays. All unsaved changes are discarded.
- Cmd03 (Search LMS Course Unit -- new-record mode only): blanks the search work
  field, calls the SGM733 LMS Course Unit ID search popup; if the user selects an ID,
  it is loaded into the Course Unit ID field and SCRN2 re-displays. If nothing is
  selected, control returns to SCRN1. In existing-record mode the key is not offered
  and does nothing.
- Cmd07 (Accept): the validation sequence in 3.7 runs; if all pass, the save in 3.8 or
  3.9 runs and control returns to SCRN1. If Cmd07 is not pressed, SCRN2 simply
  re-displays.

### 3.7 Cmd07 -- validation sequence (order of execution)
The following checks run in this order; the first failure displays the error on SCRN2
and re-displays the screen (no save):
1. (New record only) LMS Course Unit ID must not be blank -- error 1, indicator 23.
2. (New record only) The ID must exist in the LMS Course Unit Master (CHAIN SLMCCT)
   -- error 10, indicator 23.
3. (New record only) Start Month must be between 1 and 10 -- error 4, indicator 24.
4. (New record only) The ID + Start Month must not already exist in SLMCCBL1 --
   error 5 ("LMS course unit book already exist."), indicators 23 and 24.
5. Book # must not be blank -- error 6 ("Book# must be entered."), indicator 25.
6. Blue Print must not be blank -- error 7 ("Blue print must be entered."), indicator
   26; and the CHKSPC space check must pass -- error 9 ("Blue print cannot have space
   in between."), indicator 26. The check rejects a space that is followed by any
   non-blank character (internal spaces); trailing spaces are accepted.
7. Status:
   - New record: the status is forced to 'A' (Active) -- the user cannot choose the
     initial status.
   - Existing record: the status must not be blank -- error 8 ("Status  must be 'A'-
     Active or 'I' - Inactive."), indicator 27. If the value is '?', TBLF03 is called
     on table 'SZSTSF' to fetch the first valid value and the field is auto-filled.
8. The (possibly auto-filled) status must be a valid table value per TBLF04 -- error
   8 otherwise, indicator 27. On success the status description is loaded for
   display.

### 3.8 New record save (Cmd07, new-record flag set)
- The work fields are copied to the record: ID, Book #, Start Month, Blue Print,
  status.
- Audit fields set: creation time = current time; created by = user number (from
  MENUPRF or 0); update date = current date (year-month-day); update time = current
  time; updated by = user number. The creation DATE field is initialised to zero and
  is NOT assigned (see BR-012).
- WRITER SLMCCB writes the record (the staged source has no F-spec for SLMCCB itself
  -- see Technical Observations 23.2).
- Change log: PRPLOG builds the 40-character image from the book's own fields (Start
  Month, Book #, Status, Blue Print); the image is placed in the before-image
  position (LBF) and the after image (LAF) is blank; the log field marker is '*ADD  ';
  WRTLOG calls CHG001 with file 'SLMCCB  ', key = the LMS Course Unit ID (the Start
  Month is not part of the log key), program 'SGM736', the field marker, and the
  before/after images; a second CHG001 call writes the terminating record with file
  marker '*END    ' and a blank field marker.
- Control returns to SCRN1.

### 3.9 Update save (Cmd07, existing record)
- SLMCCBL1 is chained again by the ID + Start Month (re-locking the record). If the
  record no longer exists, the update is skipped silently and control returns to
  SCRN1 -- this cannot normally happen while the lock from GETREC is held.
- Change log: PRPLOG builds the image from the book fields as loaded (the BEFORE
  image); the record fields are then overwritten from the work fields (Book #, Blue
  Print, status, update date/time/by), UPDATR SLMCCB writes the update, the AFTER
  image is rebuilt, and the '*CHG  ' change log entries are written exactly as in 3.8,
  including the '*END' record.
- Control returns to SCRN1.

### 3.10 Subroutine PRINT (Cmd05)
Calls the shared batch submission utility SBMPGM with the report program name
'SGM737' as the only parameter. SBMPGM submits SGM737 as a background batch print
job; the user is not blocked (see the S585 package for SGM737's report logic).

### 3.11 Subroutine CHKSPC (blue print space check)
Scans the Blue Print field for spaces. For each space found, the scan position moves
past the following blank characters; if a non-blank character is found within the 40
positions (i.e. the space is an internal space with text after it), error 9
("Blue print cannot have space in between.") is set and the routine ends. If the
remaining characters after the space are all blank (trailing space), no error is set.
The source comment says "to validate that space is not allowed within the email
address" -- a copy-paste artifact from another program; the actual check is on the
Blue Print field.

## 4. Logical Application Structure

```
SGM736CL (CL)
  +-- SGM580   (School User authority check, MINLVL=1, PRGNM='SGM736')
  +-- SGM736   (RPG main)
       |   Files: SGM736FM (display), MENUCTL, MENUPRF, SCHUSR, SLMCCT (read),
       |          SLMCCBL1 (update, locked on edit; writes reference SLMCCB)
       |   +-- DATE10   (current date with century)
       |   +-- DAT507   (date conversion YMD <-> DMY)
       |   +-- SGM735   (Cmd03 SCRN1: LMS Course Unit Book search popup)
       |   +-- SGM733   (Cmd03 SCRN2: LMS Course Unit ID search popup, new mode)
       |   +-- TBLF03   (reference table: first valid value for '?')
       |   +-- TBLF04   (reference table: validation + description)
       |   +-- DEV500   (record lock handler)
       |   +-- SBMPGM   (batch submission of SGM737, Cmd05)
       |   +-- CHG001   (change log writer)
       +-- subroutines: PRINT, INITS2, PRPLOG, WRTLOG, CHKSPC
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The user selects LMS Course Unit Book Maintenance (S578) from the menu. SGM736CL
   performs the SGM580 School User check (minimum level 1, program 'SGM736'); on
   failure the program ends silently, on success it calls SGM736.
2. SGM736 chains MENUCTL (screen header), chains MENUPRF (audit user number; 0 if not
   found), fetches the system date (DATE10, converted YMD for storage) and time, and
   displays SCRN1.
3. On SCRN1 the user can: Cmd01 to exit; Cmd03 to pick a book (ID + Start Month) from
   the SGM735 search popup; Cmd05 to submit the SGM737 listing to batch (SBMPGM);
   Cmd09 to start a new book; roll keys to page through all books (wrapping at both
   ends); or Enter/Cmd07 to open the detail screen for an existing book (blank ID,
   unknown course unit, missing book, or invalid start month produce errors).
4. GETREC chains SLMCCBL1 (with DEV500 lock prompting on contention) and, for a found
   record, loads the fields and resolves the course unit description, status
   description, formatted update date, and the update user name, then displays SCRN2.
5. On SCRN2 the user edits the fields (Cmd03 in new-record mode opens the SGM733 LMS
   Course Unit ID search popup) and presses Cmd07. All validations run in sequence;
   the first failure shows the error and stays on SCRN2.
6. If valid, a new book is written (WRITER, status forced Active) or the existing
   book is updated (UPDATR), the update audit fields are refreshed, change log
   entries (*ADD / *CHG, plus *END) are written via CHG001, and control returns to
   SCRN1.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option: LMS Course Unit Book Maintenance] --> B[SGM736CL: SGM580 auth check MINLVL 1]
    B -->|Not authorised| C[Exit silently to menu]
    B -->|Authorised| D[SGM736: load user number, system date, screen header]
    D --> E[SCRN1: enter or search or roll through LMS Course Unit ID and Start Month]
    E --> F{Which key was pressed}
    F -->|Cmd01| G[Exit to menu]
    F -->|Cmd03| H[SGM735 book search popup fills ID and Start Month]
    H --> E
    F -->|Cmd05| I[SBMPGM submits SGM737 batch print]
    I --> E
    F -->|Cmd09 Add Rec| J[Blank ID and Start Month, open SCRN2 in new-record mode]
    F -->|Roll Up or Roll Down| E
    F -->|Enter with existing book| K[Open SCRN2 with record loaded, locked, audit trail shown]
    F -->|Enter with blank ID| L[Error: ID must be entered]
    L --> E
    F -->|Enter with unknown course unit| M[Error: ID does not exist in LMS Course Unit Master]
    M --> E
    F -->|Enter with ID and month without a book| N[Error text: LMS course unit book already exist - use Cmd09 to create]
    N --> E
    F -->|Enter with invalid Start Month| O[Error: Start month must be between 1 and 10]
    O --> E
    J --> P[SCRN2: enter Book number, Blue Print, Start Month, and for new records the course unit ID]
    K --> Q[SCRN2: existing Book number, Blue Print, and Status editable]
    P --> R{Cmd07 Accept}
    Q --> R
    R -->|Validation fails| S[Error shown on SCRN2, stay on screen]
    S --> P
    S --> Q
    R -->|Valid new record| T[Write SLMCCB record, status forced Active, write ADD change log entry]
    R -->|Valid existing record| U[Update SLMCCB record, write CHG change log entries]
    T --> V[Return to SCRN1]
    U --> V
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SGM580 cancel code = 'OK'? | No: controller ends silently (GOTO END). Yes: CALL SGM736. | SGM736CL lines 16-24 |
| D-2 | MENUPRF found for the user ID? | Yes: audit user number = MENUSR. No: audit user number = 0. | SGM736.RPG CHAIN MENUPRF 97 |
| D-3 | SCRN1: Cmd01? | End program. | SGM736.RPG KA |
| D-4 | SCRN1: Cmd03? | Call SGM735; on selection load ID + Start Month and re-display; on no selection re-display. | SGM736.RPG KC loop |
| D-5 | SCRN1: Cmd05? | Run PRINT subroutine (SBMPGM 'SGM737'), re-display. | SGM736.RPG KE |
| D-6 | SCRN1: Cmd09? | Blank ID + Start Month, INITS2, new-record flag on, go to GETREC. | SGM736.RPG KI |
| D-7 | SCRN1: roll-up key? | READ forward; at end of file wrap to first record (SETLL on blank/zero key); load key fields, re-display. | SGM736.RPG indicator 88 |
| D-8 | SCRN1: roll-down key? | READP backward; at start of file wrap to last record (SETGT *HIVAL); load key fields, re-display. | SGM736.RPG indicator 89 |
| D-9 | SCRN1: Enter/Cmd07 with blank ID? | Error 1, re-display. | SGM736.RPG WLBUSM IFEQ *BLANK |
| D-10 | SCRN1: ID not in SLMCCT? | Error 10, re-display. | SGM736.RPG CHAIN SLMCCT 99 |
| D-11 | SCRN1: CHAIN SLMCCBL1 found? | Yes: existing-record mode, GETREC. No: error 2 (mismatched text), re-display. | SGM736.RPG CHAIN SLMCCBL1 N99 / 99 |
| D-12 | SCRN1: Start Month outside 1..10? | Error 4, re-display. | SGM736.RPG WLBMTH IFLT 1 / ORGT 10 |
| D-13 | GETREC: CHAIN SLMCCBL1 in-use (98)? | DEV500 prompt (return to SCRN1 or retry). | SGM736.RPG GETREC tag, condition 98 |
| D-14 | SCRN2: Cmd01? | Release lock if existing record (N51), back to SCRN1. | SGM736.RPG KA / UNLCK |
| D-15 | SCRN2: Cmd03 (new-record mode)? | Call SGM733; on selection load ID, re-display; on no selection back to SCRN1. | SGM736.RPG KC 51 |
| D-16 | SCRN2: Cmd07? | Run the validation sequence (3.7); first failure stops with an error. | SGM736.RPG validation block, NKG re-display |
| D-17 | New record: ID blank / not in SLMCCT / invalid month / already exists? | Errors 1 / 10 / 4 / 5. | SGM736.RPG 51 validation block |
| D-18 | Book # blank? | Error 6. | SGM736.RPG WLBBKN IFEQ *BLANKS |
| D-19 | Blue Print blank, or internal space (space followed by non-blank)? | Errors 7 / 9. | SGM736.RPG WLBBPD IFEQ *BLANK / CHKSPC |
| D-20 | New record: status? | Forced to 'A' (Active). | SGM736.RPG *IN51 IFEQ '1' |
| D-21 | Existing record: status blank? | Error 8. | SGM736.RPG WLBSTS IFEQ *BLANK |
| D-22 | Status = '?'? | TBLF03 fetches first valid value, auto-fills the field. | SGM736.RPG IFEQ '?' branch |
| D-23 | Status valid per TBLF04? | No: error 8. Yes: description loaded for display. | SGM736.RPG TBLYN IFNE 'Y' |
| D-24 | Save: new-record flag set? | Yes: WRITER + *ADD log (image in before-image slot). No: re-CHAIN (skip if not found), UPDATR + *CHG log. | SGM736.RPG 51 / N51 |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| SCRN1 idle | Program start; after any SCRN1 re-display | Cmd01 (end), Cmd03 (book popup), Cmd05 (print), Cmd09 (new record), roll keys (page), Enter/Cmd07 (open detail or error) |
| SCRN2 new record | Cmd09 on SCRN1 | Cmd01 (discard, back to SCRN1), Cmd03 (course unit ID popup), Cmd07 (validate and write, or error) |
| SCRN2 existing record (locked) | Enter/Cmd07 on SCRN1 with an existing book | Cmd01 (release lock, discard, back to SCRN1), Cmd07 (validate and update, or error) |
| Record in use (another user holds lock) | CHAIN SLMCCBL1 in-use condition on GETREC | DEV500 prompt: user returns to SCRN1 or retries the chain |

Persistent record states (SLMCCB): a record is created with status Active (forced)
and can be changed between Active and Inactive on update. No deletion transition
exists.

## 8. Business Rules

Full list from `SGM736-Business-Rules-Wiki.md` (embedded in full):

### BR-001: School User Authentication Required
Only users with a registered School User account can open this module. The CL controller (SGM736CL) retrieves the IBM i user profile and calls SGM580 with the School User group, the user profile, and program name 'SGM736' before showing any screen. If the check fails (cancel code not 'OK'), the program ends silently with no message. Pass: SCRN1 opens. Fail: the program exits silently and the user returns to the calling menu.
Source: SGM736CL lines 16-19 (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Access Level Minimum of 1 Required
The minimum access level required to use this module is 1. The threshold (&MINLVL) is fixed at 1 in the controller and cannot be changed without a source code change and recompile.
Source: SGM736CL line 3 (DCL &MINLVL VALUE(1)).

### BR-003: A Book Is Uniquely Identified by LMS Course Unit ID Plus Start Month
The key of the LMS Course Unit Book is the combination of the 8-character LMS Course Unit ID and the 2-digit Start Month. One book per LMS Course Unit ID per start month. The key fields are fixed once the record exists: on the detail screen they are displayed, not editable, in existing-record mode (the detail-screen Cmd03 search is only offered in new-record mode). A second book for the same combination is rejected by the duplicate check; a book cannot be re-keyed -- edit and recreate instead.
Source: SGM736 -- KLIST KCCB (WLBUSM, WLBMTH) used for all CHAIN/SETLL/SETGT on SLMCCBL1; SCRN2 new-record validation CHAIN SLMCCBL1 found leads to ERR,5 "LMS course unit book already exist."; DSPF SCRN2 shows WLBUSM/WLBMTH positioned (not input) when indicator 51 is off.

### BR-004: The LMS Course Unit ID Must Exist in the LMS Course Unit Master
The LMS Course Unit ID entered on the entry screen (or saved on a new book) must already exist in the LMS Course Unit Master (SLMCCT) -- the library maintained in S577. Fail: "LMS course unit ID does not exist in LMS Course Unit Master." is shown. The course unit description is displayed read-only on the detail screen, resolved from the LMS Course Unit Master.
Source: SGM736 -- CHAIN SLMCCT by WLBUSM (entry path and new-record path) not found leads to ERR,10; SCRN2 load chains SLMCCT and loads SLCDSC into the description display.

### BR-005: Start Month Must Be Between 1 and 10
The Start Month must be a whole number from 1 to 10 inclusive; months 11 and 12 are not allowed. Fail: "Start month must be between 1 and 10." The limit is a business constraint hardwired in the program.
Source: SGM736 -- WLBMTH IFLT 1 / ORGT 10 checks (entry path, indicator 22; new-record path, indicator 24) leading to ERR,4.

### BR-006: New Records Are Created Only via the Add Rec Key
A new book is started only by pressing Cmd09 (Add Rec) on the entry screen. Pressing Enter with an LMS Course Unit ID + Start Month that has no book record yet does not open a new-record screen; it shows "LMS course unit book already exist." (mismatched text -- shown when the book does NOT exist) and the user stays on the entry screen.
Source: SGM736 -- KI (Cmd09) sets indicator 51 (new record), blanks the key fields, and tags GETREC; Enter path CHAIN SLMCCBL1 not found (indicator 99) leads to ERR,2 "LMS course unit book already exist."

### BR-007: Book # Is Mandatory
The Book # (2 characters) must not be blank when saving. Fail: "Book# must be entered." is shown on SCRN2.
Source: SGM736 -- WLBBKN IFEQ *BLANKS check leading to ERR,6 (indicator 25).

### BR-008: Blue Print Is Mandatory
The Blue Print (40 characters) must not be blank when saving. Fail: "Blue print must be entered." is shown on SCRN2.
Source: SGM736 -- WLBBPD IFEQ *BLANK check leading to ERR,7 (indicator 26).

### BR-009: Blue Print Cannot Have a Space in Between
The Blue Print must not contain a space that is followed by any non-blank character (no internal spaces within the layout string); trailing spaces at the end of the entry are accepted. The source comment refers to an "email address" (a copy-paste artifact from another program). Fail: "Blue print cannot have space in between." is shown on SCRN2.
Source: SGM736 CHKSPC subroutine -- SCAN ' ' in WLBBPD; per space, skip following blanks; if a non-blank is found within 40 positions (C2 IFLE 40) the error 9 message is set (indicator 26).

### BR-010: New Books Are Always Created Active
When a new book record is saved, the status is forced to 'A' (Active). The user does not choose the initial status; to retire a book later, the user must edit the record and set status 'I'.
Source: SGM736 -- SCR02: *IN51 IFEQ '1' (new-record mode): MOVEL 'A' WLBSTS before the status validation.

### BR-011: Status Must Be Entered and Must Be a Valid Status on Update
On an existing book, the Status must not be blank and must be a valid value in the shared status reference table; per the error message the expected values are 'A' (Active) or 'I' (Inactive). The description is displayed read-only. '?' auto-fills with the first valid value; any other invalid value is rejected. Fail (blank or invalid): "Status  must be 'A'- Active or 'I' - Inactive."
Source: SGM736 -- existing-record path: WLBSTS IFEQ *BLANK leads to ERR,8 (indicator 27); WLBSTS IFEQ '?' calls TBLF03 on table 'SZSTSF'; TBLF04 validation (TBLYN not 'Y') leads to ERR,8; description loaded into WLBSTT.

### BR-012: Creation Date Is Not Set on New Records
When a new book is written, the update audit fields (date, time, by) and the creation time and created-by fields are populated, but the creation DATE field is not set -- it remains zero from initialisation. New books therefore show a zero/blank creation date while creation time and created by are populated: a data-integrity gap in the current implementation (same gap as S577).
Source: SGM736 -- INITS2 zeroes SLBCDT, SLBCTI, SLBCID; the WRITER path sets SLBCTI (time), SLBCID (user number) and SLBUDT, SLBUTI, SLBUID, but SLBCDT is never assigned.

### BR-013: Update Audit Trail Recorded on Every Save
Every time a book is saved, the system records the current date, time, and the saving user's number. On an existing book the update audit fields are refreshed and the creation audit fields are preserved. The audit trail on SCRN2 (Last Updated By number and name, Last Updated Date, Last Updated Time) always reflects the most recent save; the display name is resolved from the School User Master, and if the user account no longer exists only the number is shown. The audit section is hidden for new records.
Source: SGM736 -- WRITER/UPDATR paths set SLBUDT (WSYSD8), SLBUTI (TTIME), SLBUID (INUSR#); SCRN2 load resolves SLBUID to SCHNAM via CHAIN SCHUSR; DSPF rows 17-18 are conditional on N51.

### BR-014: The Saving User Number Comes From the Menu User Preference
The user number recorded in the audit trail is not the IBM i user profile; it is the 5-digit user number looked up from the Menu User Preference file by the IBM i user ID. If the user ID has no preference record, the number is recorded as zero, which cannot later be resolved to a name.
Source: SGM736 -- CHAIN MENUPRF by USERID; found: INUSR# = MENUSR, else INUSR# = 0.

### BR-015: Every Add and Change Is Written to a Change Log
Each save writes change log entries through the shared change log writer (CHG001): one entry of type '*ADD  ' for a new book, '*CHG  ' entries for an update. Each entry carries the file name ('SLMCCB'), the record key (the LMS Course Unit ID -- the Start Month is not part of the log key), the program name ('SGM736'), and before/after images built from the book record's own fields (Start Month, Book #, Status, Blue Print, packed into 40 characters). A terminating '*END' entry follows each save. Note: for the ADD entry the image is placed in the before-image slot with a blank after image (reversed relative to the sibling S577 module).
Source: SGM736 -- PRPLOG/WRTLOG subroutines; CALL CHG001 with LOGFIL 'SLMCCB  ', LOGKEY SLBUSM, LOGFLD '*ADD  '/'*CHG  ', LOGPGM 'SGM736', LBF, LAF; final CALL CHG001 with LOGFIL '*END    '.

### BR-016: Record Lock Protection While the Detail Screen Is Open
The LMS Course Unit Book file is opened for update with the A flag; when the detail screen is displayed for an existing book, the record is locked. If another user has the same record locked, the record-lock handler (DEV500) prompts with the message "Determine who is using LMS course id before pressing Cmd 05." and offers to return to the entry screen or retry. Two users cannot edit the same book simultaneously. The lock is released on Cmd01 (UNLCK). The prompt text is a mismatch (it refers to Cmd 05 / printing) -- a cosmetic defect.
Source: SGM736 -- F-spec SLMCCBL1 (UF E K DISK A); GETREC: CHAIN condition 98 (in use) leads to CALL DEV500 with PGMNAM 'SGM736', FILNAM 'SLMCCB', WRNMSG ERR,3; SCR02 Cmd01: N51 UNLCK SLMCCBL1.

### BR-017: Roll-Up Wraps from Last to First; Roll-Down Wraps from First to Last
On the entry screen, the roll-up key pages forward through all book records and wraps to the first record at the end of the file; the roll-down key pages backward and wraps to the last record at the beginning of the file. The current record's ID and Start Month are loaded into the entry fields. Users can browse continuously in both directions.
Source: SGM736 -- indicator 88 (roll up): READ SLMCCBL1, on EOF (55) SETLL on the blank/zero key and READ; indicator 89 (roll down): READP SLMCCBL1, on BOF (55) SETGT *HIVAL and READP.

### BR-018: Cmd05 Prints via a Batch Job
Pressing Cmd05 (Print File) on the entry screen submits the LMS Course Unit Book report (SGM737) to run as a background batch job through the shared batch submission utility (SBMPGM). The user is not blocked and can continue working immediately (SGM737 is documented in S585).
Source: SGM736 PRINT subroutine -- CALL SBMPGM PARM('SGM737' PGNAME 10).

### BR-019: Cmd03 Search Popups for Book and Course Unit ID
On the entry screen, Cmd03 opens the LMS Course Unit Book search popup (SGM735); selecting an entry fills both the LMS Course Unit ID and the Start Month fields. On the detail screen, Cmd03 (offered only in new-record mode) opens the LMS Course Unit ID search popup (SGM733); selecting an entry fills the LMS Course Unit ID field. In existing-record mode the detail-screen Cmd03 key is not offered (the key fields cannot be changed).
Source: SGM736 -- KC on SCRN1: CALL SGM735 with WLBUSM/XLBUSM, WLBMTH/XLBMTH and mode 'X'; KC on SCRN2 (51): CALL SGM733 with WLBUSM/XLBUSM and mode 'X'; DSPF SCRN2 Cmd03 text conditional on 51.

### BR-020: Dates Stored as Plain Numeric in YYYYMMDD Format
Audit dates are stored internally as 8-digit numeric values in year-month-day order. The detail screen displays the updated date converted to day-month-year format (via DAT507), and the entry-screen header shows the system date in day-month-year format. In a migration or data extract, audit date fields appear as 8-digit numbers unless converted.
Source: SGM736 -- DAT507 calls: startup converts SCDATE DMY to YMD (WSYSD8) for storage in SLBUDT; SCRN2 load converts SLBUDT YMD to DMY (VLBUDT) for display.

## 9. User Stories

Full list from `SGM736-User-Stories.md` (embedded in full):

### US-001 | Secure Access to LMS Course Unit Book Maintenance
As a **School Administrator**, I want to be sure that only authorised school staff can open the LMS Course Unit Book Maintenance module, so that the LMS course unit book data is protected from unauthorised changes.

Acceptance Criteria:
- Given a staff member opens the LMS Course Unit Book Maintenance module, when the system checks the user's identity against the registered School Users with minimum access level 1 for program 'SGM736', then only authorised users are allowed in; everyone else is turned away before the screen is shown.
- Given an authorised user passes the access check, then the entry screen (SCRN1) opens and the user can proceed.
- Given an unauthorised user attempts to open the module, then the screen never appears and the user is returned to the previous menu without an error message.

Business Rules Covered: BR-001 (access check required), BR-002 (minimum access level 1 applies)

### US-002 | Find and Browse LMS Course Unit Books
As a **School Administrator**, I want to quickly find a specific LMS Course Unit Book -- either by typing the LMS Course Unit ID and Start Month, searching from a popup, or paging through the list with the roll keys -- so that I can get to the book record I need without wasting time, regardless of whether I remember the exact ID and month.

Acceptance Criteria:
- Given I know the ID and month: I can type the 8-character LMS Course Unit ID and the Start Month (1 to 10) into the entry screen and press Enter; the system loads that book into the detail screen.
- Given I type a blank ID and press Enter: the system shows "LMS course unit ID must be entered." and stays on the entry screen.
- Given I type an ID that is not in the LMS Course Unit Master and press Enter: the system shows "LMS course unit ID does not exist in LMS Course Unit Master." and stays on the entry screen.
- Given I type an ID + Start Month that has no book record yet and press Enter: the system shows "LMS course unit book already exist." (a confusing message -- it is shown when the book does NOT exist) and I use Cmd09 to create the new book instead.
- Given I type a Start Month outside 1..10 and press Enter: the system shows "Start month must be between 1 and 10." and stays on the entry screen.
- Given I do not know the ID: I can press Cmd03 to open the LMS Course Unit Book search popup, browse, and select a book; the system fills in both the ID and the Start Month for me.
- Given I want to browse: I can page forward or backward through all book records one at a time using the roll keys; the list wraps around at the beginning and the end.
- Given I press the Exit key at any time on the entry screen: the module closes and I return to the menu.

Business Rules Covered: BR-004 (course unit must exist), BR-005 (Start Month 1..10), BR-006 (new record via Cmd09 only; mismatched not-found message), BR-017 (roll keys wrap at both ends), BR-019 (Cmd03 search popup)

### US-003 | Create a New LMS Course Unit Book
As a **School Administrator**, I want to create a new LMS Course Unit Book for an existing LMS Course Unit ID and a Start Month, with a Book # and a Blue Print, so that the LMS has a book record for this course unit term.

Acceptance Criteria:
- Given I press Cmd09 (Add Rec) on the entry screen: the ID and Start Month are blanked and the detail screen opens in new-record mode with blank fields and no audit trail shown.
- Given I enter a new (not yet existing) LMS Course Unit ID (valid or via the Cmd03 search popup), a Start Month between 1 and 10, a Book #, and a Blue Print, then press Cmd07: the system creates the book with status Active, and records who created it and when.
- Given I try to use an ID + Start Month that already has a book: the system shows "LMS course unit book already exist." and I must choose a different combination.
- Given I leave the Book # or Blue Print blank, enter an invalid course unit, or use a Start Month outside 1..10: the system shows the matching error and waits for me to correct it before saving.
- Given I type '?' in the status field on a new record: the status is not used -- new books are always saved with status Active.
- Given I press Cmd01 (Return) instead of saving: nothing is created and I return to the entry screen.

Business Rules Covered: BR-003 (ID + Start Month key), BR-004 (valid course unit), BR-005 (Start Month range), BR-007 (Book # mandatory), BR-008 (Blue Print mandatory), BR-009 (no internal spaces in Blue Print), BR-010 (status forced Active on creation)

### US-004 | Edit an Existing LMS Course Unit Book
As a **School Administrator**, I want to update the Book #, Blue Print, or status of an existing book, so that the book data stays accurate as courses change.

Acceptance Criteria:
- Given I enter an existing ID + Start Month and press Enter: the detail screen shows the current Book #, Blue Print, status (with its description), the course unit description, and the audit trail -- who last updated it, the date, and the time.
- Given I edit the Book #, Blue Print, or status and press Cmd07: the system saves the change, records who made this update and when, and writes a change log entry with before and after images.
- Given I press Cmd01: my changes are discarded and the original book is unchanged; the record lock is released.
- Given another user already has the same book open for editing: the system prompts me to determine who is using the record before continuing; I may return to the entry screen or retry.
- Given I try to change the LMS Course Unit ID or Start Month of an existing book: the key fields are not editable in existing-record mode; to re-key a book I must create a new one and retire the old one.

Business Rules Covered: BR-003 (key fields fixed), BR-007 (Book # mandatory), BR-008 (Blue Print mandatory), BR-009 (Blue Print spaces), BR-013 (update audit recorded), BR-014 (user number from menu preference), BR-015 (change log written), BR-016 (record lock protection)

### US-005 | Control the Book Status
As a **School Administrator**, I want to set a book Active or Inactive, with the valid values validated against the shared status reference, so that obsolete books can be retired without being deleted.

Acceptance Criteria:
- Given I clear the status and press Cmd07 on an existing book: the system shows "Status  must be 'A'- Active or 'I' - Inactive." and I must enter a status.
- Given I enter an invalid status value and press Cmd07: the system shows the same status error and I must correct it.
- Given I enter '?' in the status field and press Cmd07: the system fills the field with the first valid status value and validates it.
- Given I set the status to 'I' (Inactive) and press Cmd07: the system saves the book with status Inactive (there is no additional guard in this module -- the guard preventing inactivation of a course unit that still has active books sits in the sibling S577 module when inactivating the parent course unit record).

Business Rules Covered: BR-010 (new books forced Active), BR-011 (valid status on update, '?' auto-fill)

### US-006 | Print the LMS Course Unit Book Listing
As a **School Administrator or Manager**, I want to produce a printed listing of the LMS Course Unit Book records, so that management can review the book library on paper and verify it is correct and up to date.

Acceptance Criteria:
- Given I press Cmd05 (Print File) on the entry screen: the system submits a batch job to print the LMS Course Unit Book listing (report program SGM737).
- Given the job is submitted: I do not have to wait for it to finish; I can continue working immediately.
- Given the report runs: it shows the LMS Course Unit Book records.

Business Rules Covered: BR-018 (batch print submits SGM737 to background via SBMPGM)

Note for Business Owners: The print function depends on the shared batch job submission utility (SBMPGM) and the report program SGM737 (documented in S585). If these are not available in the target environment, the print function will not work.

## 9A. Embedded ERD (Business View)

Full content of `SGM736-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Five database files are accessed by the SGM736 module. The central entity is the **LMS Course Unit Book** record (SLMCCB, accessed via logical file SLMCCBL1). The other files play supporting, reference, or control roles.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS Course Unit Book | SLMCCB (via SLMCCBL1) | LMS Course Unit ID (8A) + Start Month (2,0) | Central -- created, read, updated by SGM736 on SCRN2 (locked on edit) |
| LMS Course Unit | SLMCCT | LMS Course Unit ID (8A) | Reference -- the course unit master that each book must belong to; validation + description display |
| School User | SCHUSR | User Number (5,0) | Access control (via SGM580) and audit name resolution on SCRN2 |
| Menu User Preference | MENUPRF | User Profile (10A, IBM i user ID) | Resolves the IBM i user ID to the 5-digit user number recorded in the audit trail |
| System Control | MENUCTL | (control record, chain at startup) | Screen header text shown on SCRN1 and SCRN2 |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    LMS_COURSE_UNIT_BOOK {
        string LmsCourseUnitId PK FK
        numeric StartMonth PK
        string BookNumber
        string BluePrint
        char Status
        numeric CreatedDate
        numeric CreatedTime
        numeric CreatedByUserNo
        numeric UpdatedDate
        numeric UpdatedTime
        numeric UpdatedByUserNo FK
    }
    LMS_COURSE_UNIT {
        string LmsCourseUnitId PK
        string Description
        string CourseUnitCode
        string Abbreviation
        string LmsClassType
        char Status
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
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    LMS_COURSE_UNIT ||--o{ LMS_COURSE_UNIT_BOOK : "has unit books"
    LMS_COURSE_UNIT_BOOK }o--o| SCHOOL_USER : "updated by"
    MENU_USER_PREFERENCE }o--o| SCHOOL_USER : "resolves to user number"
```

Note: The LMS Course Unit Book link to LMS Course Unit is a validation-only
relationship -- the book's LMS Course Unit ID must exist in the LMS Course Unit
Master (SLMCCT) at entry time and at new-record save time; the master's description
is displayed read-only on the detail screen. There is no cascade and no delete of
books from this module.

### 9A.3 Entity Definitions

#### 9A.3.1 LMS Course Unit Book (SLMCCB)

Purpose: The central data store for LMS Course Unit Books. Each record is one book for one LMS Course Unit ID and one Start Month. Maintained on SCRN2. Source: physical/logical file definitions NOT staged; fields confirmed from SGM736.RPG usage and SGM736FM.DSPF field definitions.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID (SLBUSM) | Character 8 (PK part 1) | Links the book to its LMS Course Unit; entered on SCRN1; must exist in SLMCCT |
| Start Month (SLBMTH) | Numeric 2,0 (PK part 2) | Start month of the book, 1 to 10; entered on SCRN1 |
| Book # (SLBBKN) | Character 2 | Book number; mandatory |
| Blue Print (SLBBPD) | Character 40 | Book blue print layout string; mandatory; no internal spaces |
| Status (SLBSTS) | Character 1 | 'A' Active / 'I' Inactive; forced 'A' on creation; validated against reference table 'SZSTSF' on update |
| Created Date (SLBCDT) | Numeric 8,0 | YYYYMMDD; NOT set on new records (remains zero) |
| Created Time (SLBCTI) | Numeric 6,0 | HHMMSS; set on new records |
| Created By (SLBCID) | Numeric 5,0 | User number (from Menu User Preference); set on new records |
| Updated Date (SLBUDT) | Numeric 8,0 | YYYYMMDD; updated on every save; displayed on SCRN2 |
| Updated Time (SLBUTI) | Numeric 6,0 | HHMMSS; displayed on SCRN2 |
| Updated By (SLBUID) | Numeric 5,0 | User number; name resolved from School User and shown on SCRN2 |

Key design facts:
- Logical file SLMCCBL1 is opened UF (update), externally described, keyed (K), with the A flag -- record locked while SCRN2 is displayed for an existing book.
- The WRITER/UPDATR operations in the staged source reference the physical file name SLMCCB, which has no F-spec in the staged member -- see 9A.6.
- No delete operation exists in this module.
- Creation date is never assigned -- audit gap (see BR-012).

#### 9A.3.2 LMS Course Unit (SLMCCT)

Purpose: The LMS Course Unit Master, maintained in S577 (SGM732). Read-only in this module: SGM736 chains it by the entered LMS Course Unit ID to reject unknown course units and to display the course unit description on SCRN2. Source: physical file definition NOT staged; fields confirmed from SGM736.RPG usage (key field 8A, SLCDSC description 60A) and from the S577 module documentation.

| Field | Type | Business meaning |
|---|---|---|
| LMS Course Unit ID | Character 8 (PK) | Unique identifier; the value SGM736 chains with (work field WLBUSM) |
| Description (SLCDSC) | Character 60 | Course unit description; displayed on SCRN2 row 5 |
| (other fields) | -- | Maintained and documented in S577; not used by this module |

#### 9A.3.3 School User (SCHUSR)

Purpose: Register of authorised school staff. Used by the authentication check (via SGM580) before SCRN1 opens, and to resolve the "Updated By" user number into a display name on SCRN2. Source: `01_SOURCE_FILE\_SUBPROGRAMS\SCHUSR.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Number (SCHNUM) | Numeric 5,0 (PK) | Unique identifier for the school user |
| User Name (SCHNAM) | Character 30 | Display name shown in the audit trail on SCRN2 |
| User Password (SCHPAS) | Character 12 | Stored as plain text -- critical security risk |
| Created/Updated audit fields (SCHCDT...SCHUID) | Numeric | Standard audit trail |

#### 9A.3.4 Menu User Preference (MENUPRF)

Purpose: Maps each IBM i user profile to a default menu, job description, and a 5-digit school user number. SGM736 chains it by the IBM i user ID to obtain the user number recorded in the LMS Course Unit Book audit trail. Source: `01_SOURCE_FILE\_SUBPROGRAMS\MENUPRF.pf` (staged).

| Field | Type | Business meaning |
|---|---|---|
| User Profile (MENPRF) | Character 10 (PK) | IBM i user ID |
| Default Menu (MENDEF) | Character 6 | Default menu |
| Default Job Desc (MENJBD) | Character 10 | Default job description |
| Override OutQ (MENPRQ) | Character 10 | Output queue override |
| Users Override JobQ (MENUJQ) | Character 10 | Job queue override |
| Default G/L Company (MENCMP) | Numeric 3,0 | Default company |
| User Number (MENUSR) | Numeric 5,0 | The 5-digit school user number used in audit trails |

#### 9A.3.5 System Control (MENUCTL)

Purpose: Provides the system name and screen title text shown in the header and footer of both SCRN1 and SCRN2. Accessed as a single control record. Read-only. Source library: BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the DSPF references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in SCRN1/SCRN2 header row 1 |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on SCRN1 row 21 and SCRN2 row 22 |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS Course Unit Book | LMS Course Unit | SLMCCB -> SLMCCT | Many-to-one, validation | Confirmed | The book's LMS Course Unit ID (SLBUSM) must exist in SLMCCT. SGM736 chains SLMCCT on the entry-screen Enter path (ERR,10) and on the new-record save path (ERR,10), and again at SCRN2 load to display the description (SLCDSC). |
| R-002 | LMS Course Unit Book | School User | SLMCCB -> SCHUSR | Many-to-one, optional | Confirmed | Updated By (SLBUID) stores a School User number. SGM736 chains SCHUSR at SCRN2 load time to resolve the number into a display name (name shown only if found). |
| R-003 | Menu User Preference | School User | MENUPRF -> SCHUSR | Many-to-one, optional | Confirmed | MENUPRF.MENUSR stores a School User number. The number is the value written into SLBCID/SLBUID on save. |
| R-004 | LMS Course Unit Book | System Control | SLMCCB -> MENUCTL | Many-to-one, read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and screen title (CTLSCR). Chained once at program startup (result indicator set but not tested). No writes. |
| R-005 | LMS Course Unit Book | (change log) | SLMCCB -> (CHG001 log file) | Write-on-save | Partially confirmed | CHG001 is called with file 'SLMCCB  ', key = LMS Course Unit ID only, program 'SGM736', field marker '*ADD  '/'*CHG  ' (and a terminating '*END    ' record), with before/after images built from Start Month, Book #, Status, Blue Print. The physical log file name is Unable to determine from source code (CHG001 staged as placeholder only). |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Composite natural key | The book key is LMS Course Unit ID (8A) + Start Month (2,0). No surrogate key exists. Re-keying requires creating a new book and retiring the old one (no delete exists). |
| Creation date gap | SLBCDT is zeroed in initialisation and never assigned. New books carry creation time and created by, but no creation date (same gap as S577). |
| Change log images | The before/after images logged by CHG001 are built from the book's own fields (Start Month, Book #, Status, Blue Print) packed into 40 characters -- unlike S577, where the images were a Course Unit master snapshot. |
| Change log key scope | The log key is the LMS Course Unit ID only; the Start Month is not included. |
| ADD image layout | For ADD entries the image is placed in the before-image slot with a blank after image (the reverse of S577). |
| No delete function | The module supports add and update only. Books are retired by setting status Inactive. |
| Record locking | SLMCCBL1 opened for update with the A flag; the DEV500 prompt (with a mismatched message text, ERR,3) handles contention; UNLCK on Cmd01. |
| Audit user number source | The audit user number comes from MENUPRF (by IBM i user ID), not from SGM580's output. Users without a MENUPRF record get user number 0. |
| Write target ambiguity | WRITER/UPDATR reference SLMCCB while only SLMCCBL1 is defined in the staged F-specs; the exact write path is Unable to determine from source code. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLMCCB / SLMCCBL1 definitions not staged | Field list derived from program usage and the DSPF. Exact key structure, uniqueness enforcement, and any additional fields are Unable to determine from source code. | Migration mapping of the primary table is partial |
| SLMCCT definition not staged in this module | Only the key field (8A) and SLCDSC are confirmed from SGM736 usage; full definition documented in S577. | Cross-module mapping dependency |
| CHG001 staged as placeholder | The change log writer's internal behaviour (log file name, retention, message handling) cannot be confirmed. | Change log migration detail missing |
| Creation date not written | SLBCDT is never set. | Incomplete audit trail in production data |
| Plain-text password in School User (SCHUSR) | SCHPAS stores plain-text passwords (12 chars). | Critical security risk (system-wide) |
| Date and reference utilities are external | DATE10, DAT507 (CTLSRC), TBLF03/TBLF04 (MMSRC) are required for display and validation. | Display/validation dependency on shared libraries |
| No FK constraints at database level | The course-unit-exists rule is application-enforced only. | Migration and integration risk |
| Write target ambiguity | WRITER/UPDATR SLMCCB with no SLMCCB F-spec in the staged source; only SLMCCBL1 (UF E K DISK A) is defined. | Migration must confirm the actual write path on the live system |

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | LMS Course Unit ID (Enter/Cmd07) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-002 | SCRN1 | LMS Course Unit ID (Enter/Cmd07) | Must exist in SLMCCT (LMS Course Unit Master) | ERR,10 "LMS course unit ID does not exist in LMS Course Unit Master." |
| V-003 | SCRN1 | LMS Course Unit ID + Start Month (Enter/Cmd07) | A book record must exist | ERR,2 "LMS course unit book already exist." (mismatched text -- shown when the book does NOT exist; use Cmd09 to create) |
| V-004 | SCRN1 | Start Month (Enter/Cmd07) | Must be between 1 and 10 | ERR,4 "Start month must be between 1 and 10." |
| V-005 | SCRN2 | LMS Course Unit ID (new record) | Must not be blank | ERR,1 "LMS course unit ID must be entered." |
| V-006 | SCRN2 | LMS Course Unit ID (new record) | Must exist in SLMCCT | ERR,10 "LMS course unit ID does not exist in LMS Course Unit Master." |
| V-007 | SCRN2 | Start Month (new record) | Must be between 1 and 10 | ERR,4 "Start month must be between 1 and 10." |
| V-008 | SCRN2 | LMS Course Unit ID + Start Month (new record) | Must not already exist | ERR,5 "LMS course unit book already exist." |
| V-009 | SCRN2 | Book # | Must not be blank | ERR,6 "Book# must be entered." |
| V-010 | SCRN2 | Blue Print | Must not be blank | ERR,7 "Blue print must be entered." |
| V-011 | SCRN2 | Blue Print | Must not have a space followed by a non-blank character (no internal spaces) | ERR,9 "Blue print cannot have space in between." |
| V-012 | SCRN2 | Status (existing record) | Must not be blank and must be a valid status ('A' or 'I') | ERR,8 "Status  must be 'A'- Active or 'I' - Inactive." |
| V-013 | SCRN2 (existing) | Record lock | Record must not be locked by another user | DEV500 prompt with ERR,3 text; user may return or retry |

## 11. Business Objects

| Business object | Description |
|---|---|
| LMS Course Unit Book Record | One LMS Course Unit ID + Start Month with Book #, Blue Print, status, and create/update audit |
| Search Position | The current record position in SLMCCBL1 for the entry screen (typed key, popup selection, or roll key position, wrapping at both ends) |
| Save Result | The outcome of a Cmd07 Accept: new book written (status Active), existing book updated, or blocked with an error |
| Blue Print Validation Result | The CHKSPC outcome for the 40-character layout string (internal-space rejection, trailing spaces accepted) |
| Change Log Entry | A CHG001 record: file marker, record key (LMS Course Unit ID only), program, field marker (*ADD / *CHG / *END), before image, after image |
| Print Request | A Cmd05 action submitted as a background batch job (SGM737 via SBMPGM) |

## 12. Database Analysis

### 12.1 SLMCCB / SLMCCBL1 (LMS Course Unit Book)
- Access: CHAIN by the KCCB key (LMS Course Unit ID + Start Month) on the entry path,
  GETREC, the new-record duplicate check, and the update re-lock; SETLL/READ and
  SETGT/READP with wrap (roll keys); WRITER (new) / UPDATR (update) -- both
  operations reference the physical file name SLMCCB, which has no F-spec in the
  staged source; UNLCK on Cmd01.
- Opened UF (update), externally described, keyed, with the A flag.
- Definitions not staged: field names/types are from RPG/DSPF usage; see 9A.3.1.
  Marked "Not found" in Appendix A.

### 12.2 SLMCCT (LMS Course Unit Master)
- Access: CHAIN by the LMS Course Unit ID (entry path validation, new-record
  validation, SCRN2 load for the description). Read-only.
- Definition not staged in this module; documented in S577.

### 12.3 SCHUSR (School User Master)
- Access: CHAIN by user number (SCRN2 load, "Last Updated By" name). Read-only.

### 12.4 MENUPRF (Menu User Preference)
- Access: CHAIN by IBM i user ID at startup (audit user number). Read-only.

### 12.5 MENUCTL (System Control)
- Access: CHAIN at startup (screen header). Read-only; result indicator 99 is set but
  not tested.

### 12.6 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Menu (S578) --> SGM736CL: user profile (RTVUSRPRF)
SGM736CL --> SGM580: group SCH, user, MINLVL 1, PRGNM SGM736 -> cancel code
SGM736CL --> SGM736: (no parameters)
MENUCTL --> SGM736: centred system name, control line text
MENUPRF --> SGM736: audit user number (or 0)
DATE10/DAT507 --> SGM736: system date for header and for audit date storage
SLMCCBL1 --> SGM736: record by ID + Start Month (Enter/GETREC), pages (roll keys)
SLMCCT --> SGM736: validation (course unit exists) + description (SCRN2 load)
TBLF03/TBLF04 --> SGM736: status validation + description ('?' auto-fill)
SCHUSR --> SGM736: "Last Updated By" name
SGM736 --> SLMCCB: WRITER (new) / UPDATR (update), audit fields refreshed
SGM736 --> CHG001: *ADD/*CHG log entries + *END (file SLMCCB, key = LMS Course Unit ID only, pgm SGM736)
SGM736 --> SBMPGM: report program name SGM737 (Cmd05, background batch)
SGM735 --> SGM736: selected LMS Course Unit ID + Start Month (Cmd03 SCRN1)
SGM733 --> SGM736: selected LMS Course Unit ID (Cmd03 SCRN2, new mode)
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- LMS Course Unit Book entry (SGM736FM, record format: SCRN1)
- Header row 1: centred system name (CTLCTR); "Date:" + system date (DMY edited) and
  "Time:" at row 1-2 right.
- Row 2: title "LMS Course Unit Book Maintenan- ce    " (inverse video).
- Row 10: "LMS Course Unit ID:" + 8-character entry field (underlined).
- Row 12: "Start Month.......:" + 2-digit numeric entry field (EDTCDE Z).
- Row 19: error message line (blue/highlight, 60 characters).
- Row 21: control line text (CTLSCR).
- Row 22: "Cmd 01 = Return" (column 3) and "Cmd 05 = Print File" (column 62).
- Row 23: "Cmd 03 = Search LMS CrseUnit Book" (column 3), "Cmd 07 = Accept" and
  "Cmd 09 = Add Rec" (column 39), "Roll keys to Page" (column 62).
- Function keys: F01 Return, F03 Search LMS CrseUnit Book, F05 Print File, F07
  Accept (open existing book), F09 Add Rec, plus roll-up/roll-down for paging.

### 14.2 SCRN2 -- LMS Course Unit Book detail (SGM736FM, record format: SCRN2)
- Row 4: "Course Unit ID:" + 8-character field (positioned in existing mode;
  underlined/turquoise in new-record mode).
- Row 5: course unit description (60 characters, yellow).
- Row 7: "Start Month...:" + 2-digit numeric field (positioned in existing mode;
  underlined in new mode).
- Row 9: "Book #........:" + 2-character field.
- Row 12: "Blue Print....:" + 40-character field.
- Row 14: "Status........:" + 1-character field with a "?" hint (blue) and the status
  description (35 characters, pink) alongside.
- Rows 17-18 (existing records only): "Last Updated By..:" + user number (5,0) + name
  (30 characters); "Last Updated Date:" + date (DMY) + time (HH:MM:SS).
- Row 21: error message line (red/highlight, 60 characters).
- Row 22: control line text (CTLSCR).
- Row 23: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 37).
- Row 24 (new-record mode only): "Cmd 03 = Search LMS Course Unit" (column 2).
- Function keys: F01 Return (releases the record lock on existing records), F03
  Search LMS Course Unit (new-record mode only), F07 Accept (validate and save).

## 15. Reports

Cmd05 (Print File) on SCRN1 submits the LMS Course Unit Book listing report program
SGM737 to run as a background batch job via SBMPGM. The display file carries the PRINT
keyword (standard) but the program itself writes no print records. SGM737's selection
and report logic is documented in the S585 package; its printer file is not part of
this module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SGM736 | Main program | this module's folder | Available |
| SGM580 | School User authentication gate (MINLVL=1, PRGNM='SGM736') | _SUBPROGRAMS | Available |
| DATE10 | Current date with century | _SUBPROGRAMS | Available (CTLSRC) |
| DAT507 | Date format conversion (YMD to DMY and vice versa) | _SUBPROGRAMS | Available (CTLSRC) |
| SGM735 | LMS Course Unit Book search popup (Cmd03 SCRN1) | SGM735CL_LMS_Course_Unit_Book_Enquiry | Available |
| SGM733 | LMS Course Unit ID search popup (Cmd03 SCRN2, new mode) | SGM733CL_LMS_Course_Unit_ID_Enquiry | Available |
| TBLF03 | Reference table lookup: first valid value for '?' | _SUBPROGRAMS | Available (MMSRC) |
| TBLF04 | Reference table validation and description | _SUBPROGRAMS | Available (MMSRC) |
| DEV500 | Record lock handler (prompt when record in use) | _SUBPROGRAMS | Available (CTLSRC) |
| SBMPGM | Batch job submission (Cmd05 print of SGM737) | _SUBPROGRAMS | Available (CTLSRC) |
| SGM737 | Batch print of LMS Course Unit Book listing (submitted by SBMPGM) | SGM737_Print_LMS_Course_Unit_Book_List | Available |
| CHG001 | Change log writer (ADD/CHG/END entries) | _SUBPROGRAMS (placeholder only) | Not found (placeholder; internal behaviour Unable to determine from source code) |

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SGM736FM | SCRN1 (ID + Start Month entry), SCRN2 (detail + audit trail) |

## 17. Error Handling

- 10 error messages are stored in the compile-time ERR table (60 characters each) and
  displayed on the screen error line (max display line 20 per the DSPF ERR
  specification). All messages are quoted verbatim in the Business Rules Wiki
  section 10, including original spelling and the double space in ERR,8 "Status  must
  be 'A'- Active or 'I' - Inactive.".
- Record contention: the CHAIN in-use condition (98) on SLMCCBL1 is handled by the
  DEV500 handler, which prompts the user with ERR,3 text and offers return (to SCRN1)
  or retry. Note the text mismatch (ERR,3 refers to Cmd 05 / printing).
- Mismatched not-found message: the entry-screen not-found branch for a book shows
  ERR,2 "LMS course unit book already exist." -- the text contradicts the situation.
- Not-found conditions: MENUPRF (user number 0), SLMCCT (error 10 on entry/new-record
  paths; blank description on load), SLMCCBL1 (error 2 on the entry path, error 5 on
  the new-record path), SCHUSR (blank name). The MENUCTL not-found indicator (99) is
  set but not tested.
- The update path silently skips the save (no message) if the record no longer exists
  at re-chain time.
- No explicit error recovery beyond the above; unexpected file errors fall to default
  OPM behaviour.

## 18. Security

- Entry gate: SGM580 called with MINLVL=1 and PRGNM='SGM736' from SGM736CL (School
  User group 'SCH'). Failure exits silently.
- Access level: hardcoded as 1 in SGM736CL; requires a source change to modify.
- Record locking: SLMCCBL1 opened for update with the A flag; the record is locked
  while SCRN2 is displayed for an existing book; contention is handled by DEV500;
  UNLCK on Cmd01.
- Delete protection: there is no delete function in this module -- records are only
  added or updated; obsolete books are retired by status 'I'.
- Audit: every add/update writes change log entries (CHG001) with before/after images
  and the saving user number (from MENUPRF).
- Known risk: the School User Master stores passwords as plain text (system-wide risk,
  not specific to this module).

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S578: LMS Course Unit Book Maintenance] --> CL[SGM736CL]
    CL --> A580[SGM580 auth check]
    CL --> P[SGM736]
    P --> D10[DATE10]
    P --> D507[DAT507]
    P --> P735[SGM735 book search popup]
    P --> P733[SGM733 course unit ID search]
    P --> T3[TBLF03]
    P --> T4[TBLF04]
    P --> D500[DEV500 lock handler]
    P --> SB[SBMPGM]
    SB --> R737[SGM737 batch report]
    P --> C1[CHG001 change log]
    P --> F1[SLMCCBL1 chain/read/write (SLMCCB)]
    P --> F2[SLMCCT chain]
    P --> F3[SCHUSR chain]
    P --> F4[MENUPRF chain]
    P --> F5[MENUCTL chain]
```

| Caller | Callee | Purpose |
|---|---|---|
| Menu (S578) | SGM736CL | Entry |
| SGM736CL | SGM580 | School User auth check (MINLVL=1, PRGNM='SGM736') |
| SGM736CL | SGM736 | Main maintenance program |
| SGM736 | DATE10 | Current date with century |
| SGM736 | DAT507 | Date conversion YMD to DMY and DMY to YMD |
| SGM736 | SGM735 | Book search popup (Cmd03 SCRN1) |
| SGM736 | SGM733 | LMS Course Unit ID search popup (Cmd03 SCRN2, new mode) |
| SGM736 | TBLF03 | First valid value for '?' (status) |
| SGM736 | TBLF04 | Validation and description (status) |
| SGM736 | DEV500 | Record lock prompt (in-use record) |
| SGM736 | SBMPGM | Submit SGM737 batch print (Cmd05) |
| SGM736 | CHG001 | Change log entries (*ADD / *CHG / *END) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SGM736CL] --> RPG[SGM736.RPG]
    CLP --> A580[SGM580]
    RPG --> DSPF[SGM736FM display file]
    RPG --> F1[SLMCCB physical file (via SLMCCBL1 logical file)]
    RPG --> F2[SLMCCT physical file]
    RPG --> F3[SCHUSR physical file]
    RPG --> F4[MENUPRF physical file]
    RPG --> F5[MENUCTL physical file]
    RPG --> U1[DATE10 / DAT507 date utilities]
    RPG --> U2[TBLF03 / TBLF04 reference table utilities]
    RPG --> U3[DEV500 lock handler]
    RPG --> U4[SBMPGM batch submission]
    RPG --> U5[CHG001 change log writer]
    RPG --> P735[SGM735]
    RPG --> P733[SGM733]
    U4 --> R737[SGM737 batch report]
```

## 21. Logical Architecture

Classic OPM two-screen maintenance pattern: a thin CL wrapper with an SGM580 School
User gate, one indicator-driven RPG program with an entry screen (ID + Start Month +
roll-key browsing with wrap) and a detail screen (edit + sequential validation + save
with a blue print space check), a shared change log writer for the audit trail, shared
reference-table utilities for status validation with '?' auto-fill, a record-lock
handler for contention, and a batch print submission for the listing. All
referential integrity (course unit exists, no duplicate book) is
application-enforced; there are no database-level constraints. The module is part of
the LMS family (SGM732/733/734/735/736/737) that maintains the SLMCCT and SLMCCB
libraries for the Learning Management System interface.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Moderate. One 501-line OPM RPG with five subroutines (PRINT, INITS2, PRPLOG, WRTLOG,
CHKSPC), an indicator-driven mainline with three main tags (SCR01, GETREC, SCR02), a
10-entry compile-time error table, and five disk files plus the display file. The
validation block on Cmd07 is long but linear. No nested loops beyond the CHKSPC
scan/skip loops.

### 23.2 Notable Patterns
- Shared LMS family pattern: SGM736 (maintain), SGM735 (enquiry/search), SGM737
  (print) operate on the same SLMCCB library; SGM732/733/734 do the same for SLMCCT
  (S577, S581, S584).
- The change log before/after images (PRPLOG) are built from the book's own fields
  (Start Month, Book #, Status, Blue Print) -- an improvement over SGM732, whose
  images were a Course Unit master snapshot. However, the ADD entry places the image
  in the before-image slot (LBF) with a blank after image, the reverse of SGM732's
  convention; consumers of the change log must handle both layouts.
- The change log key is the LMS Course Unit ID only (LOGKEY = SLBUSM); the Start
  Month is not included, so books of the same course unit share the log key.
- ERR,2 text mismatch: the entry-screen NOT-FOUND branch for a book shows "LMS course
  unit book already exist." (the text belongs to the duplicate situation, which is
  ERR,5 on SCRN2).
- The DEV500 lock prompt text (ERR,3) refers to "Cmd 05" and printing, but is used
  for the record-lock situation -- a copied message that was never updated (same as
  SGM732).
- The audit user number is taken from MENUPRF (by IBM i user ID), not from the SGM580
  result; users without a MENUPRF record produce audit entries with user number 0.
- The creation DATE field (SLBCDT) is initialised to zero and never assigned -- only
  creation time and created by are set on new books (same gap as SGM732).
- CHKSPC comment says "to validate that space is not allowed within the email
  address" -- a copy-paste artifact from another program; the actual check rejects an
  internal space in the Blue Print (a trailing space is accepted).
- DSPF condition 52 is used for attribute changes on WLBBKN/WLBBPD but is never set
  by the RPG (dead condition).
- WRITER/UPDATR reference the physical file name SLMCCB, which has no F-spec in the
  staged source; only SLMCCBL1 (UF E K DISK A) is defined. In OPM RPG the write target
  must be an F-spec'd file, so as staged this member would not compile unchanged --
  the original SLMCCB F-spec line may have been lost in staging. Unable to determine
  from source code which file the write actually targets in production.
- The startup MENUCTL chain uses the KCCB key list (blank ID / zero month at that
  point) and its not-found indicator (99) is never tested -- if the control record is
  missing the header simply displays blank (unlike SGM732, which terminates).
- The update path silently skips the save if the record no longer exists at re-chain
  time (CHAIN 99 -> GOTO SCR01, no message).
- The SGM735 call passes a 20-character return field for the Start Month; the program
  converts it to the 2-digit numeric with Z-ADD.
- The DSPF carries DDS change history from an earlier program (1991, R03M00
  generation), indicating the screen definition was copied from an older module and
  adapted.

### 23.3 Missing Documentation
- No DDS definitions for SLMCCB, SLMCCBL1, or SLMCCT in staging (marked Not found);
  field lists are derived from program and display file usage.
- CHG001 is staged as a placeholder only; the change log file name, retention, and
  error behaviour are Unable to determine from source code.
- No menu definition staged, so the exact menu position of S578 cannot be verified
  from source.
- The contents of the reference table 'SZSTSF' are not staged; the valid status values
  are those held in the shared reference table at run time (the error message
  indicates 'A'/'I').

### 23.4 Commented-out / removed code
- No commented-out executable code (column 7 = '-') was found in the staged SGM736
  member; the RPG contains only normal comment lines. The CLP has no commented
  statements.
- The DSPF header retains old-generation change history (1991 VINCENT R03M00; R08M00)
  as DDS archive lines, not code.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SLMCCB | LMS Course Unit Book (primary write target) | Not found (definition not staged; usage confirmed in RPG) |
| SLMCCBL1 | LMS Course Unit Book logical file (keyed ID + Start Month) | Not found (definition not staged) |
| SLMCCT | LMS Course Unit Master (validation + description) | Not found (definition not staged; maintained and documented in S577; usage confirmed in RPG) |
| SCHUSR | School User Master (audit name, SGM580 reference) | Available |
| MENUPRF | Menu User Preference (audit user number) | Available |
| MENUCTL | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SGM736 | Main program | Available |
| SGM736CL | CLP (this entry) | Available |
| SGM580 | School User auth check | Available |
| DATE10 | Date with century | Available (CTLSRC) |
| DAT507 | Date conversion | Available (CTLSRC) |
| SGM735 | Book search popup (Cmd03 SCRN1) | Available |
| SGM733 | LMS Course Unit ID search popup (Cmd03 SCRN2) | Available |
| TBLF03 | Reference table first value | Available (MMSRC) |
| TBLF04 | Reference table validation/description | Available (MMSRC) |
| DEV500 | Record lock handler | Available (CTLSRC) |
| SBMPGM | Batch submission | Available (CTLSRC) |
| SGM737 | Batch print report (submitted by SBMPGM) | Available |
| CHG001 | Change log writer | Not found (staged as placeholder only) |

### A.3 Display Files

| File | Mark |
|---|---|
| SGM736FM | Available |

### A.4 Printer Files
None in this module (SGM737's printer file belongs to the S585 package).

### A.5 Summary
- Staged and read: 3 files (RPG, CLP, DSPF) plus shared definitions in
  _SUBPROGRAMS (SCHUSR.pf, MENUPRF.pf, MENUCTL.pf, SGM580.rpg, DATE10.rpg,
  DAT507.rpg, DEV500.rpg, TBLF03.rpg, TBLF04.rpg, CHG001.rpg placeholder).
- Sibling module folders available for the popups and the print report:
  SGM735CL_LMS_Course_Unit_Book_Enquiry, SGM733CL_LMS_Course_Unit_ID_Enquiry,
  SGM737_Print_LMS_Course_Unit_Book_List.
- Not found: SLMCCB, SLMCCBL1, SLMCCT definitions; CHG001 (placeholder only).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SGM736.RPG | 501 | 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736.RPG |
| SGM736CL.clp | 26 | 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736CL.CLP |
| SGM736FM.DSPF | 153 | 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\SGM736FM.DSPF |

Full text is in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S578 from staged source |

## Appendix D: Program Call Matrix

### From SGM736CL.clp
| Call target | Purpose | Where staged |
|---|---|---|
| SGM580 | School User auth check ('SCH', MINLVL=1, PRGNM='SGM736') | _SUBPROGRAMS |
| SGM736 | Main program | this module's folder |

### From SGM736.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DATE10 | Current date with century | _SUBPROGRAMS |
| DAT507 | Date conversion (startup DMY to YMD; SCRN2 YMD to DMY) | _SUBPROGRAMS |
| SGM735 | Book search popup (Cmd03 SCRN1, mode 'X') | SGM735CL_LMS_Course_Unit_Book_Enquiry |
| SGM733 | LMS Course Unit ID search popup (Cmd03 SCRN2, mode 'X') | SGM733CL_LMS_Course_Unit_ID_Enquiry |
| TBLF03 | First valid value for '?' (table SZSTSF) | _SUBPROGRAMS |
| TBLF04 | Validation and description (table SZSTSF) | _SUBPROGRAMS |
| DEV500 | Record lock prompt (SLMCCBL1 in use) | _SUBPROGRAMS |
| SBMPGM | Submit SGM737 to batch (Cmd05) | _SUBPROGRAMS |
| CHG001 | Change log entries (*ADD / *CHG / *END) | _SUBPROGRAMS (placeholder) |

### Summary Statistics
- Total external calls from SGM736: 9 (some called more than once at run time:
  DAT507 x2, TBLF04 up to x2 (load + validation), TBLF03 up to x1, CHG001 x2 per save).
- Database files opened: 5 (MENUCTL, MENUPRF, SCHUSR, SLMCCT, SLMCCBL1) plus the
  SGM736FM workstation display file; WRITER/UPDATR additionally reference SLMCCB by
  name (no F-spec staged).

---
*End of SGM736 Complete Functional Specification -- Business View v2.0*
*Sources: 01_SOURCE_FILE\SGM736CL_LMS_Course_Unit_Book_Maintenance\ (SGM736.RPG, SGM736CL.CLP, SGM736FM.DSPF); shared definitions in 01_SOURCE_FILE\_SUBPROGRAMS\*
*Business rules and user stories embedded in full from SGM736-Business-Rules-Wiki.md and SGM736-User-Stories.md; ERD embedded in full from SGM736-ERD.md*
