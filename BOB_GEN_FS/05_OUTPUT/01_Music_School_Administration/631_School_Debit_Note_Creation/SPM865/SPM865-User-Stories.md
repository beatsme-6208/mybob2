# School Debit Note Creation
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

These user stories capture the expected behaviour of the **School Debit Note Creation**
module (menu S631, programs SPM865CL / SPM865) from the business user's point of view.
Every story is traceable to the staged source; where the source cannot prove a behaviour,
the story says so explicitly.

## Metadata

| Item | Value |
|---|---|
| Module | S631 - School Debit Note Creation |
| Primary Program | SPM865 (RPG, 585 lines) |
| Controller | SPM865CL (CLP, 31 lines) |
| Menu | S631 "School Debit Note Creation" |
| Access Level | School user, group 'SCH', minimum level 1, program 'SPM865' (via SGM580) |
| Source Files | SPM865CL.CLP, SPM865.RPG, SPM865FM.DSPF |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Navigation | US-001, US-002, US-003, US-004 |
| Epic 2: Batch and Payer Validation | US-005, US-006 |
| Epic 3: Reviewing the Outstanding Balance | US-007, US-008, US-009 |
| Epic 4: Creating and Printing the Debit Note | US-010, US-011, US-012, US-013 |

## How to Access This Module

- Menu S631 "School Debit Note Creation" calls controller **SPM865CL**, which runs the
  school user authorisation check (SGM580, group 'SCH', level 1, program 'SPM865') and,
  when authorised, runs **SPM865**.
- The entry screen shows the date, the time, a red error message area, and the
  **Corporate Sponsor Batch #** field with the command hints: Cmd 02 = Srch Sponsor
  Batch, Cmd 07 = Accept, Cmd 01 = Return.

## Epic 1: Entry and Navigation

### US-001 | Be authorised as a school user before the module runs

**As a** school administration user,
**I want** the module to verify that I am an authorised school user before it runs,
**so that** only users with the right to create school debit notes can use it.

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

**As a** school administration user,
**I want** to roll through sponsor batch numbers with the rollup and rolldown keys,
**so that** I can move to the previous or next batch without typing the number.

**Acceptance criteria**
- Pressing the roll keys steps the batch number field to the previous (rollup) or next
  (rolldown) sponsor batch number in sequence.
- If there is no previous or next batch, the current batch number is left unchanged.
- The display returns to the entry screen for further action.

### US-003 | Find a sponsor batch using the batch search

**As a** school administration user,
**I want** to open the sponsor batch search from the entry screen,
**so that** I can locate a batch number I do not have memorised.

**Acceptance criteria**
- Pressing the batch search key opens the corporate student batch enquiry program with
  the "monthly" flag set.
- The batch number returned by the search is placed in the entry field.
- If the search returns no number, the search stays open for another attempt.

### US-004 | Return to the menu without creating anything

**As a** school administration user,
**I want** to press Return on the entry or review screen,
**so that** I can leave the module without any data being changed.

**Acceptance criteria**
- Pressing the return key on the entry screen ends the module.
- Pressing the return key on the review screen goes back to the entry screen.
- No debit note, payer or other record is written and nothing is printed.

## Epic 2: Batch and Payer Validation

### US-005 | Get clear validation feedback on the batch

**As a** school administration user,
**I want** a clear on-screen message when the batch I entered is not usable,
**so that** I can correct it before the module tries to bill anything.

**Acceptance criteria**
- If no batch number is entered, the message "Batch # must be entered." is shown.
- If the batch number does not exist in the sponsor batch file, "Batch # is not valid."
  is shown.
- When the class referenced by the batch cannot be resolved, my access to the session
  default school is checked; if I am not authorised, "You are not authorised to create
  D/N for this batch#." is shown.
- In every case the entry screen is redisplayed with the message in the red error area.

### US-006 | Get clear validation feedback on the payer customer

**As a** school administration user,
**I want** a clear on-screen message when the batch's payer customer is not valid,
**so that** I never create a debit note for a bad payer.

**Acceptance criteria**
- The payer customer is taken from the sponsor batch (I cannot type a different one).
- If the customer does not exist in the customer master: "Customer does not exist."
- If the customer has no membership record: "Customer not found in membership file."
- If the membership is not active: "Membership not in 'Active' status."
- Only when all three checks pass does the module proceed to build the outstanding list.

## Epic 3: Reviewing the Outstanding Balance

### US-007 | See the outstanding summary before confirming

**As a** school administration user,
**I want** to see the number of students and the total outstanding amount (including
GST) for the batch,
**so that** I can sanity-check the billing total before it becomes a debit note.

**Acceptance criteria**
- The review screen shows the batch number, the customer number and the customer
  display name (business name, or the formatted personal name when there is no business
  name).
- The review screen shows "No. of students" and "Total O/S Amount".
- The totals cover only the billable items (see US-008 rules).

### US-008 | See the outstanding line items in detail

**As a** school administration user,
**I want** a scrollable list of the individual outstanding items that will be billed,
**so that** I can verify exactly what is being charged.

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

**As a** school administration user,
**I want** the module to stop me from creating an empty debit note,
**so that** no useless or duplicate billing documents are produced.

**Acceptance criteria**
- If the total outstanding is zero or less, the module first checks whether a
  non-void debit note already exists for this batch.
- If such a debit note exists: "Debit Note already created for this batch. Pls check."
- If none exists: "There is no O/S. Not allow to create debit note."
- On the review screen, the confirm key is only effective when the total outstanding is
  greater than zero; otherwise the screen returns to entry.

## Epic 4: Creating and Printing the Debit Note

### US-010 | Have the organization payer record created automatically

**As a** school administration user,
**I want** the payer setup to happen automatically when I bill a customer for the first
time,
**so that** I do not have to maintain payer records separately.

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

**As a** school administration user,
**I want** the confirmed list to become a proper debit note with a header and one line
per item,
**so that** the finance records are complete and traceable.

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

**As a** school administration user,
**I want** the newly created debit note to be printed right away,
**so that** I can issue it to the payer without a separate print step.

**Acceptance criteria**
- After the records are written, the debit note print program is called with the new
  debit note number.
- The screen then shows "Debit note created and printed."
- The entry screen is redisplayed for the next batch.
- The printed layout itself is "Unable to determine from source code" (print program
  not staged).

### US-013 | Be protected against creating a second debit note for the same batch

**As a** school administration user,
**I want** the module to stop me if a debit note already exists for the batch,
**so that** a batch is never billed twice through this module.

**Acceptance criteria**
- When there is no outstanding left for the batch, the module scans the payer's existing
  debit notes.
- A non-void debit note referencing the same batch stops the run with "Debit Note
  already created for this batch. Pls check."
- Items already captured on an existing debit note are also excluded from the new list,
  so they cannot be billed twice line-by-line.
- Note: as the code is written, the batch-level duplicate check runs only on the
  no-outstanding path; see Known Gaps.

## Known Gaps and Business Risks

- The debit note print program (SPM869CL) is not staged; the printed output and any
  print-side updates are "Unable to determine from source code."
- Both billing loops in the staged source are active (byte-verified: column 7 is blank
  on the class-based loop at lines 342-389; the '|'/'--' marks in columns 4-6 are
  change/continuation markers, not comments). The module bills both class and non-class
  outstanding items. Edge case as coded: a class-type line under a header whose class
  does not appear on the student's batch lines is not picked up by either scan; whether
  such items are billed elsewhere is "Unable to determine from source code."
- The batch-level duplicate check is placed on the no-outstanding path only (as coded);
  the intended overall control should be verified.
- Physical file definitions are not staged; field structures are inferred from usage.

## Considerations for Modernisation

- Present the billable-item selection rules (positive balance, active status, not
  already billed; class and non-class scans) explicitly on screen or in help, since
  they are not visible to the user.
- Always run the duplicate-batch guard, regardless of whether outstanding exists.
- Give the user a pre-print preview of the debit note before it is sent to print.
- Allow the module to explain, in plain text, why a given outstanding item was
  excluded, to reduce support enquiries.
