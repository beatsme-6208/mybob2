# Credit Note Enquiry
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This wiki documents the business rules for the **Credit Note Enquiry** module (menu S634,
programs SPM872 / controller SPM872CL). All rules are traceable to the staged source
(`SPM872CL.CLP`, `SPM872.RPG`, `SPM872FM.DSPF`).

**Source condition:** all of the interactive logic in the staged RPG source is
active code. Lines that carry a `-` or `|` character in columns 4-5 of the
sequence area are version-control change markers, not comments (in this staged
file the section character sits in column 6 and column 7 is a space on every
code line, so none of those lines is commented out). The search positioning, list
loading, row selection and the drill-down to credit note details are therefore
all part of the documented behaviour.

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

## 1. System Overview

**Credit Note Enquiry** lets a user look up school credit notes. The user can search
by customer number or by credit note number, browse the matching credit notes in a
paginated list (credit note number, school, customer, amount incl. GST, status) and
open the credit note detail enquiry from a selected row. A maintenance-mode entry
allows selecting a credit note and returning its number to the calling program.

> All of the search, list-loading, row-selection and detail-drill-down logic is
> active in the staged source (see section 11 for the residual gaps, such as the
> not-staged SPM873 program).

| Program | Type | Purpose |
|---|---|---|
| SPM872CL | CL controller | Passes a credit note number and a mode flag (default 'I' = enquiry) to the main program; performs no authorisation of its own |
| SPM872 | RPG display program | Credit Note Search screen: search setup, subfile of credit notes, row selection, drill-down to details |
| SPM872FM | Display file | Search screen (with subfile), exit-control hint screen, available-searches screen |
| DATE10 | Utility (CTLSRC) | Returns the current system date with century for the screen banner |
| ARR830 | Utility (FASRC) | Customer alpha index search (prompt screen that returns a customer number) |
| ARR004 | Utility (FASRC) | Compresses the customer's first / middle / maiden name parts into one 40-character name |
| SGM527 | Utility | Checks whether the signed-in user is authorised for a given school (cross-school access); called for every candidate row |
| SPM873 | Credit note detail enquiry | Opens credit note details for a selected credit note; called from active code for row mark 'I'. The program itself is not staged, so its internal behaviour is "Unable to determine from source code." |

## 2. How to Access This Module

Menu S634 "Credit Note Enquiry" calls the controller **SPM872CL**, which passes a
credit note number parameter and a mode flag (initialised to 'I', enquiry) and
calls the main program **SPM872**. The controller performs no user authorisation
call (no SGM580 / GETUSR); access is enforced by the calling menu and IBM i object
authority. The menu program list (`Menu and Programs - 14122026 SCH - Fritz`)
carries the option under the SCH menu list at position 527.

| Menu | Option | Called Program |
|---|---|---|
| S634 Credit Note Enquiry | 527 (SCH menu list) | SPM872CL -> SPM872 |

## 3. User Stories

Full stories with acceptance criteria are in `SPM872-User-Stories.md`.

- US-001 | Open the Credit Note Enquiry from the menu
- US-002 | Start the search from a credit note number supplied by the caller
- US-003 | See the system banner, date and time on the search screen
- US-004 | Choose between searching by customer number or by credit note number
- US-005 | Find a customer number using the customer alpha search
- US-006 | Browse the matching credit notes in a paginated list
- US-007 | Be limited to schools I am authorised to access
- US-008 | Open the credit note detail enquiry from a list row
- US-009 | Select a credit note in maintenance mode
- US-010 | Return from the module without changing anything

## 4. Business Rules

### BR-001: No additional user authorisation at module entry
Access to the module is enforced by the calling menu and by IBM i object authority.
The controller performs no SGM580 / GETUSR style authority call before running the
main program.
Source: SPM872CL.CLP lines 7-14 (PGM ... CALL PGM(SPM872) ... ENDPGM; no other statements).

### BR-002: Two parameters are passed from the controller
The controller passes (a) a credit note number (decimal, 8 digits; zero when the
caller supplies none) and (b) a mode flag initialised to 'I' (enquiry). A value of
'M' switches the module to maintenance mode.
Source: SPM872CL.CLP lines 9-12; SPM872.RPG entry parameter list (credit note #, Mtd/Enq flag).

### BR-003: A supplied credit note number pre-fills the search
If the credit note number passed at entry is not zero, it is pre-filled into the
Credit Note # search field and the search toggle is initialised so that the
credit-note-number search is the intended active key.
Source: SPM872.RPG lines 73-78 (if entry credit note # not zero: copy to search field, set toggle = 1).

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
Source: SPM872.RPG lines 69-81 (initialise toggle, EXSR TOGGLE), 270-289 (TOGGLE, including wrap-around and the indicator-setting loop), 193-196 (NEWOPT SETLL by credit note # / customer #), 295-304 (SETSRC), 310-331 (KEYS), key list lines 332-335.

### BR-005: Enquiry mode vs maintenance mode
The second parameter selects the mode: 'I' (enquiry, the menu default) allows only
the enquiry action on a row; 'M' (maintenance) additionally allows the 'X'
selection mark on a row. In enquiry mode a row marked 'X' is cleared without
action.
Source: SPM872.RPG lines 83-86 (mode 'M' turns on the selection indicator); lines 150-172 (row-selection loop; 'X' only honoured when the maintenance indicator is on).

### BR-006: Customer number lookup uses the customer alpha search
When the customer search key is active (the default at entry when no credit note
number was passed), the customer search command (Cmd 03) opens the customer alpha
index search (ARR830), which is started with the current customer number, an
ALLOW flag of 'N' and an output flag of 0. If the user does not choose a customer
(the search returns zero), the search screen is re-displayed without re-running
the search; otherwise the returned customer number fills the Customer # field and
the credit note search is re-run with it. The command key is only enabled while
the customer search key is active.
Source: SPM872.RPG lines 101-113 (Cmd 03 handler; zero return re-displays, non-zero re-runs the search); ARR830 header (Customer Alpha Index Search) and entry parameter list (OUTNBR, ALLOW, OUTINV).

### BR-007: List columns
Each credit note row displays: credit note number, school code, customer number,
customer name (38 characters), amount (credit note total plus GST, 7 digits 2
decimals, currency format), and a one-character status.
Source: SPM872.RPG lines 232-241 (row field build; amount = total + GST); SPM872FM.DSPF SCRN2 lines 11-22.

### BR-008: Customer name display rule
The customer name on a row is the customer's business name when one is recorded;
otherwise it is the compressed (40-character) form of the first / middle / maiden
name parts built by the name-utility (ARR004). If no customer master record is
found, the name field is blank.
Source: SPM872.RPG lines 242-255 (chain customer master; business name or ARR004-compressed personal name; blank when no record).

### BR-009: Cross-school access filtering
When loading rows, each candidate credit note is checked against the signed-in
user's school access authority (SGM527, called with the internal user number and
the credit note's school code). Rows for schools the user is not authorised for
are skipped.
Source: SPM872.RPG lines 221-230 (school access check; skip record when result is not 'Y'); SGM527.rpg header ("Check authorised school access authority", parameters user # / school / Y-N result).

### BR-010: Result list loading and the roll-up key
The result list is a subfile sized by the display file to 12 rows with an 11-row
page. The load routine reads matching credit note records sequentially from the
search position until the end of the matching records and writes a row for each
record the user is authorised for. The program initialises an internal page-size
value of 10, but no statement consumes it, so the read run is not limited to one
page; rows written beyond the subfile's 12-row capacity are not retained. When
the read reaches the end of the matching records, the end-of-list indicator is
set, which disables the roll-up key (03); because the read run always reaches the
end before the screen is displayed, the roll-up key is not offered on the screen
in the staged source.
Source: SPM872.RPG line 63 (page size initialised to 10), 203-264 (LDSFLE read run; end-of-list indicator set at end of file; subfile display start position reset); SPM872FM.DSPF lines 26-27 (SFLSIZ 12 / SFLPAG 11), line 32 (ROLLUP 03 off when end-of-list indicator on).

### BR-011: Enquiry-only -- no data is changed
The module only reads files (all file specifications are input mode) and the
staged source contains no update, delete or write to any data file. Returning from
the module changes nothing.
Source: SPM872.RPG file specification lines 15-22 (all files IF input mode; display file workstation).

### BR-012: System banner
The screen banner shows the system name from the system menu control record
(chained at start), the current date with century (from the DATE10 date utility),
and the time.
Source: SPM872.RPG lines 55-57 (chain menu control record), 60-61 (DATE10 call); SPM872FM.DSPF lines 43-55 (system control name, date, time fields).

### BR-013: Maintenance-mode selection returns the credit note number
In maintenance mode, marking a row 'X' records that row's credit note number into
the program's entry parameter (so the calling program receives the selected
credit note number) and ends the program.
Source: SPM872.RPG lines 153-157 (when marked 'X' and the maintenance indicator is on: copy row credit note # to entry parameter, end program).

### BR-014: Enquiry drill-down to credit note details
Marking a row 'I' clears the mark, calls the credit note detail enquiry program
(SPM873) with the row's credit note number and the enquiry flag, and returns to
the list. Any other mark on the row is cleared without action. The SPM873 program
itself is not staged, so its internal behaviour is "Unable to determine from
source code."
Source: SPM872.RPG lines 158-170 (mark 'I': clear, call SPM873 with credit note # and 'I'; other marks cleared).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S634 Credit Note Enquiry] --> B[SPM872CL controller passes credit note number and mode flag]
    B --> C[Load user preference and system menu control record]
    C --> D[Get system date with century via DATE10]
    D --> E{Entry credit note number not zero}
    E -->|yes| F[Pre-fill Credit Note # field and set toggle to credit note search]
    E -->|no| G[Initialise toggle to customer number search]
    F --> H[Increment search toggle state]
    G --> H
    H --> I{Mode flag is M}
    I -->|yes| J[Maintenance selection enabled]
    I -->|no| K[Enquiry mode]
    J --> L[NEWOPT: clear subfile, position the search by the active key, load rows]
    K --> L
    L --> M[Display Credit Note Search screen with the loaded rows]
    M --> N{User action}
    N -->|Cmd 01 Return| O[End program with no changes]
    N -->|Cmd 03 customer search, customer key active| P[ARR830 customer alpha search; chosen number re-runs the search, zero re-displays]
    P --> L
    N -->|Cmd 04 available searches, key marked X| R[Select that key, re-run the search]
    R --> L
    N -->|Cmd 05 toggle| S[Switch to the other key, zero the other field, re-run]
    S --> L
    N -->|Cmd 02 new search value| T[Re-run the search with the entered value]
    T --> L
    N -->|Row mark I| U[Clear mark, open SPM873 credit note detail, return to list]
    U --> M
    N -->|Row mark X, maintenance mode| V[Return the row credit note number to the caller and end]
    N -->|Other row mark| W[Clear the mark without action]
    W --> M
```

Numbered walkthrough (active staged behaviour):

1. The menu calls SPM872CL, which passes the credit note number (zero when not
   supplied) and the mode flag 'I' to SPM872.
2. The main program reads the user preference record (keyed by user profile) and
   the system menu control record, and gets the current date via DATE10.
3. The search toggle starts at 0. If a non-zero credit note number was passed, it
   pre-fills the Credit Note # field and the toggle is set to 1 (so that after
   the initial increment the credit-note-number key is active); otherwise the
   customer-number key becomes active after the initial increment. In both cases
   the "Now Searching on.." line is set and the inactive search field is zeroed.
4. The subfile is cleared and the load routine positions the search on the active
   key (credit note header by credit note number, or by customer number) and
   loads rows for the schools the user is authorised for, until the end of the
   matching records (the subfile shows the first rows; up to 12 rows are
   retained, 11 per page).
5. The Credit Note Search screen is displayed with the banner, the "Now Searching
   on.." line, the two search fields (the active one highlighted) and the subfile.
6. In the main loop: Cmd 01 (Return) ends the program; Cmd 03 (customer search,
   customer key only) opens the ARR830 customer alpha search; Cmd 04 opens the
   available-searches screen to pick a key; Cmd 05 toggles between the two keys;
   Cmd 02 (a new search value was entered) re-runs the search; row mark 'I' opens
   the SPM873 credit note detail enquiry; row mark 'X' returns the row's credit
   note number to the caller (maintenance mode only); any other mark is cleared.
   The roll-up key is not offered, because the end-of-list indicator is set
   before every display (see BR-010).

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Customer # is numeric (9 digits) | Customer # input field | IBM i default data-check message shown on the message line; entry is rejected (display file data check) |
| Credit Note # is numeric (8 digits) | Credit Note # input field | IBM i default data-check message shown on the message line; entry is rejected (display file data check) |
| Row selection mark is 'X' or 'I' | Row Sel field | Any other mark is cleared without action; 'X' is acted on only in maintenance mode (in enquiry mode it is cleared without action) |
| Search key active | Search fields | Always exactly one key is active (initialised at entry, changed by Cmd 04/05); the active field is highlighted and editable, the inactive field is protected and zeroed, so an entered value always re-runs the search for the active key |

## 7. Data Entities

| Field (business name) | Description | Rule |
|---|---|---|
| Customer Number (ARCUST) | Customer master key, 9-digit number | Used as a search key and to look up the customer name |
| Credit Note Number (SPMCNH / SPMCNHL1) | Credit note header key, 8-digit number | Used as a search key and on each list row |
| School Code (SPMCNH / SPMCNHL1) | School the credit note belongs to | Row shown only if the user is authorised for the school |
| Credit Note Status (SPMCNH / SPMCNHL1) | One-character status | Displayed on each row |
| Credit Note Total and GST (SPMCNH / SPMCNHL1) | Amounts on the credit note | Row amount = total + GST |
| Business Name (ARCUST) | Customer business name | Preferred customer name on the row |
| First / Middle / Maiden Name (ARCUST) | Customer personal name parts | Compressed to 40 characters and used when no business name exists |
| User Profile / User Number (MENUPRF) | Signed-in user profile and internal user number | Read at start; the stored user number is used by the per-row school access check (zero when no preference record exists) |
| System Name (MENUCTL) | System menu control record | Provides the screen banner name |

Note: the physical file definitions for SPMCNH, SPMCNHL1 and the renamed file
RSPMCNH (opened as WPMDNHL1) are not staged; the field lists above are limited to
the fields the staged program actually uses.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| DATE10 | Current system date with century for the banner | Available (CTLSRC) |
| ARR830 | Customer alpha index search (Cmd 03 loop) | Available (staged in _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| ARR004 | Compress customer personal name into 40 characters | Available (staged in _SUBPROGRAMS; source from BIBASSRC/FASRC) |
| SGM527 | School access authority check (cross-school filter), called per candidate row | Available (staged in _SUBPROGRAMS) |
| SPM873 | Credit note detail enquiry (row mark 'I'), called from active code | Not found (program not staged) |

### Database Files Used

| File | Role | Availability |
|---|---|---|
| SPM872FM | Display file (search screen + subfile, hints, available searches) | Available (staged) |
| SPMCNH | Credit note header, keyed by credit note number | Not found (file definition not staged) |
| SPMCNHL1 | Credit note header logical, keyed by customer number | Not found (file definition not staged) |
| RSPMCNH (opened as WPMDNHL1) | Keyed file declared but never referenced in the calculation specification (vestigial) | Not found (file definition not staged) |
| ARCUST | Customer master, keyed by customer number | Available (staged in _SUBPROGRAMS) |
| MENUPRF | User menu preference, keyed by user profile | Available (staged in _SUBPROGRAMS) |
| MENUCTL | System menu control record | Available (staged in _SUBPROGRAMS) |

## 9. Security and Authorization

- **Entry:** no SGM580 / GETUSR call in the controller or the main program.
  Access is enforced by the calling menu and IBM i object authority.
- **Cross-school filter:** SGM527 restricts list rows to schools the user is
  authorised for; the check is active and runs for every candidate row before it
  is written to the subfile.
- **Internal user number:** read from the user preference record keyed by the
  signed-in user profile (the stored number when the record is found, zero when
  it is not); it is passed to SGM527 for every candidate row.

Risk note: the module has no dedicated entry authorisation, so anyone who can run
the menu option can open the screen; the rows actually visible are restricted by
the active SGM527 school access check.

## 10. Error Messages

| Message | When Shown |
|---|---|
| (IBM i default data-check message, e.g. "A number is required...") | Non-numeric entry in the Customer # or Credit Note # fields (display file data check, message line 24) |

No program-defined message text (message constants or message-send statements) was
found in the staged source.

## 11. Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SPM873 not staged | The credit note detail enquiry program (called from active code for row mark 'I') is not in the staged source; its behaviour is "Unable to determine from source code." | US-008 |
| Credit note file definitions not staged | SPMCNH / SPMCNHL1 (and the unused RSPMCNH / WPMDNHL1) physical file definitions are not staged; only the fields the program uses are documented. | US-006 |
| Roll-up key never offered | The roll-up (03) handler is active code, but the end-of-list indicator is set whenever the load routine reaches the end of the matching records, which in the staged source happens before every screen display; the roll-up key is therefore never enabled and the read run is not limited to one page (the page-size value of 10 is initialised but not consumed). Confirm the paging behaviour against the live system. | US-006 |
| Staging artefacts on label lines | Several loop/label lines (RELOAD/START/END TAG and the like) carry a non-ASCII byte in the sequence area; this is a staging artefact (present in 66 staged RPG files) and does not change the code semantics. The staged file would not recompile as-is without cleanup. | -- |
| Vestigial file specification | A keyed file (RSPMCNH opened as WPMDNHL1) is declared but never used; safe to treat as dead code. | -- |
| No delete/update risk | The module is enquiry-only; no data-change risk from this program. | US-010 |

## 12. Considerations for Modernisation

1. Confirm the list-paging behaviour against the live system: the staged source
   loads all matching records in one run (the roll-up key is never enabled, and
   the page-size value of 10 is not consumed); a reimplementation should page the
   list explicitly (BR-010).
2. Keep the cross-school access filter (BR-009) active in any reimplementation;
   it is the only row-level data restriction the module applies.
3. Consolidate the two search keys into a single parameterised search control
   (customer number or credit note number) instead of the toggle/indicator scheme.
4. Replace the green-screen subfile with a standard web list component; carry over
   the row content of BR-007 (credit note #, school, customer #, name, amount
   incl. GST, status).
5. Move the entry mode flag ('I'/'M') into an explicit permission: row selection
   (BR-013) should be controlled by a maintenance entitlement, not a call parameter.
6. Remove the vestigial file specification and the duplicated search-key list
   (the two keys are also hard-coded on the available-searches screen).
7. Add entry authorisation (or document the reliance on menu authority explicitly)
   if the module is exposed beyond its current menu.
