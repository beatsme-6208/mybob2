# SPM112 -- Crt e-Invoice for Sch Debit Note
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A (and 12.2) |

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

**Crt e-Invoice for Sch Debit Note** (menu S638) allows a school administration user
to create an e-Invoice for a School Debit Note. The user enters or searches a debit
note number; the program validates that the debit note exists, is in 'C'omplete
status, still has an outstanding balance (per-line outstanding amounts are read from
the e-Invoice line status file), and has not been e-Invoiced before. The program then
checks that the user is authorised for the school on the debit note (program SGM527),
loads the debit note summary data, and on the summary screen the user enters the
sub-bu code and the "Attention To" name. After the sub-bu/customer registration
checks pass, Cmd 07 (Confirm) writes one e-Invoice header record (document type '4',
document number = debit note number, currency SGD, GST applied, status 'N') and one
e-Invoice detail record per debit note line, each with an item description built from
the student name, course (or REG FEE) and year/month. The program then returns to the
entry screen for the next debit note.

There is no CLP for this module: the menu calls SPM112 directly, and there is no
program-level authorisation gate (no SGM580/GETUSR call) in the staged entry point.
Access is enforced by the calling menu and IBM i object authority, with the SGM527
per-school check as the only business-level restriction.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM112.RPG | 487 | Main program: start-up, entry screen, summary/confirm screen, e-Invoice header/detail creation |
| SPM112FM.DSPF | 128 | Display file: SCRN1 (entry), SCRN2 (summary/confirm) |

No CL program (CLP) is staged for this module.

### 1.2 Scope

In scope: the start-up sequence, both screens, all validations, the e-Invoice
header/detail build and write, and the flow control.
Out of scope / not traceable: the internal behaviour of SPM868 (debit note search),
SPM867 (view debit note details), ARG521 (sub-bu code search), SGM527 (school
authorisation), DATE10, DAT507 and GETALP -- "Unable to determine from source code."
(only DATE10, DAT507 and GETALP are confirmed shared utilities; SPM868 is staged for
its own module; the rest are documented from their call sites only).

## 2. Program Overview

### 2.1 SPM112 (RPG, main program)

A fixed-format OPM display program. It:

- initialises reference data: menu control record (key 1), system date (DATE10) and
  the YYMMDD system date (DAT507), the GST registration number from system option
  9333, and the internal user number from the menu user profile (by signed-in user
  profile); the document type is fixed to '4';
- runs the entry screen loop (SCRN1): Cmd 01 ends, Cmd 03 opens the debit note search
  (SPM868); the debit note is validated (exists, Complete, outstanding balance, not
  already e-Invoiced), the school authorisation check (SGM527) runs, and the summary
  data is loaded (subroutine GETREC);
- runs the summary/confirm screen loop (SCRN2): Cmd 01 returns to entry, Cmd 03 opens
  the sub-bu code search (ARG521), Cmd 05 opens the debit note detail view (SPM867);
  the sub-bu code, customer registration and attention-to validations run;
- on Cmd 07 (Confirm) writes the e-Invoice header (ARGHDR) and one e-Invoice detail
  record per debit note line (ARGDTL, fields initialised by subroutine INTDTL), then
  returns to the entry screen for the next debit note.

Subroutines: GETREC (load summary display data), INTDTL (initialise the detail work
fields before the detail build loop).

### 2.2 SPM112FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: Debit Note number (input, error-highlighted), error line, date/time banner. Keys: Cmd 01 Return, Cmd 03 Debit Note Search. Green-screen title 'SPM112-1', heading "e-Invoice for School" |
| SCRN2 | Summary/confirm: debit note number, batch number, customer number/name, student count, debit note total/outstanding/void amounts, school (store) number/name, debit note date, Sub-BU Code (input), sub-bu description, Attention To (input), error line. Keys: Cmd 01 Return, Cmd 03 SBU Code Search, Cmd 05 View Debit Note Details, Cmd 07 Confirm. Green-screen title 'SPM112-2' |

The display file carries the PRINT keyword, but no print routine is invoked in the
staged program.

## 3. Functional Specification

### 3.1 Start-up Sequence

1. The menu control record (key 1) is read.
2. The system date is obtained (DATE10) and converted to YYMMDD (DAT507).
3. The GST registration number is loaded: system option 9333 is read; if the option
   exists, its value (first 12 characters) becomes the GST registration number;
   otherwise it is blank.
4. The internal user number is looked up from the menu user profile by the signed-in
   user profile; if no record exists it is zero.
5. The document type is set to '4' (e-Invoice for school debit note).

### 3.2 Entry Screen (SCRN1)

The screen shows the date/time banner and the Debit Note input field.

Sequence per screen entry:

1. Cmd 01 (Return): end the program; nothing is written.
2. Cmd 03 (Debit Note Search): opens the debit note search (SPM868, mode 'M'); if a
   debit note number is returned it fills the field, otherwise the user re-enters.
3. Debit note validation:
   - the debit note must exist in the header file (else error 01, back to entry);
   - the debit note header status must be 'C' (Complete) (else error 02, back to
     entry).
4. Outstanding/void totals: the debit note lines are read; for each line the
   e-Invoice line status record (keyed by the invoice number and sequence on the line)
   is looked up, and the outstanding balance (+GST) and void amount (+GST) are
   accumulated. If the total outstanding amount is zero, error 03 ("fully paid") is
   shown and the user returns to entry.
5. Duplicate check: the e-Invoice header file is checked for a record with document
   type '4' and this debit note number; if one exists, error 04 ("already been
   e-Invoiced") is shown and the user returns to entry.
6. School authorisation: program SGM527 is called with the internal user number and
   the debit note school number; if the result is not 'Y', error 12 ("You are not
   authorised to create e-invoice for this D/N.") is shown and the user returns to
   entry.
7. Summary data load (subroutine GETREC): customer number and name (customer master),
   school (store) number and name (school master), debit note date (converted for
   display), batch number, total amount (amount + GST) and student count from the
   debit note header.

### 3.3 Summary / Confirm Screen (SCRN2)

Shows the debit note summary (section 14.2) with the Sub-BU Code and Attention To
input fields.

Sequence per screen entry:

1. Cmd 01 (Return): back to the entry screen (nothing written).
2. Cmd 03 (SBU Code Search): opens the sub-bu code search (ARG521) for the debit note
   customer; a returned sub-bu code fills the field.
3. Cmd 05 (View Debit Note Details): opens the debit note detail view (SPM867, flag
   'I') for the selected debit note.
4. Sub-bu code validation:
   - must be entered (else error 05);
   - must exist in the sub-bu code master (else error 06);
   - must be in 'A'ctive status -- a check added on 23/12/2016 shows error 13; an
     older check (error 07) follows it and is therefore never reached. The sub-bu
     description is displayed once the master record is found.
5. Customer registration validation:
   - the customer must have an e-Invoice customer registration record (else error 08);
   - the customer + sub-bu code combination must be registered (else error 11);
   - the customer's registration records must include at least one 'A'ctive record
     (else error 09).
6. Attention To: must be entered (else error 10).

### 3.4 Confirm Processing (Cmd 07)

1. The e-Invoice header is built and written (ARGHDR):
   - document type '4'; document number = the debit note number; customer = the debit
     note customer; date = the debit note date;
   - source type '5', source document = the debit note number flagged type 'D'
     (debit note);
   - sub-bu code = the validated code; PO reference/date blank/zero;
   - currency 'SGD' (fixed); freight zero;
   - GST amount = the debit note header GST; gross = the debit note header amount
     plus GST;
   - attention to = as entered; document description = the fixed text "Your ref.:"
     from the program's description table;
   - credit terms: from the customer's credit terms record -- the term days converted
     to alphabetic plus the letter 'D' (for example "30D"); if there is no credit
     terms record or the term is zero, the value is "00";
   - GST applied 'Y'; GST registration number = from system option 9333; GST rate =
     the debit note header GST rate;
   - record status 'N' (new); updated by = the internal user number, with the system
     date and time; approve, submit and acknowledge fields left empty.
2. The detail work fields are initialised (subroutine INTDTL), then the debit note
   lines are re-read; for each line one e-Invoice detail record is written (ARGDTL):
   - document type '4', document number = the debit note number, sequence incremented
     per line;
   - unit price = the line amount; quantity = 1; GST = the line GST; extended = line
     amount + line GST;
   - item description: the student name is looked up from the student master by the
     line's student number; where the line's e-Invoice line status record exists, the
     description is built as:
     - item type 'C' (course): "Student:<name> Course:<course unit description>
       Yr/Mth:<year/month>" (course unit description from the course unit master by
       the line status course code);
     - item type 'R' (registration fee, added 23/12/2016): "Student:<name> REG FEE
       Yr/Mth:<year/month>";
     - where no line status record exists, the description stays blank.
3. The program returns to the entry screen with the debit note field reset, so the
   next debit note can be processed in the same run.

## 4. Logical Application Structure

```
Menu S638
  +-- SPM112 (main program, no CLP)
      +-- DATE10, DAT507 .... system date / date conversion
      +-- SPM868 ............ debit note search (Cmd 03 screen 1)
      +-- SPM867 ............ view debit note details (Cmd 05 screen 2)
      +-- ARG521 ............ sub-bu code search (Cmd 03 screen 2)
      +-- SGM527 ............ school authorisation check
      +-- GETALP ............ credit term days to alphabetic
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs SPM112 directly. The program loads reference data (menu control, system
date, GST registration number, internal user number) and shows the entry screen. The
user types or searches a debit note number. The program validates the debit note: it
must exist, be in Complete status, have a non-zero total outstanding amount (summed
from the per-line e-Invoice status records), and must not already have an e-Invoice
header of type '4'. The user's authorisation for the debit note school is checked via
SGM527. When all checks pass, the debit note summary data is loaded and the summary
screen is shown, where the user enters (or searches) the sub-bu code and the
attention-to name. The sub-bu code must exist, be active, and belong to a customer
that is registered for e-Invoice with at least one active registration; the
attention-to name is mandatory. Cmd 07 (Confirm) writes the e-Invoice header and one
e-Invoice detail line per debit note line, then returns to the entry screen. Cmd 01
(Return) at any point exits or returns without writing anything.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | Debit note exists | debit note header lookup | error 01, back to entry |
| D2 | Debit note status is 'C' (Complete) | debit note header status | error 02, back to entry |
| D3 | Total outstanding amount (with GST) not zero | per-line e-Invoice status records | error 03, back to entry |
| D4 | No existing e-Invoice header for type '4' + debit note number | e-Invoice header lookup | error 04, back to entry |
| D5 | SGM527 authorisation returns 'Y' for user + debit note school | SGM527 | error 12, back to entry |
| D6 | Sub-BU Code not blank | user input | error 05, back to summary |
| D7 | Sub-BU Code exists in the sub-bu master | sub-bu master lookup | error 06, back to summary |
| D8 | Sub-BU Code active (23/12/2016 check shows error 13; legacy check error 07 is shadowed) | sub-bu master status | error 13 (then legacy 07 unreachable), back to summary |
| D9 | Customer has an e-Invoice registration | customer registration lookup | error 08, back to summary |
| D10 | Customer + Sub-BU combination is registered | customer + sub-bu registration lookup | error 11, back to summary |
| D11 | Customer has at least one active registration | registration status scan | error 09, back to summary |
| D12 | Attention To not blank | user input | error 10, back to summary |
| D13 | Cmd 07 Confirm pressed | command key | re-enter |
| D14 | Cmd 01 Return (entry / summary) | command key | end program / back to entry |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | SPM112 starts | Start-up (reference data loaded) |
| Start-up | load complete | Entry screen |
| Entry screen | Cmd 01 Return | Ended (nothing written) |
| Entry screen | search returns no number | Entry screen |
| Entry screen | any validation failure (D1-D5) | Entry screen (error shown) |
| Entry screen | all checks pass | Summary screen |
| Summary screen | Cmd 01 Return | Entry screen |
| Summary screen | any validation failure (D6-D12) | Summary screen (error shown) |
| Summary screen | Cmd 07 Confirm | e-Invoice created (header + detail lines written) |
| e-Invoice created | flow returns | Entry screen (new debit note number) |

## 8. Business Rules

(Embedded in full from `SPM112-Business-Rules-Wiki.md`.)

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

## 9. User Stories

(Embedded in full from `SPM112-User-Stories.md`.)

### Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Identification | US-001, US-002 | Entry, security, user identification |
| Epic 2: Finding the Debit Note | US-003, US-004, US-005 | Search, validation, detail view |
| Epic 3: School Authorisation | US-006 | Per-school authorisation check |
| Epic 4: Configuring the e-Invoice | US-007, US-008, US-009 | Sub-BU code, registration checks, attention to |
| Epic 5: Creating the e-Invoice | US-010, US-011 | Confirm, header and detail creation, item descriptions |
| Epic 6: Flow and Cancellation | US-012, US-013 | Repeat processing, safe exit |

### US-001 | Access the module through the menu without a program-level gate
As a **school administration user**, I want to open the module from the menu and have
access controlled at the menu level, so that only users who can see the menu option
can create e-Invoices.
Priority: P0 | Confidence: High
Acceptance criteria:
- The menu calls SPM112 directly; there is no CLP wrapper and no program-level auth
  call in the staged entry point.
- Access to the program and its files is governed by the calling menu and IBM i
  object authority.
- Inside the program, the only business-level restriction is the per-school
  authorisation check (US-006).
Business Rules Covered: BR-001

### US-002 | Be identified by my internal user number
As a **school administration user**, I want the system to identify me from my signed-in
profile so that the e-Invoices I create are stamped with my user number.
Priority: P1 | Confidence: Medium
Acceptance criteria:
- At start-up the program looks up my signed-in user profile in the menu user profile.
- If found, my internal user number is used for the school authorisation check and is
  written as the "updated by" stamp on every e-Invoice I create (with the system date
  and time).
- If my profile has no menu user profile record, the internal user number is zero.
Business Rules Covered: BR-002

### US-003 | Pick a debit note by entry or by search
As a **school administration user**, I want to type or search the School Debit Note
number, so that I can target the right debit note quickly.
Priority: P0 | Confidence: High
Acceptance criteria:
- The entry screen shows a Debit Note field (8-digit number).
- Cmd 03 (Debit Note Search) opens the debit note search program (SPM868); a returned
  number fills the field; if no number is returned I stay on the entry screen.
- Cmd 01 (Return) ends the module without creating anything.
Business Rules Covered: BR-005
User Interface: entry screen, menu name "Crt e-Invoice for Sch Debit Note"
(green-screen title: 'SPM112-1', heading "e-Invoice for School"), mode Key Entry.
Fields: Date/Time banner, Debit Note number, error line. Action keys: Cmd 01 Return,
Cmd 03 Debit Note Search.

### US-004 | Have the debit note checked before I can proceed
As a **school administration user**, I want invalid debit notes rejected with a clear
message, so that only billable debit notes can be e-Invoiced.
Priority: P0 | Confidence: High
Acceptance criteria:
- If the debit note number is not found, I see "Invalid Debit Note no. entered."
- If the debit note is not in Complete status, I see "This debit note must be in
  'C'omplete status."
- If the total outstanding amount (with GST) recorded for the debit note lines is
  zero, I see "This Debit Note has been fully paid."
- If the debit note already has an e-Invoice, I see "This debit note has already been
  e-Invoiced."
- The summary screen then shows the debit note total, outstanding and void amounts so
  I can see what will be invoiced.
Business Rules Covered: BR-005, BR-006, BR-007, BR-008

### US-005 | View the full debit note details from the summary screen
As a **school administration user**, I want to open the full debit note details while
on the summary screen, so that I can verify the lines before confirming.
Priority: P2 | Confidence: High
Acceptance criteria:
- Cmd 05 (View Debit Note Details) on the summary screen opens the debit note detail
  view program (SPM867) for the selected debit note.
Business Rules Covered: BR-004 (context of the reviewed debit note)
User Interface: summary screen, menu name "Crt e-Invoice for Sch Debit Note"
(green-screen title: 'SPM112-2', heading "e-Invoice for School"), mode Detail.
Action key: Cmd 05 View Debit Note Details.

### US-006 | Be blocked if I am not authorised for the debit note school
As a **school administration user**, I want to be able to create an e-Invoice only for
debit notes of schools I am authorised for, so that invoice creation stays within my
school scope.
Priority: P0 | Confidence: High
Acceptance criteria:
- After the debit note passes its checks, the program runs the school authorisation
  check (SGM527) with my internal user number and the school on the debit note.
- If the check does not return 'Y', I see "You are not authorised to create e-invoice
  for this D/N." and the debit note cannot be used.
- If the check returns 'Y', the debit note summary data is loaded and the summary
  screen is shown.
Business Rules Covered: BR-009

### US-007 | Choose and validate the sub-bu code
As a **school administration user**, I want to enter or search the sub-bu code that the
e-Invoice will carry, so that it is attributed to the correct business unit.
Priority: P0 | Confidence: High
Acceptance criteria:
- The Sub-BU Code field is mandatory: "Sub-BU Code must be entered." if blank.
- The code must exist in the sub-bu code master: "Invalid Sub-BU Code entered."
  otherwise.
- The code must be in Active status: "Sub-BU Code must be 'A'ctive." otherwise (a
  legacy message "Sub-BU Code must be in 'A'ctive status." is defined but unreachable
  in the current build).
- The sub-bu code description is displayed once a valid code is found.
- Cmd 03 (SBU Code Search) opens the sub-bu code search (ARG521) for the debit note
  customer and fills the field.
Business Rules Covered: BR-010
User Interface: summary screen (green-screen title: 'SPM112-2'), mode Detail with
input. Fields shown: Debit Note number, Batch number, Customer number, customer name,
number of students, debit note total amount, debit note outstanding amount, debit note
void amount, school (store) number, school (store) name, debit note date, Sub-BU Code
(input), sub-bu description, Attention To (input), error line. Action keys: Cmd 01
Return, Cmd 03 SBU Code Search, Cmd 05 View Debit Note Details, Cmd 07 Confirm.

### US-008 | Have my customer's e-Invoice registration checked
As a **school administration user**, I want the system to verify that the customer is
registered for e-Invoice and that the sub-bu code is valid for that customer, so that
invoices are only created for e-Invoice customers.
Priority: P0 | Confidence: High
Acceptance criteria:
- If the debit note customer has no e-Invoice registration, I see "Customer has not
  been registered for e-Invoice."
- If the customer + sub-bu code combination is not registered, I see "Sub-BU Code does
  not belong to this customer."
- If none of the customer's registration records is active, I see "Sub-BU Code must
  be 'A'ctive for this Customer."
Business Rules Covered: BR-011, BR-012

### US-009 | Enter the Attention To name
As a **school administration user**, I want to enter the "Attention To" contact name at
the customer, so that the invoice is addressed correctly.
Priority: P1 | Confidence: High
Acceptance criteria:
- The Attention To field is free text (20 characters) and is mandatory.
- If it is blank when I try to continue, I see "Attention To must be entered."
Business Rules Covered: BR-013

### US-010 | Confirm to create the e-Invoice header and detail lines
As a **school administration user**, I want one Confirm action to create the complete
e-Invoice (header plus one line per debit note line), so that invoice creation is a
single controlled step.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 07 (Confirm) is available once all summary-screen validations pass.
- On Confirm the e-Invoice header is written with: document type '4' and document
  number = the debit note number; the debit note customer and date; the validated
  sub-bu code; currency SGD; freight zero; GST amount = the debit note GST; gross =
  debit note amount + GST; the attention-to name; credit terms from the customer's
  credit terms record (days plus 'D', or '00' when none/zero); GST applied with the
  GST registration number from system option 9333 and the debit note GST rate; record
  status 'N' (new); my internal user number, the system date and time as the updated-by
  stamp; and empty approve/submit/acknowledge fields.
- One e-Invoice detail line is written per debit note line, with sequence number, unit
  price = line amount, quantity 1, GST = line GST, extended = line amount + line GST.
- After the write, the program returns to the entry screen for the next debit note.
Business Rules Covered: BR-004, BR-014, BR-015

### US-011 | Have a readable item description on every invoice line
As a **school administration user**, I want each invoice line to carry a description
identifying the student, course and period (or the registration fee), so that the
e-Invoice is meaningful to the customer.
Priority: P1 | Confidence: High
Acceptance criteria:
- The student name is taken from the student master by the student number on the
  debit note line.
- For a course item (type 'C'), the description reads "Student:<name> Course:<course
  unit description> Yr/Mth:<year/month>".
- For a registration-fee item (type 'R'), the description reads "Student:<name> REG
  FEE Yr/Mth:<year/month>" (variant added 23/12/2016).
- If a debit note line has no corresponding e-Invoice line status record, its item
  description is left blank.
Business Rules Covered: BR-016

### US-012 | Process the next debit note without re-running the module
As a **school administration user**, I want to stay in the module after a successful
confirm, so that I can e-Invoice several debit notes in one run.
Priority: P1 | Confidence: High
Acceptance criteria:
- After a successful Confirm, the entry screen is re-shown with the debit note field
  reset.
- The GST registration number, system date and user identification are not re-prompted.
Business Rules Covered: BR-017

### US-013 | Leave the module at any point without creating an e-Invoice
As a **school administration user**, I want to return out of the module at any point
without side effects, so that a mistaken selection cannot be dispatched.
Priority: P0 | Confidence: High
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the module; no e-Invoice records are
  written.
- Cmd 01 (Return) on the summary screen goes back to the entry screen; no e-Invoice
  records are written.
- No e-Invoice is written until Cmd 07 (Confirm) has passed all validations.
Business Rules Covered: BR-017

## 9A. Embedded ERD (Business View)

(Full content of `SPM112-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| School Debit Note Header | SPMDNH | Debit note number | The debit note to be e-Invoiced; must be Complete |
| School Debit Note Detail | SPMDND | Debit note number + sequence | Debit note lines; source of invoice lines and amounts |
| e-Invoice Line Status | SPMIVD | Invoice number + sequence | Per-line outstanding/void amounts, item type, course code, year/month |
| e-Invoice Header | ARGHDR | Document type + document number | Created on Confirm; one per debit note (type '4') |
| e-Invoice Detail | ARGDTL | Document type + document number + sequence | Created on Confirm; one per debit note line |
| e-Invoice Customer Registration | ARGSBR | Customer number (+ sub-bu code) | Customer/sub-bu eligibility checks |
| Sub-BU Code Master | ARGSBU | Sub-bu code | Existence, active status and description of the sub-bu code |
| Customer Credit Terms | ARCRDT | Customer number | Credit term days for the invoice credit term |
| Customer Master | CUSINF | Customer number | Customer business name shown on the summary screen |
| Course Unit | SGMCCU | Course code | Course unit description in the item description |
| Student Master | SSTMSX | Student number | Student name in the item description |
| School Store Master | TBLSTR | School (store) number | School/store name shown on the summary screen |
| Menu User Profile | MENUPRF | Signed-in user profile | Internal user number for the auth check and audit stamp |
| System Options | OPTIONS | Option key (9333) | GST registration number stamped on invoices |
| Menu Control | MENUCTL | Control record key 1 | Control values loaded at start-up |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SCHOOL_STORE_MASTER ||--o{ SCHOOL_DEBIT_NOTE_HEADER : "issues"
    CUSTOMER_MASTER ||--o{ SCHOOL_DEBIT_NOTE_HEADER : "debtor on"
    SCHOOL_DEBIT_NOTE_HEADER ||--o{ SCHOOL_DEBIT_NOTE_DETAIL : "has lines"
    SCHOOL_DEBIT_NOTE_DETAIL ||--o| E_INVOICE_LINE_STATUS : "tracked by"
    SCHOOL_DEBIT_NOTE_HEADER ||--o| E_INVOICE_HEADER : "invoiced as"
    E_INVOICE_HEADER ||--o{ E_INVOICE_DETAIL : "contains"
    E_INVOICE_DETAIL }o--o| STUDENT_MASTER : "names"
    E_INVOICE_DETAIL }o--o| COURSE_UNIT : "describes"
    E_INVOICE_HEADER }o--|| E_INVOICE_CUSTOMER_REG : "registered for"
    E_INVOICE_CUSTOMER_REG }o--|| SUB_BU_MASTER : "sub-bu of"
    E_INVOICE_CUSTOMER_REG }o--|| CUSTOMER_MASTER : "for customer"
    CUSTOMER_MASTER ||--o| CREDIT_TERMS : "terms in"
    MENU_USER_PROFILE ||--o| E_INVOICE_HEADER : "records created by"
    SYSTEM_OPTIONS ||--o| E_INVOICE_HEADER : "stamps GST registration number"

    SCHOOL_DEBIT_NOTE_HEADER {
        number DebitNoteNumber
        string Status
        number CustomerNumber
        number SchoolNumber
        number BatchNumber
        date DebitNoteDate
        number StudentCount
        decimal TotalAmount
        decimal GSTAmount
        decimal GSTRate
    }
    SCHOOL_DEBIT_NOTE_DETAIL {
        number DebitNoteNumber
        number Sequence
        number StudentNumber
        decimal Amount
        decimal GST
        number InvoiceNumber
        number InvoiceSequence
    }
    E_INVOICE_LINE_STATUS {
        number InvoiceNumber
        number Sequence
        decimal OutstandingBalance
        decimal OutstandingGST
        decimal VoidAmount
        decimal VoidGST
        string ItemType
        string CourseCode
        string YearMonth
    }
    E_INVOICE_HEADER {
        string DocumentType
        number DocumentNumber
        number CustomerNumber
        date InvoiceDate
        string SubBUCode
        string Currency
        decimal GSTAmount
        decimal GrossAmount
        string AttentionTo
        string Description
        string CreditTerms
        string GSTApplied
        string GSTRegistrationNumber
        decimal GSTRate
        string RecordStatus
        number UpdatedBy
    }
    E_INVOICE_DETAIL {
        string DocumentType
        number DocumentNumber
        number Sequence
        decimal UnitPrice
        number Quantity
        decimal GST
        decimal ExtendedAmount
        string ItemDescription
    }
    E_INVOICE_CUSTOMER_REG {
        number CustomerNumber
        string SubBUCode
        string RegistrationStatus
    }
    SUB_BU_MASTER {
        string SubBUCode
        string SubBUDescription
        string Status
    }
    CREDIT_TERMS {
        number CustomerNumber
        number TermDays
    }
    CUSTOMER_MASTER {
        number CustomerNumber
        string CustomerBusinessName
    }
    COURSE_UNIT {
        string CourseCode
        string CourseUnitDescription
    }
    STUDENT_MASTER {
        number StudentNumber
        string StudentName
    }
    SCHOOL_STORE_MASTER {
        number SchoolNumber
        string SchoolName
    }
    MENU_USER_PROFILE {
        string UserProfile
        number InternalUserNumber
    }
    SYSTEM_OPTIONS {
        number OptionKey
        string OptionValue
    }
    MENU_CONTROL {
        string ControlKey
        string ControlValues
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 School Debit Note Header (SPMDNH)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number | Numeric | Key of the debit note being e-Invoiced |
| Status | Char 1 | Debit note status; must be 'C' (Complete) |
| Customer number | Numeric | Customer (debtor) number on the debit note |
| School number | Numeric | School (store) number; target of the SGM527 authorisation check |
| Batch number | Numeric | Batch number (shown on the summary screen) |
| Debit note date | Numeric (YYMMDD) | Debit note date; becomes the invoice date |
| Student count | Numeric | Number of students (shown on the summary screen) |
| Total amount | Decimal | Debit note total amount (with GST added for the gross) |
| GST amount | Decimal | Debit note GST amount |
| GST rate | Decimal | Debit note GST rate |

#### 9A.3.2 School Debit Note Detail (SPMDND)

| Field | Type | Business meaning |
|---|---|---|
| Debit note number | Numeric | Debit note the line belongs to (key part 1) |
| Sequence | Numeric | Line sequence (key part 2) |
| Student number | Numeric | Student on the line (feeds the item description) |
| Amount | Decimal | Line amount (unit price on the invoice line) |
| GST | Decimal | Line GST |
| Invoice number | Numeric | Key part 1 of the e-Invoice line status lookup |
| Invoice sequence | Numeric | Key part 2 of the e-Invoice line status lookup |

#### 9A.3.3 e-Invoice Line Status (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice number + sequence | Numeric | Key |
| Outstanding balance | Decimal | Outstanding balance on the line |
| Outstanding GST | Decimal | Outstanding GST on the line |
| Void amount | Decimal | Void amount on the line |
| Void GST | Decimal | Void GST on the line |
| Item type | Char 1 | 'C' = course, 'R' = registration fee |
| Course code | Char | Looks up the course unit description |
| Year/month | Char 6 | Year/month of the invoice line item |

#### 9A.3.4 e-Invoice Header (ARGHDR) -- written

| Field | Type | Business meaning |
|---|---|---|
| Document type + document number | Char/Numeric | '4' + debit note number (key; duplicate check) |
| Customer number | Numeric | From the debit note |
| Invoice date | Numeric (YYMMDD) | Debit note date |
| Source/organisation type | Char | '5' (fixed) |
| Source document + flag | Numeric/Char | Debit note number, flagged type 'D' |
| Sub-bu code | Char 5 | Validated sub-bu code |
| PO reference / PO date | Char/Numeric | Blank / zero |
| Related D/I number | Numeric | Zero |
| Currency | Char 3 | Fixed 'SGD' |
| Freight | Decimal | Fixed zero |
| GST amount | Decimal | Debit note GST |
| Gross amount with GST | Decimal | Debit note amount + GST |
| Attention To | Char 20 | Entered, mandatory |
| Document description | Char 17 | Fixed text "Your ref.:" |
| Credit terms | Char | Days + 'D' (e.g. 30D) or '00' |
| GST applied | Char 1 | Fixed 'Y' |
| GST registration number | Char 12 | From system option 9333 |
| GST rate | Decimal | From the debit note header |
| Record status | Char 1 | 'N' (new) |
| Updated by / date / time | Numeric | Internal user number, system date, system time |
| Approve / submit / acknowledge fields | Numeric | Left empty for downstream processing |

#### 9A.3.5 e-Invoice Detail (ARGDTL) -- written

| Field | Type | Business meaning |
|---|---|---|
| Document type + document number + sequence | Char/Numeric | '4' + debit note number + sequence (key) |
| Unit price | Decimal | Debit note line amount |
| Quantity | Numeric | Fixed 1 |
| GST | Decimal | Debit note line GST |
| Extended amount with GST | Decimal | Line amount + line GST |
| Item description | Char | "Student:<name> Course:<desc> Yr/Mth:<yrmth>" or "Student:<name> REG FEE Yr/Mth:<yrmth>" |

#### 9A.3.6 e-Invoice Customer Registration (ARGSBR)

| Field | Type | Business meaning |
|---|---|---|
| Customer number (+ sub-bu code) | Numeric/Char | Registration key |
| Registration status | Char 1 | 'A' = active |

#### 9A.3.7 Sub-BU Code Master (ARGSBU)

| Field | Type | Business meaning |
|---|---|---|
| Sub-bu code | Char 5 | Key |
| Sub-bu description | Char 40 | Shown on the summary screen |
| Status | Char 1 | Must be 'A' (active) |

#### 9A.3.8 Customer Credit Terms (ARCRDT)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Key |
| Term days | Numeric | Converted to alphabetic + 'D' on the invoice; zero/absent gives '00' |

#### 9A.3.9 Customer Master (CUSINF)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Key |
| Customer business name | Char 40 | Shown on the summary screen |

#### 9A.3.10 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| Course code | Char | Key |
| Course unit description | Char | Used in the item description |

#### 9A.3.11 Student Master (SSTMSX)

| Field | Type | Business meaning |
|---|---|---|
| Student number | Numeric | Key |
| Student name | Char 44 | Used in the item description |

#### 9A.3.12 School Store Master (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| School (store) number | Numeric | Key |
| School (store) name | Char 30 | Shown on the summary screen (screen label reads "Store") |

#### 9A.3.13 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| Signed-in user profile | Char | Key |
| Internal user number | Numeric | Zero if no record |

#### 9A.3.14 System Options (OPTIONS)

| Field | Type | Business meaning |
|---|---|---|
| Option key 9333 | Numeric | GST registration number option (key) |
| Option value | Char | First 12 characters become the GST registration number on invoices |

#### 9A.3.15 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control record key 1 | Char | Control record (key) |
| Control values | Mixed | Loaded at start-up; specific values used by this module are not individually traceable in the staged source |

### 9A.4 Relationship Descriptions

- **SCHOOL_STORE_MASTER -- SCHOOL_DEBIT_NOTE_HEADER:** each debit note is issued at a
  school/store; the school number drives the SGM527 authorisation check and the store
  name shown on the summary screen.
- **CUSTOMER_MASTER -- SCHOOL_DEBIT_NOTE_HEADER:** the debit note names the customer
  (debtor); the customer drives the registration checks and the credit terms.
- **SCHOOL_DEBIT_NOTE_HEADER -- SCHOOL_DEBIT_NOTE_DETAIL:** a debit note has one or
  more lines; each line produces one e-Invoice detail line on Confirm.
- **SCHOOL_DEBIT_NOTE_DETAIL -- E_INVOICE_LINE_STATUS:** each debit note line carries
  an invoice number and sequence that locate the line's e-Invoice status record,
  which holds the outstanding/void amounts used for the "fully paid" check and the
  item type, course code and year/month used for the item description.
- **SCHOOL_DEBIT_NOTE_HEADER -- E_INVOICE_HEADER:** on Confirm the debit note becomes
  an e-Invoice header (document type '4', document number = debit note number); the
  header duplicate check enforces one e-Invoice per debit note.
- **E_INVOICE_HEADER -- E_INVOICE_DETAIL:** one detail line per debit note line,
  sequenced, with fixed quantity 1 and extended amount = amount + GST.
- **E_INVOICE_DETAIL -- STUDENT_MASTER / COURSE_UNIT:** the item description names
  the student from the debit note line and the course unit from the line status
  course code (course items only).
- **E_INVOICE_HEADER -- E_INVOICE_CUSTOMER_REG -- SUB_BU_MASTER:** the e-Invoice
  header's sub-bu code and customer must both exist in the e-Invoice customer
  registration (customer registered, combination registered, at least one active
  registration), and the sub-bu code must exist and be active in the sub-bu master.
- **CUSTOMER_MASTER -- CREDIT_TERMS:** the customer's credit term days are converted
  to the invoice credit term (days + 'D'), or '00' when absent/zero.
- **MENU_USER_PROFILE -- E_INVOICE_HEADER:** the internal user number from the
  signed-in profile is written as the updated-by stamp on created headers.
- **SYSTEM_OPTIONS -- E_INVOICE_HEADER:** option 9333 supplies the GST registration
  number stamped on every created header (blank when the option is absent).

### 9A.5 Key Design Notes

- The module is read-only against all master and debit note files; the only writes
  are the e-Invoice header (one record) and e-Invoice detail (one record per debit
  note line) files.
- Entity names in the diagram are business terms; physical file and field names
  appear in the overview table and definitions only, per the Business View v2
  standard.
- The e-Invoice line status file (SPMIVD) is the join point between the debit note
  lines and the downstream e-Invoice process: it is the source of the outstanding
  balance ("fully paid" guard) and of the item description parts.
- The e-Invoice header record is created with status 'N' (new) and empty approve,
  submit and acknowledge fields; its lifecycle after creation is outside this module.
- A guarantee/warranty card overlay is defined in the program but is not used
  anywhere in the visible code (legacy definition).
- The System Options and Menu Control entities are configuration stores; the option
  9333 value (GST registration number) is the only option value with a traced effect
  in this module.

## 10. Validation Rules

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

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Debit note selection | Entry screen | Debit note number (typed or searched) |
| Debit note summary | Summary screen | Customer, school, amounts, batch, date |
| Sub-BU code + description | Summary screen | Business unit attribution of the invoice |
| Attention To | Summary screen | Addressee at the customer |
| e-Invoice header | ARGHDR | One invoice header per debit note (type '4', status 'N') |
| e-Invoice detail lines | ARGDTL | One line per debit note line with item description |
| GST registration number | System option 9333 | Stamped on every created header |
| Credit term | ARCRDT | Invoice credit term (days + 'D' or '00') |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM112FM | Display | read/write | SCRN1 entry, SCRN2 summary/confirm |
| MENUCTL | Disk (use controlled) | read (chain key 1) | Control values at start-up |
| MENUPRF | Disk | read (chain by user profile) | Internal user number |
| OPTIONS | Disk (use controlled) | read (chain 9333) | GST registration number |
| SPMDNH | Disk | read (chain) | Debit note header: existence, status, summary data |
| SPMDND | Disk | read (SETLL/READ) | Debit note lines: outstanding/void totals and detail build |
| SPMIVD | Disk | read (chain) | e-Invoice line status: outstanding/void amounts, item type, course code, year/month |
| ARGHDR | Disk | read (chain) + write | Duplicate check; e-Invoice header written on Confirm |
| ARGDTL | Disk | write | e-Invoice detail lines written on Confirm |
| ARGSBU | Disk | read (chain) | Sub-bu code master: existence, active status, description |
| ARGSBR | Disk | read (chain + SETLL/READ) | e-Invoice customer registration checks |
| ARCRDT | Disk | read (chain) | Customer credit terms for the invoice credit term |
| CUSINF | Disk | read (chain) | Customer business name |
| SGMCCU | Disk | read (chain) | Course unit description for the item description |
| SSTMSX | Disk | read (chain) | Student name for the item description |
| TBLSTR | Disk | read (chain) | School (store) name |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the debit note number (or uses Cmd 03 search, SPM868) on
   SCRN1; on SCRN2 the user enters the sub-bu code (or Cmd 03 search, ARG521) and the
   attention-to name; Cmd 05 opens the debit note detail view (SPM867).
2. **Reference data:** menu control record, system date (DATE10/DAT507), GST
   registration number (OPTIONS 9333), internal user number (MENUPRF).
3. **Validation:** debit note header (SPMDNH), outstanding/void totals (SPMDND +
   SPMIVD), duplicate check (ARGHDR), school authority (SGM527), sub-bu master
   (ARGSBU), customer registration (ARGSBR), credit terms (ARCRDT).
4. **Derivation:** summary data (CUSINF name, TBLSTR name, header amounts, date
   conversion); item descriptions (SSTMSX student name, SGMCCU course description,
   SPMIVD year/month).
5. **Output:** on Confirm, one ARGHDR record and one ARGDTL record per debit note
   line are written; the program returns to the entry screen.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

(green-screen title: 'SPM112-1', heading "e-Invoice for School")

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date (DD/MM/YYYY) and time (display only) |
| Debit Note | Editable 8-digit number; highlighted when an entry-screen error is shown |
| Error line | Validation messages (section 10) |
| Keys | Cmd 01 Return, Cmd 03 Debit Note Search |

### 14.2 SCRN2 -- Summary / Confirm screen

(green-screen title: 'SPM112-2', heading "e-Invoice for School")

| Field (business) | Behaviour |
|---|---|
| Debit Note # | Display |
| Batch # | Display (debit note batch number) |
| Customer # / customer name | Display (name from the customer master) |
| No. of students | Display (from the debit note header) |
| Debit Note Tot Amt. | Display (debit note amount + GST) |
| Debit Note O/S Amt. | Display (total outstanding amount with GST from the e-Invoice line status) |
| Debit Note Void Amt | Display (total void amount with GST from the e-Invoice line status) |
| School (Store) # / school (store) name | Display (name from the school master) |
| Date | Display (debit note date, DD/MM/YYYY) |
| Sub-BU Code | Editable (5 characters); highlighted when a summary-screen error is shown |
| Sub-BU Description | Display (from the sub-bu code master) |
| Attention To | Editable (20 characters); highlighted when its error is shown |
| Error line | Validation messages (section 10) |
| Keys | Cmd 01 Return, Cmd 03 SBU Code Search, Cmd 05 View Debit Note Details, Cmd 07 Confirm |

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | DATE10 | SPM112 | System date (DDMMYYYY) | Available (CTLSRC) |
| 2 | DAT507 | SPM112 | Date format conversion (debit note date display, YYMMDD build) | Available (CTLSRC) |
| 3 | SPM868 | SPM112 | Debit note search (Cmd 03 on entry screen, mode 'M') | Available (SCSRC) |
| 4 | SGM527 | SPM112 | User-to-school authorisation check for the debit note school | Available |
| 5 | ARG521 | SPM112 | Sub-bu code search by customer (Cmd 03 on summary screen) | Not found |
| 6 | SPM867 | SPM112 | View debit note details (Cmd 05 on summary screen, flag 'I') | Not found |
| 7 | GETALP | SPM112 | Credit term days to alphabetic string | Available (CTLSRC) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM112FM | SCRN1, SCRN2 | SPM112 |

## 17. Error Handling

- All validation failures raise one of the 13 numbered messages (section 10 of the
  wiki) on the error line and return the user to the current screen (entry or
  summary); no data is lost on re-entry.
- Nothing is written until Cmd 07 (Confirm) passes all validations; the e-Invoice
  header is written first, then the detail lines.
- There is no transactional guard around the duplicate check and the writes;
  concurrent sessions selecting the same debit note are "Unable to determine from
  source code."
- There is no in-module reversal: a created e-Invoice (status 'N') cannot be voided
  or deleted here.

## 18. Security

- No CLP wrapper and no program-level authorisation gate (no SGM580/GETUSR call)
  exist in the staged entry point; access is enforced by the calling menu and IBM i
  object authority.
- School scope: program SGM527 is called for the user's internal number against the
  debit note school; only 'Y' continues, otherwise error 12 is shown. This is the
  only business-level restriction in the module.
- Audit stamp: the internal user number (from the menu user profile; zero if no
  profile record) is written as the updated-by field of every created e-Invoice
  header, with the system date and time.
- The signed-in user profile is also the key for the internal user number lookup.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S638 Crt e-Invoice for Sch Debit Note] --> L2[Level 2: SPM112 main program]
    L2 --> L3a[DATE10 system date]
    L2 --> L3b[DAT507 date conversion]
    L2 --> L3c[SPM868 debit note search]
    L2 --> L3d[SPM867 view debit note details]
    L2 --> L3e[ARG521 sub-BU code search]
    L2 --> L3f[SGM527 school authorisation check]
    L2 --> L3g[GETALP credit term conversion]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S638 | 1 |
| 2 | SPM112 | 1 |
| 3 | DATE10, DAT507, SPM868, SPM867, ARG521, SGM527, GETALP | 7 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S638] --> P[SPM112 main program, no CLP]
    P --> B1[DATE10 system date]
    P --> B2[DAT507 date convert]
    P --> B3[SPM868 debit note search]
    P --> B4[SPM867 view debit note detail]
    P --> B5[ARG521 sub-BU code search]
    P --> B6[SGM527 school authority]
    P --> B7[GETALP alpha convert]
    P --> F1[SPM112FM display file]
    P --> F2[debit note files SPMDNH SPMDND SPMIVD]
    P --> F3[e-Invoice files ARGHDR ARGDTL ARGSBR ARGSBU]
    P --> F4[reference files ARCRDT CUSINF SGMCCU SSTMSX TBLSTR OPTIONS MENUPRF MENUCTL]
```

## 21. Logical Architecture

- **Presentation:** two 5250 display screens (SCRN1 entry; SCRN2 summary/confirm) in
  one display file.
- **Business logic:** single OPM fixed-format RPG program (SPM112) implementing
  start-up reference loading, debit note validation, school authorisation, sub-bu and
  registration validation, and the e-Invoice header/detail build.
- **Control/orchestration:** none in this module (no CLP); the menu calls the program
  directly.
- **Data:** read-only master and debit note data; the only writes are the e-Invoice
  header and detail files.
- **External:** search and view programs (SPM868, SPM867, ARG521) and the school
  authority check (SGM527) provide interactive lookups; date and conversion utilities
  (DATE10, DAT507, GETALP) provide support values.

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 487-line fixed-format OPM RPG with tag-based flow (START / SCR01 / SCR02 / END)
  and two subroutines (GETREC, GETREC loads the summary display data; INTDTL
  initialises the detail work fields).
- The debit note detail file is read twice: once for the outstanding/void totals
  (before the summary screen) and once for the e-Invoice detail build (on Confirm).
- The display file (128 lines) is small: two record formats with indicator-driven
  field highlighting (entry-screen error, summary-screen error for sub-bu code and
  attention-to).

### 23.2 Notable Patterns

- Two-stage debit note gate: header checks (exists, Complete) then financial checks
  (outstanding total from the per-line e-Invoice status file, duplicate e-Invoice
  header), mirroring the debit-note lifecycle in the e-Invoice family.
- One-invoice-per-debit-note enforced by a pre-write duplicate check on the e-Invoice
  header (document type '4' + debit note number).
- Search-command loops: Cmd 03 on both screens re-enters the command loop until a
  value is returned.
- Duplicate validation generations: the 23/12/2016 change inserted a second sub-bu
  active check (error 13) in front of the original check (error 07), leaving the
  older message defined but unreachable.
- Repeatable run: after a successful Confirm the program returns to the entry screen
  with the reference data (GST registration number, user number, date) retained.

### 23.3 Missing Documentation

- SPM867 (view debit note details) and ARG521 (sub-bu code search) are not staged
  -- interfaces documented from call sites only; internals "Unable to determine from
  source code."
- The business meaning of system option 9333 (GST registration number) is not
  documented in source.
- The specific menu control values consumed from the MENUCTL control record at
  start-up are not individually traceable in the staged source.
- The downstream lifecycle of e-Invoice header records (status changes, approve,
  submit, acknowledge) is handled by other modules.

### 23.4 Modification History (Commented-out / Removed Code)

| Location | Marker | What changed |
|---|---|---|
| Header comment | 10/12/2012 | Program created (Janice Tay), "School e-Invoice Creation" |
| Header comment | 231216 (TAYLH) | Change entry "Add reg fee" |
| RPG line 385 | 23126C*** | Commented-out (disabled) duplicate copy of the invoice line year/month value -- part of the 23/12/2016 restructuring that split the item description into course and registration-fee branches |
| RPG lines 229-233 | 23126C | Added (active) code: new sub-bu active check with error 13, inserted before the sub-bu description copy; shadows the original active check (error 07) below it |
| RPG lines 400-409 | 23126C | Added (active) code: registration-fee (item type 'R') item description branch, "Student:<name> REG FEE Yr/Mth:<yrmth>" |

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM112FM | Display file (staged) | Available (staged) |
| SPMDNH | School debit note header | Available (SCSRC, read-only use) |
| SPMDND | School debit note detail | Available (SCSRC, read-only use) |
| SPMIVD | e-Invoice line status | Available (SCSRC, read-only use) |
| ARGHDR | e-Invoice header (read + write) | Available (SCSRC) |
| ARGDTL | e-Invoice detail (write) | Available (SCSRC) |
| ARGSBR | e-Invoice customer registration | Available (SCSRC, read-only use) |
| ARGSBU | Sub-bu code master | Available (SCSRC, read-only use) |
| ARCRDT | Customer credit terms | Available (SCSRC, read-only use) |
| CUSINF | Customer master | Available (SCSRC, read-only use) |
| SGMCCU | Course unit | Available (SCSRC, read-only use) |
| SSTMSX | Student master | Available (SCSRC, read-only use) |
| TBLSTR | School (store) master | Available (SCSRC, read-only use) |
| MENUCTL | Menu control | Available (CTLSRC) |
| MENUPRF | Menu user profile | Not found (file definition not staged; behaviour from call site) |
| OPTIONS | System options (option 9333) | Available (SCSRC, read-only use) |

(Physical file definitions other than the display file are not staged in this folder;
availability marks reflect the program family and staged sources. File layouts are
documented only where fields are referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| DATE10 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| GETALP | Available (CTLSRC) |
| SGM527 | Available |
| SPM868 | Available (SCSRC) |
| SPM867 | Not found |
| ARG521 | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM112FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 2 staged files for this module (RPG, DSPF). No CLP is staged.
- 7 external program calls: 5 Available (DATE10, DAT507, GETALP, SGM527, SPM868) and
  2 Not found (SPM867, ARG521).
- 1 display file staged; 0 printer files.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM112.RPG | 487 | 01_SOURCE_FILE/SPM112_Crt_eInvoice_for_Sch_Debit_Note/SPM112.RPG |
| SPM112FM.DSPF | 128 | 01_SOURCE_FILE/SPM112_Crt_eInvoice_for_Sch_Debit_Note/SPM112FM.DSPF |

No CL program (CLP) is staged for this module. Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM112 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DATE10 | System date (DDMMYYYY) | CTLSRC (confirmed available) |
| DAT507 | Date format conversions (DMY/YMD) | CTLSRC (confirmed available) |
| SPM868 | Debit note search (Cmd 03 entry screen, mode 'M') | 01_SOURCE_FILE/SPM868_School_Debit_Note_Enquiry |
| SPM867 | View debit note details (Cmd 05, flag 'I') | Not found |
| ARG521 | Sub-bu code search by customer (Cmd 03 summary screen) | Not found |
| SGM527 | User-to-school authorisation check | Available (shared source) |
| GETALP | Credit term days to alphabetic | CTLSRC (confirmed available) |
