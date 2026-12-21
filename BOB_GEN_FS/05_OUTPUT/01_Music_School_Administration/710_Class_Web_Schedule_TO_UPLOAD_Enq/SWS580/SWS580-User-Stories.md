# Class Web Schedule TO UPLOAD Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "Class Web Schedule TO UPLOAD Enq" module (S No 710, primary program SWS580). Business View v2 style: plain business language, no RPG field names or indicator numbers in the prose; screen references carry the green-screen title remark. Every acceptance criterion is traceable to the staged source; where the source cannot prove behaviour, the story says "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | Class Web Schedule TO UPLOAD Enq (S No 710) |
| Primary Program | SWS580 (RPG, OPM fixed format) |
| Controller | None staged -- the menu calls SWS580 directly (rule 10.4); controller behaviour: Unable to determine from source code |
| Menu | Music School Administration menu, option "Class Web Schedule TO UPLOAD Enq" (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) |
| Access Level | Calling menu authority + IBM i object authority; no SGM580/GETUSR check in the staged entry point; per-school authority check (SGM527) only on school-filtered searches |
| Source Files | 01_SOURCE_FILE\SWS580_Class_Web_Schedule_TO_UPLOAD_Enq\SWS580.RPG (461 lines), SWS580FM.DSPF; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry with sensible defaults |
| Epic 2: Finding and Browsing Schedules | US-002, US-003, US-004 | Search, filters and list review |
| Epic 3: Detail and Printing | US-005, US-006 | Row detail and schedule printing |
| Epic 4: Error Feedback | US-007 | Validation messages and highlights |

## How to Access This Module

The module is offered as menu option "Class Web Schedule TO UPLOAD Enq" (S No 710) in the Music School Administration menu. The staged source contains no CLP wrapper: the menu calls the RPG program SWS580 directly. Access is enforced by the calling menu and IBM i object authority; no program-level authorisation call exists in the staged entry point.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 710) | (option number not confirmed from source) | SWS580 (direct; no CLP staged) |

## Epic 1: Access and Security

### US-001 | Open the Enquiry with Today's Defaults

**As a** school administration user
**I want to** open the Class Web Schedule TO UPLOAD enquiry and immediately see the schedules that are still pending upload
**So that** I can start from a useful default view instead of typing a search every time

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I open the module, when the screen appears, then the "Remove Date >=" field is prefilled with today's system date and the list is already loaded for that date.
- Given my user profile has a school authority record, when the screen appears, then the school filter is prefilled with the school number held in that record.
- Given my user profile has no school authority record, when the screen appears, then the school filter is left blank and the user number used for authority checks is 0.
- Given the signed-on profile has no entry in the user profile file, when the screen appears, then the module still opens (the chain failure is not tested) and no error is shown.
- Given the standard screen header control record cannot be read, when the screen appears, then the module continues without reporting the failure.

Business Rules Covered: BR-002, BR-015

Notes for Business Owners: the business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged). The full meaning of the "to upload" classification also cannot be determined from source code (schedule file not staged).

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' with 'TO UPLOAD' and 'Enq' indicators). Mode: Key Entry / list display. Fields visible: school number, franchise id, remove date, course, class type, day. Action keys: Cmd01 (Return), Cmd05 (Print Schedule), I (row selection).

## Epic 2: Finding and Browsing Schedules

### US-002 | Search Schedules by School or Franchise and Remove Date

**As a** school administration user
**I want to** list the schedules of one school or one franchise from a chosen remove date onwards
**So that** I can see exactly which classes are still awaiting upload

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I enter a school number only, when I press Enter, then the list shows schedules at that school whose remove date is on or after the entered date, and the resolved school name appears beside the filters.
- Given I enter a franchise id only, when I press Enter, then the list shows schedules carrying that franchise whose remove date is on or after the entered date, and the resolved location code appears beside the filters.
- Given I enter both a school number and a franchise id, when I press Enter, then the search is not run and message "Please enter Franise ID or school#." is shown.
- Given the school number I enter does not exist in the school master, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given the franchise id I enter does not exist in the franchise/school master, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given I leave both the school and the franchise blank, when I press Enter, then the search covers all schools (subject to the remove-date window).
- Given I use a school filter, when the list is built, then rows for schools I am not authorised for (per the shared school-access authority check) are hidden.
- Given I use a franchise-only or unfiltered search, when the list is built, then no per-school authority check is applied (known gap).
- Given more than 12 schedules match, when the list is displayed, then only the first 12 rows are shown; there is no page handling (known gap).

Business Rules Covered: BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-016

Notes for Business Owners: the remove date is mandatory; a blank or invalid remove date is rejected (with the wrong message -- see US-007). The remove-date ordering of the schedule file is inferred from the scan-stop logic; the file itself is not staged.

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: Key Entry / list display. Action keys: Cmd01, Cmd05, Enter.

### US-003 | Narrow the List with Course, Class Type and Day Filters

**As a** school administration user
**I want to** add optional filters for course, class type and day of week
**So that** I can focus on the specific kind of class I am checking

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given I enter a course short name of up to 8 characters, when the list is rebuilt, then only rows whose resolved course short name matches are listed.
- Given I enter a class type character, when the list is rebuilt, then only rows whose class type (resolved from the course-unit master) matches are listed.
- Given I enter a day character, when the list is rebuilt, then only rows whose start-date day-of-week code (computed via the inventory calendar) matches are listed.
- Given I leave a filter blank, when the list is rebuilt, then that filter is ignored.
- Given I changed any search field, when I press Enter and validation passes, then the list is cleared and reloaded under the new criteria before the screen redisplays.

Business Rules Covered: BR-009, BR-010, BR-014

Notes for Business Owners: when a master lookup fails for a row, the class-type and course-short-name columns stay blank for that row, so a course or class-type filter can silently exclude such rows.

User Interface: Class Web Schedule TO UPLOAD Enq main screen. Mode: Key Entry. Fields visible: Course, Class Type, Day (row 5 of the screen).

### US-004 | Review Fee, Day and Date Details for Each Listed Schedule

**As a** school administration user
**I want to** read the key business details of each listed schedule in one row
**So that** I can verify dates, fees and coverage without opening the detail

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is listed, then the row shows school name, course unit number, class number, start date, day code, start time, total course fee including GST, months covered, publish date and remove date.
- Given the schedule's course fee, when the row is built, then the displayed total fee equals the course fee plus GST (rate looked up for the configured GST code at the system date) multiplied by the number of months the fee covers.
- Given no valid GST rate exists for the configured code, when the row is built, then no GST is added to the fee.
- Given the schedule's start date, when the row is built, then the day code is the calendar day-of-week for that date.
- Given the schedule's school id is the home-school type, when the row is built, then the school name column shows the school short name; otherwise it shows the franchise/school location name.
- Given the end time of a schedule, when the row is built, then no end time is shown (the end-time handling was commented out by the 30 May 2024 change and no end-time column exists).

Business Rules Covered: BR-010, BR-011, BR-015

Notes for Business Owners: if the fee-term master lookup fails for a row, the months column is blank and the fee multiplier can diverge from the displayed months (stale-value risk noted in the wiki).

User Interface: Class Web Schedule TO UPLOAD Enq result subfile (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: list display (12 rows). Columns: I, School/Franchise, Course Unit, Class#, Start Date, Day, Start Time, Fee, Months, Publish Date, Remove Date.

## Epic 3: Detail and Printing

### US-005 | View the Detail of One Listed Schedule

**As a** school administration user
**I want to** mark a listed row with 'I' and open its detail
**So that** I can inspect the full schedule record behind a listed row

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is marked with 'I', when I press Enter, then the detail program (SWS552) is called with the row's month, school id, school number, course unit, start date and start time.
- Given the detail program returns, when the enquiry redisplays, then the 'I' mark on that row has been cleared.
- Given a row is marked with a character other than blank or 'I', when I press Enter, then message "Please select by 'I' only !" is shown, the selection column is highlighted and the screen redisplays.
- Given several rows are marked, when I press Enter, then only the first marked row is processed.
- Given the detail program, when I ask what it displays or whether it changes data, then the answer is: Unable to determine from source code (SWS552 is not staged).

Business Rules Covered: BR-012, BR-015

Notes for Business Owners: the selection field accepts the check-validated character 'I'; the detail view itself is out of scope of the staged source.

User Interface: Class Web Schedule TO UPLOAD Enq main screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: list display + selection. Action keys: Enter (process selection), Cmd01, Cmd05.

### US-006 | Print the Web New Schedule Listing from the Enquiry

**As a** school administration user
**I want to** print the web new schedule listing from this enquiry with Cmd05
**So that** I have a hard copy of the schedule listing for checking

Priority: P2 | Confidence: Medium

Acceptance Criteria:

- Given the search inputs are valid, when I press Cmd05, then the print program (SWS549, documented under S712) is called with the current user number only.
- Given the print program finishes, when control returns, then the enquiry screen redisplays.
- Given the search inputs are invalid, when I press Cmd05, then the print is NOT run; the validation error is shown instead (validation runs before the command is handled).
- Given the print program's own behaviour, when I ask what it prints, then the answer is: Unable to determine from source code (SWS549 is staged as a separate module and documented under S712).

Business Rules Covered: BR-013, BR-015

Notes for Business Owners: the print program receives only the user number -- no school, franchise or date filters are passed, so the printed listing is not pre-filtered by the current enquiry criteria (based on the staged call interface).

User Interface: Class Web Schedule TO UPLOAD Enq main screen. Mode: command. Action key: Cmd05 (Print Schedule), per the hint line on the overlay screen.

## Epic 4: Error Feedback

### US-007 | Get Clear Feedback When a Search Is Rejected

**As a** school administration user
**I want to** see a clear message and highlighted field when my search is rejected
**So that** I know exactly what to correct

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the previous display produced an error, when the screen redisplays, then the old message and highlights are cleared before processing.
- Given both school and franchise are entered, when I press Enter, then message "Please enter Franise ID or school#." is shown and the school/franchise row is highlighted.
- Given an unknown school number or franchise id, when I press Enter, then message "School/Franchise ID does not exist, please check." is shown.
- Given the remove date is blank, when I press Enter, then a message is shown on the red error line -- but note the message shown is "Please enter Franise ID or school#.", not the dedicated remove-date message (source defect; the dedicated message "Please enter valid remove date." is defined but never displayed).
- Given the remove date is not a valid DDMMYYYY date, when I press Enter, then the same wrong message is shown (same defect).
- Given the remove-date year is outside the allowed range, when I press Enter, then the error text returned by the shared year-range utility is shown.
- Given a selection mark other than 'I', when I press Enter, then message "Please select by 'I' only !" is shown and the selection column is highlighted.

Business Rules Covered: BR-003, BR-004, BR-012, BR-015

Notes for Business Owners: the remove-date message defect can mislead users into thinking their school/franchise entry is the problem. Recommend a correction pass (see Considerations).

User Interface: Class Web Schedule TO UPLOAD Enq overlay screen (green-screen title: 'School Class Web Schedule' + 'TO UPLOAD'/'Enq'). Mode: error line (row 21, red) plus field highlights; hint line shows "Cmd 01 = Return", "I = View Detail", "Cmd 05 = Prt Schedule".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | Controller behaviour (pre-auth, job setup) cannot be determined from source code; access relies on the calling menu and IBM i object authority. | All |
| Schedule file (SGMWSDL5) not staged | The "to upload" classification, key order and field contents cannot be verified from source code. | US-002, US-004 |
| SWS552 not staged | Detail view behaviour cannot be determined from source code. | US-005 |
| SFCSTR not staged | Franchise resolution details cannot be verified from source code. | US-002 |
| Remove-date message defect | Blank/invalid remove date shows the school/franchise message; the dedicated remove-date message is never displayed. | US-007 |
| Authority gap | Per-school authority check only on school-filtered searches; franchise-only/unfiltered searches are not authority-filtered. | US-002, US-004 |
| 12-row page cap | No page handling; matches beyond 12 rows are silently not shown. | US-002, US-004 |
| Print not pre-filtered | Cmd05 passes only the user number to the print program. | US-006 |
| Staging artefacts | Corrupted sequence-area bytes and one vertical-bar change marker in the staged RPG; column-7 ground truth verified 461/118/0. | All |

## Considerations for Modernisation

1. Fix the remove-date error mapping so the dedicated message is shown for blank/invalid remove dates.
2. Add subfile paging (or a full-list report) so matches beyond 12 rows are visible.
3. Extend the school-authority check to franchise-filtered and unfiltered searches.
4. Pass the current enquiry criteria (school/franchise/date) to the print program if a pre-filtered listing is wanted.
5. Replace the indicator-driven flow with structured code and externalise the embedded messages.
6. Re-express the fee arithmetic with explicit rounding; guard the months multiplier against stale values when the fee-term master lookup fails.

---
*End of User Stories -- Class Web Schedule TO UPLOAD Enq (SWS580, S No 710)*
