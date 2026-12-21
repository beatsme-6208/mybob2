# SPM872 -- Credit Note Enquiry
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.5) |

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

**Credit Note Enquiry** (menu S634) lets a user look up school credit notes by
customer number or by credit note number. The controller SPM872CL passes a credit
note number (zero when the caller supplies none) and a mode flag (default 'I' =
enquiry) to the main program SPM872. The main program displays a Credit Note
Search screen with two search fields, a "Now Searching on.." description line,
and a subfile of credit notes (credit note number, school, customer number,
customer name, amount incl. GST, status). A row marked 'I' opens the credit note
detail enquiry (SPM873); in maintenance mode ('M' flag) a row marked 'X' returns
the selected credit note number to the caller.

**Source condition (binding for this document):** all of the interactive logic in
the staged source is active. Lines that carry a `-` or `|` character in columns
4-5 of the sequence area are version-control change markers, not comments (the
section character sits in column 6 and column 7 is a space on those lines, so
none of them is commented out). Search-key activation, list loading, row
processing (marks 'X' and 'I', including the SPM873 call and the SGM527
cross-school filter), the toggle (Cmd 05) and the available-searches (Cmd 04)
screen are therefore all part of the documented behaviour. The residual items
are: the SPM873 program itself is not staged, the roll-up key is never enabled
(the end-of-list indicator is set before every display), and the credit note
file definitions are not staged.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM872CL.CLP | 14 | Controller: parameter defaults, single CALL to SPM872; no authorisation |
| SPM872.RPG | 335 | Main program: session init, search toggle, subfile load, main loop |
| SPM872FM.DSPF | 150 | Display file: SCRN1 (control + subfile), SCRN2 (subfile), SCRN3 (hints), SCRN4 (available searches) |

### 1.2 Scope

In scope: the controller entry, all session initialisation, the search setup and
main loop, subfile row build rules, the customer name rule, the cross-school
filter, the SPM873 drill-down call, and all screen layout.
Out of scope / not traceable: the internals of SPM873 (not staged) -- "Unable to
determine from source code."; the complete field definitions of SPMCNH,
SPMCNHL1 and RSPMCNH (file definitions not staged).

## 2. Program Overview

### 2.1 SPM872CL (CLP, controller)

1. Declares a credit note number parameter variable (decimal 8, 0) and a mode
   flag variable (1 character, initial value 'I').
2. Calls SPM872 with PARM(credit note number, mode flag).
3. Ends.

There is no RTVUSRPRF, no SGM580 / GETUSR authority call, no work-file setup.
When the menu calls the CLP without parameters, the credit note number defaults
to zero and the mode flag is 'I'.

### 2.2 SPM872 (RPG, main program)

A fixed-format OPM display program. It:

- receives two entry parameters: credit note number (8-digit numeric) and
  mode flag ('I' enquiry / 'M' maintenance);
- initialises the session: internal user number from the user preference record
  (keyed by signed-in user profile), system menu control record (banner), system
  date with century (DATE10), subfile page size (10), search toggle state, and
  pre-fill of the credit note number when a non-zero value was passed;
- runs the main loop (labelled RELOAD TAG ... END TAG): writes the exit-hint
  screen (SCRN3), displays the search screen (EXFMT SCRN1 with subfile SCRN2),
  and handles the commands (Cmd 01 Return; Cmd 03 customer search when the
  customer key is active; Cmd 04 available-searches screen; Cmd 05 toggle
  search key; 02 re-run with a newly entered search value; 03 roll-up, enabled
  only while the end-of-list indicator is off); then processes subfile row marks
  ('X' select in maintenance mode, 'I' detail via SPM873, other marks cleared);
- when the subfile has no rows (no matching or authorised records), the loop
  simply re-displays the screen;
- ends with SETON LR / RETRN.

Subroutines:

| Subroutine | Purpose | Status in staged source |
|---|---|---|
| NEWOPT | Re-display: clear subfile, position the search (SETLL by credit note # when the credit note key is active, by customer # when the customer key is active), then load rows | Active |
| LDSFLE | Load subfile rows: read credit note header (by credit note # or by customer #) from the search position to the end of the matching records, apply the SGM527 school access filter, build the row (incl. customer name via ARCUST / ARR004), write the row; set the end-of-list indicator when the read fails | Active (the read run is not limited to one page; see section 23) |
| TOGGLE | Advance the search toggle (customer number = 1, credit note number = 2, with wrap-around 2 to 1), set exactly one of the two search-key indicators, and run SETSRC | Active |
| SETSRC | Set the "Now Searching on.." description from the key table and zero the inactive search field | Active |
| KEYS | Available-searches screen (SCRN4) with 'X' selection of a key | Active (called by the Cmd 04 handler) |

### 2.3 SPM872FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN2 | Subfile (SFLSIZ 12 / SFLPAG 11): Sel (1A, data check), C/N # (8Y0), Str (3Y0), Customer# (9Y0), Name-Account (38A), Sts (1A) -- header line shows: Sel, C/N #, Str, Customer#, Name-Account, Sts |
| SCRN1 | Subfile control (SFLCTL): system control name (banner), date (yellow), "Credit Note Search -" title, time, "Now Searching on.." + 30-char search description (pink), Customer # field (active/highlighted when the customer key is on), Credit Note # field (active/highlighted when the credit note key is on), subfile display. Command keys: Cmd 01, Cmd 03 (when customer key on), Cmd 04, Cmd 05, Roll-up 03 (disabled at end of list), Change 02. (The program initialises an internal page-size value of 10 that no statement consumes; see section 23.) |
| SCRN3 | Exit-control hint screen written before the search screen: Cmd 01 = Return; Cmd 03 = Search Customer (when customer key on); Cmd 04 = Search Key Fields; Cmd 05 = Toggle Search; 'X' = Select (when maintenance mode on); Roll Key To Page; 'I' = Enq Details |
| SCRN4 | Available-searches overlay ("SPM872-2", "Display Available Searches -"): two selectable rows with 1A select marks and 30-char key descriptions (Customer Number, Credit Note Number), system control name, date, time. Keys: Cmd 01 = Return, 'X' to Select |

Message line is row 24 (MSGLOC); the display file declares PRINT (no printer
format is used by the staged program).

## 3. Functional Specification

### 3.1 Entry and Session Initialisation

1. Entry parameters: credit note number (zero when not supplied) and mode flag
   ('I' from the menu; 'M' possible from a calling program).
2. Internal user number: the user preference record (MENUPRF) is chained by the
   signed-in user profile. When the record is found, the stored internal user
   number (field MENUSR) is used; when it is not found, the internal user number
   is set to zero. The value is passed to the SGM527 school access check for
   every candidate row.
3. System menu control record (MENUCTL) is opened, chained (standard house
   pattern) and closed; the system name drives the banner control fields.
4. The current system date with century is obtained from DATE10 and shown on
   the banner (day/month/year format).
5. An internal page-size value is initialised to 10 (not consumed by any other
   statement); the row counter is zeroed.
6. Search toggle: starts at 0. If the entry credit note number is not zero, the
   credit note number field is pre-filled and the toggle is set to 1. The TOGGLE
   routine then increments the toggle (customer number search = 1, credit note
   number search = 2), wraps the value back to 1 when it exceeds 2, and sets
   exactly one of the two search-key indicators; at entry this makes the
   customer-number key active (no credit note number passed) or the
   credit-note-number key active (credit note number passed).
7. SETSRC copies the active key's description ("Customer Number" / "Credit Note
   Number") to the "Now Searching on.." line and zeros the inactive search field.
8. Mode flag: 'M' turns on the maintenance-selection indicator (enabling the
   'X' row mark); 'I' leaves it off.
9. NEWOPT clears the subfile, positions the search (SETLL SPMCNH by credit note
   number when the credit note key is active; SETLL SPMCNHL1 by customer number
   when the customer key is active), then loads rows (LDSFLE) from that position
   to the end of the matching records; rows are written only for schools the user
   is authorised for, and the subfile display start position is reset to row 1
   when the load ends.

### 3.2 Main Loop (search screen)

1. The exit-hint screen (SCRN3) is written, then the search screen (SCRN1 with
   subfile SCRN2) is displayed.
2. Cmd 01 (Return): end the program (SETON LR, RETRN). No data is changed.
3. Cmd 03 (Search Customer), enabled only when the customer search key is active
   (the display file shows the key only while that key is active): call the
   customer alpha index search (ARR830, started with the current customer number,
   an ALLOW flag of 'N' and an output flag of 0). When a customer number is
   returned, copy it to the Customer # field, re-run the search setup (NEWOPT)
   and re-display. If the search returns zero (no customer chosen), the search
   screen is re-displayed without re-running the search.
4. Cmd 04 (Search Key Fields): show the SCRN4 available-searches overlay; marking
   a key 'X' selects it (the toggle is set to that key and the search is re-run)
   and returns to the search screen. Cmd 05 (Toggle Search): switch to the other
   search key (the newly inactive field is zeroed) and re-run the search. 02 (a
   new search value was entered on the screen): re-run the search with the
   entered value. 03 (roll-up): continue loading from the current file position;
   the key is enabled only while the end-of-list indicator is off, which in the
   staged source never happens at display time (see section 23).
5. After display: if the subfile has no rows (no matching or authorised records)
   the program returns to the top of the loop and re-displays the screen.
6. Row selection processing (when the subfile has rows): for each row the user
   marked -- mark 'X' with the maintenance indicator on: copy the row's credit
   note number to the entry parameter and end (the caller receives the selected
   credit note number); mark 'I': clear the mark, and call SPM873 (credit note
   detail enquiry) with the row's credit note number and the enquiry flag 'I';
   any other non-blank mark (including 'X' in enquiry mode): clear it.
   Processing repeats until no more marked rows remain, then re-displays.

### 3.3 Subfile Row Build (LDSFLE)

For each row: read the next credit note header record (SPMCNH when the credit
note key is active, SPMCNHL1 when the customer key is active), starting from the
search position; when the read fails (end of the matching records), set the
end-of-list indicator (which disables the roll-up key), reset the subfile
display start position to row 1, and stop.
For each record found: call SGM527 with the internal user number and the
record's school code; when the result is not 'Y', skip the record (user not
authorised for that school). Otherwise build the row: credit note number,
school code, customer number, status, amount = credit note total + GST; customer
name = business name when present, else the ARR004-compressed 40-character form
of the first/middle/maiden name parts, else blank. Write the row to the subfile.

## 4. Logical Application Structure

- **Controller layer (CL):** SPM872CL -- parameter defaults and hand-off only.
- **Presentation layer (RPG display program):** SPM872 -- screen loop, search
  setup, subfile build, command handling.
- **Service utilities:** DATE10 (date), ARR830 (customer alpha search), ARR004
  (name compression), SGM527 (school access check, called per candidate row),
  SPM873 (detail enquiry, called for row mark 'I'; program not staged).
- **Data layer:** SPMCNH / SPMCNHL1 (credit note header, two keys), ARCUST
  (customer master), MENUPRF (user preference), MENUCTL (menu control).
- **Display file:** SPM872FM (4 record formats).

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

Entry: menu S634 calls SPM872CL with (optionally) a credit note number; the
controller defaults the mode flag to 'I' and calls SPM872. SPM872 reads the user
preference and menu control records, gets the system date via DATE10, initialises
the search toggle (pre-filling the credit note number when one was passed, which
selects the credit-note-number key; otherwise the customer-number key is
selected), and positions and loads the subfile for the schools the user is
authorised for. The main loop then displays the exit hints and the search screen.
The user can press Cmd 01 to end; Cmd 03 runs the ARR830 customer alpha search
(customer key active), Cmd 04 opens the available-searches screen, Cmd 05
toggles the search key, Cmd 02 re-runs the search with a newly entered value, and
the row marks ('X' select for the caller in maintenance mode, 'I' detail via
SPM873, other marks cleared) are processed. With an empty subfile the loop simply
re-displays the screen until Return is pressed.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S634 Credit Note Enquiry] --> B[SPM872CL passes credit note number and mode flag I]
    B --> C[Read user preference and menu control record]
    C --> D[Get system date with century via DATE10]
    D --> E{Entry credit note number not zero}
    E -->|yes| F[Pre-fill Credit Note # field and set toggle to credit note search]
    E -->|no| G[Initialise toggle to customer number search]
    F --> H[TOGGLE increments toggle state]
    G --> H
    H --> I{Mode flag is M}
    I -->|yes| J[Maintenance selection indicator on]
    I -->|no| K[Enquiry mode]
    J --> L[NEWOPT: clear subfile, SETLL on the active key, load rows with the SGM527 school filter]
    K --> L
    L --> M[Display SCRN3 hints and SCRN1 search screen with the loaded rows]
    M --> N{User action}
    N -->|Cmd 01 Return| O[SETON LR and RETRN, no changes]
    N -->|Cmd 03, customer key active| P[ARR830 customer alpha search; chosen number re-runs the search, zero re-displays]
    P --> L
    N -->|Cmd 04 available searches, key marked X| R[Select that key, re-run the search]
    R --> L
    N -->|Cmd 05 toggle| S[Switch key, zero the other field, re-run the search]
    S --> L
    N -->|Cmd 02 new search value| T[Re-run the search with the entered value]
    T --> L
    N -->|Row mark I| U[Clear mark, call SPM873 detail, return to the list]
    U --> M
    N -->|Row mark X, maintenance mode| V[Return the row credit note number to the caller, end]
    N -->|Other row mark| W[Clear the mark, re-display]
    W --> M
```

## 6. Decision Logic

| # | Decision | Source of value | Outcomes |
|---|---|---|---|
| D1 | Entry credit note number not zero? | Caller parameter | yes: pre-fill Credit Note # field, toggle = 1; no: fields zeroed, toggle = 0 |
| D2 | Toggle value after TOGGLE | 1 = customer number search, 2 = credit note number search (wraps back to 1 above 2) | Sets exactly one of the two search-key indicators, highlights the matching field, sets the "Now Searching on.." description and zeros the other field |
| D3 | Mode flag = 'M'? | Caller parameter | yes: maintenance-selection indicator on ('X' row mark allowed); no: enquiry mode |
| D4 | Customer search key active? (indicator 41) | Toggle (set at entry, changed by Cmd 04/05) | yes: Cmd 03 enabled, SETLL by customer #, read SPMCNHL1, Customer # field highlighted/editable; no: none of these |
| D5 | Credit note search key active? (indicator 42) | Toggle (set at entry, changed by Cmd 04/05) | yes: SETLL by credit note #, read SPMCNH, Credit Note # field highlighted/editable; no: none of these |
| D6 | Customer master record found? | Chain by customer number | yes: business name or compressed personal name on the row; no: blank name, row still built |
| D7 | User authorised for the record's school? | SGM527 result 'Y' | yes: build row; no: skip record |
| D8 | Read returned a record? | File read status | yes: continue; no: set end-of-list indicator (disables the roll-up key) and end the load |
| D9 | Row mark = 'X' and maintenance on? | Row Sel field | yes: copy credit note # to entry parameter, end |
| D10 | Row mark = 'I'? | Row Sel field | yes: clear mark, call SPM873 with credit note # and 'I'; other marks: clear |
| D11 | Subfile has rows? | Subfile display state | no: re-display screen; yes: process marked rows |

## 7. State Transitions

| State | Entered by | Exits to | By |
|---|---|---|---|
| Initialisation | Program start | Search screen (rows loaded) | NEWOPT / LDSFLE at entry |
| Search screen (rows loaded) | NEWOPT / loop re-entry | Detail enquiry (SPM873) via 'I'; caller with selected credit note # via 'X' (maintenance); Search screen via Cmd 01 or any re-search | as listed |
| Search screen (subfile empty) | NEWOPT with no matching/authorised records | Search screen | Any non-Cmd-01 key (re-display) |
| Customer alpha search (ARR830) | Cmd 03 with customer key active | Search screen | customer number returned (re-search) or none (re-display) |
| Available searches (SCRN4) | Cmd 04 | Search screen | key selected (re-search) or Cmd 01 |
| Detail enquiry (SPM873) | Row mark 'I' | Search screen | SPM873 returns |
| Ended | SETON LR / RETRN | -- | Cmd 01 or 'X' selection |

## 8. Business Rules

(Full text from `SPM872-Business-Rules-Wiki.md`, section 4.)

### BR-001: No additional user authorisation at module entry
Access to the module is enforced by the calling menu and by IBM i object
authority. The controller performs no SGM580 / GETUSR style authority call
before running the main program.
Source: SPM872CL.CLP lines 7-14.

### BR-002: Two parameters are passed from the controller
The controller passes (a) a credit note number (decimal, 8 digits; zero when the
caller supplies none) and (b) a mode flag initialised to 'I' (enquiry). A value
of 'M' switches the module to maintenance mode.
Source: SPM872CL.CLP lines 9-12; SPM872.RPG entry parameter list.

### BR-003: A supplied credit note number pre-fills the search
If the credit note number passed at entry is not zero, it is pre-filled into the
Credit Note # search field and the search toggle is initialised so that the
credit-note-number search is the intended active key.
Source: SPM872.RPG lines 73-78.

### BR-004: Two search modes -- customer number or credit note number
The module supports two search keys: Customer Number and Credit Note Number. The
active key is shown highlighted on screen, described on the "Now Searching on.."
line, and used to position the search (by customer number over the credit note
header by customer, by credit note number over the credit note header). At any
time exactly one search key is active: the TOGGLE routine sets the matching
search-key indicator, clears the other, and runs SETSRC, which copies the active
key's description to the "Now Searching on.." line and zeros the inactive search
field. The key is changed with Cmd 05 (toggle) or by marking a key 'X' on the
available-searches screen (Cmd 04).
Source: SPM872.RPG lines 69-81, 270-289 (TOGGLE, including wrap-around and the
indicator-setting loop), 193-196, 295-304 (SETSRC), 310-331; key list lines
332-335.

### BR-005: Enquiry mode vs maintenance mode
The second parameter selects the mode: 'I' (enquiry, the menu default) allows
only the enquiry action on a row; 'M' (maintenance) additionally allows the 'X'
selection mark on a row. In enquiry mode a row marked 'X' is cleared without
action.
Source: SPM872.RPG lines 83-86; lines 150-172 (row-selection loop; 'X' only
honoured when the maintenance indicator is on).

### BR-006: Customer number lookup uses the customer alpha search
When the customer search key is active (the default at entry when no credit note
number was passed), the customer search command (Cmd 03) opens the customer alpha
index search (ARR830), which is started with the current customer number, an
ALLOW flag of 'N' and an output flag of 0. If the user does not choose a customer
(the search returns zero), the search screen is re-displayed without re-running
the search; otherwise the returned customer number fills the Customer # field and
the credit note search is re-run with it. The command key is only enabled while
the customer search key is active.
Source: SPM872.RPG lines 101-113 (Cmd 03 handler; zero return re-displays,
non-zero re-runs the search); ARR830 header (Customer Alpha Index Search) and
entry parameter list (OUTNBR, ALLOW, OUTINV).

### BR-007: List columns
Each credit note row displays: credit note number, school code, customer number,
customer name (38 characters), amount (credit note total plus GST, 7 digits 2
decimals, currency format), and a one-character status.
Source: SPM872.RPG lines 232-241; SPM872FM.DSPF SCRN2 lines 11-22.

### BR-008: Customer name display rule
The customer name on a row is the customer's business name when one is recorded;
otherwise it is the compressed (40-character) form of the first / middle / maiden
name parts built by the name-utility (ARR004). If no customer master record is
found, the name field is blank.
Source: SPM872.RPG lines 242-255.

### BR-009: Cross-school access filtering
When loading rows, each candidate credit note is checked against the signed-in
user's school access authority (SGM527, called with the internal user number and
the credit note's school code). Rows for schools the user is not authorised for
are skipped.
Source: SPM872.RPG lines 221-230; SGM527.rpg header.

### BR-010: Result list loading and the roll-up key
The result list is a subfile sized by the display file to 12 rows with an
11-row page. The load routine reads matching credit note records sequentially
from the search position until the end of the matching records and writes a row
for each record the user is authorised for. The program initialises an internal
page-size value of 10, but no statement consumes it, so the read run is not
limited to one page; rows written beyond the subfile's 12-row capacity are not
retained. When the read reaches the end of the matching records, the end-of-list
indicator is set, which disables the roll-up key (03); because the read run
always reaches the end before the screen is displayed, the roll-up key is not
offered on the screen in the staged source.
Source: SPM872.RPG line 63, 203-264 (LDSFLE read run; end-of-list indicator set
at end of file; subfile display start position reset); SPM872FM.DSPF lines
26-27, 32.

### BR-011: Enquiry-only -- no data is changed
The module only reads files (all file specifications are input mode) and the
staged source contains no update, delete or write to any data file. Returning
from the module changes nothing.
Source: SPM872.RPG file specification lines 15-22.

### BR-012: System banner
The screen banner shows the system name from the system menu control record
(chained at start), the current date with century (from the DATE10 date utility),
and the time.
Source: SPM872.RPG lines 55-57, 60-61; SPM872FM.DSPF lines 43-55.

### BR-013: Maintenance-mode selection returns the credit note number
In maintenance mode, marking a row 'X' records that row's credit note number
into the program's entry parameter (so the calling program receives the selected
credit note number) and ends the program.
Source: SPM872.RPG lines 153-157 (when marked 'X' and the maintenance indicator
is on: copy row credit note # to entry parameter, end program).

### BR-014: Enquiry drill-down to credit note details
Marking a row 'I' clears the mark, calls the credit note detail enquiry program
(SPM873) with the row's credit note number and the enquiry flag, and returns to
the list. Any other mark on the row is cleared without action. The SPM873
program itself is not staged, so its internal behaviour is "Unable to determine
from source code."
Source: SPM872.RPG lines 158-170 (mark 'I': clear, call SPM873 with credit note
# and 'I'; other marks cleared).

## 9. User Stories

(Full text from `SPM872-User-Stories.md`.)

### US-001 | Open the Credit Note Enquiry from the menu
As a **school administration user**, I want to open the Credit Note Enquiry from
the menu, so that I can look up credit notes for my school.
Priority: P0 | Confidence: High
Acceptance criteria:
- When I choose the menu option, the controller passes a credit note number of
  zero (or the value supplied by the caller) and the mode flag 'I' to the
  program.
- The Credit Note Search screen is displayed (green-screen title:
  'Credit Note Search -').
- No extra user-authority prompt is shown at entry (no SGM580 / GETUSR call in
  the staged entry path).
- The user preference record (keyed by my user profile) and the system menu
  control record are read to set up the session.
Business rules covered: BR-001, BR-002, BR-012

### US-002 | Start the search from a credit note number supplied by the caller
As a **school administration user**, I want a credit note number I already know
to be pre-filled when I open the module, so that I can go straight to that
credit note.
Priority: P1 | Confidence: High
Acceptance criteria:
- When the caller passes a non-zero credit note number, it appears in the
  Credit Note # field on entry.
- The search toggle is initialised to the credit-note-number search.
- When no credit note number is passed, the field is zero and the toggle is
  initialised to the customer-number search.
- The pre-filled value positions the search: the list loads the credit notes
  starting from the supplied credit note number.
Business rules covered: BR-002, BR-003, BR-004

### US-003 | See the system banner, date and time
As a **school administration user**, I want the screen to show the system name,
the current date and time, so that I always know which system and which day I am
working in.
Priority: P2 | Confidence: High
Acceptance criteria:
- The banner shows the system name from the system menu control record.
- The date is the current system date with century (from the DATE10 date
  utility), formatted day/month/year.
- The time is shown on the banner and on the available-searches screen.
Business rules covered: BR-012

### US-004 | Choose between searching by customer number or by credit note number
As a **school administration user**, I want to search credit notes either by
customer number or by credit note number, so that I can find a credit note from
whichever reference I have.
Priority: P0 | Confidence: High
Acceptance criteria:
- The module offers two search keys: Customer Number and Credit Note Number.
- The active key is highlighted on screen and described on the "Now Searching
  on.." line; the inactive key field is zeroed.
- The toggle command (Cmd 05) switches between the two keys; the available
  search screen (Cmd 04) lists both keys and allows selecting one by marking it
  'X'.
- When the customer-number key is active, the list is positioned by customer
  number; when the credit-note-number key is active, it is positioned by credit
  note number.
- Switching keys zeros the field of the key that becomes inactive, so the search
  always starts from the active key's value.
Business rules covered: BR-004

### US-005 | Find a customer number using the customer alpha search
As a **school administration user**, I want to look up a customer by name when
the customer search key is active, so that I do not have to remember customer
numbers.
Priority: P1 | Confidence: High
Acceptance criteria:
- Pressing the customer search command (Cmd 03, enabled only while the customer
  search key is active) opens the customer alpha index search (program ARR830).
- If no customer is chosen (the search returns zero), the search screen is
  re-displayed without re-running the search; the command can be pressed again to
  retry.
- The returned customer number fills the Customer # field and the credit note
  search is re-run with it.
Business rules covered: BR-006

### US-006 | Browse the matching credit notes in a list
As a **school administration user**, I want to see the matching credit notes as
a list, so that I can scan customer, amount and status at a glance.
Priority: P0 | Confidence: High
Acceptance criteria:
- Each row shows: credit note number, school code, customer number, customer
  name, amount (credit note total plus GST, currency format), and a
  one-character status.
- The customer name is the business name when the customer has one; otherwise a
  compressed 40-character form of the personal name parts; blank when no
  customer master record exists.
- The list is a 12-row subfile with an 11-row page; the load runs from the
  search position to the end of the matching records (the program initialises a
  page-size value of 10 that no statement consumes, and the roll-up key is
  disabled because the end-of-list indicator is set before every display).
Business rules covered: BR-007, BR-008, BR-010

### US-007 | Be limited to schools I am authorised to access
As a **school administration user**, I want credit notes from schools I am not
authorised for to be excluded from my list, so that I only see data I may see.
Priority: P0 | Confidence: High
Acceptance criteria:
- For each candidate credit note, the system checks my school access authority
  (program SGM527, called with my internal user number and the credit note's
  school code).
- Rows for schools I am not authorised for are skipped and do not appear in the
  list.
Business rules covered: BR-009

### US-008 | Open the credit note detail enquiry from a list row
As a **school administration user**, I want to open the full credit note detail
for a row by marking it 'I', so that I can inspect the credit note lines.
Priority: P0 | Confidence: High for the call; detail behaviour "Unable to
determine from source code." (SPM873 is not staged)
Acceptance criteria:
- Marking a row 'I' clears the mark and calls the credit note detail enquiry
  (program SPM873) with the row's credit note number and the enquiry flag.
- After the detail enquiry returns, the search screen is shown again.
- Any mark on a row other than 'I' (or 'X' in maintenance mode) is cleared
  without action.
Business rules covered: BR-014

### US-009 | Select a credit note in maintenance mode
As a **school administration user with maintenance access**, I want to mark a
row 'X' so that the calling program receives the credit note number I selected.
Priority: P1 | Confidence: High
Acceptance criteria:
- Only when the module was started in maintenance mode ('M' flag) is the 'X'
  mark accepted.
- Marking 'X' records the row's credit note number into the program's entry
  parameter and ends the module, so the caller receives the selected number.
- In enquiry mode ('I', the menu default) the 'X' mark is not accepted.
Business rules covered: BR-005, BR-013

### US-010 | Return from the module without changing anything
As a **school administration user**, I want to return at any time and be sure
nothing was changed, so that enquiring is risk-free.
Priority: P0 | Confidence: High
Acceptance criteria:
- Pressing Cmd 01 (Return) ends the module normally.
- The module is enquiry-only: the staged source contains no update, delete or
  write to any data file (all data files are opened input-only).
Business rules covered: BR-011

## 9A. Embedded ERD (Business View)

(Full content of `SPM872-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Credit Note Header | SPMCNH (and SPMCNHL1, keyed by customer number) | Credit Note Number | The data being enquired: search source and list rows |
| Customer Master | ARCUST | Customer Number | Name lookup for list rows (business name or compressed personal name) |
| User Menu Preference | MENUPRF | User Profile | Session setup: internal user number for the signed-in user |
| Menu Control | MENUCTL | (single system record) | Session setup: system name for the screen banner |

A keyed file RSPMCNH (opened in the program as WPMDNHL1) is also declared but is
never referenced by any logic; it is treated as vestigial and is not modelled.

### 9A.2 ERD Diagrams

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CREDIT_NOTE_HEADER {
        numeric credit_note_number PK
        numeric school_code
        numeric customer_number FK
        character status
        decimal total_amount
        decimal gst_amount
    }
    CUSTOMER_MASTER {
        numeric customer_number PK
        string business_name
        string first_name
        string middle_last_name
        string maiden_name
    }
    USER_MENU_PREFERENCE {
        string user_profile PK
        string job_queue_override
        numeric user_number
    }
    MENU_CONTROL {
        string system_name
        string system_name_centered
        string short_name
        string screen_name
    }
    CREDIT_NOTE_HEADER }o--|| CUSTOMER_MASTER : "billed to"
```

### 9A.3 Entity Definitions

#### 9A.3.1 Credit Note Header (SPMCNH / SPMCNHL1)

Credit notes issued by a school, keyed by credit note number; SPMCNHL1 provides
the same records keyed by customer number (the customer-search key). The
physical file definitions are not staged; the fields below are those actually
used by the staged program.

| Field | Type | Business meaning |
|---|---|---|
| Credit Note Number | numeric (8) | Credit note key; search key and row value |
| School Code | numeric (3) | School that issued the credit note; used by the per-row school access check |
| Customer Number | numeric (9) | Customer the credit note is issued to; second search key |
| Credit Note Status | character (1) | Status shown on each list row |
| Total Amount | numeric (money) | Credit note amount before tax |
| GST Amount | numeric (money) | Tax on the credit note; row amount = Total Amount + GST Amount |

Complete field list: "Unable to determine from source code" (file definition not staged).

#### 9A.3.2 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer Number | numeric (9) | Customer key |
| Business Name | string (30) | Preferred display name for business customers |
| First Name | string (12) | Personal name part 1 |
| Middle or Last Name | string (16) | Personal name part 2 |
| Last or Maiden Name | string (16) | Personal name part 3 |

The staged definition contains many further fields (addresses, contact, flags);
only the fields used by this module are listed.

#### 9A.3.3 User Menu Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User Profile | string (10) | Signed-in IBM i user profile (key) |
| User Number | numeric (5) | Internal user number used by authority checks |
| Users Override JobQ | string (10) | Per-user job queue override (not used by this module) |

#### 9A.3.4 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| System Name | string (40) | System name for the banner |
| System Name Centered | string (40) | Centre-aligned system name (display file field) |
| Short Name | string (10) | Short system name |
| Screen Name | string (78) | Menu screen name |
| Fastpath User 01-05 | string (10) each | Fastpath user entries (not used by this module) |

### 9A.4 Relationship Descriptions

- CREDIT_NOTE_HEADER "billed to" CUSTOMER_MASTER: every credit note carries a
  customer number that references the customer master. The staged lookup is a
  chain on the customer number; when no customer record is found, the row name
  is displayed blank (the credit note row is still shown).
- USER_MENU_PREFERENCE and MENU_CONTROL are standalone session-lookup records
  with no foreign-key relationship to the credit note entities. The user
  preference record is keyed by the signed-in user profile; the menu control
  record is a single system-wide record.
- The school code on the credit note header is the anchor for the cross-school
  access check (SGM527, called per candidate row); the school and school-
  authority files themselves are used inside SGM527 and are not opened directly
  by this module.

### 9A.5 Key Design Notes

1. Two access paths to the same data: SPMCNH (by credit note number) and
   SPMCNHL1 (by customer number) -- the logical file lets the customer search
   start from the first credit note of a customer and read sequentially.
2. The amount shown on a row is computed in the program (total + GST); the
   files store the two components separately.
3. The display file (SPM872FM) holds the 12-row / 11-page subfile that presents
   the credit note header rows; it is not modelled as an entity.
4. The declared-but-never-used file RSPMCNH (opened as WPMDNHL1) suggests an
   earlier or alternate keyed access to the credit note data that was removed
   from the logic.

### 9A.6 Known Gaps and Migration Notes

- Physical file definitions for SPMCNH, SPMCNHL1 and RSPMCNH / WPMDNHL1 are not
  staged; field types above are derived from program usage. Full definitions:
  "Unable to determine from source code."
- The row-loading, name-lookup and school-filter logic that exercises the
  CREDIT_NOTE_HEADER to CUSTOMER_MASTER relationship is active in the staged
  source (see section 23 and the Business Rules Wiki, section 11, for the
  residual gaps such as the not-staged SPM873 program and file definitions).
- Migration: the two-key design (by note number / by customer) maps directly to
  two indexed queries on a single credit note table; the customer name join is
  left-outer (blank name when the customer is missing).

## 10. Validation Rules

| # | Rule | Field / Condition | Failure behaviour |
|---|---|---|---|
| V1 | Customer # is numeric (9 digits) | Customer # input field | IBM i default data-check message on message line 24; entry rejected (display file CHECK(ER)) |
| V2 | Credit Note # is numeric (8 digits) | Credit Note # input field | IBM i default data-check message on message line 24; entry rejected (display file CHECK(ER)) |
| V3 | Row mark is 'X' or 'I' | Row Sel field (1A, data check) | Any other non-blank mark is cleared without action; 'X' is acted on only in maintenance mode (in enquiry mode it is cleared) |
| V4 | Search key active | Search fields | Always exactly one key is active (entry default or selected via Cmd 04/05); the active field is highlighted and editable, the inactive field is protected and zeroed |
| V5 | Non-zero customer number returned by ARR830 | Cmd 03 | A zero return re-displays the search screen without re-running; a non-zero return fills the field and re-runs the search |

## 11. Business Objects

| Business Object | Description |
|---|---|
| Credit Note | A school-issued credit note identified by credit note number; has a school, a customer, a status, a total amount and a GST amount (SPMCNH) |
| Customer | An account in the customer master identified by customer number; has a business name and personal name parts (ARCUST) |
| Search Session | The in-flight search state: active key (customer number or credit note number), start values, subfile position and page size |
| Subfile Row | One displayed credit note: credit note number, school, customer number, name, amount incl. GST, status, selection mark |
| Session User | The signed-in user: profile, internal user number (from user preference), school access authority (via SGM527) |
| Menu Control | The system-wide control record providing the banner system name (MENUCTL) |

## 12. Database Analysis

### 12.1 Credit Note Header (SPMCNH)

Open: input, keyed. Key used: credit note number (SETLL/READ when the credit
note key is active). Fields used: credit note number, school code, customer
number, status, total amount, GST amount.
Definition not staged; complete list "Unable to determine from source code."

### 12.2 Credit Note Header by Customer (SPMCNHL1)

Open: input, keyed (logical over the credit note header, keyed by customer
number). Key used: customer number (SETLL/READ when the customer key is
active). Same field usage as 12.1.

### 12.3 Customer Master (ARCUST)

Open: input, keyed. Key used: customer number (CHAIN in the row build). Fields
used: business name, first name, middle or last name, last or maiden name.
Definition staged in _SUBPROGRAMS (many additional fields not used here).

### 12.4 User Menu Preference (MENUPRF) and Menu Control (MENUCTL)

MENUPRF: input, keyed by user profile; CHAIN at start; fields used: user number.
MENUCTL: input, opened and CHAINed at start (standard house pattern), closed
immediately; fields used: system name (banner). Definitions staged in
_SUBPROGRAMS.

### 12.5 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

See section 9A for the full ERD (entity overview, definitions, relationships and
the erDiagram block).

## 13. Data Flow

1. Caller (menu) -> SPM872CL: optional credit note number.
2. SPM872CL -> SPM872: credit note number (default 0), mode flag (default 'I').
3. MENUPRF -> SPM872 (CHAIN by user profile): internal user number.
4. MENUCTL -> SPM872 (CHAIN): system name for the banner.
5. DATE10 -> SPM872: system date with century (banner).
6. SPM872 (entry parameter) -> Customer # / Credit Note # fields (pre-fill).
7. SPM872 -> ARR830 (Cmd 03, customer key active): current customer number;
   ARR830 -> SPM872: chosen customer number -> Customer # field -> NEWOPT.
8. SPMCNH / SPMCNHL1 -> SPM872 (SETLL/READ): credit note header records.
9. SPM872 -> SGM527 (per candidate row): internal user number + school code;
   SGM527 -> SPM872: 'Y'/not-'Y' (skip when not 'Y').
10. ARCUST -> SPM872 (CHAIN in the row build): customer name parts.
11. SPM872 -> ARR004 (per row, when no business name): first/middle/maiden name
    parts; ARR004 -> SPM872: compressed 40-character name.
12. SPM872 -> subfile SCRN2: built rows (display).
13. SPM872 -> SPM873 (row mark 'I'): credit note number + 'I'.
14. SPM872 -> caller (row mark 'X' in maintenance mode): selected credit note
    number via the entry parameter.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Credit Note Search screen (subfile control)

(green-screen title: 'Credit Note Search -'; display file id 'SPM872-1')

| Area | Field (business name) | Attribute |
|---|---|---|
| Banner | System control name (MENUCTL system name) | right-indented, white |
| Banner | Date (system date with century) | day/month/year, yellow |
| Title | "Credit Note Search -" | white, right-indented |
| Banner | Time | yellow |
| Row 4 | "Now Searching on.." + search description (30 chars) | pink/white |
| Row 6 | Customer # (9-digit numeric, zero-decimal) | editable when customer key active, protected/highlighted when inactive, turquoise/pink |
| Row 7 | Credit Note # (8-digit numeric, zero-decimal) | editable when credit note key active, protected/highlighted when inactive, turquoise/pink |
| Subfile header | "Sel   C/N # Str Customer#     Name-Account Sts" | underlined, white |
| Subfile (SCRN2) | Sel (1A, data check) | row selection mark ('X' / 'I') |
| Subfile (SCRN2) | C/N # (credit note number, 8Y0) | blue |
| Subfile (SCRN2) | Str (school code, 3Y0) | -- |
| Subfile (SCRN2) | Customer# (customer number, 9Y0) | blue |
| Subfile (SCRN2) | Name-Account (customer name, 38A) | yellow |
| Subfile (SCRN2) | Amount (total + GST, 7Y2, currency format) | pink |
| Subfile (SCRN2) | Sts (status, 1A) | -- |

Command keys: Cmd 01 (Return), Cmd 03 (Search Customer, when customer key
active), Cmd 04 (Search Key Fields), Cmd 05 (Toggle Search), Roll-up 03
(disabled at end of list), Change 02. Subfile: KEEP, BLINK, OVERLAY, 12 rows /
11-row page.

### 14.2 SCRN3 -- Exit-control hints

Written before the search screen: "Cmd 01 = Return", "Cmd 04 = Search Key
Fields", "Cmd 05 = Toggle Search" (and "Cmd 03 = Search Customer" when the
customer key is active), "'X' = Select" (maintenance mode only), "Roll Key To
Page", "'I' = Enq Details", plus the system control screen name field.

### 14.3 SCRN4 -- Available searches

(green-screen title: 'Display Available Searches -'; display file id
'SPM872-2') Two selectable rows with 1A select marks and 30-character key
descriptions: "Customer Number" (01) and "Credit Note Number" (02); banner with
system control name, "Date.", "Time."; keys: Cmd 01 = Return, 'X' to Select.
Subroutine KEYS handles it (mark a key 'X' to select it, Cmd 01 to return).

## 15. Reports

The display file declares the PRINT keyword, but the staged program performs no
print operations. No reports are produced by this module.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Called Program | Parameters (as staged) | Purpose | Status in staged source |
|---|---|---|---|
| DATE10 | (none in) -> system date with century (out) | Banner date | Active |
| ARR830 | search customer number (in/out), ALLOW flag 'N' (1 char), output flag 0 | Customer alpha index search (Cmd 03, customer key active) | Active |
| SGM527 | internal user number (50), school code (30) -> result 'Y'/not-'Y' (1) | Cross-school access check, per candidate row | Active |
| ARR004 | first name, middle/last name, maiden/last name -> compressed name (40) | Customer name compression | Active |
| SPM873 | credit note number (8) (in/out), flag 'I' (1) | Credit note detail enquiry (row mark 'I') | Active call; program not staged |

### 16.2 Display Files

| Display File | Formats | Purpose |
|---|---|---|
| SPM872FM | SCRN1 (subfile control), SCRN2 (subfile), SCRN3 (hints), SCRN4 (available searches) | All module screens |

## 17. Error Handling

- No MONITOR / EXCPT / ON-ERROR handling in the staged source.
- No program-defined message text; the only user-visible messages are the IBM i
  default data-check messages from the display file CHECK(ER) on the numeric
  search fields and the row selection field (message line 24).
- File-level errors (file not available, lock) would terminate the program with
  the standard IBM i message; no recovery logic is staged.
- Subroutine NEWOPT / LDSFLE treat a failed read as end-of-list (set the
  end-of-list indicator) rather than as an error.

## 18. Security

- **Entry:** no SGM580 / GETUSR call anywhere in the staged entry path
  (controller or main program). Authorisation is enforced by the calling menu
  and IBM i object authority.
- **Cross-school restriction:** SGM527 limits rows to schools the user is
  authorised for; the check is active and runs for every candidate row.
- **User number handling:** the internal user number read from MENUPRF (stored
  value when the preference record is found, zero otherwise) is passed to SGM527
  for every candidate row.
- **Data sensitivity:** credit notes contain customer financial data; row-level
  exposure is controlled by the SGM527 school access check, while entry itself
  relies on menu and object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Calling menu S634 Credit Note Enquiry] --> CLP[SPM872CL]
    CLP --> SPM872
    SPM872 --> DATE10[DATE10 system date]
    SPM872 --> ARR830[ARR830 customer alpha search]
    SPM872 --> SGM527[SGM527 school access check]
    SPM872 --> ARR004[ARR004 name compression]
    SPM872 -. "program not staged" .-> SPM873[SPM873 credit note detail enquiry]
    ARR830 --> ARR004
```

| Level | Program | Called by | Notes |
|---|---|---|---|
| 0 | Calling menu (S634) | -- | Menu option 527 (SCH menu list) |
| 1 | SPM872CL | menu | No auth; passes 2 parameters |
| 2 | SPM872 | SPM872CL | Main display program |
| 3 | DATE10 | SPM872 | Active |
| 3 | ARR830 | SPM872 | Active (Cmd 03, customer key active) |
| 3 | SGM527 | SPM872 | Active (per candidate row) |
| 3 | ARR004 | SPM872 | Active (per row, when no business name) |
| 3 | SPM873 | SPM872 | Active call (row mark 'I'); program not staged |
| 4 | ARR004 | ARR830 | Name compression inside the alpha search |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S634 Credit Note Enquiry] --> CLP[SPM872CL]
    CLP --> RPG[SPM872]
    RPG --> DSPF[SPM872FM display file]
    RPG --> F1[SPMCNH credit note header]
    RPG --> F2[SPMCNHL1 credit note header by customer]
    RPG --> F3[ARCUST customer master]
    RPG --> F4[MENUPRF user menu preference]
    RPG --> F5[MENUCTL menu control]
    RPG --> F6[RSPMCNH as WPMDNHL1, declared but unused]
    RPG --> P1[DATE10 system date]
    RPG --> P2[ARR830 customer alpha search]
    RPG --> P3[SGM527 school access check]
    RPG --> P4[ARR004 name compression]
    RPG -. "program not staged" .-> P5[SPM873 credit note detail enquiry]
    P2 --> P4
```

## 21. Logical Architecture

- **Presentation:** one green screen (SCRN1 + subfile SCRN2) with an exit-hint
  overlay (SCRN3) and a selectable-keys overlay (SCRN4).
- **Application:** a single OPM display program with a RELOAD/END-tagged main
  loop, a labelled loop-start (START), and five subroutines (NEWOPT, LDSFLE,
  TOGGLE, SETSRC, KEYS). Search state is carried in a two-state toggle
  (1 = customer number, 2 = credit note number) that drives screen
  highlighting, the description line, the SETLL choice and the READ file choice.
- **Domain services:** DATE10 (date), ARR830 (customer lookup), ARR004 (name
  format), SGM527 (school authority), SPM873 (detail enquiry).
- **Data:** two keyed views of the credit note header (by note number, by
  customer), the customer master, and two session-lookup records (user
  preference, menu control).
- All state transitions (search setup, key switching, list loading, row
  selection, detail drill-down) are active in the staged build; the roll-up key
  is the only command never offered, because the end-of-list indicator is set
  before every display (see section 23).

## 22. Diagram Index

| Figure | Title | Section | File (to be rendered) |
|---|---|---|---|
| 1 | Process Flow | 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component Dependency | 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call Hierarchy | 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | 9A.2 / 12.5 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

Low overall (335 lines, one main loop, five subroutines). Complexity is
concentrated in the toggle/indicator scheme that drives the two search modes
(one of two search-key indicators is always set, and that indicator drives the
SETLL choice, the READ file choice, the screen highlighting and the Cmd 03
availability).

### 23.2 Notable Patterns

- House pattern: OPEN/CHAIN/CLOSE of MENUCTL at start for the banner system
  name; DATE10 for the with-century date; MENUPRF chain by user profile for the
  internal user number; ARR830 alpha-search loop for customer number entry.
- Subfile pattern: NEWOPT (clear + position + load page 1), LDSFLE (load one
  page, end-of-list indicator gates the roll-up key), SFLLOC tracked in a
  start-row variable.
- Two-state toggle (customer number = 1, credit note number = 2) with a
  wrap-around (2 to 1).

### 23.3 Missing Documentation

- No member-level modification history for SPM872 (header shows original write
  of 14/06/2005 by Janice Tay only).
- SPMCNH / SPMCNHL1 / RSPMCNH definitions are not staged.
- SPM873 is not staged.

### 23.4 Change markers, vestigial code and staging artefacts

Lines 118-121, 124-128, 132-135, 138-141, 150-172, 273-275, 278-285 and 318-325
carry a `-` or `|` character in columns 4-5 of the sequence area. In this staged
file the section character sits in column 6 and column 7 is a space on every one
of those lines, so none of them is a comment: the characters are version-control
change markers and all of the code is active. A byte check of the whole file
confirms: 335 lines, zero column-7 `-` lines, 112 column-7 `*` comment lines.

| Lines | Content (active code) | Effect |
|---|---|---|
| 118-121 | Cmd 04 = Search Key Fields (EXSR KEYS, GOTO START) | Available-searches screen opens |
| 124-128 | Cmd 05 = Toggle Search Key (EXSR TOGGLE, EXSR NEWOPT, GOTO START) | Search key toggled and the search re-run |
| 132-135 | 02 = subfile change (EXSR NEWOPT, GOTO START) | Search re-run with the entered value |
| 138-141 | 03 = roll-up, load next page (EXSR LDSFLE, GOTO START) | Load continues from the file position; the key is enabled only while the end-of-list indicator is off, which does not happen at display time in the staged source |
| 150-172 | Subfile row-selection loop: mark 'X' (maintenance) -> copy credit note # to entry parameter and end; mark 'I' -> clear and CALL SPM873 with credit note # and 'I'; other marks cleared; re-read subfile | Row processing |
| 273-275 | TOGGLE wrap-around (toggle > 2 -> 1) | Toggle wraps |
| 278-285 | TOGGLE indicator-setting loop (sets exactly one of the two search-key indicators) | One search key always active |
| 318-325 | KEYS selection body (mark 'X' -> set toggle to that key, EXSR TOGGLE/NEWOPT, return) | Available-searches selection |

Additional observations:

- The file specification "RSPMCNH ... RENAME WPMDNHL1" (line 20) is never
  referenced by any calculation statement -- vestigial.
- The MENUPRF branch logic (lines 51-53) is conventional: the internal user
  number takes the stored value (field MENUSR) when the preference record is
  found and is set to zero when it is not; the value is used by the active
  SGM527 school access check.
- Several loop/label lines (88, 91, 176, 209, 260, 312) carry a non-ASCII byte
  (0x98) in the sequence area. This artefact appears on the same kind of label
  lines in 66 staged RPG files and is treated as a staging artefact; the lines
  are active label definitions (RELOAD TAG, START TAG, END TAG, READER TAG,
  ENDSCR TAG, TAG04 TAG).
- The DSPF subfile is 12 rows / 11-row page while the program initialises an
  internal page-size value of 10 (SCRNSZ) that no other statement consumes; the
  LDSFLE read run is therefore not limited to one page, and the end-of-list
  indicator (which gates the roll-up key) is set before every screen display.
- The comment on line 102 labels the Cmd 03 block "CMD 09"; the handler is the
  CF03 (KC) command -- the comment is stale and does not reflect a ninth
  command.
- The key list at lines 333-335 ("KEY / Customer Number 01 / Credit Note Number
  02") is plain text outside any record, not executable code.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Use | Availability |
|---|---|---|
| SPMCNH | Credit note header, keyed by credit note number | Not found (file definition not staged) |
| SPMCNHL1 | Credit note header logical, keyed by customer number | Not found (file definition not staged) |
| RSPMCNH (as WPMDNHL1) | Declared keyed file, unused in logic (vestigial) | Not found (file definition not staged) |
| ARCUST | Customer master, keyed by customer number | Available (staged in _SUBPROGRAMS) |
| MENUPRF | User menu preference, keyed by user profile | Available (staged in _SUBPROGRAMS) |
| MENUCTL | System menu control record | Available (staged in _SUBPROGRAMS; MENUCTL program confirmed in CTLSRC) |

### A.2 Programs

| Program | Purpose | Availability |
|---|---|---|
| SPM872CL | Controller | Available (staged) |
| SPM872 | Main program | Available (staged) |
| DATE10 | System date with century | Available (CTLSRC) |
| ARR830 | Customer alpha index search | Available (staged in _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| ARR004 | Customer name compression | Available (staged in _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| SGM527 | School access authority check | Available (staged in _SUBPROGRAMS) |
| SPM873 | Credit note detail enquiry | Not found |
| MBRGET / ADDMBR / ZAPMBR / ADDLFMBR | (not used by this module) | Not found (staged stub only) -- listed for completeness of the batch rule |

### A.3 Display Files

| File | Formats | Availability |
|---|---|---|
| SPM872FM | SCRN1, SCRN2, SCRN3, SCRN4 | Available (staged) |

### A.4 Printer Files

None.

### A.5 Summary

- Staged and available: SPM872CL, SPM872, SPM872FM, ARCUST, MENUPRF, MENUCTL,
  DATE10, ARR830, ARR004, SGM527.
- Not found: SPM873 (program); SPMCNH, SPMCNHL1, RSPMCNH / WPMDNHL1 (file
  definitions).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM872CL.CLP | 14 | 01_SOURCE_FILE/SPM872CL_Credit_Note_Enquiry/SPM872CL.CLP |
| SPM872.RPG | 335 | 01_SOURCE_FILE/SPM872CL_Credit_Note_Enquiry/SPM872.RPG |
| SPM872FM.DSPF | 150 | 01_SOURCE_FILE/SPM872CL_Credit_Note_Enquiry/SPM872FM.DSPF |

Full text is in the staged source folder; no excerpts are reproduced here.

## Appendix C: Prompt Version History

| Version | Standard | Note |
|---|---|---|
| 2.0 | Business View v2 (00_PROMPTS/BUSINESS_VIEW_PROMPT.md) + S601-S765 batch build instructions | This document; md-only, mermaid placeholders, no image rendering |

## Appendix D: Program Call Matrix

### D.1 SPM872CL.CLP

| CALL target | Purpose | Staged |
|---|---|---|
| SPM872 | Main program (2 parameters) | Yes (this folder) |

### D.2 SPM872.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date with century | CTLSRC (not staged locally; confirmed available) |
| ARR830 | Customer alpha search (Cmd 03) | _SUBPROGRAMS/ARR830.rpg |
| SPM873 | Credit note detail enquiry (row 'I') | Not staged |
| SGM527 | School access check (per row) | _SUBPROGRAMS/SGM527.rpg |
| ARR004 | Name compression (per row) | _SUBPROGRAMS/ARR004.rpg |
