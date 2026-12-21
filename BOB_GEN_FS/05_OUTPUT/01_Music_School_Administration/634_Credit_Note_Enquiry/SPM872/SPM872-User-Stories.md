# Credit Note Enquiry
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Credit Note Enquiry** module
(menu S634, program SPM872 / controller SPM872CL). Every story is traceable to
the staged source (`SPM872CL.CLP`, `SPM872.RPG`, `SPM872FM.DSPF`). Acceptance
criteria are written to be testable against the documented behaviour.

**Source condition:** all of the interactive logic in the staged source is
active. Lines carrying a `-` or `|` character in columns 4-5 of the sequence area
are version-control change markers, not comments (column 7 of the staged RPG is a
space on every code line), so every story below describes behaviour that runs in
the staged build.

## Metadata

| Item | Value |
|---|---|
| Module | S634 -- Credit Note Enquiry |
| Primary Program | SPM872 |
| Controller | SPM872CL |
| Menu | S634 Credit Note Enquiry (option 527 in the SCH menu list) |
| Access Level | Menu/object authority only (no SGM580 / GETUSR call in the staged entry path) |
| Source Files | SPM872CL.CLP (14L), SPM872.RPG (335L), SPM872FM.DSPF (150L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Session Setup | US-001, US-002, US-003 |
| Epic 2: Defining the Search | US-004, US-005 |
| Epic 3: Browsing and Enquiring on Credit Notes | US-006, US-007, US-008, US-009 |
| Epic 4: Leaving the Module | US-010 |

## How to Access This Module

Menu S634 "Credit Note Enquiry" runs the controller SPM872CL. The controller makes
no authorisation call of its own (no SGM580 / GETUSR); access is controlled by the
calling menu and IBM i object authority. It passes a credit note number (zero when
the menu supplies none) and a mode flag initialised to 'I' (enquiry) to the main
program SPM872, which displays the Credit Note Search screen.

| Menu | Option | Called Program |
|---|---|---|
| S634 Credit Note Enquiry | 527 (SCH menu list) | SPM872CL -> SPM872 |

## Epic 1: Access and Session Setup

### US-001 | Open the Credit Note Enquiry from the menu
As a **school administration user**, I want to open the Credit Note Enquiry from
the menu, so that I can look up credit notes for my school.

Priority: P0 | Confidence: High

Acceptance criteria:
- When I choose the menu option, the controller passes a credit note number of
  zero (or the value supplied by the caller) and the mode flag 'I' to the program.
- The Credit Note Search screen is displayed (green-screen title:
  'Credit Note Search -').
- No extra user-authority prompt is shown at entry (no SGM580 / GETUSR call in
  the staged entry path).
- The user preference record (keyed by my user profile) and the system menu
  control record are read to set up the session.

Business rules covered: BR-001, BR-002, BR-012

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Key Entry. Fields visible: system control name,
date, time, "Now Searching on.." description line, Customer #, Credit Note #,
12-row result subfile (Sel, C/N #, Str, Customer#, Name-Account, Sts), exit hints.
Action keys (all active): Cmd 01 = Return; Cmd 03 = Search Customer (customer
key only), Cmd 04 = Search Key Fields, Cmd 05 = Toggle Search, 'X' = Select
(maintenance mode only), 'I' = Enq Details, Roll Key To Page (disabled once the
end of the list is reached, which in the staged source happens before every
display).

### US-002 | Start the search from a credit note number supplied by the caller
As a **school administration user**, I want a credit note number I already know to
be pre-filled when I open the module, so that I can go straight to that credit
note.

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

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Key Entry. Field visible: Credit Note # (8-digit
numeric).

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

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: display-only banner fields (Date, Time, system
control name).

## Epic 2: Defining the Search

### US-004 | Choose between searching by customer number or by credit note number
As a **school administration user**, I want to search credit notes either by
customer number or by credit note number, so that I can find a credit note from
whichever reference I have.

Priority: P0 | Confidence: High

Acceptance criteria:
- The module offers two search keys: Customer Number and Credit Note Number.
- The active key is highlighted on screen and described on the "Now Searching
  on.." line; the inactive key field is zeroed.
- The toggle command (Cmd 05) switches between the two keys; the available-search
  screen (Cmd 04, green-screen title: 'Display Available Searches -') lists both
  keys and allows selecting one by marking it 'X'.
- When the customer-number key is active, the list is positioned by customer
  number; when the credit-note-number key is active, it is positioned by credit
  note number.
- Switching keys zeros the field of the key that becomes inactive, so the search
  always starts from the active key's value.

Business rules covered: BR-004

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Key Entry. Fields: Customer #, Credit Note #.
Available searches screen (green-screen title: 'Display Available Searches -')
lists: Customer Number (01), Credit Note Number (02). Action keys: Cmd 04, Cmd 05,
'X' to select, Cmd 01 = Return.

### US-005 | Find a customer number using the customer alpha search
As a **school administration user**, I want to look up a customer by name when the
customer search key is active, so that I do not have to remember customer numbers.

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

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Key Entry. Action key: Cmd 03 = Search Customer
(shown only when the customer search key is active).

## Epic 3: Browsing and Enquiring on Credit Notes

### US-006 | Browse the matching credit notes in a list
As a **school administration user**, I want to see the matching credit notes as a
list, so that I can scan customer, amount and status at a glance.

Priority: P0 | Confidence: High

Acceptance criteria:
- Each row shows: credit note number, school code, customer number, customer name,
  amount (credit note total plus GST, currency format), and a one-character status.
- The customer name is the business name when the customer has one; otherwise a
  compressed 40-character form of the personal name parts; blank when no customer
  master record exists.
- The list is a 12-row subfile with an 11-row page; the load runs from the search
  position to the end of the matching records (the program initialises a page-size
  value of 10 that no statement consumes, and the roll-up key is disabled because
  the end-of-list indicator is set before every display).

Business rules covered: BR-007, BR-008, BR-010

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Detail (subfile). Columns: Sel, C/N #, Str,
Customer#, Name-Account, Sts. Action keys: Roll Key To Page, 'I' = Enq Details,
'X' = Select (maintenance mode).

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

Priority: P0 | Confidence: High for the call; detail behaviour "Unable to determine
from source code." (SPM873 is not staged)

Acceptance criteria:
- Marking a row 'I' clears the mark and calls the credit note detail enquiry
  (program SPM873) with the row's credit note number and the enquiry flag.
- After the detail enquiry returns, the search screen is shown again.
- Any mark on a row other than 'I' (or 'X' in maintenance mode) is cleared
  without action.

Business rules covered: BR-014

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: Detail. Action: type 'I' in the Sel column of a row
then Enter.

### US-009 | Select a credit note in maintenance mode
As a **school administration user with maintenance access**, I want to mark a row
'X' so that the calling program receives the credit note number I selected.

Priority: P1 | Confidence: High

Acceptance criteria:
- Only when the module was started in maintenance mode ('M' flag) is the 'X'
  mark accepted.
- Marking 'X' records the row's credit note number into the program's entry
  parameter and ends the module, so the caller receives the selected number.
- In enquiry mode ('I', the menu default) the 'X' mark is not accepted.

Business rules covered: BR-005, BR-013

## Epic 4: Leaving the Module

### US-010 | Return from the module without changing anything
As a **school administration user**, I want to return at any time and be sure
nothing was changed, so that enquiring is risk-free.

Priority: P0 | Confidence: High

Acceptance criteria:
- Pressing Cmd 01 (Return) ends the module normally.
- The module is enquiry-only: the staged source contains no update, delete or
  write to any data file (all data files are opened input-only).

Business rules covered: BR-011

User interface: Credit Note Enquiry - search screen (green-screen title:
'Credit Note Search -'), mode: any. Action key: Cmd 01 = Return.

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Detail program not staged | SPM873 (credit note detail enquiry, called from active code for row mark 'I') is not in the staged source; its behaviour is "Unable to determine from source code." | US-008 |
| No entry authorisation call | The staged entry path performs no SGM580 / GETUSR check; access rests with the menu and IBM i object authority. Row-level visibility is restricted by the active SGM527 school access check. | US-001, US-007 |
| Roll-up key never offered | The roll-up (03) handler is active, but the end-of-list indicator is set before every screen display in the staged source, so the key is never enabled and the list is not paged beyond the subfile's 12 rows. Confirm the paging behaviour against the live system. | US-006 |

## Considerations for Modernisation

1. Rebuild the search as a single parameterised control (customer number or
   credit note number); page the result list explicitly (the staged roll-up key is
   never enabled and the page-size value is not consumed).
2. Keep the cross-school access filter (SGM527 equivalent) active in any
   reimplementation.
3. Expose the row content (credit note #, school, customer #, name, amount incl.
   GST, status) in a standard list component with paging.
4. Make the maintenance 'X' selection an explicit entitlement rather than a
   call-parameter mode.
5. Replace the customer alpha search pop-up (ARR830) with an inline name lookup.
