# To Remind Replacement Lesson
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the To Remind Replacement
Lesson module (SST863CL/SST863) from the perspective of the people who use it. Stories
are written in plain business language, grouped by theme, so that business stakeholders,
product owners, and testers can review them without needing to understand the underlying
technical system.

Each story follows the standard format: As a [role] I want to [do something] so that [I
get a business outcome]. Acceptance criteria describe what must be true for the story to
be considered complete.

---

## Metadata

| Field | Value |
|---|---|
| Module | To Remind Replacement Lesson |
| Primary Program | SST863 |
| Controller | SST863CL |
| Menu | Music School Administration -- Student SMS Reminders (option number not confirmed from source) |
| Business Area | Music School Administration -- Student SMS Reminders |
| Primary Users | School administration users |
| Document Version | 2.0 (Business View) |
| Generated | December 2026 |
| Source Files | SST863CL.CLP, SST863.RPG, SST863FM.DSPF (staged) |

---

## Story Map Overview

The 7 user stories in this document are grouped into 4 epics.

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Controlling who can open this module |
| Epic 2: Specifying the Replacement Lesson | US-002, US-003, US-004 | Identifying the class, entering and validating the replacement date/time, choosing the school SMS contact |
| Epic 3: Reviewing Students and the Message | US-005, US-006 | Previewing the composed SMS and selecting the students to remind |
| Epic 4: Sending the Reminder | US-007 | Controller submission of the SMS chain and cleanup |

---

## How to Access This Module

This module is accessed from the Music School Administration menu (student SMS reminder
area). Access is subject to the School User security check described in US-001.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration -- Student SMS Reminders | (option number not confirmed from source) | SST863CL |

---

## Epic 1: Access and Security

---

### US-001 | Secure Access to the Replacement-Lesson SMS Reminder

**As a** school administration user,
**I want to** be sure that only authorised staff can open the replacement-lesson SMS
reminder, and only for schools they are entitled to,
**so that** student contact details and SMS sending are controlled by the same
authorisation rules as the rest of the system.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given a staff member opens the module, when the system checks the user's identity
  against the list of registered School Users (program type 'SCH', program name 'SST863'),
  then only users with access level 1 or higher are allowed in.
- Given the access check fails, then the module never opens and the user is returned to
  the previous menu without an error message.
- Given an authorised user opens the module, then the user's internal user number and the
  user's default school are resolved and used for the subsequent checks.
- Given the user enters a class whose school is different from the user's default school,
  then the system performs a school access check (SGM527) for that class school; if the
  user is not authorised, "You are not authorised to send sms for this class." is shown.

**Business Rules Covered:** BR-001, BR-002, BR-004

#### User Interface

No screen is presented during the access check. The check runs silently before any screen
is displayed. (Green-screen title: 'SST863', screen text 'Send SMS To Remind Replacement
Lesson', DDS record formats SCRN1..SCRN4.)

---

## Epic 2: Specifying the Replacement Lesson

---

### US-002 | Identify the Class (Search and Detail View)

**As a** school administration user,
**I want to** enter a class number, search for it, and view its details,
**so that** I am certain I am reminding the right class about the replacement lesson.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I open the module, when I press Cmd02 (Search Class #), then the class master
  search program opens; if I pick a class, its number is placed in the Class # field and
  the screen revalidates.
- Given I key a class number that is zero or blank, then "Please enter a valid class
  number." is shown and the Class # field is highlighted.
- Given I key a class number that does not exist in the class master, then
  "Class #       does not exist !" is shown with my class number substituted in, and the
  Class # field is highlighted.
- Given a valid class, when I press Cmd05 (View Class Detail), then the class
  information popup (SGM601) opens and returns me to the same screen.
- Given a valid class, then the class school is resolved and used for all later checks
  (authorisation, contact lookup, operation hours); the screen header area of the student
  screen later shows the school name, course unit, actual commencement and end dates,
  day, start/end time, and teacher number and name.

**Business Rules Covered:** BR-003, BR-004, BR-005

#### User Interface

SCRN1: Class # field (row 9) with Cmd02 'Search Class #' and Cmd05 'View Class Detail'
command keys; error line at row 20; field highlighted in reverse video on error.

---

### US-003 | Enter and Validate the Replacement Date and Time

**As a** school administration user,
**I want to** enter the replacement date and time and have the system check them
automatically,
**so that** I never schedule a reminder for a past lesson, an invalid date, or a time
when the school is not operating.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given I leave the Replacement Date blank, then "Replacement Date must not be blank !"
  is shown and the date field is highlighted.
- Given I enter a date that is not a real calendar date, then "Replacement Date must be
  in DDMMYYYY format." is shown.
- Given I enter a date outside the allowed year range, then the year-range message
  supplied by the shared date check is shown.
- Given I enter a date earlier than today, then "Class Replacement Date must be >= System
  Date." is shown.
- Given I enter a date earlier than the class actual commencement date, then "Class
  Replacement Date must be >= Class Actual Start Date." is shown.
- Given I enter a date not found in the inventory calendar, then "Class replacement date
  not found in inventory calendar." is shown.
- Given a valid date, then the day name (e.g. from the shared day table) is displayed
  beside the date field and is later embedded in the SMS.
- Given I leave the Replacement Time blank, then "Replacement time must not be blank." is
  shown; given I enter an out-of-range time (not 1-2359) or more than 59 minutes, then
  "Invalid replacement time entered." is shown.
- Given the Replacement Date is today, when the Replacement Time is not after the current
  time, then "Time must be > system time, if is replacement date is today." is shown.
- Given the Replacement Time falls outside the school's operation hours for that day of
  week (as defined in the school operation day and time-slot records), then
  "Replacement lesson time not within operation hour." is shown.

**Business Rules Covered:** BR-009, BR-010, BR-011, BR-012, BR-013, BR-014, BR-015

#### User Interface

SCRN1: Replacement Date field (row 11) with the day name shown at row 11 col 39 in green;
Replacement Time field (row 13); highlighted in reverse video on error.

---

### US-004 | Select the School SMS Contact

**As a** school administration user,
**I want to** choose the school contact number and the name that will appear in the SMS,
**so that** students see the right contact reference for enquiries about the replacement
lesson.

**Priority:** P0 -- Must Have | **Confidence:** Medium (SST862 not staged)

#### Acceptance Criteria

- Given a valid class, when I press Cmd03 (School Contact #), then the school SMS contact
  lookup program (SST862) opens for the class school; if it returns a contact, the
  contact phone and the name to appear in the SMS are filled into the School Contact #
  and Name Appeared in SMS fields.
- Given I press Enter, when the school has exactly one registered SMS contact, then the
  School Contact # and Name fields are filled automatically from the school's SMS
  contact records.
- Given I press Enter with both the School Contact # and the Name still blank, then the
  system automatically retries the lookup once to fill them from the school's contact
  records.
- Given the School Contact # is still blank after the auto-fill, then "Contact phone
  number not found.Pls check SMS school contact file." is shown and the phone field is
  highlighted.
- Given the Name Appeared in SMS is still blank after the auto-fill, then "Store Name is
  blank, check School Contac# !" is shown and the phone and name fields are highlighted.
- Given valid contact values, then the contact phone number and the name are embedded in
  the composed SMS preview.

**Business Rules Covered:** BR-006, BR-007, BR-008

#### User Interface

SCRN1: School Contact # field (row 15) and Name Appeared in SMS field (row 15 col 73,
yellow highlight); Cmd03 'School Contact #' command key (visible once a class is entered).

---

## Epic 3: Reviewing Students and the Message

---

### US-005 | Preview the Composed SMS Message

**As a** school administration user,
**I want to** see the exact SMS text that will be sent before I select any student,
**so that** I can confirm the wording, the date, the time, the contact number, and the
school name before anything goes out.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given all input validations pass, then the fully composed SMS text is displayed in the
  message preview area of the input screen (the text is assembled from SMS template
  number 3, with the replacement date, day name, replacement time, contact phone, and the
  school/contact name filled into the template's reserved positions).
- Given the SMS template (number 3) is missing, then an error is shown and the preview is
  not displayed (the missing-template path currently reuses the authorisation error text
  -- see Known Gaps).
- Given the template exists but is not active (status not 'A'), then "Template Message is
  not active, not allow to send." is shown.
- Given the screen is displayed, then the standing notice "Please be reminded that all SMS
  sent will be logged. You are responsible for the message contents sent." is visible.
- Given each student is later selected, then that student's name is substituted into the
  name area of the template for that student's copy of the message.

**Business Rules Covered:** BR-016, BR-017, BR-029

#### User Interface

SCRN1: message preview line (row 5, underlined, yellow); note lines 17-18 in pink.

---

### US-006 | Review the Student List and Select Students for the Reminder

**As a** school administration user,
**I want to** see the students of the class with the phone number that will be used for
each of them, and mark exactly which students to remind,
**so that** only students with a deliverable number receive the SMS and I control the
final recipient list.

**Priority:** P0 -- Must Have | **Confidence:** High

#### Acceptance Criteria

- Given the input screen validates, when the student screen opens, then it shows the
  class details (school name, course unit, actual commencement and end dates, day,
  start/end time, teacher number and name) above the student list.
- Given a class, then the list contains the students whose enrolment period covers today:
  students whose enrolment ended before today, or who start in the future, do not appear.
- Given a listed student, then the row shows the Sel flag, student number, name, student
  start and end dates (day/month/year), the mobile number to be used, and the "From"
  source of that number (Student, Father, Mother, or Guardian).
- Given a student's age is below the system household age limit, then the system skips
  the student's own number and uses the household phone list directly, taking the first
  valid '+65' household number; the "From" column shows Father, Mother, or Guardian as
  appropriate, and the student is selectable only when such a number is found.
- Given a student's own mobile number is blank, or does not start with '+65', or fails
  the mobile validity check, then the system falls back to the household phone list and
  uses the first valid '+65' household number; the "From" column shows Father, Mother, or
  Guardian as appropriate.
- Given no usable number is found for a student (own or household), then the student is
  shown but cannot be selected.
- Given a student is flagged in the SSTMST file, then the student is shown but cannot be
  selected (business purpose of this flag: Unable to determine from source code).
- Given the class has no listed students at all, then "There is no record in the browse
  list. Please check." is shown on the student screen.
- Given I key 'X' in the Sel column of a row, then that student is counted for sending;
  given I key any other non-blank value, then the value is cleared and "Pls use 'X' to
  select student." is shown.
- Given the number of selectable students exceeds the remaining SMS balance quantity,
  then "SMS bal qty is not sufficient for this class to send message." is shown and I
  return to the input screen.
- Given there is no selectable student, then "There is no record selected for SMS to be
  sent." is shown.
- Given I am paging the list, then the subfile pages 8 rows at a time with roll-key
  paging, and Cmd03 (Class Details) reopens the class detail popup.

**Business Rules Covered:** BR-018, BR-019, BR-020, BR-021, BR-022, BR-023, BR-024, BR-025

#### User Interface

SCRN2/SCRN3: class details block (rows 4-8), student subfile (rows 12-13 headers, page of
8 rows), message preview (row 9), Cmd01 'Return', Cmd03 'Class Details', Cmd07 'Accept'
(green, visible when the list has rows), 'Roll Keys to Page' hint, error line row 22.

---

## Epic 4: Sending the Reminder

---

### US-007 | Accept and Send the SMS Reminder

**As a** school administration user,
**I want to** confirm the selection with Cmd07 and have the system send the SMS to all
selected students,
**so that** every selected student (or household contact) is reminded of the replacement
lesson without any further steps.

**Priority:** P0 -- Must Have | **Confidence:** Medium (SST895 not staged)

#### Acceptance Criteria

- Given at least one student is marked 'X' and I press Cmd07 (Accept), then the system
  stages one work record per selected student (student number, name, phone, class,
  school, teacher, class start/end times) together with one composed SMS text per
  selected student, and returns a success status to the controller.
- Given no student is marked 'X' when I press Cmd07, then "There is no record selected
  for SMS to be sent." is shown and nothing is sent.
- Given the success status is returned, then the controller calls the shared SMS sending
  program (SST895) with the message header fields (message source 'By Class #', message
  type 'From School', reference 'C' = student), the school, and the composed message
  text; the transmission and logging behaviour of SST895 is Unable to determine from
  source code.
- Given I press Cmd01 (Return) at any point instead, then no SMS is sent: the program
  returns a non-success status and the controller skips the sending step.
- Given the run finishes (sent or not), then the per-run work members are cleaned up
  (overrides removed, members zeroed) so that no data from this run is left behind.
- Given the work files contain leftover records from a previous interrupted run, then
  they are deleted at the start of the new run before anything is staged.

**Business Rules Covered:** BR-023, BR-026, BR-027, BR-028

#### User Interface

No additional screen: Cmd07 'Accept' on the student screen triggers the send chain; the
screen ends and the user returns to the calling menu.

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| SMS sender not staged | SST895 (actual transmission and logging) is not in staging; delivery confirmation, failure handling, and the logging mechanism cannot be documented. | US-007 |
| Contact lookup not staged | SST862 (school SMS contact lookup) is not staged; its search criteria and screen layout are unknown. | US-004 |
| Mobile validator not staged | CHKMBL (mobile validity check) is not staged; the exact "valid number" rules beyond the +65 prefix filter are unknown. | US-006 |
| SSTMST purpose unknown | Students found in SSTMST are silently unselectable; the file's business purpose is not provable from source. | US-006 |
| Hard-coded SMS template | The SMS wording comes from template number 3, hard-coded in the program; wording changes must happen in the SMS template maintenance area under number 3. | US-005 |
| Missing template shows wrong text | A missing template currently displays the authorisation error text instead of a "template not found" message. | US-005 |
| Age program not staged | SST509 computes the student age used for the household age-limit routing but is not staged; the exact age calculation convention is Unable to determine from source code. | US-006 |

---

## Considerations for Modernisation

1. **Configure the template.** Replace the hard-coded template number and fixed
   placeholder positions with a template-driven model (named placeholders for name, date,
   day, time, contact phone, school name).

2. **Surface the recipient decision.** Show, per student, why a number was chosen or why
   the student is unselectable (no valid +65 number, household fallback used, SSTMST
   flag), instead of a silent unselectable row.

3. **Deliverable feedback.** After the SMS chain runs, report how many messages were sent,
   any failures, and where the log entry was written (requires recovering SST895).

4. **Consolidate validation messages.** Give the missing-template case its own message
   text and centralise the error table outside the program source.

5. **Replace +65 hard-coding.** The Singapore prefix filter and country assumptions are
   hard-coded; a locale-aware configuration would support other markets.

6. **Make the household age limit explicit.** The age-limit routing (students below the
   configured limit use only the household phone list) is active code; document the
   configured limit and the intended behaviour, or make it configurable per school.

---

*End of SST863 User Stories (Business View v2.0)*
*Document standard: Business View v2 | December 2026*
