# Course Base Enquiry
## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

## About This Document

This wiki describes, in business language, the behaviour of the **Course Base Enquiry**
module (S570, program SGM539 "Base Classification Search/Selection"). It is intended for
business analysts, support staff and future developers who need to understand what the
module does and why, without reading the source code. Every statement is traced to the
staged IBM i (AS/400) source under `01_SOURCE_FILE\SGM539_Course_Base_Search\`; where a
behaviour cannot be proven from the source, this is stated explicitly.

## Table of Contents

1. [System Overview](#1-system-overview)
2. [How to Access This Module](#2-how-to-access-this-module)
3. [User Stories](#3-user-stories)
4. [Business Rules](#4-business-rules)
5. [Process Flow](#5-process-flow)
6. [Validation Rules](#6-validation-rules)
7. [Data Entities](#7-data-entities)
8. [External Interfaces](#8-external-interfaces)
9. [Security and Authorization](#9-security-and-authorization)
10. [Error Messages](#10-error-messages)
11. [Known Gaps and Business Risks](#11-known-gaps-and-business-risks)
12. [Considerations for Modernisation](#12-considerations-for-modernisation)

## 1. System Overview

The Course Base Enquiry module is a search and selection screen for the course base
classification. It browses the course base master records in hierarchical key order --
course base number, sub-base number, category number, sub-category number -- and shows
one row per course base record: the four classification numbers, a base name (short
name), the base status, the finance major account number, and the creation and updated
dates.

The module is a **picker**: it is written so that the calling program can pass in a set
of output values, and when the user marks a row "X" the program copies that row's
classification numbers (base, sub-base, category, sub-category) into the output values
and returns to the caller. The menu entry (the staged CL controller) simply opens the
screen with blank starting values and does not use the returned selection.

The user can start the search at any combination of the four classification levels,
change which search levels are offered on screen (Cmd 05 cycles between the four-field
search, base only, and base plus sub-base), page forward (Roll-Up keys), and end
without selecting (Cmd 01). The module is read-only.

## 2. How to Access This Module

- From the Music School Administration menu, the user selects **Course Base Enquiry**.
- The menu entry runs the module's CL controller, which calls SGM539 with blank
  starting values for the four classification levels and the description. **There is no
  authority check in the controller** and no authority check in the program itself
  (unlike the other enquiry modules in this batch, which use the SGM580 shared
  authority check). Any user able to reach the menu option can open this screen.
- On opening, the screen positions at the first course base record (the starting base
  number defaults to 1 when left blank) and lists the course base records from there.

## 3. User Stories

A short, business-facing summary of the stories (full acceptance criteria are in the
companion User Stories document):

| Story | As a ... | I want to ... | So that ... |
|---|---|---|---|
| Open the search | admin user | open the module from the menu | I can look up course base classifications |
| Browse the classification | admin user | see course base records in hierarchical order | I find the base I am after |
| Start at a level | admin user | start the search from a base / sub-base / category / sub-category | I reach the part I need quickly |
| Change the search levels | admin user | toggle which search levels appear | I search at the level I want |
| Select a course base | admin user | mark a row "X" | the calling program receives the chosen classification |
| Page the listing | admin user | page forward | I see more than one page of rows |
| End without selecting | admin user | close the screen | nothing is selected and the caller is returned to |

## 4. Business Rules

### BR-001: The Module Is a Picker -- It Returns the Selected Classification to the Caller

**Rule:** The program is called with five output values: base number, sub-base number,
category number, sub-category number, and a description. When the user marks a row
"X" and presses Enter, the program copies that row's four classification numbers into
the four numeric output values and returns to the caller. The description output value
is declared but is never filled by the program, so it returns unchanged (blank when the
caller passed blank, as the menu controller does).

Source: SGM539.rpg lines 25-30 (entry PLIST: PARM OUT01 30, OUT02 30, OUT03 30,
OUT04 30, IDESCR 8); lines 118-124 (SEL = 'X' and base number greater than 0: Z-ADD
SGBNUM OUT01, Z-ADD SGBSBS OUT02, Z-ADD SGBCAT OUT03, Z-ADD SGBSCT OUT04, GOTO END).
IDESC is not referenced anywhere else in the program (only the PARM declaration at
line 30).

### BR-002: The Controller Passes Blank Starting Values and Ignores the Result

**Rule:** The staged CL controller (SGM539CL) declares five variables (base, sub-base,
category, sub-category numbers and an 8-character description), all at their blank/zero
defaults, and calls SGM539 with them. The controller does not read the values back
after the call. There is no authority check, no user profile retrieval, and no message
handling in the controller.

Source: SGM539CL.clp lines 3-7 (DCL &XGBNUM 3 0, &XGBSBS 3 0, &XGBCAT 3 0, &XGBSCT 3 0,
&XGBDSC char 8), line 12 (CALL PGM(SGM539) PARM(&XGBNUM &XGBSBS &XGBCAT &XGBSCT
&XGBDSC)), line 15 (ENDPGM).

### BR-003: The Listing Browses the Course Base Master in Hierarchical Key Order

**Rule:** The listing is a forward browse of the course base master file in its
natural key order (course base number, then sub-base, then category, then
sub-category). It positions at the starting values entered on the screen and reads
records forward. Within one page load the read always steps forward; the browse is not
a free random-access search.

Source: SGM539.rpg NEWOPT line 151 (SETLL SGMBSE by the in-program key KEYDPT built
from the four start values, lines 171-175); LDSFLE line 179 (READ SGMBSE, forward
read); staged SGMBSE.pf lines 21-24 (key: SGBNUM, SGBSBS, SGBCAT, SGBSCT).

### BR-004: The Starting Base Defaults to 1 When Left Blank

**Rule:** If the starting course base number is left blank (zero), the program
treats it as 1, so the listing always opens at the first base.

Source: SGM539.rpg NEWOPT lines 145-147 (if BSENUM = 0, Z-ADD 1 BSENUM).

### BR-005: Cmd 05 Toggles Which Search Levels Are Offered

**Rule:** Cmd 05 (Toggle Selection) cycles the set of search levels shown on the
screen through three working states: all four levels (base, sub-base, category,
sub-category), base only, and base plus sub-base; pressing it again returns to all
four. When levels are switched off, their start values are zeroed and the listing is
rebuilt from the remaining levels.

Source: SGM539.rpg lines 51-76 (KE handler: the current field-change indicator state
as a 3-character string cycles '111' -> '000' -> '100' -> '110' -> '111'; at the
GOTCFG tag the values of the inactive levels are zeroed -- SBSNUM/CATNUM/SCTNUM when
only base is active, SCTNUM when sub-category is not active -- and indicator 02 is set
to force a rebuild); SGM539FM SCRN1 line 47 (CF05) and SCRN3 line 118 ('Cmd 05 =
Toggle Selection').

### BR-006: Each Row Shows a Base Name Coloured by Its Classification Level

**Rule:** Each row displays the course base short name coloured according to the level
of the record shown: records at base level (no sub-base, category or sub-category
number) show the full short name in yellow; records at sub-base level show the first
8 characters in white; records at category level show the first 8 characters in blue;
records at sub-category level (all four numbers present) show the full short name in
pink.

Source: SGM539.rpg LDSFLE lines 190-222 (four indicator blocks 31-34 selecting level
and full/8-character display); SGM539FM SCRN2 lines 17-33 (SGBNUM/SGBSBS/SGBCAT/
SGBSCT and BSESHT colours driven by indicators 31-34: yellow, white, blue, pink).

### BR-007: The Row Also Shows Status, Finance Major Account, and Creation/Updated Dates

**Rule:** Each row additionally shows the course base status (one character, shown as
stored -- the module does not filter by status), the finance major account number, and
the creation and updated dates. The stored dates (year-month-day numbers) are
converted to day-month-year for display.

Source: SGM539.rpg DSPDAT lines 263-277 (DAT507 converts SGBCDT -> CREDTE and SGBUDT
-> UPDDTE, YMD to DMY); SGM539FM SCRN2 lines 34-37 (SGBSTS, SGBMAJ, CREDTE, UPDDTE
output fields); staged SGMBSE.pf lines 13-15, 18 (SGBSTS 'Crse Bs Status', SGBMAJ
'Finance Major Acc No', SGBCDT 'Crse Bs Created Date', SGBUDT 'Crse Bs Updated Date').

### BR-008: Only the 'X' Mark Selects; Any Other Mark Is Silently Cleared

**Rule:** Marking a row "X" and pressing Enter performs the selection (BR-001). If a
row is marked with any other value, the program blanks that mark and updates the row;
no error message is displayed and the program stays on the listing. Only rows with a
base number greater than zero can be selected.

Source: SGM539.rpg lines 113-116 (SEL not 'X': MOVE ' ' SEL; UPDAT SCRN2) and lines
118-124 (SEL = 'X' AND SGBNUM > 0: selection and GOTO END). No message table exists in
the program (no E-spec).

### BR-009: Cmd 01 Ends the Module Without Returning a Selection

**Rule:** Cmd 01 (End) returns from the program without changing the output values, so
the caller receives whatever it passed in. This is the cancel path of the picker.

Source: SGM539.rpg line 49 (KA -> GOTO END); lines 134-136 (END tag: SETON LR;
RETRN); SGM539FM SCRN1 line 44 (CF01) and SCRN3 line 112 ('Cmd 01 = End').

### BR-010: The Listing Pages at 12 Rows Per Page

**Rule:** The subfile is 25 rows with 12 rows per page; the Roll-Up keys load the next
page (up to 30 records are read per load pass). The displayed row position is tracked
by the subfile record number field.

Source: SGM539FM SCRN1 lines 42-43 (SFLSIZ(0025), SFLPAG(0012)), line 45 (ROLLUP(03)
on indicator 55), line 54 (SFLRCDNBR SFSTRT); SGM539.rpg line 32 (SCRNSZ = 30), lines
96-99 (indicator 03 -> EXSR LDSFLE), lines 169-177 (DO 1 to SCRNSZ reading forward),
line 18 (INFDS B 378 379 0 SFLLOC).

### BR-011: Changing the Start Values Rebuilds the Listing

**Rule:** When one or more of the on-screen search values change and the user presses
Enter, the listing is reset to the new starting values and rebuilt from the top.

Source: SGM539FM SCRN1 line 46 (CHANGE(02)); SGM539.rpg lines 85-88 (indicator 02 ->
EXSR NEWOPT, GOTO START).

### BR-012: The Module Is Read-Only

**Rule:** The module performs no insert, update, or delete of any course base data.
The only screen-row write is clearing an invalid selection mark (BR-008).

Source: SGM539.rpg (no UPDATE/INSERT/DELETE against SGMBSE; the only row write is
UPDAT SCRN2 at line 115 to blank an invalid mark; the file is opened IF -- input only --
line 17).

### BR-013: There Is No Authority Check in This Module

**Rule:** Neither the controller nor the program performs any authority check: there
is no call to the shared authority check (SGM580), no user profile retrieval, and no
authorised-school check. Access is controlled only by whatever the calling menu
enforces.

Source: SGM539CL.clp (no CALL other than PGM(SGM539)); SGM539.rpg (only CALLs are
DATE10 at line 39 and DAT507 at lines 264/271).

### BR-014: The Screen Header, Footer and Dates Come From Shared Tables

**Rule:** The screen header (centred system name) and footer (screen title) are read
once from the system control file. The screen date shown at top right is fetched from
the shared date utility (with century). Row dates are converted by the shared date
conversion utility.

Source: SGM539.rpg lines 34-36 (OPEN MENUCTL; CHAIN; CLOSE -- read once for titles),
lines 39-40 (CALL DATE10 to SCDATE); SGM539FM SCRN1 lines 57-61 (CTLCTR header,
'Date:'), SCRN3 line 110 (CTLSCR footer).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option] --> B[SGM539CL: call SGM539 with blank starting values, no authority check]
    B --> C[Read titles from MENUCTL; get screen date; position at the start values, base defaults to 1]
    C --> D[Course base listing screen]
    D --> E{User action}
    E -- change start values + Enter --> F[Rebuild and reload listing] --> D
    E -- Cmd 05 --> G[Toggle offered search levels, rebuild] --> D
    E -- Roll-Up --> H[Load next page of rows] --> D
    E -- mark X + Enter --> I[Return the row classification to the caller, end]
    E -- any other mark + Enter --> J[Mark is silently cleared, stay on listing] --> D
    E -- Cmd 01 --> K[End without selection, values unchanged]
```

## 6. Validation Rules

| ID | Screen | Field / Condition | What Is Checked | What Happens if It Fails |
|---|---|---|---|---|
| V-001 | SCRN2 | Selection mark | Must be "X" (or blank) | The mark is blanked and the row updated; no message is shown; the row is not selected |
| V-002 | SCRN2 | Selectable row | The row's base number must be greater than 0 for a selection to be returned | A row with a zero base number is never selected even if marked "X" |

There is no field-level validation on the start values: a combination that does not
match a course base record simply positions the listing at the nearest following
record (SETLL key positioning).

## 7. Data Entities

The entities the module reads (all read-only in this module).

### Course Base (SGMBSE)

The central record -- the course base master file (staged definition, unique file
record RSGMBSE, "Course Base Master File", keyed on course base number + sub-base
number + category number + sub-category number). Fields: course base number,
sub-base number, category number, sub-category number (the 4-level key), course base
description (40), course base short name (8), course base status (1), finance major
account number (4,0), and created/updated date, time and id. Listed in key order from
the start values.

### System Control (MENUCTL)

Provides the centred system name (screen header) and the screen title (footer). Read
once at program start and closed. Available (CTLSRC).

## 8. External Interfaces

### Programs Called by This Module

| Program | Availability | Purpose |
|---|---|---|
| DATE10 | Available (CTLSRC) | Screen date with century (SCN date, top right) |
| DAT507 | Available (CTLSRC) | Date conversions (row creation/updated dates YMD to DMY) |

### Database Files Used

| File | Availability | Access |
|---|---|---|
| SGM539FM (display) | Available (staged) | Screen (SCRN1/SCRN2/SCRN3) |
| MENUCTL | Available (CTLSRC) | Read (chain once) |
| SGMBSE | Available (staged) | Read (SETLL + READ, keyed) |

There are no other files, programs, or printer files in this module. The display file
declares the PRINT keyword, but no printer file is attached and no report program is
called.

## 9. Security and Authorization

- **No authentication:** neither SGM539CL nor SGM539 performs an authority check. This
  differs from the other enquiry modules in this batch (SXM508 has no CLP auth either,
  while SRM509/SGM682/SGM513 gate on SGM580).
- **No authorised-school check (SGM527):** no school context is established at all; the
  course base classification is a global reference, not school-scoped.
- **Read-only:** the module exercises no write or delete authority on any file.
- Who is actually allowed to reach the menu option is determined by the menu
  definition, which is not staged: Unable to determine from source code.

## 10. Error Messages

The program has **no message table** (no E-spec in SGM539.rpg) and the controller
sends no messages. The only "error" behaviour is the silent clearing of an invalid
selection mark (BR-008). No operator-visible error messages exist for this module.

## 11. Known Gaps and Business Risks

- **No authority check:** any user who can reach the menu option can browse the course
  base master. Whether access control is intended to come from the menu definition
  (not staged) is Unable to determine from source code.
- **Description output unused:** the 5th output parameter (IDESC, 8 characters) is
  declared but never populated; a caller expecting a returned description will always
  receive the value it passed in.
- **Silent invalid-mark handling:** an invalid selection mark is cleared without any
  message; a user who mistypes a mark gets no feedback.
- **Menu definition not staged:** the menu option number, the menu title text, and any
  menu-level access control cannot be confirmed from the staged source.
- **Status not used as a filter:** the base status is displayed but records of any
  status are listed; the module has no Active/Inactive choice.

## 12. Considerations for Modernisation

- The picker contract (in/out parameters with a 5th unused field) is fragile; a
  modern API would return the selected record's key plus its description and drop the
  dead parameter.
- The GOTO-driven loop, in-program KLIST keys and indicator-arithmetic level toggle
  (the '111'/'100'/'110' string cycle) could be replaced by a parameterised query with
  a simple "search depth" option.
- The 1986-vintage code (written by Yuey Low, modified 07/May/2000 by TEECH for "Base
  Course Search" per FR INV005) has no authority gate; adding the standard shared
  authority check would align it with the rest of the enquiry family.
- Date handling uses the shared DATE10/DAT507 utilities; a modern stack would use
  native date types.
