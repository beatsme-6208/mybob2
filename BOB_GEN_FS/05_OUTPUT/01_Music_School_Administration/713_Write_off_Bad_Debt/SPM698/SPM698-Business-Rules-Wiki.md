# Write-off Bad Debt

## Business Rules Wiki (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This Business Rules Wiki describes the Write-off Bad Debt module
(menu S713: controller program SPM698CL, interactive program SPM698,
display file SPM698FM) in plain business language. It is one of four module
documents; the companion documents are the User Stories, the ERD, and the
Complete Functional Specification (which embeds this wiki in full).

The module writes off outstanding (unpaid) invoice balances of a student or
a non-student payer when the money is judged irrecoverable. An authorized
school user identifies the debtor (student number or payer number, with
look-up searches for both), picks a write-off reason code, and keys the
total amount to be written off. The program then lists every outstanding
invoice item for that debtor, allocates the entered total across the items,
and -- after an explicit two-step confirmation -- posts the write-off:
invoice detail and header balances are reduced, the invoice status is set
when fully written off, a school transaction record, a payment transaction
record and a write-off detail log record are created, and every change is
stamped with date, time and the signed-in user. When the user leaves the
program with a write-off committed, the controller submits batch job
SPM699JQ (the write-off listing report engine) to the job queue named by
the menu control. SPM699JQ is not staged; its internals are
Unable to determine from source code.

Source basis: staged members SPM698CL.CLP (50 lines), SPM698.RPG (817
lines), SPM698FM.DSPF (194 lines) in
01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt, plus the two companion programs
the module calls: SPM700CL/SPM700 (Print Write-Off listing, staged in
01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing) and SPM689CL/SPM689
(Student AR enquiry, staged in 01_SOURCE_FILE\SPM689_Student_AR_Enquiry).
No live system access was used; wherever the staged source cannot prove a
behaviour, the statement reads exactly "Unable to determine from source
code."

Note on the staged RPG member: the sequence-number area (columns 1-6)
carries house change markers; a line is a comment only when column 7 is
'*'. Ground truth verified for SPM698.RPG: 817 lines, 137 comment lines
(column 7 = '*'), 0 commented-out code lines (column 7 = '-'). Lines whose
columns 1-6 carry a change marker with a blank column 7 are ACTIVE code and
are treated as such throughout these documents. A small block of former
store-number derivation through the class master is marked '*' in the
source (see Known Gaps and BR-012).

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

The Write-off Bad Debt menu option clears outstanding receivables that the
school has given up collecting. Debtors come in two types, and the module
handles both from one screen:

- a Student (type 1) -- identified by student number; and
- a Non-Student payer (type 0) -- identified by payer number.

The user opens the Outstanding Write-Off screen, finds the debtor with the
student search (Cmd 03) or the payer search (Cmd 04), or keys the number
directly, selects the write-off reason code (Cmd 02 opens the reason code
search), and keys the write-off total. On acceptance the program loads a
list screen (SPM698-2) showing every outstanding invoice item for that
debtor -- school number, class number, item type, item code, description,
year/month, outstanding amount and the allocated write-off amount per item.
Items whose invoice detail already carries an accumulated void amount are
shown highlighted and are NOT allocated; a debtor whose outstanding balance
exists only on such voided details is rejected outright. The per-item
write-off amounts must add up exactly to the entered total, and each item's
allocation must equal its outstanding amount. Cmd 07 (Accept) only arms the
transaction; Cmd 08 (Confirm) executes it. Cmd 05 opens the Print
Write-Off listing (companion controller SPM700CL) and Cmd 06 opens the
Student AR enquiry (companion controller SPM689CL) for the current debtor.

| Program | Type | Purpose |
|---|---|---|
| SPM698CL | CL controller | look up the batch job queue via menu control (option 8228); run the school user access check (SGM580, group 'SCH', program 'SPM698'); run the screen program with the user's internal number; on exit with a committed write-off, submit batch job SPM699JQ |
| SPM698 | Interactive RPG | the whole write-off transaction: debtor identification and validation, outstanding item list with amount allocation, two-step confirmation, posting of invoice updates and transaction/log records |
| SPM698FM | Display file | screen SPM698-1 (entry: debtor, reason, total) and screen SPM698-2 (outstanding item list, per-item write-off amounts, Accept/Confirm) |
| SPM700CL / SPM700 | Print listing controller and report program (Cmd 05) | own access check for 'SPM700', selection screen, then submit batch report job SPM699JQ with the chosen date range and optional schedule date/time; announce via MSGJOBQ. Staged in 01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing |
| SPM689CL / SPM689 | Student AR enquiry controller and program (Cmd 06) | work-file member override, then the AR enquiry screen for the current student/payer number and type. Staged in 01_SOURCE_FILE\SPM689_Student_AR_Enquiry |
| SPM699JQ | Batch report engine (submitted, not called) | produces the Write-off Bad Debt listing in batch. Source NOT staged: behaviour is Unable to determine from source code |
| SGM504 | Sub-program (Cmd 02) | reason code search; returns the chosen reason code. Staged in _SUBPROGRAMS (full source) |
| SST501 | Sub-program (Cmd 03) | common student search; returns the student number. Staged in _SUBPROGRAMS (full source) |
| SPM512 | Sub-program (Cmd 04) | payer search; returns the payer number. Available (SCSRC per _SUBPROGRAMS README); not staged locally, interface documented from the call |
| SST508 | Shared utility | concatenate first/last/other name parts into the 40-character display name. Available (MMSRC) |
| TBLF03 / TBLF04 | Shared utilities | debtor type table default lookup and validation ('STTYPE' table). Available (MMSRC) |
| DAT507 / DAT508 | Shared utilities | system date retrieval and date format conversion. Available (CTLSRC) |
| MENU16 | Menu control utility | option value 8228 returns the name of the job queue used for the batch submission. Available (CTLSRC) |
| SGM580 | Access check utility | school user authority check for group 'SCH'. Available (_SUBPROGRAMS, full source) |

The module performs updates to three invoice files and creates records in
three transaction/log files; it is a true update module, not a select-only
screen.

## 2. How to Access This Module

This module is offered as menu option "Write-off Bad Debt" (S No 713) in
the Music School Administration menu. Entry is protected by the standard
school-user access check (user group 'SCH', minimum access level 1, program
name 'SPM698' -- the program's own name, no quirk); a user who fails the
check never sees the screen.

At start-up the controller asks menu control (option value 8228) for the
name of the job queue that the batch report submission will use later. The
interactive session itself runs in the user's own job; the only batch job
submitted is SPM699JQ, and only when the user leaves the screen program
with a write-off committed (see BR-014).

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 713) | (option number not confirmed from source) | SPM698CL |

## 3. User Stories

Full stories (with acceptance criteria) are in SPM698-User-Stories.md.

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Open the Write-off Bad Debt Screen under Access Control | P0 | BR-001, BR-002 |
| US-002 | Identify a Student Debtor | P0 | BR-003, BR-004, BR-005 |
| US-003 | Identify a Non-Student Payer Debtor | P0 | BR-003, BR-004 |
| US-004 | Choose the Write-off Reason Code | P0 | BR-006 |
| US-005 | Key the Write-off Total | P0 | BR-007 |
| US-006 | Review the Outstanding Item List | P1 | BR-008, BR-009 |
| US-007 | Trust the Amount Checks | P0 | BR-007, BR-010 |
| US-008 | Confirm in Two Steps | P0 | BR-011 |
| US-009 | Post the Write-off with Full Audit Trail | P0 | BR-012, BR-013 |
| US-010 | Print the Write-off Listing | P2 | BR-015 |
| US-011 | Enquire the Debtor's AR Position | P2 | BR-015 |
| US-012 | Let the Batch Listing Run after a Committed Write-off | P1 | BR-014 |

## 4. Business Rules

### BR-001: Entry is allowed only to authorized school users

The controller retrieves the signed-in AS/400 user ID and runs the standard
school-user access check with user group 'SCH', minimum access level 1 and
program name 'SPM698'. If the check does not return OK, the controller ends
immediately: no screen, no write-off, and no message raised by the
controller itself (the failure presentation is the shared check program's
own). The user's internal number returned by the check is passed to the
screen program and stamps every posted record.

Source: SPM698CL.CLP -- RTVUSRPRF then CALL SGM580 with 'SCH', MINLVL 1,
PRGNM 'SPM698'; CANCOD other than OK goes to end of program.

### BR-002: The batch job queue is looked up at start-up

Before the access check, the controller asks menu control (option value
8228) for the job queue name and keeps it for the batch submission that may
happen after the interactive session (BR-014). If the user never commits a
write-off, the queue name is simply unused.

Source: SPM698CL.CLP -- CHGVAR 8228, CALL MENU16, JOBQ := returned name.

### BR-003: The debtor is a student or a non-student payer, and both the number and the type are required

The entry screen carries a Student/Payer number and a Student/Payer type.
Type '1' means student, type '0' means non-student payer. The number and
the type are both mandatory; entering '?' in the type field fills in the
default value held in the shared type table ('STTYPE'). A type that is not
valid in that table is rejected.

Source: SPM698.RPG -- validation block on screen SPM698-1: number
mandatory, type mandatory, '?' pulls the table default, invalid type error.

### BR-004: The debtor number is verified against the right master for its type

A student number must exist in the student master; a payer number must
exist in the non-student payer master. Either lookup can be performed with
the built-in search commands (Cmd 03 student search, Cmd 04 payer search),
which fill the number and set the type automatically. The display name
shown beside the number is assembled from the master record's name parts.

Source: SPM698.RPG -- type 1 chains the student master, type 0 chains the
payer master; Cmd 03 calls the student search, Cmd 04 calls the payer
search; name assembly uses the shared name concatenation utility.

### BR-005: A student whose class has not ended cannot be written off

After a student number is verified, the program reads the student's class
records. If any class record carries no end date -- that is, the class is
still active -- the write-off is blocked with the message "Student class is
active. Not allow to write-off O/S." Write-off is therefore only possible
for students whose classes have all ended.

Source: SPM698.RPG -- set-get/read loop over the student master by student
number; a zero class end date raises the active-class error and returns to
the entry screen.

### BR-006: A valid write-off reason code is mandatory

The user must enter a write-off reason code (Cmd 02 opens the reason code
search, which selects from the shared reason master under reason table
'SWFRSN'). The entered code must exist in the reason master; its
description is displayed back to the user.

Source: SPM698.RPG -- Cmd 02 calls the reason search sub-program; entry
validation chains the reason master and rejects a missing or unknown code.

### BR-007: The write-off total is mandatory and must equal the outstanding total exactly

The write-off amount is mandatory. After the outstanding item list is
built, the total of the outstanding amounts found for the debtor must be
exactly equal to the entered write-off total; if the outstanding total is
less than the write-off total, or the two do not match, the program rejects
the entry and returns to the entry screen. A debtor with no outstanding
invoice records at all is told to check the number.

Source: SPM698.RPG -- list-load checks: outstanding total not equal to
write-off total raises the mismatch error; zero outstanding raises the
does-not-exist error; outstanding less than write-off raises the
less-than error.

### BR-008: Every outstanding invoice item of the debtor is listed for review

The program reads the invoice header keyed view for the student/payer
number and type, then the invoice details of each header. Every detail with
a positive outstanding balance becomes a row of list screen SPM698-2,
showing school number (taken from the invoice header), class number, item
type, item code, item description (from the course unit master), year and
month, outstanding amount (balance plus GST balance) and the write-off
amount allocated to that item. The allocation walks the items in order and
fills each item's outstanding amount until the entered total is exhausted.

Source: SPM698.RPG -- list-load subroutine: header read by the
student/payer key, detail read by invoice number, per-item amount build and
allocation against the remaining total.

### BR-009: Items with accumulated void amounts are highlighted and never allocated

If an invoice detail already carries a void amount (from a previous void),
that detail is marked as a void record and shown highlighted on the list
screen; no write-off amount is allocated to it. If outstanding balances
exist but every one of them sits on such voided details, so that nothing
can be allocated, the program rejects the session with "Invoice rec was
voided previously not allow to process." This implements the 2004 and 2007
change directives: records with void amounts must not be written off, and
void amounts accumulate on the detail.

Source: SPM698.RPG -- list-load subroutine: a positive void amount sets the
void flag and skips allocation; the zero-allocated-with-outstanding check
raises the voided-previously error.

### BR-010: Per-item write-off amounts must match the outstanding amounts exactly

On the list screen the user may review or change each item's allocated
write-off amount. Every entry pass over the list re-validates it: an item
allocation that is less than its outstanding amount raises "Outstanding
amount is less than Write-Off amount."; an allocation that differs from the
outstanding amount raises "Outstanding amount MUST BE same as
Write-Off amount."; and if the per-item amounts do not add up to the
entered write-off total, "Total amount of write-off not equal write-off
total amount." is raised. A void-flagged item whose allocation is less than
its outstanding amount is caught by the less-than rule.

Source: SPM698.RPG -- list screen validation loop over the subfile rows
before the Accept/Confirm commands are honoured.

### BR-011: The write-off is a two-step transaction: Accept then Confirm

Pressing Cmd 07 (Accept) on the list screen does not post anything: it only
arms the transaction and displays "Please press F8=Confirm to confirm your
txn." The actual posting happens only on Cmd 08 (Confirm). Pressing Cmd 01
returns to the entry screen at any time without posting.

Source: SPM698.RPG -- Cmd 07 block sets the armed flag and shows the
confirm prompt; the posting block runs only under Cmd 08.

### BR-012: Confirming posts invoice updates, transaction records and the write-off detail log

For each list item with a positive write-off allocation, the program:

- splits the allocation across the item's fee components (tuition,
  facility, miscellaneous, additional, discount and GST). If the allocation
  covers the whole item amount, the item's own component amounts are used;
  otherwise each component is pro-rated by the allocation-to-item ratio,
  filled in the order tuition, facility, miscellaneous, additional, capped
  by the remaining amount, with GST computed first and discount pro-rated;
- updates the invoice detail: accumulated void amount and GST-void amount
  are increased by the ex-GST and GST parts of the allocation, the reason
  code is stored, the outstanding balances are reduced, and the detail
  status is set to 'F' (written off) when the allocation exactly cleared
  the remaining balance and GST balance;
- writes a write-off detail log record (source code 52, status 'F')
  carrying the invoice number, detail sequence (with a new sequence suffix
  chosen from the existing log records for that invoice/detail), the
  ex-GST and GST amounts, the reason code, and date/time/user;
- creates a school transaction record (transaction type 50, "BD/AR",
  negative amounts, description "INV #" plus the invoice number, reference
  set to the debtor number, store number taken from the invoice header) and
  a payment transaction record (source code 52, "52-Write Off O/S",
  negative amounts, class number and year/month, general-ledger flag 'X'
  when the item's year/month is not after the current system year/month).

After all items, the invoice header is updated: its balances are reduced by
the amounts written off against it, the status is set to 'F' when the whole
header amount was written off, otherwise to 'C' when both balances reached
zero. The store number used in the records comes from the invoice header --
the former derivation through the class master is commented out in the
source (change of 2004-06-08).

Source: SPM698.RPG -- confirm processing block: per-item component split,
detail update, log record write, school and payment transaction writes,
header finalisation; store number assignment from the invoice header field.

### BR-013: Every posted change is stamped with date, time and user

All updates and all created records carry the system date (century
inclusive), the current time and the signed-in user's internal number
(returned by the access check). A failure to write a transaction or log
record ends the program immediately (with the error presentation of the
file operation itself).

Source: SPM698.RPG -- date utilities at start; date/time/user moves on the
header update, detail update, log record and both transaction records;
write-failure branches goto end of program.

### BR-014: A committed write-off triggers a batch listing job on exit

The screen program returns a two-character exit key to the controller:
'KG' when a write-off was committed during the session, 'KA' when the user
left without committing. If the key is 'KA', the controller ends.
Otherwise the controller submits batch job SPM699JQ -- job name SPM698CL --
to the job queue found at start-up, passing two date parameters that are
always blank in this path. What SPM699JQ does with blank dates is
Unable to determine from source code (program not staged). This matches the
2008-03-25 change note "Print report after user exit the program."

Source: SPM698CL.CLP -- after CALL SPM698, key 'KA' ends the controller;
the ELSE branch submits SBMJOB CMD(CALL PGM(SPM699JQ) PARM(blank blank))
JOB(SPM698CL) JOBQ(queue from menu control).

### BR-015: The companion enquiries and prints run under their own controls

Cmd 05 (Print Write-Off) calls controller SPM700CL, which runs its own
access check for program 'SPM700', presents the print selection, and on
exit submits batch job SPM699JQ -- job name SPM699JQ -- with the chosen
from/to dates, optionally scheduled for a future date and time, then
announces the submission through the job-queue message utility. Cmd 06
(Student O/S enquiry) calls controller SPM689CL with the current debtor
number and type; that controller only prepares work-file members and runs
the AR enquiry program -- it contains no access check of its own, so access
to it rides on the caller and IBM i object authority.

Source: SPM698.RPG -- Cmd 05 calls SPM700CL, Cmd 06 calls SPM689CL with
number and type; SPM700CL.CLP -- SGM580 for 'SPM700', MENU16 8228, SBMJOB
SPM699JQ with dates and optional schedule, MSGJOBQ; SPM689CL.clp -- work
file overrides then CALL SPM689, no auth call.

## 5. Process Flow

Numbered walkthrough (Figure 1 below):

1. The user opens menu option "Write-off Bad Debt"; controller SPM698CL
   looks up the batch job queue via menu control (option 8228).
2. The controller runs the school user access check (SGM580, 'SCH',
   program 'SPM698'); on failure it ends without a screen.
3. The screen program opens. Date utilities fill the screen date; the
   debtor type defaults to Student and the type table supplies its
   description.
4. The user identifies the debtor: student search (Cmd 03) or payer search
   (Cmd 04), or types the number and type directly. The reason code can be
   chosen with the reason search (Cmd 02).
5. On acceptance the program validates number, type, class-ended status,
   reason code and write-off total, then loads the outstanding item list
   (SPM698-2) with the amount allocation.
6. Validation of the loaded list runs: outstanding total must equal the
   write-off total; voided-only debtors are rejected; nothing outstanding
   is rejected.
7. The user reviews or adjusts per-item amounts. Cmd 07 (Accept) arms the
   transaction and asks for confirmation; Cmd 08 (Confirm) executes it.
8. Confirming posts: invoice detail and header updates, school transaction
   record, payment transaction record, write-off detail log record -- all
   stamped with date, time and user. The program returns to the entry
   screen with a fresh load.
9. Cmd 01 (Return) ends the screen program, handing the exit key to the
   controller.
10. The controller ends when the key is 'KA' (nothing committed);
    otherwise it submits batch job SPM699JQ to the job queue found in
    step 1.

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu option Write-off Bad Debt] --> B[Controller SPM698CL]
    B --> C[Look up batch job queue via menu control option 8228]
    C --> D[School user access check SGM580 group SCH program SPM698]
    D --> E{Access check returned OK}
    E -- no --> Z[End without any screen]
    E -- yes --> F[Open Outstanding Write-Off entry screen SPM698-1]
    F --> G[Identify student or payer debtor and reason code and write-off total]
    G --> H{Entry validation passed}
    H -- no --> F
    H -- yes --> I[Load outstanding invoice item list SPM698-2 and allocate amounts]
    I --> J{Outstanding total matches write-off total and no void-only block}
    J -- no --> F
    J -- yes --> K[Cmd 07 Accept arms the transaction and asks for confirmation]
    K --> L[Cmd 08 Confirm executes the write-off]
    L --> M[Update invoice detail and header, write school and payment transaction records and the write-off detail log]
    M --> N[Return to entry screen with exit key KG]
    N --> O{User exit key}
    O -- KG committed --> P[Submit batch job SPM699JQ to the menu job queue]
    O -- KA not committed --> Q[End without batch submission]
```

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Access check | User in group 'SCH' with sufficient level for 'SPM698' | Controller ends; no screen |
| Debtor number required | Student/Payer number not zero | "Please enter student/payer number." |
| Type required | Student/Payer type not blank | "Student/Payer type must be entered." |
| Type valid | Type accepted by the shared type table | "Student/Payer Type is not valid." |
| Student exists | Type 1 and number found in student master | "Student #  is not valid." |
| Class ended | No student class record without an end date | "Student class is active. Not allow to write-off O/S." |
| Payer exists | Type 0 and number found in payer master | "Payer # is not valid." |
| Reason required | Write-off reason code not zero | "Write-Off reason code must be entered." |
| Reason valid | Code found in reason master | "Write-Off reason code is not valid." |
| Amount required | Write-off amount not zero | "Write-Off amount must be entered." |
| Invoice records exist | At least one outstanding detail found | "Invoice rec for student/payer does not exist.Pls check." |
| Void-only rejected | Outstanding exists but all of it sits on voided details | "Invoice rec was voided previously not allow to process." |
| Outstanding covers the total | Outstanding total not less than write-off total | "Outstanding total is less than Write-Off total amount." |
| Totals match exactly | Outstanding total equals write-off total | "Outstanding total MUST BE same as Write-Off total." |
| Per-item amounts match | Each item allocation equals its outstanding amount | "Outstanding amount is less than Write-Off amount." or "Outstanding amount MUST BE same as Write-Off amount." |
| List totals match | Sum of per-item allocations equals entered total | "Total amount of write-off not equal write-off total amount." |
| Confirmation | Cmd 08 pressed to post | "Please press F8=Confirm to confirm your txn." shown on Cmd 07 alone |

## 7. Data Entities

| Business Entity | Physical File | Role in this module |
|---|---|---|
| Student master | SSTMTM | student existence, name parts, class end-date (active-class) check |
| Payer master | SPMPAY | non-student payer existence and name parts |
| Write-off reason master | SGMRSN | reason code descriptions (table 'SWFRSN') |
| Invoice header | SPMIVH (keyed view SPMIVHL1) | debtor's invoices: balances, GST balance, amount, status, store, class, rate; updated by the write-off |
| Invoice detail | SPMIVD | outstanding items per invoice: balances, void amounts, status, fee components; updated by the write-off |
| Course unit master | SGMCCU | item description and course number for detail items |
| Course type master | SGMCCT | chained for class-type items (result not used in posted values) |
| Store master | TBLSTR | store short description and location for the transaction record |
| School transaction log | SCHAUD | output: BD/AR transaction record per written-off item (type 50) |
| Payment transaction log | SPMAUD | output: write-off payment transaction record per item (source 52) |
| Write-off detail log | SPMIVX | output: one log record per written-off item (source 52, status 'F') |
| Menu control | MENUCTL | control record chained at start |
| Debtor type table | (shared table 'STTYPE' via TBLF03/TBLF04) | type default and validity |

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| MENU16 | SPM698CL (start) | job queue name for option 8228 | Available (CTLSRC) |
| SGM580 | SPM698CL (start) | school user access check, 'SCH', 'SPM698' | Available |
| SPM698 | SPM698CL | the screen program itself | Available (staged here) |
| SPM699JQ | SPM698CL (batch, on committed exit) | write-off listing report engine | Not found -- Unable to determine from source code |
| DAT508 | SPM698 | century-inclusive screen date | Available (CTLSRC) |
| DAT507 | SPM698 | date conversion to the internal format | Available (CTLSRC) |
| TBLF04 | SPM698 | type table value validation/description | Available (MMSRC) |
| TBLF03 | SPM698 | type table default value | Available (MMSRC) |
| SGM504 | SPM698 (Cmd 02) | reason code search ('SWFRSN') | Available (_SUBPROGRAMS, full source) |
| SST501 | SPM698 (Cmd 03) | common student search | Available (_SUBPROGRAMS, full source) |
| SPM512 | SPM698 (Cmd 04) | payer search | Available (SCSRC per _SUBPROGRAMS README; not staged locally) |
| SPM700CL | SPM698 (Cmd 05) | print write-off listing controller | Available (staged in own folder) |
| SPM689CL | SPM698 (Cmd 06) | student AR enquiry controller | Available (staged in own folder) |
| SST508 | SPM698 | name concatenation | Available (MMSRC) |
| SPM700 | SPM700CL (companion) | listing selection/report program | Available (staged in own folder) |
| SPM689 | SPM689CL (companion) | AR enquiry program | Available (staged in own folder) |
| MSGJOBQ | SPM700CL (companion) | announce the batch submission | Available (CTLSRC) |
| MBRGET, ADDMBR, ADDLFMBR, ZAPMBR | SPM689CL (companion) | work-file member prepare/cleanup | Not found (MBRGET/ADDMBR/ZAPMBR per project inventory; ADDLFMBR not found in staging) |

### Database Files Used

| File | Access | Purpose |
|---|---|---|
| MENUCTL | read | control record |
| SSTMTM | read | student master and class records |
| SPMPAY | read | payer master |
| SGMRSN | read | reason master |
| SPMIVHL1 | read (keyed view) | invoice headers by debtor number and type |
| SPMIVH | read and update | invoice header balances and status |
| SPMIVD | read and update | invoice detail balances, void amounts, status |
| SGMCCU | read | course unit descriptions |
| SGMCCT | read | course type (class items) |
| TBLSTR | read | store master |
| SCHAUD | create | school transaction records |
| SPMAUD | create | payment transaction records |
| SPMIVX | read and create | write-off detail log |

## 9. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the module | SGM580 check: group 'SCH', minimum level 1, program 'SPM698' | enforced by the controller; failure ends before any screen |
| Execute a write-off | same session | no second check inside the screen program; the two-step Accept/Confirm is the safeguard |
| Print the listing (Cmd 05) | SPM700CL runs its own SGM580 check for 'SPM700' | the companion controller re-checks access |
| AR enquiry (Cmd 06) | none of its own | SPM689CL has no access check; relies on the caller and IBM i object authority |
| Batch job SPM699JQ | submitted by the controller under the user's submission | job name SPM698CL, queue from menu control 8228 |

Risk note: the write-off posts immediately on Cmd 08 with no further
approval step in this module, and the only authorization gate is the
start-up access check.

## 10. Error Messages

All messages are displayed on the screens (verbatim from the source error
table):

| Message (verbatim) | When Shown |
|---|---|
| Please enter student/payer number. | number left blank/zero on acceptance |
| Student/Payer type must be entered. | type left blank |
| Student/Payer Type is not valid. | type not valid in the type table |
| Student #  is not valid. | student number not in the student master |
| Payer # is not valid. | payer number not in the payer master |
| Student class is active. Not allow to write-off O/S. | a student class record has no end date |
| Write-Off reason code must be entered. | reason code blank/zero |
| Write-Off reason code is not valid. | reason code not in the reason master |
| Please press F8=Confirm to confirm your txn. | Cmd 07 Accept pressed -- posts nothing |
| Invoice rec for student/payer does not exist.Pls check. | no outstanding invoice detail found |
| Write-Off amount must be entered. | write-off total zero |
| Outstanding total is less than Write-Off total amount. | outstanding total below the entered total |
| Total amount of write-off not equal write-off total amount. | per-item allocations do not sum to the entered total |
| Outstanding amount is less than Write-Off amount. | an item allocation below its outstanding amount |
| Invoice rec was voided previously not allow to process. | outstanding balance exists only on voided details |
| Outstanding amount MUST BE same as Write-Off amount. | an item allocation differs from its outstanding amount |
| Outstanding total MUST BE same as Write-Off total. | outstanding total differs from the entered total |

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Batch report engine SPM699JQ | Not staged anywhere in the source mirror; its selection logic, report layout and behaviour with the blank date range passed by SPM698CL cannot be documented: Unable to determine from source code | US-012, US-010 |
| Store number derivation | The former derivation of the store number through the class master is commented out (change of 2004-06-08); the store number now comes from the invoice header. Historical behaviour differences may exist for very old data | US-009 |
| Course type chain result | For class-type items the program chains the course unit and course type masters but the values fetched are not carried into the posted records as far as the source shows; the business meaning of this step is Unable to determine from source code | US-009 |
| No approval step | The write-off posts on Cmd 08 with no second-person approval in this module | US-008, US-009 |
| Companion work-file utilities | SPM689CL relies on MBRGET/ADDMBR/ADDLFMBR/ZAPMBR, which are not found in the source mirror; the AR enquiry hand-off is documented only to the call boundary | US-011 |
| Active-class rule wording | The class check reads "any class record without an end date blocks the write-off"; the exact class record set per student is defined by the student master file layout, which is not staged | US-002 |

## 12. Considerations for Modernisation

1. Stage SPM699JQ (and the print companion's report member) so the batch
   listing behaviour can be documented and re-implemented.
2. The exact-equality rules (outstanding total must equal the write-off
   total; per-item allocations must equal outstanding amounts) are strong
   controls but brittle: any new fee component or partial-void scenario
   needs a matching source change.
3. The component pro-rating (tuition, facility, miscellaneous, additional,
   GST, discount) is implemented with hand-rolled rounding and capping
   logic; a modern implementation should compute the split once, in one
   tested routine, and persist the split on the log record.
4. The two-step Confirm is good practice; consider adding a reversal
   transaction (the posted records are negative-amount entries, which
   suggests reversal by an opposite entry is possible, but no reversal
   program is staged -- Unable to determine from source code).
5. Error table and messages are hard-coded in the program; externalising
   them would allow message maintenance without a recompile.
6. The screen program mixes validation, list building and posting in one
   817-line program; modernisation should separate the posting service
   from the presentation.
