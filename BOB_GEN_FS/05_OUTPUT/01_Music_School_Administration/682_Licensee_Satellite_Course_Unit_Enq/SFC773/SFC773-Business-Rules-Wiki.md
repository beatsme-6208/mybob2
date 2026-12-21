# Licensee/Satellite Course Unit Enquiry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Metadata

| Field | Value |
|---|---|
| Module | Licensee/Satellite Course Unit Enquiry (S682) |
| Primary Program | SFC773 (OPM RPG) |
| Control Program | SFC773CL (CL) |
| Display File | SFC773FM (5250, subfile SCRN2) |
| Staged Source | 01_SOURCE_FILE/SFC773CL_LicenseeSatellite_Course_Unit_Enq (3 members) |
| Live Source Library | BIBASSRC (SCSRC) |
| Document Standard | Business View v2 |
| Basis | Reverse-engineered from staged source only |

---

## 1. System Overview

The Licensee/Satellite Course Unit Enquiry module (menu option S682) allows users
to browse the list of YMA course units assigned to licensee/satellite schools in
the Music School Administration System. The list is driven by the
Licensee/Satellite Course Unit mapping file (SFRCSU), which is ordered by
licensee ID and then course unit. For each row the screen also shows descriptive
data (unit description, course unit name, course code, course level, course
type) looked up from the course unit master, and a detail screen (SCRN4) can
show the full record including the franchise description and audit fields
(created by / date / time, last updated by / date / time).

Two helper search screens are launched from the list:

- Cmd 02 (F2) -- Franchise ID search: the Licensee/Satellite School Enquiry
  screen (SFC667).
- Cmd 03 (F3) -- YMA Course Unit search: the Course Unit Search screen
  (SGM551).

The screen is a 24-line 5250 display with a 14-row subfile page. Paging is
forward-only via the rollup key.

The program was created 12/02/2015 by Janice Tay (source header, Yamaha Req:
"Licensee/Satelite Course Unit Enquiry"). The source comments and screen text
spell "Satellite" as "Satelite"; that spelling is preserved where screen text
is quoted in this document set.

---

## 2. How to Access

| Aspect | Detail |
|---|---|
| Menu | Option S682 "Licensee/Satellite Course Unit Enquiry" |
| Entry program | SFC773CL (CL) |
| Parameters | &FID *DEC(3) default 999; &CRSE *CHAR(8) default blank. Both are passed unchanged to SFC773 |
| Authorization | NONE. The CLP makes no SGM580 call and no GETUSR call. The RPG performs no user authority test. Access is controlled by menu availability only |
| Job type | In-job interactive session. No SBMJOB, no MSGJOBQ |
| Startup mode | Because the menu always passes 999, the program always starts in full-list mode: search fields cleared, select mode off, complete mapping list displayed from the top |

Because the CLP hard-codes 999/blank, the parameter-driven "select mode"
described in BR-002 is never activated from this menu in the staged source.

---

## 3. User Stories (Summary)

The full story set with acceptance criteria is in SFC773-User-Stories.md.
Summary:

- US-01: Browse all licensee/satellite course unit assignments (14-row paged
  list, forward paging).
- US-02: See descriptive detail for a course unit directly in the list (unit
  description, course unit name, course code, level, type).
- US-03: Launch the Franchise ID search screen from the list (F2).
- US-04: Launch the YMA Course Unit search screen from the list (F3).
- US-05: View full detail of a mapping record (I selection) including
  franchise description and audit fields.
- US-06: (reserved) Mark a row X and return the selection to a calling program
  -- only available in parameter-driven select mode, which the menu never
  activates.
- US-07: Leave the enquiry screen at any time (F1).

---

## 4. Business Rules

### BR-001 Menu entry is always full-list mode
The menu option calls SFC773CL, which always passes 999 as the licensee ID and
a blank course unit. When the program detects 999 it clears the licensee and
course unit search fields, zeroes its internal copies of the parameters, and
turns select mode OFF (indicator 72). The list is then loaded from the first
record of the mapping file.

### BR-002 Parameter-driven select mode (reserved, not reachable from menu)
If the licensee ID parameter is anything other than 999, the program turns
select mode ON: the legend shows "X-Select Code", and a row marked X ends the
program with that row's licensee ID and course unit copied into the program
parameters (returned to the caller by reference, per OPM pass-by-reference
program call semantics). If the licensee ID parameter is non-zero, the search
fields are pre-filled with the parameter values and the list starts at that
position. No staged caller ever passes a non-999 value, so this mode is
dormant in the staged source.

### BR-003 List content
Each row of the list is one record of the Licensee/Satellite Course Unit
mapping (SFRCSU) and displays: a SEL flag (input, underlined), the licensee ID
(3 digits, zero-padded display, yellow), the course unit (8 characters), the
course unit description (30 characters, blue; looked up from the course unit
master, blank when not found), the course unit name (12 characters), the
course code (10 characters, yellow), the course level (2 digits, pink) and the
course type (1 character, green).

### BR-004 Page size is fixed at 14 rows
The rows-per-page count is hard-coded to 14 in the program, matching the
display file's 14-row subfile page definition (SFLPAG 0014 / SFLSIZ 0015).
Only 14 rows are loaded per page regardless of terminal size.

### BR-005 List start position
The list starts at the first record at or after the (licensee ID, course unit)
search position (SETLL semantics). An exact match starts at that record; a
non-matching position starts at the next-higher record. In full-list mode
(0/blank) the list starts at the first record of the file.

### BR-006 Enter does not re-search from the on-screen fields
The "Start at Licensee Id/Course Unit" fields accept input, but there is no
code path that re-runs the search using values typed directly into them.
Only the F2/F3 cancel branches (BR-007, BR-008) and the subfile-changed
branch (BR-011) re-run the search. Pressing Enter with the list unchanged
merely re-displays the list.

### BR-007 F2 launches the Franchise ID search
F2 opens the Licensee/Satellite School Enquiry screen (SFC667). The staged
call passes the constant 100 as the first parameter and the program's QFULID
field (30 digits, cleared to zero before the call) as the second parameter;
OPM program calls pass parameters by reference, so SFC667 can write back
through QFULID. After return:

- If QFULID comes back non-zero (a licensee was selected), SFC773 re-displays
  the list WITHOUT copying the value into the search field -- the staged code
  discards the selection.
- If QFULID comes back all zeros (cancel / no selection), SFC773 zeroes the
  Licensee search field and reloads the full list.

Additional PARM operand values on the staged call (literal STR# and 30) exceed
the two parameters declared in the staged SFC667 entry list; their runtime
role is Unable to determine from source code.

### BR-008 F3 launches the YMA Course Unit search
F3 opens the Course Unit Search screen (SGM551). The staged call passes the
literal 0 as the first parameter and the program's XGUNUM field (60
characters, never initialized anywhere in the staged source) as the second
parameter (pass by reference). Before the call the program blanks its own
XGUSNM field; after the call it tests XGUSNM:

- If XGUSNM is non-blank after the call, SFC773 re-displays the list without
  copying the value into the search field (selection discarded by the staged
  code).
- If XGUSNM is blank, SFC773 blanks the Course Unit search field and reloads
  the list.

Note: in the staged source the field bound positionally to SGM551's second
declared parameter is the caller's 60-character XGUNUM field, not XGUSNM, and
XGUSNM is never assigned after the call; whether a selected short name
actually returns into XGUSNM is Unable to determine from source code. The
user-visible outcome is the same under either reading: the list is
re-displayed and the (already empty in menu mode) search field is at most
cleared. The additional operand values (60, WFUMCU, 8) are not consumed by
the staged SGM551's two-parameter entry list; their runtime role is Unable to
determine from source code.

### BR-009 Forward paging only
The rollup key loads the next 14 records of the mapping file. There is no
provision for backward paging and no explicit "back to top" action; the only
way to restart the list is through the F2/F3 cancel branches, which in menu
mode (empty search fields) re-run the search from the first record.

### BR-010 X selection returns the row to the caller (select mode only)
In select mode (indicator 72 ON), when the user types X in the SEL field of a
row and presses Enter, the program copies that row's licensee ID and course
unit into the program parameters and ends, returning the selection to the
calling program. From menu S682 select mode is never ON, so this path is
unreachable from the menu (see also BR-011).

### BR-011 I selection shows the detail screen (unreachable as staged)
When the user types I in the SEL field of a row and presses Enter, the
intended behaviour is to display the detail screen (SCRN4), which shows:
licensee ID (yellow) and franchise description (from the Licensee/Satellite
Master, blank when not found); course unit and its description (pink); under
the red underlined "Licensee/Satelite Details:" heading the course unit name,
course code, course level and course type; and the audit block -- Created By
(ID, zero-decimal display plus resolved user name in blue) and Create
Date/Time (converted from 8-digit YMD storage to DMY), Last Updated By (ID
plus name) and Last Update Date/Time. F1 (Cmd 01 = Return) goes back to the
list.

Static-analysis caveat: the display file sets the subfile-changed indicator
(02) whenever any subfile field, including SEL, is edited, and the program
tests indicator 02 (re-search and subfile reload, which erases the typed SEL)
before it ever tests the SEL codes. As staged, a typed I is therefore wiped
by the reload before the detail screen can be shown. Live-system verification
is recommended (see Known Gaps).

### BR-012 Invalid selection codes are cleared silently
A SEL value that is neither I nor X is blanked and the row is updated with no
message or confirmation of any kind.

### BR-013 Empty results show an empty list
If the search position matches no mapping records, the list area is empty
(zero rows) and no message is displayed. The header and legend remain and
F2/F3/F1 continue to work.

### BR-014 Not-found lookups degrade to blank fields
In the list, a failed course unit master lookup (by unit short name) leaves
the unit description blank. On the detail screen, failed licensee master,
unit master or user master lookups leave the franchise description, unit
description or user name blank respectively. No message is issued in any of
these cases.

### BR-015 Date and time display
The header date is the system date obtained from DAT508 with century,
displayed as 8 digits in DD/MM/YYYY form (EDTWRD '  /  /    '). The header
time is the current time of day. Audit dates on the detail screen are
converted by DAT507 from YMD (8-digit numeric storage) to DMY before display;
audit times are displayed as stored.

### BR-016 No in-module authorization; in-job run
The CLP performs no authorization call (no SGM580, no GETUSR) and the RPG
performs no user test. The session runs in-job (no SBMJOB/MSGJOBQ) and is
interactive and read-only (no data file is updated or deleted; the only
UPDATE operations clear the on-screen SEL flag of subfile rows). MENUCTL is
opened, chained (unique) and closed at startup; its record supplies the
controller text shown on the screens. No MENUCTL field is read by code, so
no authority decision based on it is observable in the staged source.

---

## 5. Process Flow

### 5.1 Stages

1. Startup: SFC773CL calls SFC773 with 999/blank. The program detects the 999
   sentinel, clears the search fields, turns select mode OFF, fixes the page
   size to 14, opens/chains/closes MENUCTL, fetches the system date via
   DAT508, and runs the New Search subroutine.
2. New Search (NEWOPT): SETLL on SFRCSU by (WFULID, WFUMCU), counters reset,
   subfile cleared, first page loaded.
3. Load page (LDSFLE): up to 14 records read from SFRCSU; for each record the
   course unit description is joined from SGMCCUL1 by unit short name; the
   row is written to the subfile.
4. Main display loop: legend (SCRN3) written, list screen (SCRN1) displayed.
   F1 ends the program. F2/F3 open the helper search screens (see BR-007/
   BR-008). Indicator 02 re-runs New Search; indicator 03 loads the next
   page; with no records the loop simply re-displays.
5. Selection pass: with no subfile change, the subfile is scanned; SEL = X
   (select mode only) returns the row and ends; SEL = I opens the detail
   screen; any other non-blank SEL is cleared silently.
6. Detail screen (DSPDTL): clears the detail fields, chains SFCMST for the
   franchise description, chains SGMCCUL1 for the unit description, converts
   both audit dates via DAT507, chains SCHUSR twice to resolve the created-by
   and updated-by names, and displays SCRN4. F1 returns to the list.

### 5.2 Flow diagram

```mermaid
flowchart TD
    A[Menu S682 calls SFC773CL] --> B[SFC773CL calls SFC773 with 999 and blank]
    B --> C{Licensee Id parameter is 999?}
    C -->|yes| D[Clear search fields, select mode off]
    C -->|no| E[Select mode on, prefill search fields from parameters]
    D --> F[Get system date via DAT508]
    E --> F
    F --> G[New Search: SETLL mapping file by Licensee Id and Course Unit]
    G --> H[Load up to 14 rows, join unit description from course unit master]
    H --> I[Display list screen with legend]
    I --> J{User action}
    J -->|F1 End| K[Return to caller]
    J -->|F2 Franchise ID| L[Open SFC667 licensee search]
    L --> M{SFC667 returned a licensee Id?}
    M -->|yes| I
    M -->|no, cancel| N[Zero Licensee field, re-search from start]
    N --> G
    J -->|F3 Course Unit| O[Open SGM551 course unit search]
    O --> P{SGM551 returned a unit?}
    P -->|yes| I
    P -->|no, cancel| Q[Blank Course Unit field, re-search from start]
    Q --> G
    J -->|Rollup key| R[Load next 14 rows]
    R --> I
    J -->|Enter| S{Subfile changed since display?}
    S -->|yes| G
    S -->|no| T[Scan rows for SEL codes]
    T --> U{Any row SEL = X?}
    U -->|yes, select mode on| V[Copy row Id and unit into parameters, end program]
    U -->|no| W{Any row SEL = I?}
    W -->|yes| X[Show detail screen SCRN4, F1 returns to list]
    X --> I
    W -->|no| Y[Silently clear any invalid SEL codes]
    Y --> I
```

Note on the diagram: per BR-011, typing a SEL code sets the subfile-changed
indicator, so in the staged source the "Subfile changed? = yes" branch
(S to G) fires before the SEL scan whenever the user has typed anything into
the list. The SEL scan (T onward) therefore only executes with an unchanged
subfile, in which case every SEL field is blank.

---

## 6. Validation Rules

- SEL: 1-character input field with CHECK(ER). ER is a numeric check
  category and imposes no practical restriction on a one-character field;
  any character is accepted at the display level and validated by code
  (I or X; anything else cleared silently per BR-012).
- WFULID: 3-digit numeric field (displayed zero-padded to 4 digits). Numeric
  input only, enforced by the display subsystem.
- WFUMCU: 8-character field, any characters.
- The display file defines no E-format (error format) and no CHKDFLT, and no
  program code issues a message (no CHGVAR *MSG in the RPG, no MONMSG in the
  CLP). All not-found lookups degrade to blank fields (BR-014). MSGLOC(24) is
  declared on the file but never used by the code.
- The 5250 display subsystem enforces field types on all input.

---

## 7. Data Entities

| Business Entity | Physical / Logical File | Access in this module | Role |
|---|---|---|---|
| Licensee/Satellite Course Unit mapping | SFRCSU | SETLL + READ (keyed) | The list data: one row per licensee/satellite and course unit assignment, including course attributes and audit fields |
| Course Unit (description) | SGMCCUL1 (logical file on SGMCCU) | CHAIN by unit short name | Unit description for list rows and the detail screen |
| Licensee/Satellite Master | SFCMST | CHAIN by licensee ID | Franchise description on the detail screen |
| School User Master | SCHUSR | CHAIN by audit user ID | Resolves created-by / updated-by IDs to user names on the detail screen |
| Menu Control | MENUCTL | OPEN, CHAIN (unique), CLOSE | Supplies the controller text shown in the header and legend; no MENUCTL field is read by code |
| Screen | SFC773FM | CF E WORKSTN, subfile SCRN2 | The display file (not a data entity) |

Key notes:

- SFRCSU is positioned by the program's key list (WFULID, WFUMCU), i.e.
  licensee ID plus course unit. The record fields referenced by the program
  are SFULID, SFUMCU, SFUSCU, SFUSCS, SFUSLV, SFUSTY and the audit pair
  SFUCDT/SFUCTI/SFUCID and SFUUDT/SFUUTI/SFUUID.
- The staged SGMCCUL1 logical file definition keys SGMCCU by unit short name
  (SGUSNM); the program reads SGUDSC (unit description) from it.
- Staged copies of SCHUSR (04_School_Fee_Term_Table,
  05_Opening_Hours_Administration, SGM534) key SCHUSR on SCHNUM (5 digits)
  and do not show an SFCUSR field; the program chains with the audit user ID
  field. The exact production SCHUSR layout used by this chain is Unable to
  determine from source code.
- No staged DDS exists for SFCMST or SFRCSU: record layouts beyond the fields
  referenced in the staged RPG are Unable to determine from source code.

---

## 8. External Interfaces

| Interface | Type | Direction | Notes |
|---|---|---|---|
| Menu option S682 | CL menu | In | Calls SFC773CL |
| SFC667 Licensee/Satellite School Enquiry | OPM RPG (staged) | Out (F2) | See BR-007 for parameter notes |
| SGM551 Course Unit Search | OPM RPG (staged) | Out (F3) | See BR-008 for parameter notes |
| DAT508 | Shared utility (CTLSRC) | Out | Returns the system date with century into SCDATE |
| DAT507 | Shared utility (CTLSRC) | Out | Converts created / updated dates from YMD to DMY for display |

Availability: SFC667 staged (01_SOURCE_FILE/SFC667CL_LicensesSatellite_
School_Enquiry); SGM551 staged (01_SOURCE_FILE/SGM551_Course_Unit_Search);
DAT507, DAT508 and MENUCTL available in BIBASSRC/CTLSRC per project rule
10.5.

---

## 9. Security

- No authorization check in the CLP (no SGM580, no GETUSR) and no user
  authority test in the RPG. Most other modules in this system call SGM580;
  S682 does not.
- The module is read-only: no data file is updated or deleted (the only
  UPDATE operations clear the on-screen SEL flag of subfile rows).
- Access is controlled solely by the visibility of the menu option.
- The MENUCTL chain at startup (BR-016) fetches a control record for the
  session; no authority decision based on it is observable in the staged
  source.

---

## 10. Error Messages

None. The display file defines no E-format and no message text, and no
program code issues a message. The observable failure behaviours are:

- Not-found lookups (licensee master, unit master, user master) leave the
  corresponding display field blank.
- An empty search result shows an empty list area with no message (BR-013).
- Invalid SEL codes are cleared silently (BR-012).

---

## 11. Known Gaps

1. The staged SFC773.RPG has no D-spec section. Fields such as QFULID, STR#,
   XGUNUM, XGUSNM, SCRNSZ, SAVRRN and RRN exist only via inline definitions
   on C-spec lines or via the display file; the full D attributes of the
   helper fields are Unable to determine from source code.
2. F2/F3 parameter binding: see BR-007/BR-008. Extra PARM operand values on
   both calls exceed the two-parameter entry lists of the staged called
   programs; their runtime role is Unable to determine from source code, and
   for F3 it is additionally unresolvable from the staged source whether a
   selected unit short name actually returns into XGUSNM.
3. Detail screen reachability (BR-011): static analysis indicates the I/X
   selection pass is bypassed by the subfile-changed indicator; live-system
   verification is recommended before treating SCRN4 as dead code.
4. No staged DDS for SFCMST or SFRCSU: record layouts beyond the fields
   referenced in the staged RPG are Unable to determine from source code.
5. Staged SCHUSR copies do not show the exact production layout used by the
   audit-name chains.
6. The staged SGMCCUL1 confirms a logical file keyed on SGUSNM; the physical
   SGMCCU record fields are not staged.

---

## 12. Modernisation Notes

- The hard-coded page size (14) duplicates the DSPF SFLPAG value; consolidate
  to a single source.
- The selection-indicator conflict (BR-011) points to a design defect: the
  subfile-changed indicator (02) is also the "re-search" trigger, so typing
  any SEL code reloads the list. A fix would process the SEL codes before the
  02 branch or use separate indicators for search changes and selections.
- If F2/F3 selections are ever meant to filter the list, the returned values
  must be written into WFULID/WFUMCU and NEWOPT triggered; as staged, the
  returned values are discarded.
- Add an E-format or at least a message for empty search results and for
  invalid SEL input.
- Correct the "Satelite" spelling in screen text and comments.
- Provide backward paging (ROLLDOWN) or an explicit "back to top" action;
  currently the list can only be restarted via the F2/F3 cancel branches.
- Consider an authorization check consistent with the other SGM/SFC modules
  (most use SGM580); S682 currently performs none.

---

## 13. Modification History

| Date | Author | Description |
|---|---|---|
| 12/02/2015 | Janice Tay | Created. Source header: Yamaha Req "Licensee/Satelite Course Unit Enquiry" |
| - | - | No modification entries recorded in the staged source (change table is blank). No commented-out code (column 7 = '-') lines exist in any of the three staged members |

The DSPF carry-stamp lines show intermediate saves by TAYLH on 2015/02/12
(09:12:51 and 09:51:29, REL V7R1M0); these are compiler artifacts, not change
entries.
