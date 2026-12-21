# SPM882 -- Credit Note Enquiry By Customer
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A.2 (and 12.8) |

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

**Credit Note Enquiry By Customer** (menu S635) lets a user look up the credit
notes held for a customer. The controller (SPM882CL) performs no authorisation
check and passes a zero customer number; the main program (SPM882) opens with
the credit note list pre-loaded from the start of the credit note file. The
user enters or searches (Cmd 09 / F9, via the AR customer alpha-index search
ARR830) the customer number, optionally filters the list by record status
(blank = all, '?' = first valid status, otherwise a value that must exist in
the valid record status table), and reviews a paged subfile of credit notes:
note number, issuing store and store name, related debit note number, amount
(credit amount + GST) and status. A running customer total is shown at the
bottom. Marking a row's selection column with 'I' opens the credit note detail
enquiry (SPM873) for that note. The module is read-only against all master
data.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM882CL.CLP | 10 | Controller: declare customer number (unassigned, defaults to zero), call SPM882 |
| SPM882.RPG | 248 | Main program: start-up setup, entry screen, status validation, customer search, list load (subroutines NEWOPT, LDSFLE, INTDTL), selection processing |
| SPM882FM.DSPF | 98 | Display file: SCRN1 (subfile control / entry), SCRN2 (credit note subfile), SCRN3 (exit control) |

### 1.2 Scope

In scope: the controller call chain, start-up setup, the entry screen with
record status validation, customer search, the credit note list build rules,
paging/reload commands, selection processing and the hand-off to SPM873.
Out of scope / not traceable: the internal behaviour of SPM873 (credit note
detail enquiry, not staged) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM882CL (CLP, controller)

1. Declares a customer number variable (packed 9,0) -- it is never assigned,
   so its value is zero.
2. Calls program SPM882 with that single parameter (the zero customer number).
3. Ends. There is no RTVUSRPRF, no SGM580/GETUSR authorisation call, no work
   file setup, no post-processing.

### 2.2 SPM882 (RPG, main program)

A fixed-format OPM display program. It:

- receives the customer number parameter (always zero as staged);
- initialises session data: looks up (and, if missing, creates) the signed-in
  user's menu user preference record; opens/chains/closes the menu control
  record 1 (result unused); obtains the system date via DATE10; clears the
  start-up indicator set;
- pre-loads the first page of the credit note subfile (RELOAD tag: NEWOPT);
- runs the screen loop (tag START): displays the exit screen, waits on the
  entry screen (EXFMT), clears the error display, handles Cmd 01 (return),
  validates the record status filter (TBLF03 for '?', TBLF04 otherwise),
  handles Cmd 09 (customer search via ARR830), Cmd 02 (reload from top) and
  Cmd 03 (next page), and processes any subfile selection ('I' -> SPM873);
- ends on Cmd 01.

Subroutines:

- **NEWOPT** -- clear the subfile position, briefly redisplay the control
  screen without the subfile, clear the customer name, look the customer up in
  the credit note header (and, only if not found, in the customer master for
  the name -- business name or the name composed from first/last/maiden via
  ARR004), position the file at the customer (SETLL) and load the first page
  via LDSFLE.
- **LDSFLE** -- load one page of subfile rows: read credit note header
  records sequentially from the current file position to end of file, apply
  the record status filter, resolve the store short name (store master) and
  the related debit note number (credit note detail), compute the row amount
  (credit amount + GST), accumulate the customer total, and write each row to
  the subfile via the subfile record format; on end of file, reset the
  subfile start position and remember the end position.
- **INTDTL** -- clear the per-row working fields before the next row is
  built.

### 2.3 SPM882FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Subfile control / entry: system date, customer number (blank = zero), record status filter ('?' and "(Blank - All)" prompts), customer name display, subfile column headers, subfile size 9 / page 8. Keys: Cmd 01 (F1 return), Cmd 02 (F2 change -> reload), rollup mapped to Cmd 03 (suppressed while the list is loading), Cmd 04 (F4) |
| SCRN2 | Subfile (one row per credit note): selection column (entry, underlined, non-standard check "CHECK(ER)"), credit note number, store number, store short name, related debit note number, amount, record status |
| SCRN3 | Exit control (behind the subfile): "Customer Total" value, command hints (Cmd 01 = Return, Cmd 03 = Search Customer, 'I' = Enq Credit Details, Roll Key To Page), error message line (red) |

## 3. Functional Specification

### 3.1 Start-Up (before the first screen)

1. The signed-in user is looked up in the menu user preference file (keyed by
   user ID). If the user has no record, a record is initialised for the user
   (preference fields zeroed). The record is not read back.
2. The menu control file is opened, control record 1 is chained and the file
   is closed. The chain result is not referenced.
3. The current system date (with century) is obtained from DATE10 for the
   screen banner.
4. The working indicator set is cleared (indicators 1-8) and a legacy start-up
   flag is set; the subfile position counter is zeroed.
5. The subfile is cleared and the first page is loaded from the start of the
   credit note header file (customer number zero positions at the first
   record): NEWOPT runs, which also resolves the (zero) customer name and
   positions the file.

### 3.2 Entry Screen (SCRN1 with SCRN2 subfile and SCRN3 exit control)

The screen shows the system date, the customer number field, the record
status filter ("Sel rec base on rec status", with '?' and "(Blank - All)"
prompts), the customer name area, the credit note subfile and, at the bottom,
the customer total and the command hints.

Sequence per screen entry:

1. Cmd 01 (F1, Return): end the program.
2. The error message line and its highlight are cleared for the new entry.
3. Record status validation (section 6, V01):
   - If the filter is '?', the first valid status value is auto-filled from
     the valid record status table (TBLF03, table 'SPCSTS').
   - If the filter is any other non-blank value, it must exist in the table
     (TBLF04); otherwise error 01 is shown, the status field is highlighted,
     and the screen is redisplayed for re-entry.
   - Blank is always accepted ("(Blank - All)").
4. The subfile start position is taken from the display file's subfile
   location (after paging).
5. Cmd 09 (F9, Search Customer): the AR customer alpha-index search (ARR830)
   is called with the current customer number, the 'N' flag and a zero
   return flag. If the search returns zero (no selection), the screen is
   redisplayed without reloading the list. Otherwise the selected customer
   number is stored and the list is reloaded from that customer (NEWOPT),
   which also resolves the customer name.
6. Cmd 02 (F2, Change): the list is reloaded from the top for the current
   customer (NEWOPT).
7. Cmd 03 (rollup key): the next page of records is loaded (LDSFLE) --
   "ROLLUP KEY ACTIVATED, LOAD NEXT PAGE".
8. Selection processing (section 3.3) when the subfile has rows.
9. The loop returns to the entry wait.

### 3.3 Credit Note List Build (subroutines NEWOPT and LDSFLE)

NEWOPT (reload from the top for a customer):

1. The subfile position counter and the remembered end position are zeroed;
   the subfile display is briefly suppressed and the control screen is
   redisplayed without the subfile, then the subfile display is re-enabled.
2. The customer name area is cleared.
3. The customer is chained in the credit note header file. Only if the
   customer has no credit note records is the customer master chained, and
   the customer name area is filled with: the customer's business name if it
   is present, otherwise the name composed from first, last and maiden name
   via the name-compression utility (ARR004, 40 characters). If the customer
   is not in the customer master either, the name stays blank. (When the
   customer does have credit note records, the name area remains blank.)
4. The credit note header file is positioned at the customer number (SETLL).
5. LDSFLE loads the first page.

LDSFLE (load one page):

1. The load resumes at the remembered position and the customer total is
   reset to zero.
2. Credit note header records are read sequentially from the current file
   position to end of file. There is no end-of-customer check in the staged
   source; the record range is therefore bounded by the file key structure,
   which is "Unable to determine from source code."
3. Record filter: a record is skipped when the record status filter is
   non-blank and the record's status differs from the filter. With the filter
   blank, every record is listed.
4. For each accepted record, the row is built:
   - credit note number, store number and record status are copied through;
   - the store short name is looked up in the store master by store number
     (blank when the store is not found);
   - the row amount is the credit amount plus the GST amount;
   - the row amount is added to the running customer total;
   - the related debit note number is looked up in the credit note detail
     file by credit note number (zero/blank when no detail record exists);
   - the row is appended to the subfile (position counter incremented,
     selection column blanked) and the per-row working fields are cleared for
     the next row.
5. At end of file, the subfile start position is reset to 1 and the end
   position is remembered.

### 3.4 Selection Processing ('I' = Enquiry Credit Details)

After the screen is redisplayed, if the subfile has no rows, nothing further
happens. Otherwise the subfile is read back; for each row with a non-blank
selection value:

- If the value is 'I': the selection is cleared, the subfile row is updated,
  and the credit note detail enquiry program (SPM873) is called with the row's
  credit note number and the flag 'I'. SPM873's own behaviour is "Unable to
  determine from source code." (not staged).
- If the value is anything else: the selection is cleared and the subfile row
  is updated, with no call.

## 4. Logical Application Structure

- **Controller layer (CL):** SPM882CL -- trivial pass-through; no
  authorisation, no session state.
- **Presentation (display file):** SPM882FM -- SCRN1 (entry / subfile
  control), SCRN2 (credit note subfile), SCRN3 (exit control with customer
  total and command hints).
- **Business logic (OPM RPG):** SPM882 -- one screen loop (tag START) with
  three subroutines (NEWOPT, LDSFLE, INTDTL) for list management; validation
  is inline in the main loop.
- **Services:** DATE10 (system date), TBLF03/TBLF04 (status table
  auto-fill/validation), ARR830 (customer search), ARR004 (name composition),
  SPM873 (credit note detail enquiry, called on 'I').
- **Data:** read-only files (SPMCNHL1, SPMCND, ARCUST, TBLSTR) plus control
  files (MENUPRF -- created if missing; MENUCTL -- chained, unused) and the
  SPCSTS lookup table.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu calls SPM882CL, which calls SPM882 with a zero customer number.
SPM882 performs its start-up setup (user preference record, menu control
chain, system date) and pre-loads the first page of credit notes. The user
then interacts with a single screen: returning (Cmd 01) ends the program;
changing the customer (direct entry with a reload on Cmd 02, or the F9 search
via ARR830) reloads the list from that customer and resolves the customer
name (only when the customer has no credit notes); the record status filter
narrows the listed rows (blank = all, '?' auto-filled, otherwise validated
against the status table); the roll key pages forward and the change key
reloads from the top; marking a row 'I' calls SPM873 for the credit note
detail. The customer total at the bottom reflects the rows loaded in the last
load.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S635 Credit Note Enquiry By Customer] --> B[Controller SPM882CL, no auth, customer number defaults to zero]
    B --> C[Run SPM882]
    C --> D[Create menu user preference record if missing]
    D --> E[Chain menu control record, result unused]
    E --> F[Get system date via DATE10]
    F --> G[Clear subfile, resolve customer name, load first page from file start]
    G --> H[Display screen: customer number, status filter, customer name, credit note subfile, customer total]
    H --> I{Cmd 01 Return}
    I -- yes --> Z[End program]
    I -- no --> J{Status filter blank}
    J -- no --> K{Filter is question mark}
    K -- yes --> L[Auto-fill first valid status from status table]
    K -- no --> M{Status exists in status table}
    M -- no --> N[Show error message, highlight status field, re-prompt]
    N --> H
    M -- yes --> O
    L --> O
    J -- yes --> O{Cmd 09 customer search}
    O -- yes --> P[ARR830 customer alpha-index search]
    P --> Q{Customer selected}
    Q -- no --> H
    Q -- yes --> R[Reload list from selected customer, resolve customer name]
    R --> H
    O -- no --> S{Cmd 02 change}
    S -- yes --> T[Reload list from top for current customer]
    T --> H
    S -- no --> U{Cmd 03 rollup key}
    U -- yes --> V[Load next page of records]
    V --> H
    U -- no --> W{Any subfile row selected}
    W -- no --> H
    W -- yes --> X{Selection is I}
    X -- yes --> Y[Call SPM873 credit note detail enquiry with note number]
    Y --> H
    X -- no --> AA[Clear selection value, update row]
    AA --> H
```

## 6. Decision Logic

| # | Decision | Outcome |
|---|---|---|
| D1 | Cmd 01 (F1) entered | End the program |
| D2 | Status filter = '?' | First valid status auto-filled from the SPCSTS table (TBLF03) |
| D3 | Status filter non-blank and not in the SPCSTS table | Error 01 shown, status field highlighted, re-prompt |
| D4 | Status filter blank | All records listed |
| D5 | Status filter = value V | Only records with status V are listed |
| D6 | Cmd 09 (F9): ARR830 returns zero | Screen redisplayed, list not reloaded |
| D7 | Cmd 09 (F9): ARR830 returns a customer | Customer stored, list reloaded from that customer, name resolved |
| D8 | Customer has no credit note records (chain not found) | Customer master looked up: business name, else composed name, else blank |
| D9 | Customer has credit note records (chain found) | Customer name area left blank |
| D10 | Cmd 02 (F2) entered | List reloaded from the top for the current customer |
| D11 | Cmd 03 (rollup) entered | Next page of records loaded |
| D12 | Subfile has no rows | No selection processing |
| D13 | Row selection = 'I' | Selection cleared, row updated, SPM873 called with the note number and flag 'I' |
| D14 | Row selection = any other non-blank value | Selection cleared, row updated, no call |
| D15 | Store master lookup fails for a row | Store short name shown blank |
| D16 | Credit note detail lookup fails for a row | Debit note number shown zero/blank |

## 7. State Transitions

The module has no persisted state and no record status is ever changed. The
only in-session state is the subfile:

| From | Event | To |
|---|---|---|
| (program start) | Start-up setup + RELOAD | Screen with first page loaded |
| Screen | Cmd 02 / Cmd 09 with selection | Subfile cleared, reloaded from the customer |
| Screen | Cmd 03 | Next page appended at the current position |
| Screen | Row selected 'I' | SPM873 runs, selection cleared, back to screen |
| Screen | Cmd 01 | Program ends |

## 8. Business Rules

### BR-001: No Program-Level Authorization In The Controller
The controller performs no authorisation check. It declares the customer
number parameter (which is never assigned, so it is passed as zero) and calls
the main program. Access to the module is controlled by the calling menu and
by IBM i object authority only.
Source: SPM882CL.CLP lines 7-10 (DCL &CSM# with no assignment; CALL PGM(SPM882) PARM(&CSM#)).

### BR-002: The Customer Number Is Always Entered Or Searched On Screen
The customer number passed into the main program is always zero (the
controller never sets it), so the user must enter the customer number on the
screen or select one from the customer search.
Source: SPM882CL.CLP line 8 (unassigned &CSM#); SPM882.RPG line 31 (entry parameter list).

### BR-003: The User Preference Record Is Created If It Does Not Exist
At start-up the program looks up the signed-in user in the menu user
preference file. If no record exists for the user, the program initialises a
record for the user (the user's preference fields are zeroed). No user
preference is read back and used in this module.
Source: SPM882.RPG lines 36-38 (CHAIN MENUPRF by user ID; on not found, Z-ADD initialisation of the user record).

### BR-004: The Menu Control Record Is Chained But Not Used
At start-up the program opens the menu control file, chains control record 1,
and closes the file. The chain result is not referenced anywhere in the
program; no control value from this record affects behaviour.
Source: SPM882.RPG lines 40-42 (OPEN MENUCTL; CHAIN MENUCTL 1 (99); CLOSE).

### BR-005: The System Date Is Shown On The Screen
The current system date (including century) is obtained from the shared date
utility and displayed on the entry screen.
Source: SPM882.RPG lines 44-46 (CALL DATE10 with the screen date field); SPM882FM.DSPF line 56 (date display field).

### BR-006: The List Is Loaded Immediately At Start-Up
Before the first screen display the program clears the subfile and loads the
first page of credit note records (starting from customer number zero, i.e.
the beginning of the credit note file), so the screen opens with data
already present.
Source: SPM882.RPG lines 56-57 (RELOAD tag: EXSR NEWOPT).

### BR-007: Customer Selection Uses The AR Customer Alpha-Index Search
Cmd 09 (F9) opens the AR customer alpha-index search, passing the current
customer number in and receiving the selected customer number back. If the
search returns zero (no customer selected), the screen is redisplayed without
reloading the list. If a customer is selected, the customer number is stored
and the credit note list is reloaded from that customer.
Source: SPM882.RPG lines 96-108 (KC condition: CALL ARR830 with customer number in/out, 'N', 0; zero check; NEWOPT).

### BR-008: The Customer Name Is Shown Only When The Customer Has No Credit Notes
On every list reload the customer name display field is cleared. If the
customer has no credit note records, the program looks the customer up in the
customer master and shows: the customer's business name if one exists,
otherwise the customer's name assembled from first, last and maiden name via
the name-compression utility. If the customer is not in the customer master
either, the name stays blank. When the customer does have credit note
records, the program does not look up or display the customer name at all.
Source: SPM882.RPG lines 167-184 (NEWOPT: blank name; CHAIN credit note header; only on not-found chain customer master; business name or ARR004-composed name).

### BR-009: The Record Status Filter Accepts Blank, '?' Or A Valid Table Status
- Blank means "all": every credit note record is listed, matching the screen
  label "(Blank - All)".
- A non-blank filter lists only records whose record status equals the
  selected value; records with a different status (including blank status) are
  skipped.
- '?' auto-fills the first valid status value from the valid record status
  table.
- Any other non-blank value must exist in the valid record status table
  (table name 'SPCSTS'); otherwise the error message is shown, the status
  field is highlighted, and the user must re-enter.
Source: SPM882.RPG lines 70-92 (TBLF03 for '?'; TBLF04 validation with table 'SPCSTS', error on not-found); lines 204-207 (row filter in list load); SPM882FM.DSPF lines 63-71 ('?' and "(Blank - All)" prompts).

### BR-010: Each Listed Row Shows Note Number, Store, Related Debit Note, Amount And Status
For every credit note record loaded the row shows: the credit note number,
the issuing store number, the store short name (looked up in the store
master; blank if the store is not found), the related debit note number
(looked up in the credit note detail file; zero/blank if no detail record
exists), the amount, and the record status.
Source: SPM882.RPG lines 202-228 (LDSFLE row build: credit note header fields, store master chain, credit note detail chain); SPM882FM.DSPF lines 8-23 (subfile row fields).

### BR-011: The Amount Is The Credit Amount Plus GST, And Is Accumulated Into The Customer Total
The amount displayed per row is the credit amount plus the GST amount of the
credit note. The same value is added to a running total that is displayed at
the bottom of the screen as the customer total. The total is reset to zero at
the start of each list load and reflects only the rows loaded since then.
Source: SPM882.RPG lines 197 (total reset), 216-218 (amount = credit amount + GST; added to total); SPM882FM.DSPF lines 84, 97 (customer total display and label).

### BR-012: The List Is Paged (9 Rows, 8 Per Page) And Can Be Reloaded
The subfile holds 9 rows with 8 rows per page. The roll key moves to the next
page (Cmd 03 loads the following page of records). The change key (Cmd 02 /
F2) reloads the list from the top for the current customer. When a list
reload happens, the screen is first redisplayed without the subfile, then the
subfile is shown again as it is refilled.
Source: SPM882.RPG lines 111-120 (Cmd 02 -> reload from top; Cmd 03 -> next page), 158-189 (NEWOPT), 194-233 (LDSFLE); SPM882FM.DSPF lines 27-28 (subfile size/page), 31-32 (rollup mapped to Cmd 03, change mapped to Cmd 02).

### BR-013: Marking A Row 'I' Opens The Credit Note Detail Enquiry
After the screen is redisplayed, if any subfile row has 'I' in its selection
column, the program clears the selection, updates the subfile row, and calls
the credit note detail enquiry program (SPM873) passing the row's credit note
number and the flag 'I'. Any other non-blank selection value (not 'I') is
silently cleared and the row updated, without any call. If the subfile has no
rows, no selection processing is done. The internal behaviour of SPM873 is
"Unable to determine from source code." (SPM873 is not staged).
Source: SPM882.RPG lines 122-148 (no-rows check; selection loop: SEL = 'I' -> CALL SPM873 with note number and 'I'; SEL not blank -> clear); SPM882FM.DSPF line 94 (screen hint "'I' = Enq Credit Details").

### BR-014: Returning Ends The Session
Cmd 01 (F1, Return) ends the program; no data has been changed.
Source: SPM882.RPG lines 65-66 (Cmd 01 -> end tag, program return).

### BR-015: The Module Is Read-Only Against All Master Files
All credit note, customer, store and control files are opened for input only
in the source. The only write-capable activity is the one-time creation of a
menu user preference record for the signed-in user (BR-003). No credit note,
customer, store or control record is created, updated or deleted.
Source: SPM882.RPG lines 10-17 (file specs, input-only for all disk files); lines 36-38 (user preference initialisation).

## 9. User Stories

### US-001 | Start the enquiry with no pre-filled customer
As a **school administration user**, I want to open the module and be dropped
on the enquiry screen, so that I can immediately enter or search the customer
I need.
Acceptance criteria:
- The controller passes no meaningful customer number (zero); the customer
  number field starts empty (zero displayed blank).
- The list is pre-loaded from the start of the credit note file, so the
  screen opens with data rows.
- No authorisation program (SGM580/GETUSR) runs in the staged entry point;
  access is governed by the menu and object authority.

### US-002 | Have my user preference record created automatically
As a **school administration user**, I want my user preference record to exist
after first use, so that preference features of other modules have a record to
work with.
Acceptance criteria:
- On start-up, if the signed-in user has no record in the menu user
  preference file, the program creates one (preference fields initialised to
  zero).
- If a record already exists, it is left unchanged.

### US-003 | Pick a customer by search instead of typing the number
As a **school administration user**, I want to search for a customer by name
or number, so that I do not need to know the customer number by heart.
Acceptance criteria:
- Cmd 09 (F9) opens the AR customer alpha-index search.
- If I pick a customer, the customer number is filled in and the credit note
  list is reloaded from that customer.
- If I leave the search without picking a customer (zero returned), the
  screen is redisplayed and the list is not reloaded.

### US-004 | See the customer name resolved from the customer master
As a **school administration user**, I want to see the customer's name on the
screen, so that I can confirm I am looking at the right customer.
Acceptance criteria:
- When the customer has no credit note records, the name area shows the
  customer's business name if one exists.
- If there is no business name, the name is assembled from the customer's
  first, last and maiden name (compressed to fit).
- If the customer is not in the customer master, the name area stays blank.
- Note (as staged): when the customer has credit note records, the name area
  is left blank.

### US-005 | Filter the list by record status
As a **school administration user**, I want to limit the list to credit notes
of a particular record status, so that I can focus on, for example, only
posted notes.
Acceptance criteria:
- Leaving the filter blank lists all credit notes ("(Blank - All)").
- Entering a specific status lists only notes with that status.
- Entering '?' auto-fills the first valid status value.
- Entering a value that is not in the valid record status table shows "Please
  enter valid rec status or blank.", highlights the status field, and I must
  re-enter.

### US-006 | Review the credit notes of the customer
As a **school administration user**, I want a paged list of the credit notes
with the key facts per note, so that I can identify the note I need.
Acceptance criteria:
- Each row shows: selection column, credit note number, store number, store
  short name (blank if the store is not found), related debit note number
  (blank if no credit note detail record exists), amount, and record status.
- The amount is the credit amount plus GST.
- Rows page at 8 per page (subfile size 9).

### US-007 | See the customer total of the listed amounts
As a **school administration user**, I want the total of the listed amounts at
the bottom of the screen, so that I can see the aggregate value at a glance.
Acceptance criteria:
- The "Customer Total" shows the sum of the per-row amounts (credit amount
  plus GST) for the rows loaded.
- The total resets to zero whenever the list is reloaded.

### US-008 | Page through the list and reload from the top
As a **school administration user**, I want to page forward and start again
from the top, so that I can review long lists.
Acceptance criteria:
- The roll key loads the next page of records (Cmd 03).
- The change key (Cmd 02 / F2) reloads the list from the top for the current
  customer (the subfile is briefly cleared before refilling).

### US-009 | Drill into a credit note's detail
As a **school administration user**, I want to open the detail of a specific
credit note from the list, so that I can see more than the summary row.
Acceptance criteria:
- Typing 'I' in a row's selection column and pressing Enter calls the credit
  note detail enquiry (SPM873) with that row's credit note number.
- The 'I' is cleared from the row afterwards.
- Any other non-blank selection value is cleared without any action.
- The detail enquiry's own screens and behaviour are "Unable to determine
  from source code." (SPM873 is not staged).

### US-010 | Return from the module at any time
As a **school administration user**, I want to leave the module at any time
without changing anything, so that the enquiry is safe to use at will.
Acceptance criteria:
- Cmd 01 (F1, Return) ends the program.
- No master data is modified by the module (read-only files).

## 9A. Embedded ERD (Business View)

> **Module:** Credit Note Enquiry By Customer (SPM882CL / SPM882)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SPMCNHL1, SPMCND, ARCUST, TBLSTR, SPCSTS (table), MENUPRF, MENUCTL
> **Document Standard:** Business View v2 -- entity names show business terms

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Credit Note Header | SPMCNHL1 | Customer number (plus credit note number; full key not staged) | The credit notes being listed: note number, store, status, amount, GST |
| Credit Note Detail | SPMCND | Credit note number | Related debit note number per credit note |
| Customer Master | ARCUST | Customer number | Customer name resolution (business name or composed name) |
| Store Master | TBLSTR | Store number | Store short name per credit note row |
| Record Status Table | SPCSTS (lookup table) | Status value | Valid record status values for the filter (via TBLF03/TBLF04) |
| Menu User Preference | MENUPRF | User ID | Created for the signed-in user if missing |
| Menu Control | MENUCTL | Control key 1 | Chained at start-up; result not used |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_MASTER ||--o{ CREDIT_NOTE_HEADER : "has credit notes"
    CREDIT_NOTE_HEADER ||--o| CREDIT_NOTE_DETAIL : "detailed by"
    CREDIT_NOTE_HEADER }o--|| STORE_MASTER : "issued by store"
    RECORD_STATUS_TABLE ||--o{ CREDIT_NOTE_HEADER : "validates status of"
    MENU_USER_PREFERENCE ||--o{ MENU_CONTROL : "session setup reads"

    CUSTOMER_MASTER {
        string CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
    }
    CREDIT_NOTE_HEADER {
        string CustomerNumber
        string CreditNoteNumber
        string StoreNumber
        string RecordStatus
        decimal CreditAmount
        decimal GSTAmount
    }
    CREDIT_NOTE_DETAIL {
        string CreditNoteNumber
        string DebitNoteNumber
    }
    STORE_MASTER {
        string StoreNumber
        string StoreShortName
    }
    RECORD_STATUS_TABLE {
        string StatusValue
    }
    MENU_USER_PREFERENCE {
        string UserID
        string UserPreferenceFields
    }
    MENU_CONTROL {
        string ControlKey
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Credit Note Header (SPMCNHL1)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric 9 | The customer the credit note belongs to (used for the SETLL/chain position; part of the key -- full key not staged) |
| Credit note number | Numeric 8 | The credit note being listed (shown as "Note #") |
| Store number | Numeric 3 | Issuing store (shown as "Store"); key for the store master lookup |
| Record status | Char 1 | Status of the credit note (the filterable value) |
| Credit amount | Packed 5,2 | The credit note amount |
| GST amount | Packed 5,2 | GST on the credit note; credit amount + GST is the displayed amount and feeds the customer total |

#### 9A.3.2 Credit Note Detail (SPMCND)

| Field | Type | Business meaning |
|---|---|---|
| Credit note number | Numeric 8 | Credit note (key) |
| Debit note number | Numeric 8 | Related debit note number (shown as "Debit Note #"; blank when no detail record exists) |

#### 9A.3.3 Customer Master (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric 9 | Customer (key; also the search key in ARR830) |
| Business name | Char | Shown as the customer name when present |
| First / last / maiden name | Char | Used to compose the customer name (via the name-compression utility) when there is no business name |

#### 9A.3.4 Store Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store number | Numeric 3 | Store (key) |
| Store short name | Char 8 | Shown in the "Store" name column of the list (blank when the store is not found) |

#### 9A.3.5 Record Status Table (SPCSTS)

| Field | Type | Business meaning |
|---|---|---|
| Status value | Char | A valid record status; '?' auto-fills the first value (TBLF03), other values are validated against the table (TBLF04). Table contents not staged. |

#### 9A.3.6 Menu User Preference (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User ID | Char | The signed-in user (key) |
| User preference fields | Char | Initialised to zero when the record is created for a new user; not read back in this module |

#### 9A.3.7 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Standard control record; chained at start-up, the result is not used in this module |

### 9A.4 Relationship Descriptions

- **CUSTOMER_MASTER -- CREDIT_NOTE_HEADER:** a customer has zero or many
  credit notes. The customer number positions the list load (SETLL) and is the
  chain key; a customer with no credit notes produces an empty list and
  triggers the customer name resolution.
- **CREDIT_NOTE_HEADER -- CREDIT_NOTE_DETAIL:** each credit note has at most
  one detail record carrying the related debit note number; when the detail
  record is missing the debit note number is shown blank.
- **CREDIT_NOTE_HEADER -- STORE_MASTER:** each credit note references the
  store that issued it; the store short name is resolved per row (blank when
  the store number is not found).
- **RECORD_STATUS_TABLE -- CREDIT_NOTE_HEADER:** the record status shown per
  credit note must be one of the table values for it to be selectable as a
  filter; blank status values bypass the table and are always listed when the
  filter is blank.
- **MENU_USER_PREFERENCE / MENU_CONTROL:** session-setup entities. The user
  preference record is created for the signed-in user if missing; the menu
  control record is chained at start-up and its result is unused in this
  module. No credit note data hangs off these entities.

### 9A.5 Key Design Notes

- The module is read-only against every credit note, customer, store and
  table entity; the only write is the one-time creation of a menu user
  preference record.
- The credit note list shown on screen is a derived, in-session subfile
  (display file record format SCRN2, 9 rows / 8 per page), not a stored
  entity.
- The displayed amount is a computed value (credit amount + GST), and the
  customer total is a running computed sum, not a stored field.
- Entity names in the diagram are business terms; physical file names appear
  in the overview table and definitions only, per the Business View v2
  standard.

### 9A.6 Known Gaps and Migration Notes

- The physical file definitions (key structures, full field lists) of
  SPMCNHL1, SPMCND, ARCUST, TBLSTR, MENUPRF and MENUCTL are not staged; the
  field tables above document only the fields referenced by the staged RPG.
- The exact key of SPMCNHL1 (whether it is customer number alone or customer
  number + credit note number) is "Unable to determine from source code"; the
  list load reads sequentially to end of file from the customer position, so
  the customer boundary of the list depends on that key.
- The SPCSTS table contents (which status codes exist) are not staged.
- The credit note detail enquiry target program SPM873 is not staged; the
  entity it shows is "Unable to determine from source code."

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Record status filter must be blank, '?' (auto-filled from the status table), or a value that exists in the valid record status table (SPCSTS) | 01 "Please enter valid rec status or blank." (status field highlighted) |

The customer number itself is not validated for existence before the list
reload (a customer with no credit notes yields an empty list; a customer not
in the customer master yields a blank name).

## 11. Business Objects

| Business object | Description | Where it lives |
|---|---|---|
| Credit note (summary) | One credit note for a customer: note number, issuing store, status, credit amount, GST amount | SPMCNHL1 row, shown as one subfile row |
| Credit note (detail reference) | The related debit note number of a credit note | SPMCND row |
| Customer | A customer of the school/AR system, with business name or personal name | ARCUST row |
| Store | The store/school that issued a credit note | TBLSTR row |
| Record status value | A valid value for the credit note record status filter | SPCSTS table entry |
| Credit note subfile row | In-session presentation of a credit note: selection flag, note number, store number, store name, debit note number, amount, status | Display file SCRN2 (derived, not stored) |
| Customer total | Running sum of the listed row amounts (credit amount + GST) | Computed in session, shown on SCRN3 |

## 12. Database Analysis

All files are opened input-only (IF) in the staged source, except MENUPRF
(input-only spec, but the user record is initialised when missing at
start-up). No file is updated or deleted by the module.

### 12.1 Credit Note Header (SPMCNHL1)

The central file of the module. Chained/positioned by customer number; read
sequentially to end of file for the list load. Fields used: customer number,
credit note number, store number, record status, credit amount, GST amount.
Full key and layout: "Unable to determine from source code." (file
definition not staged).

### 12.2 Credit Note Detail (SPMCND)

Chained by credit note number to obtain the related debit note number. One
row per credit note (at most, as chained). Full layout not staged.

### 12.3 Customer Master (ARCUST)

Chained by customer number, only when the customer has no credit note
records. Fields used: business name; first, last and maiden name (fed to the
name-compression utility ARR004). Also the file searched by ARR830 (customer
alpha-index search). Full layout not staged.

### 12.4 Store Master (TBLSTR)

Chained by store number per listed row to obtain the store short name. Full
layout not staged.

### 12.5 Valid Record Status Table (SPCSTS)

A lookup table (not a physical file in this folder) addressed via the shared
table utilities TBLF03 (auto-fill first value) and TBLF04 (value validation).
Contents not staged.

### 12.6 Menu User Preference (MENUPRF)

Chained by the signed-in user ID. When no record exists, a record is
initialised for the user (fields zeroed). Not read back in this module.

### 12.7 Menu Control (MENUCTL)

Opened, control record 1 chained, closed. The chain result is not used.
Opened with the UC (update-control) access attribute in the file spec, but no
update is issued in the staged source.

### 12.8 ERD Diagram

See section 9A.2 (Figure 4 -- ERD; `diagrams/fig4_erd.jpg`, to be rendered
separately).

## 13. Data Flow

1. **Menu -> SPM882CL:** menu selection of S635; no parameters are passed by
   the menu in the staged CLP.
2. **SPM882CL -> SPM882:** one parameter, the customer number (zero).
3. **Start-up:** user ID -> MENUPRF (chain; create if missing); MENUCTL
   (chain record 1, unused); DATE10 -> screen date.
4. **List load:** SPMCNHL1 (sequential from customer position) -> per row:
   TBLSTR (store short name), SPMCND (debit note number) -> subfile rows
   (SCRN2) + running customer total.
5. **Customer search:** screen customer number -> ARR830 (ARCUST search) ->
   selected customer number back -> list reload (NEWOPT/LDSFLE) -> customer
   name via ARCUST (business name or ARR004 composition).
6. **Status filter:** screen value -> TBLF03 (for '?') or TBLF04 (validation)
   against SPCSTS -> accepted value used as the row filter.
7. **Drill-down:** selected row's credit note number + flag 'I' -> SPM873
   (detail enquiry; behaviour not traceable from staged source).

## 14. User Interface Analysis

### 14.1 Entry / Subfile Control Screen (SCRN1, with SCRN2 subfile and SCRN3 exit control)

| Area | Field (business term) | Type | Notes |
|---|---|---|---|
| Header | Module title | Text | "SPM882-1" top-left; "Credit Note Enquiry By Customer" title line |
| Header | System date | Output | DD/MM/YYYY, from DATE10 |
| Header | Time | Output | System time (display-file field) |
| Input | Customer number | Input, 9-digit numeric, zero-suppressed, underlined | Enter directly, or use Cmd 09 (F9) search |
| Input | Record status filter | Input, 1 char | Prompts: "?" and "(Blank - All)"; highlighted when invalid |
| Output | Customer name | Output, 44 chars | Resolved only when the customer has no credit notes |
| Subfile header | Column labels | Text | Sel / Note # / Store / Name / (Debit) Note # / Amount / Status |
| Subfile | Selection flag | Input, 1 char, underlined | 'I' = open credit note detail; any other value is cleared |
| Subfile | Credit note number | Output, 8-digit, zero-suppressed | |
| Subfile | Store number | Output, 3-digit, zero-suppressed | |
| Subfile | Store name | Output, 8 chars | Store short name from the store master |
| Subfile | Debit note number | Output, 8-digit, zero-suppressed | From the credit note detail file |
| Subfile | Amount | Output, packed 5,2 | Credit amount + GST |
| Subfile | Record status | Output, 1 char | |
| Bottom | Customer total | Output, packed 5,2, high-intensity | Sum of the loaded row amounts |
| Bottom | Command hints | Text | Cmd 01 = Return; Cmd 03 = Search Customer (legacy text; the search is actually Cmd 09 / F9); 'I' = Enq Credit Details; Roll Key To Page |
| Bottom | Error message | Output, 60 chars, red | Error 01 only |

Keys: Cmd 01 (F1 Return), Cmd 02 (F2 Change -> reload from top), rollup key
(mapped to Cmd 03 -> next page; suppressed while the list is being loaded),
Cmd 04 (F4), Cmd 09 (F9 -> customer search).

### 14.2 Credit Note Subfile (SCRN2)

9 rows total, 8 per page. One row per credit note record that passes the
status filter. Rows are keyed by their subfile position. The subfile is
cleared and refilled on every reload (Cmd 02 / customer change); the roll key
appends the next page.

## 15. Reports

No reports or printer output are produced by the program. The display file is
defined with the PRINT keyword, so screen contents can be sent to the system
printer by standard display-file printing, but the staged source issues no
print processing.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Parameters (as staged) | Purpose |
|---|---|---|---|
| SPM882 | SPM882CL | customer number (zero) | Main program |
| DATE10 | SPM882 | screen date (packed 8,0) out | System date with century |
| TBLF03 | SPM882 | table name 'SPCSTS' (6), value (6, blank in) | Auto-fill first valid status for '?' |
| TBLF04 | SPM882 | table name 'SPCSTS' (6), value (6, the entered status) | Validate status value |
| ARR830 | SPM882 | customer number (9, in/out), 'N' (1), 0 (80) | AR customer alpha-index search |
| ARR004 | SPM882 | first name, last name, maiden name, name (40, out) | Compose a 40-character customer name |
| SPM873 | SPM882 | credit note number (8), flag 'I' (1) | Credit note detail enquiry |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM882FM | SCRN1 (subfile control / entry), SCRN2 (subfile), SCRN3 (exit control) | SPM882 |

## 17. Error Handling

- **Error 01 -- invalid record status.** The only message defined in the
  program: "Please enter valid rec status or blank." It is copied from the
  program's message buffer to the screen error line, the status field is
  highlighted (blink + reverse via the display file), and the screen is
  redisplayed for re-entry. (Technical note: as staged, the move carries a
  length qualifier that appears to transfer only the first character of the
  60-character message buffer; see section 23.2.)
- **Subfile field check.** The subfile selection field carries a non-standard
  check specification ("CHECK(ER)") in the display file; invalid selections
  are additionally corrected in program logic (BR-013).
- **Lookups that can miss.** Store master miss -> blank store name; credit
  note detail miss -> zero/blank debit note number; customer master miss ->
  blank customer name. None of these raises an error.
- No other error conditions, message numbers or exception handling exist in
  the staged source.

## 18. Security

- **Entry authorisation: none in the staged entry point.** SPM882CL makes no
  SGM580 or GETUSR call, performs no RTVUSRPRF, and applies no minimum level.
  This differs from most sibling modules in the family (which gate on SGM580).
- **No cross-school check:** there is no SGM527 call anywhere in the module.
- **Effective control:** the calling menu (menu S635) and IBM i object
  authority (execute authority for SPM882CL/SPM882 and read authority for the
  files). Because the module is read-only, the exposure is read access to
  credit note data for any customer in the file.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S635 Credit Note Enquiry By Customer] --> L2[Level 2: SPM882CL controller]
    L2 --> L3[Level 3: SPM882 main program]
    L3 --> L4a[DATE10 system date]
    L3 --> L4b[TBLF03 status auto-fill]
    L3 --> L4c[TBLF04 status validation]
    L3 --> L4d[ARR830 customer search]
    L3 --> L4e[ARR004 name composition]
    L3 --> L4f[SPM873 credit note detail, on selection I]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S635 | 1 |
| 2 | SPM882CL | 1 |
| 3 | SPM882 | 1 |
| 4 | DATE10, TBLF03, TBLF04, ARR830, ARR004, SPM873 | 6 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S635] --> CLP[SPM882CL controller, no auth]
    CLP --> P[SPM882 main program]
    P --> B1[ARR830 customer search]
    P --> B2[ARR004 name composition]
    P --> B3[DATE10 system date]
    P --> B4[TBLF03 status auto-fill]
    P --> B5[TBLF04 status validation]
    P --> B6[SPM873 credit note detail]
    P --> F1[SPM882FM display file]
    P --> F2[SPMCNHL1 credit note header]
    P --> F3[SPMCND credit note detail file]
    P --> F4[ARCUST customer master]
    P --> F5[TBLSTR store master]
    P --> F6[MENUPRF user preference]
    P --> F7[MENUCTL menu control]
    P --> T1[SPCSTS status table]
```

## 21. Logical Architecture

- **Presentation:** one 5250 screen (SCRN1 control + SCRN2 subfile, 9 rows /
  8 per page, + SCRN3 exit control with the customer total).
- **Business logic:** a single OPM RPG program (SPM882) with one screen loop
  and three subroutines; all validation is inline.
- **Control/orchestration:** a trivial OPM CL controller (SPM882CL) with no
  authorisation and no session state.
- **Data:** read-only AR/credit note master data, one lookup table, and two
  control files (user preference created if missing; menu control unused).
- **External:** the drill-down target SPM873 (not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- Small program (248-line fixed-format OPM RPG) with a single tag-based
  screen loop (START/RELOAD/READER/ENDSCR) and three subroutines (NEWOPT,
  LDSFLE, INTDTL).
- The list load (LDSFLE) interleaves file reading, status filtering, two
  lookup chains and total accumulation in one loop.

### 23.2 Notable Patterns

- **No-auth controller:** the CLP is a bare parameter pass-through
  (unassigned variable -> zero); a family outlier versus the SGM580-gated
  sibling modules.
- **Subfile clear-and-refill pattern:** the subfile display indicators are
  toggled and the control screen rewritten without the subfile before each
  reload, giving a visible clear-then-fill effect.
- **Sequential read to end of file** after a SETLL position (no keyed range
  read) -- the customer boundary of the list depends entirely on the file key
  structure (not staged).
- **Legacy start-up residue:** a comment refers to a "batch no." toggle
  (TOG / *IN42) with no remaining code; indicators 9 and 10 are set at
  start-up but never referenced afterwards.
- **Message move with a length qualifier:** the error message move to the
  screen error field carries a length factor (",1") in the staged source that
  appears to transfer only the first character of the 60-character message
  buffer; the intended message text is the full 60-character entry in the
  program's ERR message table (number 01).
- **Non-standard subfile field check:** the selection field is defined with
  `CHECK(ER)`, which is not a standard indicator specification; entry
  correction is done in program logic instead.

### 23.3 Missing Documentation

- SPM873 (credit note detail enquiry): not staged -- interface documented from
  the call site only (credit note number + flag 'I').
- Physical file definitions for SPMCNHL1, SPMCND, ARCUST, TBLSTR, MENUPRF and
  MENUCTL: not staged -- key structures and full layouts undocumented here.
- SPCSTS table contents: not staged.
- The "Customer Total" business scope (per-customer vs per-load) is only
  provable as "sum of the loaded rows".

### 23.4 Commented-out / removed code

No column-7 comment markers ("-") were found in the staged RPG lines: every
calculation line in the staged source is executable code. The "-", "|" and
"~" characters that visually prefix several lines (lines 111-120, 129-146,
150) sit in the **sequence-number area (columns 1-5)**, not in column 7, and
therefore do not comment the code out -- the Cmd 02/Cmd 03 blocks and the
'I'-selection loop with the SPM873 call are all active.

| Lines | Marker area | Note |
|---|---|---|
| 54 | comment (column 7 '*') | Legacy comment: "If user pass in batch no., then change TOG to 1 (*IN42 = 1)" -- the batch-number feature it refers to is not present in the staged code (dead comment) |
| 96 | comment (column 7 '*') | Comment labels the search as "Cmd 03 = Search Customer#", while the executable condition is KC (Cmd 09 / F9) and the screen hint also says Cmd 03 -- the command number in the comments/hint is stale |
| 111-120, 129-146, 150 | sequence-number area (columns 3-5), not column 7 | Visual "-", "\|" and "~" prefixes from a legacy editor; these lines are executable, not commented out |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPMCNHL1 | Credit note header (list source) | Available (SCSRC family, read-only use; file definition not staged) |
| SPMCND | Credit note detail (debit note number) | Available (SCSRC family, read-only use; file definition not staged) |
| ARCUST | Customer master (AR) | Available (FASRC family, read-only use; file definition not staged) |
| TBLSTR | Store master | Available |
| SPCSTS | Valid record status table | Available (via TBLF03/TBLF04; contents not staged) |
| MENUPRF | Menu user preference | Available |
| MENUCTL | Menu control | Available (CTLSRC) |
| SPM882FM | Display file (staged) | Available |

(Physical file definitions are not staged in this folder; availability marks
reflect the program family and staged staging. File layouts documented only
where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SPM882 | Available (staged) |
| DATE10 | Available (CTLSRC) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |
| ARR830 | Available (staged, _SUBPROGRAMS, FASRC) |
| ARR004 | Available (staged, _SUBPROGRAMS, FASRC) |
| SPM873 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM882FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 6 external program calls from the main program: 5 Available (DATE10, TBLF03,
  TBLF04, ARR830, ARR004) and 1 Not found (SPM873).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM882CL.CLP | 10 | 01_SOURCE_FILE/SPM882CL_Credit_Note_Enquiry_By_Customer/SPM882CL.CLP |
| SPM882.RPG | 248 | 01_SOURCE_FILE/SPM882CL_Credit_Note_Enquiry_By_Customer/SPM882.RPG |
| SPM882FM.DSPF | 98 | 01_SOURCE_FILE/SPM882CL_Credit_Note_Enquiry_By_Customer/SPM882FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM882CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM882 | Main program (1 parameter: customer number, zero) | This module folder |

### D.2 SPM882 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (with century) for the screen banner | CTLSRC (confirmed available) |
| TBLF03 | Status table auto-fill ('?' -> first valid status, table SPCSTS) | MMSRC (confirmed available) |
| TBLF04 | Status table validation (value must exist in table SPCSTS) | MMSRC (confirmed available) |
| ARR830 | AR customer alpha-index search (Cmd 09 / F9) | _SUBPROGRAMS (ARR830.rpg) |
| ARR004 | Compose 40-character customer name from first/last/maiden name | _SUBPROGRAMS (ARR004.rpg) |
| SPM873 | Credit note detail enquiry (row selected with 'I'; note number + flag 'I') | Not found |
