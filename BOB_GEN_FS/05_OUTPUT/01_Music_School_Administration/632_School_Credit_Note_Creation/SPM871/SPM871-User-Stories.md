# School Credit Note Creation
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **School Credit Note Creation**
module (menu S632, program SPM871 / controller SPM871CL). Every story is traceable
to the staged source (`SPM871CL.CLP`, `SPM871.RPG`, `SPM871FM.DSPF`). Acceptance
criteria are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S632 -- School Credit Note Creation |
| Primary Program | SPM871 |
| Controller | SPM871CL |
| Menu | S632 School Credit Note Creation |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', PRGNM 'SPM871') |
| Source Files | SPM871CL.CLP (31L), SPM871.RPG (458L), SPM871FM.DSPF (208L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Security | US-001 |
| Epic 2: Selecting The Debit Note | US-002, US-003 |
| Epic 3: Reviewing The Voided Invoice Lines | US-004, US-005 |
| Epic 4: Commenting, Confirming And Printing | US-006, US-007 |
| Epic 5: Abandoning A Draft | US-008 |

## How to Access This Module

Menu S632 "School Credit Note Creation" runs controller SPM871CL. After the
school-user authorisation check (SGM580, group 'SCH', minimum level 1, program
'SPM871') succeeds, the user sees the entry screen with the date/time banner and a
single editable field: the debit note number to be credited.

## Epic 1: Entry and Security

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can create credit notes.
Acceptance criteria:
- The controller obtains the signed-on user profile and calls the school authority
  check (SGM580, group 'SCH', minimum level 1, program name 'SPM871') with the full
  parameter list (user profile, internal user number, user level, program name,
  cancel code, school number, special level).
- If the returned cancel code is not 'OK', the controller ends immediately and no
  screen is shown.
- On success, my internal user number and school number are available to the program
  and the entry screen is displayed.

## Epic 2: Selecting The Debit Note

### US-002 | Pick the debit note by number, search, or roll keys
As a **school administration user**, I want to enter, search or browse to the debit
note number, so that I can target the correct debit note quickly.
Acceptance criteria:
- The debit note number field is the only required input; a zero/blank value is
  rejected with "Debit Note # must be entered."
- A number that does not exist is rejected with "Debit Note # is not valid."
- Cmd 02 opens the debit note search program SPM868 (method 'M'); a found number is
  filled into the field for validation and acceptance.
- The rollup and rolldown keys browse existing debit note numbers in sequence order
  and load the found number into the field.
- After validation, Cmd 07 (Accept) is required to proceed; any other key returns to
  the entry screen.

### US-003 | Be blocked from a debit note of a school I am not authorised for
As a **school administration user**, I want my access restricted to debit notes of
schools I am authorised for, so that I cannot credit another school's debit notes.
Acceptance criteria:
- For every valid debit note, the system runs the cross-school authority check
  (SGM527) with my internal user number and the debit note's school code.
- If I am not authorised, the error "You are not authorised to access this debit
  note." is shown and the debit note cannot be used.
- If I am authorised, processing continues to the acceptance step.

## Epic 3: Reviewing The Voided Invoice Lines

### US-004 | See exactly which invoice lines were voided on the debit note
As a **school administration user**, I want a system-built list of the debit note's
voided invoice lines with amounts, so that I can verify what the credit note will
reverse before confirming.
Acceptance criteria:
- On Accept, the system scans all detail lines of the debit note.
- A line is listed only if it has a matching credit-note-detail lookup record AND a
  matching invoice void record with a non-zero void amount.
- Each listed line shows: line number, student number, student name, course unit,
  invoice number, item year-month, and the line credit amount (void amount plus void
  GST).
- The confirmation screen header shows: debit note number, batch number, customer
  number, customer name (business name, or the assembled full name when no business
  name exists), debit note amount (total including GST), number of voided lines, and
  the invoice void amount (sum of line credit amounts).
- Line amounts and totals are computed by the system; the user cannot edit them.

### US-005 | Be told when the debit note has no voided invoices
As a **school administration user**, I want a clear error when nothing on the debit
note has been voided, so that I do not attempt an empty credit note.
Acceptance criteria:
- If the total of the voided-line amounts is zero or less, the error "There is no
  invoice voided for this debit note." is shown and the user is returned to the entry
  screen.
- The Confirm key is shown only when the void total is greater than zero.

## Epic 4: Commenting, Confirming And Printing

### US-006 | Add comments to the credit note before confirming
As a **school administration user**, I want to attach free-text comments to the
credit note, so that the reason for the credit is recorded on the document.
Acceptance criteria:
- Cmd 02 (Comment) on the confirmation screen opens the comment entry screen with up
  to 15 comment lines; Cmd 02 there adds a new line; blank lines are ignored.
- The first non-blank comment causes the credit note header to be created first (in
  "waiting" status) before the comments are stored, one record per line.
- Re-opening comment entry for a credit note that already has comments deletes the
  old comment records and replaces them with the new lines.
- Leaving the comment screen (Cmd 01 or Cmd 07) saves the comments and returns to
  the confirmation screen.

### US-007 | Confirm the credit note and have it printed
As a **school administration user**, I want one Confirm action to create and print
the credit note, so that correction of the debit note is a single controlled step.
Acceptance criteria:
- Cmd 08 (Confirm, shown only when the void total is greater than zero) writes the
  credit note header (auto-numbered as the highest existing credit note number plus
  one) and one detail line per listed line whose credit amount is non-zero.
- Each detail line records the related debit note number, the debit line sequence,
  the void amount and the void GST.
- The header records the school code, related debit note number, customer number,
  total void amount, total void GST, the currency description and rate copied from
  the debit note, the system date and time, and my user number as creator.
- After the detail lines are written, the print program SPM870CL is called with the
  new credit note number (its internal behaviour is "Unable to determine from source
  code." -- program not staged).
- The screen shows "Credit Note created and printed." and returns to the entry
  screen so another credit note can be created in the same session.
- Lines with a zero credit amount produce no detail line; if no line qualifies, the
  print step and success message are skipped and the program ends.

## Epic 5: Abandoning A Draft

### US-008 | Abandon a draft without leaving a stray record behind
As a **school administration user**, I want to leave the confirmation screen without
confirming, and have any draft cleaned up, so that I do not leave unfinished credit
notes in the system.
Acceptance criteria:
- Cmd 01 (End) on the confirmation screen returns to the entry screen with all
  working totals and subfiles cleared for a new debit note.
- If a credit note header was already created (because I had entered comments) and
  its status is still "waiting" ('W'), the header and all its comment records are
  deleted.
- A header that is no longer in "waiting" status is not deleted by this action.
- Cmd 01 (Return) on the entry screen ends the program with nothing created.
