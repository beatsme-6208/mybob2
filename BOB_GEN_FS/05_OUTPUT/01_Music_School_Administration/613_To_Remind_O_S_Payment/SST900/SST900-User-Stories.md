# To Remind O/S Payment
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
Module: S613 | Primary Program: SST900 | Controller: SST900CL

---

## About This Document

This document captures the user stories for the **To Remind O/S Payment** module
(menu S613). Each story is written from the point of view of a school administration
user who reminds a student, or the student's parent/guardian, of an outstanding payment
by SMS. Business rules referenced as BR-xxx are defined in
`SST900-Business-Rules-Wiki.md`.

## Metadata

| Item | Value |
|---|---|
| Module | S613 To Remind O/S Payment |
| Menu caller | SST900CL (controller) |
| Main program | SST900 |
| Display file | SST900FM (SCRN1 entry, SCRN2/SCRN3 review list, SCRN4 exit control) |
| Persona | School administration user (authorised 'SCH' school user, minimum level 1) |
| Source basis | Staged SST900CL.CLP, SST900.RPG, SST900FM.DSPF only |

## Story Map Overview

| Epic | Stories |
|---|---|
| 1. Entry, Security and Session Setup | US-001, US-002, US-003 |
| 2. Choosing The Student And School | US-004, US-005, US-006 |
| 3. Recipient Contact, Phone And Message Preview | US-007, US-008, US-009 |
| 4. Review, Balance Check And Sending | US-010, US-011, US-012, US-013 |

## How to Access This Module

From the Music School Administration menu, select **To Remind O/S Payment** (S613).
The controller authorises the user, prepares the session workspace, and opens the entry
screen. Only one SMS (to one recipient) can be sent per run.

---

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a school user, I am checked against the school user authority table (group 'SCH',
minimum access level 1, program 'SST900') before anything else, so that only authorised
school staff can send payment reminders.
Acceptance criteria:
- Given I am not authorised, when I select the menu, then the module ends without
  showing any screen (BR-001).
- Given I am authorised, when the check passes, then my internal number, level, school
  and special level are available to the program.

### US-002 | Get a clean temporary workspace for every session
As a user, each run gets its own temporary batch and message workspace that is cleared
at start and removed at the end, so an interrupted previous run can never mix its
message into my run.
Acceptance criteria:
- Given a previous run was interrupted, when I start, then any leftover records in the
  workspace are deleted before the first screen (BR-003).
- When my run ends for any reason, then the workspace members are removed (BR-002).

### US-003 | See the fixed SMS template and the late-charge notice before entering anything
As a user, when the screen opens I see the wording of the fixed template (number 17)
that will be used, and a notice reminding me to ensure the late administration charge
is generated before sending, so the amount I quote is up to date.
Acceptance criteria:
- Given template 17 is missing, when I use the screen, then I am told "Template# 17
  does not exist or not valid.Please check." (BR-004).
- Given template 17 is not active, when I use the screen, then I am told "Template
  Message is not active, not allow to send." (BR-004).
- The notice "Before sending this message, please ensure that late admin charge is
  generated" is visible (BR-022).

## Epic 2: Choosing The Student And School

### US-004 | Pick a student by number or by searching
As a user, I can type a student number or press Cmd02 to open the student search and
pick one, and once the student is found I see the student name and the "View
Outstanding" (Cmd04) and "View Student Class" (Cmd05) keys become available.
Acceptance criteria:
- Given a zero student number, when I proceed, then I am told "Please enter a valid
  student #." (BR-005).
- Given a number that does not resolve to a student, when I proceed, then the same
  error is shown (BR-005).
- Given a found student, then Cmd04 opens the student outstanding view and Cmd05 opens
  the student class view, each returning to the entry screen.

### US-005 | Select the school of the outstanding invoice
As a user, I enter (or keep) the school code of the invoice I want to remind, and if I
change the school the previously shown contact phone and name are cleared so I do not
accidentally sign the message with the wrong school's contact.
Acceptance criteria:
- Given a zero school code, when I proceed, then I am told "Please enter a valid school
  code." (BR-006).
- Given a school that does not exist, when I proceed, then the school error is shown
  (BR-006).
- Given I change the school to a different one, then the school name, contact phone and
  contact name are cleared and re-established (BR-006).
- Given I am not authorised for the entered school, when I proceed, then I am told
  "You are not authorised to access this school." (BR-007).

### US-006 | Be stopped when the student has no sendable outstanding balance
As a user, the system checks the student's outstanding invoices before I can proceed, so
I never send a reminder that is wrong.
Acceptance criteria:
- Given the student has no active outstanding, when I proceed, then I am told "There is
  no outstanding for this student." (BR-008).
- Given any invoice is pending for payment, when I proceed, then I am told "There is
  O/S pending for payment. Not allow to send SMS." (BR-009).
- Given my entered school is not one of the student's outstanding invoice schools, when
  I proceed, then I am told "School entered must be one of the outstanding invoice
  school." (BR-010).
- Given none of the invoice schools is one I am authorised for, when I proceed, then I
  am told "You are not authorised to send SMS for the outstanding invoice." (BR-011).

## Epic 3: Recipient Contact, Phone And Message Preview

### US-007 | Choose or auto-fill the school contact that signs the SMS
As a user, the contact that signs the message is auto-filled when the school has a
single SMS contact, or I choose one via Cmd03 (school contact selection); the contact
name I chose is shown in "Name Appeared in SMS".
Acceptance criteria:
- Given the school has exactly one SMS-type contact, then its phone and name are
  auto-filled (BR-012).
- Given no contact phone is found, when I proceed, then I am told "Contact phone number
  not found.Pls check school SMS contact file." (BR-012).
- Given no contact name is found, when I proceed, then I am told "Contact school name
  not found.Pls check school SMS contact file." (BR-012).

### US-008 | Have the recipient mobile number resolved (student, else parent/guardian)
As a user, the system decides who receives the SMS: the student's own mobile number
when it is valid, otherwise the parent's or guardian's household number; a student below
the configured household age limit goes straight to the parent/guardian. The number I
am about to send to is shown, labelled by whose number it is.
Acceptance criteria:
- Given the student's own number is present, starts with +65, and passes the mobile
  validity check, then it is used and labelled "Student's Mobile" (BR-013).
- Given the student's number is blank, does not start with +, fails validation, or the
  student is below the household age limit, then the household numbers are tried in
  order and the first valid one is used, labelled "Father's Mobile", "Mother's Mobile",
  or "Guardian's Mobile" (BR-013).
- Given no valid number can be found, when I proceed, then I am told "Student mobile
  number not found." (BR-013).

### US-009 | See the full message, with the outstanding amount, before accepting
As a user, the complete SMS text is assembled and shown in full (template 17 segments
plus the outstanding amount formatted as dollars and cents, plus the contact
introduction, contact name and contact number) before I can accept, so I know exactly
what will be sent.
Acceptance criteria:
- Given a student with an outstanding total, then the amount appears in the message
  formatted as dollars.cents with zero fills (BR-014, BR-015).
- The preview shows message part 1 (opening template + student name first character +
  middle template + amount + closing template) followed by message part 2 (contact
  introduction + contact name + contact number) (BR-014).

## Epic 4: Review, Balance Check And Sending

### US-010 | Review the student's outstanding invoices and total
As a user, before sending I can review the list of the student's outstanding invoices:
school, class (as course unit name), issue date, invoice number, payment due date,
invoice and item type, billing month, and line amount -- with the total outstanding
shown, so I can confirm the reminder relates to the right invoices.
Acceptance criteria:
- Given I move to the review screen, then the subfile lists the student's outstanding
  invoices and their positive-balance detail lines (BR-016).
- Given the list received no rows, when I try to proceed, then I am told "There is no
  record in the browse list. Please check." (BR-017).
- Cmd05 on the review screen opens the student master view and returns to the list.

### US-011 | Have the SMS balance checked before sending
As a user, the system checks that an SMS balance is available before I can review and
send, so I am not left with a failed send.
Acceptance criteria:
- Given the SMS balance value is zero, when I proceed, then I am told "SMS bal qty is
  not sufficient for this class to send message." (BR-018).
- Given the balance is non-zero, then the review screen is offered.

### US-012 | Accept and hand the message to the SMS sender
As a user, when I press Cmd07 Accept on the review screen, one batch record (time,
student, recipient mobile, school) and one message text record are written and the
controller hands them to the SMS sender program; only this path sends anything.
Acceptance criteria:
- Given I accept, then exactly one recipient record and one message text record are
  written and status 'OK' is returned to the controller (BR-019).
- Given status 'OK', then the controller invokes the SMS sender with the message
  header and the two message parts (BR-020); actual delivery behaviour is "Unable to
  determine from source code."

### US-013 | Cancel out without sending anything
As a user, I can return from the entry screen (Cmd01) or go back from the review screen
at any time and be certain nothing was sent.
Acceptance criteria:
- Given I return from the entry screen, then the run ends with status 'NK' and the
  controller skips the SMS sender (BR-021).
- Given I return from the review screen, then I am back on the entry screen with
  nothing sent (BR-021).

## Known Gaps and Business Risks

- Delivery, logging and retry behaviour of the SMS sender (SST895) are not staged:
  "Unable to determine from source code."
- The late-charge precondition is manual; a user who skips it quotes a stale amount.
- The balance check is a zero test; a low balance is not detected before sending.
- The household age limit only works when the system option record exists; otherwise
  the age rule is silently inactive.

## Considerations for Modernisation

- Make the template, age limit and balance configurable with visible values.
- Add explicit confirmation of the recipient identity (student vs parent/guardian)
  before send.
- Provide a send log viewable by the school user.
