# Credit Note Enquiry By Customer
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Credit Note Enquiry By
Customer** module (menu S635, program SPM882 / controller SPM882CL). Every
story is traceable to the staged source (`SPM882CL.CLP`, `SPM882.RPG`,
`SPM882FM.DSPF`). Acceptance criteria are written to be testable against the
documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S635 -- Credit Note Enquiry By Customer |
| Primary Program | SPM882 |
| Controller | SPM882CL |
| Menu | S635 Credit Note Enquiry By Customer |
| Access Level | No program-level auth in staged entry point; menu and object authority only |
| Source Files | SPM882CL.CLP (10L), SPM882.RPG (248L), SPM882FM.DSPF (98L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry And Session Setup | US-001, US-002 |
| Epic 2: Choosing The Customer | US-003, US-004 |
| Epic 3: Filtering By Record Status | US-005 |
| Epic 4: Reviewing The Credit Note List | US-006, US-007, US-008 |
| Epic 5: Drill-Down And Exit | US-009, US-010 |

## How to Access This Module

Menu S635 "Credit Note Enquiry By Customer" runs controller SPM882CL. The
controller performs no authorisation check and passes an uninitialised
(zero) customer number to program SPM882. The user then sees the enquiry
screen with the system date, a customer number field, a record status filter
(blank = all), a customer name display, a paged subfile of credit notes
(note number, store, store name, related debit note number, amount, status),
and a customer total at the bottom.

## Epic 1: Entry And Session Setup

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

## Epic 2: Choosing The Customer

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

## Epic 3: Filtering By Record Status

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

## Epic 4: Reviewing The Credit Note List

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

## Epic 5: Drill-Down And Exit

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

## Known Gaps and Business Risks

- The credit note detail enquiry program SPM873 is not staged; its screens,
  data and exit behaviour are "Unable to determine from source code."
- There is no program-level authorisation in the staged entry point (no
  SGM580/GETUSR/SGM527 call); only menu and object authority apply.
- The credit note header file key is not staged; whether the list load can
  include records of customers after the selected one (the load reads
  sequentially to end of file) is "Unable to determine from source code."
- The customer name is displayed only when the customer has no credit notes;
  the intent is "Unable to determine from source code."
- The contents of the valid record status table (SPCSTS) are not staged.

## Considerations for Modernisation

- Add a standard authorisation gate in the controller to match the module
  family standard.
- Bound the list to the selected customer (key range read) and validate the
  customer before loading, so the list and the customer total are provably
  per-customer.
- Always resolve the customer name from the customer master, regardless of
  whether credit notes exist.
- Replace the status free-text field (with '?' magic value and external table
  validation) with an on-screen pick list.
- Make the selection column accept only 'I' at the display level instead of
  correcting entries in program logic.
- Fix the outdated on-screen hint ("Cmd 03 = Search Customer" while the
  search actually runs on F9 / Cmd 09).
