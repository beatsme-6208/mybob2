# SPM865 -- School Debit Note Creation
## Functional Specification and Logical Design Document
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S631 | Primary Program: SPM865 | Controller: SPM865CL

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | Section 5.2 |
| Figure 2 -- Component Dependency | diagrams/fig2_component_graph.jpg | to be rendered separately | Section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | Section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | Section 12.2 and Section 9A.2 |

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

Menu S631 "School Debit Note Creation" (controller SPM865CL, main program SPM865) lets a
school administration user create and print a debit note against a **corporate sponsor
batch**. The user enters, searches for, or rolls through sponsor batch numbers. On
acceptance, the module validates the batch, the user's school access (in the coded
class-not-found branch), and the batch's payer customer (existence, membership, active
status). It then builds a list of billable outstanding charge items for the batch's
students -- positive, active items that are not already captured on an existing debit
note. Two active scans run for each batch line: a class-based scan (class charge type
'C' under the batch line's class) and a non-class scan (other charge types under a
zero-class header), so both charge families are billed. After the user reviews the
summary (student count, total outstanding including GST) and the line-item list and
confirms, the module:

- creates the organization payer master and AR link records if the customer has not been
  set up as a payer before;
- allocates the next sequential debit note number and writes one debit note header and
  one debit note detail line per billable item;
- calls the debit note print program with the new number and shows "Debit note created
  and printed."

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM865CL.CLP | 31 | Controller: user profile retrieval, SGM580 auth, call to SPM865 |
| SPM865.RPG | 585 | Main program: screens, validation, list build, debit note creation, print call |
| SPM865FM.DSPF | 139 | Display file: SCRN1 entry, SCRN3/SCRN4 review + subfile, SCRN5 control |

### 1.2 Scope

In scope: everything the three staged files demonstrate, including both active billing
scans (class-based and non-class outstanding). Out of scope / not provable: the printed
debit note layout and any print-side processing (SPM869CL not staged) and the physical
file definitions (no DDS staged). Where not provable, this document states "Unable to
determine from source code."

## 2. Program Overview

### 2.1 SPM865CL (CLP, controller)

The controller is a minimal auth-and-call wrapper:

1. Declares variables: flag, counter (zeroed), minimum level (fixed at 1), user name
   (30), number (zeroed), command (1), store number (3), special level, user profile
   (10), program name (fixed 'SPM865'), user level, cancel code (2).
2. Retrieves the signed-in user profile.
3. Calls SGM580 with: 'SCH', user profile, minimum level 1, zeroed counter, user level
   (return), program name 'SPM865', cancel code (return), store number (return), special
   level (return).
4. If the cancel code is not 'OK', it jumps to its end label and ends without calling the
   main program.
5. Otherwise it calls SPM865 and ends.

### 2.2 SPM865 (RPG, main program)

- Created 25/05/2005 (Yamaha Req: Create Debit Note).
- Modification history in header: 22/05/15 "Create non-student payer#"; 07/01/20
  "Add non class O/S".
- Opens the display file (workstation), the menu control and menu user preference files,
  the type code table, the school user authority list, the AR customer file, the student
  master, the class master, the course unit, and the output files for payer, payer AR
  link, debit note header and debit note detail, with their lookup files, and the income
  header/detail lookup files and the sponsor batch file.
- On start-up it: registers the user in the menu user file (adds a record for
  first-time users); resolves the user's school from the school user authority list
  (record present - all-school standing; record absent - session default school); reads
  the menu control text; gets the current system date with century (DAT508) and converts
  it to year-month-day (DAT507); captures the time; initialises the review-line working
  fields; and displays the entry screen.
- Entry screen: return ends the program; the batch search key calls the sponsor batch
  enquiry program; rollup/rolldown step through sponsor batch numbers; the accept key
  runs validation and list building.
- Subroutines: INITS2 (initialise review-line working fields), LDSFLE (load the review
  subfile), CRTDNH (create debit note header), CRTDND (create debit note detail line),
  WRTPAX (create organization payer record and AR link).
- The error message table holds 19 messages; entries 11-19 (plus success message 14) are
  the active set, entries 01-10 are legacy and unreferenced by the current code.

### 2.3 SPM865FM (DSPF, display file)

- SCRN1 (entry): title "Create Debit Note", date/time display, red error message area,
  "Corporate Sponsor Batch#" input field, command hints "Cmd 02 = Srch Sponsor Batch",
  "Cmd 07 = Accept", "Cmd 01 = Return"; rollup/rolldown keys active.
- SCRN4 (subfile): one line per outstanding item - student number, student name, class
  number, charge type description, item year/month, outstanding amount, plus hidden
  working fields (net amount, GST, invoice date, invoice number, invoice sequence).
- SCRN3 (subfile control, overlay): batch number, customer number and customer display
  name; "No. of students" and "Total O/S Amount" summary; subfile is displayed only when
  at least one item was found; the "Cmd 08 = Confirm" key and text are active only when
  the total outstanding is greater than zero; Cmd 01 returns.
- SCRN5 (control screen, written before the review screen): "Cmd 01 = End" and
  "Roll Keys to Page" hints.
- The display file carries a print attribute; the printed debit note itself is produced
  by the external print program.

## 3. Functional Specification

### 3.1 Entry Screen

The entry screen shows the menu control title, the system date, the time, a red error
message line, and the Corporate Sponsor Batch number field. The user can:

- **Cmd 01 (Return):** end the module.
- **Cmd 02 (Srch Sponsor Batch):** open the corporate student batch enquiry program
  (with the monthly flag). The returned batch number replaces the field value; if the
  enquiry returns nothing, it stays open until a number is returned.
- **Roll keys:** rollup steps to the previous sponsor batch number; rolldown steps to the
  next one (when there is none, the value is unchanged).
- **Cmd 07 (Accept):** run the validation chain and build the outstanding list.

### 3.2 Validation Chain (on Accept)

In order:

1. Batch number must be entered (otherwise error 11).
2. Batch must exist in the sponsor batch file (otherwise error 12).
3. The class referenced by the batch is looked up in the class master. In the staged
   code, when the class is NOT found, the user's access to the session default school is
   checked (school access check); if not authorised, error 16 is shown. (Documented as
   coded; see Section 23.4.)
4. The payer customer number taken from the batch must exist in the customer master
   (error 17), must have a membership record (error 18), and the membership must be
   active (error 19).
5. The outstanding list is built (3.3).
6. If the total outstanding is not greater than zero, the payer's existing debit notes
   are scanned: a non-void note referencing the same batch stops the run with error 15;
   otherwise error 13 ("There is no O/S. Not allow to create debit note.").

All failures display the red error message and return to the entry screen.

### 3.3 Outstanding List Build (subroutine LDSFLE)

- Working totals and counts are initialised.
- The customer display name is resolved: the customer's business name when present,
  otherwise the customer's names formatted by the name-formatting utility.
- For each sponsor batch record (student/class line) of the batch:
  - the student number and class number are taken from the batch record;
  - the student name is resolved from the student master (formatted name; blank when the
    student is not found);
  - the class name is resolved: the class master lookup uses the user's school (when the
    user holds all-school standing, the session default school is used), then the course
    unit name is taken from the course unit;
  - two active scans of the income files then run for the batch line:
  - **Class-based scan (lines 340-389, active):** the income headers are scanned for
    the student keyed by student number, income type '1', and the batch line's class.
    For each header, a detail is a candidate when it has a positive balance, active
    status, and the class charge type ('C'). Candidates already present on an existing
    debit note (matched by invoice number and sequence) are skipped. The first accepted
    item fixes the debit note currency (code and rate); a later item with a different
    currency code or rate is skipped (as coded).
  - **Non-class scan (lines 391-443, active, added by the 07/01/20 "Add non class O/S"
    change):** the income headers are scanned for the student keyed by student number
    and income type '1'; headers with a non-zero class number are skipped (zero-class
    gate). For each remaining header, a detail is a candidate when it has a positive
    balance, active status, and a non-class charge type (not 'C'). The same
    already-billed exclusion applies. The currency is captured from the first item, but a
    currency mismatch does not skip the item; the charge type description is taken from
    the type code table (group 'SPGTYP').
  - for each accepted candidate from either scan: the charged amount is the balance
    plus its GST component; the running totals (amount, GST, student count of distinct
    students) are updated; the line is written to the review subfile (student, name,
    class/type description, item year/month, amount) and the "outstanding greater than
    zero" condition is set.
- After all batch records, the subfile start position is set and the totals are ready
  for the review screen.

### 3.4 Review Screen

The review screen (control + subfile) shows:

- Batch number, customer number, customer display name.
- "No. of students" and "Total O/S Amount" (GST-inclusive).
- The scrollable subfile of outstanding line items (12 visible lines).
- Cmd 01 returns to the entry screen; Cmd 08 (Confirm) is effective only when the
  "outstanding greater than zero" condition is on, otherwise the screen returns to entry.

### 3.5 Debit Note Creation and Printing (on Confirm)

1. **Payer setup:** the customer's payer link is looked up; when absent, a new
   organization payer record is written (next sequential payer number; customer names;
   customer phone; brand blank; creation and update date-time-user stamps) and the
   matching AR link record is written (payer number, customer number, customer business
   name, membership number, stamps).
2. **Header:** the next debit note number is allocated (highest existing number plus
   one, or 1 when no header exists). One header record is written carrying the number,
   customer, batch, school, captured currency and rate, distinct student count, total
   net amount, total GST, status 'C' (Created), zero print count, and creation date,
   time and user.
3. **Details:** for every reviewed line with a non-zero amount, one detail record is
   written: sequential line number, student, class/charge reference, original invoice
   date, status 'C', original invoice number and sequence, net amount, GST amount.
4. **Print:** the debit note print program is called with the new debit note number; the
   success message "Debit note created and printed." is displayed and the entry screen
   is redisplayed.

## 4. Logical Application Structure

```
Menu S631 "School Debit Note Creation"
|
+-- SPM865CL (controller)
    |  - RTVUSRPRF (signed-in user)
    |  - SGM580 ('SCH', level 1, 'SPM865'); cancel code must be OK
    |
    +-- SPM865 (main program)
         |  screens: SCRN1 entry -> SCRN3/SCRN4 review -> (print) -> SCRN1
         |  subroutines: INITS2, LDSFLE, CRTDNH, CRTDND, WRTPAX
         |  calls: SPM864 (search), SGM527 (school access),
         |         DAT508, DAT507 (dates), ARR004 (name format),
         |         SPM869CL (print)
         |  files: SPM865FM (display); SPMSPR (batch); ARCUST, MKTCIDL1 (payer
         |         checks); SPMIVHL1/SPMIVD (outstanding source); SPMCLS family
         |         (names); SPMDNH/SPMDND (output); SPMPAY/SPMPAX (output);
         |         SCHUALL1, MENUPRF, TBLFLD, MENUCTL (session support)
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The controller authenticates the school user (group 'SCH', level 1, program 'SPM865')
and, when authorised, runs the main program. The main program registers the menu user,
resolves the user's school, and shows the entry screen. The user identifies a sponsor
batch by typing, searching (Cmd 02), or rolling (roll keys). On Cmd 07 the module
validates the batch, performs the school access check in the coded class-not-found
branch, validates the payer customer (exists, membership exists, membership active), and
builds the outstanding list. If nothing is billable, the module checks for a duplicate
debit note on the batch (error 15) and otherwise stops with "no O/S" (error 13). When
items are found, the review screen shows the summary and line items; the confirm key is
only effective while the total is positive. On confirmation the module creates the payer
records when missing, allocates a debit note number, writes the header and detail
records, calls the print program, and shows the success message before returning to the
entry screen for the next batch. Cmd 01 at any point leaves the module without writing
anything.

### 5.2 Process Flow Diagram

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Start: controller SPM865CL] --> B[Retrieve signed-in user profile]
    B --> C[School user authority check via SGM580]
    C --> D{Authorised}
    D -->|No| E[Controller ends - module not run]
    D -->|Yes| F[Run main program SPM865]
    F --> G[Register menu user and resolve user school]
    G --> H[Entry screen: sponsor batch number]
    H --> I{Command key}
    I -->|Cmd01 Return| J[End]
    I -->|Roll keys| K[Browse previous / next sponsor batch] --> H
    I -->|Cmd02 Search| L[Sponsor batch search] --> H
    I -->|Cmd07 Accept| M{Batch number entered}
    M -->|No| N[Error: Batch # must be entered] --> H
    M -->|Yes| O{Batch exists}
    O -->|No| P[Error: Batch # is not valid] --> H
    O -->|Yes| Q{Class of batch found in class master}
    Q -->|No| R[School access check via SGM527]
    R --> S{School authorised}
    S -->|No| T[Error: not authorised for this batch] --> H
    S -->|Yes| U{Payer customer valid}
    Q -->|Yes| U
    U -->|No| V[Error: customer / membership not valid] --> H
    U -->|Yes| W[Build outstanding line items per student]
    W --> X{Total outstanding greater than 0}
    X -->|No| Y{Non-void debit note already exists for this batch}
    Y -->|Yes| Z[Error: Debit Note already created for this batch] --> H
    Y -->|No| AA[Error: There is no O/S] --> H
    X -->|Yes| AB[Review screen: summary plus line items]
    AB --> AC{Cmd08 Confirm}
    AC -->|Cmd01 or no O/S| H
    AC -->|Yes| AD{Payer link record exists}
    AD -->|No| AE[Create organization payer and AR link]
    AD -->|Yes| AF[Allocate debit note number and write header and details]
    AE --> AF
    AF --> AG[Print debit note via SPM869CL]
    AG --> AH[Message: Debit note created and printed] --> H
```

## 6. Decision Logic

| # | Decision | Yes path | No path |
|---|---|---|---|
| D-01 | SGM580 cancel code equals 'OK' (controller) | Call SPM865 | End controller |
| D-02 | User has a menu user record | Count existing user | Add menu user record |
| D-03 | User has a school user authority record | User school = all-school (zero) | User school = session default school |
| D-04 | Batch number entered | Continue validation | Error 11 |
| D-05 | Batch exists | Continue | Error 12 |
| D-06 | Class of batch found in class master | Continue to customer validation | School access check (SGM527); if not authorised, error 16 |
| D-07 | User authorised for session default school (when D-06 failed) | Continue to customer validation | Error 16 |
| D-08 | Payer customer exists | Continue | Error 17 |
| D-09 | Payer membership record exists | Continue | Error 18 |
| D-10 | Membership status 'A' | Build outstanding list | Error 19 |
| D-11 | Total outstanding greater than zero | Show review screen | Duplicate-batch check then error 13 |
| D-12 | Non-void debit note exists for the same batch (in D-11 No path) | Error 15 | Error 13 |
| D-13 | Confirm key pressed and outstanding greater than zero | Create records | Return to entry screen |
| D-14 | Customer has a payer link record | Skip payer creation | Create payer master and AR link |
| D-15 | (class scan, per detail) Balance greater than zero, status active, type is the class type 'C' | Candidate | Skip detail |
| D-16 | (class scan, per candidate) Currency code and rate equal the first accepted item | Candidate | Skip item |
| D-17 | (non-class scan, per header) Income header class number is zero | Scan its details | Skip header |
| D-18 | (non-class scan, per detail) Balance greater than zero, status active, type not the class type 'C' | Candidate | Skip detail |
| D-19 | (per candidate, both scans) Already on an existing debit note | Skip candidate | Add to list |

## 7. State Transitions

| State / Record | Transition | Trigger |
|---|---|---|
| Session | Authenticated to entry screen | SGM580 returns OK |
| Entry screen | Validating | Cmd 07 with a valid batch and payer |
| Validating | Review screen | Billable outstanding found |
| Validating | Entry screen (with error) | Any validation failure; no O/S; duplicate DN |
| Review screen | Creating debit note | Cmd 08 confirm (O/S greater than zero) |
| Review screen | Entry screen | Cmd 01, or confirm not effective |
| Creating | Payer master | No existing payer link for the customer (created once) |
| Creating | Debit note header status 'C' (Created) | Confirmation |
| Creating | Debit note detail status 'C' (Created) | Confirmation |
| Creating | Printed (print program called) | Records written |
| Debit note header | Status 'V' (void) recognised as voided | External module (not in this source) |

## 8. Business Rules

(Full list from `SPM865-Business-Rules-Wiki.md`.)

### BR-001: School User Authentication Required
Before any module processing, the controller checks the signed-in user against the
school user authority check using the 'SCH' group at minimum access level 1 for program
name 'SPM865'. If the check does not return 'OK', the controller ends immediately and the
module never runs.
Source: SPM865CL.CLP lines 20-23 (RTVUSRPRF; CALL SGM580 PARM 'SCH', &MINLVL=1,
&PRGNM='SPM865'; IF &CANCOD *NE 'OK' THEN GOTO END).

### BR-002: First-Time Users Are Registered In The Menu User File
On start-up the program looks the user up in the menu user preference file. If the user
has no record, a new record is added (with the "used" flag set); if a record exists, the
user is counted normally.
Source: SPM865.RPG lines 87-89 (CHAIN MENUPRF by user; not found - ADDMENUSR; found - ADD0).

### BR-003: The User's School Is Resolved From The School User Authority Record
The program looks the user up in the school user authority list. When the user HAS a
school user record, the user's school number is set to zero (indicating all-school
standing); when the user has NO record, the user's school number is set to the session
default school returned by the authorisation step. The resolved school is later used for
class name lookup.
Source: SPM865.RPG lines 91-93 (CHAIN SCHUALL1; not found - WTRNUM = STRNUM; found -
WTRNUM = 0) and lines 333-335 (if user school is zero, the session default school is used
for the class lookup).

### BR-004: A Sponsor Batch Number Must Be Entered
On accepting the batch, if no batch number has been entered, the module stops with the
message "Batch # must be entered."
Source: SPM865.RPG lines 169-173 (batch equals zero - error message 11).

### BR-005: The Sponsor Batch Must Exist
The entered batch number must exist in the sponsor batch file. If it cannot be found, the
module stops with "Batch # is not valid."
Source: SPM865.RPG lines 174-179 (CHAIN SPMSPR; not found - error message 12).

### BR-006: School Access Is Checked When The Batch's Class Cannot Be Resolved
When the class referenced by the sponsor batch cannot be found in the class master, the
program runs the school access authority check (program SGM527) for the user against the
session default school. If the user is not authorised, the module stops with "You are not
authorised to create D/N for this batch#." Note that in the staged source this check is
coded in the "class not found" branch only; the behaviour is documented exactly as coded
(see Section 23.4).
Source: SPM865.RPG lines 181-195 (CHAIN SGMCLS by the batch's class; not found branch -
CALL SGM527 with user and session default school; result not 'Y' - error message 16).

### BR-007: The Payer Customer Must Exist
The payer customer number is taken from the sponsor batch. The customer must exist in the
AR customer file; otherwise the module stops with "Customer does not exist."
Source: SPM865.RPG lines 199-204 (customer number copied from the batch; CHAIN ARCUST;
not found - error message 17).

### BR-008: The Payer Must Have A Membership Record
The payer customer must also exist in the membership file; otherwise the module stops
with "Customer not found in membership file."
Source: SPM865.RPG lines 205-209 (CHAIN MKTCIDL1; not found - error message 18).

### BR-009: The Membership Must Be Active
If the membership record is not in status 'A' (active), the module stops with
"Membership not in 'Active' status."
Source: SPM865.RPG lines 210-215 (membership status not 'A' - error message 19).

### BR-010: Only Un-Billed, Active, Positive Outstanding Items Are Billable (Class And
Non-Class Scans Both Run)
For each student/class line in the sponsor batch, the program runs two active scans of
the income header and detail files. In both scans a line item is billable only when the
detail balance is greater than zero, the detail status is 'A' (active), and the item is
not already on an existing debit note (see BR-011). The amount charged is the detail
balance plus its GST component. The two scans cover the two charge families:
- **Class-based scan (active, lines 340-389):** the income headers are scanned for the
  student keyed by student number, income type '1', and the batch line's class. A
  detail qualifies when its type IS the class type 'C'. The first accepted item fixes
  the debit note currency (code and rate); a later item with a different currency code
  or rate is skipped (as coded).
- **Non-class scan (active, lines 391-443, added by the 07/01/20 "Add non class O/S"
  change):** the income headers are scanned for the student keyed by student number and
  income type '1'; headers with a non-zero class number are skipped (zero-class gate).
  A detail qualifies when its type is NOT the class type 'C'. The currency is captured
  from the first item, but a currency mismatch does not skip the item.
Source: SPM865.RPG lines 340-389 (SETLL/READ SPMIVHL1 by the class key; detail filter
SIDBAL > 0, SIDSTS 'A', SIDTYP = 'C' at lines 346-348; currency gate at lines 352-361;
amount build at lines 362-369) and lines 391-443 (SETLL/READ SPMIVHL1 by the non-class
key; SCLNUM zero gate at lines 394-397; detail filter SIDBAL > 0, SIDSTS 'A', SIDTYP
not 'C' at lines 402-404; amount build at lines 415-422). Column 7 of every line in
both loops is blank; the '|'/'--' characters in columns 4-6 are change/continuation
markers, not comments (byte-verified; see Section 23.4).

### BR-011: Items Already In An Existing Debit Note Are Excluded
Each candidate line item (identified by its invoice number and sequence) is checked
against the existing debit note detail records. If the item already appears on a debit
note, it is skipped and not billed again.
Source: SPM865.RPG lines 349-351 (class-based scan) and lines 405-407 (non-class scan)
(CHAIN SPMDNDL1 by invoice number/sequence; found - skip to next item).

### BR-012: No Debit Note When There Is Nothing To Bill
If the outstanding list built for the batch has a total of zero or less, the module stops
with "There is no O/S. Not allow to create debit note." (after first checking for a
duplicate debit note, see BR-013).
Source: SPM865.RPG lines 222-235 (total O/S not greater than zero - scan for duplicate
DN, then error message 13).

### BR-013: One Debit Note Per Batch
When no outstanding remains, the program scans the debit note header records of the payer
customer. If a debit note that is not voided and that references the same batch number is
found, the module stops with "Debit Note already created for this batch. Pls check." In
the staged source this duplicate check is performed in the "no outstanding" path only.
Source: SPM865.RPG lines 223-231 (SETLL/READ SPMDNHL1 by customer; header status not 'V'
and header batch equals the selected batch - error message 15).

### BR-014: Debit Note Numbers Are Allocated Sequentially
The new debit note number is the highest existing debit note number plus one (or 1 when
no header record exists yet).
Source: SPM865.RPG lines 472-478 (SETGT/READP SPMDNH to the top; end of file - last
number + 1; otherwise 1).

### BR-015: The Debit Note Header Carries Totals, Currency And Creation Audit
The header record stores the allocated debit note number, the payer customer, the sponsor
batch, the school, the currency code and exchange rate captured from the first income
header encountered, the number of distinct students, the total outstanding amount (net),
the total GST, status 'C' (Created), a print count of zero, and the creation date, time
and user.
Source: SPM865.RPG subroutine CRTDNH, lines 471-495 (field assignments before
WRITERSPMDNH).

### BR-016: One Detail Line Per Reviewed Outstanding Item
Each reviewed line item becomes one debit note detail record with a sequential line
number, the student, the class/charge reference, the original invoice date, detail status
'C' (Created), the original invoice number and sequence (kept for traceability), the net
amount, and the GST amount.
Source: SPM865.RPG subroutine CRTDND, lines 455-467 (sequential line number; field
assignments; WRITERSPMDND).

### BR-017: The Organization Payer Is Created Automatically On First Billing
Before the debit note is created, the program checks whether the payer customer already
has a payer link record. If not, a new organization payer master record is written (next
sequential payer number, the customer's first/last/maiden name, the customer's phone
number, brand blank, and created/updated date-time-user stamps) together with its AR link
record (linking the payer number to the customer number, customer name and membership
number).
Source: SPM865.RPG lines 250-251 (CHAIN SPMPAXL1; not found - EXSR WRTPAX) and subroutine
WRTPAX, lines 520-564.

### BR-018: The Payer Display Name Uses The Business Name When Available
On the review screen, if the customer has a business name it is shown as the customer
name; otherwise the customer's given name, family name and maiden name are formatted into
a display name by the name-formatting utility.
Source: SPM865.RPG lines 288-301 (business name not blank - use it; otherwise CALL
ARR004 with first/last/maiden name).

### BR-019: The Debit Note Is Printed Automatically After Creation
After the header and detail records are written, the program calls the debit note print
program with the new debit note number, then displays the success message "Debit note
created and printed." and returns to the entry screen.
Source: SPM865.RPG lines 263-269 (print flag on - CALL SPM869CL with the new debit note
number; error message 14 shown).

### BR-020: Confirm Is Only Effective When There Is An Amount To Bill
On the review screen the confirm key is accepted only when the "outstanding greater than
zero" condition is on; otherwise the screen returns to the entry screen.
Source: SPM865.RPG line 246 (continue only when the confirm key is pressed or the
outstanding-greater-than-zero flag is on; the flag is set at lines 377/430 only when a
billable item is found) and SPM865FM.DSPF lines 79-88 (the confirm key and the confirm
text are active only under that flag).

### BR-021: Rollup/Rolldown Browses Sponsor Batch Numbers
On the entry screen, the rollup and rolldown keys step through the sponsor batch numbers
in sequence (previous and next batch), displaying each batch number for review.
Source: SPM865.RPG lines 141-165 (key 88/89 handlers: SETLL/READ and SETGT/READP over the
sponsor batch file by batch number) and SPM865FM.DSPF lines 9-10 (ROLLUP(88) ROLLDOWN(89)).

### BR-022: Sponsor Batch Search Is Available From The Entry Screen
The batch search key opens the corporate student batch enquiry program to locate a batch
number; the returned batch number is placed in the entry field (the search is repeated
until a non-zero number is returned).
Source: SPM865.RPG lines 130-138 (Cmd02 - CALL SPM864 with the batch number and flag 'M'
"For Mtd"; loop while the returned number is zero) and SPM865FM.DSPF line 32
("Cmd 02 = Srch Sponsor Batch").

### BR-023: The Session Date Is The Current System Date With Century
On start-up the program retrieves the current system date with the century and converts
it from day-month-year to year-month-day format; this session date is shown on the
screens and stamped on the debit note header.
Source: SPM865.RPG lines 100-109 (CALL DAT508 for the 8-digit date; CALL DAT507 to
convert DMY to YMD).

### BR-024: Outstanding Charge Types Are Labelled From The Type Code Table
For each non-class outstanding item, the detail type code is looked up in the type code
table under group 'SPGTYP'; the returned description is shown as the "class/type" column
on the review screen.
Source: SPM865.RPG lines 78-81 (type code key built with group 'SPGTYP'), lines 408-410
(detail type moved into the key; CHAIN TBLFLD; description taken).

## 9. User Stories

(Full list from `SPM865-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
**As a** school administration user, **I want** the module to verify that I am an
authorised school user before it runs, **so that** only users with the right to create
school debit notes can use it.
**Acceptance criteria**
- The controller retrieves my signed-in user profile.
- The controller calls the school user authority check with group 'SCH', minimum level 1
  and program name 'SPM865'.
- If the check does not return 'OK', the controller ends and the module screen never
  appears.
- If authorised, the module runs.
- The menu user file is updated: a first-time user gets a new record; an existing user
  is counted.

### US-002 | Browse sponsor batch numbers with the roll keys
**As a** school administration user, **I want** to roll through sponsor batch numbers
with the rollup and rolldown keys, **so that** I can move to the previous or next batch
without typing the number.
**Acceptance criteria**
- Pressing the roll keys steps the batch number field to the previous (rollup) or next
  (rolldown) sponsor batch number in sequence.
- If there is no previous or next batch, the current batch number is left unchanged.
- The display returns to the entry screen for further action.

### US-003 | Find a sponsor batch using the batch search
**As a** school administration user, **I want** to open the sponsor batch search from
the entry screen, **so that** I can locate a batch number I do not have memorised.
**Acceptance criteria**
- Pressing the batch search key opens the corporate student batch enquiry program with
  the "monthly" flag set.
- The batch number returned by the search is placed in the entry field.
- If the search returns no number, the search stays open for another attempt.

### US-004 | Return to the menu without creating anything
**As a** school administration user, **I want** to press Return on the entry or review
screen, **so that** I can leave the module without any data being changed.
**Acceptance criteria**
- Pressing the return key on the entry screen ends the module.
- Pressing the return key on the review screen goes back to the entry screen.
- No debit note, payer or other record is written and nothing is printed.

### US-005 | Get clear validation feedback on the batch
**As a** school administration user, **I want** a clear on-screen message when the batch
I entered is not usable, **so that** I can correct it before the module tries to bill
anything.
**Acceptance criteria**
- If no batch number is entered, the message "Batch # must be entered." is shown.
- If the batch number does not exist in the sponsor batch file, "Batch # is not valid."
  is shown.
- When the class referenced by the batch cannot be resolved, my access to the session
  default school is checked; if I am not authorised, "You are not authorised to create
  D/N for this batch#." is shown.
- In every case the entry screen is redisplayed with the message in the red error area.

### US-006 | Get clear validation feedback on the payer customer
**As a** school administration user, **I want** a clear on-screen message when the
batch's payer customer is not valid, **so that** I never create a debit note for a bad
payer.
**Acceptance criteria**
- The payer customer is taken from the sponsor batch (I cannot type a different one).
- If the customer does not exist in the customer master: "Customer does not exist."
- If the customer has no membership record: "Customer not found in membership file."
- If the membership is not active: "Membership not in 'Active' status."
- Only when all three checks pass does the module proceed to build the outstanding list.

### US-007 | See the outstanding summary before confirming
**As a** school administration user, **I want** to see the number of students and the
total outstanding amount (including GST) for the batch, **so that** I can
sanity-check the billing total before it becomes a debit note.
**Acceptance criteria**
- The review screen shows the batch number, the customer number and the customer display
  name (business name, or the formatted personal name when there is no business name).
- The review screen shows "No. of students" and "Total O/S Amount".
- The totals cover only the billable items (see US-008 rules).

### US-008 | See the outstanding line items in detail
**As a** school administration user, **I want** a scrollable list of the individual
outstanding items that will be billed, **so that** I can verify exactly what is being
charged.
**Acceptance criteria**
- Each line shows: student number, student name, class number, charge type description,
  item year/month, and the outstanding amount.
- Only items that are (a) positive balance, (b) active status, and (c) not already on
  an existing debit note appear in the list. Both class-based items (class charge type
  'C' under the batch line's class) and non-class items (other charge types under a
  zero-class header) are listed.
- For class-based items the class/type column shows the class name; for non-class items
  it shows the charge type description from the type code table (group 'SPGTYP').
- The list is paginated (12 visible lines) and can be scrolled with the roll keys.

### US-009 | Be blocked from confirming when there is nothing to bill
**As a** school administration user, **I want** the module to stop me from creating an
empty debit note, **so that** no useless or duplicate billing documents are produced.
**Acceptance criteria**
- If the total outstanding is zero or less, the module first checks whether a non-void
  debit note already exists for this batch.
- If such a debit note exists: "Debit Note already created for this batch. Pls check."
- If none exists: "There is no O/S. Not allow to create debit note."
- On the review screen, the confirm key is only effective when the total outstanding is
  greater than zero; otherwise the screen returns to entry.

### US-010 | Have the organization payer record created automatically
**As a** school administration user, **I want** the payer setup to happen automatically
when I bill a customer for the first time, **so that** I do not have to maintain payer
records separately.
**Acceptance criteria**
- Before writing the debit note, the module checks whether the customer already has a
  payer link record.
- If not, a new organization payer master record is created with the next sequential
  payer number, the customer's names, the customer's phone number, and creation and
  update date-time-user stamps.
- A matching AR link record is created connecting the payer number to the customer
  number, the customer name, and the membership number.
- If the payer link already exists, no new payer records are created.

### US-011 | Have the debit note header and detail records created
**As a** school administration user, **I want** the confirmed list to become a proper
debit note with a header and one line per item, **so that** the finance records are
complete and traceable.
**Acceptance criteria**
- The debit note number is the next number in sequence (highest existing plus one, or 1
  when none exists).
- The header stores: number, customer, batch, school, currency code and rate, student
  count, total net amount, total GST, status "Created", zero print count, and the
  creation date, time and user.
- Each detail line stores: sequential line number, student, class/charge reference,
  original invoice date, status "Created", original invoice number and sequence, net
  amount, and GST.

### US-012 | Have the debit note printed automatically
**As a** school administration user, **I want** the newly created debit note to be
printed right away, **so that** I can issue it to the payer without a separate print
step.
**Acceptance criteria**
- After the records are written, the debit note print program is called with the new
  debit note number.
- The screen then shows "Debit note created and printed."
- The entry screen is redisplayed for the next batch.
- The printed layout itself is "Unable to determine from source code" (print program not
  staged).

### US-013 | Be protected against creating a second debit note for the same batch
**As a** school administration user, **I want** the module to stop me if a debit note
already exists for the batch, **so that** a batch is never billed twice through this
module.
**Acceptance criteria**
- When there is no outstanding left for the batch, the module scans the payer's existing
  debit notes.
- A non-void debit note referencing the same batch stops the run with "Debit Note
  already created for this batch. Pls check."
- Items already captured on an existing debit note are also excluded from the new list,
  so they cannot be billed twice line-by-line.
- Note: as the code is written, the batch-level duplicate check runs only on the
  no-outstanding path; see Known Gaps.

## 9A. Embedded ERD (Business View)

(Full content of `SPM865-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Corporate Sponsor Batch | SPMSPR | Batch number | Input: batch to bill; supplies payer customer, students, classes |
| Debit Note Header | SPMDNH (lookup SPMDNHL1) | Debit note number | Output: one header per debit note; source of duplicate-batch check |
| Debit Note Detail | SPMDND (lookup SPMDNDL1) | Debit note number + line sequence | Output: one line per billed item; source of already-billed check |
| Organization Payer | SPMPAY | Payer number | Output: payer master created on first billing |
| Payer AR Link | SPMPAX (lookup SPMPAXL1) | Payer number | Output: links payer to customer and membership |
| Customer | ARCUST | Customer number | Payer master data (names, business name, phone) |
| Membership | MKTCIDL1 | Customer number | Payer membership record and active status |
| Income Header | SPMIVHL1 | Student number + income type | Source: outstanding headers scanned per student |
| Income Detail | SPMIVD | Invoice number + detail sequence | Source: outstanding amounts, GST, invoice references |
| Student Master | SSTEST | Student number | Student name lookup |
| Class Master | SGMCLS | Class number + school | Batch class validation; class name |
| Course Unit | SGMCCU | Course unit code | Class/course unit display name |
| School User Authority | SCHUALL1 | User + flag | User's school resolution (all-school or default) |
| Menu User | MENUPRF | User | First-use user registration |
| Type Code | TBLFLD | Group code + type code | Charge type description (group 'SPGTYP') |
| Menu Control | MENUCTL | Control key | Screen centre/title control text |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SPONSOR_BATCH ||--o| DEBIT_NOTE_HEADER : "billed as"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "contains"
    SPONSOR_BATCH }o--|| CUSTOMER : "names its payer"
    DEBIT_NOTE_HEADER }o--|| CUSTOMER : "invoiced to"
    CUSTOMER ||--o| ORGANIZATION_PAYER : "set up as"
    CUSTOMER ||--o| PAYER_AR_LINK : "linked by"
    PAYER_AR_LINK ||--|| ORGANIZATION_PAYER : "points to"
    PAYER_AR_LINK }o--o| MEMBERSHIP : "references"
    SPONSOR_BATCH }o--|| STUDENT_MASTER : "lists"
    SPONSOR_BATCH }o--|| CLASS_MASTER : "lists"
    CLASS_MASTER }o--|| COURSE_UNIT : "delivers"
    INCOME_HEADER ||--o{ INCOME_DETAIL : "has lines"
    INCOME_DETAIL ||--o| DEBIT_NOTE_DETAIL : "billed into"
    INCOME_DETAIL }o--o| TYPE_CODE : "typed by"

    SPONSOR_BATCH {
        numeric BatchNumber
        numeric CustomerNumber
        numeric StudentNumber
        numeric ClassNumber
    }
    DEBIT_NOTE_HEADER {
        numeric DebitNoteNumber
        numeric CustomerNumber
        numeric BatchNumber
        string SchoolNumber
        string CurrencyCode
        numeric ExchangeRate
        numeric StudentCount
        numeric TotalNetAmount
        numeric TotalGST
        string Status
        numeric PrintCount
        date CreationDate
        string CreationTime
        string CreateUser
    }
    DEBIT_NOTE_DETAIL {
        numeric DebitNoteNumber
        numeric LineSequence
        numeric StudentNumber
        numeric ClassNumber
        date InvoiceDate
        string DetailStatus
        numeric InvoiceNumber
        numeric InvoiceSequence
        numeric NetAmount
        numeric GSTAmount
    }
    ORGANIZATION_PAYER {
        numeric PayerNumber
        string FirstName
        string LastName
        string MaidenName
        string PhoneNumber
        string Brand
        string CreatedBy
        date CreatedDate
        string UpdatedBy
        date UpdatedDate
    }
    PAYER_AR_LINK {
        numeric PayerNumber
        numeric CustomerNumber
        string CustomerName
        numeric MembershipNumber
    }
    CUSTOMER {
        numeric CustomerNumber
        string BusinessName
        string FirstName
        string LastName
        string MaidenName
        string PhoneNumber
    }
    MEMBERSHIP {
        numeric CustomerNumber
        numeric MembershipNumber
        string MembershipStatus
    }
    INCOME_HEADER {
        numeric StudentNumber
        string IncomeType
        numeric ClassNumber
        numeric InvoiceNumber
        string CurrencyCode
        numeric ExchangeRate
    }
    INCOME_DETAIL {
        numeric InvoiceNumber
        numeric DetailSequence
        numeric Balance
        numeric GSTComponent
        string DetailStatus
        string DetailType
        date InvoiceDate
    }
    STUDENT_MASTER {
        numeric StudentNumber
        string GivenName
        string FamilyName
        string OtherName
    }
    CLASS_MASTER {
        numeric ClassNumber
        string SchoolNumber
        string CourseUnitCode
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    TYPE_CODE {
        string GroupCode
        string TypeCode
        string Description
    }
```

Support entities (School User Authority, Menu User, Menu Control) are single-lookup files
used for session setup only and are intentionally left out of the diagram to keep the
billing relationships readable; their definitions are in section 9A.3.

### 9A.3 Entity Definitions

Field lists below are inferred from field usage in the staged RPG. Physical file DDS is
not staged for this module, so field lengths and full key structures are
"Unable to determine from source code."

#### 9A.3.1 Corporate Sponsor Batch (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| BatchNumber | numeric | Sponsor batch number (entry and roll key) |
| CustomerNumber | numeric | Payer customer of the batch (drives all customer checks) |
| StudentNumber | numeric | Student enrolled in the batch (one line per student/class) |
| ClassNumber | numeric | Class of the student in the batch |

#### 9A.3.2 Debit Note Header (SPMDNH, lookup SPMDNHL1)

| Field | Type | Business meaning |
|---|---|---|
| DebitNoteNumber | numeric | Sequential debit note number (highest + 1) |
| CustomerNumber | numeric | Payer customer |
| BatchNumber | numeric | Sponsor batch the note was created for (duplicate check) |
| SchoolNumber | string | School of the note (user's resolved school) |
| CurrencyCode | string | Currency captured from the first income header |
| ExchangeRate | numeric | Rate captured from the first income header |
| StudentCount | numeric | Number of distinct students on the note |
| TotalNetAmount | numeric | Sum of net outstanding amounts |
| TotalGST | numeric | Sum of GST components |
| Status | string | 'C' Created (duplicate check treats 'V' as void) |
| PrintCount | numeric | Print counter, initialised to zero |
| CreationDate | date | Session date at creation |
| CreationTime | string | Time at creation |
| CreateUser | string | User who created the note |

#### 9A.3.3 Debit Note Detail (SPMDND, lookup SPMDNDL1)

| Field | Type | Business meaning |
|---|---|---|
| DebitNoteNumber | numeric | Parent debit note number |
| LineSequence | numeric | Sequential line number within the note |
| StudentNumber | numeric | Student the item belongs to |
| ClassNumber | numeric | Class / charge reference of the item (zero for non-class) |
| InvoiceDate | date | Date of the original income item |
| DetailStatus | string | 'C' Created |
| InvoiceNumber | numeric | Original income invoice number (already-billed check) |
| InvoiceSequence | numeric | Original income detail sequence (already-billed check) |
| NetAmount | numeric | Item balance charged |
| GSTAmount | numeric | Item GST component charged |

#### 9A.3.4 Organization Payer (SPMPAY)

| Field | Type | Business meaning |
|---|---|---|
| PayerNumber | numeric | Sequential payer number (highest + 1) |
| FirstName | string | Payer given name (from customer) |
| LastName | string | Payer family name (from customer) |
| MaidenName | string | Payer maiden name (from customer) |
| PhoneNumber | string | Payer phone (from customer) |
| Brand | string | Brand field, initialised blank |
| CreatedBy / CreatedDate / CreatedTime | string/date | Creation audit |
| UpdatedBy / UpdatedDate / UpdatedTime | string/date | Update audit (set to creation values) |

#### 9A.3.5 Payer AR Link (SPMPAX, lookup SPMPAXL1)

| Field | Type | Business meaning |
|---|---|---|
| PayerNumber | numeric | Payer master number |
| CustomerNumber | numeric | AR customer number linked to the payer |
| CustomerName | string | Customer business name |
| MembershipNumber | numeric | Membership number of the customer |
| Created / Updated audit | string/date | Creation and update date-time-user |

#### 9A.3.6 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| CustomerNumber | numeric | AR customer number |
| BusinessName | string | Business name (preferred display name) |
| FirstName | string | Given name |
| LastName | string | Family name |
| MaidenName | string | Maiden name |
| PhoneNumber | string | Phone number copied to the payer |

#### 9A.3.7 Membership (MKTCIDL1)

| Field | Type | Business meaning |
|---|---|---|
| CustomerNumber | numeric | Customer number (lookup key) |
| MembershipNumber | numeric | Membership number (copied to the AR link) |
| MembershipStatus | string | Status; must be 'A' (active) for billing |

#### 9A.3.8 Income Header (SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| StudentNumber | numeric | Student the income belongs to (scan key) |
| IncomeType | string | Income / outstanding type (scan key) |
| ClassNumber | numeric | Class number of the income header; a non-zero value is skipped by the non-class scan (zero-class gate) |
| InvoiceNumber | numeric | Income invoice number |
| CurrencyCode | string | Currency of the income record |
| ExchangeRate | numeric | Exchange rate of the income record |

#### 9A.3.9 Income Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| InvoiceNumber | numeric | Parent income invoice number |
| DetailSequence | numeric | Detail sequence within the invoice |
| Balance | numeric | Outstanding balance (must be greater than zero) |
| GSTComponent | numeric | GST part of the item (added to the charged total) |
| DetailStatus | string | Status; must be 'A' (active) |
| DetailType | string | Charge type; 'C' (class) is billed by the class-based scan, any other type by the non-class scan |
| InvoiceDate | date | Item date carried onto the debit note line |

#### 9A.3.10 Student Master (SSTEST)

| Field | Type | Business meaning |
|---|---|---|
| StudentNumber | numeric | Student number (lookup key) |
| GivenName | string | Student given name (display name build) |
| FamilyName | string | Student family name (display name build) |
| OtherName | string | Student other name (display name build) |

#### 9A.3.11 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| ClassNumber | numeric | Class number |
| SchoolNumber | string | School of the class |
| CourseUnitCode | string | Course unit the class delivers |

#### 9A.3.12 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| CourseUnitCode | string | Course unit code (lookup key) |
| CourseUnitName | string | Course unit name shown on the review screen |

#### 9A.3.13 School User Authority (SCHUALL1)

| Field | Type | Business meaning |
|---|---|---|
| User | string | Signed-in user (lookup key) |
| Flag | string | Active flag (set to 'Y' in the lookup key) |
| SchoolNumber | string | School associated with the user |

#### 9A.3.14 Menu User (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User | string | Signed-in user (lookup key) |
| UsedFlag | string | Flag set when the user record is added |

#### 9A.3.15 Type Code (TBLFLD)

| Field | Type | Business meaning |
|---|---|---|
| GroupCode | string | Table group (used value 'SPGTYP') |
| TypeCode | string | Charge type code from the income detail |
| Description | string | Charge type description shown on the review screen |

### 9A.4 Relationship Descriptions

- **SPONSOR_BATCH -> DEBIT_NOTE_HEADER ("billed as"):** One sponsor batch produces at
  most one debit note header (business rule: one debit note per batch, enforced on the
  no-outstanding path). The header carries the batch number for the duplicate check.
- **DEBIT_NOTE_HEADER -> DEBIT_NOTE_DETAIL ("contains"):** One header owns many detail
  lines, numbered sequentially from 1 per note.
- **SPONSOR_BATCH -> CUSTOMER ("names its payer"):** Every batch record carries the
  payer customer number; the customer is validated (exists, membership exists,
  membership active) before any billing.
- **DEBIT_NOTE_HEADER -> CUSTOMER ("invoiced to"):** The note header stores the payer
  customer it is invoiced to.
- **CUSTOMER -> ORGANIZATION_PAYER / PAYER_AR_LINK:** Created only when the customer has
  no existing AR link. The payer master holds the payable identity (names, phone) and
  the AR link ties the payer to the customer and membership number.
- **INCOME_HEADER -> INCOME_DETAIL -> DEBIT_NOTE_DETAIL ("billed into"):** Each eligible
  income detail (positive, active, not already billed; class type 'C' via the class-based
  scan, any other type via the non-class scan) becomes one debit note detail line. The
  original invoice number and sequence are copied so the mapping is traceable, and so
  the same item can never be billed twice.
- **SPONSOR_BATCH -> STUDENT_MASTER / CLASS_MASTER:** Batch lines resolve student names
  (student master) and class/course unit names (class master then course unit) for
  display.
- **INCOME_DETAIL -> TYPE_CODE ("typed by"):** The detail type code is translated to a
  business description via the type code table (group 'SPGTYP') for the review screen.
- **SUPPORT LOOKUPS:** School User Authority, Menu User and Menu Control are session
  lookups with no billing relationship.

### 9A.5 Key Design Notes

- The module is a **create-only** billing entry point: it writes debit note header and
  detail, and (on first use) the payer master and AR link; it never updates existing
  debit note records.
- Currency code and exchange rate are captured from the **first** accepted income item
  and are assumed uniform across the batch. As coded, the class-based scan skips an
  item whose currency code or rate differs from the captured values, while the
  non-class scan does not skip on a currency mismatch.
- The "student count" on the header is a count of **distinct** students seen across the
  line items, not the number of line items.
- The duplicate-batch guard uses the header status ('V' = void is allowed through), so a
  voided debit note does not block a new one (on the path where the check runs).
- Number allocation (debit note number, payer number) is by read-to-end-of-file plus
  one, which is not concurrency-safe.

### 9A.6 Known Gaps and Migration Notes

- No physical file DDS is staged; all field lists are inferred from the staged RPG.
  Field lengths, additional fields, and full key structures are "Unable to determine
  from source code."
- The debit note print program (SPM869CL) is not staged; any print-side data updates are
  "Unable to determine from source code."
- Both billing loops in the staged source are active (byte-verified: column 7 is blank
  on lines 342-389; the '|'/'--' marks in columns 4-6 are change/continuation markers,
  not comments), so the billable scope is class and non-class items. As coded, a
  class-type detail under a header whose class does not appear on the student's batch
  lines, and a non-class-type detail under a header with a non-zero class number, are
  not picked up by either scan; the intended complete billing scope should be
  confirmed.
- Migration: the header + detail structure maps cleanly to a modern invoice head/line
  model; the payer master + AR link maps to a customer/billing-party model; the
  income-detail-to-debit-detail mapping (invoice number + sequence) should be preserved
  as a traceability field in any target design.

## 10. Validation Rules

| # | Rule | System message |
|---|---|---|
| V-01 | Batch number must be entered before accepting | Batch # must be entered. |
| V-02 | Batch number must exist in the sponsor batch file | Batch # is not valid. |
| V-03 | When the batch's class is not found, the user must be authorised for the session default school | You are not authorised to create D/N for this batch#. |
| V-04 | Payer customer must exist in the AR customer file | Customer does not exist. |
| V-05 | Payer customer must exist in the membership file | Customer not found in membership file. |
| V-06 | Membership must be in 'Active' status | Membership not in 'Active' status. |
| V-07 | No non-void debit note may already exist for the batch (checked on the no-O/S path) | Debit Note already created for this batch. Pls check. |
| V-08 | There must be billable outstanding to create a debit note | There is no O/S. Not allow to create debit note. |
| V-09 | Confirm is only effective when the total outstanding is greater than zero (otherwise the screen returns to entry) | (no message) |

## 11. Business Objects

| Business Object | Composition | Lifecycle in this module |
|---|---|---|
| Sponsor batch (for billing) | Batch number + payer customer + student/class lines | Read; drives the run |
| Billable outstanding item | Student + class/charge reference + item YM + net amount + GST + invoice reference | Selected into the review list |
| Debit note | Header (number, customer, batch, school, currency, totals, status, audit) + detail lines | Created on confirm; printed |
| Organization payer | Payer master (names, phone, audit) + AR link (customer, membership) | Created on first billing of the customer |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Access | Role |
|---|---|---|
| SPM865FM | Update | Display file: entry screen, review control + subfile, control screen |
| SPMSPR | Read | Sponsor batch (batch validation, student/class/customer lines) |
| ARCUST | Read | Customer master (payer existence, names, business name, phone) |
| MKTCIDL1 | Read | Membership (existence, active status, membership number) |
| SPMIVHL1 | Read | Income header (per-student outstanding headers; class-zero gate; currency) |
| SPMIVD | Read | Income detail (balance, GST, status, type, invoice reference) |
| SPMDNH | Output | Debit note header |
| SPMDNHL1 | Read | Debit note header lookup (duplicate-batch check) |
| SPMDND | Output | Debit note detail |
| SPMDNDL1 | Read | Debit note detail lookup (already-billed check) |
| SPMPAY | Output | Organization payer master |
| SPMPAX | Output | Payer AR link |
| SPMPAXL1 | Read | Payer link existence check |
| SSTEST | Read | Student master (names) |
| SGMCLS | Read | Class master (batch class validation, class name) |
| SGMCCU | Read | Course unit (display name) |
| SCHUALL1 | Read | School user authority (user's school resolution) |
| MENUPRF | Read/update | Menu user registration |
| TBLFLD | Read | Type code descriptions ('SPGTYP') |
| MENUCTL | Read | Menu control text |

### 12.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    SPONSOR_BATCH ||--o| DEBIT_NOTE_HEADER : "billed as"
    DEBIT_NOTE_HEADER ||--o{ DEBIT_NOTE_DETAIL : "contains"
    SPONSOR_BATCH }o--|| CUSTOMER : "names its payer"
    DEBIT_NOTE_HEADER }o--|| CUSTOMER : "invoiced to"
    CUSTOMER ||--o| ORGANIZATION_PAYER : "set up as"
    CUSTOMER ||--o| PAYER_AR_LINK : "linked by"
    PAYER_AR_LINK ||--|| ORGANIZATION_PAYER : "points to"
    PAYER_AR_LINK }o--o| MEMBERSHIP : "references"
    SPONSOR_BATCH }o--|| STUDENT_MASTER : "lists"
    SPONSOR_BATCH }o--|| CLASS_MASTER : "lists"
    CLASS_MASTER }o--|| COURSE_UNIT : "delivers"
    INCOME_HEADER ||--o{ INCOME_DETAIL : "has lines"
    INCOME_DETAIL ||--o| DEBIT_NOTE_DETAIL : "billed into"
    INCOME_DETAIL }o--o| TYPE_CODE : "typed by"
```

(Identical block, with entity attribute definitions, in Section 9A.2.)

## 13. Data Flow

1. **Entry input:** sponsor batch number (typed, searched via SPM864, or rolled).
2. **Validation reads:** sponsor batch, class master, (SGM527 school access), customer
   master, membership.
3. **List build reads:** customer (display name), student master, class master, course
   unit, income header/detail (per student), debit note detail lookup (already-billed
   exclusion), type code table (charge type label).
4. **Confirm reads:** payer link lookup.
5. **Confirm writes:** payer master + AR link (when missing), debit note header, debit
   note detail lines.
6. **Print:** debit note number passed to SPM869CL; layout and print-side effects are
   "Unable to determine from source code."
7. **Audit:** creation date/time/user stamped on the header and payer records; the menu
   user file records first-time use.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

- Title "Create Debit Note" with menu control centre text.
- Date and time display (system date with century, current time).
- Red error message area (60 characters).
- "Corporate Sponsor Batch#" numeric field (batch number).
- Command hints: "Cmd 02 = Srch Sponsor Batch" (underline), "Cmd 07 = Accept" (highlight),
  "Cmd 01 = Return".
- Rollup/rolldown keys active for browsing batch numbers.

### 14.2 SCRN3/SCRN4 -- Review control screen and subfile

- Title "Create Customer Debit Note" with date/time.
- Batch number and customer number (display), customer display name (40 characters).
- Column headings: "Student# Student Name - Class# CrseUnit ItemYM O/S Amt".
- "No. of students" count and "Total O/S Amount" (GST-inclusive) summary.
- Subfile: 13 record capacity, 12 visible lines; displayed only when at least one item
  exists; lines carry student number, student name, class number, charge type
  description, item year/month and amount (with hidden working fields for net amount,
  GST, invoice date, invoice number and sequence).
- "Cmd 08 = Confirm" key and text active only when the total outstanding is greater than
  zero; "Cmd 01 = Return"; roll keys page the subfile.

### 14.3 SCRN5 -- Control screen (written before the review screen)

- Menu control screen reference; "Cmd 01 = End" and "Roll Keys to Page" hints; the
  confirm hint appears only when the outstanding-greater-than-zero condition is on.

## 15. Reports

- The debit note is printed automatically by the external print program (SPM869CL) after
  creation, identified by the new debit note number. The printed layout, and any
  print-side updates (for example the header print count), are "Unable to determine from
  source code."
- No other reports are produced by the staged source; the display file carries a print
  attribute, but the staged program itself issues no explicit print of the screen.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Program | Called by | Purpose |
|---|---|---|
| SGM580 | SPM865CL | School user authority check |
| SPM865 | SPM865CL | Main program |
| SPM864 | SPM865 | Sponsor batch search (monthly flag) |
| SGM527 | SPM865 | School access authority check |
| DAT508 | SPM865 | System date with century |
| DAT507 | SPM865 | Date conversion (DMY to YMD) |
| ARR004 | SPM865 | Name formatting (customer and student display names) |
| SPM869CL | SPM865 | Debit note print |

### 16.2 Display Files

| File | Formats |
|---|---|
| SPM865FM | SCRN1 (entry), SCRN3 (review control), SCRN4 (review subfile), SCRN5 (control) |

## 17. Error Handling

- All user-facing failures display one of the fixed 60-character messages in the red
  error area and return the user to the entry screen; no data is written on a failure.
- The error table holds 19 entries; entries 01-10 are legacy and unreferenced by the
  current code; entries 11-19 are active (14 is the success message).
- The display file defines the message location in the lower screen area.
- There is no retry/rollback logic: record writes occur only after all validations and
  the user confirmation, and the staged source contains no explicit recovery handling
  for write failures.

## 18. Security

- **Authentication/authorisation gate:** SGM580 in the controller (group 'SCH', minimum
  level 1, program name 'SPM865'); any result other than 'OK' prevents the module from
  running.
- **School access:** SGM527 check (user + session default school) in the coded
  class-not-found branch (see BR-006, Section 23.4).
- **User's school resolution:** school user authority list (all-school standing versus
  session default school) used for class lookup.
- **Audit:** creation date/time/user on the debit note header; created/updated
  date-time/user on the payer records; menu user registration.
- No object-level authority checks exist inside the staged source beyond the above.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    M[Menu S631 School Debit Note Creation] --> CL[SPM865CL controller]
    CL --> SGM580[SGM580 school user authority]
    CL --> RPG[SPM865 main program]
    RPG --> SPM864[SPM864 corporate student batch enquiry]
    RPG --> SGM527[SGM527 school access check]
    RPG --> DAT508[DAT508 system date with century]
    RPG --> DAT507[DAT507 date conversion]
    RPG --> ARR004[ARR004 name formatting]
    RPG --> SPM869CL[SPM869CL debit note print]
```

| Level | Program | Called by |
|---|---|---|
| 0 | Menu S631 | user |
| 1 | SPM865CL | menu |
| 2 | SGM580 | SPM865CL |
| 2 | SPM865 | SPM865CL |
| 3 | SPM864, SGM527, DAT508, DAT507, ARR004, SPM869CL | SPM865 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CL[SPM865CL] --> RPG[SPM865]
    RPG --> FM[SPM865FM display file]
    RPG --> B1[SPMSPR sponsor batch]
    RPG --> B2[ARCUST customer]
    RPG --> B3[MKTCIDL1 membership]
    RPG --> B4[SPMIVHL1 income header]
    RPG --> B5[SPMIVD income detail]
    RPG --> B6[SPMDNH / SPMDNHL1 debit note header]
    RPG --> B7[SPMDND / SPMDNDL1 debit note detail]
    RPG --> B8[SPMPAY / SPMPAX / SPMPAXL1 organization payer]
    RPG --> B9[SSTEST student master]
    RPG --> B10[SGMCLS class master]
    RPG --> B11[SGMCCU course unit]
    RPG --> B12[SCHUALL1 / MENUPRF / TBLFLD / MENUCTL session support]
    CL --> A1[SGM580]
    RPG --> A2[SPM864]
    RPG --> A3[SGM527]
    RPG --> A4[DAT508 / DAT507]
    RPG --> A5[ARR004]
    RPG --> A6[SPM869CL]
```

## 21. Logical Architecture

- **Presentation layer:** 3270 display file (entry, review control, review subfile,
  control screen) driven by command keys and roll keys.
- **Control layer:** thin CLP controller performing the school user gate; the RPG
  program owns session setup, navigation, validation and the create-then-print sequence.
- **Business layer:** batch/payer validation rules; billable-outstanding selection
  rules; debit note numbering; payer auto-creation; GST-inclusive totals.
- **Data layer:** sponsor batch, customer/membership, income header/detail, debit note
  header/detail, payer master/AR link, and session support files (see Section 12).
- **Output:** external debit note print program invoked with the new note number.

## 22. Diagram Index

| Figure | Topic | Location |
|---|---|---|
| Figure 1 | Process flow | Section 5.2 (also BR wiki Section 5) |
| Figure 2 | Component dependency | Section 20 |
| Figure 3 | Call hierarchy | Section 19 |
| Figure 4 | ERD | Section 12.2 / 9A.2 (also ERD doc) |

## 23. Technical Observations

### 23.1 Code Complexity

- Single-screen-loop structure with tag/goto flow (START tag, SCR01 tag, END tag);
  five subroutines (INITS2, LDSFLE, CRTDNH, CRTDND, WRTPAX).
- The list-build subroutine nests four loops (batch records, income headers, income
  details, plus the subfile write); indicator-based flow control is dense in this area.
- Number allocation by read-to-end-of-file plus one for both the debit note number and
  the payer number (not concurrency-safe).

### 23.2 Notable Patterns

- Standard SGM580 auth gate in the CLP with the 'SCH' group, level 1, and the program's
  own name.
- Error table (19 fixed 60-character messages) with MOVEL-based message selection.
- Subfile-driven review with a conditional confirm key (confirm only when O/S greater
  than zero).
- Lookup-file pattern: each output file has a companion logical file used for
  existence/duplicate checks (SPMDNHL1, SPMDNDL1, SPMPAXL1).
- Traceability preserved by copying the original invoice number and sequence onto each
  debit note detail line.

### 23.3 Missing Documentation

- No physical file DDS staged for any of the 16 database files; field lists are inferred
  from RPG usage.
- SPM869CL (print) not staged; print layout and side effects undocumented.
- The intended complete billing scope is not documented in the staged source. As coded,
  both class-based and non-class outstanding are scanned (see Section 23.4), with a
  scan-coverage edge case that should be confirmed against operational intent.

### 23.4 Active billing scans, legacy code, and placement quirks

- **Lines 342-389 of SPM865.RPG are ACTIVE code, not comments** (byte-verified: column 7
  is blank on every line of the staged file, which contains 94 genuine column-7 '*'
  comment lines and zero column-7 '-' lines). The '|' and '--' characters in columns 4-6
  of lines 342-443 are change/continuation markers in the sequence-number area, not
  comments (the same pattern confirmed in the S615/S616 reconciliation). These lines form
  the class-based outstanding scan: income headers keyed by student, income type '1', and
  the batch line's class, accepting details of the class charge type ('C') with a
  positive balance and active status, including its own currency-capture logic and
  subfile writes.
- **Both billing scans run (combined effect as coded):** the class-based scan (lines
  340-389) bills class charge items (type 'C') under the batch line's class, with a
  currency-uniformity skip on mismatch; the 07/01/20 "Add non class O/S" block (lines
  391-443) bills non-class items (type not 'C') under headers with a zero class number,
  without a currency-mismatch skip. Consequence as coded: a class-type detail under a
  header whose class does not appear on the student's batch lines, and a non-class-type
  detail under a header with a non-zero class number, are not picked up by either scan;
  whether such items are billed by another module is "Unable to determine from source
  code."
- **Both scans are nested in the per-batch-record loop (lines 314-446):** the non-class
  scan key (student plus income type, line 391) does not include the batch line's class,
  so for a student listed on more than one batch line the scan re-runs for each line and
  writes the matching non-class items to the review list again, and the running totals
  (amount, GST) are increased again, with no deduplication in the list-build path. The
  already-billed exclusion (chain on the debit note detail file) runs per item within
  the same run, so it does not prevent this. The debit note write loop (line 254-262)
  writes one debit note detail line per subfile record and takes the header amounts from
  the same running totals, so a doubled subfile record would also produce a doubled
  debit note line. Whether a sponsor batch can list the same student more than once
  depends on batch data patterns that are not visible in the staged source.
- The error table entries 01-10 are unreferenced by the current code (legacy from the
  earlier customer/student/class entry design).
- The first line of the staged RPG has a non-printable character in the sequence area;
  it is a sequence/label line, not executable code.
- **Placement quirks documented as coded (not asserted as intent):** (a) the SGM527
  school access check sits in the "class not found" branch of the class lookup
  (source comment: "Check user authority for the store"); (b) the duplicate-batch check
  (error 15) runs only on the no-outstanding path. Both should be verified against
  operational intent before migration.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM865FM | Display file (staged) | Available (staged) |
| SPMSPR | Sponsor batch | Available (SCSRC family, read-only use) |
| ARCUST | AR customer master | Available (read-only use) |
| MKTCIDL1 | Membership lookup | Available (read-only use) |
| SPMIVHL1 | Income detail header | Available (read-only use) |
| SPMIVD | Income detail | Available (read-only use) |
| SPMDNH / SPMDNHL1 | Debit note header (+ lookup) | Available (write + lookup use) |
| SPMDND / SPMDNDL1 | Debit note detail (+ lookup) | Available (write + lookup use) |
| SPMPAY | Organization payer master | Available (write use) |
| SPMPAX / SPMPAXL1 | Payer AR link (+ lookup) | Available (write + lookup use) |
| SSTEST | Student master | Available (SCSRC family, read-only use) |
| SGMCLS | Class master | Available (SCSRC family, read-only use) |
| SGMCCU | Course unit | Available (SCSRC family, read-only use) |
| SCHUALL1 | School user authority list | Available (read-only use) |
| MENUPRF | Menu user preference | Available (CTLSRC) |
| TBLFLD | Type code table | Available (MMSRC) |
| MENUCTL | Menu control | Available (CTLSRC) |

(Physical file definitions are not staged in this folder; availability marks reflect
the program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| SPM865 | Available (staged, this module) |
| SPM864 | Available (staged: SPM864CL_Corporate_Student_Batch_Enquiry) |
| SGM527 | Available (staged subprogram: _SUBPROGRAMS/SGM527.rpg) |
| DAT508 | Available (CTLSRC) |
| DAT507 | Available (CTLSRC) |
| ARR004 | Available (staged subprogram: _SUBPROGRAMS/ARR004.rpg; per README, source from BIBASSRC/FASRC) |
| SPM869CL | Not found |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM865FM | Available (staged) |

### A.4 Printer Files

None used directly by the staged program (the debit note print is delegated to
SPM869CL, whose print file is Not found / not staged).

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 8 external program calls: 7 Available (SGM580, SPM864, SGM527, DAT508, DAT507, ARR004,
  plus SPM865 itself) and 1 Not found (SPM869CL).
- 1 display file staged; 0 printer files staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM865CL.CLP | 31 | 01_SOURCE_FILE/SPM865CL_School_Debit_Note_Creation/SPM865CL.CLP |
| SPM865.RPG | 585 | 01_SOURCE_FILE/SPM865CL_School_Debit_Note_Creation/SPM865.RPG |
| SPM865FM.DSPF | 139 | 01_SOURCE_FILE/SPM865CL_School_Debit_Note_Creation/SPM865FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM865CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SPM865'); cancel code must be 'OK' | Available (SCSRC) |
| SPM865 | Main program (no parameters) | This module folder |

### D.2 SPM865 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| SPM864 | Sponsor batch search (batch number + flag 'M', monthly) | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry |
| SGM527 | School access authority check (user + school; 'Y' = ok) | _SUBPROGRAMS (SGM527.rpg) |
| DAT508 | System date with century (8 digits) | CTLSRC (confirmed available) |
| DAT507 | Date conversion DMY to YMD | CTLSRC (confirmed available) |
| ARR004 | Name formatting (first/last/maiden to display name) | _SUBPROGRAMS (ARR004.rpg, FASRC origin) |
| SPM869CL | Debit note print (new debit note number) | Not found |
