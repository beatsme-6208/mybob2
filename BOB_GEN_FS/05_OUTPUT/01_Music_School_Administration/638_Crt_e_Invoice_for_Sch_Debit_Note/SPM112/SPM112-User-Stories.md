# Crt e-Invoice for Sch Debit Note
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Crt e-Invoice for Sch Debit Note**
module (menu S638, program SPM112, no CLP wrapper). Every story is traceable to the
staged source (`SPM112.RPG`, `SPM112FM.DSPF`). Acceptance criteria are written to be
testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S638 -- Crt e-Invoice for Sch Debit Note |
| Primary Program | SPM112 (RPG, called directly from the menu) |
| Controller | none (no CLP staged) |
| Menu | S638 Crt e-Invoice for Sch Debit Note |
| Access Level | Menu + IBM i object authority; per-school SGM527 check inside the program |
| Source Files | SPM112.RPG (487L), SPM112FM.DSPF (128L) |
| Business Area | School administration / e-Invoicing |
| Primary Users | School administration users |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Identification | US-001, US-002 | Entry, security, user identification |
| Epic 2: Finding the Debit Note | US-003, US-004, US-005 | Search, validation, detail view |
| Epic 3: School Authorisation | US-006 | Per-school authorisation check |
| Epic 4: Configuring the e-Invoice | US-007, US-008, US-009 | Sub-BU code, registration checks, attention to |
| Epic 5: Creating the e-Invoice | US-010, US-011 | Confirm, header and detail creation, item descriptions |
| Epic 6: Flow and Cancellation | US-012, US-013 | Repeat processing, safe exit |

## How to Access This Module

Menu S638 "Crt e-Invoice for Sch Debit Note" calls program SPM112 directly. There is
no CLP wrapper and no program-level authorisation gate in the staged entry point;
access is enforced by the calling menu and IBM i object authority. Once the program
starts, the user sees the entry screen (green-screen title: 'SPM112-1') with the
date/time banner, the heading "e-Invoice for School", and the Debit Note entry field.

| Menu | Option | Called Program |
|---|---|---|
| S638 Crt e-Invoice for Sch Debit Note | (not populated in the menu reference) | SPM112 (RPG, no CLP) |

## Epic 1: Access and Identification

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
Notes for Business Owners: the "updated by" audit trail depends on the menu user
profile being maintained; a missing profile produces a zero user number on created
invoices.

## Epic 2: Finding the Debit Note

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

## Epic 3: School Authorisation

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
Notes for Business Owners: this is the only business-level restriction in the module;
it is applied per debit note (per school), not at entry.

## Epic 4: Configuring the e-Invoice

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

## Epic 5: Creating the e-Invoice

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

## Epic 6: Flow and Cancellation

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

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No program-level auth gate | No CLP and no SGM580/GETUSR-style check in the staged entry point; only the menu, object authority and the per-school SGM527 check restrict who can create invoices | US-001, US-006 |
| Duplicate e-Invoicing guard | The "already e-Invoiced" check is a pre-write lookup only; concurrent sessions selecting the same debit note are "Unable to determine from source code." | US-004 |
| No reversal path | A created e-Invoice cannot be voided or deleted from this module; correction happens in downstream e-Invoice processing | US-010 |
| GST registration source | The GST registration number comes from a single system option (9333); if missing, invoices are created with a blank number and no warning | US-010 |
| Audit stamp | If the signed-in profile has no menu user profile record, created invoices carry a zero user number | US-002 |
| Unreachable error message | The 23/12/2016 change added a second sub-bu active check; the older error 07 message is defined but never displayed | US-007 |
| Missing dependency sources | SPM867 (debit note detail view) and ARG521 (sub-bu code search) are not staged; their internals are "Unable to determine from source code." | US-005, US-007 |

## Considerations for Modernisation

1. Add a standard program-level authorisation gate so that access to invoice
   creation does not rely solely on menu and object authority.
2. Make the GST registration number a maintained company master value with a warning
   when it is missing, instead of silently issuing invoices with a blank number.
3. Provide a controlled reversal/void function for e-Invoices created in error, or
   document the downstream correction path.
4. Validate the "Attention To" entry against a customer contact record rather than
   free text.
5. Add explicit handling and an audit trail for the zero-internal-user-number case.
