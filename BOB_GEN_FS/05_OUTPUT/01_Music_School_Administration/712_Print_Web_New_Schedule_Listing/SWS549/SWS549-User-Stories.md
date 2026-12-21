# Print Web New Schedule Listing
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document contains the user stories for the "Print Web New Schedule Listing" module (S No 712, controller SWS549CL, primary program SWS549) of the Yamaha Music (Asia) Music School Administration System, written in Business View v2 style. Every story is traceable to the staged sources (SWS549CL.CLP, SWS549.RPG, SWS549FM.DSPF and the companion file definitions staged in _SUBPROGRAMS); where the source cannot prove something, the document says exactly: "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | Print Web New Schedule Listing (S No 712) |
| Primary Program | SWS549 (RPG, OPM fixed format, 381 lines) |
| Controller | SWS549CL (CLP: SGM580 authority gate, group SCH, min level 1, program SWS549) |
| Menu | Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712) |
| Access Level | School-user group 'SCH', minimum access level 1 (per CLP and SGM580); no per-school authority check inside the module |
| Source Files | SWS549CL.CLP (1713 B), SWS549.RPG (16784 B), SWS549FM.DSPF (4706 B); companion definitions SGMWSD/SGMCCU/SGMCCT/SGMFTM/TBLSTR/MENUCTL staged in _SUBPROGRAMS |

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001, US-002 | Authority gate at the CLP controller |
| Epic 2: Selecting What to Print | US-003, US-004, US-005, US-006 | Selection screen, store searches, filters |
| Epic 3: Printing the Listing | US-007, US-008, US-009 | The print run and its output |
| Epic 4: Validation Feedback | US-010, US-011, US-012 | Mandatory filters and error messages |

## How to Access This Module

The module is offered as menu option "Print Web New Schedule Listing" (S No 712) in the Music School Administration menu. The menu calls the CLP controller SWS549CL, which checks the signed-on user against the school-user authority (group 'SCH', minimum level 1, program name 'SWS549') and then calls the print program SWS549 with the school-user number returned by the authority check.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (source: Menu and Programs - 16122026 SCH_Fritz.csv, S No 712) | (option number not confirmed from source) | SWS549CL (controller; calls SGM580 then SWS549) |

Green-screen title: the selection screen shows "SWS549" in the corner, the heading "Print Web New Classes Listing", the system date and time, and the command legends "Cmd 01 = Return", "Cmd 02 = Srch YMS Store", "Cmd 03 = Srch Franchise Store", "Cmd 05 = Confirm Print".

## Epic 1: Access and Security

### US-001 | Pass the School-User Authority Check

As a school administration user
I want to open the module only after the system has confirmed my school-user authority
So that unauthorised staff cannot reach the web schedule printing function

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given I open the module from the menu, when the controller runs, then my signed-on user profile is checked against the school-user authority for group 'SCH' with minimum access level 1 and program name 'SWS549'.
- Given the authority check returns 'OK', when it completes, then the print program is called with my 5-digit school-user number and the selection screen appears.
- Given the print program is running, then I note it performs no further authority check of its own -- it trusts the controller.

Business Rules Covered: BR-001

Notes for Business Owners: On the alternative entry path (sibling module S710, "Class Web Schedule TO UPLOAD Enq", Cmd05), the print program is called directly and this authority gate is bypassed; that path's authorisation is enforced by S710's own entry.

### US-002 | Exit Silently When Authority Is Denied

As a user without sufficient school-user authority
I want the module to close when the authority check fails
So that I cannot reach any data -- but note that the system gives me no message explaining why

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the authority check returns any cancel code other than 'OK', when the controller processes the result, then the module ends immediately without calling the print program.
- Given the authority failure, then no message, no screen and no error text is shown -- the exit is silent (the CLP contains no error handling).
- Given the silent exit, then business owners should be aware that users receive no feedback and may retry repeatedly.

Business Rules Covered: BR-001

Notes for Business Owners: The silent failure is a usability risk; a visible "not authorised" message would require a small change to the controller.

## Epic 2: Selecting What to Print

### US-003 | Open the Print Screen with Today's Date

As a school administration user
I want the selection screen to show the current system date when it opens
So that I know the session date while choosing the web upload month

Priority: P2 | Confidence: High

Acceptance Criteria:
- Given the print program starts, when it initialises, then it fetches the system date (century included) and shows it in the screen header with the time.
- Given start-up, then the program also reads the standard screen header control record (a missing record is not reported) and resets the print line and sequence counters.
- Given the screen is displayed, then the Web Upload Year/Mth, Franchise ID, School/Store and Record Status fields are ready for entry, and the franchise name and school name areas are blank.

Business Rules Covered: BR-003

User Interface: Print Web New Schedule Listing selection screen (green-screen title: "Print Web New Classes Listing"), key-entry mode; fields: Web Upload Year/Mth (YYYYMM), Franchise ID, School/Store, Record Status; resolved-name areas: franchise name, school name; red error line; command legends Cmd01/Cmd02/Cmd03/Cmd05.

### US-004 | Search the Authorised YMS Stores

As a school administration user
I want to search my authorised YMS stores with Cmd02
So that I can pick a school without typing its number

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I press Cmd02, when the search runs, then the authorised-school search utility is called with my user number and the current school field.
- Given the search returns a non-zero school number, then that number becomes the School/Store filter and the school name is resolved from the store master and shown beside the filter.
- Given the search returns zero, then the school filter stays zero and the school name stays blank.
- Given the search completes, then the selection screen is redisplayed with the updated values.

Business Rules Covered: BR-004

Notes for Business Owners: The search utility (SGM526) is Available but its source is a stub in staging; its internal search behaviour is documented in its own module.

### US-005 | Search the Franchise Stores

As a school administration user
I want to search the franchise stores with Cmd03
So that I can fill the franchise and school filters from the franchise store list

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given I press Cmd03, when the search runs, then the franchise/school enquiry (SFC667) is called with the current franchise ID and store number fields.
- Given the enquiry returns a non-zero store number, then that number becomes the School/Store filter; the franchise name is resolved from the franchise master and the store location name from the franchise store master.
- Given the search completes, then -- unlike Cmd02 -- the program does NOT redisplay the selection screen; it proceeds directly into the validation and print path with whatever values are on screen (source behaviour, flagged as a risk).
- Given the franchise or store master records are missing, then the corresponding resolved name stays blank.

Business Rules Covered: BR-005

Notes for Business Owners: The Cmd03 fall-through is a source-level anomaly: users are not given a chance to review the resolved values before a print can start.

### US-006 | Enter the Print Scope Filters

As a school administration user
I want to enter the Web Upload Year/Mth, Franchise ID, School/Store and Record Status filters
So that the listing covers exactly the school, month and record status I want to check

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the selection screen, then I can enter the Web Upload Year/Mth (format YYYYMM), the Franchise ID, the School/Store number and an optional Record Status.
- Given the Record Status field, then the screen legend states "A=Active Records, C=Upload Completed, blank=All Records".
- Given I leave the Record Status blank, then all record statuses are candidates for the print.
- Given the screen is shown, then the franchise name and school name areas display the resolved names once a search or validation succeeds.

Business Rules Covered: BR-006, BR-010, BR-011

Notes for Business Owners: The program contains a "Cmd 04 = Enquiry Schedule" handler (SWS551) but the screen defines no Cmd04 key and shows no legend for it; whether that handler is reachable from the keyboard cannot be determined from source code.

## Epic 3: Printing the Listing

### US-007 | Print the Web New Schedule Listing

As a school administration user
I want to confirm the print with Cmd05
So that I get a pre-upload checking listing of the new web class schedules for the selected school and month

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given all mandatory filters pass validation, when I press Cmd05, then the program reads the web class schedule file for the entered Web Upload Year/Mth and writes the print file.
- Given the print run, then the first record produces a page header and a school break heading; each change of school number produces a new school break heading with the school name.
- Given the print run finishes, then a report footer is written and the module ends; the page header is rewritten automatically when the page limit is reached (the source comment states a maximum of 30 lines per page).
- Given any key other than Cmd05 is pressed on the selection screen, then the screen simply redisplays without printing.

Business Rules Covered: BR-007, BR-008, BR-009, BR-010, BR-011, BR-012, BR-018

User Interface: same selection screen; Cmd05 legend "Cmd 05 = Confirm Print" (red).

### US-008 | Trust What the Listing Covers

As a school administration user
I want the listing to contain only the schedules of the franchise and school I selected, for the month I entered
So that my pre-upload check is not polluted with other schools' or months' schedules

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the entered Web Upload Year/Mth, then only schedule records whose schedule month equals that value are read; reading stops at the end of that month's records.
- Given the entered Franchise ID and School/Store, then a schedule is printed only when its school ID equals the franchise ID AND its school number equals the school number; all other records are skipped.
- Given the Record Status filter, then blank prints every status, 'A' prints only active records and 'C' prints only upload-completed records.
- Given the school name on the school break heading, then it is taken from the store master for Yamaha school-type records and from the franchise store master for franchise records.

Business Rules Covered: BR-012, BR-013, BR-014, BR-018

Notes for Business Owners: Because the month, franchise and school are all mandatory, every printed schedule matches all three filters; there is no "all schools" print (the "All Schools" text in the program is an error display, not a mode).

### US-009 | See Fee and GST Columns per Schedule

As a school administration user
I want each printed schedule to show the course fee, the GST amount, the monthly amount and the total amount
So that I can check the fee values before the schedules are uploaded to the web

Priority: P1 | Confidence: Medium

Acceptance Criteria:
- Given a printed schedule, then the GST amount equals the course fee times the GST rate percentage divided by 100 (half-adjusted).
- Given a printed schedule, then the monthly amount equals the course fee plus the GST amount.
- Given a printed schedule, then the total amount equals the monthly amount times the number of months the fee covers, where that months figure comes from the fee term master via the course's fee term code.
- Given the course unit, course or fee term master record is missing, then the related display value stays blank -- but the months figure is NOT reset and can retain the previous schedule's value (source defect); in that case the total amount for the affected schedule cannot be trusted.
- Given the exact print layout (column positions, header/footer text), then it cannot be determined from source code because the print file definition is not staged.

Business Rules Covered: BR-015, BR-016, BR-017, BR-019

Notes for Business Owners: The months-figure staleness defect mirrors a known defect in the sibling module S710; schedules whose masters are incomplete should be re-checked after the masters are corrected.

## Epic 4: Validation Feedback

### US-010 | Get a Message When a Mandatory Filter Is Missing

As a school administration user
I want a clear message when I try to print without the mandatory filters
So that I know exactly which field to fill in

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the Web Upload Year/Mth is zero, when I press Cmd05, then "Web Upload Yr/Mth must not be blank !" is shown on the red error line, the month field is highlighted and the screen redisplays.
- Given the Franchise ID is zero, when I press Cmd05, then "Franchise ID must not be blanks !" is shown and the franchise field is highlighted.
- Given the School/Store is zero, when I press Cmd05, then the text "All Schools" is displayed as the resolved school name and the school field is highlighted (the wording is misleading -- the school filter is mandatory; the dedicated message "School must not be blank !" exists but is never shown).
- Given any validation failure, then no printing takes place and the screen is redisplayed with the error.

Business Rules Covered: BR-007, BR-008, BR-009

### US-011 | Get a Message When a Franchise or School Does Not Exist

As a school administration user
I want a clear message when the franchise or school I entered does not exist
So that I can correct the identifiers before printing

Priority: P0 | Confidence: High

Acceptance Criteria:
- Given the Franchise ID is not in the franchise master, when I press Cmd05, then "Franchise ID not exist, please check !" is shown and the screen redisplays.
- Given Franchise ID 1 (Yamaha) and the school number is not in the store master, when I press Cmd05, then "School not exist, please check !" is shown.
- Given any other franchise ID and the school is not in the franchise store master under that franchise, when I press Cmd05, then "School not exist, please check !" is shown.
- Given the franchise master check, then note it is performed twice for non-Yamaha franchise IDs (redundant but harmless).

Business Rules Covered: BR-008, BR-009

Notes for Business Owners: Message 04 ("You're not authorised to this school records !") exists in the message table but is never displayed -- the program verifies existence only, never the user's authority for the selected school.

### US-012 | Get a Message When the Record Status Filter Is Invalid

As a school administration user
I want a clear message when I type an invalid Record Status value
So that I do not get an empty or wrong listing because of a typo

Priority: P1 | Confidence: High

Acceptance Criteria:
- Given the Record Status is not blank, 'A' or 'C', when I press Cmd05, then "Record status is not valid, please check !" is shown and the status field is highlighted.
- Given the Record Status is blank, then all records are candidates; given 'A', only active records; given 'C', only upload-completed records.
- Given the status filter is valid, then the program maps it for display as ACTIVE ('A'), UPLOADED ('C') or ALL (blank); where that mapped value appears on the printout cannot be determined from source code (the print file definition is not staged).

Business Rules Covered: BR-010

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Per-school authority | No check that the user is authorised for the selected franchise/school; message 04 for this purpose is dead code | US-001, US-011 |
| Silent authority failure | A failed authority check exits the module with no message | US-002 |
| Cmd03 fall-through | After a franchise store search the program proceeds into validation/printing without redisplaying the screen | US-005 |
| Cmd04 orphan handler | A schedule-enquiry handler exists but the screen defines no Cmd04 key; SWS551 is not staged | US-006 |
| Months-figure staleness | Failed master lookups leave the previous schedule's months figure, corrupting that schedule's total amount | US-009 |
| "All Schools" wording | The school-blank error shows "All Schools", suggesting a mode that does not exist | US-010 |
| Dead messages | Messages 02 and 04 are never displayed | US-010, US-011 |
| Print layout unknown | The print file definition is not staged; the exact printout cannot be confirmed | US-008, US-009 |
| Sibling entry bypass | S710's Cmd05 calls this print program directly, bypassing the SGM580 gate | US-001 |

## Considerations for Modernisation

1. Add a per-school authority check for the selected franchise/school (wire the dead message 04) and a visible message on authority failure at the controller.
2. Redisplay the selection screen after the Cmd03 franchise store search.
3. Reset the months figure per schedule record to remove the stale-multiplier defect.
4. Remove or complete the orphan Cmd04 path (stage SWS551 or delete the handler).
5. Stage the print file definition so the report layout can be documented and re-platformed.
6. Replace the inline message table with a message file; retire or wire the dead messages 02 and 04.
7. Unify the two entry paths (menu CLP and the S710 Cmd05 direct call) so the authority gate is applied consistently.

---

*End of User Stories -- Print Web New Schedule Listing (SWS549, S No 712)*
