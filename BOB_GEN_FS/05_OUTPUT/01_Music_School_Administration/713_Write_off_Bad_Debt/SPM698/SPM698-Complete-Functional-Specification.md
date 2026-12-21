# SPM698 -- Write-off Bad Debt

## Functional Specification and Logical Design Document

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## Diagram Files

| Figure | File name | Status | Mermaid source location in this doc |
|---|---|---|---|
| Figure 1 -- Process Flow | diagrams/fig1_process_flow.jpg | to be rendered separately | section 5.2 |
| Figure 2 -- Component Graph | diagrams/fig2_component_graph.jpg | to be rendered separately | section 20 |
| Figure 3 -- Call Hierarchy | diagrams/fig3_call_hierarchy.jpg | to be rendered separately | section 19 |
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 12.13 and section 9A |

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

Write-off Bad Debt (menu S713) clears outstanding receivables that the
school has judged irrecoverable. A school administration user identifies a
debtor -- a student or a non-student payer -- selects a write-off reason
code and keys the write-off total. The program lists every outstanding
invoice item for the debtor, allocates the entered total across the items
under strict equality rules, rejects debtors whose outstanding balance sits
only on previously voided invoice details, and -- after an explicit
two-step Accept/Confirm -- posts the write-off: invoice detail and header
balances are reduced, statuses advance to written-off or closed, a school
transaction record (type 50, BD/AR), a payment transaction record (source
52) and a write-off detail log record (source 52, status F) are created,
and every change is stamped with date, time and the signed-in user's
internal number. On exit, if a write-off was committed, the controller
submits batch job SPM699JQ -- the write-off listing report engine -- to
the job queue resolved from menu control option 8228. SPM699JQ is not
staged; its internals are Unable to determine from source code.

### 1.1 Source Files Analyzed

| File | Lines | Role | Staged path |
|---|---|---|---|
| SPM698CL.CLP | 50 | CL controller: job queue lookup, access check, screen program call, batch submission | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt |
| SPM698.RPG | 817 | interactive screen program: validation, list build, posting | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt |
| SPM698FM.DSPF | 194 | display file: screens SPM698-1 and SPM698-2 | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt |
| SPM700CL.CLP / SPM700.RPG / SPM700FM.DSPF | 85 / ~330 / ~120 | companion print controller and report program (Cmd 05) | 01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing |
| SPM689CL.clp / SPM689.rpg / SPM689FM.dspf | 23 / ~1400 / ~230 | companion AR enquiry controller and program (Cmd 06) | 01_SOURCE_FILE\SPM689_Student_AR_Enquiry |
| SPM699JQ | not staged | batch listing report engine | Not found -- Unable to determine from source code |

Column-7 ground truth for SPM698.RPG (measured): 817 lines, 137 comment
lines (column 7 = '*'), 0 commented-out code lines (column 7 = '-').
Change markers in columns 1-6 with a blank column 7 are active code.

### 1.2 Scope

This specification covers the interactive write-off transaction
(controller, screen program, display file) and documents the two companion
hand-offs (print listing, AR enquiry) and the batch submission path to the
extent the staged source proves. It does not cover the internals of
SPM699JQ (not staged), the internals of the search sub-programs beyond
their call interfaces, or the SPM689/SPM700 screen flows beyond the hand-
off boundary.

## 2. Program Overview

### 2.1 SPM698CL.CLP -- controller

A 50-line controller. It (a) asks menu control (option value 8228) for the
name of the job queue to be used for batch submission, (b) retrieves the
signed-in user profile and runs the school user access check SGM580 with
group 'SCH', minimum level 1 and program name 'SPM698' (the program's own
name -- no quirk), ending immediately if the check does not return OK,
(c) calls SPM698 passing the user's internal number and a two-character
command-key return variable, and (d) on return, ends when the key is 'KA'
(nothing committed), otherwise submits batch job SPM699JQ -- job name
SPM698CL -- to the job queue from step (a), passing two date parameters
that are always blank on this path.

### 2.2 SPM698.RPG -- interactive screen program

An 817-line OPM RPG screen program with two screens. Screen SPM698-1
captures the debtor (student or non-student payer), the write-off reason
code and the write-off total, with search commands for student (SST501),
payer (SPM512) and reason code (SGM504), plus hand-offs to the print
controller (SPM700CL, Cmd 05) and the AR enquiry controller (SPM689CL,
Cmd 06). Acceptance validates the entry and loads list screen SPM698-2
with one row per outstanding invoice detail, allocating the entered total
across the items. Cmd 07 arms the transaction; Cmd 08 posts it: the invoice
detail and header are updated, and school transaction (SCHAUD), payment
transaction (SPMAUD) and write-off detail log (SPMIVX) records are created.
All amounts posted are negative. Sub-programs: LDSFLE (load the item list),
INTDTL (clear one list row), GETNAM (assemble the display name), CRTSTX
(create the school transaction record), CRTPTX (create the payment
transaction record).

### 2.3 SPM698FM.DSPF -- display file

Three record formats: SCRN1 (entry screen, title 'SPM698-1', header "Outstanding
Write-Off"), SCRN3/SCRN4 (subfile control and rows for the list screen,
title 'SPM698-2'; eight rows per page), SCRN5 (command line overlay).
Command keys: Cmd 01 = Return, Cmd 02 = Reason Code, Cmd 03 = Search
Student#, Cmd 04 = Search Payer #, Cmd 05 = Print Write-Off, Cmd 06 = Enq
Student O/S, Cmd 07 = Accept, Cmd 08 = Confirm. Void-flagged list rows are
underlined and highlighted by the display file.

### 2.4 Companion members (read for interface completeness)

SPM700CL (Cmd 05 target): own SGM580 check for 'SPM700', print selection
(SPM700FM), then MENU16 job queue lookup and SBMJOB of SPM699JQ with the
chosen from/to dates, optionally scheduled (SCDDATE/SCDTIME), job name
SPM699JQ, followed by MSGJOBQ('SPM699JQ'). SPM689CL (Cmd 06 target):
prepares work-file members (MBRGET/ADDMBR/ADDLFMBR overrides for WRKDBT,
WRKSPM, WRKSPML1), calls SPM689 with the debtor number and type, then
removes the overrides (ZAPMBR). No access check inside SPM689CL.

## 3. Functional Specification

### 3.1 Controller start-up

1. Menu control (option 8228) returns the batch job queue name.
2. The signed-in user profile is retrieved and passed to SGM580 with group
   'SCH', minimum level 1, program 'SPM698'. Failure to return OK ends the
   controller immediately -- no screen, no message from the controller.
3. The user's internal number (returned by the check) is passed to SPM698
   as the stamping identity for all posted records.

### 3.2 Entry screen SPM698-1

- The screen date is filled by the date utility; the debtor type defaults
  to Student ('1') with its description fetched from the shared type table.
- Cmd 02 opens the reason code search (SGM504, table 'SWFRSN'); the chosen
  code's description is read back from the reason master.
- Cmd 03 opens the student search (SST501); Cmd 04 opens the payer search
  (SPM512). A returned number fills the field and sets the type
  automatically; the display name is assembled from the master record.
- Cmd 05 calls the print controller SPM700CL; Cmd 06 calls the AR enquiry
  controller SPM689CL with the current number and type.
- On acceptance, the entry is validated (see section 10): number required,
  type required and valid, student/payer existence by type, class-ended
  check for students, reason code required and valid, write-off amount
  required.

### 3.3 Outstanding item list (screen SPM698-2)

The load routine (LDSFLE) reads the invoice header keyed view by debtor
number and type, then the invoice details of each header. Every detail
with a positive outstanding balance becomes a list row: school number
(from the invoice header), class number, item type, item code, description
(from the course unit master), year/month, outstanding amount (balance plus
GST balance) and the write-off amount allocated to the row. Allocation
walks the rows in read order, filling each row's outstanding amount until
the entered total is exhausted. Details carrying an accumulated void amount
are flagged as void rows: they are highlighted and receive no allocation.
After the load: if the outstanding total does not equal the write-off
total, the mismatch error is raised; if outstanding details exist but
nothing could be allocated (all on voided details), the
"previously voided" error is raised; if nothing outstanding exists, the
"does not exist" error is raised; if the outstanding total is below the
write-off total, the less-than error is raised.

### 3.4 List validation on every entry pass

Each entry pass over the list re-validates per-row allocations: an
allocation below the row's outstanding amount raises the less-than error;
an allocation differing from the outstanding amount raises the
must-be-same error; the sum of allocations must equal the entered total or
the list-total error is raised. Cmd 01 returns to the entry screen; Cmd 07
(Accept) arms the transaction and shows "Please press F8=Confirm to confirm
your txn."; Cmd 08 (Confirm) posts.

### 3.5 Posting (Cmd 08 Confirm)

For each list row with a positive allocation, the program splits the
allocation across the item's fee components: when the allocation covers the
whole item amount, the item's own component amounts are used; otherwise the
ratio allocation-to-item drives a pro-rating that fills tuition, facility,
miscellaneous and additional in that order (each capped by the remaining
amount), with GST computed first and discount pro-rated separately. Then:

1. The invoice detail is updated: void amount and GST-void amount are
   increased by the ex-GST and GST parts, the reason code is stored, the
   outstanding balances are reduced, and the detail status becomes 'F' when
   the allocation exactly cleared balance and GST balance.
2. A write-off detail log record is created in SPMIVX (source 52, status
   'F', amounts, reason, date/time/user), with the log sequence chosen as
   the next free suffix for the invoice/detail pair.
3. A school transaction record is created in SCHAUD (type 50 BD/AR,
   negative cost and return amounts, description "INV #" plus the invoice
   number, reference = debtor number, store from the invoice header,
   century flag for years 2000+).
4. A payment transaction record is created in SPMAUD (source 52, negative
   components, class number and year/month, general-ledger flag 'X' when
   the item year/month is not after the current system year/month, audit
   stamping).
5. When the invoice number changes between rows, or after the last row,
   the invoice header is updated: balances reduced by the amounts written
   off against it; status 'F' when the whole header amount was written off,
   otherwise 'C' when both balances reach zero; date/time/user stamping.

A failure to write a transaction or log record ends the program
immediately. After posting, the session exit key is set to 'KG' (committed)
and the entry screen reloads with fresh data.

### 3.6 Exit and batch submission

Cmd 01 ends the screen program, returning 'KG' (a write-off was committed
this session) or 'KA' (nothing committed). The controller ends on 'KA';
otherwise it submits SBMJOB CMD(CALL PGM(SPM699JQ) PARM(blank blank)) with
job name SPM698CL to the job queue resolved at start-up. What SPM699JQ
does is Unable to determine from source code (not staged).

## 4. Logical Application Structure

| Component | Kind | Responsibility |
|---|---|---|
| SPM698CL | CL controller | job queue lookup, access gate, call wiring, batch submission |
| SPM698 mainline | RPG cycle | screen loop, command-key dispatch, validation, posting |
| LDSFLE | subroutine | outstanding item list build and allocation |
| INTDTL | subroutine | clear one list row before loading |
| GETNAM | subroutine | assemble the 40-character display name via SST508 |
| CRTSTX | subroutine | create the SCHAUD school transaction record |
| CRTPTX | subroutine | create the SPMAUD payment transaction record |
| SCRN1 / SCRN3+SCRN4 / SCRN5 | display formats | entry screen, list subfile, command line |

Key structures used: debtor key (number + type) for the header view;
reason key (table name + code) for the reason master; invoice key (invoice
number + detail sequence) for details; log key (invoice number + detail
sequence + log sequence) for the SPMIVX sequence search.

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

1. Controller start-up: job queue lookup, access check, call SPM698.
2. Entry screen: identify debtor (search or key), reason code, total.
3. Validation, then list build with allocation and void protection.
4. List validation on each pass; Cmd 07 arms, Cmd 08 posts.
5. Posting: detail update, log record, school and payment transaction
   records, header update.
6. Exit: 'KG' triggers batch submission of SPM699JQ; 'KA' ends quietly.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| Decision Point | Test | Outcome |
|---|---|---|
| Access gate | SGM580 cancel code = OK | yes: run screen program; no: end controller |
| Debtor type | type '1' student / '0' payer / '?' default from type table | unknown type rejected |
| Existence | student master chain / payer master chain | miss: "not valid" error |
| Class gate | any student class record without end date | yes: active-class error, block |
| Reason | code present and in reason master | miss: reason errors |
| Amount | total non-zero | zero: amount-required error |
| List totals | outstanding total vs write-off total | unequal: mismatch or less-than error |
| Void protection | outstanding exists but allocated = 0 | yes: previously-voided error |
| Per-row amounts | each allocation vs outstanding amount | unequal: must-be-same error; below: less-than error |
| Command dispatch | Cmd 07 vs Cmd 08 | 07: arm only; 08: post |
| Component split | allocation vs whole item amount | full: item amounts; partial: pro-rate with capping |
| Detail status | allocation exactly clears balance + GST | yes: status F |
| Header status | full amount written off / both balances zero | F / C respectively |
| Exit key | 'KA' vs otherwise | KA: end; otherwise: submit SPM699JQ |

## 7. State Transitions

Invoice detail: outstanding (positive balance) -> written-off (status 'F')
when an allocation exactly clears balance and GST balance; void-flagged
details are blocked from allocation. Void/write-off accumulation fields
increase with every allocation.

Invoice header: balances reduced per write-off; status 'F' when the whole
header amount was written off, else 'C' when both balances reach zero;
otherwise unchanged status.

Write-off detail log: a new record per written-off detail (source 52,
status 'F'), sequence allocated per invoice/detail pair.

Session: entry screen -> list screen -> armed (Accept) -> posted (Confirm)
-> entry screen (reload, exit key 'KG') -> end -> optional batch
submission.

## 8. Business Rules

The full Business Rules Wiki content is embedded verbatim below.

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


## 9. User Stories

The full User Stories document is embedded verbatim below.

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


## 9A. Embedded ERD (Business View)

The full ERD document is embedded verbatim below.

# Write-off Bad Debt

## Entity Relationship Diagram (Business View)

> **Module:** Write-off Bad Debt (SPM698CL / SPM698)
> **System:** Yamaha Music (Asia) AS/400
> **Source Libraries:** BIBASSRC/SCSRC, BIBASSRC/CTLSRC, BIBASSRC/MMSRC (as applicable)
> **Physical Files:** SSTMTM, SPMPAY, SGMRSN, SPMIVH, SPMIVHL1 (keyed view
> over SPMIVH), SPMIVD, SGMCCU, SGMCCT, TBLSTR (all read); SCHAUD, SPMAUD,
> SPMIVX (created); MENUCTL (control record); SPM698FM (display file, not
> an entity)
> **Document Standard:** Business View v2 -- entity names show business terms
> **Version:** 2.0 | December 2026

---

## Table of Contents

1. Entity Overview
2. ERD Diagrams
3. Entity Definitions
4. Relationship Descriptions
5. Key Design Notes
6. Known Gaps and Migration Notes
7. Diagram File Index
8. Version History

## 1. Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| STUDENT | SSTMTM | student number | student existence check, name parts for display, class end-date records that gate the write-off |
| PAYER | SPMPAY | payer number | non-student payer existence check and name parts |
| WRITE_OFF_REASON | SGMRSN | reason table name + reason code | reason catalogue for the write-off; description echoed on screen, code stored on detail and log |
| INVOICE_HEADER | SPMIVH (keyed view SPMIVHL1) | invoice number; view accessed by debtor number + debtor type | the debtor's invoices: balances, GST balance, amount, status, store, class; updated by the write-off |
| INVOICE_DETAIL | SPMIVD | invoice number + detail sequence | outstanding items: balances, void amounts, fee components, status; updated by the write-off |
| COURSE_UNIT | SGMCCU | item code | item description and course number for detail items |
| COURSE_TYPE | SGMCCT | course number | chained for class-type items; fetched values are not carried into posted values |
| STORE | TBLSTR | store number | store description and location for the school transaction record |
| SCHOOL_TRANSACTION_LOG | SCHAUD | created record | output: one BD/AR transaction record per written-off item |
| PAYMENT_TRANSACTION_LOG | SPMAUD | created record | output: one write-off payment transaction record per written-off item |
| WRITE_OFF_DETAIL_LOG | SPMIVX | invoice number + detail sequence + log sequence | output: one write-off log record per written-off item |
| MENU_CONTROL | MENUCTL | control key | control record chained once at start |
| DEBTOR_TYPE_TABLE | shared table 'STTYPE' via TBLF03/TBLF04 | type value | default and validation of the debtor type ('1' student, '0' non-student payer) |

## 2. ERD Diagrams

### Figure 4 -- Entity Relationship Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT ||--o{ INVOICE_HEADER : "the student debtor holds invoices"
    PAYER ||--o{ INVOICE_HEADER : "the payer debtor holds invoices"
    INVOICE_HEADER ||--o{ INVOICE_DETAIL : "contains invoice details"
    INVOICE_DETAIL }o--|| COURSE_UNIT : "item code identifies the course unit"
    COURSE_UNIT }o--|| COURSE_TYPE : "unit belongs to a course type"
    WRITE_OFF_REASON ||--o{ INVOICE_DETAIL : "reason stored on written-off details"
    INVOICE_DETAIL ||--o{ WRITE_OFF_DETAIL_LOG : "each write-off posts one log record"
    WRITE_OFF_REASON ||--o{ WRITE_OFF_DETAIL_LOG : "reason carried on the log record"
    INVOICE_HEADER ||--o{ SCHOOL_TRANSACTION_LOG : "header invoice number heads the transaction record"
    INVOICE_HEADER ||--o{ PAYMENT_TRANSACTION_LOG : "invoice number referenced by the payment record"
    STORE ||--o{ SCHOOL_TRANSACTION_LOG : "store from the invoice header"
    DEBTOR_TYPE_TABLE ||--o{ INVOICE_HEADER : "type value governs the debtor key of the header view"
    MENU_CONTROL ||--o{ WRITE_OFF_DETAIL_LOG : "control record read once per session"

    STUDENT {
        numeric StudentNumber "student number, first key part, matched against the debtor key"
        string FirstName "SSFNAM, name part for display"
        string LastName "SSLNAM, name part for display"
        string OtherName "SSONAM, name part for display"
        date ClassEndDate "SSMCED, zero means the class is still active and blocks the write-off"
    }

    PAYER {
        numeric PayerNumber "payer number, first key part, matched against the debtor key"
        string FirstName "SPFRSM, name part for display"
        string LastName "SPLASM, name part for display"
        string OtherName "SPMMIM, name part for display"
    }

    WRITE_OFF_REASON {
        string ReasonTable "WRSNAM, reason table name, fixed 'SWFRSN' in this module"
        numeric ReasonCode "WWFRSN 3 0, second key part"
        string ReasonDescription "SRSDSC 35A, echoed on the screens"
    }

    INVOICE_HEADER {
        numeric InvoiceNumber "SIHNUM, invoice number, first key part"
        numeric ClassNumber "SCLNUM, class of the invoice, shown on the list"
        numeric Balance "SIHBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIHBGS, outstanding GST balance, reduced by write-offs"
        numeric Amount "SIHAMT, original invoice amount"
        char Status "SIHSTS, set to F written-off or C closed by this module"
        numeric StoreNumber "SIHSTR, store of the invoice, used in the transaction records"
        numeric CustomerCode "SIHCSD, customer or school code carried to the payment record"
        numeric Rate "SIHRAT, rate carried to the payment record"
        char GradeCode "SIHGCD, grade code carried to the payment record"
        date LastUpdateDate "SIHADT, stamped by the write-off"
        time LastUpdateTime "SIHATI, stamped by the write-off"
        numeric LastUpdateUser "SIHAID, internal user number stamped by the write-off"
    }

    INVOICE_DETAIL {
        numeric InvoiceNumber "SIHNUM, first key part"
        numeric DetailSequence "SIDSEQ, second key part"
        numeric Balance "SIDBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIDBGS, outstanding GST balance, reduced by write-offs"
        numeric VoidAmount "SIDVOD, accumulated void amount, blocks further write-off"
        numeric VoidGstAmount "SIDVGS, accumulated void GST amount"
        numeric ReasonCode "SIDVRS, write-off reason stored by this module"
        char Status "SIDSTS, set to F when balance and GST balance are exactly cleared"
        date VoidDate "SIDVDT, stamped by the write-off"
        time VoidTime "SIDVTI, stamped by the write-off"
        numeric VoidUser "SIDVID, internal user number stamped by the write-off"
        numeric Quantity "SIDQTY, units of the item"
        numeric YearMonth "SIDYMN, year and month of the item"
        numeric ItemCode "SIDCOD, course unit item code"
        char ItemType "SIDTYP, item type, C chains the course unit master"
        numeric TuitionAmount "SIDTUT, unit tuition"
        numeric FacilityAmount "SIDFAC, unit facility fee"
        numeric MiscAmount "SIDMSC, unit miscellaneous fee"
        numeric AdditionalAmount "SIDASF, unit additional fee"
        numeric DiscountAmount "SIDDSC, unit discount"
        numeric GstAmount "SIDGST, unit GST"
    }

    COURSE_UNIT {
        numeric ItemCode "item code, chained by the detail item code"
        string ItemDescription "SGUDSC, description shown on the list"
        numeric CourseNumber "SGCNUM, chained onward to the course type master"
    }

    COURSE_TYPE {
        numeric CourseNumber "SGCNUM, chained by the course unit; fetched values are not used in posted records"
    }

    STORE {
        numeric StoreNumber "WTRNUM 3 0, store number from the invoice header"
        string StoreDescription "STRHDO, store head description used for the transaction location"
    }

    SCHOOL_TRANSACTION_LOG {
        string Description "TXNDSC 40A, 'INV #' plus the invoice number"
        string TransactionId "TRMID, carries the invoice number"
        numeric TransactionType "STXTYP, fixed 50 for this module, BD/AR class"
        numeric ItemCode "STITEM, the written-off item"
        numeric CostAmount "STRCST, negative write-off amount ex-GST"
        numeric ReturnAmount "STRRET, negative write-off amount ex-GST"
        numeric DiscountAmount "STDAMT, negative discount part"
        char CenturyFlag "STRCEN, 1 when the system date is year 2000 or later"
        date TransactionDate "STXDAT, system date"
        numeric Quantity "STRQTY, fixed 1"
        string Reference "STRREF, the debtor number"
        numeric PostedBy "STSTNM, internal user number"
    }

    PAYMENT_TRANSACTION_LOG {
        numeric SourceCode "SPASRC, fixed 52 write-off of outstanding"
        numeric GeneralLedger "SPAGLN, carries transaction type 50"
        numeric ItemNumber "SPANUM, the written-off item code"
        numeric ClassNumber "SCLNUM, class of the invoice"
        char GeneralLedgerFlag "SPAGLI, X when the item year-month is not after the current system year-month"
        numeric TuitionAmount "SPATUT, negative ex-GST tuition part"
        numeric FacilityAmount "SPAFAC, negative facility part"
        numeric MiscAmount "SPAMSC, negative miscellaneous part"
        numeric AdditionalAmount "SPAASF, negative additional part"
        numeric DiscountAmount "SPADSC, negative discount part"
        numeric GstAmount "SPAGST, negative GST part"
        numeric InvoiceReference "SPAINM, the invoice number"
        numeric StoreNumber "STRNUM, store of the invoice header"
        numeric Rate "SPARAT, rate from the invoice header"
        char GradeCode "SPAGCD, grade code from the invoice header"
        date CreatedDate "SPACDT, system date"
        time CreatedTime "SPACTI, system time"
        numeric CreatedBy "SPACID, internal user number"
        date AuditedDate "SPAUDT, system date"
        time AuditedTime "SPAUTI, system time"
        numeric AuditedBy "SPAUID, internal user number"
    }

    WRITE_OFF_DETAIL_LOG {
        numeric InvoiceNumber "SIXNUM, invoice of the written-off detail"
        numeric DetailSequence "SIXSEQ, detail sequence"
        numeric LogSequence "SIXDSQ 30, next free suffix for the invoice and detail pair"
        numeric SourceCode "SIXSRC, fixed 52 write-off"
        numeric Amount "SIXAMT, ex-GST part of the allocation"
        numeric GstAmount "SIXGST, GST part of the allocation"
        numeric ReasonCode "SIXRSN, write-off reason"
        char Status "SIXSTS, fixed F written-off"
        date CreatedDate "SIXCDT, system date"
        time CreatedTime "SIXCTI, system time"
        numeric CreatedBy "SIXCID, internal user number"
    }

    MENU_CONTROL {
        string ControlKey "CTLCTR 40A, chained once at start, miss not tested"
    }

    DEBTOR_TYPE_TABLE {
        char TypeValue "STTYPE table value, 1 student or 0 non-student payer"
        string TypeDescription "description fetched by the table utility and echoed on screen"
    }
```

## 3. Entity Definitions

### 3.1 Student (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student Number (WTNUMB / SSTMTM key) | numeric 8 0 | the debtor key for type '1'; verified against this master; also the reference on the transaction record |
| First / Last / Other Name (SSFNAM, SSLNAM, SSONAM) | text | name parts concatenated by the shared utility into the 40-character display name |
| Class End Date (SSMCED) | date | read across the student's class records; a zero value means the class is still active and blocks the write-off |

Note: the file layout is not staged; the program reads this file both by
single chain (existence and name) and by set-get/read loop over all
records with the student number (class check). The exact record structure
is Unable to determine from source code.

### 3.2 Payer (SPMPAY)

| Field | Type | Business meaning |
|---|---|---|
| Payer Number (WTNUMB / SPMPAY key) | numeric 8 0 | the debtor key for type '0'; verified against this master |
| First / Last / Other Name (SPFRSM, SPLASM, SPMMIM) | text | name parts concatenated into the display name |

### 3.3 Write-off Reason (SGMRSN)

| Field | Type | Business meaning |
|---|---|---|
| Reason Table Name (WRSNAM) | text 6 | reason table selector; fixed 'SWFRSN' in this module |
| Reason Code (WWFRSN) | numeric 3 0 | the chosen reason; mandatory and must exist in this master |
| Reason Description (SRSDSC) | text 35 | echoed on both screens after selection or validation |

### 3.4 Invoice Header (SPMIVH, keyed view SPMIVHL1)

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number (SIHNUM / WIHNUM) | numeric 8 0 | invoice identity; heads both transaction records; written on the log record |
| Class Number (SCLNUM / WCLNUM) | numeric 8 0 | class of the invoice; shown on the list and carried to the payment record |
| Balance (SIHBAL) | numeric | outstanding ex-GST balance; reduced by the write-off totals of its details |
| GST Balance (SIHBGS) | numeric | outstanding GST balance; reduced likewise |
| Amount (SIHAMT) | numeric | original amount; compared with the ex-GST written-off total to decide status F |
| Status (SIHSTS) | char 1 | 'F' when the whole header amount was written off, else 'C' when both balances reach zero |
| Store Number (SIHSTR) | numeric | store of the invoice; source of the store number in the posted records (since the 2004 change) |
| Customer Code (SIHCSD), Rate (SIHRAT), Grade Code (SIHGCD) | mixed | carried unchanged to the payment transaction record and list display |
| Last Update Date/Time/User (SIHADT, SIHATI, SIHAID) | date, time, numeric | stamped on every header update |

Note: the keyed view SPMIVHL1 is accessed by debtor number plus debtor
type; the physical key field names of the view are Unable to determine
from source code (layout not staged).

### 3.5 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number + Detail Sequence (SIHNUM, SIDSEQ) | numeric | record identity; the write-off allocates per detail |
| Balance (SIDBAL), GST Balance (SIDBGS) | numeric | outstanding amounts; both must equal the allocation for status F; reduced by the allocation |
| Void Amount (SIDVOD), Void GST Amount (SIDVGS) | numeric | accumulated void amounts; a positive void amount flags the row as void and blocks allocation |
| Reason Code (SIDVRS) | numeric | the write-off reason stored on the detail |
| Status (SIDSTS) | char 1 | 'F' written-off when the allocation exactly cleared balance and GST balance |
| Void Date/Time/User (SIDVDT, SIDVTI, SIDVID) | date, time, numeric | stamped with the write-off date, time and user |
| Quantity (SIDQTY), Year/Month (SIDYMN) | numeric | item units and period; year/month drives the general-ledger flag on the payment record |
| Item Code (SIDCOD), Item Type (SIDTYP) | numeric, char | course unit identity; type 'C' chains the course unit master |
| Unit components (SIDTUT tuition, SIDFAC facility, SIDMSC miscellaneous, SIDASF additional, SIDDSC discount, SIDGST GST) | numeric | fee components; the allocation is split across them by pro-rating |

### 3.6 Course Unit (SGMCCU) and Course Type (SGMCCT)

| Field | Type | Business meaning |
|---|---|---|
| Item Code (SGMCCU key) | numeric | chained by the detail item code |
| Item Description (SGUDSC) | text | shown on the outstanding item list |
| Course Number (SGCNUM) | numeric | chained onward to SGMCCT; the fetched values are not carried into posted records as far as the source shows |

### 3.7 Store (TBLSTR)

| Field | Type | Business meaning |
|---|---|---|
| Store Number (WTRNUM / STRNUM) | numeric 3 0 | store of the invoice header; location on the transaction record |
| Store Head Description (STRHDO) | text | copied to the transaction location when the store exists |

### 3.8 School Transaction Log (SCHAUD) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Transaction Type (STXTYP) | numeric | fixed 50, the BD/AR class for write-offs |
| Description (TXNDSC / STRDSC) | text 40 | "INV #" plus the invoice number |
| Transaction Id (TRMID) | text | carries the invoice number |
| Cost / Return (STRCST, STRRET) | numeric | negative write-off amount ex-GST |
| Discount (STDAMT) | numeric | negative discount part |
| Century Flag (STRCEN) | numeric | 1 when the system date is 2000 or later |
| Date / Quantity / Reference (STXDAT, STRQTY, STRREF) | date, numeric, text | system date; fixed 1; the debtor number |
| Posted By (STSTNM) | text | internal user number from the access check |

### 3.9 Payment Transaction Log (SPMAUD) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Source Code (SPASRC) | numeric | fixed 52, "52-Write Off O/S" |
| General Ledger (SPAGLN) | numeric | carries transaction type 50 |
| Item / Class / Customer code (SPANUM, SCLNUM, SPACSD) | numeric | identity carried from the detail and header |
| Component amounts (SPATUT, SPAFAC, SPAMSC, SPAASF, SPADSC, SPAGST) | numeric | negative split of the allocation across tuition, facility, miscellaneous, additional, discount, GST |
| General Ledger Flag (SPAGLI) | char 1 | 'X' when the item year/month is not after the current system year/month |
| Invoice Reference (SPAINM), Store (STRNUM), Rate (SPARAT), Grade (SPAGCD) | numeric, char | identity from the invoice header |
| Created and Audited Date/Time/User (SPACDT, SPACTI, SPACID, SPAUDT, SPAUTI, SPAUID) | date, time, numeric | double stamping with date, time and user |

### 3.10 Write-off Detail Log (SPMIVX) -- created record

| Field | Type | Business meaning |
|---|---|---|
| Invoice Number + Detail Sequence + Log Sequence (SIXNUM, SIXSEQ, SIXDSQ) | numeric | identity; the log sequence is the next free suffix for the invoice/detail pair, searched through this file |
| Source Code (SIXSRC) | numeric | fixed 52 |
| Amount + GST Amount (SIXAMT, SIXGST) | numeric | ex-GST and GST parts of the allocation |
| Reason Code (SIXRSN) | numeric | the write-off reason |
| Status (SIXSTS) | char 1 | fixed 'F', written-off |
| Created Date/Time/User (SIXCDT, SIXCTI, SIXCID) | date, time, numeric | stamping |

### 3.11 Menu Control (MENUCTL) and Debtor Type Table (STTYPE)

| Field | Type | Business meaning |
|---|---|---|
| Control Key (CTLCTR) | text 40 | chained once at start; a miss is not tested, so it is not a gate |
| Type Value + Description (STTYPE via TBLF03/TBLF04) | char, text | '1' student, '0' non-student payer; supplies the default for '?' and the validity/description shown on screen |

## 4. Relationship Descriptions

1. STUDENT to INVOICE_HEADER: one student debtor owns many invoices; the
   invoice header keyed view is read by debtor number plus type, so the
   view must carry the debtor number and type on the header records.
2. PAYER to INVOICE_HEADER: same relationship for non-student payers; the
   debtor type field keeps students and payers apart inside the same view.
3. INVOICE_HEADER to INVOICE_DETAIL: one invoice contains many details;
   the list load reads details per header by invoice number.
4. INVOICE_DETAIL to COURSE_UNIT: the item code of a detail identifies the
   course unit whose description is displayed; for type 'C' items the
   course number is chained onward to COURSE_TYPE.
5. WRITE_OFF_REASON to INVOICE_DETAIL and WRITE_OFF_DETAIL_LOG: the chosen
   reason code is stored on the written-off detail and on the log record.
6. INVOICE_DETAIL to WRITE_OFF_DETAIL_LOG: each written-off detail
   generates exactly one log record (source 52, status F), sequenced per
   invoice/detail pair.
7. INVOICE_HEADER to SCHOOL_TRANSACTION_LOG and PAYMENT_TRANSACTION_LOG:
   each written-off item generates one record in each log; the invoice
   number heads both records and the store number comes from the header.
8. MENU_CONTROL: read once per session; not a gate and not related to any
   posted record beyond session context.

## 5. Key Design Notes

1. The debtor key is the pair (number, type): the same numeric space can
   hold a student and a payer, and the type field keeps the two apart
   everywhere -- list load, transaction reference and log.
2. Void amounts and write-off amounts share fields on the detail
   (SIDVOD/SIDVGS accumulate both, per the 2004 change note); the void
   flag on a detail blocks further allocation, which is how previously
   voided records are protected.
3. Status transitions: detail status becomes 'F' only on an exact
   full clear of balance and GST balance; header status becomes 'F' when
   the whole header amount was written off, else 'C' when both balances
   reach zero.
4. All posted amounts are negative (cost/return/components multiplied by
   -1), so the transaction files carry write-offs as credit entries.
5. The general-ledger flag on the payment record marks items whose
   year/month is not after the current system year/month.
6. The log sequence on the write-off detail log is derived at runtime by
   searching existing log records for the invoice/detail pair (position
   sentinel 999, else next suffix, else 1) -- the file is its own
   sequence allocator.

## 6. Known Gaps and Migration Notes

1. SSTMTM, SPMPAY, SPMIVH/SPMIVHL1, SPMIVD, SGMCCU, SGMCCT, TBLSTR,
   SCHAUD, SPMAUD and SPMIVX layouts are not staged; field names above are
   the ones the program actually references. Anything beyond that is
   Unable to determine from source code.
2. The physical key fields of the SPMIVHL1 view are Unable to determine
   from source code.
3. SGMCCT chained values (course number result) are not used in posted
   records as far as the source shows; the business meaning of that step
   is Unable to determine from source code.
4. Migration: any replacement of the write-off posting must reproduce the
   negative-amount convention, the shared void/write-off accumulation
   fields, and the exact-clear status rules, or the invoice status
   lifecycle will diverge.

## Diagram File Index

| Figure | File | Source block |
|---|---|---|
| Figure 4 -- ERD | diagrams/fig4_erd.jpg (to be rendered separately) | section 2 of this document |

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | initial Business View v2 ERD from staged SPM698 sources (module S713) |


## 10. Validation Rules

| # | Rule | Field or Condition | Failure Message (verbatim) |
|---|---|---|---|
| 1 | Debtor number required | number not zero | Please enter student/payer number. |
| 2 | Type required | type not blank | Student/Payer type must be entered. |
| 3 | Type valid | type table accepts value | Student/Payer Type is not valid. |
| 4 | Student exists | student master chain | Student #  is not valid. |
| 5 | Payer exists | payer master chain | Payer # is not valid. |
| 6 | Class ended | no class record without end date | Student class is active. Not allow to write-off O/S. |
| 7 | Reason required | reason not zero | Write-Off reason code must be entered. |
| 8 | Reason valid | reason master chain | Write-Off reason code is not valid. |
| 9 | Amount required | total not zero | Write-Off amount must be entered. |
| 10 | Records exist | at least one outstanding detail | Invoice rec for student/payer does not exist.Pls check. |
| 11 | Not void-only | allocated total non-zero when outstanding exists | Invoice rec was voided previously not allow to process. |
| 12 | Total coverage | outstanding total >= write-off total | Outstanding total is less than Write-Off total amount. |
| 13 | Totals equal | outstanding total = write-off total | Outstanding total MUST BE same as Write-Off total. |
| 14 | Row coverage | row allocation >= outstanding | Outstanding amount is less than Write-Off amount. |
| 15 | Row equality | row allocation = outstanding | Outstanding amount MUST BE same as Write-Off amount. |
| 16 | List sum | sum of allocations = total | Total amount of write-off not equal write-off total amount. |
| 17 | Confirmation | Cmd 08 required to post | Please press F8=Confirm to confirm your txn. |

## 11. Business Objects

| Object | Description |
|---|---|
| Write-off session | one debtor + one reason + one total + one committed posting |
| Outstanding item row | one invoice detail with its allocation, void flag and displayed amounts |
| Component split | ex-GST and GST parts of an allocation, split across tuition/facility/miscellaneous/additional/discount/GST |
| Written-off detail | invoice detail with reduced balances, stored reason, advanced status |
| Closed/written-off header | invoice header with reduced balances and advanced status |
| Audit trio | school transaction record + payment transaction record + write-off detail log record per written-off item |

## 12. Database Analysis

### 12.1 SSTMTM (student master)

Read-only here. Single chain for existence and name parts (type '1');
set-get/read loop over all records with the student number for the
class-end-date gate. Layout not staged locally.

### 12.2 SPMPAY (payer master)

Read-only. Chain for existence and name parts (type '0'). Layout not
staged locally.

### 12.3 SGMRSN (reason master)

Read-only. Chained by reason table name ('SWFRSN') + reason code; the
description is echoed on both screens.

### 12.4 SPMIVH / SPMIVHL1 (invoice header and keyed view)

The keyed view is read by debtor number + type to find the debtor's
invoices. The header itself is updated: balances and GST balance reduced
by the written-off amounts, status advanced to 'F' or 'C', date/time/user
stamped. The store, class, rate and grade fields of the header feed the
posted records. View key fields: Unable to determine from source code.

### 12.5 SPMIVD (invoice detail)

Read per header; updated per written-off detail: void amount and GST-void
amount increased, reason stored, balances reduced, status 'F' on exact
full clear, void date/time/user stamped.

### 12.6 SGMCCU / SGMCCT (course unit and course type masters)

SGMCCU read by item code for the description shown on the list. SGMCCT
chained by the course number for type 'C' items; the fetched values are
not carried into posted records as far as the source shows.

### 12.7 TBLSTR (store master)

Read by store number for the store description/location used in the school
transaction record.

### 12.8 SCHAUD (school transaction log -- create)

One record per written-off item: type 50, negative cost/return, discount
part, description "INV #" + invoice number, reference = debtor number,
date, century flag, quantity 1, user.

### 12.9 SPMAUD (payment transaction log -- create)

One record per written-off item: source 52, negative component amounts,
class/year-month, invoice reference, store/rate/grade, general-ledger flag
for non-current periods, created and audited stamps.

### 12.10 SPMIVX (write-off detail log -- read and create)

Read to allocate the next log sequence for an invoice/detail pair; one
record created per written-off item (source 52, status 'F').

### 12.11 MENUCTL (menu control)

Chained once at start with the screen control key; a miss is not tested.

### 12.12 Type table 'STTYPE' (via TBLF03/TBLF04)

Shared table utility: default value for '?' and validity/description of
the debtor type ('1' student, '0' non-student payer).

### 12.13 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    STUDENT ||--o{ INVOICE_HEADER : "the student debtor holds invoices"
    PAYER ||--o{ INVOICE_HEADER : "the payer debtor holds invoices"
    INVOICE_HEADER ||--o{ INVOICE_DETAIL : "contains invoice details"
    INVOICE_DETAIL }o--|| COURSE_UNIT : "item code identifies the course unit"
    COURSE_UNIT }o--|| COURSE_TYPE : "unit belongs to a course type"
    WRITE_OFF_REASON ||--o{ INVOICE_DETAIL : "reason stored on written-off details"
    INVOICE_DETAIL ||--o{ WRITE_OFF_DETAIL_LOG : "each write-off posts one log record"
    WRITE_OFF_REASON ||--o{ WRITE_OFF_DETAIL_LOG : "reason carried on the log record"
    INVOICE_HEADER ||--o{ SCHOOL_TRANSACTION_LOG : "header invoice number heads the transaction record"
    INVOICE_HEADER ||--o{ PAYMENT_TRANSACTION_LOG : "invoice number referenced by the payment record"
    STORE ||--o{ SCHOOL_TRANSACTION_LOG : "store from the invoice header"
    DEBTOR_TYPE_TABLE ||--o{ INVOICE_HEADER : "type value governs the debtor key of the header view"
    MENU_CONTROL ||--o{ WRITE_OFF_DETAIL_LOG : "control record read once per session"

    STUDENT {
        numeric StudentNumber "student number, first key part, matched against the debtor key"
        string FirstName "SSFNAM, name part for display"
        string LastName "SSLNAM, name part for display"
        string OtherName "SSONAM, name part for display"
        date ClassEndDate "SSMCED, zero means the class is still active and blocks the write-off"
    }

    PAYER {
        numeric PayerNumber "payer number, first key part, matched against the debtor key"
        string FirstName "SPFRSM, name part for display"
        string LastName "SPLASM, name part for display"
        string OtherName "SPMMIM, name part for display"
    }

    WRITE_OFF_REASON {
        string ReasonTable "WRSNAM, reason table name, fixed 'SWFRSN' in this module"
        numeric ReasonCode "WWFRSN 3 0, second key part"
        string ReasonDescription "SRSDSC 35A, echoed on the screens"
    }

    INVOICE_HEADER {
        numeric InvoiceNumber "SIHNUM, invoice number, first key part"
        numeric ClassNumber "SCLNUM, class of the invoice, shown on the list"
        numeric Balance "SIHBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIHBGS, outstanding GST balance, reduced by write-offs"
        numeric Amount "SIHAMT, original invoice amount"
        char Status "SIHSTS, set to F written-off or C closed by this module"
        numeric StoreNumber "SIHSTR, store of the invoice, used in the transaction records"
        numeric CustomerCode "SIHCSD, customer or school code carried to the payment record"
        numeric Rate "SIHRAT, rate carried to the payment record"
        char GradeCode "SIHGCD, grade code carried to the payment record"
        date LastUpdateDate "SIHADT, stamped by the write-off"
        time LastUpdateTime "SIHATI, stamped by the write-off"
        numeric LastUpdateUser "SIHAID, internal user number stamped by the write-off"
    }

    INVOICE_DETAIL {
        numeric InvoiceNumber "SIHNUM, first key part"
        numeric DetailSequence "SIDSEQ, second key part"
        numeric Balance "SIDBAL, outstanding ex-GST balance, reduced by write-offs"
        numeric GstBalance "SIDBGS, outstanding GST balance, reduced by write-offs"
        numeric VoidAmount "SIDVOD, accumulated void amount, blocks further write-off"
        numeric VoidGstAmount "SIDVGS, accumulated void GST amount"
        numeric ReasonCode "SIDVRS, write-off reason stored by this module"
        char Status "SIDSTS, set to F when balance and GST balance are exactly cleared"
        date VoidDate "SIDVDT, stamped by the write-off"
        time VoidTime "SIDVTI, stamped by the write-off"
        numeric VoidUser "SIDVID, internal user number stamped by the write-off"
        numeric Quantity "SIDQTY, units of the item"
        numeric YearMonth "SIDYMN, year and month of the item"
        numeric ItemCode "SIDCOD, course unit item code"
        char ItemType "SIDTYP, item type, C chains the course unit master"
        numeric TuitionAmount "SIDTUT, unit tuition"
        numeric FacilityAmount "SIDFAC, unit facility fee"
        numeric MiscAmount "SIDMSC, unit miscellaneous fee"
        numeric AdditionalAmount "SIDASF, unit additional fee"
        numeric DiscountAmount "SIDDSC, unit discount"
        numeric GstAmount "SIDGST, unit GST"
    }

    COURSE_UNIT {
        numeric ItemCode "item code, chained by the detail item code"
        string ItemDescription "SGUDSC, description shown on the list"
        numeric CourseNumber "SGCNUM, chained onward to the course type master"
    }

    COURSE_TYPE {
        numeric CourseNumber "SGCNUM, chained by the course unit; fetched values are not used in posted records"
    }

    STORE {
        numeric StoreNumber "WTRNUM 3 0, store number from the invoice header"
        string StoreDescription "STRHDO, store head description used for the transaction location"
    }

    SCHOOL_TRANSACTION_LOG {
        string Description "TXNDSC 40A, 'INV #' plus the invoice number"
        string TransactionId "TRMID, carries the invoice number"
        numeric TransactionType "STXTYP, fixed 50 for this module, BD/AR class"
        numeric ItemCode "STITEM, the written-off item"
        numeric CostAmount "STRCST, negative write-off amount ex-GST"
        numeric ReturnAmount "STRRET, negative write-off amount ex-GST"
        numeric DiscountAmount "STDAMT, negative discount part"
        char CenturyFlag "STRCEN, 1 when the system date is year 2000 or later"
        date TransactionDate "STXDAT, system date"
        numeric Quantity "STRQTY, fixed 1"
        string Reference "STRREF, the debtor number"
        numeric PostedBy "STSTNM, internal user number"
    }

    PAYMENT_TRANSACTION_LOG {
        numeric SourceCode "SPASRC, fixed 52 write-off of outstanding"
        numeric GeneralLedger "SPAGLN, carries transaction type 50"
        numeric ItemNumber "SPANUM, the written-off item code"
        numeric ClassNumber "SCLNUM, class of the invoice"
        char GeneralLedgerFlag "SPAGLI, X when the item year-month is not after the current system year-month"
        numeric TuitionAmount "SPATUT, negative ex-GST tuition part"
        numeric FacilityAmount "SPAFAC, negative facility part"
        numeric MiscAmount "SPAMSC, negative miscellaneous part"
        numeric AdditionalAmount "SPAASF, negative additional part"
        numeric DiscountAmount "SPADSC, negative discount part"
        numeric GstAmount "SPAGST, negative GST part"
        numeric InvoiceReference "SPAINM, the invoice number"
        numeric StoreNumber "STRNUM, store of the invoice header"
        numeric Rate "SPARAT, rate from the invoice header"
        char GradeCode "SPAGCD, grade code from the invoice header"
        date CreatedDate "SPACDT, system date"
        time CreatedTime "SPACTI, system time"
        numeric CreatedBy "SPACID, internal user number"
        date AuditedDate "SPAUDT, system date"
        time AuditedTime "SPAUTI, system time"
        numeric AuditedBy "SPAUID, internal user number"
    }

    WRITE_OFF_DETAIL_LOG {
        numeric InvoiceNumber "SIXNUM, invoice of the written-off detail"
        numeric DetailSequence "SIXSEQ, detail sequence"
        numeric LogSequence "SIXDSQ 30, next free suffix for the invoice and detail pair"
        numeric SourceCode "SIXSRC, fixed 52"
        numeric Amount "SIXAMT, ex-GST part of the allocation"
        numeric GstAmount "SIXGST, GST part of the allocation"
        numeric ReasonCode "SIXRSN, write-off reason"
        char Status "SIXSTS, fixed F written-off"
        date CreatedDate "SIXCDT, system date"
        time CreatedTime "SIXCTI, system time"
        numeric CreatedBy "SIXCID, internal user number"
    }

    MENU_CONTROL {
        string ControlKey "CTLCTR 40A, chained once at start, miss not tested"
    }

    DEBTOR_TYPE_TABLE {
        char TypeValue "STTYPE table value, 1 student or 0 non-student payer"
        string TypeDescription "description fetched by the table utility and echoed on screen"
    }
```

## 13. Data Flow

1. Menu control -> job queue name (controller local).
2. SGM580 -> internal user number -> stamped on every posted record.
3. Student/payer master + reason master -> display name and reason
   description on the screens.
4. Invoice header view + details -> list rows and outstanding totals.
5. Course unit master -> item descriptions on list rows.
6. Entry total + list allocations -> component split -> negative amounts.
7. Split amounts -> SCHAUD record, SPMAUD record, SPMIVX log record.
8. Allocation totals -> SPMIVD detail update and SPMIVH header update.
9. Exit key -> controller decision -> batch submission of SPM699JQ with
   blank date parameters (behaviour Unable to determine from source code).

## 14. User Interface Analysis

### 14.1 Entry screen (green-screen title: 'SPM698-1', "Outstanding Write-Off")

| Field | Business meaning | Notes |
|---|---|---|
| Student/Payer# | debtor number | numeric, mandatory, error-highlighted |
| (name echo) | display name | read-only, filled from master records |
| Student/Payer Type | debtor type | 1 char; '?' pulls the table default |
| (type description) | type text | read-only |
| Write-Off Reason | reason code | 3-digit numeric; Cmd 02 search |
| (reason description) | reason text | read-only |
| Write-Off Amount | write-off total | currency field, 7 digits 2 decimals |
| error line | validation message | 68 characters, highlighted |
| date/time | session stamp | display only |

Command line: Cmd 01 = Return, Cmd 02 = Reason Code, Cmd 03 = Search
Student#, Cmd 04 = Search Payer #, Cmd 05 = Print Write-Off, Cmd 06 = Enq
Student O/S, Cmd 07 = Accept.

### 14.2 List screen (green-screen title: 'SPM698-2', "Outstanding Write-Off")

Header area: student number, type and name, reason code and description,
total write-off. Subfile columns: school number, class number, item type,
item code, description, year/month, outstanding amount, write-off amount
(edit column). Void-flagged rows are underlined and highlighted. Paging
shows eight rows per page; roll keys page the list.

Command line: Cmd 01 = Return, Cmd 07 = Accept, Cmd 08 = Confirm (shown
once armed), roll keys to page.

## 15. Reports

The Write-off Bad Debt listing is produced by batch job SPM699JQ, which is
submitted (a) by the entry controller after a committed write-off, with
blank from/to dates, and (b) by the print controller SPM700CL with the
user-chosen date range and optional schedule date/time. SPM699JQ is not
staged: its selection logic and report layout are Unable to determine from
source code. No print device file is staged with this module; the companion
folder holds only the print selection display file SPM700FM.DSPF.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| Caller | Callee | Mechanism | Purpose |
|---|---|---|---|
| SPM698CL | MENU16 | CALL | job queue name for option 8228 |
| SPM698CL | SGM580 | CALL | access check 'SCH' / 'SPM698' |
| SPM698CL | SPM698 | CALL | screen program (PARM: internal user number, exit key) |
| SPM698CL | SPM699JQ | SBMJOB | batch listing after committed exit (blank dates); not staged |
| SPM698 | DAT508 | CALL | century-inclusive date |
| SPM698 | DAT507 | CALL | date conversion DMY to internal format |
| SPM698 | TBLF04 | CALL | type table validation/description |
| SPM698 | TBLF03 | CALL | type table default |
| SPM698 | SGM504 | CALL | reason code search ('SWFRSN') |
| SPM698 | SST501 | CALL | student search |
| SPM698 | SPM512 | CALL | payer search |
| SPM698 | SST508 | CALL | name concatenation |
| SPM698 | SPM700CL | CALL | print write-off listing (Cmd 05) |
| SPM698 | SPM689CL | CALL | student AR enquiry (Cmd 06) |
| SPM700CL (companion) | SGM580, SPM700, MENU16, SPM699JQ (SBMJOB), MSGJOBQ | CALL/SBMJOB | companion print path |
| SPM689CL (companion) | MBRGET, ADDMBR, ADDLFMBR, SPM689, ZAPMBR | CALL | companion AR path work files |

### 16.2 Display Files

SPM698FM: SCRN1 (entry), SCRN3/SCRN4 (list subfile), SCRN5 (command
overlay). Companion SPM700FM.DSPF (print selection) belongs to the SPM700
module set.

## 17. Error Handling

- Entry and list validation errors are shown on the screen error line
  (verbatim messages in section 10); the screen redisplays for correction.
- Access failure: the controller ends silently (the shared check program
  presents its own failure).
- Record write failure (SCHAUD / SPMAUD): the program ends immediately --
  a partially posted write-off is not continued.
- Detail/header chain misses during posting are silently skipped by the
  program logic (the update simply does not happen for that record).
- No rollback facility is visible in the source: posting is per item and a
  mid-posting failure leaves earlier items posted.

## 18. Security

- Gate: SGM580, group 'SCH', minimum level 1, program 'SPM698' (own name,
  no quirk). Failure ends before any screen.
- The internal user number returned by the check stamps every posted
  record (header, detail, log, both transaction records).
- Companion SPM700CL re-checks access for 'SPM700'; companion SPM689CL has
  no check of its own (relies on caller and IBM i object authority).
- The batch job SPM699JQ is submitted under the interactive user's
  submission; job name SPM698CL, queue from menu control option 8228.
- No password or plain-text credential material appears in the staged
  source.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    MENU[Music School Administration menu option Write-off Bad Debt] --> CLP[SPM698CL controller]
    CLP --> MENU16[MENU16 job queue lookup]
    CLP --> SGM580[SGM580 access check]
    CLP --> SPM698[SPM698 screen program]
    CLP --> SPM699JQ[SPM699JQ batch - not staged]
    SPM698 --> DAT508[DAT508 date]
    SPM698 --> DAT507[DAT507 date conversion]
    SPM698 --> TBLF04[TBLF04 type validation]
    SPM698 --> TBLF03[TBLF03 type default]
    SPM698 --> SGM504[SGM504 reason search]
    SPM698 --> SST501[SST501 student search]
    SPM698 --> SPM512[SPM512 payer search]
    SPM698 --> SST508[SST508 name utility]
    SPM698 --> SPM700CL[SPM700CL print controller]
    SPM698 --> SPM689CL[SPM689CL AR enquiry controller]
    SPM700CL --> SPM700[SPM700 report program]
    SPM700CL --> SPM699JQB[SPM699JQ batch - not staged]
    SPM700CL --> MSGJOBQ[MSGJOBQ announcement]
    SPM689CL --> SPM689[SPM689 AR enquiry program]
```

| Level | Program | Role |
|---|---|---|
| 0 | menu option | entry |
| 1 | SPM698CL | controller |
| 2 | SPM698 | screen program |
| 3 | SGM504, SST501, SPM512, SST508, DAT507, DAT508, TBLF03, TBLF04 | searches and utilities |
| 3 | SPM700CL, SPM689CL | companion controllers |
| 4 | SPM700, SPM689 | companion screen/report programs |
| 1 (batch) | SPM699JQ | listing engine -- Not found |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Graph**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    CLP[SPM698CL controller] --> AUTH[SGM580 access check]
    CLP --> MQ[MENU16 job queue lookup]
    CLP --> RPG[SPM698 screen program]
    CLP --> BATCH[SPM699JQ batch job - not staged]
    RPG --> DSPF[SPM698FM display file]
    RPG --> DU[DAT507 and DAT508 date utilities]
    RPG --> TT[TBLF03 and TBLF04 type table utilities]
    RPG --> SRCH[SGM504 SST501 SPM512 searches]
    RPG --> NAM[SST508 name utility]
    RPG --> PRT[SPM700CL print companion]
    RPG --> AR[SPM689CL AR companion]
    RPG --> INV[SPMIVH SPMIVD invoice files]
    RPG --> LOG[SCHAUD SPMAUD SPMIVX record files]
    RPG --> MST[SSTMTM SPMPAY SGMRSN SGMCCU SGMCCT TBLSTR masters]
```

## 21. Logical Architecture

Presentation layer: SPM698FM screens driven by the SPM698 screen loop.
Control layer: SPM698CL (gate, wiring, batch submission). Processing layer:
SPM698 validation, list build, allocation and posting subroutines. Data
layer: invoice domain files (SPMIVH/SPMIVHL1/SPMIVD) as the only updated
files; master files read-only; three record files created (SCHAUD, SPMAUD,
SPMIVX). Shared service layer: date, type table, search and name utilities
from CTLSRC/MMSRC/_SUBPROGRAMS. Batch layer: SPM699JQ (not staged).

## 22. Diagram Index

| Figure | Subject | Location |
|---|---|---|
| fig1_process_flow.jpg | end-to-end process flow | section 5.2 (also embedded BR wiki section 5) |
| fig2_component_graph.jpg | component dependencies | section 20 |
| fig3_call_hierarchy.jpg | call hierarchy | section 19 |
| fig4_erd.jpg | entity relationship diagram | section 12.13 and section 9A |

## 23. Technical Observations

### 23.1 Code Complexity

SPM698.RPG is the largest staged member of this batch (817 lines) and
mixes validation, list building, allocation arithmetic and posting in one
cycle. The component pro-rating block (partial allocations) is the most
complex routine: sequential capping across tuition, facility,
miscellaneous and additional with GST and discount handled separately.

### 23.2 Notable Patterns

- The file SPMIVX doubles as its own sequence allocator for the log
  sequence (position sentinel 999, read-previous search, fallback 1).
- Void amounts and write-off amounts share the same accumulation fields on
  the invoice detail; the void flag protects rows from allocation.
- All posted amounts are negated at write time (multiply by -1), so the
  transaction files carry write-offs as negative entries.
- Exit-key protocol: the screen program returns 'KG'/'KA' to the controller,
  which decides whether to submit the batch job.
- Header finalisation happens both on invoice-number change inside the row
  loop and once after the last row.

### 23.3 Missing Documentation

- SPM699JQ (batch listing engine) is not staged anywhere: Unable to
  determine from source code.
- File layouts for SSTMTM, SPMPAY, SGMRSN, SPMIVH, SPMIVHL1, SPMIVD,
  SGMCCU, SGMCCT, TBLSTR, SCHAUD, SPMAUD, SPMIVX are not staged: field
  names are known only from program references.
- The physical key fields of the SPMIVHL1 view: Unable to determine from
  source code.

### 23.4 Commented-out / Removed Code

Column-7 ground truth: 0 lines with column 7 = '-' (no dash-commented
code). Comment lines (column 7 = '*') that carry disabled code:

1. The SGMCLS file declaration (change marker 04068F) and the store-number
   derivation block that chained the class master for the store number
   (change marker 04068C): replaced by taking the store number from the
   invoice header -- matching the source header note "040608 ... move inv
   header store as store #".
2. Former outstanding-total checks around the 2008-02/2007-03 changes:
   the comment lines above the active "outstanding total not equal write-
   off total" check preserve the earlier zero-test logic; the active line
   (change marker 02087C) implements the equality rule.

No other commented-out code exists in the member.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Access in SPM698 | Availability |
|---|---|---|
| MENUCTL | read (chain) | Available (CTLSRC family control file) |
| SSTMTM | read (chain + set-get) | Available (referenced by staged SCSRC sources; layout not staged locally) |
| SPMPAY | read (chain) | Available (same) |
| SGMRSN | read (chain) | Available (same) |
| SPMIVHL1 | read (set-get keyed view) | Available (same) |
| SPMIVH | read + update | Available (same) |
| SPMIVD | read + update | Available (same) |
| SGMCCU | read (chain) | Available (same) |
| SGMCCT | read (chain) | Available (same) |
| TBLSTR | read (chain) | Available (MMSRC family store table) |
| SCHAUD | create | Available (same) |
| SPMAUD | create | Available (same) |
| SPMIVX | read + create | Available (same) |

### A.2 Programs

| Program | Role | Availability |
|---|---|---|
| SPM698CL / SPM698 | this module | Available (staged here) |
| MENU16 | job queue lookup | Available (CTLSRC) |
| SGM580 | access check | Available |
| DAT507 / DAT508 | date utilities | Available (CTLSRC) |
| TBLF03 / TBLF04 | type table utilities | Available (MMSRC) |
| SST508 | name concatenation | Available (MMSRC) |
| SGM504 | reason search | Available (_SUBPROGRAMS, full source) |
| SST501 | student search | Available (_SUBPROGRAMS, full source) |
| SPM512 | payer search | Available (SCSRC per _SUBPROGRAMS README; not staged locally) |
| SPM700CL / SPM700 | print companion | Available (staged in own folder) |
| SPM689CL / SPM689 | AR companion | Available (staged in own folder) |
| MSGJOBQ | batch announcement (companion path) | Available (CTLSRC) |
| SPM699JQ | batch listing engine | Not found -- Unable to determine from source code |
| MBRGET / ADDMBR / ADDLFMBR / ZAPMBR | work-file utilities (AR companion path) | Not found |

### A.3 Display Files

| File | Role | Availability |
|---|---|---|
| SPM698FM | this module's screens | Available (staged here) |
| SPM700FM | companion print selection | Available (staged in companion folder) |
| SPM689FM | companion AR screens | Available (staged in companion folder) |

### A.4 Printer Files

None staged with this module. The listing report layout belongs to
SPM699JQ (Not found): Unable to determine from source code.

### A.5 Summary

| Mark | Count |
|---|---|
| Available (staged or confirmed CTLSRC/MMSRC/SCSRC/_SUBPROGRAMS) | 20 |
| Not found | 5 (SPM699JQ, MBRGET, ADDMBR, ADDLFMBR, ZAPMBR) |

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM698CL.CLP | 50 | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt (full text in staged source folder) |
| SPM698.RPG | 817 | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt (full text in staged source folder) |
| SPM698FM.DSPF | 194 | 01_SOURCE_FILE\SPM698CL_Writeoff_Bad_Debt (full text in staged source folder) |
| SPM700CL.CLP | 85 | 01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing |
| SPM700.RPG | ~330 | 01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing |
| SPM700FM.DSPF | ~120 | 01_SOURCE_FILE\SPM700_Write_Off_Bad_Debt_Listing |
| SPM689CL.clp | 23 | 01_SOURCE_FILE\SPM689_Student_AR_Enquiry |
| SPM689.rpg | ~1400 | 01_SOURCE_FILE\SPM689_Student_AR_Enquiry |
| SPM689FM.dspf | ~230 | 01_SOURCE_FILE\SPM689_Student_AR_Enquiry |

## Appendix C: Prompt Version History

| Version | Date | Note |
|---|---|---|
| Business View v2 | December 2026 | menu-name titles, business terms only, ASCII-only markdown set (S601-S765 batch standard) |

## Appendix D: Program Call Matrix

### SPM698CL.CLP

| CALL target | Purpose | Where staged |
|---|---|---|
| MENU16 | job queue name, option 8228 | Available (CTLSRC) |
| SGM580 | access check 'SCH' / 'SPM698' | Available |
| SPM698 | screen program | this module |
| SPM699JQ (SBMJOB) | batch listing after committed exit | Not found |

### SPM698.RPG

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | screen date with century | Available (CTLSRC) |
| DAT507 | date conversion | Available (CTLSRC) |
| TBLF04 | type table validation/description | Available (MMSRC) |
| TBLF03 | type table default | Available (MMSRC) |
| SGM504 | reason code search | Available (_SUBPROGRAMS) |
| SST501 | student search | Available (_SUBPROGRAMS) |
| SPM512 | payer search | Available (SCSRC per README) |
| SST508 | name concatenation | Available (MMSRC) |
| SPM700CL | print write-off listing (Cmd 05) | companion folder |
| SPM689CL | student AR enquiry (Cmd 06) | companion folder |

### SPM700CL.CLP (companion)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | access check 'SPM700' | Available |
| SPM700 | print selection/report | companion folder |
| MENU16 | job queue name | Available (CTLSRC) |
| SPM699JQ (SBMJOB) | listing with date range, optional schedule | Not found |
| MSGJOBQ | announce submission | Available (CTLSRC) |

### SPM689CL.clp (companion)

| CALL target | Purpose | Where staged |
|---|---|---|
| MBRGET | member name for work files | Not found |
| ADDMBR / ADDLFMBR | create work-file members | Not found |
| SPM689 | AR enquiry program | companion folder |
| ZAPMBR | clear work-file members | Not found |
