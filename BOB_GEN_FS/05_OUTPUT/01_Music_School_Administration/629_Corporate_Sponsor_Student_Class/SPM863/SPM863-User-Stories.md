# Corporate Sponsor Student Class
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Corporate Sponsor Student Class**
module (menu S629, program SPM863 / controller SPM863CL). Every story is traceable to
the staged source (`SPM863CL.CLP`, `SPM863.RPG`, `SPM863FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | S629 -- Corporate Sponsor Student Class |
| Primary Program | SPM863 |
| Controller | SPM863CL |
| Menu | S629 Corporate Sponsor Student Class |
| Access Level | School user, minimum level 1 (SGM580 group 'SCH', program name 'SPM865' as found in source) |
| Source Files | SPM863CL.CLP (27L), SPM863.RPG (680L), SPM863FM.DSPF (269L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry, Security and Session Setup | US-001, US-002 |
| Epic 2: Sponsor Batch Selection | US-003, US-004, US-005 |
| Epic 3: Viewing the Sponsor Student List | US-006, US-007 |
| Epic 4: Maintaining Sponsor Student Records | US-008, US-009, US-010, US-011 |
| Epic 5: Per-Row Drills and Exit | US-012, US-013 |

## How to Access This Module

Menu S629 "Corporate Sponsor Student Class" runs controller SPM863CL. After the
school-user authorisation check (SGM580, group 'SCH', level 1, program name 'SPM865'
as found in the staged controller) succeeds, the user sees the batch entry screen with
the date/time banner, the sponsor batch number field, and the command hints (Cmd 01
Return, Cmd 02 Search Sponsor Batch, Cmd 07 Accept, Cmd 09 Add Batch).

## Epic 1: Entry, Security and Session Setup

### US-001 | Be authorised as a school user before the module runs
As a **school administration user**, I want the system to verify my authority before
anything runs, so that only authorised school users can maintain corporate sponsor
student records.
Acceptance criteria:
- The controller obtains the signed-in user profile and calls the school authority
  check (SGM580, 'SCH', minimum level 1, program name 'SPM865' as declared in the
  staged controller).
- If the check does not return 'OK', the controller ends immediately and no screen is
  shown.
- On success, the program runs with my internal user number, user level, school number
  and special level as returned by the check.

### US-002 | Have my internal user number picked up from my menu profile
As a **school administration user**, I want my internal user number to be taken from my
menu user profile, so that the same number is used for school authority checks and is
stamped on every record I create.
Acceptance criteria:
- On start-up, the menu user profile is chained by my user profile.
- If my record exists, its 5-digit user number is used for every school access
  authority check (SGM527) in the session and is stamped as "created by" on new sponsor
  records.
- If my record does not exist, the internal user number is treated as zero.

## Epic 2: Sponsor Batch Selection

### US-003 | Search an existing sponsor batch
As a **school administration user**, I want to search the sponsor batch number, so
that I can open the batch I need without typing.
Acceptance criteria:
- Cmd 02 on the batch entry screen opens the corporate batch search (SPM864) in
  maintenance mode (flag 'M').
- The search repeats until a batch number is returned; if I cancel the search I am
  returned to the batch entry screen to retry.
- If the returned batch is found in the sponsor student master, the sponsor student
  list is loaded for it and I go to the list screen.
- If the batch is not found, the list is not reloaded, and accepting the batch is
  rejected with "Batch # is not valid."

### US-004 | Page through existing sponsor batches with the roll keys
As a **school administration user**, I want to step through existing sponsor batches
with the roll keys, so that I can browse nearby batches quickly.
Acceptance criteria:
- Roll-up on the batch entry screen moves to the next sponsor batch; at the last batch
  it wraps to the first.
- Roll-down moves to the previous sponsor batch; at the first batch it wraps to the
  last.
- The list is loaded only when the batch is accepted (Cmd 07).

### US-005 | Create a new sponsor batch for a customer
As a **school administration user**, I want to create a new sponsor batch, so that a
corporate customer's sponsorship can be recorded for its students.
Acceptance criteria:
- Cmd 09 (Add Batch) assigns the next batch number automatically: one more than the
  highest existing batch number, or 1 if none exist. The number is shown but cannot be
  changed.
- I am taken to the new-batch screen, where the customer number is mandatory
  ("Customer # must be entered.") and must exist ("Customer # is not valid.").
- Cmd 03 on the new-batch screen opens the customer search (ARR830) and repeats until a
  customer number is returned; a cancelled search returns to the new-batch screen.
- The customer name is displayed automatically: the business name when present,
  otherwise the personal name built from the name parts.
- On Cmd 07 (Accept) I go directly to the sponsor student record screen to enter the
  first sponsored student and class for the new batch.

## Epic 3: Viewing the Sponsor Student List

### US-006 | Accept the batch into the list with authority checks
As a **school administration user**, I want the batch validated and my school authority
checked before I see its student list, so that I cannot work on a batch outside my
authorised schools.
Acceptance criteria:
- Accepting with no batch number entered shows "Batch # must be entered."
- Accepting a batch that does not exist shows "Batch # is not valid."
- When the batch is found, the school of the batch's class is checked against my
  authority (SGM527); if I am not authorised, "You are not authorised to access/mtd
  this batch record." is shown and the list is not opened.
- On success, the sponsor student list for the batch is displayed.

### US-007 | See the sponsor student list for the batch
As a **school administration user**, I want to see every sponsored student-class
combination in the batch, so that I can review what the customer sponsors.
Acceptance criteria:
- The list header shows the batch number, the customer number and the customer name.
- Each row shows the student number, the student's full name, the school number, the
  class number and the course unit name.
- The list is paged (14 records per page) and the row action hints are shown ('X'
  Select, 'M' Student Master, 'S' Student Class, Cmd 09 Add Rec, Cmd 01 End).

## Epic 4: Maintaining Sponsor Student Records

### US-008 | Add a sponsor student record to a batch
As a **school administration user**, I want to add a sponsored student and class to a
batch, so that the customer's sponsorship of that student's class is recorded.
Acceptance criteria:
- Cmd 09 (Add Rec) on the list screen opens the record screen for the displayed batch
  and customer; after a new batch is created (US-005) the same screen follows the
  customer entry.
- Cmd 02 (Search Student) opens the student search (SST501); the returned student is
  validated and the student's full name is displayed.
- Cmd 03 (Search Student Class) opens the student class search (SST604) for the
  student; the returned student and class fill the fields.
- On Cmd 07 (Accept), after all validations pass (US-009), a sponsor record is written
  with the batch, customer, student, class, creation date (system date), creation time
  and created-by (my internal user number).
- After a record is created the entry fields are cleared and I can add a further
  student to the same batch without leaving the record screen.

### US-009 | Be validated before a record is created
As a **school administration user**, I want invalid sponsor record entries rejected
with clear messages, so that the sponsor master only holds correct, authorised
sponsorships.
Acceptance criteria:
- A missing student number gives "Student # must be entered."; a student not in the
  student master gives "Student # is not valid."
- A missing or not-found class gives "Class # is not valid."
- If I am not authorised for the school of the class (SGM527), "You are not authorised
  to access this class record." is shown.
- If the student has no active enrolment in the class (an enrolment is active when its
  end date is open-ended, or its end date is on/after today and different from its start
  date), "Active student class record not found." is shown.
- If the same batch + customer + student + class combination already exists, "Sponsor
  student record exist not allow to create rec." is shown.

### US-010 | View an existing sponsor student record (read-only)
As a **school administration user**, I want to open a sponsor record read-only, so that
I can see who created it and when, before deciding to delete it.
Acceptance criteria:
- Marking a list row 'X' opens the row's sponsor record, locked, with the customer,
  student, class and course unit displayed.
- The created-by user name (resolved from the internal user number), the created date
  and the created time are displayed.
- On this screen only Cmd 01 (Return) and Cmd 24 (Delete) are offered.
- If the record cannot be located by its full key, a "record in use" prompt is shown
  with "Determine who is using student rec before pressing Cmd 05" and offers to retry.
- Returning (Cmd 01) releases the record lock and goes back to the list.

### US-011 | Delete a sponsor student record, with the debit note guard
As a **school administration user**, I want to delete a sponsor record only when it has
not been billed, so that the sponsor master never loses a record that already has
debits against it.
Acceptance criteria:
- Cmd 24 (Delete) on the existing-record screen scans every debit note of the customer
  and every line of each note.
- If any debit note line carries the same student and class, deletion is blocked with
  "Debit note record exist not allow to delete this record." and the screen is
  redisplayed.
- If no matching line exists, the sponsor record is deleted and the list is reloaded.

## Epic 5: Per-Row Drills and Exit

### US-012 | Drill into the student master or student class for a row
As a **school administration user**, I want to jump from a list row to the student
master or student class enquiry, so that I can see the underlying student data.
Acceptance criteria:
- Marking a row 'M' opens the student master enquiry (SST646) for the row's student.
- Marking a row 'S' opens the student class enquiry (SST604) for the row's student.
- Marking a row 'X' is first checked against my school authority for the row's school
  (SGM527); if I am not authorised, "You are not authorised to access/mtd this batch
  record." is shown and the row is flagged.
- Any other value in the selection column is cleared without a message.
- After the changed rows are processed, the list is reloaded and redisplayed.

### US-013 | Leave at any point without making changes
As a **school administration user**, I want to leave the module at any point without
changing data, so that a mistaken session cannot affect the sponsor master.
Acceptance criteria:
- Cmd 01 on the record screen returns to the list (releasing any record lock).
- Cmd 01 on the list screen returns to the batch entry screen.
- Cmd 01 on the new-batch screen returns to the batch entry screen.
- Cmd 01 on the batch entry screen ends the program.
- No data is changed by any of these returns.

## Known Gaps and Business Risks

- The student search (SST501) and student class search/enquiry (SST604) programs are not
  staged (3-line placeholder stubs only); their screens and selection behaviour are
  "Unable to determine from source code."
- The corporate batch search (SPM864) is documented under module S633; the 'M' flag
  passed by this module selects its maintenance mode.
- The controller passes program name 'SPM865' (not 'SPM863') to the SGM580 entry
  check; the intent of the mismatch is "Unable to determine from source code."
- The created-by name is resolved through the school user file; if no school user
  record exists for an internal user number, the created-by name displays blank.

## Considerations for Modernisation

- Align the SGM580 program name with the module program ID (or document the shared
  'SPM865' authorisation) so access control matches the menu.
- Show an explicit prompt for invalid row selection values instead of clearing them
  silently.
- Base the batch-acceptance school check on the schools actually present in the batch
  rather than on one positioned record.
- Provide a faster debit note existence check (indexed on customer + student + class)
  instead of the nested scan of all of a customer's debit notes.
- Offer an edit path for sponsor records (currently only create, view and delete are
  possible).
