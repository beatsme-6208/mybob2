# Satellite Monthly Data Entry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S685 | Controller / Entry Point: SFC742C2 | Primary Program: SFC742 (shared with S673)

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Satellite
Monthly Data Entry** module (menu S685). The screen is a searchable, paged list
of satellite classes. The operator narrows the list (franchise, class number,
course unit code), marks the classes that taught a class in the current month
with `X`, and presses Enter; the program then asks a partner program to add the
monthly class-count record for every marked class. Function key F9 (screen
legend "Cmd 09 = AddNewClass") adds a single class by number.

**Entry-point note.** The menu calls the controller **SFC742C2**, a 33-line
CL program. The RPG program it calls is named **SFC742** -- the same program
object that module S673 (Licensee Monthly Data Entry) documents under its own
controller SFC742CL. The two controllers are byte-identical apart from one
constant: SFC742C2 starts its store/school variable `&STR` at **1 (Satellite)**
while SFC742CL starts it at 100 (Licensee). All behaviour described below for
the panel is therefore shared with S673; what makes this module "Satellite" is
the constant the controller hands in, exactly as the program's own change note
"111215 TAYLH Pass in sch Licensee=100 Satellite=1" describes.

The screen file title is "Licensee Classes Search" (SFC742FM.DSPF line 71) even
though this satellite entry reuses the very same display file: a cosmetic
mismatch, documented in BR-24. The message-line legend reads "X =
AddMonthlyClassCount" and "Cmd 09 = AddNewClass" (lines 126, 129).

**This program writes no business file itself.** Every update is delegated:
`SFC741` is called once per `X`-marked row and `SFC738` is called for F9.
Neither program is in the staged source set, so what they write is "Unable to
determine from source code." (see section 11).

The content is derived strictly from the staged source in
`01_SOURCE_FILE\SFC742C2_Satellite_Monthly_Data_Entry\`:

- `SFC742C2.CLP` (controller, 33 lines)
- `SFC742.RPG` (interactive program, 361 lines; 121 lines are column-7 `*`
  comment lines, 0 are column-7 `-` lines -- every other line is active code)
- `SFC742FM.DSPF` (display file, 130 lines; three record formats: SCRN1 subfile
  control, SCRN2 subfile, SCRN3 message/legend line)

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

Satellite (partner-run) classes are billed and paid through monthly franchise
reporting. Before the monthly franchise data can be processed, somebody must
record, class by class, how many classes actually ran in the month. This module
is that recording screen for the satellite side:

- It lists the satellite classes the operator is entitled to see, one page of
  13 rows at a time, showing class number, franchise id, school number, course
  unit code, day code, class start/end date, start time, teacher name, class
  status and -- the one number the operator cares about -- **ClsCurr**, how
  many monthly count records already exist for that class in the current month.
- The operator types `X` against the classes that ran and presses Enter. Each
  marked row is handed to `SFC741`, which performs the actual monthly
  class-count add (its own source is not staged).
- F9 hands a typed class number to `SFC738` ("AddNewClass"), which likewise is
  not staged.
- There is **no month field on the screen**: the month is always the system
  current month, taken from the system date at program start.
- There is **no change and no delete path** in this module: nothing in the
  program updates or removes a business record.

The same panel program and the same display file also serve menu S673
(Licensee Monthly Data Entry) through the sibling controller `SFC742CL`. The
two controllers differ only in the store constant: S673 passes **100
(Licensee)**, S685 passes **1 (Satellite)** -- which is why the same list
routinely shows licensee classes on one menu and satellite classes on the
other, even though the panel itself says nothing about which store it is
showing (the store number column is the only visible trace, DSPF line 30).

## 2. How to Access This Module

Reached from the menu as option **S685 "Satellite Monthly Data Entry"** (the
menu row comes from the module reference CSV; the menu number itself is not
contained in the source: "Unable to determine from source code."). The menu
calls the controller `SFC742C2`, which:

1. declares its variables, including `&PRGNM = 'SFC742'` (line 15), `&MINLVL =
   1` (line 8), `&FID = 0` (line 5) and `&STR = 1` (line 6);
2. reads the signed-on user profile (`RTVUSRPRF`, line 22);
3. calls the standard school-user authorization program **SGM580** with user
   group `'SCH'`, minimum access level **1** and **PRGNM = 'SFC742'** -- note
   that the *controller's own name is SFC742C2*, so the authorization lookup
   is registered under the program it calls, not under the controller (lines
   23-24); this is the deliberate shared-authority pattern for the shared
   program object (see BR-01, section 9);
4. stops immediately if SGM580 does not return cancel code `'OK'` (line 25);
5. calls `SFC742` with three parameters: the internal (JDA) user number
   returned by SGM580, franchise id 0 and store/school **1** (line 31).

**No batch job is submitted.** The controller contains no `SBMJOB`, no
`MSGJOBQ`, no job-queue lookup and no work-member handling: the whole module
runs interactively in the caller's job, and all database work happens inside
the same job.

The controller also declares variables it never uses (`&ITMYM`, `&INCNTR`,
`&NAME`, `&CMD`, and `&USRLVL` which is only an SGM580 output) -- dead
declarations, no behaviour.

## 3. User Stories

Summarised here; the full stories are embedded verbatim in the Complete
Functional Specification (section 9):

- **US-01** As a satellite school administrator, I want to see only the
  satellite classes I am entitled to and that are still active, so that my
  list is short and trustworthy.
- **US-02** As a satellite school administrator, I want to narrow the list by
  franchise, by class number (from a given number onwards) or by course unit
  code.
- **US-03** As a satellite school administrator, I want to see how many
  monthly count records a class already has for this month before I add one.
- **US-04** As a satellite school administrator, I want to mark several
  classes with X and record them all with one Enter.
- **US-05** As a satellite school administrator, I want to add one class
  directly by class number with F9.
- **US-06** As a satellite school administrator, I want the screen to refuse a
  half-typed selection (unknown franchise, unknown course unit code, a mark
  that is not X) and to change nothing when it does.
- **US-07** As a supervisor, I need the module to be closed to users whose
  access level is below the minimum, and to classes of franchises they are not
  registered for.

## 4. Business Rules

### BR-01 -- Only authorised school users reach the screen
`SFC742C2` calls `SGM580` (user group `'SCH'`, `MINLVL = 1`, `PRGNM =
'SFC742'`). SGM580 resolves the AS/400 profile in the user master MENUPRF,
requires a school-user record (SCHUSR), requires a set access level (SCHUAL)
and compares it with the program access level for `SFC742` (SCHPAL) or with
the minimum level. Anything other than cancel code `'OK'` and the panel is
never called (SFC742C2.CLP lines 22-25; staged SGM580.rpg lines 32-141).
**Cross-naming note:** the controller is named `SFC742C2` but passes
`'SFC742'` as the program name, so the authority check is keyed to the RPG
program, not to the controller.

### BR-02 -- The hand-over to the panel is exactly three numbers
`CALL PGM(SFC742) PARM(&INNBR &FID &STR)` (line 31): the internal user number
produced by SGM580 (`INNUMB`, 5 digits), the franchise id (`FID`, 3 digits,
0 = "all franchises") and the store/school code (`SCHSTR`, 3 digits, **1 =
Satellite** for this controller; the twin S673 controller passes 100 =
Licensee). These three values, not screen fields, decide the scope of the
list (SFC742.RPG *ENTRY PLIST lines 40-43; change note line 19).

### BR-03 -- The module is a marking screen, not a keyed-entry form
`SFC742` opens every business file **input only** (F-specs lines 24-32 are
all `IF` = input, full procedural). It never issues WRITE/UPDATE/DELETE
against a business file. The only records it touches are subfile display
records. All business updates are performed by the called programs SFC741 and
SFC738 (BR-19, BR-21).

### BR-04 -- A class is listed only if the user is registered for its franchise
For every candidate class row the program chains the user-authority file
`SFRUAL` with the key list `KUAL1` = (internal user number, class's franchise
id `SFCLID`); a miss skips the row silently -- no message, the row simply
never appears (SFC742.RPG lines 226-228, 245-248). The same (user, franchise)
key pattern is used by the staged sibling programs SFC781 (satellite monthly
data generate, KUAL1 = INNUMB + franchise) and SFC712 (licensee/satellite
monthly check list), which corroborates the key meaning.

### BR-05 -- Only active classes are listed
Rows whose class status `SFCSTS` is not `'A'` are skipped (lines 249-251,
change marker 23015; prologue note "220115 TAYLH Skip class Sts<>'A'"). The
equivalent test is commented out earlier in the same routine (lines 241-243).
Because of the order of the two tests, the later "grey out and protect the X
box of a non-active class" logic (indicator 14, lines 253-256 with DSPF lines
20-22) is **unreachable dead code**: a non-active row never reaches it.

### BR-06 -- Only classes of the caller's store are listed
When `SCHSTR` is not zero the row must have school `SFCLOC` equal to it,
otherwise it is skipped (lines 263-266). For S685 that constant is **1
(Satellite)**, so the screen is a satellite-only list; the school number is
shown in red in the list (DSPF line 30). The same display file is shared with
S673, where the constant is 100 (Licensee).

### BR-07 -- An entered franchise must exist in the franchise master
If `FID` is not zero, it is chained in `SFCMST`; not found gives
"Franchise ID not exits, please check !" (ERR,5) and the franchise field is
highlighted (indicator 22) (lines 111-121). On a hit the franchise
description `SFFRDS` is placed next to the field (FNAME, DSPF line 98). Row
filtering by franchise follows at lines 258-261 (`FID` must equal `SFCLID`).

### BR-08 -- Franchise id may be left blank
`FID = 0` skips both the master check and the row filter, i.e. "all
franchises in store 1 that this user is entitled to". The message "Franchise
ID must not be blank !" (ERR,2) exists in the message list but is never
raised (dead message).

### BR-09 -- The franchise/school combination is checked only for a full pair
The franchise-school file `SFCSTR` is chained with the key list `KEYS1`
= (franchise id, store) **only when both are non-zero** (lines 126-128). A
miss gives "School/School not exist, please check !" (ERR,4). On a hit the
school description `SFLOCD` is moved into `SCHNAM`, which is **never
displayed** -- no screen field of that name exists (dead computation, see
section 23 of the functional specification). Because the store constant 1 is
always non-zero for this module, this check is active whenever the operator
types a franchise id.

### BR-10 -- A course unit code must exist -- and it is matched by short name
When the search field `CRSCDE` is not blank it is chained in `SGMCCUL1`; not
found gives "Course Unit Code is not exist, please check !" (ERR,6) with the
field highlighted (indicator 24) (lines 136-143). `SGMCCUL1` is the logical
over the Course Unit Master `SGMCCU` **keyed on `SGUSNM`, the 8-character
short name** (staged SGMCCUL1.LF: `K SGUSNM`), so the "CrseUnitCode:" field
takes the course unit *short name*, not the 6-digit course unit number.
Matching for row selection is exact: a row is kept only when `SFCRSE` equals
`CRSCDE` (lines 268-271).

### BR-11 -- The "Course Unit No" box on the screen is never filled
`CRSU#` (6Y 0, red, DSPF lines 108-109) is a display-only field that no line
of the program writes; it stays blank on every display, including after a
successful course unit lookup (BR-10) whose loaded record is not used for
anything except the existence test.

### BR-12 -- Class number search means "start from this number"
With a class number entered, the file `SFRCLS` is positioned with
`CLS# SETLL SFRCLS`, otherwise it starts at `*LOVAL` (lines 213-217); rows
whose class number is **lower** than the entered number are then skipped
(`CLS# ANDGT SFCCL#`, lines 273-277, change 180315 "If by Class#, Skip if
Class# < Input Class#"). The screen labels the field "ClassNumber:" with the
green prompt "Start From:" (DSPF lines 104-116).

### BR-13 -- Exactly one page of 13 rows is loaded per pass
`SCRNSZ` is 13 (line 84) and the load stops when 13 rows have been written
(`SCRCTR CABGE SCRNSZ`, line 328); a page-full exit stops reading the file at
the last displayed row so nothing is lost. The Roll-Up key (available only
while the file still has rows: `N55 ROLLUP(03)`, DSPF line 54) calls the load
routine again, which continues from the saved file position and appends the
next 13 rows (lines 155-158, 230, 338-340). `SFLSIZ` is 14 / `SFLPAG` 13
(DSPF lines 51-52).

### BR-14 -- Changing a search field reloads the whole list
The control format carries `CHANGE(02)` (DSPF line 55); when indicator 02 is
on the program clears the subfile and re-runs the load from the first
matching row, then redisplays (lines 149-152 via `NEWOPT`, lines 205-220).
Because the load clears the subfile, any `X` marks the operator had typed but
not yet submitted are discarded on this path.

### BR-15 -- The month is never chosen by the user
At start-up the program obtains the system date with century (`DAT508` ->
`SCDATE`, displayed DD/MM/YYYY), converts DMY to YMD (`DAT507`) and keeps the
first six digits as `CURYM` = **YYYYMM of the current system month**
(lines 70-82). There is no month field on the screen and no parameter to
override it, so the module can only ever work on the current month.

### BR-16 -- ClsCurr is the number of monthly records already booked for the class this month
For every displayed row the program counts records of the monthly
class-count file `SFRDTLL1` with key list `KEYDTL` = (class number `SFCCL#`,
`CURYM`) using SETLL/READE and displays the count in green as `CURCNT`
(lines 55-57, 314-321; DSPF lines 39-42). It is a "what is already in"
indicator, not a total.

### BR-17 -- Teacher name depends on the class teacher type
If the hidden class teacher-type field `SFCTTY` is `'1'`, the teacher number
`SFCTCH` is chained in the Teacher Master `STCMST` and the name is built as
first-name/surname plus the first letter of each of the two remaining name
parts (`STFNAM + STLNAM:1 + STONAM:1`) (lines 300-306). For any other type
the hidden field `SFCGME` is treated as a membership number in the Web
Member file `ECMMBR` and `EMBNAM` is displayed (lines 308-309). Both targets
are truncated to the 14-character display field `TNAME`. What `SFCTTY`
values other than '1' mean: "Unable to determine from source code."

### BR-18 -- A mark must be X or nothing -- and one bad mark stops everything
After Enter the program scans the **changed** subfile records
(`SETOF 99` / `READC`, lines 165-178). A changed record whose `SEL` field is
neither blank nor `'X'` produces "Please select by 'X' only !" (ERR,1), the
subfile scrolls to that row (`Z-ADD RRN SFSTRT`), the row is re-written with
the mark box highlighted (indicator 21), and control returns to the top of
the loop. **No class is processed at all** in that pass -- validation is
all-or-nothing (lines 168-175).

### BR-19 -- Enter then adds every marked class, one call each
Once all changed rows are clean, the program loops over the displayed rows
1..`SAVRRN`, chains each row (`XRRN CHAIN SCRN2`) and, for every row still
marked `X`, calls `SFC741` with (internal user number, class number), clears
the `X`, refreshes that row and continues (lines 180-194). Order is strictly
top-to-bottom of the displayed page. What `SFC741` writes is "Unable to
determine from source code."; the screen legend names it
"AddMonthlyClassCount".

### BR-20 -- Clearing the X before Enter is the only undo
Nothing in this module deletes a monthly count. A mark that has not yet been
submitted can be removed by blanking the `X` (a changed row with a blank `SEL`
passes BR-18 and is not picked up by BR-19). After the call to SFC741 the
mark is gone and cannot be reversed here.

### BR-21 -- F9 (Cmd 09) adds a new class by number
`*INKI` triggers `CALL 'SFC738'` with (internal user number, the
ClassNumber screen field, passed by reference so SFC738 may change it), then
the list is rebuilt with `NEWOPT` (lines 104-109; DSPF line 56 CF09, legend
"Cmd 09 = AddNewClass"). SFC742 performs **no validation of the class number
before this call** -- with a blank field it calls SFC738 with 0. The
behaviour of SFC738 is "Unable to determine from source code."

### BR-22 -- There is no change path and no delete path
No function key, no column and no command on this screen updates or deletes
an existing class row or an existing monthly count record; the program's only
output operations are subfile WRITE/UPDAT. Where the correction of a wrongly
added monthly count happens: "Unable to determine from source code."

### BR-23 -- Screen captions come from the shared menu-control file
`MENUCTL` is opened, chained with key **1** and closed once at start-up; the
retrieved `CTLCTR` (top line, DSPF line 66) and `CTLSCR` (footer, DSPF line
122) caption texts are then re-used on every display (lines 64-66).

### BR-24 -- Function keys are exactly F1 (return) and F9 (add new class) -- and the title still says "Licensee"
The display file enables `CF01` and `CF09` and codes `CHANGE(02)` and
`ROLLUP(03)`; the program tests *INKA (F1), *INKI (F9), indicator 02 and
indicator 03 only (DSPF lines 53-56; RPG lines 99, 104, 149, 155). The legacy
legend "Cmd 01 = Return" therefore means **F1**. Indicators 21-26 are
cleared on every pass by `MOVEA '000000' *IN,21` (line 93). Because the
display file is shared with the S673 licensee menu, the screen title literal
is "Licensee Classes Search" (DSPF line 71) even on the satellite menu -- a
cosmetic mismatch inherited from the sharing, not a data error.

## 5. Process Flow

1. Menu S685 -> `SFC742C2` -> `SGM580` (SCH, MINLVL 1, PRGNM 'SFC742');
   not 'OK' -> exit.
2. `SFC742` start-up: franchise-school lookup for the caption (unused),
   MENUCTL captions, `DAT508`/`DAT507` system date -> current month `CURYM`,
   `SCRNSZ` = 13, first `NEWOPT` load, `SFSTRT` = 1.
3. Panel loop: write the message line (SCRN3), display the list (EXFMT
   SCRN1), clear error indicators 21-26 and the error text, remember the top
   row.
4. F1 -> end. F9 -> `SFC738` + reload. Validate franchise (SFCMST),
   franchise/school (SFCSTR, only when both are non-zero) and course unit
   code (SGMCCUL1). Search-field changed -> reload. Roll-Up -> next page.
5. With rows on screen: scan changed rows for an illegal mark (ERR,1 stops
   the pass), then for each displayed row marked `X` call `SFC741` and clear
   the X.
6. Loop back to 3 until F1.

```mermaid
flowchart TD
  A[Menu S685 calls SFC742C2] --> B[RTVUSRPRF and SGM580 with PRGNM SFC742 MINLVL 1]
  B --> C{Cancel code OK}
  C -->|no| Z[End - nothing runs]
  C -->|yes| D[CALL SFC742 with user no, franchise 0, store 1]
  D --> E[MENUCTL captions, DAT508 and DAT507 set current month, first load]
  E --> F[Display satellite class list]
  F --> G{Key or Enter}
  G -->|F1| Y[Return, LR on]
  G -->|F9 Cmd 09| H[CALL SFC738 with user no and class number]
  H --> R[Clear and reload list] --> F
  G -->|Enter| K{Franchise id valid}
  K -->|no| M1[Message ERR 5 and redisplay] --> F
  K -->|yes| L{Franchise and store pair known}
  L -->|no| M2[Message ERR 4 and redisplay] --> F
  L -->|yes or franchise blank| N{Course unit code known}
  N -->|no| M3[Message ERR 6 and redisplay] --> F
  N -->|yes or blank| O{Search field changed}
  O -->|yes| R
  O -->|no| P{Roll up pressed}
  P -->|yes| Q[Append next 13 rows] --> F
  P -->|no| S{Every changed mark is X or blank}
  S -->|no| M4[Message ERR 1, scroll to row, nothing added] --> F
  S -->|yes| T[For each row marked X call SFC741 and clear the mark]
  T --> F
```

## 6. Validation Rules

| # | Field / condition | Rule (source) | Message / indicator |
|---|---|---|---|
| V1 | Entry | SGM580 must return cancel code 'OK' | SGM580 messages; program not called |
| V2 | Franchise ID | when not 0, must exist in SFCMST | ERR,5 / indicator 22 |
| V3 | Franchise + school | when **both** non-zero, must exist in SFCSTR | ERR,4 / indicator 23 (highlights ClassNumber) |
| V4 | CrseUnitCode | when not blank, must exist in SGMCCUL1 (short name key) | ERR,6 / indicator 24 |
| V5 | Mark column | every changed row must be 'X' or blank | ERR,1 / indicator 21 on that row |
| V6 | Class number | rows below the entered number are skipped ("start from") | silent filter |
| V7 | Class status | only status 'A' rows are listed | silent filter |
| V8 | Franchise / school of a row | must equal the entered franchise and the constant store 1 | silent filter |
| V9 | Course unit of a row | must equal the entered code | silent filter |
| V10 | Row authority | (user number, row franchise) must exist in SFRUAL | silent filter |
| V11 | Class number for F9 | **not validated by this program** before SFC738 | none |

There is no mandatory-field rule anywhere on the panel: every filter may be
left empty, in which case the list is "all active satellite classes of store 1
that this user is entitled to".

## 7. Data Entities

| Business entity | Physical file | Key / access here | Role in this module |
|---|---|---|---|
| Franchise class (satellite rows) | SFRCLS | input, sequential read from a SETLL position | the list of classes (status, dates, teacher refs, school, franchise, course unit) |
| Monthly class count | SFRDTLL1 (logical; physical presumed SFRDTL by the family naming convention -- neither DDS staged) | SETLL/READE on (class number, YYYYMM) | counts records already booked for the class this month (ClsCurr) |
| User franchise authority | SFRUAL | CHAIN on (user number, franchise id) | decides which class rows the user may see |
| Franchise / licensee | SFCMST | CHAIN on franchise id, field SFFRDS | validates the franchise field, shows its description |
| Franchise school | SFCSTR | CHAIN on (franchise id, store), field SFLOCD | validates the pair; description read into an unused field |
| Course unit | SGMCCUL1 over SGMCCU | CHAIN on the 8-char short name SGUSNM | validates the course unit code field |
| Teacher | STCMST | CHAIN on teacher number, names STFNAM/STLNAM/STONAM | teacher name when class teacher type = '1' |
| Web member | ECMMBR | CHAIN on membership number EMBNUM, name EMBNAM | teacher name for other class teacher types |
| Menu control | MENUCTL | CHAIN record 1 (OPEN/CHAIN/CLOSE) | header and footer caption text |
| User master | MENUPRF | used by SGM580, not by SFC742 | resolves the internal user number handed to SFC742 |
| Screen | SFC742FM (SCRN1/SCRN2/SCRN3) | EXFMT/WRITE/UPDAT/CHAIN/READC | the list panel (not a data entity) |

Field-level detail is in the functional specification, section 12.

## 8. External Interfaces

| Interface | Direction | Purpose |
|---|---|---|
| SGM580 | Out (CALL, via CLP) | School-user authorization; returns the internal user number used as INNUMB |
| SFC741 | Out (CALL) | "AddMonthlyClassCount": called once per X-marked class with (user number, class number); **source not staged** |
| SFC738 | Out (CALL) | "AddNewClass": called on F9 with (user number, class number); **source not staged** |
| DAT508 | Out (CALL) | system date with century (DDMMYYYY) for the screen and for the current month |
| DAT507 | Out (CALL) | date format conversion (DMY<->YMD), used once at start-up plus three times per displayed row |

No printer file, no job submission, no data queue, no OVRDBF and no work
member are involved: the module has no batch side at all.

## 9. Security and Authorization

- **Entry gate**: SGM580 with user group `'SCH'`, `MINLVL = 1` and program
  name `'SFC742'`. The user must exist in MENUPRF, must be a school user
  (SCHUSR), must have an access level (SCHUAL) and must meet the program
  access level registered for `'SFC742'` in SCHPAL (or MINLVL when no program
  row exists). Failure leaves cancel code 'NO' and the CLP exits without
  calling the panel.
- **PRGNM / cross-naming**: `SFC742C2` passes `'SFC742'` -- the controller's
  own name is SFC742C2, so the value is the name of the *called program*,
  not of the entry point. This is the deliberate shared-authority pattern:
  one SCHPAL row for `'SFC742'` covers both the S673 and the S685 menus. It
  should not be "fixed" to `'SFC742C2'` without also updating the SCHPAL
  master, or the satellite menu would lock out every user who is
  authorised today.
- **Data gate**: per class row, via SFRUAL (user number, franchise id). A row
  whose franchise the user is not registered for is skipped silently, so the
  operator never learns that it exists (BR-04).
- The entered franchise value itself is **not** checked against SFRUAL. It is
  only checked against the franchise master; the row-level filter and the
  row-level authority check are what keep the user inside their scope.
- Directly calling `SFC742` without the controller (bypassing the menu)
  skips the SGM580 gate but leaves INNUMB = 0, which in turn makes the SFRUAL
  row check fail for every row -- the panel then lists nothing.

## 10. Error Messages

Messages are the in-program error array ERR (E-spec line 35; the six message
texts are the trailing source lines 356-361 with their error-indicator
numbers in columns 71-72). They are written to the 60-character red ERROR
line of SCRN3 (DSPF line 128).

| Ref | Text (verbatim) | Raised when |
|---|---|---|
| ERR,1 | Please select by 'X' only ! | a changed mark is neither blank nor 'X' (line 170) |
| ERR,2 | Franchise ID must not be blank ! | **never raised -- dead message** |
| ERR,3 | School/School must not be blank ! | **never raised -- dead message** |
| ERR,4 | School/School not exist, please check ! | franchise+store pair not in SFCSTR (line 131) |
| ERR,5 | Franchise ID not exits, please check ! | franchise not in SFCMST (line 117) -- the typo "not exits" is in the source |
| ERR,6 | Course Unit Code is not exist, please check ! | code not in SGMCCUL1 (line 139) |

SGM580 (which runs before the panel) can display its own messages from its
own screen file: "School User not exist !", "Access Level is lower than Min
Access Level !", "User Access Level not being set !", "Program Access Level
is needed !".

## 11. Known Gaps and Business Risks

1. **The two programs that do the actual work are not staged.** SFC741 (add
   monthly class count) and SFC738 (add new class) are called by this module
   and are nowhere in the staged sources: what they validate and write is
   "Unable to determine from source code." This module cannot be re-built or
   re-tested without them.
2. **No business file definition is staged** for SFRCLS, SFRDTL/SFRDTLL1,
   SFRUAL, SFCMST or SFCSTR. Every field statement in this document is based
   on the field names used by this program (and, where noted, corroborated
   by sibling programs), not on the DDS.
3. **Month is fixed to "today's month" (BR-15).** A back-dated or early entry
   for next month cannot be made from this screen; the only remedy is to run
   it on the right day or to change the job date.
4. **Displayed counts go stale after an add (BR-19).** After SFC741 runs,
   the row is re-written with the count that was read *before* the call;
   only a reload (change a search field) recomputes ClsCurr. Double-marking
   the same class in one pass is not possible, but marking it again after a
   stale display is.
5. **No confirmation, no summary and no error handling around the adds.** If
   SFC741 escapes on row 3 of 10, rows 1-2 are already done, rows 3-10 are
   not, the marks are lost and the operator sees an escape message. The CLP
   has no monitor either.
6. **Indicator mismatch (BR-09)**: the school error ERR,4 highlights the
   *ClassNumber* field (indicator 23 in the DSPF belongs to CLS#), while
   ERR,6 correctly highlights the course unit field. A user is pointed at the
   wrong field.
7. **Two dead messages** (ERR,2, ERR,3) and a dead subroutine (`GETFRC`,
   lines 346-351, never called -- its body duplicates the start-up school
   lookup), a dead key list (`KEYCLS`, lines 51-53, used only by a
   commented-out READE), a dead field (`SCHNAM`, never displayed), an unused
   `TIME` result (`TTIME`, the screen uses the DDS TIME reserved word) and an
   unreachable status-guard block (indicator 14). All are documented in
   section 23 of the functional specification.
8. **Screen field "Course Unit No" (CRSU#) is never written** (BR-11), and
   the "CrseUnitCode:" field is really a short-name lookup (BR-10) -- both
   are usability traps for the operator.
9. **Second and later pages write subfile record numbers beyond SFLSIZ(0014)**
   (13 rows per page, RRN set explicitly before each WRITE). The OPM runtime
   behaviour of those writes -- overwrite of the oldest records or rejection
   (indicator 54 is not coded) -- cannot be established from the staged
   sources. "Unable to determine from source code."
10. **Menu number is not provable** from the module itself, and the meaning
    of class teacher types other than '1' (BR-17) is not either.
11. **Shared-screen cosmetics (BR-24):** the satellite menu shows the title
    "Licensee Classes Search" because the display file is shared with S673;
    there is no satellite-specific text anywhere in SFC742FM.

## 12. Considerations for Modernisation

- Keep the three-value contract (user number, franchise, store) as an
  explicit "scope" parameter object; the Licensee/Satellite split (100 / 1)
  should become a named enum rather than a magic number in a CL.
- Make the month an explicit, validated parameter (default current month)
  instead of a hidden system-date derivation -- that alone removes the
  biggest operational constraint (risk 3).
- Fold SFC741/SFC738 into one documented "record monthly class count"
  service with a per-row result so that a partial run can be reported and
  retried (risks 1, 5).
- Return the refreshed count with the add so the list never shows stale
  numbers (risk 4), and confirm the batch of marks with a count summary
  before writing.
- Repair the indicator mismatch (risk 6), delete the dead messages, the dead
  subroutine, the unused key list and the never-written Course Unit No
  field.
- Enforce the mark domain on the field itself (valid value list
  'X'/blank) rather than by a post-hoc error scan.
- Row-level entitlement (SFRUAL) should become a query predicate on the
  list, not a silent per-row skip, so that "no rows" and "not entitled" can
  be told apart.
- If the satellite menu is ever split from the licensee menu, the shared
  display file title should become store-aware (risk 11).

## 13. Modification History

| Date | Change |
|---|---|
| 18/07/2011 | Program created (Tee Chong Hong): "View from Class Detail and Create Monthly Franchise data". |
| 31/12/2013 | Tee Chong Hong: added SEARCH by Class# (the ClassNumber field path). |
| 22/01/2015 (source note 220115) | TAYLH: skip class status not 'A'. |
| 18/03/2015 (source note 180315) | If searching by class number, skip classes below the entered number; page loop re-worked with an explicit row counter. |
| 17/04/2015 (source note 170415) | TAYLH: check user authority to access class (the SFRUAL chain, key list KUAL1). |
| 11/12/2015 (source note 111215) | TAYLH: pass in school -- Licensee = 100, Satellite = 1 (the SCHSTR parameter; the S685 controller SFC742C2 supplies 1). |
| 19/05/2016 (source note 190516) | TAYLH: add fields in SFRCLS. |
| 2026-12-20 | This reverse-engineered Business Rules Wiki generated from the staged sources (SFC742C2.CLP 33 lines, SFC742.RPG 361 lines, SFC742FM.DSPF 130 lines); ASCII only, no rendered images. |
