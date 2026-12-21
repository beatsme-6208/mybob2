# School Debit Note Creation
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S631 | Primary Program: SPM865 | Controller: SPM865CL

---

## About This Document

This Business Rules Wiki documents the business behaviour of the **School Debit Note
Creation** module (menu S631). The module lets a school administration user create and
print a debit note against a corporate sponsor batch: the system gathers all un-billed,
outstanding (O/S) charge items belonging to the students in the sponsor batch, shows the
summary and the line-item detail for review, and on confirmation writes the debit note
header and detail records and hands the note over to the debit note print program.

The content is derived strictly from the staged source:

- `SPM865CL.CLP` (controller, 31 lines)
- `SPM865.RPG` (main program, 585 lines)
- `SPM865FM.DSPF` (display file, 4 record formats: SCRN1, SCRN3, SCRN4, SCRN5)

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

**School Debit Note Creation** is a billing module of the Music School Administration
System. The business flow is:

1. The user enters (or searches for, or rolls through) a **Corporate Sponsor Batch
   number** on the entry screen.
2. On accepting the batch, the system validates the batch, the school access right for
   the batch, and the payer customer of the batch (the customer must exist, must have a
   membership record, and the membership must be active).
3. The system builds a list of **outstanding charge items** for every student listed in
   the sponsor batch. Two active scans run for each batch line: a class-based scan
   that picks up class charge items (detail type 'C') under the batch line's class,
   and a non-class scan that picks up non-class charge items (detail type not 'C')
   under headers with a zero class number. In both scans only items with a positive
   balance, an active status, and that are not already captured in an existing debit
   note are included. The screen shows the number of students, the total outstanding
   amount (including GST), and a scrollable list of line items (student number,
   student name, class or charge type description, item year/month, outstanding
   amount).
4. The user reviews the list and presses the confirm key. A confirm key is only effective
   when the total outstanding amount is greater than zero.
5. On confirmation the system:
   - creates an **organization payer record** (and its AR link) if the payer customer has
     not been set up as a payer before;
   - allocates the next sequential debit note number and writes the **debit note header**
     (customer, batch, school, currency, student count, total amount, GST, status
     "Created", creation date/time/user);
   - writes one **debit note detail** line per reviewed line item (student, class/charge
     reference, invoice date, invoice number/sequence, net amount, GST);
   - calls the debit note print program with the new debit note number; the screen shows
     "Debit note created and printed."
6. A debit note can only be created once per batch: a non-void debit note that already
   references the same batch number stops the creation with the message "Debit Note
   already created for this batch. Pls check."

The module works for a **non-student payer** (an organization/customer rather than an
individual student, based on the modification note "Create non-student payer#"). The
header note "Add non class O/S" (07/01/20) records that a non-class outstanding scan
was added to the program; the earlier class-based scan remains active in the staged
source (byte-verified: its lines are not comments), so the module bills both class
and non-class outstanding items.

## 2. How to Access This Module

- Menu S631 "School Debit Note Creation" calls controller program **SPM865CL**.
- The controller retrieves the signed-in user profile and runs the standard school-user
  authorisation check (program **SGM580**, group 'SCH', minimum access level **1**,
  program name **'SPM865'**). If the check does not return 'OK', the controller ends
  immediately and the module never runs.
- Only when authorised does the controller call program **SPM865**, which presents the
  entry screen, performs all validation, builds the outstanding list, and on confirmation
  writes the debit note records and triggers printing.
- There is no additional controller-side setup or cleanup (no work-file members are
  created or removed by the controller).

## 3. User Stories

Full stories with acceptance criteria are in `SPM865-User-Stories.md`.

- US-001 | Be authorised as a school user before the module runs
- US-002 | Browse sponsor batch numbers with the roll keys
- US-003 | Find a sponsor batch using the batch search
- US-004 | Return to the menu without creating anything
- US-005 | Get clear validation feedback on the batch
- US-006 | Get clear validation feedback on the payer customer
- US-007 | See the outstanding summary before confirming
- US-008 | See the outstanding line items in detail
- US-009 | Be blocked from confirming when there is nothing to bill
- US-010 | Have the organization payer record created automatically
- US-011 | Have the debit note header and detail records created
- US-012 | Have the debit note printed automatically
- US-013 | Be protected against creating a second debit note for the same batch

## 4. Business Rules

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
(see Known Gaps).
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
markers, not comments (byte-verified; see Section 11).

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

## 5. Process Flow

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

## 6. Validation Rules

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

Source: SPM865.RPG validation section lines 169-235, confirm gate line 246, error table
lines 566-585.

## 7. Data Entities

Business entity names; the physical file name is shown in parentheses.

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Corporate Sponsor Batch | SPMSPR | Input: the batch to bill; supplies customer, students and classes |
| Debit Note Header | SPMDNH (lookup SPMDNHL1) | Output: one header per debit note; duplicate check |
| Debit Note Detail | SPMDND (lookup SPMDNDL1) | Output: one line per billed item; excludes already-billed items |
| Organization Payer | SPMPAY (AR link SPMPAX, lookup SPMPAXL1) | Output: payer master and AR link created on first billing |
| Customer | ARCUST | Payer master data (names, business name, phone) |
| Membership | MKTCIDL1 | Payer membership status check |
| Income Detail Header | SPMIVHL1 | Source of outstanding items (per student) |
| Income Detail | SPMIVD | Source of outstanding amounts and invoice references |
| Student Master | SSTEST | Student name lookup |
| Class Master | SGMCLS | Batch class validation and class name |
| Course Unit | SGMCCU | Class/course unit display name |
| School User Authority | SCHUALL1 | User's school resolution |
| Menu User Preference | MENUPRF | First-use user registration |
| Type Code | TBLFLD | Charge type description ('SPGTYP' group) |
| Menu Control | MENUCTL | Screen title/centre control text |

## 8. External Interfaces

### Programs Called by This Module

| Program | Purpose |
|---|---|
| SGM580 | School user authority check (controller) |
| SPM864 | Corporate student batch enquiry (batch search, flag 'M') |
| SGM527 | School access authority check (user + school) |
| DAT508 | Current system date with century |
| DAT507 | Date format conversion (day-month-year to year-month-day) |
| ARR004 | Customer name formatting (first/last/maiden to display name) |
| SPM869CL | Debit note print (called with the new debit note number) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| SPM865FM | Update (workstation) | Display file (SCRN1 entry, SCRN3/SCRN4 review + subfile, SCRN5 control) |
| MENUCTL | Read | Menu control text |
| MENUPRF | Read/update | Menu user registration |
| TBLFLD | Read | Type code descriptions |
| SCHUALL1 | Read | School user authority |
| ARCUST | Read | Customer master |
| SSTEST | Read | Student master |
| SGMCLS | Read | Class master |
| SGMCCU | Read | Course unit |
| SPMSPR | Read | Sponsor batch |
| SPMIVHL1 | Read | Income detail header (outstanding source) |
| SPMIVD | Read | Income detail (outstanding amounts) |
| SPMPAY | Output | Organization payer master |
| SPMPAX | Output | Payer AR link |
| SPMPAXL1 | Read | Payer link existence check |
| MKTCIDL1 | Read | Membership |
| SPMDNH | Output | Debit note header |
| SPMDNHL1 | Read | Debit note header lookup (duplicate check) |
| SPMDND | Output | Debit note detail |
| SPMDNDL1 | Read | Debit note detail lookup (already-billed check) |

## 9. Security and Authorization

- **Controller gate (SGM580):** The controller retrieves the signed-in user profile and
  calls SGM580 with exactly these parameters, in order: group 'SCH', the user profile,
  minimum level 1 (fixed in the controller), a zeroed return counter, a return user level,
  program name 'SPM865', a return cancel code, a return store/school number, and a return
  special level. If the returned cancel code is not 'OK', the controller jumps to its end
  and SPM865 is never run.
- **School access check (SGM527):** Inside the main program, when the batch's class
  cannot be resolved, the user's access to the session default school is checked with
  SGM527 (user + school; result 'Y' = ok). Failure stops the run (see BR-006).
- **User's school resolution:** the school user authority list determines whether the
  user holds all-school standing (zero) or the session default school (see BR-003).
- No additional password or object authority logic exists in the staged source.

## 10. Error Messages

The message table in the source (60-character entries, lines 566-585):

| # | Message | Where used |
|---|---|---|
| 01 | Customer # must be entered. | Not referenced by the current code (legacy) |
| 02 | Customer # is not valid. | Not referenced by the current code (legacy) |
| 03 | Student # must be entered. | Not referenced by the current code (legacy) |
| 04 | Student # is not valid. | Not referenced by the current code (legacy) |
| 05 | Determine who is using student rec before pressing Cmd 05 | Not referenced by the current code (legacy) |
| 06 | Class # is not valid. | Not referenced by the current code (legacy) |
| 07 | Corporate student class rec does not exist. | Not referenced by the current code (legacy) |
| 08 | Debit note record exist not allow to delete this record. | Not referenced by the current code (legacy) |
| 09 | Active student class record not found. | Not referenced by the current code (legacy) |
| 10 | Corporate student record exist not allow to create rec. | Not referenced by the current code (legacy) |
| 11 | Batch # must be entered. | Entry validation |
| 12 | Batch # is not valid. | Entry validation |
| 13 | There is no O/S. Not allow to create debit note. | After list build, nothing to bill |
| 14 | Debit note created and printed. | Success message after creation |
| 15 | Debit Note already created for this batch. Pls check. | Duplicate DN check |
| 16 | You are not authorised to create D/N for this batch#. | School access check |
| 17 | Customer does not exist. | Payer validation |
| 18 | Customer not found in membership file. | Payer validation |
| 19 | Membership not in 'Active' status. | Payer validation |

## 11. Known Gaps and Business Risks

- **Print program not staged:** SPM869CL (debit note print) is not staged; the printed
  layout and any print-side side effects are "Unable to determine from source code."
- **File layouts not staged:** No physical file DDS is staged for this module. Field
  lists in the ERD are inferred from field usage in the RPG; physical key structures
  beyond what the code demonstrates are "Unable to determine from source code."
- **Billable scope covers both charge families (as coded):** both billing loops in the
  staged source are active (byte-verified: column 7 is blank on every line of the file,
  94 lines are genuine column-7 '*' comments and zero lines carry a column-7 '-'; the
  '|'/'--' characters in columns 4-6 of the billing loops are change/continuation
  markers, not comments). The class-based scan (lines 340-389) bills class charge items
  (type 'C') under the batch line's class and the non-class scan (lines 391-443) bills
  non-class items (type not 'C') under headers with a zero class number. As a
  consequence of the scan keys and gates, a class-type line under a header whose class
  does not appear on the student's batch lines, and a non-class-type line under a
  header with a non-zero class number, are not picked up by either scan; whether such
  items are billed by another module is "Unable to determine from source code." Verify
  before relying on this module for complete batch billing.
- **Duplicate-DN check placement (as coded):** the "debit note already created for this
  batch" check is performed only on the no-outstanding path. When billable outstanding
  exists, no duplicate check is executed before writing. The code is documented as
  written; the intended control may have been elsewhere. Flagged for verification.
- **SGM527 check placement (as coded):** the school access check sits in the "class not
  found" branch of the class lookup (BR-006). The comment in the source reads "Check
  user authority for the store". The behaviour is documented as coded.
- **Legacy message table entries 01-10** are present but unused by the current code;
  they suggest an earlier design that accepted customer/student/class entry directly.
- **Corrupted first line of the RPG:** the first line of the staged RPG has a
  non-printable character in the sequence area; it is a sequence/label line, not code.

## 12. Considerations for Modernisation

- Replace the sequential-number allocation (read to end of file) with a controlled
  number generator or a database sequence, which is safer under concurrent use.
- Move the payer/customer/membership validation and the duplicate-batch guard into a
  single always-executed validation step so the controls are not path-dependent.
- The two billing scans (class-based and non-class) are parallel blocks of similar
  code; consolidating them would make the set of billable item types explicit and
  remove the scan-coverage edge cases.
- The SGM580-style gate (group/level/program) can be mapped to a role- or
  school-scoped permission model; the SGM527 school access check maps to a school-scope
  restriction.
- The fixed 60-character message table and command-key driven screen can be replaced by
  a standardised exception and navigation framework.
- The per-student scan of the income files (SETLL/READ per batch record) can be replaced
  by a set-based selection for large batches.
