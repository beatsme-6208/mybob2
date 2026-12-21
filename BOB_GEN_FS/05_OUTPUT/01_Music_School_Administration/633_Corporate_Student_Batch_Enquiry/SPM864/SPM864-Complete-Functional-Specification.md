# SPM864 -- Corporate Student Batch Enquiry
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

## Table of Contents

1. Executive Summary
2. Program Overview
3. Functional Specification
4. Logical Application Structure
5. Process Flow
6. Decision Logic
7. State Transitions
8. Business Rules
9. User Stories
9A. Embedded ERD (Business View)
10. Validation Rules
11. Business Objects
12. Database Analysis
13. Data Flow
14. User Interface Analysis
15. Reports
16. External Interfaces
17. Error Handling
18. Security
19. Program Call Hierarchy
20. Component Dependency Diagram
21. Logical Architecture
22. Diagram Index
23. Technical Observations
Appendix A: Dependency Inventory
Appendix B: Source Code Listing
Appendix C: Prompt Version History
Appendix D: Program Call Matrix

## 1. Executive Summary

**Corporate Student Batch Enquiry** (menu S633) is a read-only enquiry that lists the
corporate sponsor student records for a corporate batch number or for a sponsoring
customer. The menu (via controller SPM864CL) passes a batch number (initially zero)
and a mode flag fixed to 'I' (enquiry) to program SPM864. If a non-zero batch number
is passed, the module opens in batch number search mode with that batch pre-filled;
otherwise it opens in customer number search mode. The list is not pre-loaded: the
screen opens with an empty list and the user runs a search (the Search Customer
command in customer mode, or the change/toggle/key-pick commands after entering a
value) to load the matching records. The parent module S629 (SPM863, Corporate
Sponsor Student Class) also calls this program, passing a batch number and mode
'M' (method), in which mode selecting a row with 'X' returns that row's batch
number to the caller. Each list row shows the customer number, the customer display
name (business name where present, otherwise the personal name built from the name
parts) and the batch number. Rows are silently filtered by a per-row school access
authority check (SGM527).

The module updates nothing. All of the interactive features on the screen are
active in the staged program: row selection ('X' in method mode, 'I' for the detail
enquiry in all modes), the detail enquiry screens, the search-key toggle (Cmd 05),
the search-key pick screen (Cmd 04), the change-triggered re-search (Cmd 02) and
the roll-up key. An earlier revision of this document misread source change markers
as comment markers and described these features as commented out; that description
is corrected in section 23.4.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM864CL.CLP | 14 | Controller: declares batch number + mode flag 'I', calls SPM864, ends (no auth) |
| SPM864.RPG | 408 | Main program: session setup, search key selection, list build, enquiry screen loop |
| SPM864FM.DSPF | 220 | Display file: SCRN1 (entry + list control), SCRN2 (list subfile), SCRN3 (command text), SCRN4 (search-key pick), SCRN5-SCRN7 (detail enquiry formats) |

### 1.2 Scope

In scope: the controller call, session setup (menu user profile, menu control,
system date), search-key selection and switching (Cmd 04 / Cmd 05 / toggle),
customer search (Cmd 03), the list build (positioning, sequential read, duplicate
skipping, SGM527 row filter, customer name resolution), the screen loop, row
selection ('X' / 'I') and the detail enquiry (LDSFL2).
Out of scope / not traceable: internal behaviour of ARR830, ARR004 and SGM527
(call signatures documented; internals "Unable to determine from source code."
beyond their staged sources), physical file definitions of SPMSPR/SPMSPRL1, ARCUST,
SSTMST, SGMCLS, SGMCCU (not staged; layouts from program usage and the sibling S629
set), and any messages or data-area initialisation in the RPG control specification
(the staged RPG is a compiled listing without a control specification section and
without work-field description specifications; work-field attributes are inferred
from usage -- see section 23.3).

## 2. Program Overview

### 2.1 SPM864CL (CLP, controller)

1. Declares &BATCH# (decimal 8 0; initial value zero) and &FLAG (character 1,
   initial value 'I' = enquiry).
2. Calls program SPM864 with those two parameters (batch number, mode flag).
3. Ends.

The controller performs **no authorisation call** (no SGM580, GETUSR or RTVUSRPRF),
creates no work files and does no cleanup. Header comment: "CL for SPM864", written
31 May 2005 by Janice Tay.

### 2.2 SPM864 (RPG, main program)

A fixed-format OPM display program (header: "Corporate Sponsor Student Batch
Search", written 31/05/2005 by Janice Tay). Parameter list: batch number (80) and
method/enquiry flag (1: 'M' method, 'I' enquiry). It:

- resolves the internal user number from the menu user profile (zero when absent);
- chains the menu control record (key '1') once at start-up for the control-centre
  banner; calls DATE10 for the system date (with century); sets the list page size
  to 10;
- selects the initial search key: if the passed batch number is non-zero, batch
  number search mode with the batch pre-filled; otherwise customer number search
  mode; runs the TOGGLE/SETSRC subroutines to set the active-key indicators, the
  "Now Searching on.." description and to zero the inactive entry field;
- sets the selection indicator when mode is 'M' (driven by the parent module S629;
  not reachable from this menu entry, which runs 'I');
- displays the entry screen with an empty list: the only pre-display load path is
  a RELOAD command tag (line 93), and the RELOAD command is not defined on the
  display file, so no load runs before the first screen display;
- runs the enquiry screen loop (EXFMT on the entry format): Cmd 01 ends; Cmd 03
  in customer mode runs the ARR830 customer search and, on a non-zero result, adds
  the returned customer to the entry field and re-runs the search (NEWOPT); Cmd 03
  in batch mode (like the roll-up key) re-runs the list load (LDSFLE); Cmd 04
  opens the search-key pick screen (KEYS); Cmd 05 toggles the search key and
  re-searches (TOGGLE + NEWOPT); Cmd 02 (change) re-runs the search (NEWOPT); the
  roll-up key re-runs the list load (LDSFLE); when rows are present the loop reads
  the changed subfile row: 'X' in method mode adds the row's batch number to the
  batch parameter and ends; 'I' opens the detail enquiry (DSPDTL); any other entry
  is cleared.

Subroutines:

- NEWOPT (lines 185-201) -- reset list state, clear the subfile, SETLL the sponsor
  file by batch (batch mode) or by customer via the customer-keyed logical
  (customer mode), then load the list (LDSFLE).
- LDSFLE (lines 206-277) -- load the list: sequential read per mode to end of
  file, duplicate skipping, SGMCLS chain + SGM527 school authority filter, ARCUST
  chain + ARR004 name resolution, subfile row write per accepted row; a row
  counter is compared with the page size (10) after each write, but on reaching it
  the read loop simply continues (line 270), so the load runs to end of file.
- TOGGLE (lines 283-302) -- increment the search-key counter with a wrap-around
  check (TOG greater than 2 resets to 1, lines 286-288), set the active-key
  indicators (exactly one of the two key indicators on); calls SETSRC.
- SETSRC (lines 308-317) -- copy the active key's 30-character description half
  from the KEY data area to the "Now Searching on.." field and zero the inactive
  entry field. The KEY data area is never written in the staged program (see
  section 23.3), so the description text is "Unable to determine from source
  code."
- KEYS (lines 323-344) -- available-searches pick screen (SCRN4): the user marks
  one of the two key lines with 'X'; the marked key becomes active (TOG set to the
  line index, then TOGGLE + NEWOPT re-search); Cmd 01 returns to the list. Active
  (called from the Cmd 04 block, lines 123-126).
- DSPDTL (lines 348-357) -- detail enquiry screen driver: loads the detail
  subfile (LDSFL2), writes the detail command text (SCRN7), displays the detail
  control screen (SCRN5); Cmd 01 returns to the list. Active (called from the 'I'
  selection, lines 163-166).
- LDSFL2 (lines 361-404) -- load the detail per-student subfile (SCRN6) from the
  sponsor file by the selected row's batch (SETLL + read to end of file), with
  student master (student name via ARR004), class master (school number) and
  course unit master (course unit name) lookups. Active (called from DSPDTL).

### 2.3 SPM864FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN2 | Subfile (SFLSIZ 11 / SFLPAG 10): Sel (1A, data check requires an entry in method mode), customer # (Z edit), customer name (40A), batch # (Z edit) |
| SCRN1 | Subfile control (overlay): banner (control centre, date, time, title "Corporate Sponsor Student Batch Search"), "Now Searching on.." + SEARCH, Start at (subfile start position), Customer # field (B; underlined + editable in customer mode, protected + data-check blocked in batch mode), Batch # field (B; underlined + editable in batch mode, protected + data-check blocked in customer mode), list columns header. Keys: Cmd01, Cmd02 (change), Cmd03, Cmd04, Cmd05, Roll-up (shown while indicator 55 is off, which is always in the staged code) |
| SCRN3 | Command text screen: Cmd 01 = Return; Cmd 03 = Search Customer (shown in customer mode only); Cmd 04 = Search Key Fields; Cmd 05 = Toggle Search; 'X' = Select (shown in method mode only); 'I' = Enq Details; Roll Key To Page |
| SCRN4 | Available-searches pick screen (two 30-char key description lines, 'X' to select, Cmd 01 return) -- active, opened by Cmd 04 |
| SCRN6 | Detail subfile (SFLSIZ 15 / SFLPAG 14): student #, student name, school, class #, course unit name -- active, loaded by 'I' selection |
| SCRN5 | Detail subfile control (overlay): title "Corporate Sponsor Student Details", batch #, customer #, customer name, list columns header; Cmd 01 (return to list), Cmd 02 / Cmd 09 defined but not handled by the program -- active, displayed by 'I' selection |
| SCRN7 | Detail command text (Cmd 01 = End; Roll Keys to Page) -- active, written before the detail screen |

Display file options: DSPSIZ 24 x 80, CHGINPDFT(CS), MSGLOC(24), PRINT keyword
present but no print operation is performed by the program (section 15).

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1 + SCRN3)

The entry screen is shown on every pass of the main loop:

1. The control text screen (SCRN3) is written, then the entry format (SCRN1) is
   presented (EXFMT).
2. Banner: control-centre text (from MENUCTL record key '1', chained once at
   start-up), the system date (with century, from DATE10), the time of day, and the
   title "Corporate Sponsor Student Batch Search".
3. "Now Searching on.." shows the active search key description; "Start at" shows
   the subfile start position. The description text is copied from a 60-character
   data area (two 30-character halves) that is never written in the staged program,
   so the actual text displayed is "Unable to determine from source code." (the
   listing tail records the intent: half 01 = Customer Number, half 02 = Batch
   Number -- see section 23.3).
4. Two numeric entry fields: **Customer #** (9 digits, zero-decimal) and **Batch #**
   (8 digits, zero-decimal). Exactly one is active:
   - Customer number mode (default at menu entry): the customer field is
     underlined and editable; the batch field is protected and its data check
     rejects any entry.
   - Batch number mode (non-zero batch passed, or after a key switch): the batch
     field is underlined and editable (pre-filled with the passed batch when one
     was passed); the customer field is protected and data-check blocked.
5. Command text (SCRN3): Cmd 01 = Return; Cmd 03 = Search Customer (shown in
   customer mode only); Cmd 04 = Search Key Fields; Cmd 05 = Toggle Search; 'X' =
   Select (shown in method mode only); 'I' = Enq Details; Roll Key To Page. All of
   the corresponding handlers are active in the staged program (section 23.4).
6. The list (subfile SCRN2) is empty until a search runs; when loaded it shows up
   to 10 rows per display page (the subfile is declared to hold 11 rows):
   selection flag, customer #, customer name, batch #.

### 3.2 Search and List Build (subroutines NEWOPT, LDSFLE)

1. NEWOPT (triggered by Cmd 02 change, Cmd 05 toggle, a Cmd 03 customer search
   hit, or the key pick screen) resets the duplicate-skip variables and the row
   counter, clears the subfile, then positions the list source:
   - Batch number mode: SETLL the sponsor student file (SPMSPR) on the batch number.
   - Customer number mode: SETLL the customer-keyed logical (SPMSPRL1) on the
     customer number.
   If no record matches, the subsequent read reaches end of file immediately and
   the list is left empty (no message).
2. LDSFLE then loads the list, reading sequentially to end of file:
   - **Batch mode:** sequential READ of SPMSPR. A candidate row is skipped when its
     batch number equals the batch number of the last accepted row (practical
     effect: at most one row per batch number; the sequential read continues into
     successive batch numbers beyond the requested one). Otherwise the row is
     accepted and its batch number recorded as the last-accepted.
   - **Customer mode:** sequential READ of SPMSPRL1. A candidate row is skipped
     only when both its customer number and batch number equal the last accepted
     row's pair; otherwise it is accepted and both values recorded.
   - **School authority filter:** for each accepted candidate the class master is
     chained on the row's class number. If the class is found, SGM527 is called
     with the internal user number (from the menu user profile) and the class's
     school number; if the result is not 'Y' the row is skipped silently. If the
     class is not found in the class master, the row is kept without any authority
     check.
   - **Name resolution:** for each row that survives, the customer master (ARCUST)
     is chained on the customer number. If found and the business name is not
     blank, the business name is shown; if found and the business name is blank,
     the personal name is built by ARR004 from the first/last/maiden name parts;
     if the customer is not found, the name is left blank.
   - Each accepted row is written to the subfile (selection flag blank). After
     each write the row counter is compared with the page size (10); when the
     counter reaches the page size the program returns to the read (line 270) --
     the load does **not** stop, it continues until the file is exhausted. The
     display file declares the subfile to hold 11 rows with a 10-row display
     page; the subfile start and save counters are updated at end of file. What
     happens when the accepted rows exceed the declared 11-row subfile capacity is
     "Unable to determine from source code."

### 3.3 Customer Search (Cmd 03, customer mode)

When the user presses Cmd 03 while in customer number mode, the program zeros the
search-result customer, calls ARR830 with the customer entry field (passed by
reference), the 'N' flag and a zeroed output indicator. If the returned customer
number is zero (no match), the screen is redisplayed and the user may try again. If
a non-zero customer is returned, the returned customer number is **added** to the
customer entry field (line 115; the exact final field value also depends on what
ARR830 does to the passed field itself -- "Unable to determine from source
code."), NEWOPT then re-runs (reposition + reload the list) and the screen is
redisplayed with the results. In batch number mode the Cmd 03 block is not taken
(it is conditioned on customer mode); instead Cmd 03 falls through to the roll-up /
next-page handler (line 143) and re-runs the list load (LDSFLE) from the current
file position.

### 3.4 Active Interactive Features (key commands and row selection)

All of the following handlers are active in the staged program:

- **Cmd 04 (Search Key Fields)** -- opens the available-searches pick screen
  (SCRN4, subroutine KEYS): two key lines (the two 30-character description halves
  of the KEY data area; their text is "Unable to determine from source code.", the
  listing tail records the intent: line 1 = Customer Number, line 2 = Batch
  Number). Marking a line with 'X' makes that key active (TOG set to the line
  index, then TOGGLE + NEWOPT re-search on the newly active key); Cmd 01 returns
  to the list without changing the key; any other input redisplays the pick screen.
- **Cmd 05 (Toggle Search)** -- switches between the customer and batch search
  keys (TOGGLE, with wrap-around) and re-runs the search (NEWOPT). The inactive
  entry field is zeroed by SETSRC.
- **Cmd 02 (change)** -- re-runs the search (NEWOPT) with the current entry value,
  repositioning the list source and reloading the list.
- **Roll-up key (and Cmd 03 in batch mode)** -- re-runs the list load (LDSFLE)
  from the current file position. Because the load reads to end of file on its
  first pass, a subsequent roll-up adds no rows (only the internal offset
  counters, which saturate at 9999, are adjusted); the visible effect of pressing
  roll-up on an already-loaded list is none.
- **Row selection** -- when the list is not empty, the program reads the changed
  subfile row:
  - **'X' (method mode only, i.e. mode 'M'):** the selected row's batch number is
    **added** to the batch parameter (line 160) and the program ends (the
    termination indicator is set and the program returns). The caller receives the
    updated value through the pass-by-reference parameter; the parent module S629
    (SPM863) zeroes its copy of the parameter before calling, so the returned
    value is the selected row's batch number. The menu controller (SPM864CL) never
    reads the parameter back.
  - **'I':** the selection flag is cleared, the row is updated, and the detail
    enquiry opens (DSPDTL + LDSFL2): the detail screens SCRN5/SCRN6/SCRN7 show the
    selected row's batch, customer and name as a header plus one subfile row per
    sponsor record of that batch (student #, student name via the student master
    and ARR004, school number via the class master, class #, course unit name via
    the course unit master). Cmd 01 on the detail screen returns to the list.
  - **Any other non-blank character:** cleared and the row is updated (no action).

### 3.5 Exit

Cmd 01 (Return) ends the program at any point (also Cmd 01 on the pick screen and
on the detail screen, which return to the list rather than ending). The method-mode
'X' selection also ends the program, returning the selected batch number via the
batch parameter. In all cases no file is updated.

## 4. Logical Application Structure

```
SPM864CL (CLP, 14 lines)
  +-- PARM: &BATCH# (decimal 8 0, init 0), &FLAG (char 1, init 'I')
  +-- CALL SPM864 (batch number, mode flag)
  +-- ENDPGM (no auth, no work files, no cleanup)

SPM864 (RPG, 408 lines)
  +-- *ENTRY PLIST: batch number (80), method/enquiry flag (1)
  +-- Session setup:
  |     +-- CHAIN MENUPRF (signed-in user) -> internal user number (0 if absent)
  |     +-- OPEN/CHAIN/CLOSE MENUCTL (key '1') -> control-centre banner
  |     +-- CALL DATE10 -> system date (with century)
  |     +-- page size = 10; search key select (batch passed -> batch mode, else
  |     |   customer mode); TOGGLE + SETSRC (indicators, description, zero inactive)
  |     +-- mode 'M' -> selection indicator on (method mode, driven by S629)
  |     +-- (RELOAD tag at line 93 -> NEWOPT; RELOAD is not a display-file
  |         command, so no load runs before the first display)
  +-- Main loop (START):
  |     +-- WRITESCRN3; EXFMT SCRN1 (list empty until a search runs)
  |     +-- Cmd 01 (KA) -> END
  |     +-- Cmd 03 (KC, customer mode): CALL ARR830 -> non-zero:
  |     |   add customer to entry field, NEWOPT, redisplay; zero: redisplay
  |     +-- Cmd 04 (KD) -> KEYS pick screen -> key marked: TOGGLE + NEWOPT
  |     +-- Cmd 05 (KE) -> TOGGLE + NEWOPT
  |     +-- Cmd 02 (change) -> NEWOPT (reposition + reload)
  |     +-- roll-up key / Cmd 03 (batch mode) (03 DO) -> LDSFLE (re-run load)
  |     +-- subfile empty -> redisplay
  |     +-- READC changed subfile row:
  |     |   SEL 'X' + method mode -> batch parameter += row batch, END
  |     |   SEL 'I' -> clear, update row, DSPDTL (detail, back to list on Cmd 01)
  |     |   SEL other -> clear, update row
  |     +-- GOTO START
  +-- Subroutines (all active):
  |     NEWOPT  reset, SFLCLR, SETLL by batch or customer, LDSFLE
  |     LDSFLE  list load: read to end of file, dup-skip, SGM527 filter, name,
  |             write row; page-size comparison does not stop the read
  |     TOGGLE  increment key with wrap-around, set indicators, SETSRC
  |     SETSRC  search description, zero inactive field
  |     KEYS    available-searches pick screen (SCRN4)
  |     DSPDTL  detail enquiry driver (SCRN5)
  |     LDSFL2  detail subfile load (SCRN6) by selected batch
  +-- Calls: DATE10, ARR830, SGM527, ARR004
  +-- Files: SPM864FM (display); SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS, SGMCCU,
             MENUPRF, MENUCTL (input only)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. The menu calls SPM864CL, which calls SPM864 with the batch number (initially
   zero) and mode 'I'. (The parent module S629, SPM863, calls SPM864 directly with
   a batch number and mode 'M'.)
2. SPM864 resolves the internal user number (MENUPRF; zero if absent), chains the
   menu control record for the banner, obtains the system date (DATE10), sets the
   page size to 10 and selects the search key (batch mode with pre-filled batch if
   a non-zero batch was passed, otherwise customer mode).
3. The entry screen is displayed with an **empty list** (no load runs before the
   first display; the only pre-display load path, the RELOAD command tag, is
   unreachable because RELOAD is not defined on the display file).
4. The user loads the list and works with it:
   - in customer mode, enter customer input and press Cmd 03: ARR830 searches; a
     non-zero customer is added to the entry field and the list is loaded; a zero
     result simply redisplays the screen;
   - press Cmd 02 (change) to re-run the search with the current entry value
     (this is how a batch-mode list is first loaded, with the pre-filled batch);
   - press Cmd 05 to toggle the search key (customer/batch) and re-search, or Cmd
     04 to open the key pick screen and mark a key with 'X';
   - press the roll-up key (or Cmd 03 in batch mode) to re-run the list load
     (no visible effect on a list already loaded to end of file);
   - with rows loaded, type 'X' on a row (method mode only: the row's batch is
     added to the batch parameter and the program ends) or 'I' on a row (opens
     the detail enquiry; Cmd 01 there returns to the list);
   - press Cmd 01 to end.
5. Each search load (NEWOPT + LDSFLE) positions the sponsor file on the batch
   (batch mode) or the customer (customer mode) and reads sequentially to end of
   file, building the list with duplicate skipping, the SGM527 school authority
   filter and customer name resolution (up to the 11-row subfile capacity, 10 rows
   per display page). If rows are present the program reads the changed subfile
   row and applies the selection handling of step 4; if no rows are loaded, the
   screen is redisplayed directly. The loop repeats until Cmd 01 (or the method
   mode 'X' selection).

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S633 Corporate Student Batch Enquiry] --> B[Controller SPM864CL, no auth call]
    B --> C[Call SPM864 with batch number and mode flag I]
    C2[Parent module S629 SPM863] -.-> C3[Call SPM864 with batch number and mode flag M]
    C3 --> D
    C --> D[Resolve internal user number from MENUPRF, zero if absent]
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

## 6. Decision Logic

| # | Decision | Where | If true | If false |
|---|---|---|---|---|
| D1 | Passed batch number non-zero | start-up | Batch mode: batch field pre-filled, batch-keyed search | Customer mode: customer field active |
| D2 | MENUPRF record found for signed-in user | start-up | Internal user number = profile value | Internal user number = zero |
| D3 | Mode flag = 'M' | start-up | Selection cell data check requires an entry; 'X' = Select prompt shown | Selection cell not checked; 'X' has no effect (menu runs 'I') |
| D4 | Cmd 01 (Return) | main loop / pick screen / detail screen | End program (list) or return to list (pick / detail) | Continue |
| D5 | Cmd 03 and customer mode | main loop | ARR830 customer search | Cmd 03 falls to the roll-up / next-page handler (re-run LDSFLE) |
| D6 | ARR830 returned customer non-zero | Cmd 03 handler | Add customer to entry field, NEWOPT, redisplay | Redisplay screen, no list change |
| D7 | Cmd 02 (change) | main loop | NEWOPT: reposition file on the entry value, clear subfile, reload | Continue |
| D8 | Cmd 04 (Search Key Fields) | main loop | Open key pick screen (KEYS / SCRN4) | Continue |
| D9 | A key line marked 'X' on the pick screen | KEYS | That key becomes active (TOG = line index); TOGGLE + NEWOPT re-search | Cmd 01: return to list; otherwise: redisplay pick screen |
| D10 | Cmd 05 (Toggle Search) | main loop | TOGGLE (key counter +1, wrap at 2) + NEWOPT re-search | Continue |
| D11 | Roll-up key (or Cmd 03 in batch mode) | main loop | LDSFLE: re-run the list load from the file position (no visible effect after the first full load) | Continue |
| D12 | Subfile has no rows | main loop | Redisplay screen (no selection processing) | Continue to changed-row read |
| D13 | Changed-row selection = 'X' and mode 'M' | changed-row read | Add row batch to the batch parameter, end program | Continue to next check |
| D14 | Changed-row selection = 'I' | changed-row read | Clear flag, update row, open detail enquiry (DSPDTL) | Continue to next check |
| D15 | Changed-row selection other non-blank | changed-row read | Clear flag, update row (no action) | (blank: row unchanged) |
| D16 | (per row, batch mode) row batch = last accepted batch | LDSFLE | Skip row | Accept row, record batch |
| D17 | (per row, customer mode) row customer + batch = last accepted pair | LDSFLE | Skip row | Accept row, record pair |
| D18 | (per row) class found in class master | LDSFLE | Run SGM527 (user + class school): 'Y' keep, else skip silently | Keep row without authority check |
| D19 | (per row) customer found in ARCUST | LDSFLE | Business name non-blank: use it; blank: ARR004 personal name | Leave name blank |
| D20 | Row counter reached page size (10) | LDSFLE | Return to the read -- loading continues (the counter does not stop the load) | Continue reading |

## 7. State Transitions

| From | Event | To | Note |
|---|---|---|---|
| (start) | SPM864 called | ENQ_SCREEN | session setup complete; list empty |
| ENQ_SCREEN | Cmd 01 | END | program returns; nothing updated |
| ENQ_SCREEN | Cmd 03 (customer mode) + customer found | ENQ_SCREEN | customer added to entry field; list loaded for that customer |
| ENQ_SCREEN | Cmd 03 (customer mode) + no customer | ENQ_SCREEN | screen redisplayed, list unchanged |
| ENQ_SCREEN | Cmd 02 (change) | ENQ_SCREEN | search re-run with current entry value; list reloaded |
| ENQ_SCREEN | Cmd 05 (toggle) | ENQ_SCREEN | search key switched; entry value of the old key zeroed; list reloaded |
| ENQ_SCREEN | Cmd 04 (key fields) | KEY_PICK | pick screen displayed over the list |
| KEY_PICK | key marked 'X' | ENQ_SCREEN | marked key active; list reloaded on it |
| KEY_PICK | Cmd 01 / other input | ENQ_SCREEN | key unchanged |
| ENQ_SCREEN | roll-up key (or Cmd 03 in batch mode) | ENQ_SCREEN | list load re-run from file position; no new rows after the first full load |
| ENQ_SCREEN | 'I' on a row | DETAIL_SCREEN | detail enquiry for the row's batch |
| DETAIL_SCREEN | Cmd 01 | ENQ_SCREEN | back to the list |
| (method mode, via parent S629) | 'X' on a row | END with batch returned | row batch added to the batch parameter; program returns to the caller |

## 8. Business Rules

### BR-001: The Controller Passes A Batch Number And The Enquiry Mode, And Does Nothing Else
The controller declares a batch number (numeric, initially zero) and a one-character
mode flag initialised to 'I' (enquiry), calls the main program with exactly those
two parameters, and ends. The controller creates no work files, runs no
authorisation program and performs no cleanup. The mode flag is hardcoded to 'I';
the main program's alternate 'M' (method) behaviour (BR-012) is not reachable from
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
inactive entry field is zeroed (SETSRC) and protected by the display file.
The key can be switched during the session by Cmd 05 (toggle, with wrap-around so
the counter cycles 1-2-1-2) or by Cmd 04 (key pick screen, marking a line with
'X'); each switch re-runs the search on the newly active key. The two description
halves (the KEY data area) are never written in the staged program, so the text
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
field and the list is re-searched and reloaded immediately. If the search returns
zero (no match), the screen is simply redisplayed and the user may try again. The
command prompt is shown on screen only while customer number search mode is active;
in batch number mode the same command routes to the roll-up / next-page handler
instead (re-runs the list load).
Source: SPM864.RPG lines 107-118 (Cmd 03 DO block: CALL ARR830; non-zero -> add
customer to entry field, NEWOPT, redisplay; zero -> redisplay); lines 143-146
(batch-mode fall-through to the LDSFLE handler); SPM864FM.DSPF line 96 (Cmd 03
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
are shown (up to the subfile capacity).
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
ever present) is reachable is "Unable to determine from source code." (depends on
the display file's subfile roll behaviour). What happens when the accepted rows
exceed the declared 11-row subfile capacity is "Unable to determine from source
code."
Source: SPM864.RPG line 68 (page size set to 10); lines 249-250 (row counter
incremented per accepted row); line 270 (page-size comparison returns to the read
tag); lines 273-275 (end-of-file: start/save counters updated); lines 143-146
(roll-up / next-page DO block, active); SPM864FM.DSPF lines 22-29 (SFLSIZ 11,
SFLPAG 10, ROLLUP and CHANGE defined on the control format).

### BR-011: Row Selection Returns The Batch (Method Mode) And Opens The Detail Enquiry
When the list is not empty, the program reads the changed subfile row (READC,
indicator 99) and loops over changed rows. For each changed row:
- **'X' (method mode only):** the row's batch number is added to the batch
  parameter (line 160) and the program ends, returning control to the caller with
  the updated parameter (the parent module S629 zeroes its copy before calling, so
  the returned value is the selected row's batch number).
- **'I' (all modes):** the selection flag is cleared, the row is updated, and the
  detail enquiry opens: LDSFL2 positions the sponsor file on the row's batch and
  writes one detail subfile row per sponsor record of that batch (student #,
  student name via the student master and ARR004, school number and course unit
  via the class master and course unit master); the detail screens
  (SCRN5/SCRN6/SCRN7, "Corporate Sponsor Student Details", 14 rows per display
  page, subfile capacity 15) are displayed with the selected row's batch, customer
  and name as the header. Cmd 01 on the detail screen returns to the list.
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
batch and 'M', and uses the returned batch (the caller passes the parameter by
reference). Because the menu controller hardcodes 'I', method mode is not reachable
from this menu entry, and no batch number is ever returned to the controller (the
controller does not read the parameter after the call).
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

## 9. User Stories

Full stories with acceptance criteria are in `SPM864-User-Stories.md`.

### US-001 | Be started from the menu with a batch number pre-filled or a clean start
As a **school administration user**, I want the module to open in the right search
mode based on what the menu passes, so that I can start my enquiry immediately.
Acceptance criteria:
- If a non-zero batch number is passed, the module opens in batch number search
  mode with that batch pre-filled; the list is loaded when I run a search (for
  example the change command).
- If no batch number is passed (zero, as the menu does), the module opens in
  customer number search mode with an empty list and the customer number field
  active.
- The module runs in enquiry mode ('I'); the alternate method mode ('M') is used
  only by the parent module S629.

### US-002 | Have my internal user identity resolved for the school authority filter
As a **school administration user**, I want my internal user number to be resolved
from my menu user profile at start-up, so that the school authority filter can tell
which rows I am allowed to see.
Acceptance criteria:
- The program chains the menu user profile on my signed-in user profile.
- If a profile record exists, my internal user number is taken from it.
- If no profile record exists, my internal user number is set to zero and the
  module continues (the downstream effect on the authority filter is documented as
  not determinable from source).

### US-003 | Search sponsor records by customer number with customer search support
As a **school administration user**, I want to find a customer and then see that
customer's corporate sponsor records, so that I can trace what a corporate customer
sponsors.
Acceptance criteria:
- In customer number search mode, the **Search Customer** command (Cmd 03) calls
  the customer search program with the customer entry field.
- If a customer is found (non-zero customer number returned), the returned number
  is added to the customer entry field and the list is loaded with that
  customer's sponsor records.
- If no customer is found, the screen is redisplayed and I may try again.
- The Search Customer command prompt is shown only while customer number search
  mode is active; in batch number mode the same command re-runs the list load.

### US-004 | See which search key is active, switch it, and be blocked from the inactive field
As a **school administration user**, I want only the active search field to be
editable and to be able to switch the search key, so that I can search by customer
or by batch as needed.
Acceptance criteria:
- The active search field is underlined/highlighted and editable; the inactive
  field is protected and zeroed.
- Typing into the inactive field produces a data check error and is rejected.
- The toggle command (Cmd 05) switches the search key (customer/batch, with
  wrap-around) and re-runs the search.
- The search-key pick command (Cmd 04) opens the pick screen; marking a key line
  with 'X' makes that key active and re-runs the search.
- The "Now Searching on.." description text is not determinable from the staged
  source (the key description data area is never written; the listing tail records
  the intent: customer number / batch number).

### US-005 | See the list of matching corporate sponsor records
As a **school administration user**, I want a list of the corporate sponsor records
matching my search, so that I can see the customer number, customer name and batch
number for each.
Acceptance criteria:
- Each list row shows the selection flag, the customer number, the customer display
  name and the batch number.
- In batch number mode the file is read sequentially from the requested batch
  number; in customer number mode it is read from the requested customer number
  through the customer-keyed logical file.
- In customer number mode, a row is skipped only when both the customer number and
  the batch number duplicate the last accepted row; otherwise all of the customer's
  rows are loaded up to the subfile capacity.
- In batch number mode, a row is skipped when its batch number equals the last
  accepted row's batch number (the practical effect is at most one row per batch
  number, with later batch numbers included).

### US-006 | Have records from schools I am not authorised for silently filtered
As a **school administration user**, I want to see only rows for schools I am
authorised for, so that I do not see data outside my authority.
Acceptance criteria:
- For each candidate row whose class is found in the class master, the school
  access authority check (SGM527) is run with my internal user number and the
  class's school number.
- Rows for which the check does not return 'Y' are omitted from the list without a
  message.
- Rows whose class is not found in the class master are kept (no authority check is
  applied to them).

### US-007 | See the customer display name (business name, else personal name)
As a **school administration user**, I want a meaningful name on each row, so that
I can identify the sponsoring customer.
Acceptance criteria:
- If the customer has a business name, it is shown.
- If the customer has no business name, the personal name is built from the
  customer's first, last and maiden name parts and shown.
- If the customer number is not found in the customer master, the name is left
  blank on the row.

### US-008 | Understand how the list is loaded and bounded
As a **school administration user**, I want to be aware of the list's limits, so
that I interpret what I see correctly.
Acceptance criteria:
- A search reads the list source to end of file and loads every accepted row (the
  10-row page-size comparison does not stop the read).
- The subfile is declared to hold 11 rows with a 10-row display page; up to 10
  rows are shown on one screen.
- The roll-up key re-runs the list load but adds no rows to a list that has
  already been loaded (no visible effect).
- What happens when the accepted rows exceed the declared subfile capacity is not
  determinable from the staged source.

### US-009 | Leave the module without changing any data
As a **school administration user**, I want the module to be read-only, so that
using the enquiry can never alter corporate sponsor data.
Acceptance criteria:
- The module opens every database file input-only and writes no records.
- The Return command (Cmd 01) ends the program at any point with no update.

### US-010 | See the session banner (date, time, control centre, active search key)
As a **school administration user**, I want the screen banner to show the current
context, so that I know when I am looking and which search is active.
Acceptance criteria:
- The banner shows the system date (with century), the time of day, and the
  control centre text from the menu control file.
- The "Now Searching on.." line shows the active search key ("Customer Number" or
  "Batch Number").
- The starting position of the list is shown.

### US-011 | Open the per-student detail enquiry from a list row
As a **school administration user**, I want to see the students behind a sponsor
batch, so that I can check who is in the batch without leaving the enquiry.
Acceptance criteria:
- Typing 'I' in the selection cell of a list row opens the detail enquiry screen
  ("Corporate Sponsor Student Details") with the row's batch, customer and name as
  the header.
- The detail subfile lists one row per sponsor record of that batch: student #,
  student name, school number, class # and course unit name (students whose class
  or unit is not found show blank school/unit values).
- Cmd 01 on the detail screen returns to the list.
- Any other character typed in the selection cell is cleared without effect.

### US-012 | Return the selected batch when the module runs in method mode
As a **system integrator** calling the program in method mode ('M') (the parent
module S629), I want to select a row and have its batch number returned, so that I
can continue with the chosen batch.
Acceptance criteria:
- When the module is called with mode 'M', the 'X' = Select prompt is shown and
  the selection cell of changed rows requires an entry (display file data check).
- Selecting a row with 'X' adds the row's batch number to the batch parameter and
  ends the program; the caller (which zeroed the parameter before calling)
  receives the selected row's batch number.
- In enquiry mode ('I', the menu path) the 'X' selection has no effect and no
  batch number is returned to the controller.

## 9A. Embedded ERD (Business View)

The full ERD for this module (also in `SPM864-ERD.md`).

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Corporate Sponsor Student Record | SPMSPR (customer-keyed logical SPMSPRL1) | Batch number (record unique per batch + customer + student + class) | The list source; read sequentially in batch mode or via the customer-keyed logical in customer mode |
| Customer Master | ARCUST | Customer number | Display name (business name, else personal name parts) |
| Class Master | SGMCLS | Class number | School of the class (feeds the SGM527 authority filter); course unit of the class |
| Student Master | SSTMST | Student number | Student name in the detail enquiry ('I' selection) |
| Course Unit Master | SGMCCU | Course unit code | Course unit name in the detail enquiry ('I' selection) |
| Menu User Profile | MENUPRF | Signed-in user profile | Source of the internal user number used by the authority filter |
| Menu Control | MENUCTL | Control record key '1' | Control centre banner text |
| School Access Authority | consulted via program SGM527 (file not staged) | User + school | Per-row authorised (Y) / not authorised (N) result |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_STUDENT_RECORD : "sponsors"
    SPONSOR_STUDENT_RECORD }o--|| CLASS_MASTER : "sponsored class"
    CLASS_MASTER }o--|| SCHOOL : "held at"
    SPONSOR_STUDENT_RECORD }o--o| STUDENT_MASTER : "sponsored student"
    CLASS_MASTER }o--o| COURSE_UNIT : "course unit of"
    MENU_USER_PROFILE ||--o| INTERNAL_USER : "resolves to"
    INTERNAL_USER }o--o{ SCHOOL : "authorised for via SGM527"
    MENU_CONTROL ||--|| MODULE_SESSION : "supplies banner"

    CUSTOMER {
        number CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    SPONSOR_STUDENT_RECORD {
        number BatchNumber
        number CustomerNumber
        number StudentNumber
        number ClassNumber
    }
    CLASS_MASTER {
        number ClassNumber
        number SchoolNumber
        string CourseUnitCode
    }
    SCHOOL {
        number SchoolNumber
    }
    STUDENT_MASTER {
        number StudentNumber
        string StudentNameParts
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    MENU_USER_PROFILE {
        string UserProfile
        number InternalUserNumber
    }
    INTERNAL_USER {
        number InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCentreText
    }
    MODULE_SESSION {
        string NowSearchingOn
        number SystemDate
        string ModeFlag
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Corporate Sponsor Student Record (SPMSPR; logical SPMSPRL1)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Corporate sponsor batch number (first key field; the batch-mode search key) |
| SPSSNM | Numeric | Sponsoring customer number (key part; the customer-mode search key via the customer-keyed logical) |
| SPSSTN | Numeric | Sponsored student number (key part) |
| SPSCLN | Numeric | Sponsored class number (key part; chained to the class master for the school) |
| SPSCDT / SPSCTI / SPSCID | Date / Time / Numeric | Creation audit (date, time, created-by internal user number) -- not consumed by this module |

The customer-mode list is read through the customer-keyed logical file SPMSPRL1
(the program renames its keyed access as WPMSPRL1).

#### 9A.3.2 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | The sponsoring customer (key) |
| CSBUSN | Char | Business name; used for display when present |
| CSFRST / CSLAST / CSMAID | Char | Personal name parts; combined by ARR004 when the business name is blank |

#### 9A.3.3 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | The sponsored class (key) |
| STRNUM | Numeric | School of the class (used by the SGM527 authority filter) |
| SGUNUM | Char | Course unit of the class (links to the course unit master) |

#### 9A.3.4 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | The sponsored student (key) |
| SSFNAM / SSLNAM / SSONAM | Char | Student name parts; combined by ARR004 into the student name shown in the detail enquiry |

#### 9A.3.5 Course Unit Master (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown in the detail enquiry |

#### 9A.3.6 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| MENPRF | Char 10 | User profile (key; chained with the signed-in profile) |
| MENUSR | Numeric 5 | Internal user number; copied into the session (zero when no record) |
| Other profile fields | Char / Numeric | Other profile defaults -- not consumed by this module |

#### 9A.3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key | Char | Control record; the program chains key '1' once at start-up |
| CTLCTR | Char | Control-centre text displayed in the screen banner |

#### 9A.3.8 School Access Authority (via SGM527; file not staged)

| Field | Type | Business meaning |
|---|---|---|
| User (internal number) | Numeric | The session internal user number (from the menu user profile) |
| School number | Numeric | The class's school number (from the class master) |
| Result | Char | 'Y' = authorised (row kept); any other value = not authorised (row skipped silently) |

### 9A.4 Relationship Descriptions

- **CUSTOMER -- SPONSOR_STUDENT_RECORD:** a corporate customer sponsors one or more
  student/class combinations; each sponsor record carries the customer number. In
  customer mode the list is read through the customer-keyed logical (SPMSPRL1).
- **SPONSOR_STUDENT_RECORD -- CLASS_MASTER:** each sponsor record references the
  sponsored class; the class master is chained to obtain the class's school for the
  authority filter (and, in the detail enquiry, its course unit).
- **CLASS_MASTER -- SCHOOL:** the class belongs to a school; the school number is
  the authority-check dimension. The school master file itself is not referenced by
  this module.
- **SPONSOR_STUDENT_RECORD -- STUDENT_MASTER:** each sponsor record references the
  sponsored student; the student master is chained in the detail enquiry ('I'
  selection) for the student name, but is not used by the list build.
- **CLASS_MASTER -- COURSE_UNIT:** the class references a course unit; the course
  unit master is chained in the detail enquiry ('I' selection) for the course unit
  name only.
- **MENU_USER_PROFILE -- INTERNAL_USER:** the signed-in user profile resolves to an
  internal user number (zero when the profile is absent); that identity drives the
  per-row authority filter.
- **INTERNAL_USER -- SCHOOL (via SGM527):** the internal user is authorised for zero
  or more schools; only rows whose class school is authorised are kept.
- **MENU_CONTROL -- MODULE_SESSION:** the menu control record (key '1') supplies the
  control-centre banner text for the session.

### 9A.5 Key Design Notes

- The module is read-only against every file; no record is written, updated or
  deleted.
- Entity names in the diagram are business terms; physical file names appear in the
  overview table and definitions only, per the Business View v2 standard.
- The active list build uses SPMSPR/SPMSPRL1, ARCUST, SGMCLS, MENUPRF and MENUCTL.
  The active detail enquiry additionally uses SSTMST and SGMCCU.
- The school access authority is not a stored entity in this module; it is an
  external check (SGM527) whose underlying file is not staged.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | In customer number search mode, entry in the batch number field is blocked by a display file data check | Data check error (no program-defined message text; control specification not staged) |
| V02 | In batch number search mode, entry in the customer number field is blocked by a display file data check | Data check error (as above) |
| V03 | In method mode ('M'), entry in the selection field is blocked by a display file data check (not reachable from this menu entry) | Data check error (as above) |
| V04 | Customer search must return a non-zero customer number for the list to be reloaded; a zero result simply redisplays the screen | No message; screen redisplayed |

No further user-defined validation messages exist in the staged source (the staged
RPG is a compiled listing without a control specification section, so any declared
messages are "Unable to determine from source code.").

## 11. Business Objects

| Business object | Physical source | Notes |
|---|---|---|
| Corporate sponsor batch | SPMSPR (batch key) | Grouping of sponsored student-class combinations for one or more corporate customers |
| Corporate sponsor student record | SPMSPR | One sponsored student in one class under one batch and customer, with creation audit |
| Sponsoring customer | ARCUST | Corporate (or personal) customer; display name = business name or personal name |
| Sponsored class | SGMCLS | The class the student is sponsored into; carries the school for the authority filter |
| Sponsored student | SSTMST | The student being sponsored (shown in the detail enquiry) |
| Search session | in-session (INFDS, subfile) | Active search key, entry value, loaded list rows (subfile capacity 11, 10 per display page) |
| School authority result | via SGM527 | Per-row Y/N result; N rows silently skipped |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Access | Operations used | Role |
|---|---|---|---|
| SPMSPR | Disk (input only) | SETLL (batch), READ (sequential) | List source in batch mode |
| SPMSPRL1 (logical over SPMSPR) | Disk (input only) | SETLL (customer), READ (sequential) | List source in customer mode; keyed access renamed WPMSPRL1 |
| ARCUST | Disk (input only) | CHAIN (customer) | Customer display name (business name / ARR004 personal name) |
| SGMCLS | Disk (input only) | CHAIN (class) | Class school for the SGM527 filter; school number and course unit (detail enquiry) |
| SSTMST | Disk (input only) | CHAIN (student) | Student name (detail enquiry) |
| SGMCCU | Disk (input only) | CHAIN (course unit) | Course unit name (detail enquiry) |
| MENUPRF | Disk (input only) | CHAIN (user profile) | Internal user number (zero when no record) |
| MENUCTL | Disk (input only; opened update-capable) | OPEN, CHAIN (key '1'), CLOSE | Control-centre banner text |
| SPM864FM | Workstation (display) | EXFMT, WRITE (subfile + control formats), READ (subfile, changed row) | All screens |

### 12.2 ERD Diagram

See section 9A (full ERD embedded) and `SPM864-ERD.md`.

## 13. Data Flow

1. **Input:** caller passes batch number (or zero) and mode ('I' from the menu,
   'M' from the parent module S629); user input: customer/batch entry fields,
   Cmd 01, Cmd 02 (change), Cmd 03 (customer search / re-run load), Cmd 04 (key
   pick), Cmd 05 (toggle), roll-up key, and row selection ('X' / 'I').
2. **Lookup chain (per search):** MENUPRF (identity) -> MENUCTL (banner, once) ->
   DATE10 (system date) -> SPMSPR or SPMSPRL1 (position + sequential read) ->
   SGMCLS (class school) -> SGM527 (authority result) -> ARCUST (customer name) ->
   ARR004 (personal name, when business name blank).
3. **Output:** display only -- the list rows per search (customer number, customer
   name, batch number; subfile capacity 11, 10 per display page), the detail
   enquiry rows for a selected batch, plus banner and prompts. No record is written
   to any file. In the menu ('I') entry no value is returned to the controller; in
   method mode ('M', parent module S629) the 'X' selection adds the selected
   row's batch number to the batch parameter and ends, returning it to the caller.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen (+ SCRN2 subfile, SCRN3 command text)

| Element | Behaviour |
|---|---|
| Control centre banner | Read from MENUCTL record key '1' (chained once at start-up) |
| Date | System date with century (DATE10) |
| Time | System time |
| Title | "Corporate Sponsor Student Batch Search" |
| Now Searching on.. | Active search key description; text not determinable from the staged source (KEY data area never written; intent per listing tail: "Customer Number" / "Batch Number") |
| Start at | Subfile start position |
| Customer # field | Editable + underlined in customer mode; protected + data-check blocked in batch mode |
| Batch # field | Editable + underlined (pre-filled in batch mode); protected + data-check blocked in customer mode |
| List columns | Sel / Batch # / Customer # / Name |
| List rows (SCRN2) | Selection flag, customer # (Z edit), customer name (40), batch # (Z edit); SFLSIZ 11 / SFLPAG 10 |
| Cmd 01 | Return -- end program |
| Cmd 02 | Change -- re-run the search (NEWOPT: reposition + reload) |
| Cmd 03 | Search Customer -- ARR830 in customer mode; in batch mode re-runs the list load |
| Cmd 04 | Search Key Fields -- key pick screen (SCRN4) |
| Cmd 05 | Toggle Search -- switch customer/batch key (wrap-around) + re-search |
| Roll-up | Re-run the list load from the file position (no visible effect after the first full load) |
| 'X' = Select prompt | Shown in method mode only; selects the row's batch and ends |
| 'I' = Enq Details prompt | Shown; opens the detail enquiry (SCRN5/6/7) |

### 14.2 SCRN4 -- Available searches pick screen

Active, opened by Cmd 04. Two 30-character key description lines (the KEY data
area halves; their text is not determinable from the staged source -- intent per
the listing tail: line 1 Customer Number, line 2 Batch Number) with 'X' select,
Cmd 01 return and a date/time banner. Marking a line with 'X' activates that key
and re-runs the search; Cmd 01 or any other input returns to the list.

### 14.3 SCRN5/SCRN6/SCRN7 -- Detail enquiry screens

Active, opened by the 'I' selection. Title "Corporate Sponsor Student Details",
batch / customer / customer name header (the selected row's values), per-student
subfile (SFLSIZ 15 / SFLPAG 14): student #, student name, school number, class #,
course unit name; command text "Cmd 01 = End; Roll Keys to Page". Cmd 01 returns
to the list; the Cmd 02 / Cmd 09 entries defined on the format are not handled by
the program.

## 15. Reports

None. The display file carries the PRINT keyword, but the program performs no
print operation (no WRITE of print output to the display file); no printer files
are used.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Program | Called by | Purpose | Availability |
|---|---|---|---|---|
| 1 | SPM864 | SPM864CL | Main program (this module) | Available (SCSRC, staged) |
| 2 | DATE10 | SPM864 | System date with century for the banner | Available (CTLSRC) |
| 3 | ARR830 | SPM864 | Customer number search (Cmd 03) | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| 4 | ARR004 | SPM864 | Combine first/last/maiden name parts into a personal name | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| 5 | SGM527 | SPM864 | School access authority check (per list row) | Available (SCSRC, staged) |
| 6 | SGM580 | -- | NOT CALLED (no entry authorisation in the staged entry point) | n/a (absent by design of the staged code) |

### 16.2 Display Files

| File | Formats used |
|---|---|
| SPM864FM | All formats active: SCRN1 (entry + list control), SCRN2 (list subfile), SCRN3 (command text), SCRN4 (key pick, Cmd 04), SCRN5/SCRN6/SCRN7 (detail enquiry, 'I' selection) |

## 17. Error Handling

- No user-defined error messages exist in the staged source (compiled listing
  without a control specification section); any declared messages are "Unable to
  determine from source code."
- Display file data checks are the only enforced error conditions:
  - entry in the inactive search field (E1/E2) is rejected with a data check error
    (message position line 24, no message text defined).
  - in method mode, a changed subfile row with a blank selection cell is rejected
    by the selection field's data check (E3); the user must enter a character
    ('X' or 'I' produce an action, any other is cleared).
- File operations that can fail are handled by indicators: SETLL/READ end-of-file
  terminates the list load silently (empty or partial list); a failed SGMCLS chain
  keeps the row without an authority check; a failed ARCUST chain leaves the name
  blank. No retry, message or escalation is programmed for these cases.
- There is no *ON-ERROR / *INLR handling visible in the staged listing.

## 18. Security

- Entry authorisation: none in the staged entry point. SPM864CL makes no SGM580,
  GETUSR or user-profile call; access is enforced by the calling menu and by IBM i
  object authority on the controller program (BR-002).
- School-level row filtering: for each candidate row whose class resolves in the
  class master, SGM527 is called with the user's internal number (from the menu
  user profile, zero when absent) and the class's school number. Only 'Y' rows are
  shown; other rows are skipped silently (BR-008).
- Data access: every file is opened input-only; the module cannot modify data
  (BR-013).
- There is no additional menu-level or object-level control visible in the staged
  source beyond the above.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S633 Corporate Student Batch Enquiry] --> C[SPM864CL controller]
    C --> P[SPM864 main program]
    P --> D10[DATE10 system date]
    P --> A830[ARR830 customer search, Cmd 03]
    P --> S527[SGM527 school access authority, per row]
    P --> A004[ARR004 personal name builder]
    P --> F1[SPMSPR sponsor student file]
    P --> F2[SPMSPRL1 customer-keyed logical]
    P --> F3[ARCUST customer master]
    P --> F4[SGMCLS class master]
    P --> F5[MENUPRF menu user profile]
    P --> F6[MENUCTL menu control]
    P --> F7[SPM864FM display file]
    P --> F8[SSTMST student master, detail enquiry]
    P --> F9[SGMCCU course unit master, detail enquiry]
```

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart LR
    subgraph Staged in this module
      CLP[SPM864CL.CLP]
      RPG[SPM864.RPG]
      DSP[SPM864FM.DSPF]
    end
    subgraph Shared utilities staged
      DATE10[DATE10, CTLSRC]
      SGM527[SGM527]
      ARR830[ARR830, FASRC]
      ARR004[ARR004, FASRC]
      MENUPRF[MENUPRF profile]
    end
    subgraph Files not staged
      SPMSPR[SPMSPR + SPMSPRL1]
      ARCUST[ARCUST]
      SGMCLS[SGMCLS]
      SSTMST[SSTMST, detail enquiry]
      SGMCCU[SGMCCU, detail enquiry]
      MENUCTL[MENUCTL, CTLSRC]
    end
    CLP --> RPG
    RPG --> DSP
    RPG --> DATE10
    RPG --> ARR830
    RPG --> SGM527
    RPG --> ARR004
    RPG --> SPMSPR
    RPG --> ARCUST
    RPG --> SGMCLS
    RPG --> MENUPRF
    RPG --> MENUCTL
    RPG --> SSTMST
    RPG --> SGMCCU
```

## 21. Logical Architecture

- **Presentation:** fixed-format OPM display program: entry + list screen (SCRN1/
  SCRN2), command text (SCRN3), search-key pick screen (SCRN4) and the detail
  enquiry screens (SCRN5/SCRN6/SCRN7); subfile-based list (capacity 11 rows, 10
  per display page); indicator-driven field activation for the two search keys.
- **Application logic:** one main loop with per-key DO blocks; subroutines for
  search repositioning (NEWOPT), list load with filtering (LDSFLE), search-key
  management (TOGGLE/SETSRC), the key pick screen (KEYS) and the detail enquiry
  (DSPDTL, LDSFL2).
- **Data:** read-only access to two keys of the sponsor student file plus four
  lookup masters and two menu/profile files; authority enforcement delegated to
  SGM527 per row; customer name derivation delegated to ARCUST + ARR004.
- **Integration:** menu-driven entry with a batch parameter; method mode ('M')
  returns the selected row's batch number to the calling program (the parent
  module S629) via the pass-by-reference parameter.

## 22. Diagram Index

| Figure | File | Section |
|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | 9A.2 |

All diagrams are provided as mermaid source in the referenced sections; rendered
images are to be created separately.

## 23. Technical Observations

### 23.1 Code Complexity

- Small program (408 lines) with a single main loop and six subroutines, all
  active: NEWOPT, LDSFLE, TOGGLE, SETSRC, KEYS and DSPDTL + LDSFL2 (detail load).
- Two parallel read paths in LDSFLE (batch mode vs customer mode) with different
  duplicate-skip rules -- the batch-mode rule (skip when batch equals the last
  accepted batch) is the most surprising behaviour in the module.
- The row-counter/page-size comparison at line 270 does not stop the load (the
  read loop continues to end of file), and the RELOAD command tag (line 93) is
  unreachable because RELOAD is not defined on the display file -- both look like
  vestiges of a page-at-a-time loading design.

### 23.2 Notable Patterns

- Standard menu/profile pattern: MENUPRF chain for the internal user number,
  MENUCTL chain for the banner, DATE10 for the date (same family pattern as S629
  SPM863).
- "First occurrence per key" duplicate skipping via saved last-accepted variables,
  reset per search in NEWOPT.
- Silent per-row authority filtering (SGM527) instead of an entry-time school
  gate.
- Search-key toggling implemented as a counter (TOG 1/2) driving display-file
  indicators, with the key description stored in a 60-character data area (two
  30-character halves: "Customer Number", "Batch Number" per the listing tail).

### 23.3 Missing Documentation

- No control specification section in the staged RPG (compiled listing): declared
  messages, data-area initialisation (e.g. the KEY description data area) and
  prototypes are "Unable to determine from source code."
- The staged RPG listing carries **no description specifications** (no D-spec
  lines): every field used by the program comes from the display file's
  all-named record formats (the OPM rule of record-format names taking the place
  of D-specs) or from the file declarations, and the two parameter fields (batch
  number, method/enquiry flag) from the *ENTRY PLIST. Work fields that are used
  but have no staged definition (page size, row counter, search-key counter,
  internal user number, the last-accepted batch/customer pair, the duplicate-skip
  save variables, the name scratch field, and the SGM527 user/school/result
  fields) have their attributes inferred from usage only.
- The staged DSPF listing carries no keyed (K-spec) entries for the subfile
  record number fields (SFSTRT/SFSTR2); their types are as declared on the
  control formats.
- Physical file definitions (SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS, SGMCCU) are
  not staged; field layouts are documented from program usage and the sibling S629
  (SPM863) set.
- The SGM527 authority file and the ARR830 search index are not staged; behaviour
  is documented from call sites and the _SUBPROGRAMS README.
- No change log in the staged source; the display file's last save is 2005-07-13
  and the program header is 31/05/2005.

### 23.4 Staged Source Marker Interpretation (corrected)

- In this family of staged sources the specification letter sits in column 6 and
  a `*` immediately after it marks a comment line; `-`/`|`/digit characters in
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

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Type | Key used | Role | Staged status |
|---|---|---|---|---|
| SPMSPR | Physical | Batch number (SPSBCH) | List source, batch mode (SETLL + READ) | Not found (definition not staged; layout from S629 set and program usage) |
| SPMSPRL1 | Logical over SPMSPR | Customer number (SPSSNM) | List source, customer mode (SETLL + READ); keyed access renamed WPMSPRL1 | Not found (definition not staged) |
| ARCUST | Physical | Customer number | Customer display name (CHAIN) | Not found (definition not staged; layout from S629 set and program usage) |
| SSTMST | Physical | Student number | Student name (CHAIN) in the detail enquiry | Not found (definition not staged; layout from S629 set and program usage) |
| SGMCLS | Physical | Class number | Class school for SGM527 filter (CHAIN); school number and course unit in the detail enquiry | Not found (definition not staged; layout from S629 set and program usage) |
| SGMCCU | Physical | Course unit code | Course unit name (CHAIN) in the detail enquiry | Not found (definition not staged; layout from S629 set and program usage) |
| MENUPRF | Physical | User profile (MENPRF) | Internal user number (CHAIN) | Staged (_SUBPROGRAMS/MENUPRF.pf) |
| MENUCTL | Physical | Control key '1' | Control-centre banner text (CHAIN) | Available (CTLSRC) |

### A.2 Programs

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM864CL | Menu S633 | Controller (batch number + mode 'I') | Available (SCSRC, staged) |
| SPM864 | SPM864CL | Main program (this module) | Available (SCSRC, staged) |
| DATE10 | SPM864 | System date with century | Available (CTLSRC) |
| SGM527 | SPM864 | School access authority check (per row) | Available (SCSRC, staged) |
| ARR830 | SPM864 | Customer number search (Cmd 03) | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| ARR004 | SPM864 | Personal name combination (first/last/maiden) | Available (staged in _SUBPROGRAMS; source library FASRC per staged README) |
| SGM580 | -- | NOT CALLED -- no entry authorisation in the staged entry point | n/a (absent by design of the staged code) |
| GETUSR | -- | NOT CALLED (no CLP-level auth in this module) | n/a (absent by design of the staged code) |

### A.3 Display Files

| File | Staged | Formats |
|---|---|---|
| SPM864FM | Yes (this module folder) | SCRN1-SCRN7, all active (SCRN4 key pick via Cmd 04; SCRN5-SCRN7 detail enquiry via 'I') |

### A.4 Printer Files

None. (SPM864FM carries the PRINT keyword but no print operation is performed.)

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 5 external program calls, all available: DATE10 (CTLSRC), SGM527 (staged), ARR830
  and ARR004 (staged in _SUBPROGRAMS, FASRC source), plus SPM864 itself. No
  program-level Not found dependencies. SGM580/GETUSR are intentionally absent
  (documented, not a gap in the code).
- 8 database files referenced: 2 staged/known (MENUPRF staged, MENUCTL CTLSRC),
  6 definitions Not found (SPMSPR, SPMSPRL1, ARCUST, SSTMST, SGMCLS, SGMCCU) --
  layouts documented from program usage and the sibling S629 set.
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM864CL.CLP | 14 | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry/SPM864CL.CLP |
| SPM864.RPG | 408 | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry/SPM864.RPG |
| SPM864FM.DSPF | 220 | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry/SPM864FM.DSPF |

Full text in the staged source folder. The staged RPG is a compiled listing (file /
input / calculation sections; no control specification section).

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM864CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM864 | Main program (batch number, mode flag 'I') | This module folder |

No other calls. No SGM580/GETUSR/RTVUSRPRF, no work-file setup, no cleanup.

### D.2 SPM864 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century (banner) | CTLSRC (confirmed available) |
| ARR830 | Customer number search (Cmd 03) | _SUBPROGRAMS (ARR830.rpg; FASRC source) |
| SGM527 | School access authority check (per list row) | _SUBPROGRAMS (SGM527.rpg) |
| ARR004 | Personal name combination (name parts to name) | _SUBPROGRAMS (ARR004.rpg; FASRC source) |
