# UPLOADED Web Class Schedule Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

User stories for the "UPLOADED Web Class Schedule Enq" module (S No 711, primary program SWS581). Business View v2 style: plain business language, no RPG field names or indicator numbers in the prose; screen references carry the green-screen title remark. Every acceptance criterion is traceable to the staged source; where the source cannot prove behaviour, the story says "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | UPLOADED Web Class Schedule Enq (S No 711) |
| Primary Program | SWS581 (RPG, OPM fixed format) |
| Controller | None staged -- the menu calls SWS581 directly (rule 10.4); controller behaviour: Unable to determine from source code |
| Menu | Music School Administration menu, option "UPLOADED Web Class Schedule Enq" (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711) |
| Access Level | Calling menu authority + IBM i object authority; no SGM580/GETUSR check in the staged entry point; per-school authority check (SGM527) only on school-filtered searches |
| Source Files | 01_SOURCE_FILE\SWS581_UPLOADED_Web_Class_Schedule_Enq\SWS581.RPG (297 lines), SWS581FM.DSPF; no CLP staged |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Opening the enquiry with sensible defaults |
| Epic 2: Finding and Browsing Schedules | US-002, US-003, US-004 | Search, filters and list review |
| Epic 3: Detail | US-005 | Row detail view |
| Epic 4: Error Feedback | US-006 | Validation messages and highlights |

## How to Access This Module

The module is offered as menu option "UPLOADED Web Class Schedule Enq" (S No 711) in the Music School Administration menu. The staged source contains no CLP wrapper: the menu calls the RPG program SWS581 directly. Access is enforced by the calling menu and IBM i object authority; no program-level authorisation call exists in the staged entry point.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 711) | (option number not confirmed from source) | SWS581 (direct; no CLP staged) |

## Epic 1: Access and Security

### US-001 | Open the Enquiry with the Default View

**As a** school administration user
**I want to** open the UPLOADED Web Class Schedule enquiry and immediately see the schedules that have already been uploaded
**So that** I can start from a useful default view instead of typing a search every time

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I open the module, when the screen appears, then the list is already loaded for the default search criteria and the system date is displayed in the screen header.
- Given my user profile has a school authority record, when the screen appears, then the school filter is prefilled with the school number held in that record.
- Given my user profile has no school authority record, when the screen appears, then the school filter is left blank and the user number used for authority checks is 0.
- Given the signed-on profile has no entry in the user profile file, when the screen appears, then the module still opens (the chain failure is not tested) and no error is shown.
- Given the standard screen header control record cannot be read, when the screen appears, then the module continues without reporting the failure.

Business Rules Covered: BR-002, BR-012

Notes for Business Owners: the start-up lookups use the standard house polarity (resolved values when the record is found, defaults when not) and match the sibling module SWS580; no branch-polarity anomaly exists. The business meaning of the authority record beyond the prefill cannot be fully determined from source code (the underlying physical file definition is not staged).

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: Key Entry / list display. Fields visible: school number, franchise id, resolved name, course, class type, day. Action keys: Cmd01 (Return), I (row selection).

## Epic 2: Finding and Browsing Schedules

### US-002 | Search Uploaded Schedules by School or Franchise

**As a** school administration user
**I want to** list the uploaded schedules of one school or of the Yamaha License Centre franchise
**So that** I can see exactly which classes have already been uploaded for web display

Priority: P0 | Confidence: High

Acceptance Criteria:

- Given I enter a school number only, when I press Enter, then the list shows schedules at that school, and the resolved school name appears beside the filters.
- Given the school number I enter does not exist in the school master, when I press Enter, then message "Please enter school#." is shown and the search is not run.
- Given I enter the franchise id 100 only, when I press Enter, then the list shows the schedules of the Yamaha License Centre (class type 2 only), and the name field shows "Yamaha License Centre".
- Given I enter a franchise id other than 100, when I press Enter, then message "Enter Franchise =100 for Yamaha License Centre" is shown and the search is not run.
- Given I enter both a school number and a franchise id, when I press Enter, then the search is not run and message "Please enter School# or 100 for Franchise." is shown, with both fields highlighted.
- Given I leave both the school and the franchise blank, when I press Enter, then the list covers all uploaded schedules and the name field shows the hint "Blank for all /For Franchise =100".
- Given I use a school filter, when the list is built, then rows for schools I am not authorised for (per the shared school-access authority check) are hidden.
- Given I use a franchise-only or unfiltered search, when the list is built, then no per-school authority check is applied (known gap).
- Given more than 12 schedules match, when the list is displayed, then only the first 12 rows are shown; there is no page handling (known gap).

Business Rules Covered: BR-003, BR-004, BR-005, BR-006, BR-013

Notes for Business Owners: the business meaning of class type '2' in franchise mode cannot be determined from source code (the schedule file SWSNSD is not staged). There is no date filter in this module: the "uploaded" scope is decided inside the schedule file and cannot be verified from the staged source.

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: Key Entry / list display. Action keys: Cmd01, Enter.

### US-003 | Narrow the List with Course, Class Type and Day Filters

**As a** school administration user
**I want to** add optional filters for course, class type and day of week
**So that** I can focus on the specific kind of class I am checking

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given I enter a course code of up to 8 characters, when the list is rebuilt, then only rows whose course code matches are listed.
- Given I enter a class type character, when the list is rebuilt, then only rows whose class type matches are listed.
- Given I enter a day character, when the list is rebuilt, then only rows whose day code matches are listed.
- Given I leave a filter blank, when the list is rebuilt, then that filter is ignored.
- Given I changed any search field, when I press Enter and validation passes, then the list is cleared and reloaded under the new criteria before the screen redisplays.

Business Rules Covered: BR-007, BR-011

Notes for Business Owners: unlike the sibling module SWS580, all three filter values are matched against the schedule record itself -- no master lookups are involved, so a filter can only exclude rows whose stored value differs.

User Interface: UPLOADED Web Class Schedule Enq main screen. Mode: Key Entry. Fields visible: Course, Class Type, Day (row 5 of the screen).

### US-004 | Review the Uploaded Schedule Details for Each Listed Row

**As a** school administration user
**I want to** read the key business details of each listed uploaded schedule in one row
**So that** I can verify the schedule data without opening the detail

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is listed, then the row shows school name, course code, class type, comm. date, day code, start time, end time and fee.
- Given a schedule is listed, when the row is built, then every displayed value is copied straight from the schedule record -- there is no fee arithmetic, no GST calculation and no master enrichment in this module.
- Given the end time of a schedule, when the row is built, then the end time column shows it with a colon edit pattern (unlike sibling module SWS580, which dropped its end-time column).
- Given the fee of a schedule, when the row is built, then the fee column shows the stored fee with an edit pattern; no GST or months multiplier is applied.

Business Rules Covered: BR-008, BR-012

Notes for Business Owners: because the values come straight from the schedule file (SWSNSD, not staged), their formatting and meaning can only be fully confirmed against the live file definition.

User Interface: UPLOADED Web Class Schedule Enq result subfile (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: list display (12 rows). Columns: I, School/Franchise, Course, Type, Comm. Date, Day, Start, End, Fee.

## Epic 3: Detail

### US-005 | View the Detail of One Listed Schedule

**As a** school administration user
**I want to** mark a listed row with 'I' and open its detail
**So that** I can inspect the full schedule record behind a listed row

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given a row is marked with 'I', when I press Enter, then the detail program (SWS582) is called with the row's course code, class type, school name, day code, start time and start date.
- Given the detail program returns, when the enquiry redisplays, then the 'I' mark on that row has been cleared.
- Given a row is marked with a character other than blank or 'I', when I press Enter, then message "Please select by 'I' only !" is shown, the selection column is highlighted, the subfile is repositioned to that row and the screen redisplays.
- Given several rows are marked, when I press Enter, then only the first marked row is processed.
- Given the detail program, when I ask what it displays or whether it changes data, then the answer is: Unable to determine from source code (SWS582 is not staged).

Business Rules Covered: BR-009, BR-012

Notes for Business Owners: the selection field accepts the check-validated character 'I'; the detail view itself is out of scope of the staged source.

User Interface: UPLOADED Web Class Schedule Enq main screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: list display + selection. Action keys: Enter (process selection), Cmd01.

## Epic 4: Error Feedback

### US-006 | Get Clear Feedback When a Search Is Rejected

**As a** school administration user
**I want to** see a clear message and highlighted field when my search is rejected
**So that** I know exactly what to correct

Priority: P1 | Confidence: High

Acceptance Criteria:

- Given the previous display produced an error, when the screen redisplays, then the old message and all error highlights are cleared before processing.
- Given both school and franchise are entered, when I press Enter, then message "Please enter School# or 100 for Franchise." is shown and the school and franchise fields are highlighted.
- Given an unknown school number, when I press Enter, then message "Please enter school#." is shown.
- Given a franchise id other than 100, when I press Enter, then message "Enter Franchise =100 for Yamaha License Centre" is shown.
- Given a selection mark other than 'I', when I press Enter, then message "Please select by 'I' only !" is shown and the selection column is highlighted.

Business Rules Covered: BR-003, BR-009, BR-012

Notes for Business Owners: all six messages are embedded as data lines in the program source and selected by number; they are not held in a message file (modernisation consideration).

User Interface: UPLOADED Web Class Schedule Enq overlay screen (green-screen title: 'Sch UPLOADED Web Class Schedule Enquiry'). Mode: error line (row 21, red) plus field highlights; hint line shows "Cmd 01 = Return" and "I = View Detail".

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| No CLP staged | Controller behaviour (pre-auth, job setup) cannot be determined from source code; access relies on the calling menu and IBM i object authority. | All |
| Schedule file (SWSNSD) not staged | The "uploaded" classification, key order and field contents cannot be verified from source code; the meaning of class type '2' in franchise mode is unknown. | US-002, US-004 |
| SWS582 not staged | Detail view behaviour cannot be determined from source code. | US-005 |
| Dead definitions and untested indicators | Unused key list KEYS1 and unused start-up date conversion; screen-header chain not-found indicator never tested; indicator 89 reset but unreferenced. No effect on the listed behaviour. | US-001 |
| Authority gap | Per-school authority check only on school-filtered searches; franchise-only/unfiltered searches are not authority-filtered. | US-002, US-004 |
| 12-row page cap | No page handling; matches beyond 12 rows are silently not shown. | US-002, US-004 |
| No date filter, no print | Unlike sibling module SWS580, this module offers no date-range filter and no print function. | US-002 |
| Unused date conversion | The start-up date conversion computes a value that is never used; dead code only. | US-001 |
| Staging artefacts | Replacement-character bytes in the sequence-number area of several staged RPG lines; column-7 ground truth verified 297/82/0. | All |

## Considerations for Modernisation

1. Remove the dead definitions (unused key list KEYS1, unused start-up date conversion, unused work areas) and test or consciously drop the untested screen-header not-found indicator.
2. Add subfile paging (or a full-list report) so matches beyond 12 rows are visible.
3. Extend the school-authority check to franchise-filtered and unfiltered searches.
4. Externalise the six embedded messages into a message file.
5. Replace the indicator-driven flow with structured code; remove the unused date conversion and unused work areas / key list.
6. Document the "uploaded" population rule inside SWSNSD (or its access path).

---
*End of User Stories -- UPLOADED Web Class Schedule Enq (SWS581, S No 711)*