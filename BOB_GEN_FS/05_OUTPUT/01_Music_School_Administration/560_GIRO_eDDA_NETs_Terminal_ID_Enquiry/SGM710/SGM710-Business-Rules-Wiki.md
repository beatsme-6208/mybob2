# SGM710 -- GIRO eDDA NETs Terminal ID Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S560 | Menu Name: GIRO eDDA NETs Terminal ID Enquiry | Program: SGM710
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| SGM710.RPG | 01_SOURCE_FILE\SGM710_GIRO_eDDA_NETs_Terminal_ID_Enquiry\ | Main program |
| SGM710FM.DSPF | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN3 overlay footer) |

**Note:** This module has NO controller CLP. The menu calls SGM710 directly; no
SGM580/GETUSR authentication call exists in the staged entry point. Access is enforced
by the calling menu and IBM i object authority.

---

## Purpose

SGM710 (SCH eDDA NETs Terminal ID Enquiry) is a read-only display that lists the
school NETs terminal ID records. The user optionally enters a starting terminal ID
(10 characters); the program pages forward through the school terminal master
(SCHTEM) showing each terminal's NETs ID, associated store number (resolved via the
POST terminal file POSTEM), store short name (from the school master TBLSTR), printer
identifier, created/updated dates, and user IDs. Records whose school program group
is 'SPM885' have their store fields blanked (no store resolution for that program
group). The module is display-only with no row selection.

---

## Business Rules

### BR-001: Module Starts Without a Controller or Authentication Gate

**Rule:** There is no CLP for this module. The menu calls SGM710 directly. The program
has no *ENTRY PLIST and performs no SGM580/GETUSR check of its own; access control is
menu-level plus IBM i object authority.

Source: SGM710.RPG (no CLP staged; no CALL to an auth program anywhere in the source).

### BR-002: Startup Seeds the Screen Date and the First Page

**Rule:** On startup the program chains MENUCTL for the screen header, closes it,
calls DATE10 for the screen date, and if the terminal ID search field (INCDE) is
blank, runs NEWOPT to load the first page from the beginning of the file.

Source: SGM710.RPG startup section (CHAIN MENUCTL, CLOSE, CALL DATE10, INCDE IFEQ
*BLANK -> NEWOPT).

### BR-003: Search by Starting NETs Terminal ID

**Rule:** The user may enter a starting NETs terminal ID (10 characters); blank means
start at the beginning of the file. The program positions the school terminal master
(SCHTEM) at that terminal ID using SETLL and pages forward only.

Source: SGM710.RPG NEWOPT subroutine (SETLL SCHTEM INCDE).

### BR-004: Store Resolution via POST Terminal File

**Rule:** For each terminal record, the program chains the POST terminal file (POSTEM)
on the NETs terminal ID (SCHTID). If found, the store number (POSSTR) is copied to
the display field. The store number is then used to chain the school master (TBLSTR)
for the store short name (YTSHRT). If POSTEM is not found, or if the school program
group check (BR-005) suppresses it, the store number and short name display as blank.

Source: SGM710.RPG LDSFLE subroutine (CHAIN POSTEM SCHTID; YTRNUM = POSSTR; CHAIN
TBLSTR YTRNUM; YTSHRT).

### BR-005: SPM885 Program Group Suppresses Store Resolution

**Rule:** If the terminal record's school program group field (SCHPPG) equals 'SPM885',
the store number (YTRNUM) and store short name (YTSHRT) are set to blank before any
POSTEM chain is attempted. This means terminals associated with program group SPM885
do not display a store reference.

Source: SGM710.RPG LDSFLE subroutine (SCHPPG IFEQ 'SPM885' -> CLEAR YTRNUM/YTSHRT).

### BR-006: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The created date (SCHCDT) and updated date (SCHUDT) are stored as numeric
YMD values. Each is converted to D-M-Y display form via DAT507 before writing the
subfile row.

Source: SGM710.RPG LDSFLE subroutine (CALL DAT507 SCHCDT YMD->DMY YCHCDT; CALL DAT507
SCHUDT YMD->DMY YCHUDT).

### BR-007: The Module Is Read-Only (Display Only)

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
There is no subfile row selection logic. Cmd01 (End) exits the module.

Source: SGM710.RPG (no WRITE/UPDATE/DELE; no SEL handler; KA -> END).

### BR-008: Subfile Size and Exit

**Rule:** The subfile is declared for 16 rows, 15 per page (SCRNSZ = 15). The SCRN3
footer shows "Roll Keys to Page", but the staged display file does NOT define a ROLLUP
keyword and the RPG has no 03 handler; loading a second page is not supported as
coded. A new terminal ID entry repositions and reloads the list. Cmd01 (End) exits
the module.

Source: SGM710FM.DSPF (SFLSIZ 0016 / SFLPAG 0015; no ROLLUP keyword; SCRN3 hint
"Roll Keys to Page"); SGM710.RPG (SCRNSZ = 15; no 03 handler; KA -> END).

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MENUCTL | Screen header text |
| SCHTEM | School terminal master (keyed by terminal ID) -- main list driver |
| POSTEM | POST terminal file (keyed by NETs terminal ID) -- store number lookup |
| TBLSTR | School master -- store short name lookup |

Programs called: DATE10 (Available, CTLSRC), DAT507 (Available, CTLSRC).

---

*End of SGM710 Business Rules Wiki.*
