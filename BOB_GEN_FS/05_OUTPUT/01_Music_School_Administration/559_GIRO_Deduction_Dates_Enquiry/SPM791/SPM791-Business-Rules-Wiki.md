# SPM791 -- GIRO Deduction Dates Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S559 | Menu Name: GIRO Deduction Dates Enquiry | Program: SPM791 (Controller: SPM791CL)
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| SPM791CL.clp | 01_SOURCE_FILE\SPM791_GIRO_Deduction_Dates_Enquiry\ | Controller (SGM580 auth, 20 lines) |
| SPM791.rpg | same folder | Main program (219 lines) |
| SPM791FM.dspf | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN3 overlay footer) |

**Auth pattern:** SPM791CL performs RTVUSRPRF, then calls SGM580 with
('SCH', &ASUSR, 1, &INNBR, &USRLVL, 'SPM791', &CANCOD, &STRNUM, &SPELVL). If
&CANCOD <> 'OK' the CLP exits without calling SPM791. This is the only module in the
S556-S560 batch with an SGM580 auth gate.

---

## Purpose

SPM791 (GIRO Deduction Dates Enquiry) is a read-only display that lists, for a given
year, all GIRO deduction schedule records with their submission date, scheduled
deduction date, actual submission date, and actual value date. The user enters a 4-digit
year; the program validates it (non-blank, valid date format, within the allowed year
range), then pages forward through the GIRO schedule header file (SPTGSH) showing up
to 13 records per page. For each record, the program looks up the actual submission and
value dates from the GIRO history file (SPTGOH) or the SPM GIRO file (SPMGOH via its
logical view SPMGOHL1) and resolves the created-by user name from the user profile.

---

## Business Rules

### BR-001: Controller Enforces School-Level Authority via SGM580

**Rule:** SPM791CL first retrieves the user profile (RTVUSRPRF), then calls SGM580
with program name 'SPM791', minimum level 1, and the caller's internal number. If the
cancellation code returned by SGM580 is not 'OK', the CLP ends without calling SPM791.
Only an authorised school user proceeds.

Source: SPM791CL.clp (RTVUSRPRF; CALL SGM580 PARM('SCH' &ASUSR 1 &INNBR &USRLVL
'SPM791' &CANCOD &STRNUM &SPELVL); IF &CANCOD *NE 'OK' GOTO END).

### BR-002: Startup Seeds the System Year as the Default

**Rule:** On startup the program chains MENUCTL for the header, calls DATE10 for the
screen date, converts it via DAT507 (DMY to YMD) into CURDTE, and extracts the first
4 characters (the year) as the default value in the YEAR field. The user then presses
Enter to search or overrides the year.

Source: SPM791.rpg startup section (CHAIN MENUCTL, CALL DATE10, CALL DAT507 SCDATE
DMY->YMD = CURDTE, YEAR = CURDTE(4A)).

### BR-003: Year Must Be Non-Blank

**Rule:** If the user leaves the year field at zero (all digits blank/zero), the
program displays error message 01 "Year must not be blanks !" and does not search.

Source: SPM791.rpg validation (YEAR IFEQ 0 -> ERR 1); SPM791.rpg table (01).

### BR-004: Year Must Be a Valid Date

**Rule:** The 4-digit year is combined with '0101' to form a YMD date (XYYMM). This is
converted to DMY (ZYYMM) via DAT507 and passed to SGM525 for format validation. If
SGM525 returns ERRFDT = 'Y' (invalid date), error message 02 "Year keyed in is
Invalid !" is displayed.

Source: SPM791.rpg validation (MOVEL YEAR+'0101' XYYMM; CALL DAT507 XYYMM YMD->DMY
ZYYMM; CALL SGM525 ZYYMM ERRFDT; ERRFDT IFEQ 'Y' -> ERR 2).

### BR-005: Year Must Be Within the Allowed Range

**Rule:** After the format check passes, the program calls DAT506 with the DMY date,
which performs a year-range check. If the year is out of range, DAT506 returns an
error text in the ERROR parameter, which is displayed in the screen's error line.

Source: SPM791.rpg validation (CALL DAT506 ZYYMM ERRFDT ERROR; ERROR IFNE *BLANK ->
display ERROR).

### BR-006: Records Are Listed by Year (Forward Page)

**Rule:** On a valid search, the program sets INCDEF to the 4-digit year (with 80
trailing spaces to form the full key), performs SETLL on SPTGSH, and reads forward
through the GIRO schedule header records for that year. Each page shows up to 13 rows
(SCRNSZ = 13); the ROLLUP key (Cmd03) loads the next page.

Source: SPM791.rpg NEWOPT (INCDEF = YEAR + 80 blanks; SETLL SPTGSH); LDSFLE (DO
SCRNSZ, READ SPTGSH 55, ROLLUP 03).

### BR-007: Dates Are Stored as YMD, Displayed as D-M-Y

**Rule:** The submission date (SGSBDT), scheduled deduction date (SGSVDT), and
created/updated date (SGRCDT) are stored as numeric YMD values. Each is converted to
D-M-Y display form via DAT507 before writing the subfile row.

Source: SPM791.rpg LDSFLE (CALL DAT507 SGSBDT YMD->DMY SUBDTE; SGSVDT -> VALDTE;
SGRCDT -> CREDTE).

### BR-008: Actual Dates Are Resolved from GIRO History or SPM GIRO File

**Rule:** For each schedule record, the program chains the GIRO history file (SPTGOH)
on the submission date (SGSBDT). If found, the actual submission date (SGHCDT) and
actual value date (SGHUDT) are displayed. If not found in SPTGOH, it chains the SPM
GIRO file (SPMGOH via logical view SPMGOHL1) on the same key. If found there, the
same two fields are used. If found in neither, the actual date fields display as zero
(blank). This two-file lookup was introduced by the 11/08/2006 change ("To fetch dates
from SPMGOH instead of SPTGOH").

Source: SPM791.rpg LDSFLE (CHAIN SPTGOH SGSBDT; ELSE CHAIN SPMGOHL1 SGSBDT; ELSE
ASDTE/AVDTE = 0).

### BR-009: Created-By Name Is Resolved from the User Profile

**Rule:** The created-by field (SGRCID) is used to chain the second-level user profile
file (MENUPRF L2 record via MENUPRL2). If found, the user's display name (MENPRF) is
shown; otherwise the field is blank.

Source: SPM791.rpg LDSFLE (CHAIN MENUPRL2 SGRCID; MENPRF -> CRENAM; ELSE CRENAM =
*BLANK).

### BR-010: The Module Is Read-Only (Display and Paging Only)

**Rule:** No database write operations occur. There is no subfile row selection logic
(no 'X' handler). The SCRN3 footer shows "Select with an 'X'" but this is a leftover
hint with no corresponding RPG handler. Cmd01 (Return) exits the module.

Source: SPM791.rpg (no WRITE/UPDATE/DELE; no SEL handler); SPM791FM.dspf SCRN3
("Select with an 'X'" text present but no 02 handler in RPG).

### BR-011: Paging and Exit

**Rule:** The subfile holds 14 rows, 13 per page (SCRNSZ = 13). The ROLLUP key (Cmd03)
loads the next page from the saved file position. Cmd01 (Return) exits the module.

Source: SPM791FM.dspf (SFLSIZ 0014 / SFLPAG 0013, N55 ROLLUP(03)); SPM791.rpg
(SCRNSZ = 13; KA -> END).

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MENUCTL | Screen header text |
| SPTGSH | GIRO schedule header (keyed by year + sequence) -- main list driver |
| SPTGOH | GIRO history -- actual submission/value date lookup (primary) |
| SPMGOH (via SPMGOHL1) | SPM GIRO file -- actual date lookup (secondary, 2006 change) |
| MENUPRF (L2 record via MENUPRL2) | User profile -- created-by name resolution |

Programs called: DATE10 (Available, CTLSRC), DAT507 (Available, CTLSRC), DAT506
(Available, CTLSRC), SGM525 (Available, staged in _SUBPROGRAMS), SGM580 (Available,
staged in _SUBPROGRAMS -- called by CLP only).

---

*End of SPM791 Business Rules Wiki.*
