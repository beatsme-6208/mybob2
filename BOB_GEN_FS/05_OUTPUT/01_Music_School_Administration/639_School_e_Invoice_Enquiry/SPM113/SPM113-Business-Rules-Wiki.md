# School e-Invoice Enquiry

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Module S639 | Called program SPM113 | Version 2.0 | December 2026

---

## About This Document

This wiki captures the business rules of the **School e-Invoice Enquiry** module
(menu S639). The module lets a school user list the e-Invoice debit note / credit
note header records created for the school and open the detail of any listed
document. It is a read-only enquiry: no document is created, changed or printed
from this screen.

The module is entered directly from the menu into a single OPM RPG program
(SPM113). There is no CL controller in front of it.

Source analyzed:

| File | Role |
|---|---|
| SPM113.RPG (255 lines) | Main and only staged program; created 13/12/2012 by Janice Tay, description "School Debit Note Enquiry (e-Invoice)" |
| SPM113FM.DSPF (98 lines) | Display file: list screen (subfile of 6 rows per page), control screen, error screen |

No CLP is staged for this module. Program SPM867 (document detail view) is called
by SPM113 but is not staged; its internal behaviour is "Unable to determine from
source code."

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

The School e-Invoice Enquiry module shows, as a scrollable list, the e-Invoice
document header records of a specific document type held in the shared document
header file. Each row of the list shows:

- submit date
- document number (debit note / credit note number)
- sequence number
- document date
- customer name (looked up from the customer master)
- document status
- business-unit (SBU) code
- PO reference
- PO date
- attention-to name
- GST amount
- total amount including GST

The user may restrict the list to one document status. The status must be a value
known to the system's document-status code table; a wildcard entry means "show
all statuses". When a status is typed, its description is shown next to the
entry field so the user can confirm the meaning.

From any row the user can press the inquiry option to open the full detail of
that document in a separate detail program (SPM867). The enquiry module itself
only reads data.

## 2. How to Access This Module

- **Menu:** School e-Invoice Enquiry (module S639).
- **Program:** SPM113, called directly by the menu (no CL wrapper, no
  program-level authority gate in the staged entry path).
- **Authorization:** access is enforced by the calling menu and IBM i object
  authority. The staged source contains no SGM580/GETUSR call and no SGM527
  cross-school check. The user profile is available in the job description but
  no check on it is performed in the staged code.
- **User role (business):** school administration staff who need to see the
  e-Invoice debit notes / credit notes created for their school.

## 3. User Stories

Full stories with acceptance criteria are in
`SPM113-User-Stories.md`. Index:

| Story | Summary |
|---|---|
| US-001 | Access the enquiry from the menu |
| US-002 | See the full list of e-Invoice documents |
| US-003 | Restrict the list to one document status |
| US-004 | Use the wildcard to list every status |
| US-005 | See the description of the entered status |
| US-006 | Open the detail of a listed document |
| US-007 | See the customer name on each row |
| US-008 | Page forward through a long result list |
| US-009 | Be told when the list is empty |
| US-010 | Leave the module without changing anything |

## 4. Business Rules

### BR-001: No Program-Level Authority Gate
The menu calls SPM113 directly; there is no CL controller and no authority check
program in the staged entry path. Access control relies on the menu and on IBM i
object authority for the program and its files. No cross-school (SGM527) check
is present in the staged source. The signed-in user profile is retrieved from
the job description but is not used for any check.
Source: SPM113.RPG (whole file); no CLP staged.

### BR-002: Only Document Type 4 Is Listed
Although the document header file holds many document types, this module lists
only records whose document type is 4 (the e-Invoice debit note / credit note
type, per the program description "School Debit Note Enquiry (e-Invoice)").
Every other record in the file is skipped and never shown. The type 4 marker is
also embedded in the list key so only type 4 rows can be returned by the search.
Source: SPM113.RPG lines 30-33, 189-191.

### BR-003: The Status Filter Accepts A Blank, A Wildcard, Or A Valid Code
The status entry field accepts:
- blank (or a value that ends up blank): list all statuses, and the text
  "Blank for all" is shown;
- the single-character wildcard: resolved through the document-status code
  table; if the table returns a value, that value becomes the filter,
  otherwise the previously used status is restored (see BR-005);
- any other single character: it must be a valid value in the document-status
  code table (validity flag 'Y'); otherwise the error "Invalid status." is
  shown and the list is not refreshed.
Source: SPM113.RPG lines 57-93.

### BR-004: The List Is Narrowed By Status When One Is Entered
With no status, the list starts at the beginning of the document header file
and reads all qualifying records in order. With a specific status, the search
is positioned on that status and only records of that status are read, so the
list is limited to the entered status.
Source: SPM113.RPG lines 158-159, 180-181, 184-187.

### BR-005: The Previously Used Status Is Remembered
Every time a list is displayed, the status in force is stored as the
"previously used status". When the wildcard is entered and the status table
does not resolve it to a value, the previously used status is put back as the
filter instead of listing everything.
Source: SPM113.RPG lines 66, 93.

### BR-006: The Status Text Shows "Blank For All" Or The Table Description
Next to the status entry, the screen shows either the text "Blank for all"
(when no status is in force) or the description of the status as maintained in
the document-status code table.
Source: SPM113.RPG lines 38-39, 70-72, 89-91.

### BR-007: The Customer Name Is Looked Up From The Customer Master
Each document header carries a customer key. The customer name shown on the
row is looked up in the customer information file using that key. If no
customer record is found, the name is shown blank.
Source: SPM113.RPG lines 215-217.

### BR-008: Dates Are Converted To Display Format; Empty Dates Show Blank
The submit date, PO date and document date are stored in internal date form and
are converted to the display date format for the screen. A PO date or document
date that is empty (zero) is shown as blank rather than as a converted zero
date.
Source: SPM113.RPG lines 195-200, 219-226, 228-235.

### BR-009: The List Pages Forward Six Rows At A Time
The list screen holds six rows per page. The roll-forward command loads the
next page of qualifying records continuing from where the last page stopped;
the first page always starts at the first record.
Source: SPM113.RPG lines 150, 104-107, 161-164, 175-247; SPM113FM.DSPF lines 38-39.

### BR-010: An Empty Result Shows "No Record Exist."
If the search (with the current status) does not produce a single row, the
error line shows "No record exist." and the user stays on the entry screen
until the status is changed.
Source: SPM113.RPG lines 109-112, 255 (error 02).

### BR-011: The Inquiry Option Hands The Document To The Detail Program
The user types the letter "I" in the selection column of a row to open the
detail of that document. The program clears the flag, passes the document
number and the inquiry flag ("I") to the detail program SPM867, and returns to
the list afterwards with the selection cleared. The behaviour inside SPM867 is
"Unable to determine from source code." (not staged).
Source: SPM113.RPG lines 118-126; SPM113FM.DSPF line 97.

### BR-012: The Module Is Strictly Read-Only
The module opens every database file for read access and makes no update,
insert or delete to any file. Documents, statuses and customer data can only
be read, never changed, from this screen.
Source: SPM113.RPG file specifications (lines 11-17).

### BR-013: The Screen Shows The System Date With Century
At start-up the module chains the menu control record (for the standard screen
control functions) and retrieves the system date with the century inclusive
via the date utility, shown in the banner.
Source: SPM113.RPG lines 138-151.

## 5. Process Flow

1. Menu S639 runs SPM113 directly (no controller, no authority gate).
2. Start-up: the menu control record is loaded and the system date (with
   century) is retrieved.
3. The status field starts blank ("Blank for all") and the first list is
   built: all type 4 document header records from the start of the file.
4. The user may:
   - press Return (exit): the module ends;
   - change the status field and press the change function: the status is
     validated (wildcard resolution or code-table check); if invalid, the
     error "Invalid status." is shown; if valid, the list is rebuilt
     narrowed to that status (or all, when blank);
   - press roll-forward: the next page of the current list is loaded;
   - type "I" in the selection column of a row: the document number is passed
     to the detail program SPM867 in inquiry mode, which is displayed, and
     control returns to the list.
5. If the current list has no rows, "No record exist." is shown.

Mermaid source (placeholder; not rendered):

```mermaid
flowchart TD
    A[Menu S639 School e-Invoice Enquiry] --> B[Run SPM113 directly, no CLP]
    B --> C[Load menu control record, get system date with century]
    C --> D[Build first list: all document type 4 records]
    D --> E{User action}
    E -- Return key --> Z[End, nothing changed]
    E -- Change status --> F{Status blank or wildcard or valid code}
    F -- invalid code --> G[Show Invalid status, re-enter]
    G --> E
    F -- blank --> H[List all type 4 records, text Blank for all]
    F -- wildcard --> I[Resolve via status code table, else restore last used status]
    I --> J{Resolved value blank}
    J -- yes --> H
    J -- no --> K[List only that status, show table description]
    F -- valid code --> K
    H --> E
    K --> E
    E -- Roll forward --> L[Load next six rows of current list]
    L --> E
    E -- Type I in selection column --> M[Call detail program SPM867 in inquiry mode with document number]
    M --> E
    E -- Empty result --> N[Show No record exist]
    N --> E
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | The entered status must be blank, the wildcard, or a valid value in the document-status code table (validity flag Y) | 01 "Invalid status." |
| V02 | Only document type 4 records may appear in the list (filter, not user input) | none (silent filter) |
| V03 | A query with the current status that returns no rows is reported | 02 "No record exist." |

## 7. Data Entities

| Business entity | Physical file | Role in this module |
|---|---|---|
| e-Invoice document header | ARGHDR (logical view ARGHDRL1, not staged) | The listed records: number, sequence, dates, amounts, status, customer key |
| Customer information | CUSINF (not staged) | Customer name looked up per document |
| Document status code table | system table AGHSTS, accessed via TBLF03/TBLF04 (MMSRC) | Valid status values, descriptions, validity flag |
| Menu control | MENUCTL (CTLSRC) | Standard screen control values |

Full definitions: `SPM113-ERD.md`.

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose | Availability |
|---|---|---|
| TBLF03 | Status code table lookup (wildcard resolution) | Available (MMSRC) |
| TBLF04 | Status code table validation (description + validity flag) | Available (MMSRC) |
| DAT507 | Internal date to display date conversion (DMY) | Available (CTLSRC) |
| DAT508 | System date with century | Available |
| SPM867 | Document detail view (inquiry mode, flag I) | Not found |

### Database Files Used

| File | Access | Role |
|---|---|---|
| SPM113FM | Display | List subfile, control screen, error screen |
| MENUCTL | Disk (read, chain) | Screen control values |
| CUSINF | Disk (read, chain) | Customer name |
| ARGHDRL1 / ARGHDR | Disk (read, setll/read) | Document type 4 header records |

## 9. Security and Authorization

- **Entry:** the menu calls SPM113 directly. No CL controller, no SGM580 or
  GETUSR call exists in the staged entry path; access is enforced by the
  calling menu and IBM i object authority (rule 10.4 no-CLP pattern).
- **Cross-school check:** no SGM527 call is present in the staged source.
- **User profile:** the signed-in user profile is retrieved from the job
  description but no authorization decision uses it in the staged code.
- **Data exposure note:** the module lists type 4 documents from the shared
  header file without a school filter in the staged selection logic; scoping
  of which documents are visible beyond document type 4 is "Unable to
  determine from source code." (The ARGHDRL1 logical file definition, which
  may carry further selection conditions, is not staged.)

## 10. Error Messages

| # | Text | Trigger |
|---|---|---|
| 01 | Invalid status. | Entered status is not blank, not the wildcard, and not a valid AGHSTS table value |
| 02 | No record exist. | The current query returned no type 4 records |

## 11. Known Gaps and Business Risks

- **SPM867 not staged:** the detail view that the inquiry option opens cannot
  be documented beyond its entry parameters (document number, inquiry flag).
- **ARGHDR/ARGHDRL1 and CUSINF not staged:** field layouts are documented only
  from the usage in the staged RPG; the logical file's own selection conditions
  (which may scope the visible documents) are unknown.
- **No school filter visible in the RPG:** the selection narrows by document
  type (4) and optionally by status only. Whether users from one school can see
  other schools' documents depends on the unstaged logical file definition --
  "Unable to determine from source code."
- **Leftover comment:** a comment in the source ("protect salesperson if he is
  NOT a sales supervisor or manager") describes logic that is not present in
  this program; it appears to be residual from another program.

## 12. Considerations for Modernisation

- Move the status validation out of the code-table programs (TBLF03/TBLF04)
  into a documented reference table with a maintained value list, and surface
  the list of valid statuses on screen (the user currently must know the
  codes).
- Clarify the wildcard behaviour: today the wildcard falls back to the
  previously used status when the table does not resolve it, which is
  unexpected compared with the "Blank for all" wording.
- Add an explicit school (or business unit) filter or document the intended
  data scope of the shared header file used by this enquiry.
- Replace the direct program call with a controller entry that performs an
  explicit authority check, consistent with the rest of the system.
