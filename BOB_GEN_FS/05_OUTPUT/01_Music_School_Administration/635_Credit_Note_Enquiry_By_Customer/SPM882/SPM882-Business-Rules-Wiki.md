# Credit Note Enquiry By Customer
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S635 | Primary Program: SPM882 | Controller: SPM882CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Credit Note
Enquiry By Customer** module (menu S635). The module lets a user look up the
credit notes issued for a customer: the user enters or searches the customer
number (via the AR customer alpha-index search), optionally filters the list by
record status, and reviews a paged subfile of credit notes showing the credit
note number, the issuing store, the related debit note number, the amount
(including GST) and the note status. A running customer total of the displayed
amounts is shown at the bottom of the screen. Selecting a row with 'I' opens the
credit note detail enquiry (program SPM873).

The content is derived strictly from the staged source:

- `SPM882CL.CLP` (controller, 10 lines)
- `SPM882.RPG` (main program, 248 lines)
- `SPM882FM.DSPF` (display file, 3 record formats: SCRN1 subfile control,
  SCRN2 subfile, SCRN3 exit control)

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

## 1. System Overview

**Credit Note Enquiry By Customer** is a read-only enquiry module of the Music
School Administration System. For a given customer, it lists the credit notes
held in the credit note header file, one row per credit note, enriched with the
store name (from the store master) and the related debit note number (from the
credit note detail file).

Key characteristics:

- The entry point is a single screen: customer number, an optional record
  status filter, the resolved customer name, the system date, and a paged
  subfile of credit note rows (9 rows, 8 per page).
- The customer number can be entered directly or picked from the AR customer
  alpha-index search (Cmd 09 / F9).
- The record status filter accepts blank (show all), '?' (auto-fill the first
  valid status), or any status value that exists in the valid record status
  table. Invalid values are rejected with an error message.
- The list is reloaded from the top whenever the customer changes; the roll
  key moves to the next page; the change key (F2) reloads from the top.
- The screen shows a running total ("Customer Total") of the credit amounts
  plus GST for the rows loaded.
- Marking a row's selection column with 'I' calls the credit note detail
  enquiry program (SPM873) for that credit note number. Any other non-blank
  selection value is cleared without action.
- No master data is modified by the module, except that a menu user preference
  record is created for the signed-in user if none exists.

## 2. How to Access This Module

- Menu S635 "Credit Note Enquiry By Customer" calls controller program
  **SPM882CL**.
- The controller declares a customer number parameter but does **not assign it
  any value**; the parameter therefore arrives at the main program as zero.
  There is **no authorisation program call** (no SGM580 or GETUSR) in the
  controller -- access is enforced by the calling menu and IBM i object
  authority.
- The controller calls program **SPM882** with the (zero) customer number and
  ends. All screens, validation and lookups run inside SPM882.

## 3. User Stories

Full stories with acceptance criteria are in `SPM882-User-Stories.md`.

- US-001 | Start the enquiry with no pre-filled customer
- US-002 | Have my user preference record created automatically
- US-003 | Pick a customer by search instead of typing the number
- US-004 | See the customer name resolved from the customer master
- US-005 | Filter the list by record status
- US-006 | Review the credit notes of the customer
- US-007 | See the customer total of the listed amounts
- US-008 | Page through the list and reload from the top
- US-009 | Drill into a credit note's detail
- US-010 | Return from the module at any time

## 4. Business Rules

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

## 5. Process Flow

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

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Record status filter must be blank, '?' (auto-filled from the status table), or a value that exists in the valid record status table (SPCSTS) | 01 "Please enter valid rec status or blank." (status field highlighted) |

No other validation is performed in the staged source; the customer number
itself is not checked for existence before the list reload (a customer with
no credit notes simply yields an empty list, and the name is then resolved
from the customer master per BR-008).

## 7. Data Entities

Business names; physical file names in parentheses:

- Customer Master (ARCUST) -- customer number, business name, first / last /
  maiden name
- Credit Note Header (SPMCNHL1) -- customer number, credit note number, store
  number, record status, credit amount, GST amount
- Credit Note Detail (SPMCND) -- credit note number, related debit note number
- Store Master (TBLSTR) -- store number, store short name
- Valid Record Status Table (SPCSTS, via TBLF03 / TBLF04) -- the set of valid
  record status values
- Menu User Preference (MENUPRF) -- signed-in user ID, user preference fields
- Menu Control (MENUCTL) -- control record 1 (chained, not used)

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SPM882 | SPM882CL | Main program (this module); receives customer number (zero) | Available (staged) |
| DATE10 | SPM882 | Current system date (with century) for the screen | Available (CTLSRC) |
| TBLF03 | SPM882 | Status table lookup: auto-fill first valid status when filter is '?' | Available (MMSRC) |
| TBLF04 | SPM882 | Status table validation: value must exist in table 'SPCSTS' | Available (MMSRC) |
| ARR830 | SPM882 | AR customer alpha-index search (Cmd 09) | Available (staged, _SUBPROGRAMS, FASRC) |
| ARR004 | SPM882 | Compose a 40-character customer name from first / last / maiden name | Available (staged, _SUBPROGRAMS, FASRC) |
| SPM873 | SPM882 | Credit note detail enquiry, called when a row is selected with 'I' (note number, flag 'I') | Not found |

### Database Files Used

| File | Use in this module |
|---|---|
| SPMCNHL1 | Read (credit note header: the listed credit notes, keyed by customer number) |
| SPMCND | Read (credit note detail: related debit note number per credit note) |
| ARCUST | Read (customer master: name resolution when the customer has no credit notes) |
| TBLSTR | Read (store master: store short name per row) |
| SPCSTS | Read (valid record status table, via TBLF03 / TBLF04) |
| MENUPRF | Read; record created if the signed-in user has none |
| MENUCTL | Read (control record 1 chained, result unused) |
| SPM882FM | Display (SCRN1 subfile control, SCRN2 subfile, SCRN3 exit control) |

## 9. Security and Authorization

- Entry authorisation: **none in the staged entry point.** The controller
  SPM882CL makes no SGM580 or GETUSR call, performs no user-profile lookup and
  no school-level check. There is no cross-school authority check (no SGM527
  call) anywhere in the module.
- Access is therefore enforced by the calling menu and by IBM i object
  authority (user must be able to run SPM882CL/SPM882 and read the files).
- The module is read-only against credit note, customer, store and control
  data, so an unauthorised user could only read data they already have read
  object authority for.

## 10. Error Messages

Messages as defined in the program:

| # | Text |
|---|---|
| 01 | Please enter valid rec status or blank. |

Screen text (not error messages): "Cmd 01 = Return", "Cmd 03 = Search
Customer" (legacy hint -- the active search is Cmd 09 / F9), "'I' = Enq
Credit Details", "Roll Key To Page", "Customer Total:", "(Blank - All)" next
to the status filter.

## 11. Known Gaps and Business Risks

- **SPM873 (credit note detail enquiry) is not staged.** What the 'I'
  selection shows, its screens and its exit behaviour are "Unable to
  determine from source code."
- **No program-level authorisation.** Unlike most sibling modules, there is no
  SGM580/GETUSR gate; only menu and object authority apply. This is a security
  gap relative to the family standard.
- **Customer range of the list load is not provable from staged source.** The
  list load positions at the entered customer number (SETLL) and then reads
  sequentially to end of file; the staged source does not include the key
  definition of the credit note header file nor an end-of-customer check, so
  whether rows of subsequent customers can appear in the list is "Unable to
  determine from source code." (The file name SPMCNHL1 suggests a lookup keyed
  at least by customer number.)
- **Customer name shown only for customers without credit notes** (BR-008).
  For a customer that has credit notes the name field stays blank; the intent
  (an oversight vs. deliberate) is "Unable to determine from source code."
- **Customer total scope.** Because the total is reset on each reload and the
  load reads to end of file (previous bullet), the "Customer Total" label may
  overstate a single customer's total if records of other customers are read.
  "Unable to determine from source code."
- **Contents of the 'SPCSTS' status table** (which status codes are valid) are
  not staged; only that blank is always accepted and non-blank values must
  exist in the table.
- **Legacy code residue.** A start-up comment refers to a "batch no." toggle
  (TOG / *IN42) that is no longer used anywhere in the code; several start-up
  indicator settings (indicators 9, 10) are not referenced by any later logic
  or by the display file. The meaning is "Unable to determine from source
  code."
- **Selection field check spec.** The subfile selection field is defined with
  a non-standard check ("CHECK(ER)") in the display file; the practical
  effect (entry is then corrected in program logic, BR-013) is documented from
  the RPG side.
- **No commented-out code found** (no column-7 comment markers in the staged
  RPG lines; the '-','|' characters in some lines sit in the sequence-number
  area, columns 1-5, and do not comment the code out -- see Technical
  Observations in the Functional Specification).

## 12. Considerations for Modernisation

- Add a standard authorisation gate (SGM580 or equivalent) in the controller
  to bring the module in line with the rest of the module family.
- Bound the list load explicitly to the selected customer (key range) and
  verify the customer exists before loading, so the list and the customer
  total are provably per-customer.
- Always resolve and display the customer name from the customer master
  regardless of whether credit note records exist.
- Replace the '?' auto-fill and the external status-table validation with a
  list/lookup on the screen; move the status value set to configuration
  instead of a fixed table.
- Make the selection column a proper pick-list ('I' only) at the display-file
  level instead of correcting invalid entries in program logic.
- Update the on-screen command hints (the "Cmd 03 = Search Customer" hint no
  longer matches the actual F9 search command).
