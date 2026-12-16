# Opening Hours Detail Maintenance
## User Stories (Business View)

**Module:** Opening Hours Detail Maintenance
**Primary Program:** SGM535CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Metadata

| Attribute | Value |
|---|---|
| Module | Opening Hours Detail Maintenance |
| Menu | Music School Administration (YMACA1 or equivalent) |
| Business Area | School Operations -- Opening Hours Management |
| Primary Users | School administrators, Operations staff |
| Document Version | 1.0 |
| Generated | December 2026 |

---

## How to Access This Module

Access Opening Hours Detail Maintenance from the Music School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (YMACA1 or equivalent) | Opening Hours Detail Maintenance | SGM535CL |

The program does not perform its own login check. Access is controlled entirely by the calling menu.

---

## Story Map Overview

| Epic | Stories | Theme |
|---|---|---|
| Epic 1: Access and Security | US-001 | Launch and authenticate |
| Epic 2: Finding and Browsing Records | US-002, US-003, US-007 | Searching and navigating time-slots |
| Epic 3: Maintaining Time-Slot Data | US-004, US-005, US-006, US-009, US-010, US-011 | Full create/update/delete lifecycle |
| Epic 4: Reporting | US-008 | Batch print of opening hours |

---

## Epic 1: Access and Security

---

### US-001: Launch Opening Hours Detail Maintenance

**As a** school administrator
**I want to** open the Opening Hours Detail Maintenance screen from the Music School Administration menu
**So that** I can create, update, or delete individual opening hour time-slots for a schedule

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am logged in and authorised to access the Music School Administration menu
- When I select the Opening Hours Detail Maintenance option
- Then Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1) is displayed showing today's date, the current time, and the system's screen header text
- And the Schedule Code, Day Code, and Start Time fields are ready for entry
- And the command key legend shows: Cmd 01 Return, Cmd 02 Search Schedule Code, Cmd 03 Search Detail, Cmd 05 Print, Cmd 07 Accept

**Business Rules Covered:** BR-001

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1
- Mode: Key Entry
- Fields visible: Schedule Code (3-char), Day Code (1-char with '?' hint), Start Time (HHMM)
- Action keys: Cmd 01 (Return), Cmd 02 (Search Code), Cmd 03 (Search Detail), Cmd 05 (Print), Cmd 07 (Accept), Roll Up / Roll Down

---

### US-002: Search for a Schedule Code

**As a** school administrator
**I want to** search for a valid opening hour schedule code using the search popup
**So that** I can select the correct schedule without needing to remember the exact code

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- When I press Cmd 02 (Search Opening Hour Code)
- Then a search popup is displayed showing existing schedule codes and their descriptions
- And I can select a code
- When I confirm my selection
- Then the selected schedule code and its description are populated on Screen 1
- And I can proceed to enter the remaining key fields

- Given I press Cmd 02 and the search popup is displayed
- When I exit the popup without making a selection
- Then I am returned to Screen 1 with the Schedule Code field unchanged

**Business Rules Covered:** BR-001

**Notes for Business Owners:** The search popup (SGM547) is a separate program that reads the schedule registry. It must be available for the search function to work. If the popup cannot be called, Cmd 02 will fail.

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Code Search Popup (via Cmd 02)
- Popup shows: Schedule codes and descriptions from the schedule registry

---

### US-003: Search for an Existing Time-Slot

**As a** school administrator
**I want to** search for an existing time-slot by schedule code using the detail search popup
**So that** I can quickly find and open a specific time-slot for editing or deletion without manually entering all three key fields

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1) with a schedule code entered
- When I press Cmd 03 (Search Opening Hour Detail)
- Then a detail search popup is displayed showing all time-slots for the entered schedule code
- And I can select a time-slot
- When I confirm my selection
- Then all three key fields (Schedule Code, Day Code, Start Time) are populated on Screen 1
- And Screen 2 (DDS record format: SCRN2) opens immediately in edit mode showing the existing end time and type

- Given I press Cmd 03 and the search popup is displayed
- When I exit without selecting
- Then I am returned to Screen 1 with no changes

**Business Rules Covered:** BR-001

**Notes for Business Owners:** The detail search popup (SGM548) is a separate program. The schedule code must be entered before pressing Cmd 03; the popup will show time-slots for the entered code.

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Detail Search Popup (via Cmd 03)
- Popup shows: Time-slot records (day code, start time) for the selected schedule

---

## Epic 2: Finding and Browsing Records

---

### US-007: Navigate Through Time-Slots with Roll Keys

**As a** school administrator
**I want to** use the Roll keys on Screen 1 to move forward and backward through all existing time-slot records
**So that** I can browse the detail records without entering key fields manually or opening a search popup

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- When I press the Roll Up key
- Then the system advances to the next time-slot record in the database and populates the Schedule Code, Day Code, and Start Time fields

- When I press the Roll Down key
- Then the system moves to the previous time-slot record and populates the key fields

- Given I am at the end of all records and press Roll Up
- Then the system wraps around and returns to the first record (or keeps the same position if no records exist)

- Given I am at the beginning of all records and press Roll Down
- Then the system navigates toward higher key values

**Business Rules Covered:** None specific -- navigation feature

**Notes for Business Owners:** The Roll keys navigate through ALL time-slot records across all schedules, not just the records for the currently displayed schedule code. This may be unexpected behaviour.

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Navigation
- Roll Up key: advance to next time-slot
- Roll Down key: go back to previous time-slot

---

## Epic 3: Maintaining Time-Slot Data

---

### US-004: Create a New Time-Slot

**As a** school administrator
**I want to** create a new time-slot record for an existing opening hour schedule
**So that** the schedule reflects the correct operating hours for a specific day of the week

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- When I enter a valid schedule code, a valid day code (1-7), and a start time between 0800 and 2100, then press Cmd 07 (Accept)
- Then the system validates all three fields
- And if validation passes, Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2) opens in create mode
- And the Delete option (Cmd 24) is not visible
- And the schedule code, day name, and start time from Screen 1 are shown as read-only context information

- Given I am on Screen 2 in create mode
- When I enter a valid end time (0800-2200, >= start time) and a valid opening hour type, then press Cmd 07 (Accept)
- Then the time-slot record is created with all fields saved
- And I am returned to Screen 1

- Given I enter a blank schedule code and press Cmd 07 on Screen 1
- Then an error "Opening hour code must be entered." is shown and I remain on Screen 1

- Given I enter a schedule code that does not exist and press Cmd 07 on Screen 1
- Then an error "Openign hour code is not valid." is shown (verbatim, including the original source typo)

- Given I enter a blank day code and press Cmd 07
- Then an error "Day code must be entered." is shown

- Given I enter an invalid day code and press Cmd 07
- Then an error "Day code must between 1 to 7." is shown

- Given I enter zero as the start time and press Cmd 07
- Then an error "Start time must be entered." is shown

- Given I enter a start time outside 0800-2100 and press Cmd 07
- Then an error "Start time must be between 0800 and 2100." is shown

- Given I enter zero as the end time on Screen 2 and press Cmd 07
- Then an error "End time must be entered." is shown

- Given I enter an end time outside 0800-2200 on Screen 2 and press Cmd 07
- Then an error "End time must be between 0800 and 2200." is shown

- Given I enter an end time earlier than the start time on Screen 2 and press Cmd 07
- Then an error "End time must be >= Start time." is shown

- Given I leave the opening hour type blank on Screen 2 and press Cmd 07
- Then an error "Open hour type must be entered." is shown

- Given I enter an invalid opening hour type on Screen 2 and press Cmd 07
- Then an error "Opend hour type is not valid." is shown (verbatim, including the original source typo)

**Business Rules Covered:** BR-001, BR-002, BR-003, BR-004, BR-005, BR-006, BR-007, BR-008, BR-009, BR-010, BR-011, BR-012

**Notes for Business Owners:** A temporary record is written to the database the moment Screen 1 is accepted. If the system fails between Screen 1 and Screen 2 completion, an incomplete time-slot record may remain. See Known Gaps for details.

**User Interface:**
- Screen 1: Opening Hours Detail Maintenance (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Key Entry
- Screen 2: Opening Hours Detail Maintenance (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry (create mode)
- Screen 2 input fields: End Time (HHMM), Opening Hour Type (1-char with '?' hint)
- Read-only context: Schedule Code, Description, Day Code, Day Name, Start Time

---

### US-005: Update an Existing Time-Slot

**As a** school administrator
**I want to** update the end time or opening hour type of an existing time-slot
**So that** the schedule accurately reflects any changes to operating hours

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I have located an existing time-slot (via direct key entry, Cmd 02/03 search, or Roll keys)
- When I press Cmd 07 (Accept) on Screen 1 with the correct key fields
- Then Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2) opens in edit mode
- And the existing end time and type are pre-populated
- And the Delete option (Cmd 24) is visible

- Given I modify the end time or type and press Cmd 07 on Screen 2
- When all validations pass
- Then the record is updated and I am returned to Screen 1

- Given another user has the same record open when I try to access it
- When the system detects the conflict
- Then a record-lock notification is displayed (note: message may reference "subject no." -- this is a known source issue)
- And I can either wait and retry, or press Cmd 01 to return to Screen 1

**Business Rules Covered:** BR-002 through BR-011, BR-014

**User Interface:**
- Screen 2: Opening Hours Detail Maintenance (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry (edit mode)
- Cmd 24 (Delete) visible in edit mode

---

### US-006: Delete a Time-Slot

**As a** school administrator
**I want to** permanently delete a time-slot record that is no longer valid
**So that** the opening hour schedule accurately reflects the current operating days and times

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I have an existing time-slot open in Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2) in edit mode
- When I press Cmd 24 (Delete)
- Then the time-slot record is permanently removed from the database
- And I am returned to Screen 1

- Given I am in create mode on Screen 2 (new time-slot not yet saved)
- Then Cmd 24 is not visible and cannot be pressed

**Business Rules Covered:** BR-013

**Notes for Business Owners:** Deletion is immediate and permanent. There is no confirmation prompt. There is no undo. Deleted time-slots cannot be recovered without manual re-entry.

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- Mode: Edit (existing record only)
- Cmd 24 visible only when editing an existing record

---

### US-009: Cancel a New Time-Slot Entry in Progress

**As a** school administrator
**I want to** cancel the creation of a new time-slot after reaching Screen 2 without saving any data
**So that** I can exit gracefully if I entered the wrong key fields on Screen 1

**Priority:** P0 | **Confidence:** High

**Acceptance Criteria:**
- Given I have accepted Screen 1 for a new time-slot and Screen 2 (DDS record format: SCRN2) is open in create mode
- When I press Cmd 01 (Return) on Screen 2
- Then the temporary record created when Screen 1 was accepted is removed from the database
- And I am returned to Screen 1 with the Schedule Code, Day Code, Start Time, and Description fields cleared

**Business Rules Covered:** BR-012

**Notes for Business Owners:** Cancellation on Screen 2 during a new-record entry is designed to leave no trace in the database. However, if the system fails before the cancel is processed, an orphan skeleton record may remain (see Known Gaps).

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- Mode: Detail Entry (create mode)
- Cmd 01: cancel and roll back

---

### US-010: Select Day Code from Lookup Popup

**As a** school administrator
**I want to** enter '?' in the Day Code field to open an interactive selection popup showing all valid day codes
**So that** I do not need to remember the numeric day codes (1-7)

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- When I enter '?' in the Day Code field and press Cmd 07 (Accept)
- Then a selection popup is displayed listing all valid day codes and their names
- And I can select a day
- When I confirm my selection
- Then the selected day code is populated in the Day Code field and the day name is shown alongside it
- And the cursor returns to Screen 1 ready for me to continue

- Given the popup is displayed
- When I exit without selecting
- Then the Day Code field reverts to the value it had before '?' was entered

**Business Rules Covered:** BR-003, BR-015

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Day Code Popup (triggered by entering '?' in Day Code field)

---

### US-011: Select Opening Hour Type from Lookup Popup

**As a** school administrator
**I want to** enter '?' in the Opening Hour Type field on Screen 2 to open an interactive selection popup showing all valid types
**So that** I can choose the correct type for the time-slot without needing to recall the codes

**Priority:** P1 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- When I enter '?' in the Opening Hour Type field and press Cmd 07 (Accept)
- Then a selection popup is displayed listing all valid opening hour type codes and their descriptions
- And I can select a type
- When I confirm my selection
- Then the selected type code is populated and the type description is shown alongside it

- Given the popup is displayed
- When I exit without selecting
- Then the Opening Hour Type field reverts to the value it had before '?' was entered

**Business Rules Covered:** BR-010, BR-015

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 2 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN2)
- Mode: Opening Hour Type Popup (triggered by entering '?' in Opening Hour Type field)

---

## Epic 4: Reporting

---

### US-008: Submit the Opening Hours Print Report

**As a** school administrator
**I want to** submit a background print of all opening hour schedules and their time-slots
**So that** I have a printed reference copy of the complete opening hours configuration

**Priority:** P2 | **Confidence:** High

**Acceptance Criteria:**
- Given I am on Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- When I press Cmd 05 (Print File)
- Then the print job is submitted to the job queue as a background task
- And I am returned immediately to Screen 1 without waiting for the report to complete

**Business Rules Covered:** BR-016

**Notes for Business Owners:**
- The print report (SGM536) covers all opening hour headers and all associated time-slot detail records.
- There is no on-screen confirmation that the job was submitted successfully.
- The printed output will appear in the user's job output queue when the batch job completes.

**User Interface:**
- Screen: Opening Hours Detail Maintenance -- Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1)
- Mode: Key Entry
- Cmd 05 triggers background job submission

---

## Known Gaps and Business Risks

| Area of Risk | What Business Needs to Know | Affected Story |
|---|---|---|
| Orphan skeleton records | If the system fails between Screen 1 Accept and Screen 2 completion, an incomplete time-slot record may remain in the database with blank end time and blank type. No automatic cleanup has been identified. | US-004, US-009 |
| No internal authentication | The program does not verify the user's identity or access level. Any user who can reach the program directly can perform all operations including delete. | US-001 |
| Typos in two error messages | Two error messages contain confirmed source-code typos ("Openign" and "Opend"). These appear to users verbatim. Correcting them requires a source change and recompile. | US-004, US-005 |
| No delete confirmation prompt | Cmd 24 on Screen 2 immediately and permanently deletes the record with no confirmation dialog and no undo. | US-006 |
| Batch report has no submission feedback | Cmd 05 submits the print job silently; no message confirms success or failure to the user. | US-008 |
| Record-lock message references "subject no." | The lock-conflict message text appears to have been copied from a different module. The reference to "subject no." is confusing in the context of opening hour time-slots. | US-005 |

---

## Considerations for Modernisation

1. Replace the OPM RPG program model with ILE RPG free-format for improved maintainability.
2. Add an explicit user authentication check at program entry (equivalent to the SGM580 pattern used in other modules in this family).
3. Add a delete confirmation dialog before Cmd 24 completes the deletion.
4. Provide on-screen feedback after batch job submission (Cmd 05) so the user knows the job was accepted.
5. Correct the two error message typos ("Openign" and "Opend") and the anomalous lock-conflict message text.
6. Implement an automatic cleanup routine to detect and remove orphan skeleton records created by abnormal termination.
7. Consider replacing the Roll Up/Down navigation with a proper subfile display, which would give users a clearer overview of all time-slots before selecting one to edit.
8. The dependency on the generic reference table service (TBLF03/TBLF04/TBLFILE) is shared across many modules. Plan for a consistent migration strategy for this service when modernising.
