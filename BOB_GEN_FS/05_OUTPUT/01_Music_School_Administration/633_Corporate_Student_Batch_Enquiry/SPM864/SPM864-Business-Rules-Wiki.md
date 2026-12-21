# Corporate Student Batch Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S633 | Primary Program: SPM864 | Controller: SPM864CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Corporate Student
Batch Enquiry** module (menu S633). The module is a read-only enquiry that lists the
corporate sponsor student records (corporate student batches) for a given corporate
batch number or a given sponsoring customer, showing the customer number, the
customer display name and the batch number of each matching sponsor record.

The content is derived strictly from the staged source:

- `SPM864CL.CLP` (controller, 14 lines)
- `SPM864.RPG` (main program, 408 lines)
- `SPM864FM.DSPF` (display file, 8 record formats: SCRN1, SCRN2, SCRN3, SCRN4,
  SCRN5, SCRN6, SCRN7)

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
13. Staged Source Marker Interpretation (corrected)

## 1. System Overview

**Corporate Student Batch Enquiry** is an enquiry module of the Music School
Administration System. Corporate (sponsor) customers sponsor students for classes;
each sponsorship is recorded as a corporate sponsor student record carrying the
corporate batch number, the sponsoring customer number, the sponsored student number
and the sponsored class number.

A school or administrative user:

1. Arrives at the module from the menu. The menu (via the controller) may pass a
   corporate batch number; the mode is fixed to "enquiry".
2. If a batch number was passed, the module opens in **batch number search mode**
   with that batch pre-filled; otherwise it opens in **customer number search
   mode**. In either case the list is **empty on first display** -- a load runs
   only when the user performs a search.
3. In customer number search mode, the user enters a customer number (or customer
   search input) and presses the **Search Customer** command. The system runs the
   standard customer search program; if a customer is found, the customer number is
   added to the entry field and the list is loaded with that customer's sponsor
   records. The search can also be re-run on entry (change command), on a
   search-key switch (toggle or key pick screen), or from the roll-up command.
4. The list shows the customer number, the customer display name (business name
   where present, otherwise the personal name) and the batch number of each matching
   record.
5. On a list row the user can open the per-student detail enquiry ('I') or, when
   the module runs in method mode for the parent module S629, select a row's batch
   number and return it ('X').
6. The user leaves with the Return command. The module updates nothing.

Staged source note (corrected): an earlier revision of this document misread the
`-` change markers in columns 1-5 of the staged RPG listing as comment markers and
described the selection/detail/toggle/change/roll-up code as commented out. The
staged program contains **no commented-out code**; all of the interactive features
are active (see section 13).

## 2. How to Access This Module

- Menu S633 "Corporate Student Batch Enquiry" calls controller program **SPM864CL**.
- The controller declares a batch number variable (initial value zero) and a mode
  flag initialised to 'I' (enquiry), calls program **SPM864** with those two
  parameters, and ends. The controller performs **no authorisation call** (no
  SGM580, no GETUSR, no user profile retrieval) and no other processing.
- Program SPM864 resolves the user's internal user number from the menu user
  profile, loads the session banner data (system date, control centre text), selects
  the initial search key, and then runs the interactive enquiry screen. The list is
  not pre-loaded: the first display shows an empty list, and the list is loaded by
  the search commands. (The parent module S629, SPM863, also calls SPM864 directly
  with a batch number and mode 'M'.)
- Access is therefore enforced by the calling menu and by IBM i object authority on
  the controller program; the in-program school authority check (SGM527) filters
  list rows (section 9).

## 3. User Stories

Full stories with acceptance criteria are in `SPM864-User-Stories.md`.

- US-001 | Be started from the menu with a batch number pre-filled or a clean start
- US-002 | Have my internal user identity resolved for the school authority filter
- US-003 | Search sponsor records by customer number with customer search support
- US-004 | See which search key is active, switch it, and be blocked from the inactive field
- US-005 | See the list of matching corporate sponsor records
- US-006 | Have records from schools I am not authorised for silently filtered
- US-007 | See the customer display name (business name, else personal name)
- US-008 | Understand how the list is loaded and bounded
- US-009 | Leave the module without changing any data
- US-010 | See the session banner (date, time, control centre, search key)
- US-011 | Open the per-student detail enquiry from a list row
- US-012 | Return the selected batch when the module runs in method mode

## 4. Business Rules

### BR-001: The Controller Passes A Batch Number And The Enquiry Mode, And Does Nothing Else
The controller declares a batch number (numeric, initially zero) and a one-character
mode flag initialised to 'I' (enquiry), calls the main program with exactly those
two parameters, and ends. The controller creates no work files, runs no authorisation
program and performs no cleanup. The mode flag is hardcoded to 'I'; the main
program's alternate 'M' (method) behaviour (section 9, BR-012) is not reachable from
this menu entry.
Source: SPM864CL.CLP lines 7-14 (PGM, DCL &BATCH# / &FLAG 'I', CALL SPM864, ENDPGM).

### BR-002: No Entry Authorisation Exists In The Staged Entry Point
The controller contains no SGM580, GETUSR, RTVUSRPRF or other authorisation call.
Entry to the module is governed by the calling menu and by IBM i object authority
on the controller program. This is unlike sibling module S629 (SPM863, Corporate
Sponsor Student Class), which runs an explicit school authority check at entry.
Source: SPM864CL.CLP (entire program; no CALL other than SPM864).

### BR-003: The Internal User Number Comes From The Menu User Profile
At start-up the program chains the menu user profile file on the signed-in user
profile. If a profile record exists, the internal user number is taken from it;
if not, the internal user number is set to zero. This internal user number is the
identity used by the per-row school authority check (BR-008). A user with no menu
user profile record therefore runs the module with internal user number zero, and
the effect of the authority check in that state is "Unable to determine from source
code." (depends on the SGM527 result for a zero user).
Source: SPM864.RPG lines 55-57 (CHAIN MENUPRF; found: copy profile user number to
internal user number; not found: zero).

### BR-004: The Search Key Is Chosen At Entry And Can Be Switched During The Session
If the caller passed a non-zero batch number, the module opens in **batch number
search mode** with that batch pre-filled in the batch field. Otherwise it opens in
**customer number search mode** with the customer field active. The active key's
30-character description half is copied to the "Now Searching on.." field and the
inactive entry field is zeroed and protected.
The key can be switched during the session by the Toggle Search command (with
wrap-around, the counter cycles 1-2-1-2) or by the Search Key Fields pick screen
(marking a line with 'X'); each switch re-runs the search on the newly active key.
The two description halves are never written in the staged program, so the text
actually displayed is "Unable to determine from source code." (the listing tail
records the intent: half 01 = Customer Number, half 02 = Batch Number).
Source: SPM864.RPG lines 78-86 (zero batch and customer, set batch + mode if the
passed batch is non-zero, EXSR TOGGLE); subroutine TOGGLE lines 283-302 (increment,
wrap check lines 286-288 active); subroutine SETSRC lines 308-317; header note
lines 10-14 (key 01 = customer number, key 02 = batch number); listing tail lines
406-408; SPM864FM.DSPF lines 61-72 (field protect/underline by key).

### BR-005: Customer Number Search Runs Through The Customer Search Program
In customer number search mode only, the **Search Customer** command (Cmd 03) calls
the customer search program (ARR830) with the customer entry field (passed by
reference), the 'N' flag and a zeroed output indicator. If the search returns a
non-zero customer number, the returned number is **added** to the customer entry
field and the list is re-searched and loaded immediately. If the search returns
zero (no match), the screen is simply redisplayed and the user may try again. The
command prompt is shown on screen only while customer number search mode is
active; in batch number mode the same command routes to the roll-up / next-page
handler instead (re-runs the list load from the current file position).
Source: SPM864.RPG lines 107-118 (Cmd 03 DO block: CALL ARR830; non-zero -> add
customer to entry field, NEWOPT, redisplay; zero -> redisplay); lines 143-146
(batch-mode fall-through to the list-load handler); SPM864FM.DSPF line 96 (Cmd 03
prompt displayed in customer mode only).

### BR-006: The List Is Built By Sequential Reading From The Sponsor Student File
The list source is the corporate sponsor student file. In batch number mode the
file is positioned at the requested batch number and read sequentially. In customer
number mode the file is read through its customer-number-keyed logical file,
positioned at the requested customer number and read sequentially. Each accepted
record becomes one list row: customer number, customer display name and batch
number.
Source: SPM864.RPG subroutine NEWOPT lines 196-199 (SETLL by batch, or by customer
via the customer-keyed logical); subroutine LDSFLE lines 211-234 (sequential READ
per mode); lines 252-253 (copy customer and batch to the display fields).

### BR-007: Duplicate-Row Skipping Differs By Mode, And Batch Mode Includes Later Batches
Batch number mode skips a candidate row whenever its batch number equals the batch
number of the last accepted row. Because the file is read sequentially from the
requested batch, the practical effect is that the list contains **at most one row
per batch number**, and it includes rows of the requested batch followed by rows of
successive higher batch numbers until the file is exhausted (the row counter does
not stop the read -- see BR-010). The business intent of this behaviour for a
module called "batch enquiry" is "Unable to determine from source code."; it is
documented here exactly as the code behaves.
Customer number mode skips a candidate row only when both the customer number and
the batch number equal the last accepted row's pair; all other rows of the customer
are loaded (up to the subfile capacity).
Source: SPM864.RPG subroutine LDSFLE lines 215-223 (batch mode: skip when batch
equals last accepted batch) and lines 224-234 (customer mode: skip only on exact
customer + batch duplicate); NEWOPT lines 187-188 (last-accepted variables reset to
zero at each search).

### BR-008: Rows Are Silently Filtered By School Access Authority
For every candidate row, the program chains the class master on the row's class
number. If the class is found, the program runs the school access authority check
(program SGM527) with the internal user number (BR-003) and the class's school
number; if the result is not 'Y' (authorised), the row is skipped **silently** --
no message is shown. If the class number is not found in the class master, the row
is kept **without** any authority check. The filtering is per row and produces no
user-visible explanation.
Source: SPM864.RPG subroutine LDSFLE lines 236-247 (CHAIN SGMCLS; not found: keep;
found: CALL SGM527 with internal user and class school; result not 'Y': skip).

### BR-009: The Customer Display Name Is Business Name, Else Personal Name, Else Blank
For each accepted row the program chains the customer master on the row's customer
number. If found and the customer's business name is not blank, the business name
is shown. If found but the business name is blank, the personal name is built by
the name-combination program (ARR004) from the customer's first, last and maiden
name parts and shown. If the customer number is not found in the customer master,
the name is left blank on the row.
Source: SPM864.RPG subroutine LDSFLE lines 255-268 (CHAIN ARCUST; business name
present: use it; blank: CALL ARR004 with name parts; not found: name stays blank).

### BR-010: The List Load Reads To End Of File; The Subfile Capacity Bounds What Is Stored
The list page size counter is set to 10 (line 68). After each row is written the
counter is compared with the page size (line 270); when it reaches 10 the program
returns to the read (the comparison does **not** stop the load), so a search reads
the list source to end of file and writes every accepted row to the subfile. The
display file declares the subfile to hold **11 rows** with a **10-row display
page**, so up to 10 rows are shown on one screen. The roll-up command on the
control format is program-controlled (it sets the indicator that drives the
roll-up / next-page handler, and Cmd 03 in batch mode routes to the same
handler): it re-runs the list load from the current file position, and because the
first load already reached end of file, such a re-run adds no rows and has no
visible effect (only the internal offset counters are adjusted, saturating at
9999). Whether the single extra subfile row beyond the 10-row display page (if
ever present) is reachable, and what happens when the accepted rows exceed the
declared 11-row subfile capacity, are both "Unable to determine from source
code."
Source: SPM864.RPG line 68 (page size set to 10); lines 249-250 (row counter
incremented per accepted row); line 270 (page-size comparison returns to the read
tag); lines 273-275 (end-of-file: start/save counters updated); lines 143-146
(roll-up / next-page DO block, active); SPM864FM.DSPF lines 22-29 (SFLSIZ 11,
SFLPAG 10, ROLLUP and CHANGE defined on the control format).

### BR-011: Row Selection Returns The Batch (Method Mode) And Opens The Detail Enquiry
When the list is not empty, the program reads the changed subfile row and loops
over changed rows. For each changed row:
- **'X' (method mode only):** the row's batch number is added to the batch
  parameter and the program ends, returning control to the caller with the updated
  parameter (the parent module S629 zeroes its copy before calling, so the
  returned value is the selected row's batch number).
- **'I' (all modes):** the selection flag is cleared, the row is updated, and the
  detail enquiry opens: the detail screens ("Corporate Sponsor Student Details",
  subfile of 15 rows / 14 per display page) show the selected row's batch,
  customer and name as the header plus one subfile row per sponsor record of that
  batch (student #, student name via the student master and the name-combination
  program, school number and course unit via the class master and course unit
  master). The Return command on the detail screen goes back to the list.
- **Any other non-blank character:** cleared and the row is updated (no action).
The detail load has no page limit of its own (it reads the batch's records to end
of file); what happens when a batch's records exceed the 15-row detail subfile
capacity is "Unable to determine from source code."
Source: SPM864.RPG lines 153-175 (SETOF 99, READC of the changed row, the selection
DO block lines 155-173 all active, including 'X' lines 158-162 and 'I' lines
163-167); subroutine DSPDTL lines 348-357; subroutine LDSFL2 lines 361-404;
SPM864FM.DSPF lines 11-13 (SEL field), 93-99 (X/I prompts), 148-220 (detail
formats SCRN5/SCRN6/SCRN7).

### BR-012: Method Mode ('M') Is Driven By The Parent Module S629; The Menu Runs Enquiry Mode
If the module is called with mode 'M' (method) instead of 'I' (enquiry), the
display file data check makes an entry required in the selection cell of changed
rows and the 'X' = Select prompt is shown; selecting a row with 'X' adds the row's
batch number to the batch parameter and ends the program, returning it to the
caller (BR-011). The parent module S629 (SPM863, Corporate Sponsor Student Class)
is the method-mode driver: it zeroes its batch variable, calls SPM864 with the
batch and 'M', and uses the returned batch (the parameter is passed by reference).
Because the menu controller hardcodes 'I', method mode is not reachable from this
menu entry, and no batch number is ever returned to the controller (the controller
does not read the parameter after the call).
Source: SPM864.RPG lines 88-91 (mode 'M' sets the selection indicator); lines
158-162 (active 'X' selection that adds the row batch to the batch parameter and
ends); SPM864FM.DSPF line 12 (SEL field data check on that indicator), line 93
('X' = Select prompt on that indicator); SPM864CL.CLP lines 9-12 (flag initialised
to 'I'; parameter not read after the call); SPM863.RPG lines 88-92 (parent call
with the batch zeroed and flag 'M').

### BR-013: The Module Is Read-Only; Return Ends The Session
The program opens every database file for input only; no record is written,
updated or deleted anywhere in the staged code. The Return command (Cmd 01) ends
the program at any point.
Source: SPM864.RPG lines 15-26 (all file specifications input-only, update capable
but never written); line 104 (Cmd 01 -> end); lines 177-179 (end of program).

### BR-014: The Session Banner Shows Date, Time, Control Centre And The Active Search Key
The entry screen banner shows the system date (with century, obtained from the DATE10
program), the time of day, the control centre text from the menu control file
(control record key '1', chained once at start-up), the "Now Searching on.."
description of the active search key, and the starting position of the list.
Source: SPM864.RPG lines 60-66 (OPEN/CHAIN/CLOSE MENUCTL; CALL DATE10), line 97
(control text screen written before each display); SPM864FM.DSPF lines 39-56
(banner fields and labels).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S633 Corporate Student Batch Enquiry] --> B[Controller SPM864CL, no auth call]
    B --> C[Call SPM864 with batch number and mode flag I]
    C2[Parent module S629 SPM863] -.-> C3[Call SPM864 with batch number and mode flag M]
    C3 --> D
    C --> D[Resolve internal user number from menu user profile, zero if absent]
    D --> E[Load menu control banner, system date, page size 10]
    E --> F{Batch number passed as non-zero}
    F -- yes --> G[Batch number search mode, batch field pre-filled]
    F -- no --> H[Customer number search mode]
    G --> J[Screen 1, Corporate Sponsor Student Batch Search, list empty]
    H --> J
    J --> K{User action}
    K -- Cmd 01 Return --> Z[End program, nothing updated]
    K -- Cmd 03 Search Customer, customer mode --> L[Customer search program ARR830]
    L --> M{Customer number returned non-zero}
    M -- no --> J
    M -- yes --> N[Add customer to entry field, search and load list]
    N --> J
    K -- Cmd 02 Change --> P[Re-run search, position file, load list]
    P --> J
    K -- Cmd 05 Toggle Search --> P
    K -- Cmd 04 Search Key Fields --> Q[Key pick screen SCRN4]
    Q -- key marked X --> P
    Q -- Cmd 01 or other --> J
    K -- Roll-up key, or Cmd 03 in batch mode --> O[Re-run list load from file position]
    O --> J
    J --> S{Any rows loaded}
    S -- no --> J
    S -- yes --> T[Read changed subfile row]
    T -- X, method mode only --> V[Add row batch to batch parameter, end program]
    T -- I --> W[Detail enquiry SCRN5/6/7, Cmd 01 returns to list]
    W --> J
    T -- blank or other character --> J
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | In customer number search mode, entry in the batch number field is blocked by a display file data check | Data check error (no program-defined message text; control specification not staged) |
| V02 | In batch number search mode, entry in the customer number field is blocked by a display file data check | Data check error (as above) |
| V03 | In method mode ('M'), a changed subfile row with a blank selection cell is rejected by a display file data check (method mode is driven by the parent module S629, not this menu entry) | Data check error (as above) |
| V04 | Customer search must return a non-zero customer number for the list to be reloaded; a zero result simply redisplays the screen | No message; screen redisplayed |

No further user-defined validation messages exist in the staged source (the staged
RPG is a compiled listing without a control specification section, so any declared
messages are "Unable to determine from source code.").

## 7. Data Entities

Business names; physical file names in parentheses:

- Corporate Sponsor Student Record (SPMSPR; customer-keyed logical SPMSPRL1) --
  corporate batch number, sponsoring customer number, sponsored student number,
  sponsored class number; the list source
- Customer Master (ARCUST) -- customer number, business name, personal name parts
  (first, last, maiden)
- Class Master (SGMCLS) -- class number, school of the class, course unit of the
  class
- Student Master (SSTMST) -- student number, student name; referenced by the
  per-student detail enquiry ('I' selection)
- Course Unit Master (SGMCCU) -- course unit code, course unit name; referenced by
  the per-student detail enquiry ('I' selection)
- Menu User Profile (MENUPRF) -- signed-in user profile, internal user number
- Menu Control (MENUCTL) -- control record key '1', control centre banner text
- School Access Authority (consulted via program SGM527; the underlying file is not
  staged) -- user and school to authorised result

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM864 | SPM864CL | Main program (this module) | Available (SCSRC, staged) |
| DATE10 | SPM864 | System date with century for the banner | Available (CTLSRC) |
| ARR830 | SPM864 | Customer number search (Cmd 03) | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| ARR004 | SPM864 | Combine first/last/maiden name parts into a personal name | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| SGM527 | SPM864 | School access authority check (per list row) | Available (SCSRC, staged) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPMSPR | Read (sequential, positioned at the requested batch number; the list source in batch mode) |
| SPMSPRL1 (logical) | Read (sequential, positioned at the requested customer number; the list source in customer mode) |
| ARCUST | Read (chain by customer number; display name) |
| SGMCLS | Read (chain by class number; school for the authority check) |
| SSTMST | Read (chain by student number in the detail enquiry; student name) |
| SGMCCU | Read (chain by course unit code in the detail enquiry; course unit name) |
| MENUPRF | Read (chain by signed-in user profile; internal user number) |
| MENUCTL | Read (chain control record key '1' once at start-up; banner text) |
| SPM864FM | Display (SCRN1 entry + list control, SCRN2 list subfile, SCRN3 command text, SCRN4 key pick, SCRN5-SCRN7 detail enquiry formats -- all active) |

## 9. Security and Authorization

- Entry authorisation: none in the staged entry point. SPM864CL makes no SGM580,
  GETUSR or user-profile call; access is enforced by the calling menu and by IBM i
  object authority on the controller program (BR-002).
- School-level row filtering: for each candidate row whose class resolves in the
  class master, program SGM527 is called with the user's internal number (from the
  menu user profile, BR-003) and the class's school number. Only rows whose check
  returns 'Y' are shown; other rows are skipped silently (BR-008).
- Data access: every file is opened input-only; the module cannot modify data
  (BR-013).
- There is no additional menu-level or object-level control visible in the staged
  source beyond the above.

## 10. Error Messages

The staged source defines no user messages (the RPG is a compiled listing without a
control specification section). The only error conditions in the current build are
display file data checks:

| # | Condition | Result |
|---|---|---|
| E1 | Entry in the inactive search field (batch field in customer mode, or customer field in batch mode) | Data check error; entry rejected |
| E2 | A changed subfile row with a blank selection cell while in method mode ('M'; driven by the parent module S629, not this menu entry) | Data check error; an entry is required |

Message position is set to line 24 of the display file, and the in-position default
is changed to cursor; no message text is defined in the staged source.

## 11. Known Gaps and Business Risks

- **No entry authorisation.** The controller performs no SGM580/GETUSR check,
  unlike sibling modules of this family. Any user with menu access and object
  authority on SPM864CL can run the module; the only data-level control is the
  per-row SGM527 school filter.
- **The authority filter is silent and asymmetric.** Rows for classes not found in
  the class master pass through with no authority check, while rows for classes
  that are found are dropped without explanation when the user lacks school
  authority. Users cannot see why a row is missing.
- **Internal user number zero.** A signed-in user with no menu user profile record
  runs the module with internal user number zero; the resulting behaviour of the
  SGM527 check for that identity is "Unable to determine from source code."
- **Batch number mode shows a misleading list.** The list in batch mode contains at
  most one row per batch number and extends into successive batch numbers beyond the
  requested one (BR-007). For a module titled "batch enquiry" this is very likely a
  defect; the intent is "Unable to determine from source code."
- **The list load reads to end of file into a bounded subfile.** A search writes
  every accepted row to the subfile (the row-counter / page-size comparison does
  not stop the read), but the display file declares the subfile to hold only 11
  rows; what happens when the accepted rows exceed that capacity is "Unable to
  determine from source code." (BR-010). The roll-up command re-runs the load but
  adds no rows to an already-loaded list, so the on-screen roll-up key has no
  visible effect.
- **The pre-display load path is unreachable.** The program's only load trigger
  before the first screen display is a RELOAD command tag (line 93), but the
  RELOAD command is not defined on the display file, so the first screen always
  shows an empty list.
- **The search-key description text is undeterminable.** The "Now Searching on.."
  field and the two pick-screen description lines are copied from a key
  description data area that is never written in the staged listing; the actual
  text shown is "Unable to determine from source code." (the listing tail records
  the intent: Customer Number / Batch Number).
- **The list is not pre-loaded in batch mode.** When a batch number is passed, the
  batch field is pre-filled but the list loads only when the user runs a search
  (change command, toggle, key pick or customer search); the batch-mode Cmd 03
  re-runs the list load without repositioning, so it depends on a prior search.
- **File definitions not staged.** SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS and
  SGMCCU physical/logical definitions are not staged in this folder; layouts are
  documented from program usage and the sibling S629 (SPM863) set.
- **Compiled listing without control specification.** The staged RPG lacks the
  control specification section, and the listing carries no description
  specifications (work-field attributes are inferred from usage) and the DSPF
  listing carries no keyed entries for the subfile record number fields; declared
  messages, data areas and prototypes are "Unable to determine from source code."
- **Search-key toggle, key pick, change and selection are active (corrected).**
  An earlier revision of this document misread source change markers as comment
  markers and listed the toggle, key pick, change, roll-up and select/detail code
  as commented out. All of it is executable in the staged program (section 13);
  no commented-out command code exists in this module.

## 12. Considerations for Modernisation

- Add an explicit entry authorisation (as in the sibling maintenance module) or
  document and accept menu/object-authority-only access as the security model.
- Make the list load and the subfile agree: the load reads to end of file while the
  subfile is declared for 11 rows -- either bound the load to the subfile capacity
  with a clear "more rows exist" indicator, or size the subfile (or add program
  paging) for the expected match count. The roll-up / row-counter logic as coded
  does not page; decide whether to implement paging or remove the roll-up command.
- Correct the batch mode list build so that a batch enquiry returns all rows of the
  requested batch only, and make the pre-display load path reachable (or load on
  first display deliberately) instead of relying on the user to run a search.
- Surface the school authority filtering (e.g. a count of hidden rows or a hint)
  instead of silent row drops, and decide the intended behaviour for rows whose
  class is not found in the class master.
- Fail or warn at entry when the signed-in user has no menu user profile record,
  instead of running the authority check with internal user number zero.

## 13. Staged Source Marker Interpretation (corrected)

- In this family of staged sources the specification letter sits in column 6 and a
  `*` immediately after it marks a comment line; `-`/`|`/digit characters in
  columns 1-5 are sequence-area change markers on executable lines. An earlier
  revision of this document misread the `-` markers as comment markers and
  described the select/detail/Cmd 04/05/roll-up code as commented out. The staged
  SPM864 listing contains **no commented-out code**: of its 408 lines, 124 are
  genuine column-7 `*` comments and the rest are executable; every `-`/`|`
  character in columns 1-5 sits on active code.
- Corrected: the Cmd 04 block (lines 123-126, EXSR KEYS + GOTO START), the Cmd 05
  block (lines 129-133, EXSR TOGGLE + EXSR NEWOPT + GOTO START), the Cmd 02 block
  (lines 137-140, EXSR NEWOPT + GOTO START), the roll-up / next-page block (lines
  143-146, EXSR LDSFLE + GOTO START), the changed-row selection loop (lines
  153-175, including the 'X' method-mode return at lines 158-162 and the 'I'
  detail enquiry at lines 163-167), the TOGGLE wrap-around check (lines 286-288)
  and the KEYS / DSPDTL / LDSFL2 subroutines are all executable. No
  commented-out command code exists in this module; all command, roll and
  selection code is executable.
- The column-7 `*` comments that do exist (for example the command captions "Cmd
  01 = Return", "Cmd 03 = Search Customer #", "Cmd 04 = Search Key Fields",
  "Cmd 05 = Toggle Search Key", "NEW SEARCH FIELD ENTERED", "ROLLUP KEY
  ACTIVATED, LOAD NEXT PAGE", "Check user authority for the store", and the
  subroutine header notes) are genuine comments and are cited throughout this
  document as such. Note the two comments at lines 121-122 ("SEARCH ALL THE
  POSSIBLE KEYS FOR COURSE UNITS SEARCH") reference a course-units module and
  appear to be a copy-paste leftover.

The display file (SPM864FM.DSPF) was last saved 2005-07-13. It defines the detail
record formats (SCRN4, SCRN5, SCRN6, SCRN7) and the 'X' / 'I' / Cmd 04 / Cmd 05
prompts used by the active handlers documented in BR-004, BR-010 and BR-011.
