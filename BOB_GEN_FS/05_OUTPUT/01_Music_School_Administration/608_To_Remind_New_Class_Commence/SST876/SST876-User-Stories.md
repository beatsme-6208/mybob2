# To Remind New Class Commence
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the To Remind New Class
Commence module (SST876CL/SST876) from the perspective of the people who use it.
Stories are written in plain business language, grouped by theme, so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | To Remind New Class Commence |
| Primary Program | SST876 |
| Controller | SST876CL |
| Menu | Music School Administration -- S608 "To Remind New Class Commence" (calling program SST876CL; on-screen option number not confirmed from source) |
| Business Area | Music School Administration -- Student / SMS |
| Primary Users | School administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST876CL.CLP, SST876.RPG, SST876FM.DSPF (staged) |

---

## Story Map Overview

The 6 user stories in this document are grouped into 3 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Preparing the Reminder | US-002, US-003 | Picking the class, confirming the commencement date/time, and reviewing the message |
| Epic 3: Selecting Students and Sending | US-004, US-005, US-006 | Choosing recipients, accepting into the SMS chain, and aborting safely |

---

## How to Access This Module

This module is accessed from the Music School Administration menu (menu row S608).
Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- S608 To Remind New Class Commence | (option number not confirmed from source) | SST876CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Class Commencement Reminder

**As a** School administration user,
**I want to** be sure that only authorised staff can open the class commencement
reminder,
**so that** student phone numbers and SMS content are only handled by authorised staff.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH'), then only users
  with a School User account and access level 1 or higher are allowed in.
- Given an authorised user passes the access check, then the user's internal user
  number and default school are resolved, per-session work storage is prepared, and the
  reminder screen opens.
- Given an unauthorised user attempts to open the module, then the screen never appears
  and the user is returned to the previous menu without an error message.
- Given I select a class that belongs to a school other than my default school, then
  the system checks whether I am authorised for that school; if I am not, the message
  "You are not authorised to send sms for this class." is shown and the class is
  rejected.

**Business Rules Covered:** BR-001, BR-002, BR-003

#### User Interface

No screen is presented during the access check. The check runs silently before any
screen is displayed. (Green-screen title: 'Send SMS To Remind Class Commencement', DDS
record formats SCRN1/SCRN2/SCRN3/SCRN4.)

---

## Epic 2: Preparing the Reminder

---

### US-002 | Select a Class and See the Contact and Message Preview

**As a** School administration user,
**I want to** pick the class whose commencement I want to remind, and immediately see
which school contact will be the sender and what the SMS will say,
**so that** I can confirm the message before anyone receives it.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I enter a Class # and press Enter, then a blank number is rejected with
  "Please enter a valid class number." and a non-existent class is rejected with
  "Class # <number> does not exist !".
- Given I press Cmd02 (Search Class #), then the class search opens for my default
  school and a chosen class number fills the Class # field.
- Given a valid class is accepted, then the screen shows the course unit, the school
  contact number and the name that will appear in the SMS, and the message preview
  built from SMS message template 7.
- Given the class has no schedule at all, then "Class Commencement Time is not found,
  please check the class !" is shown.
- Given the school has exactly one 'S' (SMS) contact in the school contact file, then
  the contact number and name are auto-filled without any further action.
- Given the school has no SMS contact phone or name after the auto-fill and the
  contact selection is offered, then "Contact phone number not found.Pls check SMS
  school contact file." or "Store Name is blank, check School Contac# !" is shown.
- Given I press Cmd03 (School Contact#), then the school contact selection program
  opens so I can choose a different contact.
- Given I press Cmd05 (View Class Detail), then the class detail program opens for the
  selected class.
- Given SMS message template 7 is missing or not active, then the module cannot
  proceed ("Template Message is not active, not allow to send." when inactive).

**Business Rules Covered:** BR-004, BR-005, BR-008, BR-020

#### User Interface

Screen 1 (SST876-1): Class #, Commencement Date, Commencement Time, School Contact#,
Name Appeared in SMS, course unit, message preview box (380 characters), and the
standing notice that all SMS sent will be logged and that I am responsible for the
message contents. Command keys: Cmd01 Return, Cmd02 Search Class #, Cmd03 School
Contact# (with class), Cmd05 View Class Detail (with class), Cmd07 Accept.

---

### US-003 | Confirm or Adjust the Commencement Date and Time

**As a** School administration user,
**I want to** see the commencement date and time suggested for the class and, if
needed, change them,
**so that** the reminder matches the actual first lesson (including re-commencements or
adjusted schedules).

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a valid class is accepted, then the Commencement Date defaults to the class's
  actual commencement date.
- Given the class has a schedule row covering the current month, then the Commencement
  Time defaults to that row's start time; otherwise the latest schedule row's start
  time is used.
- Given I change the Commencement Date or Time, then the new values are used in the
  message preview and in the final SMS (the values are written as DD/MM/YYYY and
  HH:MM into the message slots).
- Given I enter a commencement date that is not a valid calendar date, then
  "Commencement Date must be in DDMMYYYY format." is shown and the date field is
  highlighted.
- Given I enter a date outside the allowed year range, or a date that does not exist
  in the inventory calendar, then the corresponding error (year-range message from
  the options, or "Class commencement date not found in inventory calendar.") is
  shown and the date field is highlighted.
- Given the class's actual commencement date is before today, then "Class
  commencement Date must be >= System Date." is shown (new classes only).
- Given I enter a blank time, a time outside 0000-2359, or a time that is not after
  the current time when the date is today, then the matching error is shown and the
  time field is highlighted.
- Given the commencement time falls outside the school's operation hours for that
  day, then "Comme cement lesson time not within operation hour." is shown and the
  time field is highlighted.

**Business Rules Covered:** BR-006, BR-007, BR-009

#### User Interface

Screen 1 fields: Commencement Date (day/month/year, blank allowed at input but
validated on Enter), Commencement Time (HH:MM, blank allowed at input but validated
on Enter). A day-of-week display field shows the full day name resolved from the
inventory calendar row for the validated date (the 3-character day code goes into
the message; see US-005).

---

### US-004 | Choose Which Students Receive the Reminder

**As a** School administration user,
**I want to** see every student of the class with a usable mobile number and pick who
gets the SMS,
**so that** the reminder goes to the right students and I do not waste the school's
SMS balance.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd07 (Accept) on the first screen, then the student selection screen
  opens showing the class number, school name, course unit, class actual start/end
  dates, and the lesson day, start/end times, and teacher for the schedule covering
  today (or the latest schedule's teacher as a fallback).
- Given the student list, then each row shows the selection flag, student #, student
  name, enrolment start and end dates, the mobile number to be used, and the source of
  that number (student/father/mother/guardian).
- Given a student has a birth date and the calculated age is below the age limit set
  in the options file, then the student's own number is not considered at all and the
  household phone list is used instead.
- Given a student's own mobile number is present and valid (and the age limit above is
  not exceeded), then that number is shown and the row is selectable.
- Given the student has no usable own number, then the first valid household number
  (local +65 format) is used and marked with its contact type; given no usable number
  exists, then the row is shown but not selectable.
- Given the number of selectable students exceeds the school's remaining SMS balance,
  then "SMS bal qty is not sufficient for this class to send message." is shown and the
  reminder cannot proceed.
- Given no student is selectable at all, then "There is no student record selected for
  SMS to be sent." is shown.
- Given I key 'X' in the Sel column of a selectable row, then that student is selected;
  given I key any other value, then it is cleared with "Pls use 'X' to select student."

**Business Rules Covered:** BR-010, BR-011, BR-012, BR-013, BR-014, BR-015, BR-020

#### User Interface

Screen 2 (SST876-2, subfile of 8 rows per page, 7 visible): header with class, school,
course unit, dates, day/time/teacher; message preview; subfile columns Sel,
Student#/Name, Start Date, End Date, Mobile#, From. Command keys: Cmd01 Return,
Cmd03 Class Details, Cmd07 Accept, roll keys to page.

---

## Epic 3: Selecting Students and Sending

---

### US-005 | Accept the Selection and Hand It to the SMS Sending Chain

**As a** School administration user,
**I want to** finalise my selection with one action and have the reminder queued for
sending and logging,
**so that** the SMS goes out consistently and the send is auditable.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given at least one student row is marked 'X' and I press Cmd07 (Accept), then for
  each selected student the system stores one detail record (student, name, mobile
  number, class, sending school, teacher, lesson times) and one personalised message
  record (the template 7 text with the student's own name, the course unit, the
  commencement date/time, and the school contact number) in the session storage.
- Given the selection is accepted, then the sending program is invoked with the message
  source ('By Class #'), the message type (from school), the source type
  (customer/student), the sending school, and the message texts.
- Given the acceptance is complete, then the session storage is cleaned up whether or
  not the send was invoked.
- Given no row is marked 'X' when I press Accept, then "There is no student record
  selected for SMS to be sent." is shown and nothing is queued.
- Given the exact behaviour of the sending program (dispatch and logging), then it is
  Unable to determine from source code (the sending program is not staged); the screen
  notice states that all SMS sent will be logged.

**Business Rules Covered:** BR-016, BR-017, BR-019

#### User Interface

No additional screen: Accept on screen 2 processes silently and the program returns to
the calling menu.

---

### US-006 | Leave Without Sending (Safe Abort at Any Screen)

**As a** School administration user,
**I want to** be able to back out of the module at any point without sending anything,
**so that** I never accidentally send a reminder I have not finished preparing.

**Priority:** P1 -- Should Have | **Confidence:** High

#### Acceptance Criteria

- Given I press Cmd01 (Return) on the first screen, then the module ends, the send
  program is not invoked, and the session storage is cleaned up.
- Given I press Cmd01 (Return) on the student selection screen, then I return to the
  first screen without losing the class I had selected.
- Given I leave the module in any way other than a completed Accept on the student
  screen, then no SMS is sent.

**Business Rules Covered:** BR-018, BR-017

#### User Interface

Cmd01 (Return) is available on both screens.

---

## Known Gaps and Business Risks

- **Sending program not staged:** the SMS sending/logging program (SST895), the school
  contact selection program (SST862), and the mobile format checker (CHKMBL) are called
  but not in staging; their exact behaviour is Unable to determine from source code.
- **Validation depends on maintained reference data:** the commencement date must
  exist in the inventory calendar, the year must be inside the options year range,
  and the time must fall inside the school's operation-hours slots; missing or
  unmaintained reference data blocks reminders for the affected dates.
- **Day-of-week slot depends on calendar data:** the day-of-week position in the
  message is filled from the inventory calendar row's day code via the day-code
  table; if the row exists but its day code is not in the table, the slot stays
  blank.
- **Hard-coded template:** the message always uses SMS template 7; missing or
  deactivated template 7 blocks the module.
- **Work-file handover:** the accepted selection exists only in per-session work
  storage until the sending program processes it; it is zeroed on exit.

---

## Considerations for Modernisation

1. **Recover or rebuild the SMS chain** (SST895, SST862, CHKMBL) before migration so
   that sending, logging, and phone-format rules can be verified.
2. **Modernise the date/time validation** (calendar check, year range, time range,
   same-day time, operation hours) that is active but driven by legacy helpers and
   hard-coded reference data, with clearer error messages.
3. **Keep the day-of-week slot consistent with the inventory calendar** (or derive the
   day name directly from the date).
4. **Make the template number configurable** instead of hard-coded.
5. **Replace the work-file handover with a persistent, auditable send queue.**

---

*End of SST876 User Stories (Business View v2.0)*
*Stories traced to local staged source: SST876.RPG, SST876CL.CLP, SST876FM.DSPF*
*Document standard: Business View v2 | December 2026*
