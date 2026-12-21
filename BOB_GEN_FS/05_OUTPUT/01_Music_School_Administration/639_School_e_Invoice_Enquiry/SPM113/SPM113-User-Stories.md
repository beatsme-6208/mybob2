# School e-Invoice Enquiry

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S639 | Called program SPM113 | Version 2.0 | December 2026

---

## About This Document

User stories for the **School e-Invoice Enquiry** module (menu S639, program
SPM113). The module lists the e-Invoice debit note / credit note document
headers of document type 4, optionally narrowed to one document status, and
lets the user open the detail of any listed document. It is read-only.

## Metadata

| Item | Value |
|---|---|
| Module | S639 -- School e-Invoice Enquiry |
| Called program | SPM113 (RPG only, no CLP staged) |
| Source | 01_SOURCE_FILE/SPM113_School_eInvoice_Enquiry/ (SPM113.RPG, SPM113FM.DSPF) |
| Created | 13/12/2012 by Janice Tay (per source header) |
| Document version | 2.0, December 2026 |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entering the module | US-001 |
| Epic 2: Seeing the document list | US-002, US-007, US-008, US-009 |
| Epic 3: Filtering by document status | US-003, US-004, US-005 |
| Epic 4: Opening a document's detail | US-006 |
| Epic 5: Leaving the module | US-010 |

## How to Access This Module

Menu: **School e-Invoice Enquiry** (S639). The menu runs SPM113 directly --
there is no CL controller and no program-level authority gate in the staged
entry path; access is enforced by the menu and IBM i object authority.

---

## Epic 1: Entering the module

### US-001 | Access the enquiry from the menu
As a **school administration user**, I want to open the School e-Invoice
Enquiry from the menu, so that I can look up the e-Invoice documents created
for the school.
Acceptance criteria:
- Selecting the menu option runs the enquiry program directly (no
  intermediate controller and no separate sign-on step in the staged path).
- The screen banner shows the module name, the date and the time.
- The system date is displayed in the banner area with the century inclusive.
- The standard screen control functions (from the menu control record) are
  available.

## Epic 2: Seeing the document list

### US-002 | See the list of e-Invoice documents
As a **school administration user**, I want to see the e-Invoice debit note /
credit note documents listed on screen, so that I can find the document I need
without knowing its number.
Acceptance criteria:
- On start-up the list shows the document header records of document type 4,
  from the first record, six rows per page.
- Each row shows: submit date, document number, sequence, document date,
  customer name, status, SBU code, PO reference, PO date, attention-to name,
  GST amount and total amount including GST.
- Documents of any other type are never shown.
- Dates are shown in the standard display date format; an empty PO date or
  document date is shown as blank.

### US-007 | See the customer name on each row
As a **school administration user**, I want the customer name shown on each
row, so that I can identify the invoice without opening the detail.
Acceptance criteria:
- The customer name is looked up from the customer master using the document's
  customer key.
- If no customer record exists for the key, the name is shown blank and the
  row is still listed.

### US-008 | Page forward through a long result list
As a **school administration user**, I want to page forward through the list,
so that I can reach documents beyond the first six rows.
Acceptance criteria:
- The roll-forward command loads the next six rows of the current result set,
  continuing from the last record shown.
- The page always continues within the same status filter; changing the page
  does not change the filter.

### US-009 | Be told when the list is empty
As a **school administration user**, I want a clear message when no document
matches the current status, so that I do not assume the data is wrong.
Acceptance criteria:
- If the current query returns no records, the error line shows "No record
  exist." and I remain able to change the status.

## Epic 3: Filtering by document status

### US-003 | Restrict the list to one document status
As a **school administration user**, I want to limit the list to documents of
one status, so that I can work with, for example, only the open documents.
Acceptance criteria:
- I type a status value and activate the change function; the list is rebuilt
  containing only records of that status.
- The entered status must be a value maintained in the document-status code
  table; otherwise the error "Invalid status." is shown and the previous list
  remains in force.
- The status in force is validated again whenever the list is rebuilt.

### US-004 | Use the wildcard to list every status
As a **school administration user**, I want a wildcard entry that lists
documents of all statuses, so that I do not have to guess the status codes.
Acceptance criteria:
- The wildcard is a single-character entry on the status field (the screen
  hints at it next to the field).
- The wildcard is resolved through the document-status code table; if the
  table returns a value, the list is narrowed to that value.
- If the table does not resolve the wildcard, the previously used status is
  restored as the filter instead.
- With no status in force the text "Blank for all" is shown next to the field.

### US-005 | See the description of the entered status
As a **school administration user**, I want the meaning of the status I typed
shown on screen, so that I am sure I am filtering on the right status.
Acceptance criteria:
- For a valid entered status, the description maintained in the status code
  table is shown next to the status field.
- For a blank (all) status, the text "Blank for all" is shown instead.
- The status text is reset to blank each time a new status is entered, before
  validation.

## Epic 4: Opening a document's detail

### US-006 | Open the detail of a listed document
As a **school administration user**, I want to open the full detail of a
listed document from the list, so that I can check its complete content.
Acceptance criteria:
- I type the letter "I" in the selection column of the row and press Enter.
- The program opens the document detail program (SPM867) in inquiry mode,
  passing the document number of the row.
- After the detail is closed, I am back on the list with the selection
  cleared.
- The behaviour inside the detail program is "Unable to determine from source
  code." (SPM867 is not staged).

## Epic 5: Leaving the module

### US-010 | Leave the module without changing anything
As a **school administration user**, I want to leave the module at any time
with the Return key, so that an enquiry never has side effects.
Acceptance criteria:
- The Return command ends the module.
- No file is updated, inserted into or deleted from by the module: it is
  strictly read-only.

---

## Known Gaps and Business Risks

- The detail program SPM867 is not staged; only its entry parameters
  (document number, inquiry flag) are known.
- The logical file definition behind the document list (ARGHDRL1 over ARGHDR)
  is not staged; any selection or scoping conditions it carries (for example a
  school filter) are "Unable to determine from source code."
- No program-level authority check and no cross-school (SGM527) check exist in
  the staged entry path; data scope therefore depends on the unstaged logical
  file and on object authority.

## Considerations for Modernisation

- Offer the list of valid status values (code + description) as an on-screen
  selection instead of free text entry.
- Make the wildcard unambiguously mean "all statuses", or label the field with
  the actual behaviour (falling back to the previously used status).
- Add an explicit scope control (school / business unit) with a corresponding
  authority check, replacing reliance on the shared header file's unstaged
  logical definition.
