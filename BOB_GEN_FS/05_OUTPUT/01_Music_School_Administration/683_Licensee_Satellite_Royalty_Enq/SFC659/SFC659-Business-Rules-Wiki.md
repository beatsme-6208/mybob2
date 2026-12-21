# Licensee/Satellite Royalty % Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S683 | Primary Program: SFC659 | Controller: SFC659CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Licensee/
Satellite Royalty % Enq** module (menu S683; menu text "Licensee/Satellite
Royalty % Enq"). The module is a subfile enquiry screen: the user enters a
3-digit franchise (licensee/satellite) ID, and the screen lists, for that
outlet, one row per course unit carrying the royalty receive percentage and
the row's creation/update audit fields. A course unit can be located through
a course-unit search (F3). The screen re-runs the search (F2), pages the
results (F5) and returns (F1, "Cmd 01 = Return").

The module is completely read-only and fully synchronous: it never writes a
database record and it never submits a batch job.

**Notable in-program pattern (stated up front because the functional
specification repeats it):** the controller `SFC659CL` makes **no
authorization call** -- no `SGM580`, no `GETUSR`, nothing. Access is enforced
by the calling menu and IBM i object authority. The controller also performs
no batch submission (no `SBMJOB`, no `MSGJOBQ`): all work runs in the calling
job.

The content is derived strictly from the staged source:

- `SFC659CL.CLP` (controller, 16 lines)
- `SFC659.RPG` (enquiry program, 264 lines)
- `SFC659FM.DSPF` (display file, 110 lines, 3 record formats: SCRN1, SCRN2,
  SCRN3)

Where behaviour could not be traced from source, this document states:
"Unable to determine from source code."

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
13. Modification History

## 1. System Overview

Licensee and Satellite outlets are franchise music schools operated under
Yamaha. Each course unit that an outlet runs carries a **royalty receive
percentage** -- the percentage relevant to the franchise royalty settlement
for that unit (the program's description line, SFC659.RPG line 10; the
header title line 6 still reads "COURSE FEE MAINTENANCE" -- see Known Gaps
7; the on-screen title reads "Royalty Course Percentage Receive- Srch"). This module lets a user look those percentages up:
enter the 3-digit franchise ID, and the screen lists the outlet's course units
with, per row: the course unit code, the royalty receive percentage (2
decimal places), the royalty period start and end dates, the creating user
and creation date, and the updating user and update date.

Screen behaviour, in plain terms:

- Enter the Franchise ID (and optionally a Start-at-Course-Unit) and press
  F2: the subfile loads up to 13 rows from that (franchise, unit) position.
  The first screen is already pre-loaded: the start-up search runs with a
  zero franchise and a blank unit, so up to 13 rows from the beginning of
  the data file are shown before any input (BR-16).
- F3 (screen legend "Cmd 03 = Search Course Unit") opens a course-unit
  search; the unit the search returns replaces the Start-at-Course-Unit field
  and the subfile is re-run. Cancelling the search changes nothing.
- F5 (green legend "Roll Keys to Page") is the next-page key; F2 re-runs the
  search from the first row (section 4, BR-07/BR-08).
- F1 (screen legend "Cmd 01 = Return") leaves the screen at once.
- F9 is enabled on the screen but has no programmed behaviour: it re-displays
  the panel after validation (BR-11).

The franchise ID is validated against the licensee/satellite master and its
name is echoed on screen; a typed course unit is validated against the course
unit master and its number and description are echoed. Every validation
failure puts a message on the red message line and highlights the offending
field (section 6).

Function keys: F1, F2, F3 and F5 carry programmed behaviour; F9 is
unprogrammed; F7 is not a function key on this screen (it is not declared on
the control format -- SFC659FM.DSPF lines 39-49).

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S683**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC659CL`, which declares four variables and calls
the program:

```
CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)
```

(SFC659CL.CLP line 14). `&FID` is declared with `VALUE(999)` and is never
changed by the controller (lines 8 and 14), so the standard entry path always
starts the program with franchise ID 999. `&CRSU` (8-char course unit),
`&STRD` (8-digit date) and `&CMDKEY` (2-char command key) enter blank/zero.
The program's parameter fields are also its screen fields (OPM parameter/
field sharing), so after the program ends the variables would hold the
last-entered values -- but the controller performs no action with them before
`ENDPGM` (line 16); the selection outcome is therefore not propagated to the
menu (BR-09).

**Authorization call: none.** The staged CLP contains no `RTVUSRPRF`, no
`SGM580`, no `GETUSR` and no other gate (SFC659CL.CLP lines 1-16 in full).
Access is enforced by the calling menu and by IBM i object authority. This
deviates from the family pattern: the sibling controllers SFC753CL (S678),
SFC746CL (S681) and SFC773CL (S682) all gate entry through `SGM580` with user
group 'SCH'. See section 9 and Known Gaps 2.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to see the royalty
  receive percentages of the course units of one licensee/satellite outlet
  (a 13-row window from the start position, BR-16).
- **US-02** As a user, I want the row's royalty period and audit fields
  (start/end dates, creating and updating user and date) alongside the
  percentage.
- **US-03** As a user, I want precise, field-pointing errors for a blank or
  unknown franchise ID and for an unknown course unit.
- **US-04** As a user, I want to locate a course unit through the course-unit
  search (F3) instead of typing its code.
- **US-05** As a user, I want to re-run the search (F2), page the results
  (F5) and leave (F1) without side effects.
- **US-06** As a security administrator, access to this screen must be
  controlled -- note that this module carries no in-program authorization
  gate (section 9).

## 4. Business Rules

### BR-01 -- Entry is a thin controller with no authorization and no batch
`SFC659CL` declares four variables (`&FID` 3-digit initial 999, `&CRSU` 8
chars, `&STRD` 8 digits, `&CMDKEY` 2 chars) and does exactly one thing:
`CALL PGM(SFC659) PARM(&FID &CRSU &STRD &CMDKEY)` (SFC659CL.CLP lines 7-16).
There is no authorization call of any kind (no SGM580, no GETUSR, no
RTVUSRPRF), no `SBMJOB`, no job-queue reference, no `MSGJOBQ` and no print
override. The whole run is synchronous in the calling job.

### BR-02 -- The standard entry always starts with the default franchise 999
The CLP passes `&FID` with its declared value 999 and never changes it, so
the program's startup branch `FID IFEQ 999` (SFC659.RPG lines 41-48, change
mark 14077C) always executes on the menu path: the franchise ID is cleared to
0, the name field is blanked, and an internal "selection not offered" flag
(indicator 12) is set ON for the whole session. Consequences: the user must
type the franchise ID (a zero ID is refused per BR-04), and the on-screen
hint "Select with an 'X'" (shown only when the flag is OFF, SFC659FM.DSPF
line 104) stays hidden (BR-09/BR-14). This branch is the 14/07/2017 change
"Allow FID to be changed": before it, the default 999 could not be typed
over; with it, the field is a normal input (DSPF change marks 14077A on the
FID error highlighting, SFC659FM.DSPF lines 91-92).

### BR-03 -- The subfile lists the franchise's course units from the entered course unit
After a valid franchise ID, pressing F2 (or a found F3) runs the search: the
program positions the licensee course unit file `SFCCSU` with a two-part
external key -- franchise ID then course unit, set once at start-up by
`RTRCDE KLIST KFLD FID KFLD CUNIT` (SFC659.RPG lines 50-52) -- so `SETLL`
places the file at the first row at or after the (franchise, unit) position
(line 191), and up to 13 rows (screen page size 13, SFC659.RPG lines 38 and
205) are then loaded into the subfile (SFC659.RPG lines 185-256). Each row shows: selection mark (X column), course unit code
(SFCCUN), royalty period start date (SFCUSD, converted from the stored 8-digit
YMD value to a display date by `DAT507`), royalty period end date (SFCUED,
same conversion), royalty receive percentage (SFRYRP, 5-digit 2-decimal),
creation user (SFCCID), creation date (SFCCDT, same conversion), update user
(SFCUID) and update date (SFCUDT, same conversion) (SFC659.RPG lines 213-240;
SFC659FM.DSPF lines 14-32). The rows are read in file-key order by
`FID READE SFCCSU` (SFC659.RPG lines 211 and 248, change marks 01026C; the
old unkeyed `READ SFCCSU` survives as a comment on lines 209 and 249). The
01/02/2016 change "Amend program logic" introduced this keying and is what
makes the Start-at-Course-Unit field a start position. Consequences
(provable from code; the file data itself is unstaged): with a blank unit
the window starts at the franchise's first row; with a unit it starts at
that row (the field is a start position, not a filter -- BR-05); and
nothing in the load routine re-tests a row against the franchise ID, so a
batch ends only when the subfile is full (13 rows) or the file is
exhausted (indicator 55) -- the window can carry into the next
franchise's rows if fewer than 13 rows remain from the start point
(Known Gaps 9).

### BR-04 -- The franchise ID is mandatory and must exist
A zero (blank) franchise ID gives the message "Franchise/Licensee cannot be
blank." with the ID field highlighted (reverse image + cursor) and the screen
re-displayed (SFC659.RPG lines 79-84). An ID that is not in the
licensee/satellite master `SFCMST` (chained at lines 85-86) gives
"Franchise/Licensee does not exist,pls check." (spacing verbatim) with the
name field blanked and the ID highlighted (lines 87-92). On a hit the 40-
character outlet name `SFFRDS` is echoed next to the ID on the next screen
refresh (SFC659FM.DSPF line 94). The report is per single franchise -- there
is no all-franchises mode and no ID range.

### BR-05 -- A typed course unit is validated but does not filter the listing
If the Start-at-Course-Unit field is not blank, it is chained in the course
unit master `SGMCCUL1` (SFC659.RPG lines 96-97). On a hit the unit number
(SGUNUM) and description (SGUDSC) are echoed under the subfile header (DSPF
lines 85-86); a miss gives "Course Unit Code not found." with the unit field
highlighted (lines 98-106). The entered unit is also the prefill value for
the F3 search popup (BR-06). Note: the unit is a start position, not a filter -- the subfile is read
on the (franchise, unit) external key (BR-03), so the listing begins at the
entered unit and continues in file order rather than matching only that
unit.

### BR-06 -- F3 (Cmd 03 = Search Course Unit) is a course-unit lookup
On F3 the program calls the family course-unit search `SGM551`, preloading
the current Start-at-Course-Unit value as the search key (SFC659.RPG lines
114-125; the identical call idiom occurs in 20+ sibling programs, e.g.
CPD515, SGM513, SGM578, SGM600). If the user cancels the search, the program
returns to the panel with nothing changed; if a unit is found, its 8-character
code replaces the unit field, its number is copied into the echoed unit
number, and the subfile search is re-run from the new (franchise, unit)
position (lines 120-124).
`SGM551` itself is not staged: its own screen layout and selection logic are
"Unable to determine from source code."

### BR-07 -- F2 re-runs the search from the first row
The change key (F2, declared `CHANGE(02)`, SFC659FM.DSPF line 41) triggers
the NEWOPT routine: refresh the echoed unit number/description, reposition
the file at the current (franchise, unit) key, clear the subfile and load
the first page (SFC659.RPG lines 132-135 and 183-198). This is the key that applies a
changed franchise ID or course unit.

### BR-08 -- F5 is the next-page key (legend "Roll Keys to Page")
The roll-up key (F5, declared `N55 ROLLUP(03)`, SFC659FM.DSPF line 40) runs
the search-restart routine and then loads a further batch of up to 13 rows
(SFC659.RPG lines 140-144). The second batch continues from the row counter left at the end of
the first load (SFC659.RPG line 204), so up to 26 row slots are written
against a subfile sized for 14 records (SFC659FM.DSPF line 37); the
intended business effect is the next page of results, but the exact screen
result of this double load is "Unable to determine from source code." See Known Gaps 4 and the functional
specification, section 23.

### BR-09 -- Row selection is a dormant feature on the standard entry path
A row marked 'X' is processed on the next Enter: the program copies the row's
unit number into a working field, the row's unit code into the unit field,
sets the command key to the "selected" value ('KG') and returns to the
caller (SFC659.RPG lines 154-167; the default command key at entry is the
"cancelled" value 'KA', line 36). Three things keep this from being a live
feature through the menu: (a) the "selection not offered" flag set at startup
(BR-02) hides the "Select with an 'X'" hint for the whole session, and the
selection test additionally requires that flag to be OFF (line 159 -- see
BR-14); (b) the controller never reads back the command key or the unit after
the CALL (SFC659CL.CLP line 16), so even a completed selection reaches no one;
(c) the menu path always enters via (a). If the program were called directly
with a real franchise ID (not 999), the flag would stay OFF and selection
would be fully operative -- the screen is built as a reusable
find-or-select panel (see Technical Observations, functional specification
section 23).

### BR-10 -- F1 (Cmd 01 = Return) exits immediately
After every screen read the first branch tested is the F1 indicator: the
program sets the "return" flag and returns without further processing
(SFC659.RPG lines 72-75). F1 is not blocked by pending validation errors.
The command key returns as 'KA' (cancelled), per BR-09.

### BR-11 -- Every other key re-displays after validation
F9 is declared on the control format (SFC659FM.DSPF line 42) but no program
logic tests it; a plain Enter, or F9, simply re-runs the validation chain and
re-displays the panel with the subfile as it stands (the subfile is NOT
reloaded by a plain Enter -- only F2/F5/F3-found re-run the search).

### BR-12 -- Screen identity comes from MENUCTL plus fixed literals
At start-up the program opens the menu control file `MENUCTL`, chains
record 1 and closes it (SFC659.RPG lines 54-56); the chain result is not
checked, so a missing record 1 would leave the captions blank without error.
The header captions (top control line from MENUCTL, reverse image; bottom
control line from MENUCTL, underlined) and the fixed literals -- program ID
'SFC659' (top-left), the title "Royalty Course Percentage Receive- Srch",
"Franchise ID........:", "Start at Course Unit:", the column headers and the
key legends -- are hard-coded in SFC659FM.DSPF (lines 51-108). The header
also shows the system date from `DAT508` (yellow, highlighted, row 1) and a
live clock (row 2). The legend format (SCRN3) is written explicitly on every
panel pass (SFC659.RPG line 67).

### BR-13 -- Error messages are carried by a 3-message E-list
The program defines an error message list of 15 elements of 60 characters
(SFC659.RPG line 25) and initializes exactly three of them (lines 261-264):
"Course Unit Code not found." (01), "Franchise/Licensee cannot be blank."
(02), "Franchise/Licensee does not exist,pls check." (03). Messages 04-15
are blank and are never referenced. Each failure copies one of the three into
the 60-character red ERROR line (row 21) and highlights the offending field:
indicator 21 = course unit field, indicator 22 = franchise ID field
(SFC659FM.DSPF lines 82-83 and 91-92).

### BR-14 -- The selection-permission flag and its guard
At start-up the program turns the internal flag 12-30 band OFF, then (on the
default-999 entry) turns flag 12 ON; flag 12 is never turned OFF again
(SFC659.RPG lines 40-48). The flag has two effects: the "Select with an
'X'" hint is printed only when it is OFF (SFC659FM.DSPF line 104), and the
row-selection test is written as "row marked X AND flag 12 equals zero"
(SFC659.RPG line 159). The second condition is the codebase's house idiom
for testing an indicator state (the same `*INnn ANDEQ '0'` form, paired with
`ANDEQ '1'`, appears in SGM570, SGM583, SFC746, SGM600, SGM632 and other
staged programs, where it plainly means "indicator off"); under a strict
reading of the OPM ANDEQ operator definition ((factor 1 AND factor 2) = 0),
a constant-zero second factor would make the condition always true. Which
reading governs is "Unable to determine from source code." -- but either way
the selection outcome is discarded by the controller (BR-09), so the
business effect on the menu path is the same: the screen is a browse-only
enquiry.

### BR-15 -- The module is read-only
Every database file used (SFCMST, SFCCSU, SGMCCUL1, MENUCTL -- all
input-only, externally described, SFC659.RPG lines 19-22) is read; the
program writes nothing anywhere. No database record is created, changed or
deleted; there is no work file, no journaling and no spooled output from this
module (the display file carries a PRINT keyword, SFC659FM.DSPF line 8, but
no printer file is used in the code).

### BR-16 -- The first screen is pre-loaded from the top of the data file
At start-up, before the first panel, the program runs the search routine
with the franchise ID cleared to zero and the unit blank (BR-02). The
SETLL key (0, blank) positions at the first row of `SFCCSU` in file-key
order, and the first load batch fills the subfile with up to 13 rows from
the beginning of the file (SFC659.RPG lines 63 and 183-256). The first
screen the user sees therefore already shows rows -- from the lowest
franchise in the file -- while the Franchise ID field is zero (shown
blank by the Z edit code); because a plain Enter does not re-run the
search (BR-11), those rows stay on screen until the user presses F2, F5
or finds a unit on F3.

## 5. Process Flow

1. Menu option S683 calls `SFC659CL`, which calls `SFC659` with (FID = 999,
   blank unit, zero date, blank command key). No auth gate, no batch
   submission.
2. `SFC659` start-up: command key <- 'KA'; page size <- 13; flags 12-30 off;
   FID = 999 -> FID cleared, name blanked, flag 12 ON; chain MENUCTL
   record 1 (open/close); call DAT508 for the header date; first subfile
   run -- searched with the zero franchise and the blank unit, so it
   pre-loads up to 13 rows from the top of the data file; then the panel
   loop.
3. Panel loop: F1 -> return (command key 'KA'). Otherwise validate: FID zero
   -> "Franchise/Licensee cannot be blank."; FID not in SFCMST ->
   "Franchise/Licensee does not exist,pls check." (name blanked); unit not
   blank but not in SGMCCUL1 -> "Course Unit Code not found."; any failure ->
   red message + field highlight + re-display.
4. F3 -> course-unit search SGM551: cancel -> re-display unchanged; found ->
   unit field replaced, search re-run from the new (franchise, unit)
   position.
5. F2 -> search re-run from the (franchise, unit) position (first page).
   F5 -> search re-run plus a second load batch (intended: next page).
   Plain Enter / F9 -> re-display as is (subfile NOT reloaded).
6. A row marked 'X' -> selection recorded (unit + 'KG' command key) and
   return; on the menu path the controller discards the result (BR-09).

```mermaid
flowchart TD
  A[Menu S683] --> B[Controller SFC659CL, no auth no batch]
  B --> C[SFC659 start-up, FID 999 means type it in]
  C --> D[Panel loop, screen SFC659FM]
  D -->|F1| Z[Return, command key KA]
  D --> E{FID and unit valid}
  E -->|no| M[Red message plus highlight, redraw]
  M --> D
  E -->|yes| F{Key pressed}
  F -->|F3 cancel| D
  F -->|F3 found| G[Unit replaced, search re-run]
  F -->|F2| G
  F -->|F5| H[Search re-run plus second load batch]
  F -->|Enter or F9| D
  G --> D
  H --> D
  F -->|Row marked X| I[Selection recorded, command key KG]
  I --> Z
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / highlight |
|---|---|---|---|
| V1 | Franchise ID | must not be zero/blank | "Franchise/Licensee cannot be blank." / ID field |
| V2 | Franchise ID | must exist in SFCMST | "Franchise/Licensee does not exist,pls check." / ID field (name blanked) |
| V3 | Start-at-Course-Unit | if not blank, must exist in SGMCCUL1 | "Course Unit Code not found." / unit field (echoed number/description blanked) |

Execution order is V1, V2, V3 (SFC659.RPG lines 79-107); the first failure
short-circuits back to the panel. All three run on every key press that
reaches them (Enter, F2, F5, F3-cancel, F9), not only on the search keys.
Validation side effects on success: V2 loads the franchise name for display;
V3 loads the unit number and description for display.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Licensee/Satellite master | SFCMST (PF, keyed; DDS not staged) | Existence check of the 3-digit franchise ID; name SFFRDS echoed on screen |
| Licensee course unit (royalty) | SFCCSU (PF; external key (franchise ID, course unit) set by RTRCDE; DDS not staged) | SETLL/READE rows for the subfile: course unit, royalty receive %, period and audit fields |
| Course unit master | SGMCCUL1 (PF, keyed on course unit; DDS not staged) | Validation of a typed unit; echoed number SGUNUM and description SGUDSC |
| Menu control | MENUCTL (PF; staged) | Record 1: top and bottom screen caption lines |
| Course-unit search | SGM551 (program; not staged) | F3 lookup popup (source not available) |
| Date conversion | DAT507, DAT508 (staged, CTLSRC) | YMD-to-DMY row date conversion; header system date |
| Screen | SFC659FM (DSPF) | SCRN1 control format, SCRN2 subfile, SCRN3 legends |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SFC659 | CALL from SFC659CL | The enquiry program; parameters (FID, unit, date, command key) |
| SGM551 | CALL from SFC659 on F3, in-job | Course-unit search popup; returns found unit code/number or blank (cancel); **source not staged** |
| DAT507 | CALL from SFC659, per row, 4x per page | Convert stored 8-digit YMD dates to display DMY dates |
| DAT508 | CALL from SFC659 at start-up | System date for the screen header |
| SFCMST, SFCCSU, SGMCCUL1, MENUCTL | File reads | Existence checks, row source, unit echo, captions |

No program in this module is called for authorization, and no job is
submitted anywhere.

## 9. Security and Authorization

- **No in-program authorization gate.** The staged controller SFC659CL
  contains no `SGM580`, no `GETUSR`, no `RTVUSRPRF` and no other check
  (SFC659CL.CLP lines 1-16). Access is enforced by the calling menu and by
  IBM i object authority only. This is a deviation from the family pattern:
  the sibling controllers SFC753CL (S678), SFC746CL (S681) and SFC773CL
  (S682) all gate through SGM580 (user group 'SCH', minimum level 1).
- **No per-outlet entitlement.** Any franchise ID that exists in SFCMST can
  be browsed once the screen is reached; there is no school/region filter in
  the program.
- **No audit.** The program writes nothing, so no usage trail is produced by
  the module itself.
- A direct CALL of SFC659 (bypassing SFC659CL) is also unauthenticated; the
  parameter contract would additionally allow a caller to pre-seed the
  franchise ID and re-activate the dormant selection path (BR-09).

## 10. Error Messages

| Ref | Text (verbatim from the E-list, SFC659.RPG lines 261-264) | Trigger |
|---|---|---|
| 01 | Course Unit Code not found. | V3 -- typed unit not in SGMCCUL1 |
| 02 | Franchise/Licensee cannot be blank. | V1 -- franchise ID zero |
| 03 | Franchise/Licensee does not exist,pls check. | V2 -- franchise ID not in SFCMST |

E-list elements 04-15 are declared (15 elements x 60 characters, line 25)
but uninitialized and never referenced.

## 11. Known Gaps and Business Risks

1. **No authorization gate in the entry path** -- the only franchise-family
   module in this batch whose controller checks nothing. Royalty percentage
   data for every outlet is reachable by any profile the menu admits
   (section 9). Sibling modules gate through SGM580.
2. **SGM551 not staged**: the F3 course-unit search popup's layout,
   selection rules and behaviour are "Unable to determine from source
   code." Its interface is documented only from the call convention shared
   by 20+ sibling programs.
3. **File DDS not staged (SFCMST, SFCCSU, SGMCCUL1)**: record layouts, full
   key structures and field meanings beyond what this program proves are
   "Unable to determine from source code." Three working fields (the
   search-number field, the search-code field and the selection-copy target,
   RPG lines 115-122 and 161) are not defined in any staged spec; their
   roles are inferred from the identical house idiom.
4. **F5 next-page mechanics are arithmetically suspect**: the F5 path issues
   the search-restart (which resets the row counter to the start and clears
   the subfile) and then a second load batch, so up to 26 row slots are
   requested against a subfile sized for 14 records (SFLSIZ(0014),
   SFC659FM.DSPF line 37); the second batch is re-issued from the same start
   position because the restart resets the position first. The exact screen
   outcome of paging is "Unable to determine from source code."
5. **Selection is dead on the menu path** (BR-09): the hint is suppressed,
   and the controller discards the selection result even if one were made.
   The feature only lives if SFC659 is called directly with a real franchise
   ID.
6. **Three unprovable/dead touches in the code**: the start-of-pass
   subfile-position increment is always overwritten before use (RPG lines 66
   and 127); the selection copy of the row's unit number is never read
   (line 161); the MENUCTL chain result is unchecked (line 55). None cause
   observable behaviour, but they inflate maintenance surface.
7. **Header comment mislabels the program**: the program header block says
   "COURSE FEE MAINTENANCE" (line 6) while the description line says
   "Royalty Receive Percentage Search" (line 10); the screen title and all
   the logic match the royalty-search description.
8. **No audit and no print**: pure on-screen enquiry; a user can view
   another outlet's royalty percentages without any record of who did so.
9. **The listing window is not franchise-bounded, and the first screen is
   pre-loaded**: the reads run on the external key (franchise ID, course
   unit) (RPG lines 50-52) and the load routine re-tests no row against the
   franchise ID, so a 13-row batch stops only at end-of-file or a full
   page; where the entered franchise has fewer than 13 rows left from the
   start point, the window can carry into the next franchise's rows. The
   start-up search (zero franchise, blank unit) pre-loads the first panel
   from the beginning of the file (BR-16). The file's key structure and
   data are unstaged: the exact extent is "Unable to determine from source
   code."

## 12. Considerations for Modernisation

- Add the standard SGM580 gate (or an equivalent) to the controller to match
  the family; today the module is the unguarded exception (section 9).
- Decide the selection path's fate: either wire the controller to return the
  command key and unit to the menu (making find-or-select real), or remove
  the selection column and the flag logic entirely.
- Replace the hand-rolled subfile paging with a system-managed one (or fix
  the F5 double-load); the 14-slot subfile versus 26-slot request (Known
  Gaps 4) should be reconciled.
- Keep the (franchise, unit) keying (the 01/02/2016 change) -- it is what
  makes the Start-at-Course-Unit field work -- but add an explicit
  per-row franchise test so the 13-row window cannot carry into the next
  franchise, and decide whether the first panel should be pre-loaded from
  the top of the file (BR-16) or empty.
- Replace the fixed-format RPG and the 15-element/3-used E-list with a
  modern structure and a proper message file; carry over the three messages
  verbatim or with the "doest"-style spacing corrected deliberately.

## 13. Modification History

| Date | Change |
|---|---|
| 28/12/2005 | SFC659 written by Tee Chong Hong (program header, SFC659.RPG lines 8-10; DSPF %%TS stamp 20051228 TEECH REL-V5R2M0 on the SCRN2 format). |
| 01/02/2016 | TAYLH: "Amend program logic" (change marks 010216/01026C, RPG lines 14, 209, 211, 248, 249): the subfile read was changed from the unkeyed `READ SFCCSU` to a `FID READE SFCCSU` on the (franchise, course unit) external key, so the listing starts at the entered course unit (the Start-at-Course-Unit field). |
| 14/07/2017 | TAYLH: "Allow FID to be changed" (change marks 14077C, RPG lines 41-48, 79, 159; DSPF change marks 14077A, lines 91-92; DSPF %%TS stamps 20170714 TAYLH on SCRN1 and SCRN3): the default-999 handling was added so the franchise ID becomes a user input, with FID validation and error highlighting. |
| 2026-12-20 | Initial reverse-engineered document generated from staged sources (SFC659CL.CLP 16 lines, SFC659.RPG 264 lines, SFC659FM.DSPF 110 lines). |
