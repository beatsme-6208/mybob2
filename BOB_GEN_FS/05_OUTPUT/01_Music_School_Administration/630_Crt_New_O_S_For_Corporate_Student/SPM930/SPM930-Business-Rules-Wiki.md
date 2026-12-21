# Crt New O/S For Corporate Student
## Business Rules Wiki (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

| Item | Value |
|---|---|
| Module (S No) | S630 |
| Menu name | Crt New O/S For Corporate Student |
| Controller program | SPM930CL |
| Main program | SPM930 |
| Access level | School user, minimum level 1 (SGM580, group 'SCH', program name 'SPM930') |
| Staged source files | SPM930CL.CLP (27 lines), SPM930.RPG (482 lines), SPM930FM.DSPF (154 lines) |

---

## About This Document

This Business Rules Wiki records, in business language, the rules that govern the
**Crt New O/S For Corporate Student** module (menu S630). The module lets a school
administration user create new outstanding (O/S) course fee invoices for the students of a
corporate sponsor batch, up to a user-selected billing year/month.

Every rule below is traceable to the staged source (SPM930CL.CLP, SPM930.RPG,
SPM930FM.DSPF). Where the source cannot prove a statement, the text says exactly:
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

A **corporate sponsor batch** groups the students of a corporate sponsor customer into
one batch number, tied to a class. This module (S630) is the billing entry point for such
batches: it produces the new outstanding (O/S) invoices for the students in the batch.

The user enters (or searches for) the sponsor batch number and a "bill until" year/month
in YYYYMM format. The system then builds a list of the batch's students who are
**billable**: they have an active student class record (no end date), have not already been
paid past the bill-until month, and do not already have a completed invoice for that class
and start date. Each listed row shows the month from which billing will start (the
"Bill Mth").

For each row the user can:

- enter **B** to generate the new O/S invoice (from the row's bill-from month to the
  bill-until month); the actual invoice creation is performed by a separate program
  (SPM931CL) whose internal behaviour is "Unable to determine from source code." -- this
  module only shows a success or failure message;
- enter **S** to open the student's class records for review;
- enter **M** to open the student's master record for review.

Billing is capped: the bill-until month may not be more than 12 months ahead of the
system year/month (one year from the current month, per the program's design note).

## 2. How to Access This Module

- Menu: S630 **Crt New O/S For Corporate Student**
- The menu runs the controller SPM930CL, which performs the school user authority check
  (SGM580) and then calls the main program SPM930.
- The user must be a school user at minimum access level 1 for program name 'SPM930';
  otherwise the controller ends and no screen is shown (see section 9).

## 3. User Stories

The full user stories (roles, acceptance criteria) are in
`SPM930-User-Stories.md`. Short list:

1. US-001 Be authorised as a school user before the module runs
2. US-002 Identify a corporate sponsor batch by entry, search, or paging
3. US-003 Specify the bill-until month and have it validated
4. US-004 See the sponsor customer name for the batch
5. US-005 See the list of billable students with each student's bill-from month
6. US-006 Generate a new O/S invoice for a student
7. US-007 Open the student's class records for review
8. US-008 Open the student's master record for review
9. US-009 Be blocked from billing a student outside my authorised school
10. US-010 Exit the module without generating anything

## 4. Business Rules

### BR-001: School User Authentication Is Required Before Anything Runs
The controller retrieves the signed-in user profile and calls the school user authority
check (SGM580) with group 'SCH', the user profile, minimum level 1, and program name
'SPM930'. If the returned cancel code is not 'OK', the controller ends immediately (the
main program is never started and no screen is shown).
Source: SPM930CL.CLP lines 16-19.

### BR-002: The Bill-Until Month Is Capped At One Year From The System Month
The maximum billable month is computed as the system year/month plus 12 months. The
design note in the source states: "For O/S Billing, the lastest YM is 12 mths after
system year/mth." A bill-until month beyond this maximum is rejected with the message
"You are only allow to bill ONE YEAR from system month."
Source: SPM930.RPG lines 54-71 (max-month computation), lines 197-202 (cap check), header note lines 7-8.

### BR-003: A Corporate Sponsor Batch Must Be Entered And Must Exist
The sponsor batch number must not be zero ("Batch # must be entered."). It must exist in
the sponsor batch file. If it does not exist, the program makes a secondary lookup of the
class master by the stored class number; if that lookup also fails, the user's school
access authority for the default school is checked (SGM527) -- if the user is not
authorised, the "not authorised to access/mtd this batch record" message (14) is shown;
otherwise the "Batch # is not valid." message (12) is shown. In all cases the batch field
is re-highlighted for re-entry.
Source: SPM930.RPG lines 127-155.

### BR-004: The Sponsor Batch Can Be Found With The Batch Search
Cmd 02 on the entry screen opens the Corporate Sponsor Student Batch Search (SPM864) with
the 'M' (maintenance) flag. The search is repeated until the user returns a batch that
exists in the sponsor batch file, or cancels (in which case the entry screen is shown
again).
Source: SPM930.RPG lines 87-97; SPM864 header (PARM: batch number, 'Mtd/Enq' flag).

### BR-005: Batches Can Be Paged With The Roll Keys
The rollup/rolldown keys step through the sponsor batch file (forward and backward,
repositioning to the next/previous valid batch record) and place that batch number on the
entry screen for validation and listing.
Source: SPM930.RPG lines 99-124; SPM930FM.DSPF ROLLUP(88)/ROLLDOWN(89).

### BR-006: The Bill-Until Month Is Mandatory
The "O/S To Be Billed Until" year/month field must not be blank/zero; otherwise the
message "Year / Month must not be blank !" is shown and the field is re-highlighted.
Source: SPM930.RPG lines 157-162; SPM930FM.DSPF lines 54-61.

### BR-007: The Bill-Until Month Must Be A Valid YYYYMM Month
The bill-until month is tested by building the first day of that month and running the
date-format validation (SGM525); an invalid value produces "Billing Year/Month must be
in YYYYMM format." It is additionally tested for the allowed year range by the
year-range check (DAT506), which supplies its own error text.
Source: SPM930.RPG lines 163-195.

### BR-008: The Bill-Until Month May Not Exceed The Maximum Month
The bill-until month must not be greater than the system year/month plus 12 months
(BR-002); otherwise the one-year-cap message is shown.
Source: SPM930.RPG lines 197-202.

### BR-009: Only Active Student Class Records Are Billable
When building the student list, only enrolment records with **no end date** (active,
open-ended) qualify. Enrolment records that carry an end date, and same-day records
(start date equals end date), are excluded from the list without any on-screen note.
Source: SPM930.RPG lines 329-345 (SSTMTM record with end date zero is the only branch
that produces rows).

### BR-010: A Student Already Paid Past The Bill-Until Month Is Excluded
If the student's last paid month is later than the bill-until month, the student has
nothing further to bill and the row is not listed.
Source: SPM930.RPG lines 346-348.

### BR-011: A Student With A Completed Invoice For The Class Is Excluded
For each candidate student the program scans the invoice header file (logical view keyed
by student, student type '1', class and start date) for headers with status A, W, C, F,
R or X. If any of the header's invoice detail lines carries status F, R or X (an
invoice already raised/closed), the student is excluded from the list.
Source: SPM930.RPG subroutine CHKOS lines 407-446.

### BR-012: The Bill-From Month Defaults To The Enrolment Start, Or Continues An Open Invoice
The row's "Bill Mth" (bill-from month) is determined as follows: if the student has an
open invoice detail (status A, C or W) in scope, the bill-from month is set to the
year/month of the (last) open detail found, so billing continues from the month already
on invoice; otherwise the bill-from month is the enrolment start year/month. If the
bill-from month is later than the bill-until month, the row is not listed.
Source: SPM930.RPG subroutine CHKOS (bill-from carry) and lines 353-366.

### BR-013: School Authority Is Re-checked Before Generating A Bill
When the user marks a row 'B', the user's school access authority (SGM527) is checked
against the **school of the student's class** (not the default school). If not
authorised, the message "You are not authorised to access/mtd this batch record." is
shown and no invoice is generated.
Source: SPM930.RPG lines 221-234.

### BR-014: Invoice Generation Is Delegated And Reported By Return Code
Generating a bill calls program SPM931CL with the student number, class number, the
student's enrolment start date, the bill-from month and the bill-until month. A returned
code of 'OK' shows "Invoice generated successfully."; any other return shows "No
invoice generated/encountered error.Pls inform ITD." The internal invoice creation
behaviour is "Unable to determine from source code." (SPM931CL is not staged).
Source: SPM930.RPG lines 238-249.

### BR-015: The Sponsor Customer Name Shows The Business Name Or A Built Person Name
The customer (sponsor) name displayed on the list screen is the customer's business name
when present; when the business name is blank, the name is built from the customer's
first, last and maiden name components by the name-builder utility (ARR004).
Source: SPM930.RPG lines 284-301.

### BR-016: Row Actions Are Limited To B, S And M
On the list screen each row's action field accepts:
- **B** -- generate the O/S invoice for that student (after the school authority re-check);
- **S** -- open the Student Class enquiry (SST604) for that student (called in-program);
- **M** -- open the Student Master enquiry (SST646) for that student (called in-program);
- any other value is cleared without action.
After each action the subfile is rebuilt and the user stays on the list screen.
Source: SPM930.RPG lines 218-274; SPM930FM.DSPF SCRN5 key help lines 138-153.

### BR-017: The Internal User Number Defaults To Zero When No User Profile Exists
The program looks up the signed-in user in the menu user profile file to obtain the
internal user number (used in the school authority checks). If no user profile record
exists, the internal user number is set to zero.
Source: SPM930.RPG lines 45-47.

### BR-018: Returning From The Entry Screen Ends The Module
Cmd 01 (Return) on the entry screen ends the program; no invoice is generated and no
data is changed. Cmd 01 from the list screen returns to the entry screen.
Source: SPM930.RPG lines 83-84 and 213-214.

## 5. Process Flow

> **Figure 1 -- Process Flow**
> Rendered image (to be created separately): `diagrams/fig1_process_flow.jpg`

```mermaid
flowchart TD
    A[Menu S630 Crt New O/S For Corporate Student] --> B[Controller SPM930CL]
    B --> C[SGM580 school user auth, level 1, program SPM930]
    C --> D{Auth OK}
    D -- no --> Z[End, module not run]
    D -- yes --> E[Run SPM930, load menu control and system date]
    E --> F[Compute max billing month = system year/month + 12]
    F --> G[Screen 1: enter sponsor batch and bill until YYYYMM]
    G --> H{Cmd 01 Return}
    H -- yes --> K[End module]
    H -- no --> I{Batch entered}
    I -- no --> G
    I -- yes --> J{Batch exists in sponsor batch file}
    J -- no --> G
    J -- yes --> M{Bill until entered, valid YYYYMM, in year range, not beyond max month}
    M -- no --> G
    M -- yes --> N{Cmd 07 Accept}
    N -- no --> G
    N -- yes --> O[Build subfile of billable students with computed bill-from month]
    O --> P[Screen 2: student list with B, S, M row actions]
    P --> Q{Cmd 01 Return}
    Q -- yes --> G
    Q -- no --> R{Row action selected}
    R -- B --> S{Authorised for student school via SGM527}
    S -- no --> P
    S -- yes --> T[Call SPM931CL to generate new O/S invoice]
    T --> U{Return code OK}
    U -- yes --> V[Show invoice generated successfully]
    U -- no --> W[Show no invoice generated, inform ITD]
    R -- S --> X[Open student class enquiry SST604]
    R -- M --> Y[Open student master enquiry SST646]
    V --> P
    W --> P
    X --> P
    Y --> P
```

## 6. Validation Rules

| # | Rule | Error shown |
|---|---|---|
| V01 | Sponsor batch must be entered (not zero) | 11 "Batch # must be entered." |
| V02 | Sponsor batch must exist in the sponsor batch file | 12 "Batch # is not valid." (or 14 on the authority sub-path) |
| V03 | Bill-until month must be entered | 7 "Year / Month must not be blank !" |
| V04 | Bill-until month must be a valid YYYYMM month | 8 "Billing Year/Month must be in YYYYMM format." |
| V05 | Bill-until month must be within the allowed year range | message supplied by the year-range check (DAT506) |
| V06 | Bill-until month must not exceed system month + 12 | 17 "You are only allow to bill ONE YEAR from system month." |
| V07 | User must be authorised for the student's class school before a bill is generated | 14 "You are not authorised to access/mtd this batch record." |
| V08 | Row action must be B, S or M | no message; value cleared |
| V09 | (row eligibility) active enrolment only; last paid month not past bill-until; no completed invoice in scope | no message; row excluded from the list |

## 7. Data Entities

Business names with the physical file in parentheses:

- Sponsor Batch (SPMSPR) -- batch header and per-student rows for corporate sponsor batches
- Customer (ARCUST) -- the sponsor customer (business or person name)
- Student Master (SSTMST) -- student name components
- Student Enrolment (SSTMTM) -- student class records with start/end dates and last paid month
- Class Master (SGMCLS) -- class, its school and course unit
- Course Unit (SGMCCU) -- course unit name
- Invoice Header (SPMIVHL2) -- course invoice headers (status; keyed by student, type '1', class, start date)
- Invoice Detail (SPMIVD) -- invoice lines (status, billing year/month)
- Menu User Profile (MENUPRF) -- signed-in user's internal user number
- Menu Control (MENUCTL) -- screen control titles
- Error Messages (ERR) -- external error message file (17 numbered texts)

## 8. External Interfaces

### Programs Called by This Module

| Program | Called by | Purpose | Availability |
|---|---|---|---|
| SGM580 | SPM930CL | School user authority check (group 'SCH', level 1, 'SPM930') | Available |
| SPM930 | SPM930CL | Main program | Available (staged, this module) |
| SPM864 | SPM930 | Corporate sponsor batch search (Cmd 02, 'M' flag) | Available (staged, S633 folder) |
| SGM527 | SPM930 | School access authority check (batch-not-found path and per-row 'B') | Available (staged _SUBPROGRAMS) |
| DAT508 | SPM930 | System date with century | Available (staged _SUBPROGRAMS) |
| DAT507 | SPM930 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| SGM525 | SPM930 | Bill-until month calendar-date validation | Available (staged _SUBPROGRAMS) |
| DAT506 | SPM930 | Bill-until month year-range validation | Available (staged _SUBPROGRAMS) |
| ARR004 | SPM930 | Build customer/student display name from name components | Available (staged _SUBPROGRAMS) |
| SPM931CL | SPM930 | Generate the new O/S invoice (returns 'OK' or an error) | Not found |
| SST604 | SPM930 | Student Class enquiry (row action 'S') | Available (staged) |
| SST646 | SPM930 | Student Master enquiry (row action 'M') | Available (staged _SUBPROGRAMS) |

### Database Files Used

| File | Role |
|---|---|
| SPMSPR | Sponsor batch header + student rows (source of the list) |
| ARcust | Sponsor customer name |
| SSTMST | Student name on the list rows |
| SSTMTM | Enrolment eligibility (start/end dates, last paid month) |
| SGMCLS | Class school and course unit |
| SGMCCU | Course unit name |
| SPMIVHL2 | Invoice header status scan (outstanding check) |
| SPMIVD | Invoice detail status and billing month |
| MENUPRF | Internal user number for the signed-in user |
| MENUCTL | Control screen titles |
| ERR | 17 numbered error message texts |

## 9. Security and Authorization

**Entry gate (controller SPM930CL).** The controller retrieves the signed-in user
profile (RTVUSRPRF) and calls SGM580 with this exact parameter list:

1. `'SCH'` -- user group
2. signed-in user profile
3. minimum level **1** (variable initialised to 1)
4. internal user number (variable initialised to 0; returned by SGM580)
5. user level (returned by SGM580)
6. program name `'SPM930'`
7. cancel code (returned)
8. school number (returned)
9. special level (returned)

**Failure behaviour:** if the returned cancel code is not 'OK', the controller jumps to
its end label and issues ENDPGM -- the main program is never called and no screen is
shown. There is no retry loop at this level.

**In-program school scope checks (SGM527).** Two points:

- Batch-not-found path: when the entered batch does not exist and the secondary class
  lookup also fails, the user's authority for the **default school** (from the SGM580
  result) is checked; a failure shows error 14.
- Row action 'B': before generating an invoice the authority is checked for the
  **school of the student's class**; a failure shows error 14 and no invoice is
  generated.

**Otherwise**, access is enforced by the calling menu and IBM i object authority. No
date-override or user-group override is present in the controller.

## 10. Error Messages

The program carries a 17-message table (60-character texts) in its source and copies the
selected text to the on-screen error line. Messages actually referenced by the staged
code:

| # | Message text | Where used |
|---|---|---|
| 7 | Year / Month must not be blank ! | bill-until month zero |
| 8 | Billing Year/Month must be in YYYYMM format. | SGM525 failure |
| 11 | Batch # must be entered. | batch zero |
| 12 | Batch # is not valid. | batch not found (normal path) |
| 14 | You are not authorised to access/mtd this batch record. | SGM527 failure (batch path and row 'B') |
| 15 | Invoice generated successfully. | SPM931CL returns 'OK' |
| 16 | No invoice generated/encountered error.Pls inform ITD. | SPM931CL returns other than 'OK' |
| 17 | You are only allow to bill ONE YEAR from system month. | bill-until beyond max month |

Defined in the table but **not referenced** by the staged program code (likely
legacy/shared): 01 "Customer # must be entered.", 02 "Customer # is not valid.",
03 "Student # must be entered.", 04 "Student # is not valid.", 05 "Determine who is
using student rec before pressing Cmd 05", 06 "Class # is not valid.", 09 "Active
student class record not found.", 10 "Sponsor student record exist not allow to create
rec.", 13 "You are not authorised to access this class record."

The year-range check (DAT506) supplies its own error text into the same error line.

## 11. Known Gaps and Business Risks

- **SPM931CL is not staged.** The actual invoice creation (amounts, fee codes, ledger
  impact, invoice numbering) is "Unable to determine from source code." The user sees
  only a success/failure message; a failure instructs the user to inform ITD, with no
  detail.
- **ERR (error message file) definition is not staged**; the message texts are visible
  only in the RPG source table (lines 466-482).
- **The staged RPG copy has no D-spec section.** Work fields (XPSBCH, XFLAG, WFRYM,
  WSMTH, WEMTH, TYPE, ERRFDT, QUTCDA, etc.) are used but their declarations are not
  visible; their meaning is documented behaviourally from usage.
- **Indicator 11** is set at start-up but does not appear in the staged display file;
  its effect is "Unable to determine from source code."
- **Silent row exclusion:** students with an end-dated enrolment, a last paid month past
  the bill-until month, or a completed invoice are excluded from the list with no
  on-screen reason; a user may not understand why a student is missing.
- **Confusing batch-not-found path:** the not-found branch chains the class master with
  a possibly stale class number and performs a school authority check before ultimately
  showing "Batch # is not valid." (or the authority error) -- behaviour documented
  faithfully but likely legacy.
- **One-year billing cap** means a student whose billing is more than 12 months behind
  cannot be brought fully up to date in a single run; multiple runs are required.
- **Fields SPSCDT, SPSCTI, SPSCID** of the sponsor batch file are initialised but not
  displayed; their business meaning is "Unable to determine from source code."

## 12. Considerations for Modernisation

- Restructure the GOTO/TAG main loop into separate entry/list procedures; simplify the
  batch-not-found branch so a missing batch always yields one clear error.
- Make the 12-month billing cap a configurable parameter instead of a fixed computation.
- Surface row-exclusion reasons (end-dated enrolment, paid up to month, existing
  completed invoice) on the list screen or in a detail view.
- Replace the character return-code hand-off with SPM931CL (or its successor) by a
  structured result (invoice number, amount, error detail) so the user is not told
  "inform ITD" without context.
- Move the 17-message in-source error table to a central message file and retire the
  nine unused messages.
- Replace the single external ERR file dependency with standard message handling.
