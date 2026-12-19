# SGM669 -- School Operation Hours Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S556 | Menu Name: School Operation Hours Enquiry | Program: SGM669
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| SGM669.RPG | 01_SOURCE_FILE\SGM669_School_Operation_Hours_Enquiry\ | Main program (183 lines) |
| SGM669FM.DSPF | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN3 overlay footer) |

**Note:** This module has NO controller CLP. The menu calls SGM669 directly; no
SGM580/GETUSR authentication call exists in the staged entry point. Access is enforced
by the calling menu and IBM i object authority.

---

## Purpose

SGM669 is a read-only enquiry that lists the operation hours schedules maintained per
school. The user optionally enters a starting school number and the program pages
forward through the school operation hours master (SGMOPN) in school-number order,
showing the school name, opening code, closing code, effective date, and end date for
each schedule. Schedules that have already ended (end date set and before the system
date) are skipped. Selecting a row with 'O' opens the opening hours details
(SGM548); selecting with 'C' opens the closing hours details (SGM550).

---

## Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SGM669 directly. The program
has no *ENTRY PLIST and performs no SGM580/GETUSR check of its own; access control is
menu-level plus IBM i object authority.

Source: SGM669.RPG (no CLP staged; no CALL to an auth program anywhere in the source).

### BR-002: Startup Seeds the Date and the First Page

**Rule:** On startup the program: (1) chains MENUCTL for the screen header; (2) calls
DATE10 to get the screen system date; (3) converts it to year-month-day form via DAT507
(WSYSD) so it can be compared with schedule end dates; (4) loads the first page of the
operation hours master with the search school left at zero (whole file).

Source: SGM669.RPG startup section (OPEN/CHAIN MENUCTL, CALL DATE10, CALL DAT507,
EXSR NEWOPT).

### BR-003: Search by Starting School Number

**Rule:** The user may enter a starting school number ("Start at School:"); zero means
start at the beginning of the file. The program positions the operation hours master
(SGMOPN) at that school number and pages forward only. The company name for the entered
school is looked up in the school master (TBLSTR) and shown in pink above the list; each
result row's school name is looked up the same way (chain TBLSTR on the row's school
number, blank if not found).

Source: SGM669.RPG NEWOPT subroutine (CHAIN TBLSTR, SETLL SGMOPN WTRNUM); SGM669FM.DSPF
SCRN1/SCRN2 field definitions.

### BR-004: Ended Schedules Are Hidden

**Rule:** A schedule record that has a non-zero end date earlier than the system date
is skipped from the listing. Only schedules that are still open-ended or still active
appear.

Source: SGM669.RPG LDSFLE subroutine ("If operation hours master already ended" block:
STRNDT IFNE 0 ANDLT WSYSD -> skip).

### BR-005: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The effective date and end date are stored as numeric year-month-day values;
the program converts each to day-month-year display form via DAT507 before writing the
subfile row. A zero end date displays as blank (not converted).

Source: SGM669.RPG LDSFLE (CALL DAT507 STREDT/STRNDT YMD->DMY into VTREDT/VTRNDT).

### BR-006: Row Selection 'O' Opens Opening Hours Details (SGM548)

**Rule:** When a row is selected with 'O', the program calls the opening hours details
subfile program SGM548 with the row's opening code, a blank day, a zero start time, and
an 'I' flag. After the popup returns, the selection flag is cleared and the subfile is
updated. SGM548 is staged (SGM534 folder); its screens are documented under the
Opening Hours Administration module.

Source: SGM669.RPG selection handling (SEL IFEQ 'O' -> CALL SGM548);
01_SOURCE_FILE\SGM534_Opening_Hours_Administration\SGM548.rpg.

### BR-007: Row Selection 'C' Opens Closing Hours Details (SGM550)

**Rule:** When a row is selected with 'C', the program calls the closing hours details
subfile program SGM550 with the row's closing code, a zero sequence, a zero start
value, and an 'I' flag. The selection flag is cleared on return. SGM550's RPG is NOT
staged (only its display file exists in _SUBPROGRAMS); the popup's behaviour is
Unable to determine from source code.

Source: SGM669.RPG selection handling (SEL IFEQ 'C' -> CALL SGM550);
01_SOURCE_FILE\_SUBPROGRAMS\SGM550FM.dspf (RPG absent).

### BR-008: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
The only subfile UPDATE is the clear of the on-screen selection flag.

Source: SGM669.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-009: Paging and Exit

**Rule:** The subfile is declared for 15 rows (14 per page). The page loader (LDSFLE)
has no page-size loop: it writes every remaining record after the search position
sequentially, so for a long list only the first 15 rows are retained in the subfile.
The footer shows a "Roll Keys to Page" hint, but the staged display file defines no
ROLLUP keyword and the RPG has no corresponding key handler; loading a second page is
therefore not supported as coded. A new school number entry (or the change key)
repositions and reloads the list. Cmd01 (End) exits the module.

Source: SGM669FM.DSPF (SFLSIZ 0015 / SFLPAG 0014; SCRN3 hint text); SGM669.RPG (LDSFLE
has no DO SCRNSZ loop; no 03 handler; KA -> END).

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MENUCTL | Screen header text |
| TBLSTR | School master -- name lookup for search field and each row |
| SGMOPN | School operation hours master (key: school number); schedule list driver |

Programs called: DATE10 (Available, CTLSRC), DAT507 (Available, CTLSRC), SGM548
(Available -- staged in SGM534_Opening_Hours_Administration), SGM550 (Not found -- RPG
not staged; display file only).

---

*End of SGM669 Business Rules Wiki.*
