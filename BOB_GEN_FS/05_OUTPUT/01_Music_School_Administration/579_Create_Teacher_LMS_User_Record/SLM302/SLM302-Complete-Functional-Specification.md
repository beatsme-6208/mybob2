# SLM302 -- Create Teacher LMS User Record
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
| SLM302.RPG | 335 | Main program: two screens, teacher validation, active LMS email lookup, duplicate checks, single record creation |
| SLM302FM.DSPF | 105 | Display file: SCRN1 (teacher number entry + search), SCRN2 (confirmation + create) |

All files are staged in `01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\`.
No CL controller (CLP) is staged for this module; the staged entry point is the
RPG program directly.

### 1.2 Scope

This specification covers the S579 menu entry (Create Teacher LMS User Record):
the OPM RPG program SLM302 and its display file SLM302FM. The module takes an
existing teacher from the Teacher Master (STCMST) and creates a new record in
the LMS User file (SLCLUS) with user type 'Teacher' and status 'ADD'. The
teacher's LMS email is taken from the first active (status 'A') entry of the
teacher in the school LMS file (STCMSL). Creation is blocked when the teacher
number is blank or unknown, when the teacher has quit, when the teacher master
email is blank, when no active LMS email exists, when an 'ADD' record for the
teacher already exists, or when the LMS email is already used by an 'ADD'
record. The module is creation-only: no update, reset, or delete function
exists. The sibling module S580 (SLM303) creates staff records into the same
SLCLUS file.

**No in-program authentication:** the staged entry point makes no call to any
authentication program (no SGM580, no GETUSR, no CLP). Access is enforced by
the calling menu and by IBM i object authority.

## 2. Program Overview

### 2.1 SLM302.RPG (main program)

- Header comment: Program Name SLM302, Written By TAYLH, MODIFIED ON 22 JUL
  2025, NOTE "Create Teacher LMS User Record". Change log: "080526 TAYLH Chk
  active LMS email exit then allow create" (the 08/05/2026 change that added
  the active LMS email check and the two logical-file duplicate checks).
- File specifications:
  - SLM302FM (CF, E, WORKSTN) -- display file.
  - MENUCTL (IF, E, DISK, UC) -- system control record; opened, chained, and
    closed at startup.
  - STCMST (IF, E, K, DISK) -- Teacher Master, keyed by teacher number.
  - STCMSL (IF, E, K, DISK) -- school LMS file per teacher, keyed by teacher
    number (line prefixed 08056 -- added with the 08/05/2026 change).
  - SLCLUSL1 (IF, E, K, DISK) -- LMS User logical keyed on the LMS email;
    record renamed to XLCLUSL1 (RSLCLUS).
  - SLCLUSL2 (IF, E, K, DISK) -- LMS User logical keyed on (user number, user
    type); record renamed to XLCLUSL2 (RSLCLUS).
  - SLCLUS (UF, E, K, DISK, A) -- LMS User physical file, update keyed access
    with the A flag.
- Error table: ERR (10 elements x 60 characters, max display line 10), declared
  on the display file specification line.
- Program data structures (SDS): QPROG (screen/program name), QPARMS (number of
  parameters), QJOBN (job name, system fields 244-253), QUSER (user ID, system
  fields 254-263). QJOBN and QUSER are captured but not referenced anywhere in
  the visible code.
- Subroutines: NXTDAT (compute the next day's date), CRTLUS (create the LMS
  user record, with the duplicate checks), INTDTA (blank/zero all record
  fields before write).
- Tags: START (SCRN1 loop), SCR02 (SCRN2 loop), END, ENDTCH (exit point inside
  CRTLUS after a duplicate conflict).
- External calls: DAT508, DAT507, STC501, SST508, DAT505, DATCHG, DATE02.

### 2.2 SLM302FM.DSPF (display file)

- 24 x 80 display (DSPSIZ(24 80 *DS3)); MSGLOC(24); PRINT keyword present (no
  print records used by the program); ROLLUP(88)/ROLLDOWN(89) declared at file
  level but no roll logic exists in the program and no scroll indicators are
  used.
- SCRN1 ("SLM302-1"):
  - Header: centred system name (CTLCTR) row 1; "Date:" + system date (SCDATE,
    edited '  /  /    ') at row 1; "Time:" + TIME at row 2.
  - Title: '     Create Teacher LMS User Recor- d     ' (row 2, reverse
    video).
  - Row 8: "Teacher Number.....:" + WTCNUM (5Y0, EDTCDE(Z), browsable input,
    underlined; attribute changes on indicator 21).
  - Row 8 (column 37): resolved teacher name WTCNAM (40A, pink).
  - Row 20: message line (ERROR, 60A, red/highlight).
  - Row 21: control line (CTLSCR).
  - Row 22: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 65,
    displayed while indicator 61 is off -- indicator 61 is never set by the
    program, so the text is always shown), "Cmd 02 = Search Teacher#" (column
    26).
  - Keys: CF01 (Return), CF07 (Accept), CF02 (Search Teacher#); KEEP.
- SCRN2 ("SLM302-2"):
  - Row 4: "Teacher Number...:" + WTCNUM (5Y0 O, EDTCDE(Z)) and WTCNAM (40A,
    yellow, column 35).
  - Row 6: "Teacher Join Date:" + WTCJDT (8Y0, edited '  /  /    ').
  - Row 9: "Teacher SIS ID..." + WLSSID (30A, pink, column 29).
  - Row 12: "Teacher Email....:" + WTEMIL (80A, green, column 29).
  - Row 15: "Teacher LMS Email:" + WLSEML (80A, pink, column 29).
  - Row 20: message line (ERROR, 60A, red/highlight).
  - Row 21: control line (CTLSCR).
  - Row 22: "Cmd 01 = Return" (column 2), "Cmd 07 = Accept" (column 35).
  - Keys: CF01 (Return), CF07 (Accept); KEEP.
- DDS change history header shows an earlier generation (1991/05/15 VINCENT
  R03M00; QPGMR R08M00) and the current generation 20260508 TAYLH (V7R4M0),
  indicating the screen definition was copied from an older module and adapted.

## 3. Functional Specification

### 3.1 Entry and authentication
There is no CL controller and no authentication call. The calling menu starts
SLM302 directly; who may run it is controlled by the menu and by IBM i object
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
   if the file is empty, WSEQ = 1.
6. WTCNUM zeroed; SCRN1 displayed.

### 3.3 SCRN1 -- entry screen and key routing
On each SCRN1 display the message line is cleared (after the display) and the
indicator group 21 is reset.

- Cmd01 (Return): the program ends (tag END sets LR and returns) and control
  returns to the calling menu.
- Cmd02 (Search Teacher#): in a loop, CALL STC501 (teacher number search
  popup) with the work field QTCNUM; if the user selects a teacher (QTCNUM not
  0), WTCNUM = QTCNUM; control goes back to START (SCRN1 re-displays). The
  popup may be re-opened while Cmd02 remains pressed.
- Any other key (Enter or Cmd07): the validation sequence in 3.4 runs. If it
  fails, the error is displayed and SCRN1 re-displays. If it passes AND Cmd07
  was the key pressed, control falls through to SCR02 (SCRN2); if it passes
  with a plain Enter, the NKG branch re-displays SCRN1.

### 3.4 SCRN1 validation sequence (order of execution)
1. Teacher Number must not be zero -- ERR,1 ("Teacher number cannot be
   zero."), indicator 21.
2. CHAIN STCMST by the teacher number: not found (92) -- ERR,2 ("Teacher
   number not valid."), indicator 21.
3. Teacher found: CALL SST508 to build the full display name (STFNAM, STLNAM,
   STONAM -> WTCNAM); WTEMIL = STEMIL (teacher master email); WLSEML blanked.
4. Active LMS email lookup (08/05/2026 change): SETLL STCMSL by the teacher
   number; READ STCMSL (end-of-range indicator 66); loop until end: the first
   record with SLTSTS = 'A' supplies its email (SLTEML -> WLSEML), indicator 11
   set, loop left. If no active entry is found -- ERR,8 ("Teacher LMS email not
   found in school system."), indicator 21.
5. SIS ID built: WLLTCH = teacher number (5,0 zero-padded); WLSSID = 'SGP-T' +
   WLLTCH (30 characters).
6. Join date converted: CALL DAT507 (STJDAT year-month-day -> WTCJDT
   day-month-year) for SCRN2 display.
7. Quit check: if STQDAT is not zero -- ERR,5 ("Teacher already quited."),
   indicator 21.
8. Email check: if STEMIL is blank -- ERR,4 ("Teacher does not have email
   address."), indicator 21.

### 3.5 SCR02 -- confirmation screen and key routing
SCRN2 displays the teacher's number, full name (yellow), join date, SIS ID
(pink), teacher master email (green), and the LMS email to be used (pink).

- Cmd01 (Return): back to SCRN1 (tag START); nothing is written.
- Any key other than Cmd07: SCRN2 simply re-displays (NKG branch).
- Cmd07 (Accept): indicator 01 is cleared, then EXSR CRTLUS runs the creation
  sequence (3.6). After return: if indicator 01 is on (created), ERR,3
  ("Teacher LMS record created successfully.") is loaded into the message line
  and control goes to START (SCRN1 shows the message); otherwise (a duplicate
  conflict set indicator 12 and loaded the error) control goes to SCR02, which
  re-displays SCRN2 with the error message.

### 3.6 CRTLUS -- creation subroutine
1. Teacher duplicate check: WWSUTY = 'Teacher'; QLSUSN = teacher number;
   SETLL/READ SLCLUSL2 by (user number, user type). If a record is found with
   SLSRST blank AND SLSSTS = 'ADD': ERR,6 ("Teacher LMS user alreay created."),
   indicator 12 set, exit to ENDTCH (no write).
   (The 08/05/2026 change commented out the original in-routine check -- chain
   Teacher Master and block on a blank master email, ERR,4 -- because that
   validation now runs on the entry screen in 3.4.)
2. LMS email duplicate check (08/05/2026 change): SETLL/READ SLCLUSL1 by the
   LMS email (WLSEML). If a record is found with SLSSTS = 'ADD' AND SLSRST
   blank: ERR,7 ("LMS email already exist in LMS user record."), indicator 12
   set, exit to ENDTCH (no write).
3. EXSR INTDTA: all record fields zeroed/blanked.
4. Record population (only reached when no conflict):
   - SLSSEQ = WSEQ (the sequence number computed at startup);
   - SLSUSN = teacher number;
   - SLSUTY = 'Teacher';
   - SLSCDT = WNXTDT (NEXT day, year-month-day);
   - SLSCTI = TTIME (current time);
   - SLSFNM = STFNAM; SLSLNM = STLNAM; SLSSNM = STFNAM + STLNAM:1 + STONAM:1
     (full name);
   - SLSSID = WLSSID ('SGP-T' + number);
   - SLSLOG: the original assignment (SLSLOG = STEMIL) is commented out in the
     08/05/2026 change; a replacement staged line assigns SLSLOG = WLSEML with
     an ambiguous staging prefix -- the exact value is Unable to determine from
     source code;
   - SLSEML = WLSEML (active LMS email; 08056 line, live);
   - SLSVID = STCSTR (Teacher Master string field; business meaning Unable to
     determine from source code);
   - SLSSTS = 'ADD'; SLSRST = blank; SLSTXC = blank.
5. WRITER SLCLUS writes the record (file opened UF with the A flag).
6. WSEQ incremented locally (next creation within the same session); indicator
   01 set (success).

### 3.7 NXTDAT -- next day date subroutine
Per its name and comment ("Get Next Day Date"), computes today + 1 day in
year-month-day (8-digit) into WNXTDT. The visible algorithm: copies SCDATE
(DDMMYYYY from DAT508); CALL DAT505 (date add/convert, offset 1) producing a
6-digit DDMMYY value; CALL DATCHG to change DDMMYY to MDY6; CALL DATE02 with
DIFDAY = 1 (date add of 1 day) producing the target MDY6 value; CALL DATCHG to
change it back to DMY6; CALL DAT505 to re-attach the century producing DDMMYYYY;
CALL DAT507 to convert DMY to YMD into WNXTDT. DAT505, DATCHG, and DATE02 are
not staged, so the exact contribution of each step (for example whether DAT505
or DATE02 performs the +1) is Unable to determine from source code; the net
effect per the routine's name and comment is today + 1 day.

## 4. Logical Application Structure

```
Calling menu (exact menu: Unable to determine from source code)
  +-- SLM302   (RPG main -- no CLP staged, no auth call)
       |   Files: SLM302FM (display), MENUCTL (open/chain/close),
       |          STCMST (read), STCMSL (read),
       |          SLCLUSL1 (read, by LMS email), SLCLUSL2 (read, by number+type),
       |          SLCLUS (update, A flag)
       |   +-- DAT508   (current date with century)
       |   +-- DAT507   (date conversion YMD <-> DMY; 3 calls)
       |   +-- DAT505   (date add/convert; NXTDAT x2)
       |   +-- DATCHG   (date format change; NXTDAT x2)
       |   +-- DATE02   (date add of 1 day; NXTDAT x1)
       |   +-- STC501   (Cmd02 SCRN1: teacher number search popup)
       |   +-- SST508   (full-name builder)
       +-- subroutines: NXTDAT, CRTLUS, INTDTA
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The calling menu starts SLM302. No in-program authentication is performed.
2. SLM302 chains MENUCTL (screen header), fetches the system date (DAT508) and
   time, computes the next day's date (NXTDAT), and determines the next LMS
   User sequence number (last SLSSEQ + 1, or 1 if the file is empty). SCRN1 is
   displayed.
3. On SCRN1 the user can: Cmd01 to exit; Cmd02 to pick a teacher number from
   the STC501 search popup; or Enter/Cmd07 to validate the teacher. Validation
   runs in sequence (number not zero, teacher exists, active LMS email exists,
   not quit, master email not blank); the first failure displays the error and
   re-displays SCRN1.
4. If Cmd07 is pressed and all validations pass, SCRN2 (confirmation) opens
   showing the name, email, join date, SIS ID, and the LMS email to be used.
5. On SCRN2, Cmd07 runs CRTLUS: duplicate check by (teacher number, 'Teacher')
   on SLCLUSL2, then by LMS email on SLCLUSL1. A conflict displays the error on
   SCRN2 and stays there.
6. With no conflict, a new LMS User record is written (type 'Teacher', status
   'ADD', sequence number, next-day creation date, creation time, names, SIS
   ID, LMS email, center string) and control returns to SCRN1 with the success
   message "Teacher LMS record created successfully." The teacher number is not
   cleared.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Calling menu starts SLM302 - no in-program auth] --> B[Start: load system date and time, next day date, last LMS user sequence number]
    B --> C[SCRN1: enter or search Teacher Number]
    C --> D{Which key was pressed}
    D -->|Cmd01 Return| E[End - return to menu]
    D -->|Cmd02 Search| F[STC501 teacher search popup fills Teacher Number]
    F --> C
    D -->|Any other key including Cmd07| G{Teacher Number is zero}
    G -->|Yes| H[Error: Teacher number cannot be zero]
    H --> C
    G -->|No| I{Teacher exists in Teacher Master}
    I -->|No| J[Error: Teacher number not valid]
    J --> C
    I -->|Yes| K[Build full name, take master email, find first active LMS email in school LMS file]
    K --> L{Active LMS email found}
    L -->|No| M[Error: Teacher LMS email not found in school system]
    M --> C
    L -->|Yes| N{Teacher has a quit date}
    N -->|Yes| O[Error: Teacher already quited]
    O --> C
    N -->|No| P{Teacher master email blank}
    P -->|Yes| Q[Error: Teacher does not have email address]
    Q --> C
    P -->|No| R{Cmd07 Accept pressed}
    R -->|No - plain Enter| C
    R -->|Yes| S[SCRN2: confirmation screen with name, email, join date, SIS ID, LMS email]
    S --> T{Key on SCRN2}
    T -->|Cmd01| C
    T -->|Cmd07 Create| U{Duplicate checks}
    U -->|Existing ADD record for this teacher| V[Error: Teacher LMS user alreay created]
    V --> S
    U -->|Email already in use by an ADD record| W[Error: LMS email already exist in LMS user record]
    W --> S
    U -->|No conflict| X[Write new LMS User record: type Teacher, status ADD, next sequence, creation date = next day]
    X --> Y[Return to SCRN1 with message: Teacher LMS record created successfully]
```

## 6. Decision Logic

| # | Decision | Outcome | Source |
|---|---|---|---|
| D-1 | SCRN1: Cmd01? | End program (tag END, LR set). | SLM302.RPG *INKA branch |
| D-2 | SCRN1: Cmd02? | Loop: CALL STC501; if QTCNUM not 0, WTCNUM = QTCNUM; back to SCRN1. | SLM302.RPG KB DO loop |
| D-3 | SCRN1: Teacher Number = 0? | ERR,1, indicator 21, re-display. | SLM302.RPG WTCNUM IFEQ 0 |
| D-4 | SCRN1: CHAIN STCMST not found (92)? | ERR,2, indicator 21, re-display. | SLM302.RPG CHAIN STCMST 92 |
| D-5 | STCMSL: an entry with status 'A' found? | Yes: first one's email -> WLSEML, indicator 11. No: ERR,8, re-display. | SLM302.RPG SETLL/READ STCMSL loop, N11 branch |
| D-6 | SCRN1: STQDAT not 0? | ERR,5, re-display. | SLM302.RPG STQDAT IFNE 0 |
| D-7 | SCRN1: STEMIL blank? | ERR,4, re-display. | SLM302.RPG STEMIL IFEQ *BLANK |
| D-8 | SCRN1: Cmd07 (KG) pressed and all validations passed? | Fall through to SCR02 (SCRN2). Plain Enter (NKG): re-display SCRN1. | SLM302.RPG NKG GOTO START before SCR02 tag |
| D-9 | SCRN2: Cmd01? | Back to SCRN1 (tag START). | SLM302.RPG SCR02 KA branch |
| D-10 | SCRN2: key other than Cmd07? | SCRN2 re-displays. | SLM302.RPG SCR02 NKG branch |
| D-11 | CRTLUS: SLCLUSL2 record with SLSRST blank and SLSSTS 'ADD' for (teacher, 'Teacher')? | Yes: ERR,6, indicator 12, exit (no write). | SLM302.RPG CRTLUS first loop |
| D-12 | CRTLUS: SLCLUSL1 record with SLSSTS 'ADD' and SLSRST blank for the LMS email? | Yes: ERR,7, indicator 12, exit (no write). | SLM302.RPG CRTLUS second loop (08056) |
| D-13 | CRTLUS: no conflict? | INTDTA, populate record, WRITER SLCLUS, indicator 01. | SLM302.RPG CRTLUS N12 branch |
| D-14 | After CRTLUS: indicator 01 on? | Yes: ERR,3 success message, back to SCRN1. No: SCRN2 re-displays with the duplicate error. | SLM302.RPG SCR02 *IN01 branch |

## 7. State Transitions

| State | Entry | Exit events |
|---|---|---|
| SCRN1 idle | Program start; after any SCRN1 re-display | Cmd01 (end), Cmd02 (teacher popup), Enter/Cmd07 (validate; error or, on Cmd07, SCRN2) |
| SCRN2 confirmation (read-only) | Cmd07 on SCRN1 with all validations passed | Cmd01 (back to SCRN1), Cmd07 (duplicate checks and write, or error) |
| LMS User record (persistent) | WRITER in CRTLUS | Created with status 'ADD', reset blank, transaction code blank. No further transitions from this module (reset handled by another, unstaged process). |

## 8. Business Rules

Full list from `SLM302-Business-Rules-Wiki.md` (embedded in full):

### BR-001: No In-Program Authentication
The staged entry point (SLM302) makes no call to any authentication program. There is no SGM580, no GETUSR, and no CL controller staged for this module. Who may run the module is controlled by the calling menu and by IBM i object authority on the program and its files.
Source: SLM302.RPG -- no CALL to any auth program; no CLP staged in 01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\.

### BR-002: Teacher Number Is Required
A teacher number must be entered (directly or via the Cmd02 search) before a record can be created. A blank/zero teacher number is rejected.
Fail: "Teacher number cannot be zero."
Source: SLM302.RPG -- WTCNUM IFEQ 0 leads to ERR,1.

### BR-003: The Teacher Must Exist in the Teacher Master
The entered teacher number must exist in the Teacher Master (STCMST). Unknown teacher numbers are rejected and the teacher is never loaded.
Fail: "Teacher number not valid."
Source: SLM302.RPG -- CHAIN STCMST by WTCNUM, not-found (92) leads to ERR,2.

### BR-004: The Teacher Must Have an Email Address
The teacher's email address in the Teacher Master (STEMIL) must not be blank. The address is displayed on the confirmation screen but, in the current version, is not the address stored on the LMS User record (see BR-012).
Fail: "Teacher does not have email address."
Source: SLM302.RPG -- STEMIL IFEQ *BLANK leads to ERR,4.

### BR-005: A Quit Teacher Cannot Be Created
If the teacher has a quit date in the Teacher Master (STQDAT is not zero), no LMS User record can be created for that teacher.
Fail: "Teacher already quited."
Source: SLM302.RPG -- STQDAT IFNE 0 leads to ERR,5.

### BR-006: The Teacher Must Have an Active LMS Email in the School LMS File
The teacher must have at least one entry with status 'A' (active) in the school LMS file (STCMSL) for their teacher number; the email of the first such entry is used as the LMS email for the new record. If the teacher has no active entry, creation is blocked. (This check was added by the 08/05/2026 change; before it, the teacher master email was used and only the duplicate check existed.)
Fail: "Teacher LMS email not found in school system."
Source: SLM302.RPG -- SETLL/READ STCMSL by WTCNUM; loop stops at the first record with SLTSTS = 'A' (MOVEL SLTEML WLSEML); if none found (indicator 11) leads to ERR,8.

### BR-007: One Active "ADD" Record per Teacher
A Teacher LMS User record is created only if no existing LMS User record with status 'ADD' and a blank reset field exists for the same teacher number and user type 'Teacher'. (A record in another status, or with a reset value, does not block creation.)
Fail: "Teacher LMS user alreay created."
Source: SLM302.RPG CRTLUS -- SETLL/READ SLCLUSL2 by (teacher number, 'Teacher'); SLSRST = *BLANK and SLSSTS = 'ADD' leads to ERR,6.

### BR-008: The LMS Email Must Not Already Be in Use
The teacher's active LMS email must not already appear on an existing LMS User record with status 'ADD' and a blank reset field.
Fail: "LMS email already exist in LMS user record."
Source: SLM302.RPG CRTLUS -- SETLL/READ SLCLUSL1 by the LMS email (WLSEML); SLSSTS = 'ADD' and SLSRST = *BLANK leads to ERR,7.

### BR-009: The Created Record Is a New "ADD" Record
The created LMS User record is always written with status 'ADD', a blank reset field, and a blank transaction code. The user type is set to 'Teacher'. The sequence number is the last sequence number found in the LMS User file at program start, plus 1 (or 1 if the file is empty). The creation date is set to the NEXT day (not the creation day) and the creation time to the current time.
Source: SLM302.RPG -- startup: XSEQ = *HIVAL, SETGT/READP SLCLUS, WSEQ = SLSSEQ + 1 (or 1); CRTLUS: SLSSTS = 'ADD', SLSRST/SLSTXC blank, SLSSEQ = WSEQ, SLSCDT = WNXTDT (NXTDAT = today + 1 day), SLSCTI = TTIME.

### BR-010: The SIS ID Is Built From a Fixed Prefix and the Teacher Number
The SIS ID stored on the LMS User record is the fixed prefix "SGP-T" followed by the teacher number zero-padded to 5 digits (for example, SGP-T00042).
Source: SLM302.RPG -- MOVEL 'SGP-T' WLSSID; CAT WLLTCH (5,0 copy of WTCNUM).

### BR-011: The Teacher's Name Is Stored in Three Forms
The first name (STFNAM) is stored as the given name, the last name (STLNAM) as the last name, and the full name (first + last + other, concatenated) as the surname field on the LMS User record. The combined display name on the screens is built by the shared name builder SST508 from the first, last, and other name fields.
Source: SLM302.RPG -- CALL SST508 (STFNAM, STLNAM, STONAM -> WTCNAM); CRTLUS: SLSFNM = STFNAM, SLSLNM = STLNAM, SLSSNM = STFNAM + STLNAM:1 + STONAM:1.

### BR-012: The LMS Email Comes From the School LMS File, Not the Teacher Master
In the current (08/05/2026) version the LMS email stored on the record (SLSEML) is the teacher's active LMS email from the school LMS file (STCMSL), not the teacher master email (STEMIL). The teacher master email is still validated as non-blank (BR-004) and shown on the confirmation screen, but its old assignment to the record's login field (SLSLOG) is commented out in the staged source. A replacement staged line assigns the same active LMS email to SLSLOG; the staging prefix on that line is ambiguous, so the exact value written to the login field (SLSLOG) is Unable to determine from source code -- it is either the active LMS email or blank.
Source: SLM302.RPG -- line 08056: MOVEL WLSEML SLSEML (live); original "MOVEL STEMIL SLSLOG" commented out; replacement staged line "MOVEL WLSEML SLSLOG" carries an ambiguous staging prefix.

### BR-013: Creation Is Confirmed With a Message on the Entry Screen
After a successful creation, the user returns to the entry screen where the message "Teacher LMS record created successfully." is displayed on the message line. The teacher number field is NOT cleared, so pressing Accept again with the same number will be blocked by the duplicate check (BR-007).
Source: SLM302.RPG -- indicator 01 set by CRTLUS; MOVEL ERR,3 ERROR; GOTO START (SCRN1); WTCNUM is not reset.

### BR-014: Creation Only -- No Edit, Cancel, or Void
This module only creates LMS User records. It never updates, resets, or deletes an existing record, and there is no user-accessible way to undo a creation from this screen. (The reset and transaction code fields exist on the record but are only ever written blank by this program.)
Source: SLM302.RPG -- only operation on SLCLUS is WRITER of a new record.

### BR-015: The LMS User File Is Opened for Update With the A Flag
The LMS User physical file is opened for update, keyed, with the A flag, so record-level locking applies to the file access used by this program.
Source: SLM302.RPG -- F SLCLUS (UF E K DISK A).

### BR-016: Screen Header Text Comes From the System Control Record
Both screens display the centred system name and the control line from the System Control file (MENUCTL), chained once at program start. If the control record is missing, the header simply displays blank (the not-found indicator is set but not tested).
Source: SLM302.RPG -- OPEN/CHAIN/CLOSE MENUCTL at startup; CHAIN not-found indicator 99 never tested.

### BR-017: Dates Are Displayed as Day-Month-Year
The screen header date is the current system date (fetched with century by DAT508) edited as day/month/year. The teacher's join date is stored in the Teacher Master as year-month-day and converted to day-month-year for display on the confirmation screen.
Source: SLM302.RPG -- CALL DAT508 (SCDATE); CALL DAT507 (STJDAT YMD -> WTCJDT DMY).

### BR-018: Cmd02 Opens the Teacher Number Search Popup
On the entry screen, Cmd02 opens the shared teacher number search popup (STC501). If the user selects a teacher, the teacher number is loaded into the entry field and the screen re-displays; if nothing is selected, the entry screen is simply re-displayed. The popup may be re-opened repeatedly while Cmd02 is pressed.
Source: SLM302.RPG -- KB loop: CALL STC501 PARM QTCNUM; if QTCNUM is not 0, WTCNUM = QTCNUM; GOTO START.

## 9. User Stories

Full list from `SLM302-User-Stories.md` (embedded in full):

### US-001 | Controlled Access to the Module
As a **School Administrator**, I want to be able to open the Create Teacher LMS User Record module from my menu, so that I can register teachers in the LMS user library.

Acceptance Criteria:
- Given I open the module from my calling menu, then the entry screen opens and I can enter a teacher number.
- Given the module has no in-program authentication (no SGM580/GETUSR call in the staged entry point), then who can open it is controlled by the calling menu and by the IBM i object authority on the program and its files.
- Given I do not have authority to the program, then I cannot run it (enforced by the operating system, not by the application).

Business Rules Covered: BR-001 (no in-program authentication)

Note for Business Owners: Unlike the other modules in this batch, this module performs no user-level access check itself. If the calling menu does not restrict the option, anyone with program authority can create LMS user records.

### US-002 | Find and Identify the Teacher
As a **School Administrator**, I want to enter a teacher number directly or pick one from a search popup, and immediately see the teacher's name and email, so that I am sure I am creating the record for the right person.

Acceptance Criteria:
- Given I type a teacher number and press Enter or Accept: the system checks that the number is not zero, that the teacher exists in the Teacher Master, that the teacher has an active LMS email in the school LMS file, that the teacher has not quit, and that the teacher has an email address; on success the teacher's full name (pink) and email (green on the next screen) are resolved for display.
- Given I leave the number blank and press Enter: the system shows "Teacher number cannot be zero." and stays on the entry screen.
- Given I enter a number that is not in the Teacher Master: the system shows "Teacher number not valid." and stays on the entry screen.
- Given the teacher has no active (status 'A') entry in the school LMS file: the system shows "Teacher LMS email not found in school system." and I cannot proceed.
- Given the teacher has a quit date: the system shows "Teacher already quited." and I cannot proceed.
- Given the teacher's email address in the Teacher Master is blank: the system shows "Teacher does not have email address." and I cannot proceed.
- Given I do not know the teacher number: I can press Cmd02 to open the teacher number search popup, select a teacher, and the number is filled in for me; I can re-open the popup as many times as I like.

Business Rules Covered: BR-002 (number required), BR-003 (teacher must exist), BR-004 (email required), BR-005 (quit teachers blocked), BR-006 (active LMS email required), BR-018 (Cmd02 search popup)

### US-003 | Review the Teacher's LMS Details Before Creation
As a **School Administrator**, I want to see a confirmation screen with the teacher's number, full name, email, join date, SIS ID, and the LMS email that will be used, before anything is saved, so that I can verify everything is correct before the record is created.

Acceptance Criteria:
- Given all entry-screen validations pass and I press Cmd07 (Accept): the confirmation screen (SCRN2) opens showing, read-only, the teacher number, full name (yellow), teacher email (green), teacher join date (day-month-year), the SIS ID in the form SGP-T followed by the zero-padded 5-digit teacher number (pink), and the LMS email that will be stored (pink).
- Given I am on the confirmation screen and press Cmd01: I return to the entry screen and nothing is created.

Business Rules Covered: BR-010 (SIS ID format), BR-011 (name forms), BR-012 (LMS email source), BR-017 (join date display format)

### US-004 | Create the Teacher LMS User Record
As a **School Administrator**, I want to create the teacher's LMS User record with one key press after reviewing the details, so that the teacher is registered in the LMS user library and ready to be handed to the LMS.

Acceptance Criteria:
- Given I confirm the details and press Cmd07 (Accept) on the confirmation screen: the system writes a new LMS User record with user type 'Teacher', status 'ADD', the teacher number, the next sequence number, the teacher's first/last/full names, the SIS ID, the LMS email, and the creation time.
- Given the record is created: the creation date is set to the NEXT day (a known quirk of the current system) and no created-by user is recorded.
- Given the creation succeeds: I return to the entry screen and the message "Teacher LMS record created successfully." is displayed (on the red message line).
- Given the creation succeeds: the teacher number field is not cleared, so creating the next teacher requires entering a new number first.

Business Rules Covered: BR-009 (record contents and sequence), BR-010 (SIS ID), BR-011 (names), BR-012 (LMS email), BR-013 (success message), BR-014 (creation only)

### US-005 | Prevent Duplicate Teacher LMS User Records
As a **School Administrator**, I want to be stopped if the teacher already has an active LMS User record, or if the LMS email is already in use by another active record, so that the LMS user library never contains conflicting entries for the same teacher or the same email.

Acceptance Criteria:
- Given the teacher already has an LMS User record with status 'ADD' and a blank reset field: pressing Cmd07 on the confirmation screen shows "Teacher LMS user alreay created." and I stay on the confirmation screen; nothing is written.
- Given the teacher's LMS email already appears on an existing LMS User record with status 'ADD' and a blank reset field: pressing Cmd07 shows "LMS email already exist in LMS user record." and I stay on the confirmation screen; nothing is written.
- Given an existing record for the teacher has a reset value or a status other than 'ADD': creation is allowed and a new 'ADD' record is written.
- Given the same LMS email is used by a record that has been reset or is not in 'ADD' status: creation is allowed.

Business Rules Covered: BR-007 (one active ADD record per teacher), BR-008 (LMS email uniqueness)

Note for Business Owners: There is no way to undo or correct a record once created from this module (BR-014); the only guard against a wrong entry is to catch it before pressing Cmd07 on the confirmation screen.

## 9A. Embedded ERD (Business View)

Full content of `SLM302-ERD.md` (embedded in full, not summarised):

### 9A.1 Entity Overview

Four database files are accessed by the SLM302 module. The central entity is the **LMS User** record (SLCLUS) -- the library of user records handed to the Learning Management System. The Teacher Master and the school LMS file are the source data; the System Control file provides screen text.

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| LMS User | SLCLUS (logicals SLCLUSL1 by LMS email, SLCLUSL2 by user number + user type) | Sequence number (SLSSEQ) | Central -- one new record written per teacher; also searched for duplicates |
| Teacher Master | STCMST | Teacher Number | Source and validation -- name, email, join date, quit date |
| Teacher LMS Email (school LMS file) | STCMSL | Teacher Number (multiple entries per teacher) | Source of the active LMS email used on the new record |
| System Control | MENUCTL | (single control record) | Screen header text on SCRN1 and SCRN2 |

### 9A.2 ERD Diagram (Figure 4)

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    TEACHER_MASTER {
        numeric TeacherNumber PK
        string FirstName
        string LastName
        string OtherName
        string Email
        numeric JoinDate
        numeric QuitDate
        string CenterString
    }
    TEACHER_LMS_EMAIL {
        numeric TeacherNumber FK
        char LmsStatus
        string LmsEmail
    }
    LMS_USER {
        numeric SequenceNumber PK
        numeric UserNumber FK
        string UserType
        numeric CreatedDate
        numeric CreatedTime
        string GivenName
        string LastName2
        string Surname
        string SisId
        string LmsLogin
        string LmsEmail FK
        string CenterString2
        char Status
        char ResetFlag
        char TxnCode
    }
    SYSTEM_CONTROL {
        string SystemNameCentred
        string ScreenTitle
    }
    TEACHER_MASTER ||--o{ TEACHER_LMS_EMAIL : "has LMS email entries"
    TEACHER_MASTER ||--o| LMS_USER : "creates one ADD user"
    LMS_USER }o--o| TEACHER_LMS_EMAIL : "uses active LMS email"
```

Note: All relationships are application-enforced only; there are no
database-level foreign key constraints. The "one ADD user per teacher" rule is
enforced by the duplicate check at creation time (BR-007), and the "email not
already in use" rule by the second duplicate check (BR-008).

### 9A.3 Entity Definitions

#### 9A.3.1 LMS User (SLCLUS)

Purpose: The library of LMS user records. Each record represents one school user (teacher or staff) registered for the Learning Management System. SLM302 creates teacher records; the sibling module S580 (SLM303) creates staff records into the same file with user type 'Staff'. Source: physical file definition NOT staged; fields confirmed from SLM302.RPG usage and SLM302FM.DSPF.

| Field | Type | Business meaning |
|---|---|---|
| Sequence number (SLSSEQ) | Numeric 15,0 (PK) | Running number assigned at creation (last value + 1, computed at program start) |
| User number (SLSUSN) | Numeric 8,0 | The school user's number (the teacher number for this module) |
| User type (SLSUTY) | Character 20 | 'Teacher' for records created here (staff records carry their own type) |
| Created date (SLSCDT) | Numeric 8,0 | YYYYMMDD; set to the NEXT day, not the creation day |
| Created time (SLSCTI) | Numeric 6,0 | HHMMSS at creation |
| Given name (SLSFNM) | Character 12 | Teacher first name (STFNAM) |
| Last name (SLSLNM) | Character 16 | Teacher last name (STLNAM) |
| Surname (SLSSNM) | Character (length from staging: first + last + other) | Full name: first + last + other concatenated |
| SIS ID (SLSSID) | Character 30 | 'SGP-T' + zero-padded 5-digit teacher number |
| LMS login (SLSLOG) | Character 80 | Value Unable to determine from source code (see 9A.6) |
| LMS email (SLSEML) | Character 80 | The teacher's active LMS email from the school LMS file (STCMSL) |
| Center string (SLSVID) | Character (length of STCSTR) | Copy of the Teacher Master string field STCSTR; business meaning Unable to determine from source code |
| Status (SLSSTS) | Character 3 or more | 'ADD' for records created here |
| Reset flag (SLSRST) | Character | Blank on creation; a non-blank value means the record has been reset (by another, unstaged process) |
| Transaction code (SLSTXC) | Character | Blank on creation; purpose Unable to determine from source code |

Key design facts:
- Opened UF (update), externally described, keyed (K), with the A flag.
- Two keyed logical views are opened read-only: SLCLUSL1 keyed on the LMS email, SLCLUSL2 keyed on (user number, user type) -- both used for the duplicate checks.
- Only WRITER is used in this module (new records); no update or delete.
- No created-by user field exists on the record.

#### 9A.3.2 Teacher Master (STCMST)

Purpose: The master register of teachers. SLM302 chains it by the entered teacher number to (a) reject unknown numbers, (b) resolve the name, email, join date, and quit date, and (c) copy the name parts and center string into the new LMS User record. Source: physical file definition NOT staged; fields confirmed from SLM302.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Teacher number (STCNUM) | Numeric 5,0 (PK) | The teacher's school number; the entry key on SCRN1 |
| First name (STFNAM) | Character 12 | Given name |
| Last name (STLNAM) | Character 16 | Family name |
| Other name (STONAM) | Character 16 | Middle/other names |
| Email (STEMIL) | Character 80 | Teacher email address; must not be blank; displayed on SCRN2 (green) |
| Join date (STJDAT) | Numeric 8,0 | YYYYMMDD; converted to day-month-year for display on SCRN2 |
| Quit date (STQDAT) | Numeric 8,0 | Non-zero means the teacher has quit; blocks creation |
| Center string (STCSTR) | Character | Copied to SLSVID; business meaning Unable to determine from source code |

#### 9A.3.3 Teacher LMS Email -- school LMS file (STCMSL)

Purpose: Holds one or more LMS email entries per teacher (keyed by teacher number). SLM302 scans the teacher's entries from the first and takes the email of the first entry with status 'A' (active). This check and file were added by the 08/05/2026 change to the program. Source: physical file definition NOT staged; fields confirmed from SLM302.RPG usage.

| Field | Type | Business meaning |
|---|---|---|
| Teacher number | Numeric 5,0 (key) | Links the entry to the teacher |
| LMS status (SLTSTS) | Character 1 | 'A' = active; only active entries are usable |
| LMS email (SLTEML) | Character 80 | The LMS email of this entry; the first active one becomes the record's LMS email |

#### 9A.3.4 System Control (MENUCTL)

Purpose: Provides the system name and screen title text shown in the header and footer of SCRN1 and SCRN2. Read-only, opened and chained once at startup (the not-found indicator is set but not tested). Source library: BIBASSRC/CTLSRC (definition staged in _SUBPROGRAMS; fields confirmed from the DSPF references).

| Field | Type | Business meaning |
|---|---|---|
| System Name Centred (CTLCTR) | Character 40 | Centred version displayed in the SCRN1/SCRN2 header |
| Screen Title (CTLSCR) | Character 78 | Footer title line displayed on row 21 of both screens |

### 9A.4 Relationship Descriptions

All relationships in this module are **application-enforced only**. There are no database-level foreign key constraints on any of these files.

| ID | From (Business Name) | To (Business Name) | Physical Files | Type | Status | Description |
|---|---|---|---|---|---|---|
| R-001 | LMS User | Teacher Master | SLCLUS -> STCMST | One-to-one (per teacher, per ADD record) | Confirmed | The LMS User record's user number (SLSUSN) is the teacher number. SLM302 chains STCMST on the entry screen (ERR,2 on not found) and copies name parts, center string, join date, and email into the new record. |
| R-002 | Teacher LMS Email | Teacher Master | STCMSL -> STCMST | Many-to-one | Confirmed | Each school LMS file entry is keyed by teacher number; SLM302 does SETLL/READ STCMSL by the teacher number and takes the first active (SLTSTS = 'A') entry's email. |
| R-003 | LMS User | Teacher LMS Email | SLCLUS -> STCMSL | Many-to-one, validation | Confirmed | The new record's LMS email (SLSEML) is the active email from the school LMS file; the record is only created if such an entry exists (ERR,8 otherwise). |
| R-004 | LMS User | LMS User (email uniqueness) | SLCLUS via SLCLUSL1 | Self, uniqueness check | Confirmed | Before writing, SLM302 searches SLCLUSL1 by the LMS email; an existing record with status 'ADD' and blank reset blocks creation (ERR,7). |
| R-005 | LMS User | LMS User (teacher uniqueness) | SLCLUS via SLCLUSL2 | Self, uniqueness check | Confirmed | Before writing, SLM302 searches SLCLUSL2 by (teacher number, 'Teacher'); an existing record with status 'ADD' and blank reset blocks creation (ERR,6). |
| R-006 | (all screens) | System Control | (display) -> MENUCTL | Read-only | Confirmed | SCRN1 and SCRN2 display the centred system name (CTLCTR) and the screen title (CTLSCR), chained once at program start. |

### 9A.5 Key Design Notes

| Note | Detail |
|---|---|
| Creation-only module | Only WRITER is used on SLCLUS; no update, reset, or delete. Reset (SLSRST) and transaction code (SLSTXC) are always written blank by this program. |
| Sequence number at start | The next SLSSEQ is computed once at program start (last value + 1, or 1 if the file is empty) and is not re-checked at write time. |
| Creation date = next day | SLSCDT is set to the value computed by the NXTDAT subroutine (today + 1 day per its name and comment); the exact algorithm depends on unstaged shared utilities (DAT505, DATCHG, DATE02). |
| No created-by field | The record stores creation date and time only; no user identity is captured (QJOBN/QUSER are read into data structures but unused). |
| LMS login value ambiguous | The original SLSLOG = teacher master email assignment is commented out in the 08/05/2026 change; a replacement staged line assigns SLSLOG = active LMS email but its staging prefix is ambiguous. The exact stored value is Unable to determine from source code. |
| Duplicate checks consider reset | A previous record only blocks creation when its status is 'ADD' and its reset field is blank; reset or other-status records do not block. |
| Multiple email entries per teacher | STCMSL can hold several entries per teacher; only the first active one is used, in file order. |
| Record locking | SLCLUS opened for update with the A flag; duplicate searches run on the read-only logicals SLCLUSL1/SLCLUSL2. |
| Shared file with S580 | The staff-creation module (SLM303) writes the same SLCLUS file with a different user type; the sequence space is shared between teacher and staff records. |

### 9A.6 Known Gaps and Migration Notes

| Issue | Detail | Impact |
|---|---|---|
| SLCLUS / SLCLUSL1 / SLCLUSL2 definitions not staged | Field list derived from program usage; the physical key of SLCLUS, the exact logical key structures, and any additional fields are Unable to determine from source code. | Migration mapping of the central table is partial |
| STCMST definition not staged | Only the fields used by SLM302 are confirmed (number, names, email, join date, quit date, center string). | Cross-module mapping dependency |
| STCMSL definition not staged | Only the key, status, and email fields are confirmed. | Cross-module mapping dependency |
| Center string (STCSTR / SLSVID) meaning unknown | The field is copied from the Teacher Master to the LMS User record but its business meaning is Unable to determine from source code. | Migration must confirm the field's purpose |
| LMS login (SLSLOG) value ambiguous | See 9A.5. | Migration must confirm the value on the live system |
| Creation date offset | Records carry the next day's date. | Data cleansing rule needed for migration |
| No created-by audit | User identity is not recorded on the record. | Audit gap in production data |
| Shared date utilities not staged | DAT508, DAT505, DATCHG, DATE02 are not staged (only DAT507 is confirmed in CTLSRC). | The next-day algorithm cannot be fully verified |
| No FK constraints at database level | All relationships are application-enforced. | Migration and integration risk |

## 10. Validation Rules

| ID | Screen | Field or Condition | What is Checked | What Happens if it Fails |
|---|---|---|---|---|
| V-001 | SCRN1 | Teacher Number | Must not be zero | ERR,1 "Teacher number cannot be zero." |
| V-002 | SCRN1 | Teacher Number | Must exist in the Teacher Master (STCMST) | ERR,2 "Teacher number not valid." |
| V-003 | SCRN1 | Teacher Number | Must have an active (status 'A') entry in the school LMS file (STCMSL) | ERR,8 "Teacher LMS email not found in school system." |
| V-004 | SCRN1 | Quit date (STQDAT) | Must be zero (teacher not quit) | ERR,5 "Teacher already quited." |
| V-005 | SCRN1 | Teacher email (STEMIL) | Must not be blank | ERR,4 "Teacher does not have email address." |
| V-006 | SCRN2 | Teacher Number + type 'Teacher' | No existing LMS User record with status 'ADD' and blank reset (SLCLUSL2) | ERR,6 "Teacher LMS user alreay created." |
| V-007 | SCRN2 | LMS email | No existing LMS User record with status 'ADD' and blank reset using this email (SLCLUSL1) | ERR,7 "LMS email already exist in LMS user record." |

## 11. Business Objects

| Business object | Description |
|---|---|
| Teacher Candidate | The teacher identified on SCRN1 (number, resolved name, master email, active LMS email, join date, SIS ID) after the entry-screen validations |
| Creation Result | The outcome of Cmd07 on SCRN2: record written (success message on SCRN1) or blocked by a duplicate check (error on SCRN2) |
| Duplicate Check Result | The outcome of the two SLCLUS searches (by teacher + type, and by LMS email) before the write |
| LMS User Record | The persisted record: type 'Teacher', status 'ADD', sequence, next-day creation date, creation time, names, SIS ID, LMS email, center string |
| Search Selection | The teacher number returned by the STC501 popup on Cmd02 |

## 12. Database Analysis

### 12.1 SLCLUS (LMS User)
- Access: SETGT + READP at startup (last record, for the sequence number);
  WRITER of one new record on a successful creation (file opened UF E K DISK
  A). No update or delete.
- Definitions not staged: field names/types from RPG usage; physical key and
  any additional fields are Unable to determine from source code. Marked
  "Not found" in Appendix A.

### 12.2 SLCLUSL1 / SLCLUSL2 (LMS User logicals)
- SLCLUSL1: SETLL + READ by the LMS email (duplicate check V-007). Read-only.
- SLCLUSL2: SETLL + READ by (user number, user type 'Teacher') (duplicate
  check V-006). Read-only.
- Both rename the record to RSLCLUS so the same field names apply. Definitions
  not staged.

### 12.3 STCMST (Teacher Master)
- Access: CHAIN by teacher number (SCRN1 validation). Read-only.
- Definition not staged; only the used fields are confirmed (9A.3.2).

### 12.4 STCMSL (school LMS file)
- Access: SETLL + READ by teacher number, scanning to the first status 'A'
  entry. Read-only. Added to the program by the 08/05/2026 change (F-spec line
  prefixed 08056).
- Definition not staged.

### 12.5 MENUCTL (System Control)
- Access: OPEN, CHAIN (not-found indicator 99 set but not tested), CLOSE at
  startup. Read-only.

### 12.6 ERD Diagram
See Figure 4 in Section 9A.2 (same diagram as `diagrams/fig4_erd.jpg`).

## 13. Data Flow

```
Calling menu --> SLM302: (no parameters; no auth call)
MENUCTL --> SLM302: centred system name, control line text
DAT508 --> SLM302: system date with century (header)
SLCLUS --> SLM302: last record at startup (sequence number)
SCRN1 --> SLM302: Teacher Number (typed or via STC501)
STC501 --> SLM302: selected teacher number (Cmd02)
STCMST --> SLM302: name, email, join date, quit date (chain)
SST508 --> SLM302: combined display name
STCMSL --> SLM302: first active LMS email (SETLL/READ)
DAT507 --> SLM302: join date YMD to DMY for display
SCRN2 --> SLM302: Cmd07 create
SLCLUSL2 --> SLM302: duplicate search by (teacher, 'Teacher')
SLCLUSL1 --> SLM302: duplicate search by LMS email
SLM302 --> SLCLUS: WRITER new record (type Teacher, status ADD)
SLM302 --> SCRN1: success message (ERR,3) after creation
```

## 14. User Interface Analysis

### 14.1 SCRN1 -- entry screen (SLM302FM, record format: SCRN1)
- Header row 1: centred system name (CTLCTR); "Date:" + system date (DMY
  edited) at the right; "Time:" + TIME at row 2.
- Row 2: title '     Create Teacher LMS User Recor- d     ' (reverse video).
- Row 8: "Teacher Number.....:" + 5-digit numeric entry field (EDTCDE Z,
  underlined) and the resolved teacher name (40 characters, pink) at column 37.
- Row 20: message line (red/highlight, 60 characters).
- Row 21: control line text (CTLSCR).
- Row 22: "Cmd 01 = Return" (column 2), "Cmd 02 = Search Teacher#" (column 26),
  "Cmd 07 = Accept" (column 65).
- Function keys: F01 Return, F02 Search Teacher#, F07 Accept (validate and, if
  passed, open the confirmation screen). No scroll/roll keys are used by the
  program.

### 14.2 SCRN2 -- confirmation screen (SLM302FM, record format: SCRN2)
- Row 4: "Teacher Number...:" + 5-digit numeric display and full name (40
  characters, yellow).
- Row 6: "Teacher Join Date:" + date (DMY).
- Row 9: "Teacher SIS ID..." + 30-character field (pink).
- Row 12: "Teacher Email....:" + 80-character field (green).
- Row 15: "Teacher LMS Email:" + 80-character field (pink).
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
| SLM302 | Main program | this module's folder | Available |
| STC501 | Teacher number search popup (Cmd02) | not staged | Not found |
| SST508 | Full-name builder (first + last + other) | not staged | Not found |
| DAT508 | Current system date with century | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT507 | Date format conversion (YMD and DMY) | _SUBPROGRAMS | Available (CTLSRC) |
| DAT505 | Date add/convert (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATCHG | Date format change (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATE02 | Date add of 1 day (NXTDAT) | not staged | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |

No authentication program is called (no SGM580, no GETUSR, no CLP).

### 16.2 Display Files

| Display file | Record formats |
|---|---|
| SLM302FM | SCRN1 (teacher number entry + search), SCRN2 (confirmation + create) |

## 17. Error Handling

- 8 error/success messages are stored in the compile-time ERR table (10 slots
  declared; slots 9 and 10 empty; 60 characters each, max display line 10).
  All messages are quoted verbatim in the Business Rules Wiki section 12,
  including the original spelling "alreay" in ERR,6 and "quited" in ERR,5.
- Message 03 ("Teacher LMS record created successfully.") is a success message
  displayed on the same red message line as errors -- a cosmetic defect.
- All entry-screen failures (V-001 to V-005) set indicator 21, load the
  message, and re-display SCRN1; the record is never touched.
- Both duplicate-check failures (V-006, V-007) set indicator 12, load the
  message, and exit CRTLUS without writing; SCRN2 re-displays with the message.
- Not-found handling: MENUCTL chain (indicator 99 set, not tested -- header
  blank), STCMST (ERR,2), STCMSL (ERR,8 when no active entry).
- No other error recovery; unexpected file errors fall to default OPM
  behaviour.

## 18. Security

- Entry gate: none in-program. The staged entry point makes no auth call;
  access is enforced by the calling menu and IBM i object authority (BR-001).
- Record locking: SLCLUS opened for update with the A flag (BR-015). The
  duplicate searches run on the read-only logicals.
- Delete protection: there is no delete, update, or reset function in this
  module -- only creation (BR-014).
- Audit: the record carries creation date (next day) and creation time only; no
  created-by user (QJOBN/QUSER captured into data structures but unused).
- No sensitive data is displayed beyond the teacher's email addresses.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Calling menu - exact menu Unable to determine] --> P[SLM302]
    P --> D508[DAT508 current date]
    P --> D507[DAT507 date conversion]
    P --> D505[DAT505 date add/convert]
    P --> DCHG[DATCHG date format change]
    P --> D02[DATE02 date add 1 day]
    P --> P501[STC501 teacher search popup]
    P --> P508[SST508 name builder]
    P --> F1[SLCLUS chain/read/write]
    P --> F1L[SLCLUSL1 read by email]
    P --> F2L[SLCLUSL2 read by number and type]
    P --> F2[STCMST chain]
    P --> F3[STCMSL read]
    P --> F4[MENUCTL chain]
```

| Caller | Callee | Purpose |
|---|---|---|
| Calling menu (Unable to determine from source code) | SLM302 | Entry (no CLP staged) |
| SLM302 | DAT508 | Current system date with century |
| SLM302 | DAT507 | Date conversion (startup; join date; NXTDAT) |
| SLM302 | DAT505 | Date add/convert (NXTDAT, x2) |
| SLM302 | DATCHG | Date format change (NXTDAT, x2) |
| SLM302 | DATE02 | Date add of 1 day (NXTDAT) |
| SLM302 | STC501 | Teacher number search popup (Cmd02) |
| SLM302 | SST508 | Combined display name from the three name fields |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    P[SLM302.RPG] --> DSPF[SLM302FM display file]
    P --> F1[SLCLUS physical file]
    P --> F1L[SLCLUSL1 logical file by email]
    P --> F2L[SLCLUSL2 logical file by number and type]
    P --> F2[STCMST physical file]
    P --> F3[STCMSL physical file]
    P --> F4[MENUCTL physical file]
    P --> U1[DAT508 / DAT507 / DAT505 / DATCHG / DATE02 date utilities]
    P --> U2[STC501 search popup]
    P --> U3[SST508 name builder]
```

## 21. Logical Architecture

Classic OPM two-screen creation pattern without a CL wrapper: one
indicator-driven RPG program with an entry screen (teacher number + search
popup + sequential validation) and a read-only confirmation screen where the
actual write happens. All data comes from the Teacher Master and the school
LMS file; the two keyed logicals over the LMS User file provide the duplicate
guards; a shared date-utility chain computes the (next day) creation date.
There is no in-program authentication, no change log, no print function, and no
way to undo a creation. The module is the teacher-side half of the LMS user
creation pair -- S580 (SLM303) performs the same flow for staff records into
the same SLCLUS file.

## 22. Diagram Index

| Figure | Topic | Location in this doc |
|---|---|---|
| fig1 | Process flow | Section 5.2 |
| fig2 | Component dependency | Section 20 |
| fig3 | Call hierarchy | Section 19 |
| fig4 | ERD | Section 9A.2 |

## 23. Technical Observations

### 23.1 Code Complexity
Low-moderate. One 335-line OPM RPG with three subroutines (NXTDAT, CRTLUS,
INTDTA), an indicator-driven mainline with four main tags (START, SCR02, END,
ENDTCH), an 8-message compile-time error table, and five disk files plus the
display file. No loops beyond the two SETLL/READ duplicate scans and the
STCMSL active-email scan.

### 23.2 Notable Patterns
- No CLP and no in-program authentication -- the only module pair in this
  batch (with S580) without an SGM580/GETUSR gate in the staged entry point.
- The 08/05/2026 change ("Chk active LMS email exit then allow create") moved
  the email validation out of the creation routine and onto the entry screen,
  added the STCMSL active-email lookup, and replaced the master-email
  assignment with the school LMS email for the new record. Commented-out
  lines from the old logic remain in the staged source (the in-routine STCMST
  chain + email blank check, and the SLSLOG = STEMIL assignment).
- The staging prefix on the replacement SLSLOG = WLSEML line is ambiguous; the
  exact value written to SLSLOG is Unable to determine from source code.
- Creation date = next day (NXTDAT). NXTDAT chains five shared date utilities,
  four of which are not staged; the net +1-day effect is confirmed only by the
  subroutine name and comment.
- The sequence number is computed once at program start (last SLSSEQ + 1, or 1)
  and reused for every creation within the session; concurrent sessions can
  compute the same number.
- QJOBN and QUSER are captured into program data structures but never used --
  no created-by audit is possible from this program.
- Indicator 61 (which would hide "Cmd 07 = Accept" on SCRN1) is never set; the
  text is always displayed.
- The MENUCTL chain not-found indicator (99) is set but never tested -- a
  missing control record results in a blank header, not an error.
- The duplicate checks only treat a previous record as a conflict when its
  status is 'ADD' and its reset field is blank; reset or other-status records
  allow a new creation.
- ERR,3 (success) is displayed on the red error line; the message table has 10
  slots but only 8 carry text.
- The DSPF retains DDS change history from an earlier program (1991 VINCENT
  R03M00 generation), indicating the screen definition was copied from an
  older module and adapted.
- ROLLUP/ROLLDOWN are declared at the display file level but no scroll
  indicators are set by the program.

### 23.3 Missing Documentation
- No DDS definitions for SLCLUS, SLCLUSL1, SLCLUSL2, STCMST, or STCMSL in
  staging (all marked Not found); field lists are derived from program usage.
- No CLP staged, and no menu definition staged -- the calling menu and option
  are Unable to determine from source code.
- STC501 (search popup) and SST508 (name builder) are not staged; their
  internal behaviour cannot be confirmed.
- DAT508, DAT505, DATCHG, DATE02 are not staged (presumed CTLSRC shared date
  utilities, unconfirmed); the NXTDAT algorithm cannot be fully verified.
- The business meaning of the center string (STCSTR -> SLSVID) and of the
  transaction code (SLSTXC) is Unable to determine from source code.

### 23.4 Commented-out / removed code
- Lines 080526 (08/05/2026): the original in-creation check (CHAIN STCMST,
  block on blank STEMIL with ERR,4) is present as commented lines in CRTLUS.
- The original "MOVEL STEMIL SLSLOG" assignment is commented out; the
  commented legacy "MOVEL STEMIL SLSEML" line also remains.
- No other commented-out executable code (column 7 = '-') was found.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Purpose | Mark |
|---|---|---|
| SLCLUS | LMS User (primary write target; shared with S580) | Not found (definition not staged; usage confirmed in RPG) |
| SLCLUSL1 | LMS User logical by LMS email (duplicate check) | Not found (definition not staged) |
| SLCLUSL2 | LMS User logical by (user number, user type) (duplicate check) | Not found (definition not staged) |
| STCMST | Teacher Master (validation + source data) | Not found (definition not staged; usage confirmed in RPG) |
| STCMSL | School LMS file per teacher (active LMS email source) | Not found (definition not staged; usage confirmed in RPG) |
| MENUCTL | System Control (screen header) | Available (CTLSRC) |

### A.2 Programs

| Program | Purpose | Mark |
|---|---|---|
| SLM302 | Main program | Available |
| CLP | (none staged) | Not found (no CLP staged for this module) |
| STC501 | Teacher number search popup (Cmd02) | Not found |
| SST508 | Full-name builder | Not found |
| DAT508 | Current date with century | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DAT507 | Date conversion | Available (CTLSRC) |
| DAT505 | Date add/convert (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATCHG | Date format change (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |
| DATE02 | Date add of 1 day (NXTDAT) | Not found (shared date utility, presumed CTLSRC -- unconfirmed) |

### A.3 Display Files

| File | Mark |
|---|---|
| SLM302FM | Available |

### A.4 Printer Files
None in this module.

### A.5 Summary
- Staged and read: 2 files (RPG, DSPF); no CLP staged.
- Shared definitions used: MENUCTL.pf, DAT507.rpg in _SUBPROGRAMS.
- Not found: SLCLUS/SLCLUSL1/SLCLUSL2/STCMST/STCMSL definitions; STC501,
  SST508, DAT508, DAT505, DATCHG, DATE02; CLP; menu definition.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SLM302.RPG | 335 | 01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\SLM302.RPG |
| SLM302FM.DSPF | 105 | 01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\SLM302FM.DSPF |

Full text is in the staged source folder. No CLP exists in the staged folder.

## Appendix C: Prompt Version History

| Version | Date | Description |
|---|---|---|
| 2.0 | December 2026 | Business View v2, md-only generation for S579 from staged source |

## Appendix D: Program Call Matrix

### From SLM302.RPG
| Call target | Purpose | Where staged |
|---|---|---|
| DAT508 | Current system date with century (startup) | not staged |
| DAT507 | Date conversion (startup header; join date display; NXTDAT) | _SUBPROGRAMS |
| DAT505 | Date add/convert (NXTDAT, x2) | not staged |
| DATCHG | Date format change (NXTDAT, x2) | not staged |
| DATE02 | Date add of 1 day (NXTDAT) | not staged |
| STC501 | Teacher number search popup (Cmd02) | not staged |
| SST508 | Combined display name (first + last + other) | not staged |

### Summary Statistics
- Total external calls from SLM302: 7 distinct programs (DAT507 called x3 at
  run time, DAT505 x2, DATCHG x2, DATE02 x1, STC501 per Cmd02 press, SST508 per
  validated teacher).
- Database files opened: 5 (MENUCTL, STCMST, STCMSL, SLCLUSL1, SLCLUSL2) plus
  SLCLUS (update) and the SLM302FM workstation display file.

---
*End of SLM302 Complete Functional Specification -- Business View v2.0*
*Sources: 01_SOURCE_FILE\SLM302_Create_Teacher_LMS_User_Record\ (SLM302.RPG, SLM302FM.DSPF); no CLP staged; shared definitions in 01_SOURCE_FILE\_SUBPROGRAMS\*
*Business rules and user stories embedded in full from SLM302-Business-Rules-Wiki.md and SLM302-User-Stories.md; ERD embedded in full from SLM302-ERD.md*
