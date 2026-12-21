# School e-Invoice Enquiry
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A |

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
Appendix E: Modification History

## 1. Executive Summary

**School e-Invoice Enquiry** (menu S639) lets a school administration user
list the e-Invoice debit note / credit note document headers (document type 4)
held in the shared document header file, optionally narrowed to one document
status, and open the full detail of any listed document.

The module is a read-only enquiry: it changes nothing. The user enters a
status (blank for all, a wildcard, or a valid code from the document-status
code table), pages through six-row pages of the result, and types "I" in the
selection column of a row to open that document's detail in the separate
detail program (SPM867). The customer name of each document is resolved from
the customer master; the submit, PO and document dates are converted to the
standard display date format.

The module is called directly from the menu into a single OPM RPG program
(SPM113). No CL controller and no program-level authority gate are staged for
this module; access is enforced by the menu and IBM i object authority.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM113.RPG | 255 | Main (and only) program: list build, status filter, detail hand-off |
| SPM113FM.DSPF | 98 | Display file: list subfile (SCRN2), control screen (SCRN1), error screen (SCRN3) |

### 1.2 Scope

In scope: start-up, the status filter and its validation, the document list
build and paging, the customer name lookup, the date conversions, the inquiry
hand-off to SPM867, and the error handling.
Out of scope / not traceable: the internal behaviour of SPM867 (document
detail, not staged) and the selection conditions of the ARGHDRL1 logical file
definition (not staged) -- "Unable to determine from source code."

## 2. Program Overview

### 2.1 SPM113 (RPG, main program; no CLP)

A fixed-format OPM display program, created 13/12/2012 by Janice Tay with the
description "School Debit Note Enquiry (e-Invoice)". It:

- loads the menu control record (standard screen control functions) and the
  system date with the century inclusive (DAT508);
- displays the control screen (SCRN1) with the status field (initially blank,
  text "Blank for all") and builds the first list of type 4 document header
  records;
- validates a status entry against the document-status code table (TBLF03 for
  the wildcard resolution, TBLF04 for value validation with description and
  valid flag);
- rebuilds the list narrowed to the entered status (setll + read-equal) or,
  for a blank status, from the start of the file (setll low value + read);
- pages the list six rows at a time (subroutine that loads one page);
- resolves each row's customer name from the customer master and converts the
  submit, PO and document dates to display format (DAT507);
- on "I" in the selection column, calls the detail program SPM867 with the
  document number and the inquiry flag, then returns to the list;
- ends on the Return command.

Subroutines: INIT (start-up), NEWOPT (re-query with the new status), LDSFLE
(load one page of the subfile).

### 2.2 SPM113FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Subfile control screen: banner "School E-Invoice Enquiry -", date/time, system date with century, Status entry (with wildcard hint) + status text, subfile position field, control functions. Keys: change (re-query), roll-forward (next page) |
| SCRN2 | Subfile (7 rows / 6 per page): selection column, submit date, document number (DI/CN#), sequence, document date, customer name, status, SBU code, PO reference, PO date, attention-to, GST amount, total with GST |
| SCRN3 | Error screen (overlay): red error line, control function, help hints "Cmd 01 = Return" and "'I' = Inquiry" |

## 3. Functional Specification

### 3.1 Start-Up

1. The menu runs SPM113 directly (no controller, no authority gate in the
   staged entry path).
2. The menu control record is chained once (standard control functions) and
   closed.
3. The system date with the century inclusive is retrieved and displayed in
   the banner; the page size for the list is fixed at six rows.
4. The status field is initialised to blank with the text "Blank for all",
   and the first list is built from the start of the document header file.

### 3.2 Status Filter

The status field is a single character:

- **Blank:** the list contains all type 4 documents; the text "Blank for all"
  is shown.
- **Wildcard (single character, hinted on screen):** resolved through the
  document-status code table. If the table returns a value, that value becomes
  the filter; if it returns nothing, the previously used status is restored
  as the filter.
- **Specific value:** it must be a valid value in the document-status code
  table (valid flag 'Y'); otherwise the error "Invalid status." is shown and
  the user re-enters. A valid value narrows the list to that status, and the
  table description of the status is shown next to the field.

Every time a list is displayed, the status in force is stored as the
"previously used status" (used by the wildcard fallback).

### 3.3 Document List

The list is built from the document header file (logical view), limited to
document type 4:

- With no status: the search starts at the beginning of the file and reads
  records in order, skipping every record that is not type 4 or (if a status
  is in force) does not match the status.
- With a status: the search is positioned on that status and only records of
  that status are read.

Per row the program:

- converts the submit date to display format (always);
- copies the type marker, order type and invoice type;
- copies the document number, sequence and job/origin number;
- copies the SBU code, PO reference, attention-to, GST amount and total with
  GST, and the status character;
- looks up the customer name in the customer master by the document's
  customer key (blank when not found);
- converts the PO date and the document date to display format only when they
  are present (a zero date is shown blank);
- leaves the selection column blank for the row.

The list pages six rows at a time; the roll-forward command continues from
the last record read. If the current query yields no row, the error "No
record exist." is shown.

### 3.4 Inquiry (Detail) Hand-Off

When the user types "I" in the selection column of a row and presses Enter,
the program:

1. resets the inquiry flag,
2. calls the detail program SPM867 passing the document number of the row and
   the inquiry flag ("I"),
3. clears the selection column and returns to the list.

The detail program's own behaviour is "Unable to determine from source
code." (SPM867 is not staged).

### 3.5 Exit

The Return command ends the program. Nothing is updated, inserted or deleted
at any point.

## 4. Logical Application Structure

```
Menu S639 (direct call, no CLP)
  +-- SPM113 ............ main program
        +-- TBLF03 .............. status code table lookup (wildcard resolution)
        +-- TBLF04 .............. status code table validation
        +-- DAT508 ................ system date with century
        +-- DAT507 ................ date to display format conversion
        +-- SPM867 ................ document detail view (inquiry mode, on I)
        +-- SPM113FM ............ display file (SCRN1/SCRN2/SCRN3)
        +-- MENUCTL ............. menu control (chain at start-up)
        +-- CUSINF ................ customer master (chain per row)
        +-- ARGHDRL1/ARGHDR ..... document header logical / physical
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs SPM113 directly. At start-up the menu control record is loaded
and the system date with century is retrieved. The first list is built from
all type 4 document header records, six rows per page, each row carrying the
converted dates, the amounts, the status and the customer name resolved from
the customer master. The user can re-enter a status (validated against the
document-status code table, with a wildcard option that resolves through the
table or falls back to the previously used status) and the list is rebuilt
narrowed to that status; an invalid status is rejected with "Invalid status."
The roll-forward command pages through the current result set. Typing "I" in
the selection column of a row hands the document number to the detail
program SPM867 in inquiry mode. An empty result shows "No record exist." The
Return key ends the module; the module never writes to any file.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S639 School e-Invoice Enquiry] --> B[Run SPM113 directly, no CLP wrapper]
    B --> C[Load menu control record, get system date with century]
    C --> D[Status starts blank, text Blank for all]
    D --> E[Build first list: all document type 4 records, six rows per page]
    E --> F[Display list screen with error screen behind]
    F --> G{User action}
    G -- Return key --> Z[End, nothing changed]
    G -- Change status --> H{Status is wildcard}
    H -- yes --> I[Resolve via status code table]
    I --> J{Table returned a value}
    J -- no --> K[Restore previously used status]
    J -- yes --> L{Resolved value blank}
    K --> M{Status now blank}
    L -- yes --> M
    L -- no --> N
    M -- yes --> O[List all type 4 records, text Blank for all]
    M -- no --> N[Validate status against code table]
    N --> P{Valid flag Y}
    P -- no --> Q[Show Invalid status, re-enter]
    Q --> F
    P -- yes --> R[List only that status, show table description]
    H -- no --> N
    O --> F
    R --> F
    G -- Roll forward --> S[Load next six rows of current list]
    S --> F
    G -- Type I in selection column --> T[Call SPM867 detail program in inquiry mode with document number]
    T --> F
    F --> U{Current list has rows}
    U -- no --> V[Show No record exist]
    V --> F
```

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Return command pressed | command key | continue list loop |
| D2 | Status is the wildcard | user entry | go to specific-status validation |
| D3 | Status table returned a value for the wildcard | TBLF03 result | previously used status is restored |
| D4 | Status now blank after resolution | resolved value | status-specific list |
| D5 | Entered status is a valid table value (flag Y) | TBLF04 | error "Invalid status." |
| D6 | A read of the next record succeeded | read status | stop paging |
| D7 | Record matches the status in force | record status vs filter | skip record |
| D8 | Record is document type 4 | record type field | skip record |
| D9 | PO date present (non-zero) | record date | show blank PO date |
| D10 | Document date present (non-zero) | record date | show blank document date |
| D11 | Customer master record found for the document's customer key | chain result | show blank customer name |
| D12 | Selection column holds "I" | user entry | normal list entry |
| D13 | Current list produced at least one row | page build | show "No record exist." |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | menu selection | Starting up |
| Starting up | control record + system date loaded | Listing (all statuses) |
| Listing | Change with invalid status | Listing (error "Invalid status.") |
| Listing | Change with blank / wildcard-blank status | Listing (all statuses, "Blank for all") |
| Listing | Change with valid status | Listing (narrowed to status, description shown) |
| Listing | wildcard not resolved by table | Listing (previously used status restored) |
| Listing | Roll forward | Listing (next page of same result) |
| Listing | "I" in selection column | Detail view (SPM867, behaviour: Unable to determine from source code.) then back to Listing |
| Listing | empty result | Listing (error "No record exist.") |
| Listing | Return | Ended (nothing changed) |

## 8. Business Rules

(Embedded in full from `SPM113-Business-Rules-Wiki.md`.)

### BR-001: No Program-Level Authority Gate
The menu calls SPM113 directly; there is no CL controller and no authority
check program in the staged entry path. Access control relies on the menu and
on IBM i object authority for the program and its files. No cross-school
(SGM527) check is present in the staged source. The signed-in user profile is
retrieved from the job description but is not used for any check.
Source: SPM113.RPG (whole file); no CLP staged.

### BR-002: Only Document Type 4 Is Listed
Although the document header file holds many document types, this module
lists only records whose document type is 4 (the e-Invoice debit note /
credit note type, per the program description "School Debit Note Enquiry
(e-Invoice)"). Every other record in the file is skipped and never shown. The
type 4 marker is also embedded in the list key so only type 4 rows can be
returned by the search.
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
(when no status is in force) or the description of the status as maintained
in the document-status code table.
Source: SPM113.RPG lines 38-39, 70-72, 89-91.

### BR-007: The Customer Name Is Looked Up From The Customer Master
Each document header carries a customer key. The customer name shown on the
row is looked up in the customer information file using that key. If no
customer record is found, the name is shown blank.
Source: SPM113.RPG lines 215-217.

### BR-008: Dates Are Converted To Display Format; Empty Dates Show Blank
The submit date, PO date and document date are stored in internal date form
and are converted to the display date format for the screen. A PO date or
document date that is empty (zero) is shown as blank rather than as a
converted zero date.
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
number and the inquiry flag ("I") to the detail program SPM867, and returns
to the list afterwards with the selection cleared. The behaviour inside
SPM867 is "Unable to determine from source code." (not staged).
Source: SPM113.RPG lines 118-126; SPM113FM.DSPF line 97.

### BR-012: The Module Is Strictly Read-Only
The module opens every database file for read access and makes no update,
insert or delete to any file. Documents, statuses and customer data can only
be read, never changed, from this screen.
Source: SPM113.RPG file specifications (lines 11-17).

### BR-013: The Screen Shows The System Date With Century
At start-up the module chains the menu control record (for the standard
screen control functions) and retrieves the system date with the century
inclusive via the date utility, shown in the banner.
Source: SPM113.RPG lines 138-151.

## 9. User Stories

(Embedded in full from `SPM113-User-Stories.md`.)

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

### US-002 | See the list of e-Invoice documents
As a **school administration user**, I want to see the e-Invoice debit note /
credit note documents listed on screen, so that I can find the document I
need without knowing its number.
Acceptance criteria:
- On start-up the list shows the document header records of document type 4,
  from the first record, six rows per page.
- Each row shows: submit date, document number, sequence, document date,
  customer name, status, SBU code, PO reference, PO date, attention-to name,
  GST amount and total amount including GST.
- Documents of any other type are never shown.
- Dates are shown in the standard display date format; an empty PO date or
  document date is shown as blank.

### US-003 | Restrict the list to one document status
As a **school administration user**, I want to limit the list to documents of
one status, so that I can work with, for example, only the open documents.
Acceptance criteria:
- I type a status value and activate the change function; the list is
  rebuilt containing only records of that status.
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
- With no status in force the text "Blank for all" is shown next to the
  field.

### US-005 | See the description of the entered status
As a **school administration user**, I want the meaning of the status I typed
shown on screen, so that I am sure I am filtering on the right status.
Acceptance criteria:
- For a valid entered status, the description maintained in the status code
  table is shown next to the status field.
- For a blank (all) status, the text "Blank for all" is shown instead.
- The status text is reset to blank each time a new status is entered, before
  validation.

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

### US-007 | See the customer name on each row
As a **school administration user**, I want the customer name shown on each
row, so that I can identify the invoice without opening the detail.
Acceptance criteria:
- The customer name is looked up from the customer master using the
  document's customer key.
- If no customer record exists for the key, the name is shown blank and the
  row is still listed.

### US-008 | Page forward through a long result list
As a **school administration user**, I want to page forward through the
list, so that I can reach documents beyond the first six rows.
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

### US-010 | Leave the module without changing anything
As a **school administration user**, I want to leave the module at any time
with the Return key, so that an enquiry never has side effects.
Acceptance criteria:
- The Return command ends the module.
- No file is updated, inserted into or deleted from by the module: it is
  strictly read-only.

## 9A. Embedded ERD (Business View)

(Full content of `SPM113-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| E-Invoice Document Header | ARGHDR (logical view ARGHDRL1; not staged) | Document number (+ sequence) | The listed records; only document type 4 is shown |
| Customer Information | CUSINF (not staged) | Customer number | Customer name looked up per document row |
| Document Status Table | system code table AGHSTS (via TBLF03/TBLF04) | Status code | Valid status values, descriptions, validity flag |
| Menu Control | MENUCTL (CTLSRC) | Control function key 1 | Standard screen control values |

Note: the module is read-only; it writes no records and creates no derived
entities. The list itself is an in-session subfile of the display file, not a
stored entity.

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER_INFO ||--o{ E_INVOICE_DOC_HEADER : "invoiced by"
    DOC_STATUS_TABLE ||--o{ E_INVOICE_DOC_HEADER : "status coded by"
    MENU_CONTROL ||--o{ E_INVOICE_DOC_HEADER : "none, control only"

    E_INVOICE_DOC_HEADER {
        string DocumentNumber
        string SequenceNumber
        string DocumentType
        string OrderType
        string InvoiceType
        string BusinessUnitCode
        string PurchaseOrderReference
        date PurchaseOrderDate
        date DocumentDate
        date SubmitDate
        string AttentionTo
        string GstAmount
        string TotalAmountWithGst
        string Status
        string CustomerNumber
    }
    CUSTOMER_INFO {
        string CustomerNumber
        string CustomerName
    }
    DOC_STATUS_TABLE {
        string StatusCode
        string StatusDescription
        string ValidFlag
    }
    MENU_CONTROL {
        string ControlFunctionKey
        string ControlValues
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 E-Invoice Document Header (ARGHDR, logical view ARGHDRL1)

The shared document header file holding e-Invoice debit note / credit note
headers. Only records with document type 4 are listed by this module. Field
layout documented from usage in the staged RPG (file definition not staged).

| Field (physical) | Type (as used) | Business meaning |
|---|---|---|
| AGHNUM | Numeric (8, 0) | Document number (debit note / credit note number) -- the detail lookup key |
| AGHCSQ | Numeric (3, 0) | Sequence number of the document |
| AGHTYP | Char 1 | Document type; only '4' is listed (e-Invoice type) |
| AGHOTP | Char 1 | Order type shown on the row |
| AGHOTY | Char 1 | Invoice type shown on the row |
| AGHSBU | Char 5 | Business unit (SBU) code |
| AGHPON | Char 17 | Purchase order reference |
| AGHPOD | Packed date | Purchase order date (zero = not shown) |
| AGHDAT | Packed date | Document date (zero = not shown) |
| AGHSDT | Packed date (YMD) | Submit date (always converted to display format) |
| AGHATT | Char 20 | Attention-to name |
| AGHGSA | Numeric (8, 2) | GST amount |
| AGHTOT | Numeric (9, 2) | Total amount including GST |
| AGHSTS | Char 1 | Document status (validated against the status table) |
| AGHCUS | Char (key) | Customer number (key to the customer master) |

#### 9A.3.2 Customer Information (CUSINF)

| Field (physical) | Type (as used) | Business meaning |
|---|---|---|
| Customer number (AGHCUS as key) | Char | Customer (key) |
| CUNAME | Char 39 | Customer name shown on the list row |

#### 9A.3.3 Document Status Table (AGHSTS code table, via TBLF03/TBLF04)

| Field | Business meaning |
|---|---|
| Status code | The one-character status values allowed on a document header |
| Status description | Shown on screen next to the entered status |
| Valid flag ('Y'/other) | Used to reject unlisted status entries ("Invalid status.") |

The table is maintained in the system table facility and accessed only
through the lookup programs TBLF03 (lookup / wildcard resolution) and TBLF04
(validation with description and valid flag).

#### 9A.3.4 Menu Control (MENUCTL)

| Field | Business meaning |
|---|---|
| Control function key (1) | Control record chained at start-up |
| Control values | Standard screen control fields (control functions) displayed on the screens |

### 9A.4 Relationship Descriptions

- **CUSTOMER_INFO -- E_INVOICE_DOC_HEADER:** each document header carries a
  customer number; the module chains the customer master with it to display
  the customer name. One customer can have many document headers. When no
  customer record exists, the name is shown blank and the relationship is
  simply absent on screen.
- **DOC_STATUS_TABLE -- E_INVOICE_DOC_HEADER:** each document header carries
  a one-character status that must be a value in the AGHSTS code table. The
  table also supplies the description shown on the entry screen and the
  validity flag used to reject invalid entries.
- **MENU_CONTROL -- screens:** the menu control record is chained once at
  start-up to feed the standard control-function fields; it has no business
  relationship to the listed documents.

### 9A.5 Key Design Notes

- The module is strictly read-only: every file is opened for read (or
  display) access; no entity is ever written.
- The list key embeds the document type marker '4', so the subfile and the
  search can only return type 4 records.
- Entity names in the diagram are business terms; physical file names appear
  in the overview and definitions only, per the Business View v2 standard.
- The list subfile is a display-file structure (in-session), not a stored
  entity, and is therefore not shown in the diagram.
- No per-school entity (school master) is referenced in the staged source;
  scoping of visible documents, if any, would come from the unstaged logical
  file definition.

## 10. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | The entered status must be blank, the wildcard, or a valid value in the document-status code table (validity flag Y) | 01 "Invalid status." |
| V02 | Only document type 4 records may appear in the list (filter, not user input) | none (silent filter) |
| V03 | A query with the current status that returns no rows is reported | 02 "No record exist." |

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Document status filter | Control screen | Restricts the list to one status (or all) |
| e-Invoice document header | Document header file | The listed record (type 4 only) |
| Customer | Customer master | Name resolved per row |
| Status code table entry | System table AGHSTS | Validation and description of the status |
| Document detail | SPM867 (not staged) | Full view of a selected document |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM113FM | Display | read/write | SCRN1 control, SCRN2 list subfile, SCRN3 error screen |
| MENUCTL | Disk | read (chain) | Control function values at start-up |
| CUSINF | Disk | read (chain) | Customer name per document row |
| ARGHDRL1 (over ARGHDR) | Disk | read (setll/read/read-equal) | Document type 4 header records; main file of the program |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** the user's status entry (blank / wildcard / code) and the
   selection-column "I" entry.
2. **Start-up:** menu control record (chain) and system date with century
   (DAT508) feed the banner.
3. **Filter resolution:** wildcard -> status code table lookup (TBLF03);
   specific code -> validation with description and valid flag (TBLF04).
4. **List build:** document header file positioned by status (or at the
   start) -> skip non-type-4 and non-matching-status records -> per row:
   date conversions (DAT507), customer name (CUSINF chain) -> six rows per
   page to the subfile.
5. **Output:** on "I", the document number plus inquiry flag goes to SPM867
   (detail; behaviour "Unable to determine from source code."). No file is
   written by this module.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Control screen (with the SCRN2 subfile)

| Field (business) | Behaviour |
|---|---|
| Banner | "School E-Invoice Enquiry -" with date and time |
| System date | Display, with century inclusive |
| Status entry | Single character; wildcard hinted on screen; change function re-queries the list |
| Status text | "Blank for all" or the table description of the entered status |
| List rows (six per page) | Selection, submit date, document number, sequence, document date, customer name, status, SBU code, PO reference, PO date, attention-to, GST amount, total with GST |
| Control functions | From the menu control record |
| Keys | Return (exit), change (re-query by new status), roll-forward (next page) |

### 14.2 SCRN3 -- Error screen

| Field (business) | Behaviour |
|---|---|
| Error line | Red; shows "Invalid status." or "No record exist." |
| Control function | From the menu control record |
| Hints | "Cmd 01 = Return" and "'I' = Inquiry" |

## 15. Reports

No printer file is used; the module produces no printed report. The display
file carries the PRINT keyword, but no print routine is invoked in the staged
source.

## 16. External Interfaces

### 16.1 Program Calls

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | TBLF03 | SPM113 | Status code table lookup (wildcard resolution) | Available (MMSRC) |
| 2 | TBLF04 | SPM113 | Status code table validation (description + valid flag) | Available (MMSRC) |
| 3 | DAT508 | SPM113 | System date with century | Available |
| 4 | DAT507 | SPM113 | Internal date to display format (YMD to DMY) | Available (CTLSRC) |
| 5 | SPM867 | SPM113 | Document detail view (inquiry mode "I") | Not found |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM113FM | SCRN1 (SFLCTL), SCRN2 (SFL), SCRN3 | SPM113 |

## 17. Error Handling

- Status validation failure: the error line shows "Invalid status.", the
  status entry is re-enabled, and the user returns to the control screen; the
  previous list remains in force.
- Empty result: the error line shows "No record exist." and the user stays on
  the control screen.
- Customer not found: no error; the name is shown blank.
- Return key: the program ends cleanly; because the module is read-only there
  is nothing to roll back.
- No error handling exists around the SPM867 call; the detail program's
  failure modes are "Unable to determine from source code."

## 18. Security

- **Entry:** no CL controller is staged; the menu calls SPM113 directly. No
  SGM580 or GETUSR call exists in the staged entry path, so access is enforced
  by the calling menu and IBM i object authority (rule 10.4 no-CLP pattern).
- **Cross-school check:** no SGM527 call is present in the staged source.
- **User profile:** the signed-in user profile is available from the job
  description (system description) but is not used for any authorization
  decision in the staged code.
- **Data scope:** the staged selection logic filters by document type (4) and
  optionally by status only; whether the visible documents are scoped per
  school depends on the unstaged ARGHDRL1 logical file definition --
  "Unable to determine from source code."

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S639 School e-Invoice Enquiry] --> L2[Level 2: SPM113 main program, direct call, no CLP]
    L2 --> L3a[TBLF03 status table lookup]
    L2 --> L3b[TBLF04 status table validation]
    L2 --> L3c[DAT508 system date with century]
    L2 --> L3d[DAT507 date conversion]
    L2 --> L3e[SPM867 document detail, inquiry mode]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S639 | 1 |
| 2 | SPM113 | 1 |
| 3 | TBLF03, TBLF04, DAT508, DAT507, SPM867 | 5 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S639] --> P[SPM113 main program, no CLP]
    P --> B1[TBLF03 status table lookup]
    P --> B2[TBLF04 status table validation]
    P --> B3[DAT508 system date with century]
    P --> B4[DAT507 date conversion]
    P --> B5[SPM867 document detail]
    P --> F1[SPM113FM display file]
    P --> F2[MENUCTL menu control]
    P --> F3[CUSINF customer master]
    P --> F4[ARGHDRL1 / ARGHDR document header file]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screen (control screen with a 6-row-per-page
  subfile; error overlay screen).
- **Business logic:** a single OPM RPG program (SPM113) implementing the
  status filter, the list build, the lookups and the detail hand-off.
- **Control/orchestration:** none staged -- the menu calls the program
  directly (no-CLP entry).
- **Data:** read-only access to the document header file, the customer
  master, the menu control record and the status code table.
- **External:** document detail displayed by SPM867 (not staged).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- Small, focused program: 255 lines of fixed-format OPM RPG with a tag-based
  main loop and three subroutines (INIT, NEWOPT, LDSFLE).
- The page-build subroutine interleaves two read modes (sequential read for
  a blank status, read-equal for a specific status) selected by the same
  indicator, plus per-row lookups and date conversions.

### 23.2 Notable Patterns

- Keyed-subfile pattern: the subfile key embeds the document type marker '4'
  together with the status, so the display and the search both stay within
  type 4 records.
- Status remembered between queries (the "previously used status" field) and
  used as the wildcard fallback.
- Code-table driven validation via the shared TBLF03/TBLF04 utility pair
  (MMSRC) with the table name AGHSTS.
- Error screen (SCRN3) written behind the control screen and shown only via
  indicators when an error is set.

### 23.3 Missing Documentation

- SPM867 (detail program) not staged -- interfaces documented from the call
  site only (document number, inquiry flag).
- ARGHDRL1/ARGHDR and CUSINF file definitions not staged -- field layouts
  reconstructed from usage; logical file selection conditions unknown.
- Internal fields (page size, relative-record markers, type marker,
  previously-used status, inquiry flag, table lookup parameters) are not
  defined in the staged RPG (no D-spec section) and do not appear in the
  staged display file; they are presumed to come from the unstaged logical
  file definition. Their behaviour is documented from the call sites.

### 23.4 Commented-out / residual code

| Location | Note |
|---|---|
| SPM113.RPG line 35 | Residual comment "protect salesperson if he is NOT a sales supervisor or manager" -- no such logic exists in this program; appears copied from another program |

No commented-out code lines (column 7 = '-') were found in the staged RPG.
The source header's modification block is empty (no modifications recorded
after the 13/12/2012 creation).

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM113FM | Display file (staged) | Available (staged) |
| ARGHDRL1 / ARGHDR | Document header logical / physical | Not found (definition not staged) |
| CUSINF | Customer master | Not found (definition not staged) |
| MENUCTL | Menu control | Available (CTLSRC) |

(Physical/logical file definitions for ARGHDRL1/ARGHDR and CUSINF are not
staged in this folder; availability marks reflect the staged staging. File
layouts documented only where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SPM113 | Available (staged) |
| TBLF03 | Available (MMSRC) |
| TBLF04 | Available (MMSRC) |
| DAT507 | Available (CTLSRC) |
| DAT508 | Available |
| SPM867 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM113FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 2 staged files for this module (RPG, DSPF); no CLP staged.
- 5 external program calls: 4 Available (TBLF03, TBLF04, DAT507, DAT508) and
  1 Not found (SPM867).
- 1 display file staged; 0 printer files.
- 2 data file definitions not staged (ARGHDRL1/ARGHDR, CUSINF).

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM113.RPG | 255 | 01_SOURCE_FILE/SPM113_School_eInvoice_Enquiry/SPM113.RPG |
| SPM113FM.DSPF | 98 | 01_SOURCE_FILE/SPM113_School_eInvoice_Enquiry/SPM113FM.DSPF |

Full text in the staged source folder. No CLP is staged for this module.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM113 (main program; only staged program)

| CALL target | Purpose | Where staged |
|---|---|---|
| TBLF03 | Status code table lookup (wildcard resolution; table AGHSTS) | MMSRC (confirmed available) |
| TBLF04 | Status code table validation (description + valid flag; table AGHSTS) | MMSRC (confirmed available) |
| DAT508 | System date with century | Available (shared utility) |
| DAT507 | YMD-to-DMY date conversions | CTLSRC (confirmed available) |
| SPM867 | Document detail view (inquiry flag I, document number) | Not found |

## Appendix E: Modification History

- Source header: created 13/12/2012 by Janice Tay; description "School Debit
  Note Enquiry (e-Invoice)". The modification block in the header is empty --
  no post-creation changes are recorded in the staged source.
- No commented-out code (column 7 = '-') found in the staged RPG; therefore no
  removed logic is documented.
- One residual comment (line 35) references a "salesperson protection" check
  that does not exist in this program; recorded as a copy-paste remnant, not
  as behaviour.
