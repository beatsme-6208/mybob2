# Write-off Bad Debt

## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the Write-off Bad Debt module, derived line-by-line from
the staged sources SPM698CL.CLP, SPM698.RPG and SPM698FM.DSPF (module
folder 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt) and the companion
controllers SPM700CL and SPM689CL. Roles are plain business roles:
"school administration user" (the person who runs the write-off) and
"finance supervisor" (the person who needs the audit trail). Business rule
references (BR-xxx) point to SPM698-Business-Rules-Wiki.md.

## Metadata

| Item | Value |
|---|---|
| Module | Write-off Bad Debt (menu S713) |
| Primary Program | SPM698 (interactive RPG, 817 lines) |
| Controller | SPM698CL (CLP, 50 lines) |
| Display File | SPM698FM (screens SPM698-1 entry, SPM698-2 outstanding item list) |
| Menu | Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 713) |
| Access Level | SGM580 school user check: group 'SCH', minimum level 1, program 'SPM698' |
| Source Files | SPM698CL.CLP, SPM698.RPG, SPM698FM.DSPF; companions SPM700CL/SPM700 (staged), SPM689CL/SPM689 (staged); batch engine SPM699JQ NOT staged -- Unable to determine from source code |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | controlled entry |
| Epic 2: Identifying the Debtor | US-002, US-003, US-004 | student/payer lookup, reason code |
| Epic 3: Reviewing Outstanding Items | US-005, US-006, US-007 | amount keying, item list, void awareness, amount checks |
| Epic 4: Executing the Write-off | US-008, US-009 | two-step confirmation, posting and audit trail |
| Epic 5: Reporting and Follow-up | US-010, US-011, US-012 | print listing, AR enquiry, batch job |

## How to Access This Module

Open the Music School Administration menu and choose option "Write-off
Bad Debt" (S No 713). The controller first looks up the batch job queue
via menu control, then runs the school user access check (SGM580, group
'SCH', program 'SPM698'). Users who fail the check never see a screen.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 713) | (option number not confirmed from source) | SPM698CL |

## Epic 1: Access and Security

### US-001 | Open the Write-off Bad Debt Screen under Access Control

As a school administration user
I want the module to admit only authorized school users
So that bad-debt write-offs cannot be started by unauthorized staff.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a user without sufficient 'SCH' group access for program 'SPM698',
  when the option is opened, then the controller ends after the access
  check and no screen appears (BR-001).
- Given an authorized user, when the option is opened, then the entry
  screen (green-screen title area 'SPM698-1', "Outstanding Write-Off")
  appears with the current date and time (BR-001).
- Given any session, when the controller starts, then it also resolves the
  batch job queue name from menu control option 8228 for the possible end-
  of-session batch submission (BR-002).
- The user's internal number, returned by the access check, is carried
  into the session and stamps every posted record (BR-013).

Business Rules Covered: BR-001, BR-002, BR-013

User Interface: Write-off Bad Debt entry screen (green-screen title:
'SPM698-1'), key entry mode. Visible: debtor number and type with name
echo, write-off reason with description, write-off amount, date/time.
Action keys: Cmd 01 = Return, Cmd 02 = Reason Code, Cmd 03 = Search
Student#, Cmd 04 = Search Payer #, Cmd 05 = Print Write-Off, Cmd 06 = Enq
Student O/S, Cmd 07 = Accept.

## Epic 2: Identifying the Debtor

### US-002 | Identify a Student Debtor

As a school administration user
I want to find the student whose debt I am writing off by number search or
direct keying
So that the write-off is attached to exactly the right student record.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given Cmd 03, when the student search completes with a number, then the
  number is filled in and the type is set to Student automatically
  (BR-003, BR-004).
- Given a student number that is not in the student master, then the
  screen shows "Student #  is not valid." and stays on the entry screen
  (BR-004).
- Given a valid student whose class records all carry an end date, then
  validation continues; given any class record without an end date, then
  "Student class is active. Not allow to write-off O/S." is shown and the
  session cannot proceed for that student (BR-005).
- Given a valid student, then the student's display name appears beside
  the number (BR-004).

Business Rules Covered: BR-003, BR-004, BR-005

Notes for Business Owners: the active-class rule means active students
cannot be written off from this module; only students whose classes have
ended are eligible.

### US-003 | Identify a Non-Student Payer Debtor

As a school administration user
I want to write off debts held by a non-student payer
So that organizations or individuals who are not enrolled students are
covered by the same process.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given type Non-Student payer and a payer number, when accepted, then the
  program verifies the number against the payer master (BR-003, BR-004).
- Given a payer number not in the payer master, then "Payer # is not
  valid." is shown (BR-004).
- Given Cmd 04, when the payer search completes with a number, then the
  number is filled in and the type is set to Non-Student payer (BR-003).
- Given a valid payer, then the payer's display name appears beside the
  number (BR-004).

Business Rules Covered: BR-003, BR-004

### US-004 | Choose the Write-off Reason Code

As a school administration user
I want to pick the write-off reason from the shared reason catalogue
So that every written-off debt carries a consistent, auditable reason.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given Cmd 02, when the reason search returns a code, then the code is
  filled in and its description from the reason master is displayed
  (BR-006).
- Given a reason code with no entry in the reason master, then "Write-Off
  reason code must be entered." or "Write-Off reason code is not valid."
  is shown as applicable (BR-006).

Business Rules Covered: BR-006

## Epic 3: Reviewing Outstanding Items

### US-005 | Key the Write-off Total

As a school administration user
I want to enter the total amount I intend to write off
So that the program can allocate it across the debtor's outstanding items.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a zero or blank write-off amount on acceptance, then "Write-Off
  amount must be entered." is shown (BR-007).
- Given an amount, when the outstanding list is loaded, then the total of
  the debtor's outstanding amounts must equal it exactly, otherwise the
  mismatch or less-than error is shown and the user returns to the entry
  screen (BR-007).
- Given a debtor with no outstanding invoice records, then "Invoice rec
  for student/payer does not exist.Pls check." is shown (BR-007).

Business Rules Covered: BR-007

### US-006 | Review the Outstanding Item List

As a school administration user
I want to see every outstanding invoice item for the debtor before
confirming
So that I can see exactly what is being cleared and spot anything wrong.

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a valid entry, when the list screen (green-screen title:
  'SPM698-2', "Outstanding Write-Off") opens, then it shows one row per
  outstanding invoice item: school number, class number, item type, item
  code, description, year/month, outstanding amount and allocated
  write-off amount, plus the debtor, reason and total (BR-008).
- Given an item whose detail carries an accumulated void amount, then the
  row is visually flagged (highlighted/underlined per the display file)
  and receives no allocation (BR-009).
- Given outstanding balances that exist only on voided details, then "Invoice
  rec was voided previously not allow to process." is shown and the user
  returns to the entry screen (BR-009).
- Given Cmd 01 on the list screen, then the user returns to the entry
  screen without any posting (BR-011).

Business Rules Covered: BR-008, BR-009, BR-011

### US-007 | Trust the Amount Checks

As a finance supervisor
I want every per-item amount and the total to be validated before posting
So that no write-off can clear more or less than the recorded debt.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a per-item allocation below its outstanding amount, then
  "Outstanding amount is less than Write-Off amount." is shown (BR-010).
- Given a per-item allocation that differs from its outstanding amount,
  then "Outstanding amount MUST BE same as Write-Off amount." is shown
  (BR-010).
- Given per-item allocations that do not sum to the entered total, then
  "Total amount of write-off not equal write-off total amount." is shown
  (BR-010).
- Given the outstanding total below the entered write-off total, then
  "Outstanding total is less than Write-Off total amount." is shown
  (BR-007).

Business Rules Covered: BR-007, BR-010

## Epic 4: Executing the Write-off

### US-008 | Confirm in Two Steps

As a school administration user
I want the write-off to require an explicit second command after Accept
So that the posting is never accidental.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given Cmd 07 (Accept) on the list screen, when validation passes, then
  nothing is posted and "Please press F8=Confirm to confirm your txn." is
  displayed (BR-011).
- Given Cmd 08 (Confirm), when the amounts pass validation, then the
  write-off is posted (BR-011, BR-012).
- Given a failure to write a transaction or log record during posting,
  then the program ends immediately for safety (BR-013).

Business Rules Covered: BR-011, BR-012, BR-013

### US-009 | Post the Write-off with Full Audit Trail

As a finance supervisor
I want the confirmed write-off to update the invoice records and create
transaction and log records stamped with date, time and user
So that the accounting position and the audit trail stay consistent.

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given a confirmed write-off, then each invoice detail allocated is
  updated: void amount and GST-void amount increased by the ex-GST and GST
  parts of the allocation, reason code stored, balances reduced, and the
  detail status set to written-off when the remaining balance and GST
  balance are exactly cleared (BR-012).
- Given a confirmed write-off, then the invoice header is updated:
  balances reduced, status set to written-off when the whole header amount
  was written off, otherwise to closed when both balances reach zero
  (BR-012).
- Given a confirmed write-off, then one school transaction record (type 50,
  "BD/AR", negative amounts, description "INV #" plus the invoice number,
  reference = debtor number, store from the invoice header) and one
  payment transaction record (source 52, negative amounts, class
  year/month, general-ledger flag for non-current periods) are created
  (BR-012).
- Given a confirmed write-off, then one write-off detail log record
  (source 52, status written-off, ex-GST and GST amounts, reason,
  date/time/user, unique sequence for the invoice/detail) is created
  (BR-012).
- Given the posting completes, then the program returns to the entry
  screen with a fresh load and the session exit key records that a
  write-off was committed (BR-014).

Business Rules Covered: BR-012, BR-013, BR-014

Notes for Business Owners: the allocation split across fee components is
pro-rated by ratio when an item is only partly cleared; discount and GST
are computed separately. Component-level detail of the split is stored on
the payment transaction record.

## Epic 5: Reporting and Follow-up

### US-010 | Print the Write-off Listing

As a school administration user
I want to open the write-off listing print from the entry screen
So that I can produce the bad-debt write-off report for finance.

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given Cmd 05, when chosen, then controller SPM700CL runs its own access
  check for program 'SPM700' and presents the print selection
  (BR-015).
- Given the print selection is exited without cancel, then SPM700CL
  submits batch job SPM699JQ (job name SPM699JQ) with the chosen from/to
  dates, optionally scheduled for a future date and time, and announces
  the submission (BR-015).
- The report content produced by SPM699JQ cannot be documented: the
  program is not staged -- Unable to determine from source code.

Business Rules Covered: BR-015

Notes for Business Owners: depends on the unstaged batch engine SPM699JQ.

### US-011 | Enquire the Debtor's AR Position

As a school administration user
I want to open the student AR enquiry for the debtor I am processing
So that I can see the full accounts-receivable position before deciding.

Priority: P2 | Confidence: High

Acceptance Criteria:

- Given Cmd 06, when chosen with a debtor number and type filled in, then
  controller SPM689CL is called with the number and type and the AR
  enquiry runs (BR-015).
- SPM689CL prepares work-file members for the session and cleans them up
  afterwards; it performs no access check of its own, so access rides on
  the calling session and IBM i object authority (BR-015).
- The AR enquiry screens themselves belong to SPM689 and are documented in
  that module's own set; this module documents only the hand-off.

Business Rules Covered: BR-015

### US-012 | Let the Batch Listing Run after a Committed Write-off

As a finance supervisor
I want the write-off listing to be produced automatically after a
write-off is committed
So that finance gets an up-to-date bad-debt report without running it by
hand.

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the user exits the screen program with a committed write-off
  (exit key 'KG'), when control returns to the controller, then batch job
  SPM699JQ is submitted -- job name SPM698CL -- to the job queue resolved
  from menu control option 8228, with two blank date parameters
  (BR-014).
- Given the user exits without committing (exit key 'KA'), then no batch
  job is submitted and the controller ends (BR-014).
- What SPM699JQ does with the blank date range is Unable to determine from
  source code (program not staged).

Business Rules Covered: BR-014

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SPM699JQ not staged | The batch listing engine cannot be documented or verified; both submission paths (entry module exit and print companion) depend on it | US-010, US-012 |
| No approval step | The write-off posts on Cmd 08 with no second-person approval inside this module | US-008 |
| Active-class rule | Active students cannot be written off here; the rule reads every class record of the student | US-002 |
| Voided details | Outstanding amounts sitting only on voided details block the write-off entirely | US-006 |
| Companion utilities missing | SPM689CL's work-file utilities (member get/add/zap) are not found in the source mirror | US-011 |
| Store number source | Store number now comes from the invoice header; the class-master derivation is commented out (2004 change) | US-009 |

## Considerations for Modernisation

1. Stage and document SPM699JQ so the batch listing is testable.
2. Replace exact-equality amount controls with a tolerance policy plus an
   override with reason, if the business wants partial write-offs.
3. Persist the component-level split of each written-off item on the log
   record so reversals and analysis do not need to re-derive it.
4. Add a reversal transaction path for wrongly committed write-offs (none
   is staged -- Unable to determine from source code).
5. Separate the posting service from the 817-line screen program.
