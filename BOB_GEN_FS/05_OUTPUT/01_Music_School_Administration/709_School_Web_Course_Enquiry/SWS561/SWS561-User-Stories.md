# School Web Course Enquiry
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the School Web Course Enquiry module
(S No 709, controller SWS561CL, program SWS561). The module is a read-only subfile
enquiry over the school web course records: the user chooses a starting course code
and a status filter (Active / Inactive / All), browses the resulting list, and can
select a row (X) or open the course details enquiry (I) for a row.

Stories are written in plain business language. Acceptance criteria are testable
against the staged source behaviour.

## Metadata

| Item | Value |
|---|---|
| Module | School Web Course Enquiry (S No 709) |
| Primary Program | SWS561 |
| Controller | SWS561CL |
| Menu | Music School Administration -- "School Web Course Enquiry" (option number not confirmed from source) |
| Access Level | School user group 'SCH', minimum level 1 (SGM580 check in the controller) |
| Source Files | SWS561.RPG (247 lines), SWS561CL.CLP (26 lines), SWS561FM.DSPF (104 lines) in 01_SOURCE_FILE\SWS561CL_School_Web_Course_Enquiry |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Authorised entry, safe start-up state |
| Epic 2: Searching and Filtering Web Courses | US-002, US-003, US-004 | Start course code, status window filter, course master confirmation |
| Epic 3: Selecting a Web Course | US-005, US-006 | X select-record hand-back, I details enquiry |
| Epic 4: Error Handling and Navigation | US-007, US-008 | Red error line with locked fields, Cmd 01 exit |

## How to Access This Module

The user selects the menu option "School Web Course Enquiry" (S No 709) from the
Music School Administration menu. The controller first runs the school user authority
check (group 'SCH', minimum level 1, program 'SWS561'); only then does the enquiry
screen appear. All processing is interactive -- no batch job is submitted.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 709) | (option number not confirmed from source) | SWS561CL |

## Epic 1: Access and Security

### US-001 | Open the Enquiry After the Access Check Passes

**As a** school administration user
**I want to** open the School Web Course Enquiry and have the system verify my access
before anything is shown
**So that** only authorised education users can browse web course schedules

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I am signed in to the system, when I select "School Web Course Enquiry", then
  the controller obtains my user ID and runs the school user authority check with
  access type 'SCH', minimum level 1 and program name 'SWS561'.
- Given the check does not return 'OK', when I select the menu option, then no screen
  is shown and control returns to the menu silently.
- Given the check returns 'OK', when I select the menu option, then the selection
  screen appears with today's date, the command key legend, and the course list loaded
  from the first course with the status filter preset to Active.
- Given the module is open, when I observe the screen header area, then it is filled
  from the standard screen header control record.

Business Rules Covered: BR-001, BR-002, BR-003

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry / Detail. Fields visible: Date (top right), Time, Start From Course
Code, with the course description shown beside it, Course Status with the hint
'(A-Active, I-Inactive, Blank for all rec)', and the course list with columns Sel,
Course, Description, Opening Date, Closing Date. Action keys: Cmd 01 = Return, X =
Select Record, I = Details Enquiry.

Notes for Business Owners: the controller passes my user number into the enquiry and
also passes an initial course code variable that it never sets (it is blank), so every
session starts at the first course. The screen header chain failure is not handled:
if the header record is missing the module still opens.

## Epic 2: Searching and Filtering Web Courses

### US-002 | List Web Courses From a Start Course Code

**As a** school administration user
**I want to** start the list from a course code of my choice
**So that** I can jump straight to the part of the web course list I need instead of
browsing from the beginning

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the selection screen is open, when I type a course code into Start From Course
  Code and press Enter, then the list is loaded from that course code forward, in
  course code order.
- Given I leave Start From Course Code blank and press Enter, when the list loads,
  then it starts at the very first course in the web course file.
- Given a broad filter (for example status blank), when the list loads, then the
  loader reads web course records to the end of the file; the on-screen subfile holds
  14 rows and the effect of loading more rows than that is not provable from the
  staged source (see Known Gaps).

Business Rules Covered: BR-004, BR-011, BR-012

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Fields: Start From Course Code (8 characters, underlined input
position). Action keys: Enter reloads, Cmd 01 returns to menu.

### US-003 | Filter the List by Active, Inactive or All

**As a** school administration user
**I want to** choose Active, Inactive or blank for the course status
**So that** I can see either the web courses that are live right now, the ones that
are not, or everything

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I choose status A (Active) and press Enter, when the list loads, then it
  contains only courses whose opening date is on or before today and whose closing
  date is on or after today, plus courses that have no closing date; courses whose
  window has ended or has not started are excluded.
- Given I choose status I (Inactive) and press Enter, when the list loads, then it
  contains only courses whose schedule window does not cover today (already ended, or
  not yet started, including future courses with no closing date).
- Given I leave the status blank and press Enter, when the list loads, then no date
  window test is applied and all courses from the start code are listed.
- Given I type any other character in the status field and press Enter, when the
  screen is redisplayed, then the message "Status must be 'A'-Active, 'I'-Inactive or
  Blank for all." is shown in red and the status field is locked.
- Given the screen opens, when I look at the status field, then it already contains
  A (Active) as the default.

Business Rules Covered: BR-006, BR-007, BR-008, BR-009

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Field: Course Status (1 character) with the on-screen hint
'(A-Active, I-Inactive, Blank for all rec)'.

Notes for Business Owners: Active/Inactive is computed from the schedule window
versus today's date; it is not read from a stored status flag.

### US-004 | Confirm the Start Course Code Against the Course Master

**As a** school administration user
**I want to** see the course description when I type a start course code
**So that** I can confirm I am starting from the right course before browsing

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I type a course code that exists in the course code master and press Enter,
  when the screen is redisplayed, then the course description is shown beside the field.
- Given I type a course code that does not exist and press Enter, when the screen
  is redisplayed, then the message "Course Code is not exists !" is shown in red, the
  description is cleared, and the course code field is locked for correction.
- Given I leave the course code blank, when I press Enter, then no course-master
  check is made and the list simply starts at the first course.

Business Rules Covered: BR-005

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Key Entry. Fields: Start From Course Code (input), course description (display,
shown in pink beside the field).

## Epic 3: Selecting a Web Course

### US-005 | Select a Listed Course With X

**As a** school administration user
**I want to** mark a listed row with X and finish
**So that** the selected course code is handed back and the enquiry ends

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the course list is displayed, when I type X in the Sel position of a row and
  press Enter, then the selected course code is written back to the controller's
  course code variable and the program ends, returning to the menu.
- Given the controller receives the value back, when it ends, then it performs no
  further action with it (no further screen, no batch job, no message).

Business Rules Covered: BR-013, BR-014

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: Sel (1 character, first column of each row). Action key: legend
"X = Select Record".

Notes for Business Owners: the hand-back value is currently discarded by the
controller; if a future caller is expected to use it, that must be confirmed with the
business owner.

### US-006 | Open the Details Enquiry With I

**As a** school administration user
**I want to** mark a listed row with I
**So that** I can open the full details of that web course and then return to the
list

Priority: P0 | Confidence: Medium

Acceptance Criteria:
- Given the course list is displayed, when I type I in the Sel position of a row and
  press Enter, then the details enquiry program (SWS584) is called with my user
  number, the selected course code and the current status choice.
- Given the details enquiry returns, when the list is redisplayed, then the selection
  marker on that row is cleared and the list starts again from the top row.
- Given the staged source does not contain SWS584, when I assess the details screen
  itself, then its behaviour is Unable to determine from source code.

Business Rules Covered: BR-013, BR-015

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: Sel (1 character, first column of each row). Action key: legend
"I = Details Enquiry".

## Epic 4: Error Handling and Navigation

### US-007 | See a Clear Error Message and Correct the Locked Field

**As a** school administration user
**I want to** see exactly what was wrong and have the offending field highlighted
**So that** I can correct my input quickly without guessing

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given I enter an invalid start course code, an invalid status, or an invalid row
  selection, when I press Enter, then a red message line on the selection screen shows
  the specific message ("Course Code is not exists !", "Status must be 'A'-Active,
  'I'-Inactive or Blank for all." or "Please select by 'X' only !").
- Given an error is shown, when the screen is redisplayed, then the previous message is
  cleared and the field that failed (or the row with the bad selection marker) is
  highlighted and locked until I correct it.
- Given I correct the field and press Enter, when all validations pass, then the list
  is reloaded and no message is shown.

Business Rules Covered: BR-005, BR-006, BR-013, BR-017

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Mode: Detail. Field: red error line (line 21 of the screen); highlighted/locked
fields per error.

Notes for Business Owners: the display file also enables Cmd 09 (F9) on this screen,
but the program has no handler for it; the effect of pressing F9 is not provable from
the staged source. A fourth message ("Course Code must not be blank !") is defined in
the source but can never be shown because its check is commented out.

### US-008 | Leave the Module With Cmd 01 (Return)

**As a** school administration user
**I want to** press Cmd 01 (F1, Return) at any point
**So that** I can abandon the enquiry and go back to the menu

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the module is open at any point, when I press Cmd 01, then the module ends
  and control returns to the menu with no message and no data changed.
- Given I pressed Cmd 01, when I re-open the module, then the module starts fresh
  (first course, status preset to Active).

Business Rules Covered: BR-016

User Interface: School Web Course Enquiry -- selection screen
(green-screen title: '       School Web Courses List    - Opening    Closing  ').
Action key: legend "Cmd 01 = Return".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Details enquiry source missing | SWS584 (opened by the I selection) is not staged; its screen, validations and data needs are Unknown -- documented as Unable to determine from source code | US-006 |
| No active page-size limit | The loader reads to the end of the file; the original 99-row bounded loop is commented out. The subfile holds 14 rows; overflow behaviour is not provable from the staged source | US-002, US-003 |
| File definitions not staged | SGMWCH and SGMCCTL1 file layouts are inferred from program usage; complete key and field definitions are not available | US-002, US-004 |
| X selection discarded | The controller receives the selected course code but ends without using it; downstream use is not provable | US-005 |
| Window-based status semantics | Active/Inactive are derived from the schedule window versus today, not a stored flag; business owners should confirm this matches the intended definition | US-003 |
| Unhandled Cmd 09 and dead message | F9 is enabled on screen but unhandled; the "must not be blank" message is defined but unreachable | US-007 |
| Screen header failure silent | If the screen header control record cannot be read, the module opens anyway without reporting it | US-001 |

## Considerations for Modernisation

1. Move the Active/Inactive decision into an explicit field or view so the business
   definition is visible in data, not only in program logic.
2. Add proper subfile paging (page size 13, next/previous page) with a visible
   guard, replacing the read-to-end loader.
3. Give the X selection a real destination (a hand-off to a maintenance or booking
   screen, or removal of the parameter) so the enquiry connects to downstream work.
4. Consolidate the red error line and field locking into a shared validation component
   shared with sibling enquiry modules.
5. Replace the CL controller's discarded return value with an explicit hand-off
   contract (or drop it).
6. Handle the screen header read failure with a user-visible message.
7. Remove dead code (unreachable message, unhandled F9, commented-out checks) to make
   the live behaviour self-evident.
8. Re-stage SWS584 and the SGMWCH/SGMCCTL1 file definitions to complete the data
   contract for this module.
