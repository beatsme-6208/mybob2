# Crt New O/S For Corporate Student
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document lists the user stories for the **Crt New O/S For Corporate Student**
module (menu S630, programs SPM930CL / SPM930). Each story is written in business
language, from the point of view of the role that uses it, with acceptance criteria that
are testable against the staged source. Where a behaviour is delegated to a program that
is not staged, the criterion says exactly: "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module (S No) | S630 |
| Menu name | Crt New O/S For Corporate Student |
| Primary program | SPM930 |
| Controller program | SPM930CL |
| Access level | School user, minimum level 1 (SGM580, group 'SCH', program name 'SPM930') |
| Source files | SPM930CL.CLP, SPM930.RPG, SPM930FM.DSPF (staged) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Authorisation | US-001 |
| Epic 2: Selecting The Batch And Billing Period | US-002, US-003 |
| Epic 3: Reviewing Billable Students | US-004, US-005 |
| Epic 4: Acting On A Student | US-006, US-007, US-008, US-009, US-010 |

## How to Access This Module

The module is run from menu S630 **Crt New O/S For Corporate Student**. The controller
(SPM930CL) performs the school user authority check before any screen is shown. The
primary role is the **school administration user** who handles corporate sponsor
billing.

## Epic 1: Authorisation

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

## Epic 2: Selecting The Batch And Billing Period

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

## Epic 3: Reviewing Billable Students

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

## Epic 4: Acting On A Student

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

## Known Gaps and Business Risks

- The invoice generator SPM931CL is not staged; the actual invoice amounts, fee codes and
  ledger effects are "Unable to determine from source code."
- Students excluded from the billable list (end-dated enrolment, paid past the bill-until
  month, existing completed invoice) are excluded silently; there is no on-screen
  explanation of why a student is absent.
- The one-year billing cap (bill-until no more than 12 months ahead) means a badly
  arrears student cannot be fully brought up to date in a single run.
- The year-range error text for the bill-until month is supplied by the shared utility
  (DAT506) and is not visible in this program's source.

## Considerations for Modernisation

- Show the billable/excluded split explicitly (for example a "not billable" reason per
  student) instead of silently omitting rows.
- Return structured result data from the invoice generator (invoice number, amount,
  error detail) so the user gets feedback beyond "inform ITD".
- Make the 12-month cap configurable and surface the maximum billable month on the
  entry screen.
- Consolidate the batch-not-found error path into a single clear message.
