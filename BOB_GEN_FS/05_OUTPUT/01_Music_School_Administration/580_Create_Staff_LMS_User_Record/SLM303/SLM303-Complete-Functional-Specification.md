# SLM303 -- Create Staff LMS User Record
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
| Figure 4 | diagrams/fig4_erd.jpg | to be rendered separately | Section 9A.2 |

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
| SLM303.RPG | 301 | Main program: two screens, staff validation, duplicate checks, single record creation |
| SLM303FM.DSPF | 102 | Display file: SCRN1 (staff number entry), SCRN2 (confirmation + create) |

All files are staged in `01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\`.
No CL controller (CLP) is staged for this module; the staged entry point is the
RPG program directly.

### 1.2 Scope

This specification covers the S580 menu entry (Create Staff LMS User Record):
the OPM RPG program SLM303 and its display file SLM303FM. The module takes an
existing staff member from the staff master (SYSEMPL2) and creates a new record
in the LMS User file (SLCLUS) with user type 'HQ' and status 'ADD'. The staff
member's email in the staff master (EMPMAL) is used directly as both the LMS
email and the LMS login on the new record. Creation is blocked when the staff
number is blank or unknown, when the staff member has a termination date, when
the staff email is blank, when an 'ADD' record for the staff member already
exists, or when the email is already used by an 'ADD' record. The module is
creation-only: no update, reset, or delete function exists. The sibling module
S579 (SLM302) creates teacher records into the same SLCLUS file and is the
structural twin of this module (differences noted in 23.2).

**No in-program authentication:** the staged entry point makes no call to any
authentication program (no SGM580, no GETUSR, no CLP). Access is enforced by
the calling menu and by IBM i object authority.

## 2. Program Overview

### 2.1 SLM303.RPG (main program)

- Header comment: Program Name SLM303, Written By TAYLH, MODIFIED ON 28 Aug
  2026, NOTE "Create HQ LMS User Record". No change log entries are listed in
  the header (unlike SLM302, which carries a 080526 change entry).
- File specifications:
  - SLM303FM (CF, E, WORKSTN) -- display file.
  - MENUCTL (IF, E, DISK, UC) -- system control record; opened, chained, and
    closed at startup.
  - SYSEMPL2 (IF, E, K, DISK) -- staff master, keyed by staff number.
  - SLCLUSL1 (IF, E, K, DISK) -- LMS User logical keyed on the LMS email;
    record renamed to XLCLUSL1 (RSLCLUS).
  - SLCLUSL2 (IF, E, K, DISK) -- LMS User logical keyed on (user number, user
    type); record renamed to XLCLUSL2 (RSLCLUS).
  - SLCLUS (UF, E, K, DISK, A) -- LMS User physical file, update keyed access
    with the A flag.
- Error table: ERR (10 elements x 60 characters, max display line 10), declared
  on the display file specification line. Slots 8-10 carry no message text.
- Program data structures (SDS): QPROG (screen/program name), QPARMS (number of
  parameters), QJOBN (job name, system fields 244-253), QUSER (user ID, system
  fields 254-263). QJOBN and QUSER are captured but not referenced anywhere in
  the visible code.
- Subroutines: NXTDAT (compute the next day's date), CEXIST (duplicate checks
  on the LMS User file), INTDTA (blank/zero all record fields before write).
- Tags: START (SCRN1 loop), SCR02 (SCRN2 loop), END, ENDCHK (exit point inside
  CEXIST after a duplicate conflict).
- External calls: DAT508, DAT507, DAT512, DAT505, DATCHG, DATE02.
- No search popup and no name-builder call (unlike SLM302, which calls STC501
  and SST508).

### 2.2 SLM303FM.DSPF (display file)

- 24 x 80 display (DSPSIZ(24 80 *DS3)); MSGLOC(24); PRINT keyword present (no
  print records used by the program); ROLLUP(88)/ROLLDOWN(89) declared at file
  level but no roll logic exists in the program and no scroll indicators are
  used.
- SCRN1 ("SLM303-1"):
  - Header: centred system name (CTLCTR) row 1; "Date:" + system date (SCDATE,
    edited '  /  /    ') at row 1; "Time:" + TIME at row 2.
  - Title: '       Create HQ LMS User Record  - ' (row 2, reverse video).
  - Row 8: "Staff Number.......:" + WMPNUM (5Y0, EDTCDE(Z), browsable input,
    underlined; attribute changes on indicator 21).
  - Row 8 (column 37): resolved staff name WMPNAM (30A, pink).
  - Row 20: message line (ERROR, 60A, red/highlight).
  - Row 21: control line (CTLSCR).
  - Row 22: "Cmd 01 = Return" (column 2) and "Cmd 07 = Accept" (column 65,
    displayed while indicator 61 is off -- indicator 61 is never set by the
    program, so the text is always shown).
  - Keys: CF01 (Return), CF07 (Accept); KEEP. No Cmd02/search key.
- SCRN2 ("SLM303-2"):
  - Row 4: "Staff Number.....:" + WMPNUM (5Y0 O, EDTCDE(Z)) and WMPNAM (30A,
    yellow, column 35).
  - Row 6: "Staff Join Date..:" + VMPJDT (8Y0, edited '  /  /    ').
  - Row 9: "Staff SIS ID.....:" + WLSSID (30A, pink, column 29).
  - Row 12: "Staff Email......:" + WMPMAL (80A, green, column 29).
  - Row 15: "Staff LMS Email..:" + WLSEML (80A, pink, column 29).
  - Row 20: message line (ERROR, 60A, red/highlight).
  - Row 21: control line (CTLSCR).
  - Row 22: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 35).
  - Keys: CF01 (Return), CF07 (Accept); KEEP.
- DDS change history header shows an earlier generation (1991/05/15 VINCENT
  R03M00; QPGMR R08M00) and the current generation 20260831 TAYLH (V7R4M0),
  indicating the screen definition was copied from an older module and adapted.

## 3. Functional Specification

### 3.1 Entry and authentication
There is no CL controller and no authentication call. The calling menu starts
SLM303 directly; who may run it is controlled by the menu and by IBM i object
authority (BR-001).

### 3.2 Initial setup (startup, before the first screen)
1. OPEN MENUCTL; CHAIN MENUCTL (not-found indicator 99 set but never tested --
   if the control record is missing the header displays blank); CLOSE MENUCTL.
2. CALL DAT508 to fetch the current system date with century into SCDATE;
   TIME into TTIME (6,0).
3. CALL DAT507 to convert SCDATE from day-month-year to year-month-day into
   WSYMD8 (8,0); WSYSYM set to 0.
4. EXSR NXTDAT: computes the next day's date (today + 1 day) into WNXTDT (8,0,
   year-month-day) using the shared utilities DAT505, DATCHG, DATE02, DAT507.
5. Sequence number: XSEQ set to *HIVAL (15,0); SETGT SLCLUS by XSEQ; READP
   SLCLUS (not-found indicator 99). If a record is found, WSEQ = SLSSEQ + 1;
   if the file is empty, WSEQ = 1. (The sequence space is shared with the
   teacher module SLM302.)
6. WMPNUM zeroed; SCRN1 displayed.

### 3.3 SCRN1 -- entry screen and key routing
On each SCRN1 display the message line is cleared (after the display) and the
indicator group 21 is reset.

- Cmd01 (Return): the program ends (tag END sets LR and returns) and control
  returns to the calling menu.
- Any other key (Enter or Cmd07): the validation sequence in 3.4 runs. If it
  fails, the error is displayed and SCRN1 re-displays. If it passes AND Cmd07
  was the key pressed, the duplicate checks (CEXIST) run at 3.5 and, with no
  conflict, control falls through to SCR02 (SCRN2); if it passes with a plain
  Enter, the NKG branch re-displays SCRN1.

### 3.4 SCRN1 validation sequence (order of execution)
1. Staff Number must not be zero -- ERR,1 ("Staff number must be entered."),
   indicator 21.
2. CHAIN SYSEMPL2 by the staff number: not found (92) -- ERR,2 ("Staff number
   not valid."), indicator 21.
3. Staff found: the email is loaded first -- if EMPMAL is not blank, WMPMAL and
   WLSEML are loaded from it; if EMPMAL is blank -- ERR,4 ("Staff does not have
   email address."), indicator 21.
4. Termination check: if EMPTDT is not zero -- ERR,5 ("Staff already
   quited."), indicator 21.
5. After the join-date work (steps 6-7), the email check repeats: if EMPMAL is
   blank -- ERR,4 again. (Redundant second check; the result is identical.)
6. Display name: WMPNAM = EMPNAM.
7. SIS ID built: QMPNUM = staff number (5,0 zero-padded); WLSSID = 'SGP-H' +
   QMPNUM (30 characters).
8. Join date reconstructed: CALL DAT512 with the staff master's 6-digit join
   date (EMPJDT) and its century field (EMPJCT) producing the 8-digit WMPJDT;
   CALL DAT507 to convert WMPJDT from year-month-day to day-month-year into
   VMPJDT for SCRN2 display.

### 3.5 Entry-flow duplicate check (Cmd07, after validation)
After the validations pass on a Cmd07 press, indicator 12 is cleared and
EXSR CEXIST runs (3.6). A conflict at this stage loads the error and indicator
12; control goes back to the START tag -- the entry screen re-displays and
clears the message line, so the duplicate error at this stage is not directly
visible to the user (see 23.2). With no conflict, SCR02 (SCRN2) is entered.

### 3.6 CEXIST -- duplicate check subroutine
1. Staff duplicate check: WWSUTY = 'HQ     '; QLSUSN = staff number;
   SETLL/READ SLCLUSL2 by (user number, user type). If a record is found with
   SLSRST blank AND SLSSTS = 'ADD': ERR,6 ("Staff LMS user alreay created."),
   indicator 12 set, exit to ENDCHK (no write).
2. LMS email duplicate check: SETLL/READ SLCLUSL1 by the LMS email (WLSEML).
   If a record is found with SLSSTS = 'ADD' AND SLSRST blank: ERR,7 ("LMS email
   already exist in LMS user record."), indicator 12 set, exit to ENDCHK (no
   write).

### 3.7 SCR02 -- confirmation screen and key routing
SCRN2 displays the staff member's number, name (yellow), join date, SIS ID
(pink), staff email (green), and the LMS email to be used (pink).

- Cmd01 (Return): back to SCRN1 (tag START); nothing is written.
- Any key other than Cmd07: the duplicate checks are re-run (SETOF 12; EXSR
  CEXIST); if a conflict is found, SCRN2 re-displays with the error; otherwise
  SCRN2 simply re-displays.
- Cmd07 (Accept): the duplicate checks run again (SETOF 12; EXSR CEXIST); if a
  conflict is found, SCRN2 re-displays with the error (BR-017). With no
  conflict, EXSR INTDTA blanks the record area and the write block in 3.8
  runs.

### 3.8 Write block (Cmd07 on SCRN2, no conflict)
- SLSSEQ = WSEQ (the sequence number computed at startup);
- SLSUSN = staff number;
- SLSUTY = 'HQ     ' (6 characters, padded);
- SLSCDT = WNXTDT (NEXT day, year-month-day);
- SLSCTI = TTIME (current time);
- SLSFNM = blank (given name not populated for staff records);
- SLSLNM = EMPNAM; SLSSNM = EMPNAM (the staff master name is stored in both
  the last-name and the surname fields);
- SLSSID = WLSSID ('SGP-H' + number);
- SLSLOG = WLSEML (staff master email); SLSEML = WLSEML (same value);
- SLSVID = EMPSTR (staff master string field; business meaning Unable to
  determine from source code);
- SLSSTS = 'ADD'; SLSRST = blank; SLSTXC = blank.
- WRITER SLCLUS writes the record (file opened UF with the A flag); WSEQ is
  incremented locally for the next creation within the same session.
- ERR,3 ("Staff LMS record created successfully.") is loaded into the message
  line and control goes to START (SCRN1 shows the message on its next display).
  The staff number is not cleared.

### 3.9 NXTDAT -- next day date subroutine
Per its name and comment ("Get Next Day Date"), computes today + 1 day in
year-month-day (8-digit) into WNXTDT. The visible algorithm: copies SCDATE
(DDMMYYYY from DAT508); CALL DAT505 (date add/convert, offset 1) producing a
6-digit DDMMYY value; CALL DATCHG to change DDMMYY to MDY6; CALL DATE02 with
DIFDAY = 1 (date add of 1 day) producing the target MDY6 value; CALL DATCHG to
change it back to DMY6; CALL DAT505 to re-attach the century producing DDMMYYYY;
CALL DAT507 to convert DMY to YMD into WNXTDT. DAT505, DATCHG, and DATE02 are
not staged, so the exact contribution of each step (for example whether DAT505
or DATE02 performs the +1) is Unable to determine from source code; the net
effect per the routine's name and comment is today + 1 day. The routine is
identical to the one in SLM302.

## 4. Logical Application Structure

```
Calling menu (exact menu: Unable to determine from source code)
  +-- SLM303   (RPG main -- no CLP staged, no auth call)
       |   Files: SLM303FM (display), MENUCTL (open/chain/close),
       |          SYSEMPL2 (read),
       |          SLCLUSL1 (read, by LMS email), SLCLUSL2 (read, by number+type),
       |          SLCLUS (update, A flag)
       |   +-- DAT508   (current date with century)
       |   +-- DAT507   (date conversion YMD <-> DMY; 2 calls)
       |   +-- DAT512   (join date 6-digit + century to 8-digit)
       |   +-- DAT505   (date add/convert; NXTDAT x2)
       |   +-- DATCHG   (date format change; NXTDAT x2)
       |   +-- DATE02   (date add of 1 day; NXTDAT x1)
       +-- subroutines: NXTDAT, CEXIST, INTDTA
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The calling menu starts SLM303. No in-program authentication is performed.
2. SLM303 chains MENUCTL (screen header), fetches the system date (DAT508) and
   time, computes the next day's date (NXTDAT), and determines the next LMS
   User sequence number (last SLSSEQ + 1, or 1 if the file is empty). SCRN1 is
   displayed.
3. On SCRN1 the user can: Cmd01 to exit; or Enter/Cmd07 to validate the staff
   member. Validation runs in sequence (number entered, staff exists, email not
   blank, no termination date, email re-check); the first failure displays the
   error and re-displays SCRN1.
4. If Cmd07 is pressed and all validations pass, the duplicate checks (CEXIST)
   run; a conflict sends the user back to the entry screen (the error is not
   visible because the entry screen clears its message line). With no conflict,
   SCRN2 (confirmation) opens showing the name, email, join date, SIS ID, and
   the LMS email to be used.
5. On SCRN2, Cmd07 re-runs the duplicate checks; a conflict displays the error
   on SCRN2 and stays there (any other key press also re-runs the checks).
6. With no conflict, a new LMS User record is written (type 'HQ', status
   'ADD', sequence number, next-day creation date, creation time, name, SIS
   ID, staff master email as LMS email and login, center string) and control
   returns to SCRN1 with the success message "Staff LMS record created
   successfully." The staff number is not cleared.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Calling menu starts SLM303 - no in-program auth] --> B[Start: load system date and time, next day date, last LMS user sequence number]
    B --> C[SCRN1: enter Staff Number]
    C --> D{Which key was pressed}
    D -->|Cmd01 Return| E[End - return to menu]
    D -->|Any other key including Cmd07| F{Staff Number entered}
    F -->|No| G[Error: Staff number must be entered]
    G --> C
    F -->|Yes| H{Staff exists in Staff Master}
    H -->|No| I[Error: Staff number not valid]
    I --> C
    H -->|Yes| J{Staff has an email address}
    J -->|No| K[Error: Staff does not have email address]
    K --> C
    J -->|Yes| L{Staff has a termination date}
    L -->|Yes| M[Error: Staff already quited]
    M --> C
    L -->|No| N{Cmd07 Accept pressed}
    N -->|No - plain Enter| C
    N -->|Yes| O[Duplicate checks: existing ADD record for staff, or email in use]
    O -->|Conflict found| P[Return to entry screen - message line clears on display]
    O -->|No conflict| Q[SCRN2: confirmation screen with name, email, join date, SIS ID, LMS email]
    Q --> R{Key on SCRN2}
    R -->|Cmd01| C
    R -->|Cmd07 Create| S[Run duplicate checks again]
    S -->|Conflict found| T[Error on SCRN2, stay on screen]
    T --> Q
    S -->|No conflict| U[Write new LMS User record: type HQ, status ADD, next sequence, creation date = next day]
    U --> V[Return to SCRN1 with message: Staff LMS record created successfully]
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SCRN1: Cmd01? | End program (tag END, LR set). | SLM303.RPG *INKA branch |
| D-2 | SCRN1: Staff Number = 0? | ERR,1, indicator 21, re-display. | SLM303.RPG WMPNUM IFEQ 0 |
| D-3 | SCRN1: CHAIN SYSEMPL2 not found (92)? | ERR,2, indicator 21, re-display. | SLM303.RPG CHAIN SYSEMPL2 92 |
| D-4 | SCRN1: EMPMAL blank (first check)? | ERR,4, indicator 21, re-display. Not blank: WMPMAL and WLSEML loaded from EMPMAL. | SLM303.RPG EMPMAL IFNE *BLANK / ELSE |
| D-5 | SCRN1: EMPTDT not 0? | ERR,5, re-display. | SLM303.RPG EMPTDT IFNE 0 |
| D-6 | SCRN1: EMPMAL blank (repeat check after join-date work)? | ERR,4, re-display (redundant). | SLM303.RPG second EMPMAL IFEQ *BLANK |
| D-7 | SCRN1: Cmd07 (KG) pressed and all validations passed? | CEXIST runs; fall through to SCR02 if no conflict. Plain Enter (NKG): re-display SCRN1. | SLM303.RPG NKG GOTO START, then SETOF 12 / EXSR CEXIST before SCR02 tag |
| D-8 | CEXIST: SLCLUSL2 record with SLSRST blank and SLSSTS 'ADD' for (staff, 'HQ')? | Yes: ERR,6, indicator 12, exit (no write). | SLM303.RPG CEXIST first loop |
| D-9 | CEXIST: SLCLUSL1 record with SLSSTS 'ADD' and SLSRST blank for the LMS email? | Yes: ERR,7, indicator 12, exit (no write). | SLM303.RPG CEXIST second loop |
| D-10 | SCRN2: Cmd01? | Back to SCRN1 (tag START). | SLM303.RPG SCR02 KA branch |
| D-11 | SCRN2: key other than Cmd07? | CEXIST re-runs; conflict shows the error on SCRN2; otherwise SCRN2 re-displays. | SLM303.RPG SCR02 SETOF 12 / EXSR CEXIST / *IN12 branch / NKG branch |
| D-12 | SCRN2: Cmd07 with a conflict from CEXIST? | SCRN2 re-displays with the error. | SLM303.RPG SCR02 *IN12 IFEQ '1' GOTO SCR02 |
| D-13 | SCRN2: Cmd07 with no conflict? | INTDTA, populate record, WRITER SLCLUS, ERR,3 success message, back to SCRN1. | SLM303.RPG write block, N12 branch |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| SCRN1 idle | Program start; after any SCRN1 re-display | Cmd01 (end), Enter/Cmd07 (validate; error or, on Cmd07 with no conflict, SCRN2) |
| SCRN2 confirmation (read-only) | Cmd07 on SCRN1 with all validations and the entry-flow duplicate check passed | Cmd01 (back to SCRN1), any other key (duplicate re-check), Cmd07 (duplicate checks and write, or error) |
| LMS User record (persistent) | WRITER in the write block | Created with status 'ADD', reset blank, transaction code blank, type 'HQ'. No further transitions from this module (reset handled by another, unstaged process). |

## 8. Business Rules

Full list from `SLM303-Business-Rules-Wiki.md` (embedded in full):

### BR-001: No In-Program Authentication
The staged entry point (SLM303) makes no call to any authentication program. There is no SGM580, no GETUSR, and no CL controller staged for this module. Who may run the module is controlled by the calling menu and by IBM i object authority on the program and its files.
Source: SLM303.RPG -- no CALL to any auth program; no CLP staged in 01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\.

### BR-002: Staff Number Is Required
A staff number must be entered before a record can be created (there is no search popup key in this module). A blank/zero staff number is rejected.
Fail: "Staff number must be entered."
Source: SLM303.RPG -- WMPNUM IFEQ 0 leads to ERR,1.

### BR-003: The Staff Member Must Exist in the Staff Master
The entered staff number must exist in the staff master file (SYSEMPL2). Unknown staff numbers are rejected and the staff record is never loaded.
Fail: "Staff number not valid."
Source: SLM303.RPG -- CHAIN SYSEMPL2 by WMPNUM, not-found (92) leads to ERR,2.

### BR-004: The Staff Member Must Have an Email Address
The staff member's email address in the staff master (EMPMAL) must not be blank; it is the address used as the LMS email and LMS login on the new record. (The check appears twice in the code -- once immediately after the chain and once after the join-date conversion -- with the same result.)
Fail: "Staff does not have email address."
Source: SLM303.RPG -- EMPMAL IFNE *BLANK branch (WMPMAL and WLSEML loaded from EMPMAL) and the repeat check after the join-date conversion; blank leads to ERR,4.

### BR-005: A Quit Staff Member Cannot Be Created
If the staff member has a termination date in the staff master (EMPTDT is not zero), no LMS User record can be created for that staff member.
Fail: "Staff already quited."
Source: SLM303.RPG -- EMPTDT IFNE 0 leads to ERR,5.

### BR-006: One Active "ADD" Record per Staff Member
A Staff (HQ) LMS User record is created only if no existing LMS User record with status 'ADD' and a blank reset field exists for the same staff number and user type 'HQ'. (A record in another status, or with a reset value, does not block creation.)
Fail: "Staff LMS user alreay created."
Source: SLM303.RPG CEXIST -- SETLL/READ SLCLUSL2 by (staff number, 'HQ'); SLSRST = *BLANK and SLSSTS = 'ADD' leads to ERR,6.

### BR-007: The LMS Email Must Not Already Be in Use
The staff master email must not already appear on an existing LMS User record with status 'ADD' and a blank reset field.
Fail: "LMS email already exist in LMS user record."
Source: SLM303.RPG CEXIST -- SETLL/READ SLCLUSL1 by the LMS email (WLSEML); SLSSTS = 'ADD' and SLSRST = *BLANK leads to ERR,7.

### BR-008: The Created Record Is a New "ADD" Record With Type "HQ"
The created LMS User record is always written with status 'ADD', a blank reset field, a blank transaction code, and user type 'HQ     ' (6 characters padded to the field width). The sequence number is the last sequence number found in the LMS User file at program start, plus 1 (or 1 if the file is empty) -- the sequence space is shared with the teacher module. The creation date is set to the NEXT day (not the creation day) and the creation time to the current time.
Source: SLM303.RPG -- startup: XSEQ = *HIVAL, SETGT/READP SLCLUS, WSEQ = SLSSEQ + 1 (or 1); write block: SLSSTS = 'ADD', SLSRST/SLSTXC blank, SLSUTY = 'HQ     ', SLSSEQ = WSEQ, SLSCDT = WNXTDT, SLSCTI = TTIME.

### BR-009: The SIS ID Is Built From a Fixed Prefix and the Staff Number
The SIS ID stored on the LMS User record is the fixed prefix "SGP-H" followed by the staff number zero-padded to 5 digits (for example, SGP-H00123). The teacher sibling module uses the prefix "SGP-T" instead.
Source: SLM303.RPG -- MOVEL 'SGP-H' WLSSID; CAT QMPNUM:0 (5,0 copy of WMPNUM).

### BR-010: The Staff Name Is Stored in Two Name Fields
The staff master name (EMPNAM) is stored in the record's last-name field and in the surname field; the given-name field is left blank. (The teacher sibling module stores first, last, and concatenated full name separately, because the teacher master has three name fields; the staff master has a single name field.)
Source: SLM303.RPG write block -- SLSFNM blank, SLSLNM = EMPNAM, SLSSNM = EMPNAM; display name WMPNAM = EMPNAM.

### BR-011: The LMS Email and LMS Login Are the Staff Master Email
Both the LMS email (SLSEML) and the LMS login (SLSLOG) on the new record are set to the staff member's email address from the staff master (EMPMAL).
Source: SLM303.RPG write block -- MOVEL WLSEML SLSLOG and MOVEL WLSEML SLSEML (WLSEML loaded from EMPMAL).

### BR-012: Creation Is Confirmed With a Message on the Entry Screen
After a successful creation, the user returns to the entry screen where the message "Staff LMS record created successfully." is displayed on the message line. The staff number field is NOT cleared, so pressing Accept again with the same number will be blocked by the duplicate check (BR-006).
Source: SLM303.RPG write block -- MOVEL ERR,3 ERROR; GOTO START (SCRN1); WMPNUM is not reset.

### BR-013: Creation Only -- No Edit, Cancel, or Void
This module only creates LMS User records. It never updates, resets, or deletes an existing record, and there is no user-accessible way to undo a creation from this screen. (The reset and transaction code fields exist on the record but are only ever written blank by this program.)
Source: SLM303.RPG -- only operation on SLCLUS is WRITER of a new record.

### BR-014: The LMS User File Is Opened for Update With the A Flag
The LMS User physical file is opened for update, keyed, with the A flag, so record-level locking applies to the file access used by this program.
Source: SLM303.RPG -- F SLCLUS (UF E K DISK A).

### BR-015: Screen Header Text Comes From the System Control Record
Both screens display the centred system name and the control line from the System Control file (MENUCTL), chained once at program start. If the control record is missing, the header simply displays blank (the not-found indicator is set but not tested).
Source: SLM303.RPG -- OPEN/CHAIN/CLOSE MENUCTL at startup; CHAIN not-found indicator 99 never tested.

### BR-016: Dates Are Displayed as Day-Month-Year
The screen header date is the current system date (fetched with century by DAT508) edited as day/month/year. The staff join date is stored in the staff master as a 6-digit date plus a century field (EMPJCT/EMPJDT), reconstructed to 8 digits by DAT512, and converted to day-month-year for display on the confirmation screen.
Source: SLM303.RPG -- CALL DAT508 (SCDATE); CALL DAT512 (EMPJCT, EMPJDT -> WMPJDT 8 digits); CALL DAT507 (WMPJDT YMD -> VMPJDT DMY).

### BR-017: The Duplicate Check Runs When the Confirmation Screen Opens
The duplicate checks (BR-006, BR-007) are run both when the confirmation screen is opened and again when Cmd07 is pressed on it (and on every re-display of the confirmation screen). The record is written only after the checks pass at Cmd07 time.
Source: SLM303.RPG -- SETOF 12 / EXSR CEXIST before the SCR02 tag and again in the SCR02 key handling; write block runs only when indicator 12 is off after Cmd07.

## 9. User Stories

Full list from `SLM303-User-Stories.md` (embedded in full):

### US-001 | Controlled Access to the Module
As a **School Administrator**, I want to be able to open the Create Staff LMS User Record module from my menu, so that I can register staff members in the LMS user library.

Acceptance Criteria:
- Given I open the module from my calling menu, then the entry screen opens and I can enter a staff number.
- Given the module has no in-program authentication (no SGM580/GETUSR call in the staged entry point), then who can open it is controlled by the calling menu and by the IBM i object authority on the program and its files.
- Given I do not have authority to the program, then I cannot run it (enforced by the operating system, not by the application).

Business Rules Covered: BR-001 (no in-program authentication)

Note for Business Owners: Unlike the modules with a CL controller in this batch, this module performs no user-level access check itself. If the calling menu does not restrict the option, anyone with program authority can create LMS user records.

### US-002 | Find and Identify the Staff Member
As a **School Administrator**, I want to enter a staff number and immediately see the staff member's name, so that I am sure I am creating the record for the right person.

Acceptance Criteria:
- Given I type a staff number and press Enter or Accept: the system checks that the number was entered, that the staff member exists in the staff master, that the staff member has an email address, and that the staff member has no termination date; on success the staff member's name (pink) is resolved for display and the email is loaded for use as the LMS email.
- Given I leave the number blank and press Enter: the system shows "Staff number must be entered." and stays on the entry screen.
- Given I enter a number that is not in the staff master: the system shows "Staff number not valid." and stays on the entry screen.
- Given the staff member has no email address in the staff master: the system shows "Staff does not have email address." and I cannot proceed.
- Given the staff member has a termination date: the system shows "Staff already quited." and I cannot proceed.
- Given I do not know the staff number: there is no search popup in this module; I must know the staff number (a modernisation gap versus the teacher module, which offers Cmd02 search).

Business Rules Covered: BR-002 (number required), BR-003 (staff member must exist), BR-004 (email required), BR-005 (terminated staff blocked)

### US-003 | Review the Staff Member's LMS Details Before Creation
As a **School Administrator**, I want to see a confirmation screen with the staff member's number, name, email, join date, SIS ID, and the LMS email that will be used, before anything is saved, so that I can verify everything is correct before the record is created.

Acceptance Criteria:
- Given all entry-screen validations pass and I press Cmd07 (Accept): the confirmation screen (SCRN2) opens showing, read-only, the staff number, name (yellow), staff email (green), staff join date (day-month-year), the SIS ID in the form SGP-H followed by the zero-padded 5-digit staff number (pink), and the LMS email that will be stored (pink).
- Given I am on the confirmation screen and press Cmd01: I return to the entry screen and nothing is created.

Business Rules Covered: BR-009 (SIS ID format), BR-010 (name storage), BR-011 (LMS email source), BR-016 (join date display format)

### US-004 | Create the Staff (HQ) LMS User Record
As a **School Administrator**, I want to create the staff member's LMS User record with one key press after reviewing the details, so that the staff member is registered in the LMS user library and ready to be handed to the LMS.

Acceptance Criteria:
- Given I confirm the details and press Cmd07 (Accept) on the confirmation screen: the system writes a new LMS User record with user type 'HQ', status 'ADD', the staff number, the next sequence number, the staff member's name, the SIS ID, the staff master email as both the LMS email and the LMS login, and the creation time.
- Given the record is created: the creation date is set to the NEXT day (a known quirk of the current system, shared with the teacher module) and no created-by user is recorded.
- Given the record is created: the given-name field on the record is left blank; the staff master name is stored in the last-name and surname fields.
- Given the creation succeeds: I return to the entry screen and the message "Staff LMS record created successfully." is displayed (on the red message line).
- Given the creation succeeds: the staff number field is not cleared, so creating the next staff member requires entering a new number first.

Business Rules Covered: BR-008 (record contents and sequence), BR-009 (SIS ID), BR-010 (name fields), BR-011 (LMS email/login), BR-012 (success message), BR-013 (creation only)

### US-005 | Prevent Duplicate Staff LMS User Records
As a **School Administrator**, I want to be stopped if the staff member already has an active LMS User record, or if the staff email is already in use by another active record, so that the LMS user library never contains conflicting entries for the same staff member or the same email.

Acceptance Criteria:
- Given the staff member already has an LMS User record with status 'ADD' and a blank reset field: the system blocks the creation and shows "Staff LMS user alreay created."; nothing is written.
- Given the staff member's email already appears on an existing LMS User record with status 'ADD' and a blank reset field: the system blocks the creation and shows "LMS email already exist in LMS user record."; nothing is written.
- Given an existing record for the staff member has a reset value or a status other than 'ADD': creation is allowed and a new 'ADD' record is written.
- Given the same email is used by a record that has been reset or is not in 'ADD' status: creation is allowed.
- Given a conflict is found: I stay on the confirmation screen (or am sent back to the entry screen for an entry-stage conflict) and nothing is written.

Business Rules Covered: BR-006 (one active ADD record per staff member), BR-007 (email uniqueness), BR-017 (checks run on confirmation-screen open and on Cmd07)

Note for Business Owners: There is no way to undo or correct a record once created from this module (BR-013); the only guard against a wrong entry is to catch it before pressing Cmd07 on the confirmation screen.

## 9A. Embedded ERD (Business View)

Full content of `SLM303-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Three database files are accessed by the SLM303 module. The central entity is the **LMS User** record (SLCLUS) -- the library of user records handed to the Learning Management System, shared with the teacher module S579 (SLM302). The Staff Master is the source data; the System Control file provides screen text.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS User | SLCLUS (logicals SLCLUSL1 by LMS email, SLCLUSL2 by user number + user type) | Sequence number (SLSSEQ) | Central -- one new record created; also searched for duplicates (shared with S579) |
| Staff Master | SYSEMPL2 | Staff Number | Source and validation -- name, email, join date (6 digits + century), termination date |
| System Control | MENUCTL | (single control record) | Screen header text on SCRN1 and SCRN2 |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STAFF_MASTER {
        numeric StaffNumber PK
        string StaffName
        string Email
        numeric JoinDate
        numeric JoinCentury
        numeric TerminationDate
        string CenterString
    }
    LMS_USER {
        numeric SequenceNumber PK
        numeric UserNumber FK
        string UserType
        numeric CreatedDate
        numeric CreatedTime
        string GivenName
        string LastName
        string Surname
        string SisId
        string LmsLogin
        string LmsEmail
        string CenterString2
        char Status
        char ResetFlag
        char TxnCode
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    STAFF_MASTER ||--o| LMS_USER : "creates one ADD user"
```

Note: All relationships are application-enforced only; there are no
database-level foreign key constraints. The "one ADD user per staff member"
rule is enforced by the duplicate check at creation time (BR-006), and the
"email not already in use" rule by the second duplicate check (BR-007).
Unlike the teacher module, there is no separate LMS email file: the staff
master email is used directly.

### 9A.3 Entity Definitions

#### 9A.3.1 LMS User (SLCLUS)

Purpose: The library of LMS user records. Each record represents one school user registered for the Learning Management System. SLM303 creates staff records with user type 'HQ'; the sibling module S579 (SLM302) creates teacher records with user type 'Teacher' into the same file. Source: physical file definition NOT staged; fields confirmed from SLM303.RPG usage and SLM303FM.DSPF.

| Field | Type | Business meaning |
|---|---|---|
| Sequence number (SLSSEQ) | Numeric 15,0 (PK) | Running number assigned at creation (last value + 1, computed at program start; shared space with the teacher module) |
| User number (SLSUSN) | Numeric 8,0 | The school user's number (the staff number for this module) |
| User type (SLSUTY) | Character 20 | 'HQ     ' (6 characters padded) for records created here; 'Teacher' for S579 records |
| Created date (SLSCDT) | Numeric 8,0 | YYYYMMDD; set to the NEXT day, not the creation day |
| Created time (SLSCTI) | Numeric 6,0 | HHMMSS at creation |
| Given name (SLSFNM) | Character 12 | Left blank for staff records created here |
| Last name (SLSLNM) | Character 16 | Staff master name (EMPNAM) |
| Surname (SLSSNM) | Character (length from staging) | Staff master name (EMPNAM) -- same value as the last-name field |
| SIS ID (SLSSID) | Character 30 | 'SGP-H' + zero-padded 5-digit staff number |
| LMS login (SLSLOG) | Character 80 | The staff master email (EMPMAL) |
| LMS email (SLSEML) | Character 80 | The staff master email (EMPMAL) -- same value as the login |
| Center string (SLSVID) | Character (length of EMPSTR) | Copy of the staff master string field EMPSTR; business meaning Unable to determine from source code |
| Status (SLSSTS) | Character 3 or more | 'ADD' for records created here |
| Reset flag (SLSRST) | Character | Blank on creation; a non-blank value means the record has been reset (by another, unstaged process) |
| Transaction code (SLSTXC) | Character | Blank on creation; purpose Unable to determine from source code |

Key design facts:
- Opened UF (update), externally described, keyed (K), with the A flag.
- Two keyed logical views are opened read-only: SLCLUSL1 keyed on the LMS email, SLCLUSL2 keyed on (user number, user type) -- both used for the duplicate checks.
- Only WRITER is used in this module (new records); no update or delete.
- No created-by user field exists on the record.

#### 9A.3.2 Staff Master (SYSEMPL2)

Purpose: The master register of staff members. SLM303 chains it by the entered staff number to (a) reject unknown numbers, (b) resolve the name, email, join date, and termination date, and (c) copy the name and center string into the new LMS User record. Source: physical file definition NOT staged; fields confirmed from SLM303.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Staff number (EMPNUM) | Numeric 5,0 (PK) | The staff member's number; the entry key on SCRN1 |
| Staff name (EMPNAM) | Character 16 or 30 | Single name field; stored in both the last-name and surname fields of the record and shown on the screens |
| Email (EMPMAL) | Character 80 | Staff email address; must not be blank; used as the LMS email and LMS login |
| Join date (EMPJDT) | Numeric 6,0 | 6-digit DDMMYY join date |
| Join century (EMPJCT) | Numeric 1,0 (or similar) | Century qualifier for the join date; DAT512 reconstructs the 8-digit date |
| Termination date (EMPTDT) | Numeric 8,0 | Non-zero means the staff member has left; blocks creation |
| Center string (EMPSTR) | Character | Copied to SLSVID; business meaning Unable to determine from source code |

Note: the exact stored lengths of the SYSEMPL2 fields (other than what the
RPG operations imply) are Unable to determine from source code because the
file definition is not staged.

#### 9A.3.3 System Control (MENUCTL)

Purpose: Provides the system name and screen title text shown in the header and footer of SCRN1 and SCRN2. Read-only, opened and chained once at startup (the not-found indicator is set but not tested). Source library: BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the DSPF references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in the SCRN1/SCRN2 header |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on row 21 of both screens |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS User | Staff Master | SLCLUS -> SYSEMPL2 | One-to-one (per staff member, per ADD record) | Confirmed | The LMS User record's user number (SLSUSN) is the staff number. SLM303 chains SYSEMPL2 on the entry screen (ERR,2 on not found) and copies the name, center string, join date, and email into the new record. |
| R-002 | LMS User | LMS User (staff uniqueness) | SLCLUS via SLCLUSL2 | Self, uniqueness check | Confirmed | Before writing, SLM303 searches SLCLUSL2 by (staff number, 'HQ'); an existing record with status 'ADD' and blank reset blocks creation (ERR,6). |
| R-003 | LMS User | LMS User (email uniqueness) | SLCLUS via SLCLUSL1 | Self, uniqueness check | Confirmed | Before writing, SLM303 searches SLCLUSL1 by the staff master email; an existing record with status 'ADD' and blank reset blocks creation (ERR,7). |
| R-004 | (all screens) | System Control | (display) -> MENUCTL | Read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and the screen title (CTLSCR), chained once at program start. |
| R-005 | LMS User | LMS User (shared sequence space) | SLCLUS (self) | Self, sequence | Confirmed | The sequence number (SLSSEQ) is a single running counter across all LMS User records, shared with the teacher module S579; the next value is computed at program start from the last record. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Creation-only module | Only WRITER is used on SLCLUS; no update, reset, or delete. Reset (SLSRST) and transaction code (SLSTXC) are always written blank by this program. |
| Shared file with S579 | The teacher-creation module (SLM302) writes the same SLCLUS file with user type 'Teacher'; the sequence space and the duplicate checks apply across both types. |
| Sequence number at start | The next SLSSEQ is computed once at program start (last value + 1, or 1 if the file is empty) and is not re-checked at write time. |
| Creation date = next day | SLSCDT is set to the value computed by the NXTDAT subroutine (today + 1 day per its name and comment); the exact algorithm depends on unstaged shared utilities (DAT505, DATCHG, DATE02). |
| No created-by field | The record stores creation date and time only; no user identity is captured (QJOBN/QUSER are read into data structures but unused). |
| Given name blank | SLSFNM is written blank for staff records; the staff master name goes to SLSLNM and SLSSNM. |
| Login equals email | Both SLSLOG and SLSEML are set to the staff master email (EMPMAL). |
| Duplicate checks consider reset | A previous record only blocks creation when its status is 'ADD' and its reset field is blank; reset or other-status records do not block. |
| Duplicate check timing | CEXIST runs when the confirmation screen is opened AND again on Cmd07 (and on every confirmation-screen re-display); the write happens only after the Cmd07-time check passes. |
| Record locking | SLCLUS opened for update with the A flag; duplicate searches run on the read-only logicals SLCLUSL1/SLCLUSL2. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLCLUS / SLCLUSL1 / SLCLUSL2 definitions not staged | Field list derived from program usage; the physical key of SLCLUS, the exact logical key structures, and any additional fields are Unable to determine from source code. | Migration mapping of the central table is partial |
| SYSEMPL2 definition not staged | Only the fields used by SLM303 are confirmed (number, name, email, join date + century, termination date, center string); exact field lengths are partially uncertain. | Cross-module mapping dependency |
| Center string (EMPSTR / SLSVID) meaning unknown | The field is copied from the staff master to the LMS User record but its business meaning is Unable to determine from source code. | Migration must confirm the field's purpose |
| Creation date offset | Records carry the next day's date. | Data cleansing rule needed for migration |
| No created-by audit | User identity is not recorded on the record. | Audit gap in production data |
| Given name blank in staff records | Downstream consumers must not expect SLSFNM to be populated for 'HQ' records. | Data mapping rule needed for migration |
| Shared date utilities not staged | DAT508, DAT512, DAT505, DATCHG, DATE02 are not staged (only DAT507 is confirmed in CTLSRC). | The next-day and join-date algorithms cannot be fully verified |
| No FK constraints at database level | All relationships are application-enforced. | Migration and integration risk |

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Staff Number | Must not be zero | ERR,1 "Staff number must be entered." |
| V-002 | SCRN1 | Staff Number | Must exist in the staff master (SYSEMPL2) | ERR,2 "Staff number not valid." |
| V-003 | SCRN1 | Staff email (EMPMAL) | Must not be blank (checked twice) | ERR,4 "Staff does not have email address." |
| V-004 | SCRN1 | Termination date (EMPTDT) | Must be zero (staff member not terminated) | ERR,5 "Staff already quited." |
| V-005 | Entry flow / SCRN2 | Staff Number + type 'HQ' | No existing LMS User record with status 'ADD' and blank reset (SLCLUSL2) | ERR,6 "Staff LMS user alreay created." |
| V-006 | Entry flow / SCRN2 | Staff email | No existing LMS User record with status 'ADD' and blank reset using this email (SLCLUSL1) | ERR,7 "LMS email already exist in LMS user record." |

## 11. Business Objects

| Business object | Description |
|---|---|
| Staff Candidate | The staff member identified on SCRN1 (number, resolved name, email loaded as LMS email, join date, SIS ID) after the entry-screen validations |
| Creation Result | The outcome of Cmd07 on SCRN2: record written (success message on SCRN1) or blocked by a duplicate check (error on SCRN2) |
| Duplicate Check Result | The outcome of the two SLCLUS searches (by staff + type, and by email) before the write |
| LMS User Record | The persisted record: type 'HQ', status 'ADD', sequence, next-day creation date, creation time, name, SIS ID, LMS email/login, center string |

## 12. Database Analysis

### 12.1 SLCLUS (LMS User)
- Access: SETGT + READP at startup (last record, for the sequence number);
  WRITER of one new record on a successful creation (file opened UF E K DISK
  A). No update or delete.
- Definitions not staged: field names/types from RPG usage; physical key and
  any additional fields are Unable to determine from source code. Marked
  "Not found" in Appendix A.

### 12.2 SLCLUSL1 / SLCLUSL2 (LMS User logicals)
- SLCLUSL1: SETLL + READ by the staff email (duplicate check V-006). Read-only.
- SLCLUSL2: SETLL + READ by (user number, user type 'HQ') (duplicate check
  V-005). Read-only.
- Both rename the record to RSLCLUS so the same field names apply. Definitions
  not staged.

### 12.3 SYSEMPL2 (staff master)
- Access: CHAIN by staff number (SCRN1 validation). Read-only.
- Definition not staged; only the used fields are confirmed (9A.3.2).

### 12.4 MENUCTL (System Control)
- Access: OPEN, CHAIN (not-found indicator 99 set but not tested), CLOSE at
  startup. Read-only.

### 12.5 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Calling menu --> SLM303: (no parameters; no auth call)
MENUCTL --> SLM303: centred system name, control line text
DAT508 --> SLM303: system date with century (header)
SLCLUS --> SLM303: last record at startup (sequence number)
SCRN1 --> SLM303: Staff Number (typed)
SYSEMPL2 --> SLM303: name, email, join date, termination date (chain)
DAT512 --> SLM303: 8-digit join date (from EMPJDT + EMPJCT)
DAT507 --> SLM303: join date YMD to DMY for display
SCRN2 --> SLM303: Cmd07 create
SLCLUSL2 --> SLM303: duplicate search by (staff, 'HQ')
SLCLUSL1 --> SLM303: duplicate search by staff email
SLM303 --> SLCLUS: WRITER new record (type HQ, status ADD)
SLM303 --> SCRN1: success message (ERR,3) after creation
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- entry screen (SLM303FM, record format: SCRN1)
- Header row 1: centred system name (CTLCTR); "Date:" + system date (DMY
  edited) at the right; "Time:" + TIME at row 2.
- Row 2: title '       Create HQ LMS User Record  - ' (reverse video).
- Row 8: "Staff Number.......:" + 5-digit numeric entry field (EDTCDE Z,
  underlined) and the resolved staff name (30 characters, pink) at column 37.
- Row 20: message line (red/highlight, 60 characters).
- Row 21: control line text (CTLSCR).
- Row 22: "Cmd 01 = Return" (column 2) and "Cmd 07 = Accept" (column 65).
- Function keys: F01 Return, F07 Accept (validate, run the entry-flow
  duplicate check, and if passed open the confirmation screen). No search key;
  no scroll/roll keys are used by the program.

### 14.2 SCRN2 -- confirmation screen (SLM303FM, record format: SCRN2)
- Row 4: "Staff Number.....:" + 5-digit numeric display and name (30
  characters, yellow).
- Row 6: "Staff Join Date..:" + date (DMY).
- Row 9: "Staff SIS ID.....:" + 30-character field (pink).
- Row 12: "Staff Email......:" + 80-character field (green).
- Row 15: "Staff LMS Email..:" + 80-character field (pink).
- Row 20: message line (red/highlight, 60 characters).
- Row 21: control line text (CTLSCR).
- Row 22: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 35).
- Function keys: F01 Return (back to SCRN1), F07 Accept (duplicate checks and
  write). All fields are display-only (O); the user cannot edit the values.

## 15. Reports
None. The display file carries the PRINT keyword (standard) but no print
records are defined or written by this program; there is no Cmd05/print
function.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called program | Purpose | Where staged | Availability |
|---|---|---|---|
| SLM303 | Main program | this module's folder | Available |
| DAT508 | Current system date with century | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT507 | Date format conversion (YMD and DMY) | _SUBPROGRAMS | Available (CTLSRC) |
| DAT512 | Reconstruct 8-digit date from 6-digit date + century | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT505 | Date add/convert (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATCHG | Date format change (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATE02 | Date add of 1 day (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |

No authentication program is called (no SGM580, no GETUSR, no CLP). No search
popup and no name-builder program is called (unlike SLM302).

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SLM303FM | SCRN1 (staff number entry), SCRN2 (confirmation + create) |

## 17. Error Handling

- 7 error/success messages are stored in the compile-time ERR table (10 slots
  declared; slots 8-10 empty; 60 characters each, max display line 10). All
  messages are quoted verbatim in the Business Rules Wiki section 12, including
  the original spelling "alreay" in ERR,6 and "quited" in ERR,5.
- Message 03 ("Staff LMS record created successfully.") is a success message
  displayed on the same red message line as errors -- a cosmetic defect.
- All entry-screen failures (V-001 to V-004) set indicator 21, load the
  message, and re-display SCRN1; the record is never touched.
- Duplicate-check failures (V-005, V-006) set indicator 12, load the message,
  and exit CEXIST without writing; on SCRN2 the error is displayed; in the
  entry flow control returns to SCRN1, which clears the message line on its
  next display (the entry-stage duplicate error is therefore not directly
  visible).
- Not-found handling: MENUCTL chain (indicator 99 set, not tested -- header
  blank), SYSEMPL2 (ERR,2).
- No other error recovery; unexpected file errors fall to default OPM
  behaviour.

## 18. Security

- Entry gate: none in-program. The staged entry point makes no auth call;
  access is enforced by the calling menu and IBM i object authority (BR-001).
- Record locking: SLCLUS opened for update with the A flag (BR-014). The
  duplicate searches run on the read-only logicals.
- Delete protection: there is no delete, update, or reset function in this
  module -- only creation (BR-013).
- Audit: the record carries creation date (next day) and creation time only; no
  created-by user (QJOBN/QUSER captured into data structures but unused).
- The staff email address (EMPMAL) is displayed in full on the confirmation
  screen and stored on the record as both LMS login and LMS email.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu - exact menu Unable to determine] --> P[SLM303]
    P --> D508[DAT508 current date]
    P --> D507[DAT507 date conversion]
    P --> D512[DAT512 join date reconstruction]
    P --> D505[DAT505 date add/convert]
    P --> DCHG[DATCHG date format change]
    P --> D02[DATE02 date add 1 day]
    P --> F1[SLCLUS chain/read/write]
    P --> F1L[SLCLUSL1 read by email]
    P --> F2L[SLCLUSL2 read by number and type]
    P --> F2[SYSEMPL2 chain]
    P --> F4[MENUCTL chain]
```

| Caller | Callee | Purpose |
|---|---|---|
| Calling menu (Unable to determine from source code) | SLM303 | Entry (no CLP staged) |
| SLM303 | DAT508 | Current system date with century |
| SLM303 | DAT507 | Date conversion (startup; join date; NXTDAT) |
| SLM303 | DAT512 | Join date 6-digit + century to 8-digit |
| SLM303 | DAT505 | Date add/convert (NXTDAT, x2) |
| SLM303 | DATCHG | Date format change (NXTDAT, x2) |
| SLM303 | DATE02 | Date add of 1 day (NXTDAT) |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    P[SLM303.RPG] --> DSPF[SLM303FM display file]
    P --> F1[SLCLUS physical file]
    P --> F1L[SLCLUSL1 logical file by email]
    P --> F2L[SLCLUSL2 logical file by number and type]
    P --> F2[SYSEMPL2 physical file]
    P --> F4[MENUCTL physical file]
    P --> U1[DAT508 / DAT507 / DAT512 / DAT505 / DATCHG / DATE02 date utilities]
```

## 21. Logical Architecture

Classic OPM two-screen creation pattern without a CL wrapper: one
indicator-driven RPG program with an entry screen (staff number + sequential
validation) and a read-only confirmation screen where the actual write happens.
All data comes from the staff master; the two keyed logicals over the LMS User
file provide the duplicate guards (run at entry flow, on confirmation-screen
open, and on Cmd07); a shared date-utility chain computes the (next day)
creation date and reconstructs the 6-digit join date. There is no in-program
authentication, no search popup, no change log, no print function, and no way
to undo a creation. The module is the staff-side half of the LMS user creation
pair -- S579 (SLM302) performs the analogous flow for teacher records into the
same SLCLUS file, with a Cmd02 search popup, an active-LMS-email lookup in the
school LMS file, and the 'SGP-T' SIS prefix in place of 'SGP-H'.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low. One 301-line OPM RPG with three subroutines (NXTDAT, CEXIST, INTDTA), an
indicator-driven mainline with four main tags (START, SCR02, END, ENDCHK), a
7-message compile-time error table, and four disk files plus the display file.
No loops beyond the two SETLL/READ duplicate scans.

### 23.2 Notable Patterns
- No CLP and no in-program authentication -- same as the teacher module S579
  (the only modules in this batch without an SGM580/GETUSR gate in the staged
  entry point).
- Structural twin of SLM302 with these differences: staff master SYSEMPL2
  instead of Teacher Master STCMST; no Cmd02 search popup (no STC501 call); no
  SST508 name builder (single name field EMPNAM); no school LMS file (no
  STCMSL) -- the staff master email (EMPMAL) is used directly as the LMS email
  and LMS login; user type 'HQ     ' instead of 'Teacher'; SIS prefix 'SGP-H'
  instead of 'SGP-T'; join date reconstructed from 6-digit + century via
  DAT512 instead of a plain 8-digit field; the given-name field (SLSFNM) is
  left blank; only 7 error messages (slots 8-10 empty).
- The duplicate check (CEXIST) runs three times in a session path: at the
  entry flow after Cmd07 validations, on every SCRN2 re-display, and at
  Cmd07 on SCRN2. A conflict found in the entry flow sends control back to
  SCRN1, which clears the message line on display -- the duplicate error at
  that stage is therefore not visible to the user until a later key press.
- The email-not-blank check appears twice in the SCRN1 flow (after the chain
  and again after the join-date work); the second is redundant but harmless.
- Creation date = next day (NXTDAT, identical routine to SLM302). The sequence
  number is computed once at program start (last SLSSEQ + 1, or 1) and reused
  for every creation within the session; the sequence space is shared with
  SLM302, so concurrent sessions can compute the same number.
- QJOBN and QUSER are captured into program data structures but never used --
  no created-by audit is possible from this program.
- Indicator 61 (which would hide "Cmd 07 = Accept" on SCRN1) is never set; the
  text is always displayed.
- The MENUCTL chain not-found indicator (99) is set but never tested -- a
  missing control record results in a blank header, not an error.
- The duplicate checks only treat a previous record as a conflict when its
  status is 'ADD' and its reset field is blank; reset or other-status records
  allow a new creation.
- ERR,3 (success) is displayed on the red error line.
- The DSPF retains DDS change history from an earlier program (1991 VINCENT
  R03M00 generation), indicating the screen definition was copied from an
  older module and adapted.
- ROLLUP/ROLLDOWN are declared at the display file level but no scroll
  indicators are set by the program.

### 23.3 Missing Documentation
- No DDS definitions for SLCLUS, SLCLUSL1, SLCLUSL2, or SYSEMPL2 in staging
  (all marked Not found); field lists are derived from program usage.
- No CLP staged, and no menu definition staged -- the calling menu and option
  are Unable to determine from source code.
- DAT508, DAT512, DAT505, DATCHG, DATE02 are not staged (presumed CTLSRC
  shared date utilities, unconfirmed); the NXTDAT and join-date algorithms
  cannot be fully verified.
- The business meaning of the center string (EMPSTR -> SLSVID) and of the
  transaction code (SLSTXC) is Unable to determine from source code.
- The exact lengths of the SYSEMPL2 fields are Unable to determine from source
  code (definition not staged).

### 23.4 Commented-out / removed code
- No commented-out executable code (column 7 = '-') was found in the staged
  SLM303 member; the RPG contains only normal comment lines (no 080526-style
  change staging, unlike SLM302).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SLCLUS | LMS User (primary write target; shared with S579) | Not found (definition not staged; usage confirmed in RPG) |
| SLCLUSL1 | LMS User logical by LMS email (duplicate check) | Not found (definition not staged) |
| SLCLUSL2 | LMS User logical by (user number, user type) (duplicate check) | Not found (definition not staged) |
| SYSEMPL2 | Staff master (validation + source data) | Not found (definition not staged; usage confirmed in RPG) |
| MENUCTL | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SLM303 | Main program | Available |
| CLP | (none staged) | Not found (no CLP staged for this module) |
| DAT508 | Current date with century | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT512 | Join date 6-digit + century to 8-digit | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT505 | Date add/convert (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATCHG | Date format change (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATE02 | Date add of 1 day (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |

### A.3 Display Files

| File | Mark |
|---|---|
| SLM303FM | Available |

### A.4 Printer Files
None in this module.

### A.5 Summary
- Staged and read: 2 files (RPG, DSPF); no CLP staged.
- Shared definitions used: MENUCTL.pf, DAT507.rpg in _SUBPROGRAMS.
- Not found: SLCLUS/SLCLUSL1/SLCLUSL2/SYSEMPL2 definitions; DAT508, DAT512,
  DAT505, DATCHG, DATE02; CLP; menu definition.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SLM303.RPG | 301 | 01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\SLM303.RPG |
| SLM303FM.DSPF | 102 | 01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\SLM303FM.DSPF |

Full text is in the staged source folder. No CLP exists in the staged folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S580 from staged source |

## Appendix D: Program Call Matrix

### From SLM303.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | Current system date with century (startup) | not staged |
| DAT507 | Date conversion (startup header; join date display; NXTDAT) | _SUBPROGRAMS |
| DAT512 | Join date reconstruction (6-digit + century to 8-digit) | not staged |
| DAT505 | Date add/convert (NXTDAT, x2) | not staged |
| DATCHG | Date format change (NXTDAT, x2) | not staged |
| DATE02 | Date add of 1 day (NXTDAT) | not staged |

### Summary Statistics
- Total external calls from SLM303: 6 distinct programs (DAT507 called x2 at
  run time, DAT512 x1, DAT505 x2, DATCHG x2, DATE02 x1; CEXIST up to x3 per
  session path).
- Database files opened: 4 (MENUCTL, SYSEMPL2, SLCLUSL1, SLCLUSL2) plus
  SLCLUS (update) and the SLM303FM workstation display file.

---
*End of SLM303 Complete Functional Specification -- Business View v2.0*
*Sources: 01_SOURCE_FILE\SLM303_Create_Staff_LMS_User_Record\ (SLM303.RPG, SLM303FM.DSPF); no CLP staged; shared definitions in 01_SOURCE_FILE\_SUBPROGRAMS\*
*Business rules and user stories embedded in full from SLM303-Business-Rules-Wiki.md and SLM303-User-Stories.md; ERD embedded in full from SLM303-ERD.md*
