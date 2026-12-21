# Crt e-Invoice for Sch Debit Note
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S638 | Primary Program: SPM112 | Controller: none (RPG called directly from the menu)

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **Crt e-Invoice for
Sch Debit Note** module (menu S638). The module lets a school administration user
create an e-Invoice for a School Debit Note: the user finds a completed debit note
with an outstanding balance, confirms the sub-bu code and the attention-to name for
the customer, and confirms. The system then writes the e-Invoice header and one
e-Invoice detail line per debit note line, with an item description per line.

The content is derived strictly from the staged source:

- `SPM112.RPG` (main program, 487 lines, RPG)
- `SPM112FM.DSPF` (display file, 2 record formats: SCRN1 entry, SCRN2 detail/confirm)

No CL program (CLP) is staged for this module; the menu calls SPM112 directly.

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

**Crt e-Invoice for Sch Debit Note** is an e-Invoice creation module of the Music
School Administration System. The e-Invoice is the electronic invoice record used for
the e-Invoicing process; this module creates the e-Invoice document (header plus
detail lines) that represents a School Debit Note.

The user:

1. Enters or searches a School Debit Note number (green-screen title: 'SPM112-1').
2. The system validates the debit note: it must exist, be in 'C'omplete status, have
   an outstanding balance greater than zero, and must not have been e-Invoiced before.
3. The system checks that the user is authorised to create an e-Invoice for the
   school that issued the debit note.
4. The user is shown the debit note summary and enters the sub-bu code and the
   "Attention To" name (green-screen title: 'SPM112-2').
5. The system validates the sub-bu code (exists, active, belongs to the customer who
   is registered for e-Invoice) and the attention-to entry.
6. On Confirm, the system writes the e-Invoice header record and one e-Invoice detail
   record per debit note line, then returns to the entry screen so the next debit
   note can be processed.

### Programs

| Program | Type | Purpose |
|---|---|---|
| SPM112 | RPG (OPM, fixed format) | Main program: both screens, all validation, e-Invoice header/detail creation |
| SPM868 | RPG | Debit note search (Cmd 03 on the entry screen) |
| SPM867 | RPG | View debit note details (Cmd 05 on the detail screen) |
| ARG521 | RPG | Sub-bu code search (Cmd 03 on the detail screen) |
| SGM527 | RPG | User-to-school authorisation check |
| DATE10 | RPG | System date retrieval |
| DAT507 | RPG | Date format conversion |
| GETALP | RPG | Numeric to alphabetic conversion (credit terms) |

## 2. How to Access This Module

- Menu S638 "Crt e-Invoice for Sch Debit Note" calls program **SPM112** directly.
  There is **no CLP wrapper** for this module: no program-level authorisation gate
  (such as the school-user auth program or a user-group check) exists in the staged
  entry point. Access is enforced by the calling menu and IBM i object authority.
- The menu reference (Menu and Programs - 16122026 SCH_Fritz.csv, row S638) does not
  populate a menu option number for this row.
- Inside the program, the user's internal user number is looked up from the menu user
  profile using the signed-in user profile. If no profile record exists, the internal
  user number is zero.
- A per-school authorisation check (program SGM527) is run for the school on the
  selected debit note; if the user is not authorised for that school, the debit note
  cannot be e-Invoiced.

| Menu | Option | Called Program |
|---|---|---|
| S638 Crt e-Invoice for Sch Debit Note | (not populated in the menu reference) | SPM112 (RPG, no CLP) |

## 3. User Stories

Full stories with acceptance criteria are in `SPM112-User-Stories.md`.

- US-001 | Access the module through the menu without a program-level gate
- US-002 | Be identified by my internal user number
- US-003 | Pick a debit note by entry or by search
- US-004 | Have the debit note checked before I can proceed
- US-005 | View the full debit note details from the summary screen
- US-006 | Be blocked if I am not authorised for the debit note school
- US-007 | Choose and validate the sub-bu code
- US-008 | Have my customer's e-Invoice registration checked
- US-009 | Enter the Attention To name
- US-010 | Confirm to create the e-Invoice header and detail lines
- US-011 | Have a readable item description on every invoice line
- US-012 | Process the next debit note without re-running the module
- US-013 | Leave the module at any point without creating an e-Invoice

## 4. Business Rules

### BR-001: No Program-Level Authorisation Gate (Menu/Object Authority Only)
The menu calls the program directly; no CLP wrapper and no program-level
authorisation call (school-user auth or user-group check) exist in the staged entry
point. Access to the module is controlled by the calling menu and by IBM i object
authority on the program and the files it uses.
Source: staged entry point SPM112.RPG (no CL program staged for module S638).

### BR-002: The User Is Identified From The Menu User Profile
At start-up the program looks up the signed-in user profile in the menu user profile
file. If a record exists, the user's internal user number is used for the
authorisation check and for the "updated by" stamp on created records. If no record
exists, the internal user number is zero; the authorisation check result for a zero
user number is "Unable to determine from source code."
Source: SPM112.RPG (MENUPRF chain by user profile at start-up).

### BR-003: The GST Registration Number Is Taken From System Option 9333
At start-up the program reads system option 9333. If the option record exists, its
value is used as the GST registration description and the 12-character GST
registration number is derived from it; the number is stamped onto every e-Invoice
header created. If the option record does not exist, the GST registration number is
left blank on the invoice. The business meaning of option 9333 (the company GST
registration) is not documented in the staged source.
Source: SPM112.RPG (OPTIONS chain 9333 at start-up).

### BR-004: The Document Type Is Fixed To School Debit Note e-Invoice
Every e-Invoice created by this module carries the fixed document type '4'
(e-Invoice for a school debit note), on both the header and the detail lines. The
document number is the debit note number itself.
Source: SPM112.RPG (document type initialised to '4'; header document number set from the debit note number).

### BR-005: The Debit Note Must Exist
The entered or searched debit note number must resolve to a debit note header record.
If it cannot be found, the error "Invalid Debit Note no. entered." is shown and the
user returns to the entry screen.
Source: SPM112.RPG (debit note header chain; error 01).

### BR-006: The Debit Note Must Be In Complete Status
The debit note header status must be 'C' (Complete). Any other status produces the
error "This debit note must be in 'C'omplete status." and the debit note cannot be
e-Invoiced.
Source: SPM112.RPG (debit note header status check; error 02).

### BR-007: The Debit Note Must Have An Outstanding Balance
For each debit note line the program looks up the corresponding e-Invoice line status
record (keyed by the invoice number and sequence held on the debit note line) and
totals the outstanding balance (including GST) and the void amount (including GST).
If the total outstanding amount is zero, the debit note is treated as fully paid and
the error "This Debit Note has been fully paid." is shown. The totals (total amount,
outstanding amount, void amount) are displayed on the summary screen so the user can
see what is being invoiced.
Source: SPM112.RPG (debit note detail scan with e-Invoice status lookup; error 03).

### BR-008: A Debit Note Can Be e-Invoiced Only Once
Before proceeding, the program checks the e-Invoice header file for an existing
record with document type '4' and this debit note number. If one exists, the error
"This debit note has already been e-Invoiced." is shown and processing stops. There is
no in-module path to cancel or reverse a created e-Invoice.
Source: SPM112.RPG (e-Invoice header existence check; error 04).

### BR-009: The User Must Be Authorised For The Debit Note School
The program calls the school authorisation check (program SGM527) with the user's
internal user number and the school (store) number carried on the debit note. Only a
'Y' (authorised) result continues; otherwise the error "You are not authorised to
create e-invoice for this D/N." is shown.
Source: SPM112.RPG (SGM527 call; error 12).

### BR-010: The Sub-BU Code Is Mandatory, Valid And Active
On the summary screen the sub-bu code must be entered (error "Sub-BU Code must be
entered."). It must exist in the sub-bu code master (error "Invalid Sub-BU Code
entered.") and it must be in 'A'ctive status. The active check carries two
implementation generations: a check added on 23/12/2016 that shows the error "Sub-BU
Code must be 'A'ctive." and an older, now-shadowed check that would show "Sub-BU Code
must be in 'A'ctive status." In practice the 23/12/2016 check fires first, so the
older message is never displayed. The sub-bu code description is displayed once a
valid code is found.
Source: SPM112.RPG (sub-bu code entry, master chain, active checks; errors 05, 06, 13, 07).

### BR-011: The Customer Must Be Registered For e-Invoice
The customer on the debit note must have a registration record in the e-Invoice
customer registration file; otherwise the error "Customer has not been registered for
e-Invoice." is shown.
Source: SPM112.RPG (customer-only registration chain; error 08).

### BR-012: The Sub-BU Code Must Belong To The Customer And Be Active For The Customer
Two further registration checks apply: the combination of customer and sub-bu code
must exist in the e-Invoice customer registration file (otherwise "Sub-BU Code does
not belong to this customer."), and the customer's registration records must include
at least one record in 'A'ctive status (otherwise "Sub-BU Code must be 'A'ctive for
this Customer.").
Source: SPM112.RPG (customer + sub-bu registration chain; active-registration scan; errors 11, 09).

### BR-013: The Attention To Name Is Mandatory
The "Attention To" name (the contact at the customer the invoice is addressed to)
must be entered before the invoice can be confirmed; otherwise the error "Attention
To must be entered." is shown.
Source: SPM112.RPG (attention-to blank check; error 10).

### BR-014: The e-Invoice Header Is Built From Fixed Rules
On Confirm the e-Invoice header record is written with the following fixed or derived
values:
- Document type '4'; document number = the debit note number; customer = the debit
  note customer; date = the debit note date.
- Source type '5' and source document = the debit note number flagged as type 'D'
  (debit note).
- Sub-bu code = the validated sub-bu code; PO reference and PO date = blank/zero.
- Currency = 'SGD' (fixed); freight = zero.
- GST amount = the debit note header GST amount; gross amount = the debit note header
  amount plus GST.
- Attention To = as entered; document description = the fixed text "Your ref.:" taken
  from the program's description table.
- Credit terms: taken from the customer's credit terms record; stored as the number
  of days plus the letter 'D' (for example "30D"); if the customer has no credit
  terms record or the term is zero days, the value is stored as "00".
- GST applied = 'Y'; GST registration number = from system option 9333 (BR-003); GST
  rate = the debit note header GST rate.
- Record status = 'N' (new); updated by = the internal user number with the system
  date and time; the approve, submit and acknowledge fields are left empty for
  downstream e-Invoice processing.
Source: SPM112.RPG (e-Invoice header build and write on Confirm).

### BR-015: One e-Invoice Detail Line Per Debit Note Line
For each debit note line the program writes one e-Invoice detail record: the sequence
number increments per line, the unit price is the debit note line amount, the
quantity is fixed at 1, the GST is the debit note line GST, and the extended amount is
the line amount plus the line GST.
Source: SPM112.RPG (e-Invoice detail build and write per debit note line).

### BR-016: The Item Description Is Built From The e-Invoice Line Status
Each e-Invoice detail line carries an item description built from the debit note line
and its e-Invoice line status record (where one exists):
- The student name is looked up from the student master by the student number on the
  debit note line.
- For item type 'C' (course): the description reads "Student:<name> Course:<course
  unit description> Yr/Mth:<year/month>", where the course unit description comes from
  the course unit master by the course code and the year/month comes from the
  e-Invoice line status record.
- For item type 'R' (registration fee): the description reads "Student:<name> REG
  FEE Yr/Mth:<year/month>". This registration-fee variant was added on 23/12/2016.
- If the debit note line has no e-Invoice line status record, the item description is
  left blank.
Source: SPM112.RPG (item description build; 23/12/2016 registration-fee change).

### BR-017: Confirm Returns To The Entry Screen For The Next Debit Note
After a successful Confirm, the program returns to the entry screen with the debit
note field reset, so several debit notes can be e-Invoiced in one run. Cmd 01
(Return) on the entry screen ends the module; Cmd 01 (Return) on the summary screen
goes back to the entry screen. In both cases nothing is written when returning.
Source: SPM112.RPG (flow after the header/detail write; Return command handling).

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Mermaid source below (rendered image to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S638 Crt e-Invoice for Sch Debit Note] --> B[Run SPM112 directly, no CLP wrapper]
    B --> C[Load control values, system date, GST registration number from option 9333, internal user number]
    C --> D[Screen 1: enter or search the School Debit Note number]
    D --> E{Cmd 01 Return}
    E -- yes --> Z[End, nothing written]
    E -- no --> F{Debit note exists}
    F -- no --> D
    F -- yes --> G{Debit note in Complete status}
    G -- no --> D
    G -- yes --> H[Total outstanding and void amounts from e-Invoice line status]
    H --> I{Outstanding total greater than zero}
    I -- no --> D
    I -- yes --> J{Debit note already e-Invoiced}
    J -- yes --> D
    J -- no --> K{User authorised for the debit note school}
    K -- no --> D
    K -- yes --> L[Load debit note summary data, show Screen 2]
    L --> M{Cmd 01 Return}
    M -- yes --> D
    M -- no --> N{Sub-BU Code entered, valid and active}
    N -- no --> L
    N -- yes --> O{Customer registered for e-Invoice, sub-BU belongs to customer and active registration present}
    O -- no --> L
    O -- yes --> P{Attention To entered}
    P -- no --> L
    P -- yes --> Q{Cmd 07 Confirm}
    Q -- no --> L
    Q -- yes --> R[Write e-Invoice header record]
    R --> S[Write one e-Invoice detail record per debit note line with item description]
    S --> D
```

Numbered walkthrough:

1. The menu runs SPM112 directly. The program loads the menu control record, the
   system date, the GST registration number (system option 9333) and the internal
   user number (menu user profile), and sets the document type to '4'.
2. Screen 1 shows the date/time banner and the Debit Note entry field.
3. Cmd 01 (Return) ends the module. Cmd 03 (Debit Note Search) opens the debit note
   search (SPM868); a returned number fills the field, otherwise the user re-enters.
4. The entered debit note is validated: it must exist (error 01), be in 'C'omplete
   status (error 02). The program then totals the outstanding and void amounts from
   the e-Invoice line status records (error 03 if the outstanding total is zero), and
   checks the debit note has not already been e-Invoiced (error 04).
5. The school authorisation check (SGM527) runs for the debit note school (error 12
   if not authorised).
6. The summary data (customer number and name, school number and name, batch number,
   student count, total amount, outstanding amount, void amount, debit note date) is
   loaded and Screen 2 is shown.
7. On Screen 2: Cmd 01 returns to Screen 1; Cmd 03 opens the sub-bu code search
   (ARG521); Cmd 05 opens the debit note detail view (SPM867).
8. Validation on Screen 2: sub-bu code entered (05), valid (06), active (13/07);
   customer registered for e-Invoice (08); sub-bu belongs to the customer (11) with at
   least one active registration (09); attention-to entered (10).
9. Cmd 07 (Confirm): the e-Invoice header is written (BR-014) and one e-Invoice
   detail line per debit note line is written (BR-015, BR-016).
10. The program returns to Screen 1 with a fresh debit note field (BR-017).

## 6. Validation Rules

| # | Rule | Field or Condition | What Happens if it Fails |
|---|---|---|---|
| V01 | Debit note must exist | Debit Note number | Error 01 "Invalid Debit Note no. entered.", back to entry screen |
| V02 | Debit note must be in Complete status | Debit note header status = 'C' | Error 02 "This debit note must be in 'C'omplete status." |
| V03 | Debit note must not be fully paid | Total outstanding amount (with GST) from e-Invoice line status > 0 | Error 03 "This Debit Note has been fully paid." |
| V04 | Debit note not already e-Invoiced | No e-Invoice header exists for document type '4' + this debit note number | Error 04 "This debit note has already been e-Invoiced." |
| V05 | User authorised for the debit note school | SGM527 check returns 'Y' for user + debit note school | Error 12 "You are not authorised to create e-invoice for this D/N." |
| V06 | Sub-BU Code must be entered | Sub-BU Code not blank | Error 05 "Sub-BU Code must be entered." |
| V07 | Sub-BU Code must exist | Sub-bu code master lookup | Error 06 "Invalid Sub-BU Code entered." |
| V08 | Sub-BU Code must be active | Sub-bu status = 'A' | Error 13 "Sub-BU Code must be 'A'ctive." (added 23/12/2016; older message 07 "Sub-BU Code must be in 'A'ctive status." is shadowed) |
| V09 | Customer registered for e-Invoice | e-Invoice customer registration exists for the customer | Error 08 "Customer has not been registered for e-Invoice." |
| V10 | Sub-BU Code belongs to this customer | Registration exists for customer + sub-bu code | Error 11 "Sub-BU Code does not belong to this customer." |
| V11 | Customer has an active e-Invoice registration | At least one registration record for the customer with status 'A' | Error 09 "Sub-BU Code must be 'A'ctive for this Customer." |
| V12 | Attention To must be entered | Attention To not blank | Error 10 "Attention To must be entered." |

## 7. Data Entities

Business names; physical file names in parentheses:

- School Debit Note Header (SPMDNH) -- debit note number, status, customer, school, batch number, date, student count, total amount, GST amount, GST rate
- School Debit Note Detail (SPMDND) -- debit note number + sequence, student number, amount, GST, invoice number and invoice sequence
- e-Invoice Line Status (SPMIVD) -- invoice number + sequence, outstanding balance, outstanding GST, void amount, void GST, item type (course / registration fee), course code, year/month
- e-Invoice Header (ARGHDR) -- document type + document number (key), customer, date, source type/organisation, sub-bu code, PO reference/date, currency, freight, GST, gross amount, attention to, description, credit terms, GST applied/registration/rate, status, updated-by stamp, approve/submit/acknowledge fields
- e-Invoice Detail (ARGDTL) -- document type + document number + sequence, unit price, quantity, GST, extended amount, item description
- e-Invoice Customer Registration (ARGSBR) -- customer number (+ sub-bu code), registration status
- Sub-BU Code Master (ARGSBU) -- sub-bu code, description, status
- Customer Credit Terms (ARCRDT) -- customer number, credit term days
- Customer Master (CUSINF) -- customer number, customer business name
- Course Unit (SGMCCU) -- course code, course unit description
- Student Master (SSTMSX) -- student number, student name
- School (Store) Master (TBLSTR) -- school/store number, school/store name
- Menu User Profile (MENUPRF) -- signed-in user profile (key), internal user number
- System Options (OPTIONS) -- option key 9333 (GST registration number)
- Menu Control (MENUCTL) -- control record key 1 (control values)

## 8. External Interfaces

### Programs Called By This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| DATE10 | SPM112 | Get system date | Available (CTLSRC) |
| DAT507 | SPM112 | Date format conversion (debit note date display) | Available (CTLSRC) |
| SPM868 | SPM112 | School Debit Note search (Cmd 03 on entry screen, mode 'M') | Available (SCSRC) |
| SGM527 | SPM112 | User-to-school authorisation check for the debit note school | Available |
| ARG521 | SPM112 | Sub-bu code search by customer (Cmd 03 on summary screen) | Not found |
| SPM867 | SPM112 | View debit note details (Cmd 05 on summary screen, flag 'I') | Not found |
| GETALP | SPM112 | Credit term days to alphabetic string for the invoice credit terms | Available (CTLSRC) |

### Database Files Used

| File | Use in this module |
|---|---|
| SPM112FM | Display (SCRN1 entry, SCRN2 summary/confirm) |
| MENUCTL | Read (menu control record at start-up) |
| MENUPRF | Read (internal user number from signed-in user profile) |
| OPTIONS | Read (option 9333, GST registration number) |
| SPMDNH | Read (debit note header: existence, status, summary data) |
| SPMDND | Read (debit note lines for outstanding totals and invoice detail build) |
| SPMIVD | Read (per-line e-Invoice status: outstanding/void amounts, item type, course code, year/month) |
| ARGHDR | Read + Write (duplicate check; e-Invoice header written on Confirm) |
| ARGDTL | Write (e-Invoice detail lines written on Confirm) |
| ARGSBU | Read (sub-bu code master: existence, active status, description) |
| ARGSBR | Read (e-Invoice customer registration checks) |
| ARCRDT | Read (customer credit terms for the invoice credit term) |
| CUSINF | Read (customer business name) |
| SGMCCU | Read (course unit description for the item description) |
| SSTMSX | Read (student name for the item description) |
| TBLSTR | Read (school/store name) |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Run the module | Calling menu entry + IBM i object authority | No CLP wrapper; no program-level auth call (SGM580/GETUSR) exists in the staged entry point |
| Create an e-Invoice for a debit note school | SGM527 check returns 'Y' for the internal user number and the debit note school | Error 12 shown otherwise |
| Identify the user | Menu user profile record for the signed-in user profile | Absent profile gives a zero internal user number; authorisation outcome for zero is "Unable to determine from source code." |

Risk note: because there is no program-level gate, any user who can reach menu S638
and has object authority on the files can select any debit note; the only restriction
is the per-school SGM527 check. The "updated by" field records the internal user
number (which is zero when no profile record exists), so auditability of created
invoices depends on the menu user profile being maintained.

## 10. Error Messages

Messages as defined in the program (verbatim), with the business trigger:

| # | Message (verbatim) | When Shown |
|---|---|---|
| 01 | Invalid Debit Note no. entered. | The entered/searched debit note number is not found in the debit note header file |
| 02 | This debit note must be in 'C'omplete status. | The debit note header status is not 'C' (Complete) |
| 03 | This Debit Note has been fully paid. | The total outstanding amount (with GST) from the e-Invoice line status records is zero |
| 04 | This debit note has already been e-Invoiced. | An e-Invoice header already exists for document type '4' and this debit note number |
| 05 | Sub-BU Code must be entered. | Sub-bu code is blank on the summary screen |
| 06 | Invalid Sub-BU Code entered. | The sub-bu code does not exist in the sub-bu code master |
| 07 | Sub-BU Code must be in 'A'ctive status. | Older active check; shadowed by the 23/12/2016 check (error 13) -- never displayed in the current build |
| 08 | Customer has not been registered for e-Invoice. | The debit note customer has no e-Invoice customer registration record |
| 09 | Sub-BU Code must be 'A'ctive for this Customer. | None of the customer's e-Invoice registration records is in 'A'ctive status |
| 10 | Attention To must be entered. | The Attention To name is blank |
| 11 | Sub-BU Code does not belong to this customer. | No registration record exists for the customer + sub-bu code combination |
| 12 | You are not authorised to create e-invoice for this D/N. | The SGM527 authorisation check for the debit note school does not return 'Y' |
| 13 | Sub-BU Code must be 'A'ctive. | The sub-bu code master record is not in 'A'ctive status (check added 23/12/2016) |

## 11. Known Gaps and Business Risks

- **No program-level authorisation.** There is no CLP and no SGM580/GETUSR-style gate
  in the staged entry point; access rests on the calling menu and object authority.
  The only business-level restriction is the SGM527 per-school check.
- **SPM867 (view debit note details) and ARG521 (sub-bu code search) are not
  staged.** Their internal behaviour is "Unable to determine from source code.";
  their roles are documented from the call sites.
- **MENUPRF and OPTIONS file definitions are not staged in this folder.** Their
  layouts are documented from the fields referenced by the program only.
- **GST registration number comes from a single system option (9333).** If the option
  record is missing, invoices are created with a blank GST registration number and no
  warning is given.
- **Duplicate e-Invoicing protection depends on the header check only.** The check is
  performed before the write; there is no transactional guard in the staged source,
  and two concurrent sessions selecting the same debit note are "Unable to determine
  from source code."
- **No reversal path.** A created e-Invoice (status 'N') cannot be voided or deleted
  from this module; correction must happen in downstream e-Invoice processing.
- **Shadowed validation message.** The 23/12/2016 change added a second sub-bu active
  check (error 13) in front of the original check (error 07); the older message is
  defined but unreachable in the current build.
- **Zero internal user number.** If the signed-in profile has no menu user profile
  record, created invoices are stamped with a zero user number; the SGM527 outcome
  for a zero user number is "Unable to determine from source code."
- **Unused definition.** A guarantee/warranty card overlay is defined in the program
  but is not used anywhere in the visible code (legacy definition).

## 12. Considerations for Modernisation

- Add a standard program-level authorisation gate (or a menu-parameterised one) so
  that access to invoice creation does not rely solely on menu and object authority.
- Make the GST registration number a maintained company master value with a warning
  when it is missing, instead of silently issuing invoices with a blank number.
- Consolidate the duplicated sub-bu active check and retire the unreachable error
  message 07.
- Provide a controlled reversal/void function for e-Invoices created in error, or
  clearly document the downstream correction path.
- Validate the "Attention To" entry against a customer contact record rather than
  accepting free text.
- Add explicit handling (and an audit trail) for the zero-internal-user-number case.
