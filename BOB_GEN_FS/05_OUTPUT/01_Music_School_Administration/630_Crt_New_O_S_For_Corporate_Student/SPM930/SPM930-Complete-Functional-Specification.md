# SPM930 -- Crt New O/S For Corporate Student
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
| Figure 4 -- ERD | diagrams/fig4_erd.jpg | to be rendered separately | section 9A.2 (and 12.2) |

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

**Crt New O/S For Corporate Student** (menu S630) allows a school administration user to
create new outstanding (O/S) course fee invoices for the students of a corporate sponsor
batch. The user identifies the sponsor batch (typed, searched via Cmd 02, or paged with
the roll keys), states the last month to be billed (a YYYYMM value that must not be more
than 12 months ahead of the system month), and accepts. The program then builds a
12-row-page subfile of the batch's students who are **billable** (active student class
record, not already paid past the bill-until month, no completed invoice in scope),
showing for each student the month from which billing will start. Per row the user can
generate the invoice ('B'), open the student class enquiry ('S') or the student master
enquiry ('M').

The actual invoice creation is delegated to a separate generator program (SPM931CL) whose
internal behaviour is "Unable to determine from source code." This module reports the
generator's result as a success or a "no invoice generated" message and otherwise keeps
all master data read-only.

### 1.1 Source Files Analyzed

| File | Lines | Role |
|---|---|---|
| SPM930CL.CLP | 27 | Controller: auth gate, call to main program |
| SPM930.RPG | 482 | Main program: entry screen, validation, student list, row actions |
| SPM930FM.DSPF | 154 | Display file: SCRN1 (entry), SCRN4 (subfile), SCRN3 (subfile control), SCRN5 (row-action help) |

### 1.2 Scope

In scope: the controller call chain, entry screen and validation, the sponsor batch
search/roll handling, the bill-until month rules (including the one-year cap), the
billable-student list build (enrolment eligibility, last-paid-month filter, outstanding
invoice scan and bill-from month computation), the row actions (B/S/M) and the school
authority re-checks.
Out of scope / not traceable: the internal invoice-creation behaviour of SPM931CL, and
the behaviour of the enquiry programs SST604 and SST646 beyond their call interface --
"Unable to determine from source code." for details of those programs.

## 2. Program Overview

### 2.1 SPM930CL (CLP, controller)

1. Declares working variables: minimum level (MINLVL, value 1), internal number
   (INNBR, value 0), school number (STRNUM), special level (SPELVL), user profile
   (ASUSR), program name (PRGNM, value 'SPM930'), user level (USRLVL), and cancel code
   (CANCOD).
2. Retrieves the signed-in user profile (RTVUSRPRF) into ASUSR.
3. Calls SGM580 with: `'SCH'`, the user profile, MINLVL, INNBR, USRLVL, PRGNM ('SPM930'),
   CANCOD, STRNUM and SPELVL. This is the school user authority gate.
4. If CANCOD is not 'OK', branches to the END label and ends the program (ENDPGM). The
   main program is never started.
5. Otherwise calls SPM930 (no parameters) and ends.

There is no date-override, no user-group override and no additional call chain.

### 2.2 SPM930 (RPG, main program)

A fixed-format OPM display program. It:

- resolves the internal user number from the menu user profile file (MENUPRF, keyed by
  the signed-in user; zero when absent);
- loads the menu control titles (MENUCTL);
- obtains the system date (DAT508, with century), converts it to YYYYMMDD (DAT507) and
  computes the **maximum billable month** = system year/month + 12 months (with a carry
  adjustment when the month rolls past 12);
- runs the entry screen loop (SCRN1) with batch and bill-until validation
  (sections 3.1, 3.2, 6, 10);
- on Cmd 07 builds the billable-student subfile (subroutines NEWOPT and LDSFLE, with the
  outstanding-invoice check CHKOS);
- runs the list screen loop (SCRN3/SCRN4) handling the B/S/M row actions and the school
  authority re-check.

Subroutines: INITS2 (initialise list-screen variables), NEWOPT (rebuild the subfile
header/customer display), LDSFLE (load one page of billable students into the subfile),
CHKOS (scan invoices to detect a completed invoice and to carry the open-invoice month
forward as the bill-from month).

### 2.3 SPM930FM (DSPF, display file)

| Record format | Purpose |
|---|---|
| SCRN1 | Entry: sponsor batch #, "O/S To Be Billed Until" (YYYYMM), date/time banner, error line. Keys: Cmd 01 (Return), Cmd 02 (Srch Sponsor Batch), Cmd 07 (Accept) |
| SCRN4 | Subfile (SFLSIZ 13 / SFLPAG 12): row action (Sel), student #, student name, school #, class #, course unit, "Bill Mth" (bill-from month) |
| SCRN3 | Subfile control (overlay): batch #, customer #, customer name, column headings, "O/S Bill Until", keys Cmd 01 (Return) + roll keys |
| SCRN5 | Row-action help screen: Cmd 01 (End), 'B' (Generate Bill for this student), 'S' (Student Class), 'M' (Student Master), Roll Keys to Page |

## 3. Functional Specification

### 3.1 Entry Screen (SCRN1)

The screen shows the system date/time, the sponsor batch field and the "O/S To Be
Billed Until" field (YYYYMM). On each pass through the entry screen the error line is
cleared.

Sequence per screen entry:

1. Cmd 01 (Return): end the program (nothing generated).
2. Cmd 02 (Srch Sponsor Batch): open the Corporate Sponsor Student Batch Search (SPM864,
   'M' flag). The search repeats until the user returns a batch that exists in the
   sponsor batch file; a cancel returns to the entry screen.
3. Roll keys (88/89): step through the sponsor batch file to the previous/next batch
   record and place it on the entry screen.
4. Batch validation (section 3.2).
5. Bill-until validation (section 3.2).
6. Cmd 07 (Accept): proceed to build and show the student list.

### 3.2 Batch and Bill-Until Validation

**Batch validation**

- Batch number zero -> "Batch # must be entered." (11), batch field re-highlighted.
- Batch not found in the sponsor batch file -> the program chains the class master by the
  stored class number; if that lookup also fails it runs the school authority check
  (SGM527) for the user's default school -- an unauthorised user sees error 14,
  otherwise "Batch # is not valid." (12) is shown. The batch field is re-highlighted.

**Bill-until validation**

- Bill-until month zero -> "Year / Month must not be blank !" (7), field re-highlighted.
- The month is converted to the first day of that month (YYYYMM01) and run through the
  calendar-date validation (SGM525); failure -> "Billing Year/Month must be in YYYYMM
  format." (8).
- The value is then run through the year-range check (DAT506); failure -> the year-range
  message (supplied by DAT506) is shown.
- The month must not exceed the maximum billable month (system year/month + 12);
  otherwise -> "You are only allow to bill ONE YEAR from system month." (17).

Only Cmd 07 (Accept), once all of the above pass, leaves the entry screen.

### 3.3 Billable-Student List Build (subroutines NEWOPT, LDSFLE, CHKOS)

On Accept, the program:

- chains the sponsor batch to obtain the customer number and (when the batch record is
  present) builds the customer name -- the business name when present, otherwise a name
  built from the customer's first/last/maiden components via ARR004;
- positions the sponsor batch file on the batch and loads the subfile.

For each student row of the batch, the program looks up the student's enrolment in the
batch class (SSTMTM, keyed by student + class) and, per enrolment record:

- Only enrolments with **no end date** (active/open-ended) are considered. Same-day
  records (start equals end) are skipped.
- If the student's last paid month is later than the bill-until month, the row is
  skipped (nothing left to bill).
- The outstanding-invoice check (CHKOS) runs: it scans the invoice header file (logical
  view keyed by student, student type '1', class and start date) for headers with status
  A, W, C, F, R or X. If any scanned detail line carries status F, R or X (a completed
  invoice), the student is excluded. If a detail line carries status A, C or W (open),
  its billing year/month is carried forward as the bill-from month.
- The bill-from month defaults to the enrolment start year/month when no open invoice
  month was carried. If the bill-from month is later than the bill-until month, the row
  is skipped.
- Otherwise the row is written to the subfile with: the student number, the student name
  (built from the student master components via ARR004), the class school number, the
  class number, the course unit name (looked up via the class master's course unit code),
  and the bill-from month.

The subfile pages 12 rows (13-row buffer) and can be rolled.

### 3.4 List Screen and Row Actions (SCRN3/SCRN4)

The list screen shows the batch header (batch #, customer #, customer name), the column
headings, the "O/S Bill Until" month, and the student rows. The SCRN5 help panel lists
the row actions.

Per-row actions (entered in the row's action field):

- **B -- Generate Bill:** the school authority is re-checked (SGM527) for the **school
  of the student's class**; if not authorised, error 14 is shown and nothing is
  generated. Otherwise the invoice generator (SPM931CL) is called with the student
  number, class number, the student's enrolment start date, the bill-from month and the
  bill-until month. A return code of 'OK' shows "Invoice generated successfully."; any
  other return shows "No invoice generated/encountered error.Pls inform ITD."
- **S -- Student Class:** opens the Student Class enquiry (SST604) for the student
  (called in-program).
- **M -- Student Master:** opens the Student Master enquiry (SST646) for the student
  (called in-program).
- Any other value is cleared with no effect.

After each action the subfile is rebuilt and the user remains on the list screen. Cmd 01
(Return) on the list screen returns to the entry screen.

## 4. Logical Application Structure

```
Menu S630
  +-- SPM930CL (controller)
      +-- SGM580 ............ school user authority gate
      +-- SPM930 ............ main program
            +-- DAT508 .............. system date (with century)
            +-- DAT507 .............. date format conversion
            +-- SPM864 .............. sponsor batch search (Cmd 02, 'M')
            +-- SGM527 .............. school access authority check
            +-- SGM525 .............. bill-until calendar-date check
            +-- DAT506 .............. bill-until year-range check
            +-- ARR004 .............. customer/student name builder
            +-- SPM931CL ............ invoice generator (row 'B')
            +-- SST604 .............. student class enquiry (row 'S')
            +-- SST646 .............. student master enquiry (row 'M')
```

## 5. Process Flow

### 5.1 Main Processing Flow Narrative

The menu runs the controller, which gates the user through the school authority check
(SGM580, group 'SCH', level 1, program 'SPM930'); only an authorised user reaches the
main program. The main program loads the menu control titles, the system date, the
maximum billable month (system month + 12) and the internal user number. On the entry
screen the user supplies the sponsor batch (typed, searched or paged) and the bill-until
month; both are validated (batch existence; month present, valid YYYYMM, in year range,
within the one-year cap). On Cmd 07 the program builds the billable-student subfile,
filtering out end-dated enrolments, students paid past the bill-until month, students
with a completed invoice in scope, and rows whose bill-from month is past the bill-until
month, and computing each row's bill-from month from the enrolment start or an existing
open invoice. On the list screen the user marks a row B to generate the invoice (after a
school authority re-check) or S/M to open the relevant enquiry; the subfile is rebuilt
after each action and the user stays on the list. Returning from the entry screen at any
point ends the run with nothing generated.

### 5.2 Process Flow Diagram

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

## 6. Decision Logic

| # | Decision | Source of truth | False branch |
|---|---|---|---|
| D1 | SGM580 cancel code is 'OK' | SPM930CL | controller ends (ENDPGM) |
| D2 | Batch # non-zero | user/search/roll input | error 11, re-enter |
| D3 | Batch exists in sponsor batch file | SPMSPR chain | error 12 (or 14 via the class+authority sub-path), re-enter |
| D4 | Bill-until month non-zero | user input | error 7, re-enter |
| D5 | Bill-until month resolves to a valid calendar month (day 1) | SGM525 | error 8, re-enter |
| D6 | Bill-until month within allowed year range | DAT506 | year-range message, re-enter |
| D7 | Bill-until month <= system month + 12 | computed max month | error 17, re-enter |
| D8 | Cmd 07 (Accept) pressed on entry screen | command key | stay on entry |
| D9 | Enrolment has no end date (active) | SSTMTM | row skipped |
| D10 | Enrolment start date not equal to end date | SSTMTM | row skipped |
| D11 | Last paid month <= bill-until month | SSTMTM | row skipped |
| D12 | No completed invoice in scope (header A/W/C/F/R/X, detail F/R/X) | SPMIVHL2/SPMIVD (CHKOS) | row skipped |
| D13 | Bill-from month <= bill-until month | computed | row skipped |
| D14 | Row action is 'B' | subfile row | 'S' / 'M' / clear branches |
| D15 | User authorised for the student's class school | SGM527 | error 14, no invoice |
| D16 | SPM931CL returns 'OK' | return code | error 16, no invoice created |

## 7. State Transitions

| From | Event | To |
|---|---|---|
| (menu) | controller start | Authorising |
| Authorising | SGM580 not 'OK' | Ended (module not run) |
| Authorising | SGM580 'OK' | Entry screen |
| Entry screen | Cmd 01 Return | Ended (nothing generated) |
| Entry screen | any validation failure | Entry screen (error shown) |
| Entry screen | all validations pass + Cmd 07 | List screen (subfile built) |
| List screen | Cmd 01 Return | Entry screen |
| List screen | row 'B', not authorised | List screen (error 14) |
| List screen | row 'B', SPM931CL 'OK' | List screen (message 15) |
| List screen | row 'B', SPM931CL other | List screen (message 16) |
| List screen | row 'S' / 'M' | enquiry opens, returns to list screen |
| List screen | row action other than B/S/M | List screen (value cleared) |

## 8. Business Rules

(Embedded in full from `SPM930-Business-Rules-Wiki.md`.)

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

## 9. User Stories

(Embedded in full from `SPM930-User-Stories.md`.)

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my school authority
before anything runs, so that only authorised school users can create outstanding
invoices for corporate students.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580) with group 'SCH', minimum level 1 and program name 'SPM930'.
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown; the main program is never started.
- On success, the main program loads the menu control titles, the system date and the
  user's internal user number (zero when no user profile record exists).

### US-002 | Identify a corporate sponsor batch by entry, search, or paging
As a **school administration user**, I want to enter the sponsor batch, search for it, or
page through batches, so that I can target the correct corporate batch quickly.
Acceptance criteria:
- I can type the batch number directly on the entry screen.
- Cmd 02 opens the Corporate Sponsor Student Batch Search (SPM864, 'M' flag); the search
  repeats until a valid batch is chosen or I cancel.
- The rollup/rolldown keys step to the previous/next batch in the sponsor batch file.
- A batch number that is not entered is rejected with "Batch # must be entered."
- A batch number that does not exist is rejected with "Batch # is not valid." (or the
  authority message, per the batch-not-found path), and the field is re-highlighted.

### US-003 | Specify the bill-until month and have it validated
As a **school administration user**, I want to state the last month to be billed and have
it validated, so that invoices are not created for an impossible or out-of-range period.
Acceptance criteria:
- The bill-until month is entered in YYYYMM format and is mandatory ("Year / Month must
  not be blank !").
- An invalid month (for example a month that is not a real calendar month) is rejected
  with "Billing Year/Month must be in YYYYMM format."
- A month outside the allowed year range is rejected with the year-range message.
- A month later than the system year/month plus 12 months is rejected with "You are only
  allow to bill ONE YEAR from system month."
- I can only proceed to the student list by pressing Cmd 07 (Accept) once all
  validations pass.

### US-004 | See the sponsor customer name for the batch
As a **school administration user**, I want to see which corporate customer the batch
belongs to, so that I bill the right sponsor.
Acceptance criteria:
- The list screen shows the batch number, the customer number and the customer name.
- The customer name is the business name when the customer has one; otherwise it is built
  from the customer's first, last and maiden name components.

### US-005 | See the list of billable students with each student's bill-from month
As a **school administration user**, I want a list of the batch's students who still have
course fees to bill, each with the month billing will start from, so that I can decide who
to bill.
Acceptance criteria:
- The list is built from the batch's student rows, narrowed to students with an active
  (no end date) student class record.
- Students already paid past the bill-until month are not listed.
- Students who already have a completed invoice for that class and start date are not
  listed.
- Each row shows the student number, student name, school, class number, course unit and
  the bill-from month ("Bill Mth").
- The bill-from month is the enrolment start year/month, or the month of an existing open
  invoice when one exists (billing continues from there); a row whose bill-from month is
  past the bill-until month is not listed.
- The subfile pages 12 rows at a time (13-row buffer) and can be rolled.

### US-006 | Generate a new O/S invoice for a student
As a **school administration user**, I want to generate the outstanding invoice for a
student in one step, so that the corporate sponsor's account is kept current.
Acceptance criteria:
- I mark the row's action field with 'B'.
- The system first re-checks my school authority for the student's class school; if not
  authorised, the message "You are not authorised to access/mtd this batch record." is
  shown and nothing is generated.
- The system calls the invoice generator (SPM931CL) with the student number, class
  number, the student's enrolment start date, the bill-from month and the bill-until
  month.
- If the generator returns 'OK', "Invoice generated successfully." is shown.
- If it returns anything else, "No invoice generated/encountered error.Pls inform
  ITD." is shown. The internal invoice creation behaviour is "Unable to determine from
  source code." (SPM931CL not staged).
- The list is rebuilt and I remain on the list screen.

### US-007 | Open the student's class records for review
As a **school administration user**, I want to open a student's class records from the
list, so that I can verify enrolment detail before billing.
Acceptance criteria:
- I mark the row's action field with 'S'.
- The Student Class enquiry (SST604) opens for that student (called in-program).
- On return, the list is rebuilt and I stay on the list screen.

### US-008 | Open the student's master record for review
As a **school administration user**, I want to open a student's master record from the
list, so that I can verify the student's details before billing.
Acceptance criteria:
- I mark the row's action field with 'M'.
- The Student Master enquiry (SST646) opens for that student (called in-program).
- On return, the list is rebuilt and I stay on the list screen.

### US-009 | Be blocked from billing a student outside my authorised school
As a **school administration user**, I want the system to stop me from billing a student
whose class is at a school I am not authorised for, so that I cannot create invoices
outside my scope.
Acceptance criteria:
- Before any 'B' action, my school access authority (SGM527) is checked against the
  school of the student's class.
- If I am not authorised, the authority error is shown and no invoice is generated.

### US-010 | Exit the module without generating anything
As a **school administration user**, I want to leave the module at any point without
creating invoices, so that a mistaken entry cannot be dispatched.
Acceptance criteria:
- Cmd 01 (Return) on the entry screen ends the program; nothing is generated.
- Cmd 01 (Return) on the list screen returns to the entry screen without generating
  anything.
- A row action that is not 'B', 'S' or 'M' is simply cleared, with no effect.

## 9A. Embedded ERD (Business View)

(Full content of `SPM930-ERD.md`.)

### 9A.1 Entity Overview

| Business Entity | Physical File | Key | Role in this module |
|---|---|---|---|
| Sponsor Batch | SPMSPR | Batch number | Corporate sponsor batch header + student rows; source of the billable list |
| Customer | ARcust | Customer number | Sponsor customer name (business name or built person name) |
| Student Master | SSTMST | Student number | Student name shown on each list row |
| Student Enrolment | SSTMTM | Student number + class number | Enrolment start/end dates and last paid month; eligibility filter |
| Class Master | SGMCLS | Class number | Class school and course unit; authority-check school |
| Course Unit | SGMCCU | Course unit code | Course unit name on the list rows |
| Invoice Header | SPMIVHL2 | Invoice number | Invoice status scan (completed-invoice exclusion; open-invoice month carry) |
| Invoice Detail | SPMIVD | Invoice number (detail sequence) | Invoice line status and billing year/month |
| Menu User Profile | MENUPRF | User profile | Internal user number of the signed-in user (zero when absent) |
| Menu Control | MENUCTL | Control key | Screen control titles |
| Error Messages | ERR | (sequential) | 17 numbered error message texts |

### 9A.2 ERD Diagram

> **Figure 4 -- ERD**
> Rendered image (to be created separately): `diagrams/fig4_erd.jpg`

```mermaid
erDiagram
    CUSTOMER ||--o{ SPONSOR_BATCH : "sponsors"
    CLASS_MASTER ||--o{ SPONSOR_BATCH : "batch for"
    CLASS_MASTER ||--|| COURSE_UNIT : "belongs to"
    SPONSOR_BATCH ||--o{ STUDENT_ENROLLMENT : "lists students via"
    STUDENT_MASTER ||--o{ STUDENT_ENROLLMENT : "enrolled"
    CLASS_MASTER ||--o{ STUDENT_ENROLLMENT : "hosts"
    STUDENT_ENROLLMENT ||--o{ INVOICE_HEADER : "invoiced through"
    INVOICE_HEADER ||--o{ INVOICE_DETAIL : "contains"

    CUSTOMER {
        numeric CustomerNumber
        string BusinessName
        string FirstName
        string MiddleName
        string LastName
    }
    SPONSOR_BATCH {
        numeric BatchNumber
        numeric CustomerNumber
        numeric ClassNumber
    }
    CLASS_MASTER {
        numeric ClassNumber
        numeric SchoolNumber
        string CourseUnit
        string Status
    }
    COURSE_UNIT {
        string CourseUnitCode
        string CourseUnitName
    }
    STUDENT_ENROLLMENT {
        numeric StudentNumber
        numeric ClassNumber
        date StartDate
        date EndDate
        numeric LastPaidMonth
    }
    STUDENT_MASTER {
        numeric StudentNumber
        string Surname
        string GivenName
        string MiddleName
    }
    INVOICE_HEADER {
        numeric InvoiceNumber
        string Status
        numeric StudentNumber
        string StudentType
        numeric ClassNumber
        date StartDate
    }
    INVOICE_DETAIL {
        numeric InvoiceNumber
        string Status
        numeric BillingMonth
    }
    MENU_USER_PROFILE {
        string UserProfile
        numeric InternalUserNumber
    }
    MENU_CONTROL {
        string ControlKey
        string ControlCentre
        string ControlScreen
    }
```

### 9A.3 Entity Definitions

#### 9A.3.1 Sponsor Batch (SPMSPR)

| Field | Type | Business meaning |
|---|---|---|
| SPSBCH | Numeric | Sponsor batch number (key); entered, searched or paged on the entry screen |
| SPSSNM | Numeric | Customer number of the sponsor (links to the customer master) |
| SPSCLN | Numeric | Class number the batch is for |
| SPSSTN | Numeric | Student number (per-student rows of the batch, read sequentially after the batch record) |
| SPSCDT / SPSCTI / SPSCID | -- | Initialised by the program but not displayed; business meaning is "Unable to determine from source code." |

#### 9A.3.2 Customer (ARCUST)

| Field | Type | Business meaning |
|---|---|---|
| Customer number | Numeric | Sponsor customer (key) |
| CSBUSN | Char | Business name; used as the customer name when present |
| CSFRST | Char | First name (used when business name is blank) |
| CSLAST | Char | Last name (used when business name is blank) |
| CSMAID | Char | Maiden name (used when business name is blank) |

#### 9A.3.3 Student Master (SSTMST)

| Field | Type | Business meaning |
|---|---|---|
| SSNUMB (student number) | Numeric | Student (key) |
| SSFNAM | Char | Surname/name part 1 (name built via ARR004) |
| SSLNAM | Char | Name part 2 |
| SSONAM | Char | Name part 3 |

The student name displayed on a list row is built from these three components by the
name-builder utility (ARR004).

#### 9A.3.4 Student Enrolment (SSTMTM)

| Field | Type | Business meaning |
|---|---|---|
| Student number + class number | Numeric | Enrolment (key, looked up per batch student) |
| SSMCSD | Date | Enrolment start date; feeds the bill-from month (year/month) and the invoice scope |
| SSMCED | Date | Enrolment end date; zero means active (open-ended) -- the only billable kind |
| SSMLPM | Numeric | Last paid month (YYYYMM); if greater than the bill-until month the student is excluded |

#### 9A.3.5 Class Master (SGMCLS)

| Field | Type | Business meaning |
|---|---|---|
| Class number | Numeric | Class (key) |
| STRNUM | Numeric | School number of the class (used in the per-row authority check) |
| SGUNUM | Char | Course unit the class belongs to |

#### 9A.3.6 Course Unit (SGMCCU)

| Field | Type | Business meaning |
|---|---|---|
| SGUNUM | Char | Course unit code (key) |
| SGUSNM | Char | Course unit name shown on the list rows |

#### 9A.3.7 Invoice Header (SPMIVHL2)

| Field | Type | Business meaning |
|---|---|---|
| SIHNUM | Numeric | Invoice number (key of the detail scan) |
| SIHSTS | Char | Header status; only A, W, C, F, R or X headers are scanned |
| Student number / student type / class / start date | -- | Logical (L2) key scope of the header scan; student type is fixed to '1' in this module |

#### 9A.3.8 Invoice Detail (SPMIVD)

| Field | Type | Business meaning |
|---|---|---|
| SIHNUM | Numeric | Invoice number (key, one scan per qualifying header) |
| SIDSTS | Char | Detail status; F/R/X means a completed invoice line (student excluded); A/C/W means an open line (its month becomes the bill-from month) |
| SIDYMN | Numeric | Billing year/month (YYYYMM) of the invoice line |

#### 9A.3.9 Menu User Profile (MENUPRF)

| Field | Type | Business meaning |
|---|---|---|
| User profile (QUSER) | Char | Signed-in user profile (key) |
| ADDMENUSR | Numeric | Internal user number; zero when no record exists (used in the SGM527 authority checks) |

#### 9A.3.10 Menu Control (MENUCTL)

| Field | Type | Business meaning |
|---|---|---|
| Control key 1 | Char | Control record (key) |
| CTLCTR | Char | Control-centre title shown on screen |
| CTLSCR | Char | Control-screen title shown on screen |

#### 9A.3.11 Error Messages (ERR)

| Field | Type | Business meaning |
|---|---|---|
| (sequential messages) | Char | 17 numbered 60-character error texts; the program copies the selected text to the error line. Physical file definition is "Unable to determine from source code." (not staged); texts are visible in the RPG source table. |

### 9A.4 Relationship Descriptions

- **CUSTOMER -- SPONSOR_BATCH:** a corporate customer sponsors one or more batches; each
  batch record carries the customer number, used to display the sponsor name.
- **CLASS_MASTER -- SPONSOR_BATCH:** a batch is created for a class; the batch record
  carries the class number (and the class master supplies the school and course unit).
- **CLASS_MASTER -- COURSE_UNIT:** each class belongs to one course unit, looked up for
  the list-row unit name.
- **SPONSOR_BATCH -- STUDENT_ENROLLMENT:** each batch student row is matched against the
  student's enrolment in the batch class; only an active (no end date) enrolment produces
  a billable row.
- **STUDENT_MASTER -- STUDENT_ENROLLMENT:** each enrolment belongs to one student; the
  student name is looked up for the row display.
- **CLASS_MASTER -- STUDENT_ENROLLMENT:** each enrolment is in one class.
- **STUDENT_ENROLLMENT -- INVOICE_HEADER:** an enrolment (student + type '1' + class +
  start date) is the scope of the invoice header scan; headers with status A/W/C/F/R/X
  are examined.
- **INVOICE_HEADER -- INVOICE_DETAIL:** each scanned header's detail lines are read; a
  completed line (F/R/X) excludes the student, an open line (A/C/W) supplies the
  bill-from month.

### 9A.5 Key Design Notes

- Entity names in the diagram are business terms; physical file names appear only in the
  metadata block, the overview table and the definitions, per the Business View v2
  standard.
- The module is **read-only** against every master file; it creates no records itself.
  The actual invoice creation is performed by the not-staged generator program
  (SPM931CL).
- SPMIVHL2 is a logical view (keyed by student, student type, class and start date) over
  the invoice header file; the 06/06/2008 source note records a recompile of the header
  file after a field was added.
- The sponsor batch file holds both the batch record and the per-student rows, read
  sequentially by relative position -- a single-file header/lines pattern.
- MENUPRF and MENUCTL are system-control entities, not part of the billing data model;
  they are included because the module depends on them for the user number and screen
  titles.

## 10. Validation Rules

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

## 11. Business Objects

| Object | Where | Purpose |
|---|---|---|
| Sponsor batch selection | Entry screen | Batch # + bill-until month |
| Billable student row | In-session subfile (SCRN4) | Student + school + class + unit + bill-from month + row action |
| Sponsor customer name | Derived (ARCUST / ARR004) | Display on the list header |
| Bill-from month | Derived (enrolment start or open invoice) | Start month passed to the invoice generator |
| O/S invoice | Created by SPM931CL (not staged) | The actual outstanding invoice (behaviour "Unable to determine from source code.") |

## 12. Database Analysis

### 12.1 File-by-file role

| File | Open | Access | Use |
|---|---|---|---|
| SPM930FM | Display | read/write | SCRN1 entry, SCRN4 subfile, SCRN3 subfile control, SCRN5 row-action help |
| MENUPRF | Disk | read (chain by user) | Internal user number (zero when absent) |
| MENUCTL | Disk | read (chain 1) | Control-centre / control-screen titles |
| SPMSPR | Disk | read (chain / setll / read) | Sponsor batch header + student rows (source of the list) |
| ARcust | Disk | read (chain) | Sponsor customer name components |
| SSTMST | Disk | read (chain) | Student name components |
| SSTMTM | Disk | read (setll / read) | Enrolment start/end dates, last paid month (eligibility) |
| SGMCLS | Disk | read (chain) | Class school number and course unit code |
| SGMCCU | Disk | read (chain) | Course unit name |
| SPMIVHL2 | Disk | read (setll / read) | Invoice header status scan (outstanding check) |
| SPMIVD | Disk | read (setll / read) | Invoice detail status and billing month |
| ERR | External | read | 17 numbered error message texts |

### 12.2 ERD Diagram

See section 9A.2 (Figure 4, mermaid erDiagram).

## 13. Data Flow

1. **Input:** user enters the sponsor batch # and bill-until month on SCRN1; Cmd 02
   (SPM864) and the roll keys feed the batch #.
2. **Derivation:** sponsor batch -> customer number -> customer name (business name or
   built via ARR004); student row -> student name (ARR004), class school + course unit
   (SGMCLS/SGMCCU); system date (DAT508/DAT507) -> maximum billable month.
3. **Validation:** batch existence (SPMSPR), bill-until format (SGM525), year range
   (DAT506), one-year cap (computed), school authority (SGM527 on the 'B' action).
4. **List build:** SPMSPR student rows -> SSTMTM (active enrolment, last paid month) ->
   CHKOS over SPMIVHL2/SPMIVD (completed-invoice exclusion, open-invoice month carry) ->
   bill-from month -> SCRN4 subfile rows.
5. **Output:** on 'B', SPM931CL is called with student/class/start/bill-from/bill-until;
   a success or failure message is shown. The module itself writes no master records.

## 14. User Interface Analysis

### 14.1 SCRN1 -- Entry screen

| Field (business) | Behaviour |
|---|---|
| Date / Time banner | System date and time (display only) |
| Corporate Sponsor Batch | Editable; Cmd 02 search; roll keys page; re-highlighted on error |
| O/S To Be Billed Until (YYYYMM) | Editable; mandatory; re-highlighted on error |
| Error line | Validation messages (section 10 of the wiki) |
| Keys | Cmd 01 Return, Cmd 02 Srch Sponsor Batch, Cmd 07 Accept |

### 14.2 SCRN3/SCRN4 -- List screen

| Field (business) | Behaviour |
|---|---|
| Batch # | Display (from the selected batch) |
| Customer # | Display |
| Customer name | Display (business name or built name) |
| O/S Bill Until | Display (the accepted bill-until month) |
| Student rows (subfile, 12 per page, 13 buffer) | Row action (B/S/M), student #, student name, school #, class #, course unit, "Bill Mth" (bill-from month) |
| Keys | Cmd 01 Return, roll keys; row actions B (Generate Bill), S (Student Class), M (Student Master) |

### 14.3 SCRN5 -- Row-action help screen

Shows the row-action key help: Cmd 01 (End), 'B' (Generate Bill for this student), 'S'
(Student Class), 'M' (Student Master), Roll Keys to Page.

## 15. Reports

No printer file is used by the staged program; the module produces no printed report.
The display file carries the PRINT keyword, but no print routine is invoked in the
staged source.

## 16. External Interfaces

### 16.1 Program Calls -- External and Callee Programs

| # | Target | Caller | Purpose | Availability |
|---|---|---|---|---|
| 1 | SGM580 | SPM930CL | School user authority check ('SCH', level 1, PRGNM 'SPM930') | Available |
| 2 | SPM930 | SPM930CL | Main program | Available (staged) |
| 3 | SPM864 | SPM930 | Sponsor batch search (Cmd 02, 'M' flag) | Available |
| 4 | SGM527 | SPM930 | School access authority check | Available (staged _SUBPROGRAMS) |
| 5 | DAT508 | SPM930 | System date (with century) | Available (staged _SUBPROGRAMS) |
| 6 | DAT507 | SPM930 | Date format conversion (DMY/YMD) | Available (CTLSRC) |
| 7 | SGM525 | SPM930 | Bill-until calendar-date validation | Available (staged _SUBPROGRAMS) |
| 8 | DAT506 | SPM930 | Bill-until year-range validation | Available (staged _SUBPROGRAMS) |
| 9 | ARR004 | SPM930 | Customer/student name builder | Available (staged _SUBPROGRAMS) |
| 10 | SPM931CL | SPM930 | Invoice generator (row 'B', returns 'OK'/error) | Not found |
| 11 | SST604 | SPM930 | Student Class enquiry (row 'S') | Available (staged) |
| 12 | SST646 | SPM930 | Student Master enquiry (row 'M') | Available (staged _SUBPROGRAMS) |

### 16.2 Display Files

| File | Formats | Used by |
|---|---|---|
| SPM930FM | SCRN1, SCRN4 (SFL), SCRN3 (SFLCTL), SCRN5 | SPM930 |

## 17. Error Handling

- All validation failures raise a numbered message (7, 8, 11, 12, 14, 17, and the
  DAT506-supplied year-range message) on the error line and return the user to the entry
  screen (GOTO START); no data is lost on re-entry.
- Row-action failures on the list screen (unauthorised school, generator failure) show
  the corresponding message (14, 16) and keep the user on the list screen; the subfile is
  rebuilt.
- A non-'OK' return from SPM931CL is reported as "No invoice generated/encountered
  error.Pls inform ITD." with no further detail; the generator's internal error handling
  is "Unable to determine from source code." (SPM931CL not staged).
- Returning from the entry screen at any point ends the run with nothing generated.

## 18. Security

- Entry gate: SGM580 (group 'SCH', minimum level 1, PRGNM 'SPM930' -- the main program's
  name; no program-name mismatch). The user's profile, internal number, user level,
  school number and special level are carried in the controller's parameter list. A
  failed check ends the run at once (ENDPGM) with no screen shown.
- School scope: SGM527 is re-checked twice -- on the batch-not-found path (against the
  default school) and before every 'B' invoice action (against the school of the
  student's class).
- No user-identifiable authorisation data is written to any record; the module is
  read-only against all master files.
- Access is otherwise enforced by the calling menu and IBM i object authority.

## 19. Program Call Hierarchy

> **Figure 3 -- Call Hierarchy**
> Rendered image (to be created separately): `diagrams/fig3_call_hierarchy.jpg`

```mermaid
flowchart TD
    L1[Level 1: Menu S630 Crt New O/S For Corporate Student] --> L2[Level 2: SPM930CL controller]
    L2 --> L3a[SGM580 auth gate]
    L2 --> L3b[SPM930 main program]
    L3b --> L4a[SPM864 sponsor batch search]
    L3b --> L4b[SGM527 school authority]
    L3b --> L4c[SGM525 date format]
    L3b --> L4d[DAT506 year range]
    L3b --> L4e[DAT508 system date]
    L3b --> L4f[DAT507 date convert]
    L3b --> L4g[ARR004 name builder]
    L3b --> L4h[SPM931CL invoice generator]
    L3b --> L4i[SST604 student class enquiry]
    L3b --> L4j[SST646 student master enquiry]
```

| Level | Program | Count |
|---|---|---|
| 1 | Menu S630 | 1 |
| 2 | SPM930CL | 1 |
| 3 | SGM580, SPM930 | 2 |
| 4 | SPM864, SGM527, SGM525, DAT506, DAT508, DAT507, ARR004, SPM931CL, SST604, SST646 | 10 |

## 20. Component Dependency Diagram

> **Figure 2 -- Component Dependency**
> Rendered image (to be created separately): `diagrams/fig2_component_graph.jpg`

```mermaid
flowchart TD
    M[Menu S630] --> CLP[SPM930CL controller]
    CLP --> A1[SGM580 auth]
    CLP --> P[SPM930 main program]
    P --> B1[SPM864 sponsor batch search]
    P --> B2[SGM527 school authority]
    P --> B3[SGM525 date format check]
    P --> B4[DAT506 year range check]
    P --> B5[DAT508 system date]
    P --> B6[DAT507 date convert]
    P --> B7[ARR004 name builder]
    P --> B8[SPM931CL invoice generator]
    P --> B9[SST604 student class enquiry]
    P --> B10[SST646 student master enquiry]
    P --> F1[SPM930FM display file]
    P --> F2[SPMSPR sponsor batch]
    P --> F3[ARCUST customer]
    P --> F4[SSTMST student master]
    P --> F5[SSTMTM enrolment]
    P --> F6[SGMCLS class master]
    P --> F7[SGMCCU course unit]
    P --> F8[SPMIVHL2 invoice header]
    P --> F9[SPMIVD invoice detail]
    P --> F10[MENUCTL / MENUPRF]
    P --> F11[ERR error messages]
```

## 21. Logical Architecture

- **Presentation:** 5250 display screens (SCRN1 entry; SCRN3/4 overlay list with a
  13-row/12-page subfile; SCRN5 row-action help).
- **Business logic:** single OPM RPG program (SPM930) implementing validation, the
  billable-student list build, the outstanding-invoice scan, the bill-from month
  computation and the row actions.
- **Control/orchestration:** OPM CL controller (SPM930CL) owning the school user
  authorisation gate and the hand-off to the main program.
- **Data:** read-only master data (sponsor batch, customer, student master, enrolment,
  class, course unit, invoice header/detail) plus control files (MENUPRF, MENUCTL) and an
  external error-message file (ERR). The module writes no master records; invoice
  creation is delegated to SPM931CL.
- **External:** invoice generation performed by SPM931CL (not staged; success/failure
  only is observable here).

## 22. Diagram Index

| Figure | Topic | Mermaid source | Planned image |
|---|---|---|---|
| 1 | Process flow | section 5.2 | diagrams/fig1_process_flow.jpg |
| 2 | Component dependency | section 20 | diagrams/fig2_component_graph.jpg |
| 3 | Call hierarchy | section 19 | diagrams/fig3_call_hierarchy.jpg |
| 4 | ERD | section 9A.2 | diagrams/fig4_erd.jpg |

## 23. Technical Observations

### 23.1 Code Complexity

- 482-line fixed-format OPM RPG with a long single main loop (GOTO/TAG based: START and
  SCR01 tags) plus four subroutines (INITS2, NEWOPT, LDSFLE, CHKOS); control flow is
  tag-based rather than subroutine-decomposed.
- The billable-student list build (LDSFLE) interleaves enrolment filtering, the
  outstanding-invoice scan (CHKOS), name building and subfile write with multiple tags
  and indicators.
- The max-month computation (system month + 12) is done with arithmetic and a carry
  adjustment rather than a date utility.

### 23.2 Notable Patterns

- Controller-managed auth gate (SGM580) followed by an unparameterised CALL to the main
  program -- the main program re-derives its own context (user number from MENUPRF).
- Single-file sponsor batch header/lines pattern: the batch record and its per-student
  rows live in SPMSPR and are read sequentially by relative position.
- Outstanding-invoice scan keyed by a composite (student, student type '1', class, start
  date) via the SPMIVHL2 logical view; the header note records that detail status 'X'
  (invoice created) was added on 05/03/2007.
- Bill-from month carry: an open invoice detail's month (A/C/W) becomes the bill-from
  month so billing continues from the month already on invoice.
- In-source error-message table (17 texts) copied to the error line by message number.
- Indicator-driven field highlighting (batch field on batch errors, bill-until/Sel on
  month/row errors).

### 23.3 Missing Documentation

- SPM931CL (the invoice generator) is not staged -- its interface is documented from the
  call site only; its internal behaviour is "Unable to determine from source code."
- SST604 and SST646 are staged elsewhere, but their internal behaviour is out of scope
  here; only the call interface is documented.
- The staged RPG copy has no D-spec section; work fields (XPSBCH, XFLAG, WFRYM, WSMTH,
  WEMTH, TYPE, ERRFDT, QUTCDA, QNUSR#, QTRNUM, etc.) are used but their declarations are
  not visible -- meaning documented behaviourally from usage.
- The ERR external file (name/library/record layout) is not staged; only the 17 message
  texts are visible in the source.
- Business meaning of the SPMSPR fields SPSCDT, SPSCTI and SPSCID (initialised, not
  displayed) is "Unable to determine from source code."
- Indicator 11 is set at start-up but does not appear in the staged display file; its
  effect is "Unable to determine from source code."

### 23.4 Commented-out / removed code

| Lines | Change marker | What is noted |
|---|---|---|
| 423-425 | 05037C | Header status OREQ F, R and X added to the outstanding-invoice scan (active lines, dated 05/03/2007) |
| 432 | 05037C | Detail status OREQ 'X' (invoice created) added to the completed-invoice test (active line, dated 05/03/2007) |
| (header) | 050307 | "Include SIDSTS='X' for invoice created" change note |
| (header) | 060608 | "Recompile SPMIVH add new field" -- the invoice header file was recompiled after a field was added; SPM930 reads it via the SPMIVHL2 logical view |

No column-7 commented-out code lines (column 7 = '-') are present in the staged SPM930
source. The 05037C lines are active code carrying a dated change marker, not
commented-out code.

## Appendix A: Dependency Inventory

### A.1 Database Files

| File | Role | Availability |
|---|---|---|
| SPM930FM | Display file (staged) | Available |
| SPMSPR | Sponsor batch header + student rows | Available (SCSRC family, read-only use) |
| ARcust | Sponsor customer master | Available (SCSRC family, read-only use) |
| SSTMST | Student master | Available (SCSRC family, read-only use) |
| SSTMTM | Student class enrolment | Available (SCSRC family, read-only use) |
| SGMCLS | Class master | Available (SCSRC family, read-only use) |
| SGMCCU | Course unit | Available (SCSRC family, read-only use) |
| SPMIVHL2 | Invoice header (logical) | Available (SCSRC family, read-only use) |
| SPMIVD | Invoice detail | Available (SCSRC family, read-only use) |
| MENUPRF | Menu user profile | Available (CTLSRC) |
| MENUCTL | Menu control | Available (CTLSRC) |
| ERR | Error message file | Not found (external file; definition not staged) |

(Physical file definitions are not staged in this folder; availability marks reflect the
program family and staged staging. File layouts documented only where fields are
referenced in the staged RPG.)

### A.2 Programs

| Program | Availability |
|---|---|
| SGM580 | Available |
| SPM930 | Available (staged) |
| SPM864 | Available (staged, S633 folder) |
| SGM527 | Available (staged _SUBPROGRAMS) |
| DAT508 | Available (staged _SUBPROGRAMS) |
| DAT507 | Available (CTLSRC) |
| SGM525 | Available (staged _SUBPROGRAMS) |
| DAT506 | Available (staged _SUBPROGRAMS) |
| ARR004 | Available (staged _SUBPROGRAMS) |
| SPM931CL | Not found |
| SST604 | Available (staged) |
| SST646 | Available (staged _SUBPROGRAMS) |

### A.3 Display Files

| File | Availability |
|---|---|
| SPM930FM | Available (staged) |

### A.4 Printer Files

None used by the staged program.

### A.5 Summary

- 3 staged files for this module (CLP, RPG, DSPF).
- 12 external program calls: 11 Available (SGM580, SPM930, SPM864, SGM527, DAT508,
  DAT507, SGM525, DAT506, ARR004, SST604, SST646) and 1 Not found (SPM931CL).
- 1 display file staged; 0 printer files.
- 1 external file (ERR) not staged.

## Appendix B: Source Code Listing

### B.1 Source File Index

| File | Lines | Staged path |
|---|---|---|
| SPM930CL.CLP | 27 | 01_SOURCE_FILE/SPM930CL_Crt_New_OS_For_Corporate_Student/SPM930CL.CLP |
| SPM930.RPG | 482 | 01_SOURCE_FILE/SPM930CL_Crt_New_OS_For_Corporate_Student/SPM930.RPG |
| SPM930FM.DSPF | 154 | 01_SOURCE_FILE/SPM930CL_Crt_New_OS_For_Corporate_Student/SPM930FM.DSPF |

Full text in the staged source folder.

## Appendix C: Prompt Version History

| Version | Date | Standard |
|---|---|---|
| 2.0 | December 2026 | Business View v2 (S601-S765 batch spec; S401-S450 shared standard sections 1-8) |

## Appendix D: Program Call Matrix

### D.1 SPM930CL (controller)

| CALL target | Purpose | Where staged |
|---|---|---|
| SGM580 | School user authority gate ('SCH', level 1, 'SPM930') | _SUBPROGRAMS (SGM580.rpg) |
| SPM930 | Main program (no parameters) | This module folder |

### D.2 SPM930 (main program)

| CALL target | Purpose | Where staged |
|---|---|---|
| DAT508 | System date (with century) | _SUBPROGRAMS (DAT508.rpg) |
| DAT507 | DMY/YMD date conversions | CTLSRC (confirmed available) |
| SPM864 | Sponsor batch search (Cmd 02, 'M' flag) | 01_SOURCE_FILE/SPM864CL_Corporate_Student_Batch_Enquiry |
| SGM527 | School access authority check (batch path and row 'B') | _SUBPROGRAMS (SGM527.rpg) |
| SGM525 | Bill-until calendar-date validation | _SUBPROGRAMS (SGM525.rpg) |
| DAT506 | Bill-until year-range validation | _SUBPROGRAMS (DAT506.rpg) |
| ARR004 | Customer/student name builder | _SUBPROGRAMS (ARR004.rpg) |
| SPM931CL | Invoice generator (row 'B', returns 'OK'/error) | Not found |
| SST604 | Student Class enquiry (row 'S') | 01_SOURCE_FILE/SST604_Student_Class_Enquiry |
| SST646 | Student Master enquiry (row 'M') | _SUBPROGRAMS (SST646.rpg) |
