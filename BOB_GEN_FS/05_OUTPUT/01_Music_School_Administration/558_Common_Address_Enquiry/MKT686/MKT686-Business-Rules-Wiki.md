# MKT686 -- Common Address Enquiry
## Business Rules Wiki

**Yamaha Music (Asia) -- Music School Administration System**
Module: S558 | Menu Name: Common Address Enquiry | Program: MKT686 (Controller: MKT686CL)
Built: December 2026 | Standard: Business View v2

**Source files analyzed:**

| File | Staged Path | Role |
|---|---|---|
| MKT686CL.CLP | 01_SOURCE_FILE\MKT686CL_Common_Address_Enquiry\ | Controller (16 lines; no auth call) |
| MKT686.RPG | same folder | Main program (406 lines) |
| MKT686FM.DSPF | same folder | Display file (SCRN1 search screen, SCRN2 result subfile, SCRN3 overlay footer, SCRN4 key-fields popup) |

**Note:** The controller CLP MKT686CL performs NO authentication call (no SGM580, no
GETUSR). It declares nine variables (all blank) and calls MKT686. No auth program call
exists anywhere in the staged entry point; access is enforced by the calling menu and
IBM i object authority.

---

## Purpose

MKT686 ("Common Address Search") is a read-only address picker that searches the
6-digit SingPost address database (MKT6DF, exposed through four keyed views). It lists
matching addresses (street name, postal code, building name, block/house number,
floor/unit) in a subfile; selecting a row with 'X' returns the postal code and the
address components to the calling program. The program supports four search keys
(postal code, street name, block/house number, building name) with a key toggle and a
key-fields popup, but in the staged source the toggle and popup commands are commented
out, so only the postal code key is operable. Caller-supplied floor/unit and postal
code parameters further filter the list.

---

## Business Rules

### BR-001: Controller Has No Authentication Gate and Passes Nine Blanks

**Rule:** MKT686CL declares &POSCDE (char 6), &ADD1/&ADD2/&ADD3 (char 40 each),
&CMDKEY (char 2), &A1 (char 30), &A2 (char 30), &A3 (char 29), and &FLAG (char 1) --
all without initial values (blank) -- and calls MKT686 with them. No RTVUSRPRF, SGM580,
or GETUSR occurs; access control is menu-level plus IBM i object authority.

Source: MKT686CL.CLP (lines 4-14); MKT686.RPG *ENTRY PLIST (9 parameters).

### BR-002: Four Search Keys Are Defined; Postal Code Is the Only Operable One

**Rule:** The enquiry defines four search keys: 01 postal code, 02 street name, 03
block/house number, 04 building name. A TOGGLE subroutine cycles the active key
(1-4, wrapping) and a KEYS subroutine presents them as an 'X'-selectable popup
(SCRN4). In the staged source the command handlers for Cmd04 (key-fields popup), Cmd05
(toggle), and the change key (02) are all commented out (column 7 '-'), so the active
key is set once at startup to postal code (TOGGLE runs once, TOG = 1) and cannot be
changed from the screen.

Source: MKT686.RPG startup (EXSR TOGGLE), NEWOPT (SETLL per active key), commented
blocks at lines 152-168; MKT686.RPG end-of-file comment listing keys 01-04.

### BR-003: Caller Floor/Unit Parameter Filters the List

**Rule:** The caller's A2 parameter (format "nn#ff-uuu": number, '#', floor, '-',
unit) is parsed at startup into a floor part and a unit part. When a floor part is
present, records are skipped unless the file's floor field matches that part and the
file postal code equals the passed postal code; when only a unit part is present, the
same applies to the unit field. As coded, a record is also skipped when its postal
code EQUALS the passed-in postal code (the 26/07/2019 change "stop go to next if
postal code <> pass in postal code" -- the coded comparison is the inverse of the note;
flagged as a source quirk in Technical Observations).

Source: MKT686.RPG startup A2 parsing (lines 98-128) and LDSFLE skip conditions
(including 26079C lines: MKTFLR ANDNE *BLANK, MKTPCD ANDEQ POSTAL).

### BR-004: Address Components Are Displayed Pre-Assembled

**Rule:** Each row shows the street name, the postal code, the building name, the
block/house number, and a composed floor/unit string: '#floor' when the file has a
floor, plus '-unit' when it also has a unit; otherwise just the unit field. The
building name column shows the file's building-name field; the block/house column
shows the file's block field.

Source: MKT686.RPG LDSFLE display composition (lines 271-288); MKT686FM.DSPF SCRN2.

### BR-005: Selection Returns the Address to the Caller

**Rule:** When a row is selected with 'X', the program returns: the row's postal code
into the POSTAL parameter, ADD1 = block/house number concatenated with the street
name, ADD2 = the composed floor/unit string, ADD3 = the building name, and CMDKEY =
'KG'. Any other non-blank selection is cleared without returning. Cmd01 (Return) sets
CMDKEY = 'KA' and ends the program.

Source: MKT686.RPG selection handling (XSEL IFEQ 'X' block; KA block).

### BR-006: Caller Flag Controls the Postal-Code Display Line

**Rule:** If the caller's FLAG parameter is blank (as on the menu path), indicator 14
is set and the "Enquiry On Postal Code" display field is suppressed. If the caller
passes a non-blank flag, the passed postal code is shown in that field instead.

Source: MKT686.RPG startup (FLAG IFEQ *BLANK -> SETON 14; else MOVEL POSTAL PC);
MKT686FM.DSPF (PC field, *IN14 DSPATR(ND)).

### BR-007: The Module Is Read-Only

**Rule:** No database write operations occur. All file accesses are chain/SETLL/READ.
The only subfile update is the clear of the on-screen selection flag.

Source: MKT686.RPG (no WRITE/UPDATE/DELE to any input file).

### BR-008: Paging and Exit

**Rule:** The subfile holds 13 rows, 12 per page; the ROLLUP key (Cmd03) loads the next
page from the saved file position. Cmd01 (Return) ends the program.

Source: MKT686FM.DSPF (SFLSIZ 0013 / SFLPAG 0012, N55 ROLLUP(03)); MKT686.RPG
(SCRNSZ = 12; KA -> END).

### BR-009: Legacy Building-Status View Is Removed

**Rule:** A fifth file view (RMKTSTT, renamed LOGL1) is present in the file
specifications but commented out (column 7 '*'); no active code references it.

Source: MKT686.RPG F-specs (line 35 `F* RMKTSTT KRENAMELOGL1`).

---

## Data Files Touched (all read-only)

| File | Role |
|---|---|
| MKT6DF (+ logical views MKT6DFL1/L2/L3, all renaming RKT6DF) | SingPost 6-digit address master; postal-code key view, block/house key view, street-name key view, building-name key view |
| MENUCTL | Screen header text |

Programs called: DATE10 (Available, CTLSRC). No other program calls in the active
code.

---

*End of MKT686 Business Rules Wiki.*
