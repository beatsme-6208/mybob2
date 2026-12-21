# Licensee/Satellite Class Info Enq
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S681 | Primary Program: SFC746 | Controller: SFC746CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the
**Licensee/Satellite Class Info Enq** module (menu S681). The module is a
subfile enquiry screen: the user optionally restricts the list by Franchise
ID, Course Unit Code, Teacher number and Class Status, may start the listing
from a given Class number, browses 13 rows at a time, and can either open the
detail view of a class (mark a row `I` and press Enter) or, when the program
was launched by another program, return one selected class to that caller
(mark a row `X`).

The module is completely read-only: it reads the franchise master, the
franchise class file, the teacher master and the common member master, and
writes nothing. The class detail itself is produced by the program **SFC747**,
which is **not staged** -- what SFC747 shows is "Unable to determine from
source code."

**Source-level defect to be aware of (BR-12):** the staged controller
`SFC746CL` passes three parameters to `SFC746`, whose parameter list now has
five. As staged, the menu path cannot satisfy the program's "no filter"
sentinel test and the franchise filter arrives holding the sentinel value
99999999, so no class rows are displayed. The CLP default values (999, 999,
99999999) match the RPG sentinel logic exactly, which shows the CLP was
written for the earlier three-parameter interface and was not updated when
the parameter list grew on 05/02/2015.

The content is derived strictly from the staged source:

- `SFC746CL.CLP` (controller, 33 lines)
- `SFC746.RPG` (subfile search panel, 342 lines)
- `SFC746FM.DSPF` (display file, 140 lines, 3 record formats: SCRN1, SCRN2,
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
Yamaha. Every such outlet runs classes recorded in the franchise class file
`SFRCLS`. This module lets an authorised user **enquire on the class
information** of the franchise network: who runs which class, for which
course unit, on which day, between which start and end dates, taught by which
teacher (or which common-membership group), and in which status.

The screen is a classic green-screen subfile (13 visible rows) with search
options at the bottom:

- **Franchise ID** (3 digits) -- the outlet; when entered it must exist in
  the franchise master `SFCMST` and its name is echoed on the screen.
- **Class#** (8 digits, "Start From") -- the listing starts at this class
  number; it is a starting position, not an equality match.
- **CrseUnitCode** (8 characters) -- exact course-unit code filter.
- **Teacher#** (5 digits, offered with "Or") -- exact teacher number filter.
- **Class Sts** (1 character, with the legend `?` and "(Blank for all)") --
  class status filter; `?` and blank both mean "all".

Row columns shown for each class: Sel, Class number, Franchise ID, outlet
location (Str), Course code, Day, Start date, End date, Start time, Teacher
number, teacher/member Name, and Sts (class status).

Function keys actually programmed: F1 (Cmd 01 = Return) exits; F3 (the CHG
key, indicator 02) runs a new search with the current option values; F11
(the ROLLUP key, indicator 03) loads the next page; plain Enter processes the
row marks (`I` / `X`). The on-screen legend "Cmd 01" maps to F1. F2, F5 and
F7 are enabled by the display file but are not tested in the program (a
commented-out "F7 = ACCEPT" note survives in the source); they behave like
plain Enter: validation runs, then the screen redraws.

Everything runs synchronously in the user's own job -- the controller submits
no batch job (no SBMJOB, no MSGJOBQ, no print override at all).

## 2. How to Access This Module

The module is reached from the Licensee/Satellite menu as option **S681**
(exact menu number and menu file: Unable to determine from source code.). The
menu calls the controller `SFC746CL`, which authorises the user and then runs
the panel `SFC746`.

**Authorization call.** `SFC746CL` retrieves the signed-on profile
(`RTVUSRPRF RTNUSRPRF(&ASUSR)`, line 22) and calls the family gate:
`CALL PGM(SGM580) PARM('SCH' &ASUSR &MINLVL &INNBR &USRLVL &PRGNM &CANCOD
&STRNUM &SPELVL)` (lines 23-24) with user group `SCH`, minimum access level
1 and `&PRGNM = 'SFC746'` -- the program name matches the called program
exactly (no cross-naming quirk). If the returned cancel code is not 'OK' the
controller ends without showing anything (line 25, END at line 33). GETUSR is
not used. **Batch job: none** -- the controller contains no SBMJOB/MSGJOBQ;
work runs in-job.

The controller then calls `CALL PGM(SFC746) PARM(&FID &STR &CLS)` (line 31)
with the three variables initialised to 999, 999 and 99999999 (lines 4-6).
See BR-12 for the interface mismatch with the staged RPG.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a franchise administration user, I want to browse the classes
  of the franchise network in a paginated list.
- **US-02** As a user, I want to narrow the list by franchise, course unit,
  teacher, class status, and start from a class number.
- **US-03** As a user, I want to page forward through a long list.
- **US-04** As a user, I want to open the detail view of a class by marking
  it `I`.
- **US-05** As a calling program, I want to return one selected class
  (franchise id, location, class number) by marking it `X`.
- **US-06** As a user, I want a franchise ID I type to be checked against the
  franchise master and its name echoed.
- **US-07** As a user, I want the Class Sts field to accept only valid
  status codes (or `?`/blank for all).
- **US-08** As a user in browse mode, I want the system to refuse any row
  mark other than `I`.
- **US-09** As a security administrator, only authorised SCH users with the
  required access level must be able to reach this screen.
- **US-10** As a user, F1 must let me leave without changing anything.

## 4. Business Rules

### BR-01 -- Entry is gated by the school-user authorization check
The controller calls `SGM580` (class 'SCH', minimum level 1, `PRGNM
'SFC746'`) before anything else; any reply other than cancel code 'OK' ends
the controller immediately (SFC746CL.CLP lines 22-25, 33). SGM580 (staged)
validates the signed-on profile against the user master MENUPRF, the school
user master SCHUSR, the user access rows SCHUAL and the program access level
of PRGNM in SCHPAL. &INNBR (declared 5-digit, initial 0) receives the
internal JDA user number SGM580 returns, but the controller never passes it
on (it passes &FID, &STR, &CLS instead -- see BR-12).

### BR-02 -- The work runs in-job; no batch submission anywhere
The staged CLP contains no `SBMJOB`, no job-queue lookup, no `MSGJOBQ` and no
`OVRPRTF`. After the authorization check it simply calls
`CALL PGM(SFC746) PARM(&FID &STR &CLS)` (line 31). Nothing is printed by this
module at all: the only output is the on-screen subfile (the display file
carries the PRINT keyword, so a screen print can be taken, but the program
itself spools nothing).

### BR-03 -- Browse mode vs select mode is decided by the entry parameters
At start-up the panel tests the three search parameters against the sentinel
"no filter" values: FID = 999 AND SCHSTR = 999 AND CLASS# = 99999999. If all
three match, the fields are zeroed and indicator 61 is set to '0' (browse
mode); otherwise indicator 61 is set to '1' (select mode) (SFC746.RPG lines
44-53, change mark 05025). In browse mode the screen legend "X = Sel
Licensee Class" is hidden (DSPF SCRN3 shows it only when indicator 61 is on,
line 139) and only the `I` mark is accepted (BR-11). In select mode the
calling program supplied real values and one row can be selected back via
`X` (BR-10).

### BR-04 -- A non-zero Franchise ID must exist in the franchise master
On every pass through the main loop, if FID is not zero it is chained in
`SFCMST` (input-only, keyed); a miss displays ERR,5 "Franchise ID not exits,
please check." (typo verbatim) with reverse-image + cursor-position on the
Franchise ID field (indicator 22) and re-displays (SFC746.RPG lines 98-109).
On a hit the franchise name SFFRDS is moved to FNAME and shown next to the
field. FID = 0 is silently accepted and means "all franchises" -- the dead
message ERR,2 "Franchise ID must not be blank." is never triggered, and there
is no separate blank check.

### BR-05 -- Class Sts domain: valid table code, `?` or blank
If Class Sts (WCLSTS) is `?` it is converted to blank by a table lookup in
the class status table `SZSTSF` (TBLF03 with a blank value, SFC746.RPG lines
125-132) -- both `?` and blank mean "all statuses". Any other non-blank value
must be a valid code in `SZSTSF`: TBLF04 is called and must answer TBLYN =
'Y', else ERR,7 "Please eneter a valid class status or blank." (typo
verbatim) with indicator 25 (lines 134-147).

### BR-06 -- The active row filters in the page loader
When a page is loaded from `SFRCLS` (subroutine LDSFLE), a row is kept only
if it passes ALL of the following (SFC746.RPG lines 255-278):

| # | Option field | Row field | Applied when |
|---|---|---|---|
| F1 | Franchise ID (FID) | SFCLID | FID is not 0 |
| F2 | (school id -- removed 2017, commented out) | SFCLOC | never (dead) |
| F3 | Teacher# (WTCH#) | SFCTCH | WTCH# is not 0 |
| F4 | Class Sts (WCLSTS) | SFCSTS | WCLSTS is not blank |
| F5 | CrseUnitCode (CRSCDE) | SFCRSE | CRSCDE is not blank |

The school filter (SCHSTR vs SFCLOC) was removed on 10/03/2017 and is
commented out (lines 260-263); SCHSTR survives only as a return parameter on
the `X`-exit path (BR-10) and as an unused input parameter.

### BR-07 -- Class# is a starting position, not a match
The Class# field ("Start From", SFC746FM line 96) is used as the SETLL start
key of `SFRCLS` in subroutine NEWOPT (SFC746.RPG line 236): the listing
begins at that class number (0 = beginning of file) and then pages forward.
It is not used in the row filters of BR-06, so "Class# 500" lists all
matching classes from 500 upward, not class 500 alone.

### BR-08 -- What each row displays, and how the names are resolved
Each kept row is written to the subfile with: class number SFCCL#, franchise
id SFCLID (red), location SFCLOC (red), course code SFCRSE, day SFCDAY, start
date and end date converted from YMD to DMY display via DAT507 (SFC746.RPG
lines 280-295; the end date uses SFCCED, fixed on 18/03/2015 when the
previously-used SFCCDT was commented out), start time SFCSTI, teacher number
SFCTCH, status SFCSTS (red), and a resolved Name:

- If teacher type SFCTTY = '1' the row names an individual teacher: the
  teacher number is chained in `STCMST`. On a miss (indicator 91) the name
  is built from STFNAM + the first character of STLNAM + the first character
  of STONAM -- fields of a record that was not loaded, so in practice blank
  or stale (SFC746.RPG lines 297-303, quirk noted in section 11).
- Otherwise the row names a common-membership group: SFCGME is chained in
  `ECMMBR` and the member name EMBNAM is displayed (lines 305-306).

### BR-09 -- `I` opens the class detail view (SFC747)
On Enter, every loaded row with SEL = 'I' is re-read by record number and the
program calls `CALL 'SFC747'` with the parameter INNUMB and the row's class
number SFCCL# (SFC746.RPG lines 195-207). Before the call NEWYM is zeroed
(vestigial -- never used elsewhere). After the call returns, the mark is
blanked and the subfile row updated, so the user stays on the list. SFC747
is **not staged**: what the detail view shows is "Unable to determine from
source code." The screen legend reads "I = View Licensee Class".

### BR-10 -- `X` returns the selected class to the caller (select mode only)
If SEL = 'X' AND indicator 61 = '1' (select mode, BR-03), the program moves
the row's values into the entry parameters -- franchise id SFCLID into FID,
location SFCLOC into SCHSTR, class number SFCCL# into CLASS# -- and returns
to the caller immediately (LR on) (SFC746.RPG lines 208-214, 221-223, change
mark 05025). This makes SFC746 usable as a "pick a class" panel for other
programs. The legend "X = Sel Licensee Class" is visible only in this mode.
What the caller does with the three returned values: "Unable to determine
from source code." (no caller is staged).

### BR-11 -- In browse mode only `I` may be marked
Before the Enter selection pass, the changed rows are scanned (READC): any
non-blank mark that is not 'I' while indicator 61 = '0' displays ERR,1
"Please select by 'I' only." with the selection column reverse-imaged
(indicator 31) and re-displays (SFC746.RPG lines 170-185, change mark 05025).
In select mode (61 = '1') an 'X' mark passes this gate and is handled by
BR-10.

### BR-12 -- Defect as staged: the controller and the panel disagree on the
parameter list
`SFC746` declares FIVE entry parameters: INNUMB (5S0), ITMYM (6S0), FID
(3S0), SCHSTR (3S0), CLASS# (8S0) (SFC746.RPG lines 33-38; INNUMB/ITMYM/
CLASS# added on 05/02/2015 per change mark 05025). `SFC746CL` passes only
THREE: PARM(&FID &STR &CLS) with defaults 999, 999, 99999999 (lines 4-6, 31).
Positionally, &FID lands in INNUMB, &STR in ITMYM and &CLS in FID; SCHSTR and
CLASS# arrive blank (zero). Consequences as staged:

1. The sentinel test (FID=999 AND SCHSTR=999 AND CLASS#=99999999, line 44)
   can never pass, because SCHSTR/CLASS# are zero -- indicator 61 is '1'
   (select mode) even from the menu.
2. The franchise filter (BR-06 F1) is active with FID = 99999999 (the exact
   value stored after passing 99999999 into a 3-digit numeric parameter:
   Unable to determine from source code), which matches no real franchise id,
   so the subfile loads no rows via the menu path.
3. The CLP's own defaults (999 / 999 / 99999999) are precisely the RPG
   sentinels for FID / SCHSTR / CLASS# -- evidence the CLP was written for
   the pre-05/02/2015 three-parameter interface and was never updated.

Reported as coded: with the staged pair, menu S681 effectively displays an
empty list with the "X = Sel Licensee Class" legend visible but nothing to
select. Reconciliation (either pass 5 parameters from the CLP or trim the
PLIST) is required for the module to work as designed.

### BR-13 -- Key handling: F1 exits, F3 re-searches, F11 pages, Enter selects
- F1 (Cmd 01 = Return): the first branch after every EXFMT is `KA GOTO END`
  -- immediate return, nothing written (SFC746.RPG line 96).
- F3 (CHANGE, indicator 02): NEWOPT clears the subfile (indicator 50 =
  SFLCLR), re-SETLLs `SFRCLS` at the current Class# and reloads the first
  page (lines 154-157; NEWOPT lines 228-240).
- F11 (ROLLUP, indicator 03): LDSFLE loads the next page below the rows
  already displayed (lines 160-163; the loader seeds its record counter from
  SAVRRN, line 246).
- Enter (factor '1'): the selection passes (BR-09/BR-10/BR-11), then GOTO
  START re-displays.
- F2, F5, F7 (and other enabled-but-untested keys): no indicator is tested
  for them; they fall through exactly like Enter. The source carries a
  commented-out "<F7 = ACCEPT>" note (line 193) with no corresponding F7
  logic -- it is a vestige.

### BR-14 -- Page size mismatch and the unguarded page loader (latent defect)
SCRNSZ is initialised to 14 (SFC746.RPG line 80) while the subfile holds 13
data rows (SFLSIZ(0014) includes the control record; SFLPAG(0013), DSPF
lines 43-44). The loader's `1 DO SCRNSZ` loop returns to its top TAG via
GOTO for every row it keeps (line 314); in OPM RPG the DO counter is
adjusted only when control passes the ENDDO (the EOF path), so the counter
does not cap the number of rows written -- the loop reads `SFRCLS` until
end-of-file. A 14th WRITE to the 13-row subfile would raise a subfile-full
condition that no indicator in the source handles. Exact runtime behaviour
when 14+ rows match one load: Unable to determine from source code. Flagged
as a latent defect; the sibling module SFC742 guards the same pattern
explicitly with a SCRCTR >= SCRNSZ stop, which SFC746 lacks.

### BR-15 -- Screen identity comes from MENUCTL plus fixed literals
MENUCTL is opened, record 1 chained (error indicator 99 not tested) and
closed at start-up (SFC746.RPG lines 60-62; the file is opened with the UC
constrained keyword). Its caption fields print as CTLCTR (top, reverse
image, DSPF line 57) and CTLSCR (bottom, line 132). The program id literal
'SFC746' (DSPF line 55), the fixed title "Licensee Class Information
Enquiry" (lines 62-63), the system date from DAT508 shown DD/MM/YYYY (SCDATE,
line 71; converted for the display via DAT507 DMY-to-YMD, RPG lines 66-76)
and the live TIME (line 68) complete the header.

### BR-16 -- Error line and error-field housekeeping
A 60-character red ERROR line at row 21 carries the message (DSPF SCRN3
line 138). After each EXFMT the panel blanks ERROR and clears indicators
21-26 with `MOVEA '000000' *IN,21` and indicators 31-32 with
`MOVEA '00' *IN,31` (SFC746.RPG lines 92-94; the 31/32 clear added 05/02/
2015). Field error indicators: 21 = Class# (never SETON in active code),
22 = Franchise ID (ERR,5), 23 = Teacher# (never SETON in active code -- the
school block that used it is commented out), 24 = CrseUnitCode (never SETON
in active code), 25 = Class Sts (ERR,7), 31 = the subfile Sel column (ERR,1).
The ERR E-spec (procedure 1, display position 20, hold 70, RPG line 28)
defines the seven message texts listed in section 10.

### BR-17 -- Data entities are read-only here
Every database file used (SFCMST, SFRCLS, STCMST, ECMMBR, MENUCTL -- all
input-only, externally described, SFC746.RPG lines 18-25) is read-only; the
module writes nothing to any file. All state lives in the subfile and
indicators for the duration of one session.

## 5. Process Flow

1. Menu option S681 calls `SFC746CL`: RTVUSRPRF -> SGM580 auth gate (SCH,
   level 1, PRGNM SFC746); not 'OK' -> exit silently.
2. CLP calls SFC746 with (&FID, &STR, &CLS) = (999, 999, 99999999).
3. SFC746 start-up: sentinel test sets browse/select mode (indicator 61);
   MENUCTL record 1 for the captions; DAT508 header date; SCRNSZ = 14;
   CLS# = 0; NEWOPT (SETLL SFRCLS at Class#, load first page).
4. Panel loop: F1 -> exit. Else validate: franchise id exists in SFCMST
   (ERR,5) and class status is valid in SZSTSF (ERR,7); any failure ->
   ERROR line + field highlight + re-display.
5. F3 -> re-search from Class#; F11 -> next page; Enter with an empty
   subfile -> re-display.
6. Enter with marked rows: any non-I mark in browse mode -> ERR,1; each 'I'
   row -> CALL SFC747 (INNUMB, SFCCL#), mark cleared; one 'X' row in select
   mode -> return (SFCLID, SFCLOC, SFCCL#) to the caller and exit.
7. Program returns (LR on); controller ENDPGM.

```mermaid
flowchart TD
  A[Menu S681] --> B[Controller SFC746CL]
  B --> C{SGM580 auth OK}
  C -->|no| Z[End silently]
  C -->|yes| D[CALL SFC746 with 999 999 99999999]
  D --> E[Sentinel test sets browse or select mode]
  E --> F[MENUCTL rec1, DAT508 date, SETLL SFRCLS at Class#]
  F --> G[Load first page into 13-row subfile]
  G --> H[EXFMT SCRN1]
  H -->|F1| Y[Return, nothing written]
  H --> I{Franchise id and class status valid}
  I -->|no| M[ERROR line, field highlight, redraw]
  M --> H
  I -->|yes| J{Key pressed}
  J -->|F3 change| K[New search, reload from Class#]
  K --> H
  J -->|F11 rollup| L[Load next page]
  L --> H
  J -->|Enter, list empty| H
  J -->|Enter, rows marked| N{Mark code}
  N -->|not I in browse mode| O[ERR,1 select by I only, redraw]
  O --> H
  N -->|I| P[CALL SFC747 with class number, clear mark]
  P --> H
  N -->|X in select mode| Q[Return id location class number to caller]
  Q --> Y
  N -->|none marked| H
```

## 6. Validation Rules

| # | Field / condition | Rule | Message / indicator |
|---|---|---|---|
| V1 | Franchise ID | if not 0, must exist in SFCMST | ERR,5 "Franchise ID not exits, please check." / 22 |
| V2 | Class Sts | `?` means all (converted to blank); otherwise must be a valid code in the SZSTSF table (TBLF04 answers Y) | ERR,7 "Please eneter a valid class status or blank." / 25 |
| V3 | Row mark (browse mode only) | a non-blank mark must be `I` | ERR,1 "Please select by 'I' only." / 31 |

Order of execution is V1, then V2, on every key press that reaches them
(SFC746.RPG lines 99-147); V3 runs during the changed-row scan that follows
the F3/F11/no-detail checks (lines 170-185). V1 short-circuits via
GOTO START on failure. Note: Franchise ID = 0 is NOT an error (it means all
franchises), and there is no separate check that Class Sts / Teacher# /
Course unit are plausible values -- they only filter.

## 7. Data Entities

| Entity | File | Role here |
|---|---|---|
| Franchise master | SFCMST (keyed, input-only; DDS not staged) | Existence check of the 3-digit Franchise ID; name SFFRDS shown on screen |
| Franchise class file | SFRCLS (keyed, input-only; DDS not staged) | The listed rows: SETLL at Class#, sequential read, row filters |
| Teacher master | STCMST (keyed, input-only; DDS not staged) | Teacher name for rows with teacher type '1' (key: teacher number) |
| Common member master | ECMMBR (keyed, input-only; DDS not staged) | Group member name for rows with teacher type other than '1' (key: SFCGME) |
| Class status table | SZSTSF (value table, accessed via TBLF03/TBLF04) | Domain check of the Class Sts option |
| Menu control | MENUCTL (keyed, record 1, constrained) | Screen caption lines CTLCTR/CTLSCR |
| Class detail view | SFC747 (program, NOT STAGED) | Target of the `I` selection |
| User authorization | MENUPRF, SCHUSR, SCHUAL, SCHPAL (read inside SGM580) | Entry gate decision |
| Screen file | SFC746FM | SCRN1 (control), SCRN2 (subfile), SCRN3 (legend/error) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | In-program CALL (from CLP) | School-user authorization gate (class SCH, min level 1, PRGNM SFC746) |
| SFC747 | Out (CALL from RPG, on `I` selection, in-job) | Class detail view; receives INNUMB and the class number; **source not staged** |
| DAT508 | Out (CALL from RPG) | System date with century (DDMMYYYY) for the screen header |
| DAT507 | Out (CALL from RPG, 3x) | Date format conversion: header date DMY to YMD; row start/end dates YMD to DMY |
| TBLF03 | Out (CALL from RPG) | Table lookup without validity flag (Class Sts `?` -> blank) |
| TBLF04 | Out (CALL from RPG) | Table lookup with Y/N validity answer (Class Sts domain check) |
| MENUCTL | File read (constrained) | Screen caption lines |

## 9. Security and Authorization

- **Controller-level gate**: SGM580 with user group 'SCH', minimum access
  level 1, program name 'SFC746' (exact match with the program actually
  called -- no PRGNM cross-naming quirk in this module). Cancel code not
  'OK' -> the controller exits with no screen (SFC746CL.CLP lines 22-25).
- SGM580 (staged at 01_SOURCE_FILE\_SUBPROGRAMS) resolves the signed-on
  profile in MENUPRF, checks SCHUSR/SCHUAL for the user's access level and
  SCHPAL for the program access level of 'SFC746'.
- **No per-outlet check in the panel**: any franchise id that exists in
  SFCMST is listed; the only entitlement decision is the SGM580 access level.
  There is no school/region filter anywhere in the staged code.
- Directly CALLing SFC746 skips the auth gate entirely -- the module is only
  correct through SFC746CL.

## 10. Error Messages

| Ref | Text (verbatim from the ERR E-list) |
|---|---|
| ERR,1 | Please select by 'I' only. |
| ERR,2 | Franchise ID must not be blank. (defined but never triggered) |
| ERR,3 | School/School must not be blank. (defined but never triggered -- school removed 2017) |
| ERR,4 | School/School not exist, please check. (defined but never triggered -- school removed 2017) |
| ERR,5 | Franchise ID not exits, please check. (typo "exits" verbatim) |
| ERR,6 | Course Unit Code is not exist, please check. (defined but never triggered in this program) |
| ERR,7 | Please eneter a valid class status or blank. (typo "eneter" verbatim) |

Each E-list record is a 60-character text field; the single-digit number at
the end of each line in the source (RPG lines 336-342) is the element-order
marker outside the text. Only ERR,1, ERR,5 and ERR,7 are ever moved into the
screen ERROR line.

## 11. Known Gaps and Business Risks

1. **CLP/RPG parameter mismatch (BR-12)** -- the most serious finding. As
   staged, menu S681 passes 3 parameters into a 5-parameter PLIST; the
   sentinel test can never pass and the franchise filter holds the sentinel
   99999999, so the list comes up empty and the "X" legend is shown although
   no row can ever be selected. The module as staged is effectively
   non-functional from the menu; the CLP must be reconciled with the 05/02/
   2015 parameter change.
2. **Unguarded page loader (BR-14)** -- SCRNSZ = 14 against a 13-row
   subfile, with the DO counter bypassed by the GOTO-per-row pattern; 14+
   matching rows on one load reach a subfile-full condition with no handler.
   Sibling SFC742 fixed the same pattern with an explicit SCRCTR >= SCRNSZ
   stop; SFC746 never received that guard.
3. **Four dead messages** (ERR,2, ERR,3, ERR,4, ERR,6): leftovers from the
   school (SFCSTR) validation removed on 10/03/2017 and from the course-unit
   master check this program never performed. ERR,2 additionally contradicts
   the design (0 = all franchises is legal).
4. **Teacher name fallback quirk** (BR-08): on a missing teacher the name is
   built from STFNAM + 1 char of STLNAM + 1 char of STONAM of a record that
   was not loaded -- in practice blank or a stale value from a previous row.
5. **SFC747 not staged**: the `I` detail view content, files and layout are
   "Unable to determine from source code."
6. **SFCMST / SFRCLS / STCMST / ECMMBR DDS not staged**: full record layouts
   and key structures cannot be documented; only the CHAIN/SETLL keys and
   the fields referenced by the code are provable.
7. **Vestigial code**: the ITMYM parameter (never referenced), NEWYM (zeroed
   before each SFC747 call only), CURDTE/CURYM/TTIME (computed, never
   shown), the CRSU# output field (never set, always zero), the KEYS1 key
   list (orphaned by the school removal), the GETFRC subroutine (defined,
   never called, body commented out), the "F7 = ACCEPT" comment (no F7
   logic), and CLP variables &INCNTR/&NAME/&CMD (declared, never used).
8. **The 61-mode is invisible to the user in browse mode**: because of
   BR-12 the menu always lands in select mode (X legend visible) -- a user
   who marks X gets nothing (empty list) and no message.

## 12. Considerations for Modernisation

- Reconcile the controller and the panel first (BR-12): either pass the five
  parameters explicitly (INNUMB, ITMYM or a real value, FID, SCHSTR, CLASS#)
  or drop the two leading parameters; keep the sentinel convention
  (999 / 999 / 99999999 = no filter) as the browse-mode contract.
- Cap the page loader at the subfile page size (13) with an explicit row
  counter, matching the SFC742 SCRCTR >= SCRNSZ guard, or move to a
  server-driven page query.
- Remove the four dead messages and the dead parameters/fields, and delete
  or wire up the GETFRC subroutine; single-source the "0 = all" semantics
  that ERR,2 contradicts.
- Make the teacher fallback deterministic (blank name plus a "not found"
  marker instead of stale concatenation).
- The class status domain already lives in the SZSTSF value table; expose the
  valid codes to the screen (table-driven input) instead of free text plus
  an error.
- Keep the read-only contract; if per-outlet authorization is ever required,
  add it at the controller (the panel today has none).

## 13. Modification History

| Date | Change |
|---|---|
| 04/09/2011 | SFC746 written by Tee Chong Hong: "View from All Licencee Class Information, incl monthly detail" (program header, RPG lines 6-9; DSPF SCRN2 %%TS 20111006 TEECH). |
| 05/02/2015 | Change mark 05025: added INNUMB/ITMYM/CLASS# to the PLIST, the 999/999/99999999 sentinel test with indicator 61 (browse vs select mode), the `X` selection path returning id/location/class number, the ERR,1 "select by I only" gate conditioned on mode 61, and the `MOVEA '00' *IN,31` clear. DSPF SCRN3 %%TS 20150205 TAYLH matches (X legend added). The controller SFC746CL was NOT updated (see BR-12). |
| 18/03/2015 | Change mark 18035: row end date switched from SFCCDT to SFCCED and from CREDTE to ENDDTE (old lines commented out, RPG 289/294). |
| 04/02/2015 | Header note: "Recompile due to SFRCLS" (RPG line 12). |
| 19/05/2016 | Header note: "Add fields in SFRCLS" (RPG line 13; H-spec change mark). |
| 10/03/2017 | Change mark 10037 (TAYLH, header: "Remove sch id, add teacher#, Class Sts in opt"; DSPF SCRN1/SD 20170310 TAYLH): commented out the SFCSTR/FCSTR school file, the KEYS1 school CHAIN, the SCHNAM echo, the SCHSTR row filter and the GETFRC body; activated Teacher# and Class Sts as search options with the SZSTSF validation. Commented-out code noted here per project rule: RPG lines 21-23 (F specs FRCLSL1/RSFRCLS/FCSTR), 55-58, 111-121 (school validation), 177 (SETON 21), 191 (NKG GOTO START), 260-263 (school filter), 289/294 (old end-date fields), 327/329-330 (GETFRC body). |
