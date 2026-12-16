# Opening Hours Detail Maintenance
## Business Rules Wiki

**Module:** Opening Hours Detail Maintenance
**Primary Program:** SGM535CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Section 1: System Overview

This module allows authorised users to create, update, and delete individual opening hour time-slot records for a school. Each time-slot belongs to an opening hour schedule (maintained separately in the Opening Hours Header Maintenance module). A time-slot is defined by its schedule code, day of the week, and start time.

The module uses a two-screen entry process. The first screen collects the schedule code, day, and start time that identify the slot. The second screen collects the end time and hour type that complete the slot's definition.

| Program | Type | Purpose |
|---|---|---|
| SGM535CL | CL Controller | Launches the maintenance program with a blank initial schedule code |
| SGM535 | RPG OPM Program | Two-screen maintenance logic; create, update, delete time-slot records |
| SGM535FM | Display File | Defines the two entry screens |
| SGM547 | RPG OPM Program | Schedule code search popup; called from Screen 1 |
| SGM548 | RPG OPM Program | Time-slot detail search popup; called from Screen 1 |
| SGM536 | RPG OPM Program | Batch report; prints all opening hour schedules and their time-slots |

---

## Section 2: How to Access

This module is accessed from the Music School Administration menu.

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration (YMACA1 or equivalent) | Opening Hours Detail Maintenance | SGM535CL |

The program does not perform its own login check. Access is controlled entirely by the calling menu. Any user reaching this program is assumed to have been authenticated at the menu level.

---

## Section 3: User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Launch Opening Hours Detail Maintenance | P0 | BR-001 |
| US-002 | Search for a Schedule Code | P1 | BR-001, BR-002 |
| US-003 | Search for an Existing Time-Slot | P1 | BR-001 |
| US-004 | Create a New Time-Slot | P0 | BR-001 through BR-013 |
| US-005 | Update an Existing Time-Slot | P0 | BR-002 through BR-011 |
| US-006 | Delete a Time-Slot | P1 | BR-014 |
| US-007 | Navigate Through Time-Slots with Roll Keys | P1 | -- |
| US-008 | Submit the Opening Hours Print Report | P2 | BR-017 |
| US-009 | Cancel a New Time-Slot Entry in Progress | P0 | BR-013 |
| US-010 | Select Day Code from Lookup Popup | P1 | BR-004, BR-016 |
| US-011 | Select Opening Hour Type from Lookup Popup | P1 | BR-011, BR-016 |

---

## Section 4: Business Rules

---

### BR-001: Schedule Code Must Exist Before Entering a Time-Slot

**Rule:** An opening hour schedule code must be entered and must already exist before a time-slot can be created or modified.

**Detail:** The schedule code entered in Screen 1 is validated against the existing schedule registry. If the code is blank or unrecognised, entry is blocked.

**Business Impact:**
- Pass: The schedule description is displayed alongside the code, and the user may proceed to enter the time-slot details.
- Fail: An error is shown at the Schedule Code field. The user must enter a valid code or use the search popup (Cmd 02) to find one.

**Related Stories:** US-001, US-002, US-004, US-005

---

### BR-002: Day Code Must Be Entered

**Rule:** A day code must be entered to identify which day of the week the time-slot applies to.

**Detail:** The day code is a single character. The '?' character may be entered to open a selection popup showing all valid day codes.

**Business Impact:**
- Pass: The day name (e.g. "Monday") is displayed alongside the code, and the user may proceed.
- Fail: An error "Day code must be entered." is shown. The cursor is positioned on the Day Code field.

**Related Stories:** US-004, US-005, US-010

---

### BR-003: Day Code Must Be a Valid Day-of-Week Code

**Rule:** The day code entered must be one of the valid day-of-week codes defined in the system reference table (codes 1 through 7).

**Detail:** The reference table partition SZDAYC holds the valid day codes. The validation is performed by the reference table validation service. If the code is not in the table, entry is blocked.

**Business Impact:**
- Pass: The day name is retrieved and displayed.
- Fail: An error "Day code must between 1 to 7." is shown. The user must correct the entry or use '?' to open the popup.

**Related Stories:** US-004, US-005, US-010

---

### BR-004: Start Time Must Be Entered

**Rule:** A start time must be entered; a zero value is treated as not entered.

**Detail:** Start time is stored and displayed as a 4-digit 24-hour value (HHMM format).

**Business Impact:**
- Pass: Validation proceeds to the time range check.
- Fail: An error "Start time must be entered." is shown. The cursor is positioned on the Start Time field.

**Related Stories:** US-004, US-005

---

### BR-005: Start Time Must Be Within Permitted Business Hours

**Rule:** The start time must be between 08:00 and 21:00 (inclusive).

**Detail:** Times outside this window are rejected regardless of other conditions.

**Business Impact:**
- Pass: SCRN2 opens for entry of end time and hour type.
- Fail: An error "Start time must be between 0800 and 2100." is shown.

**Related Stories:** US-004, US-005

---

### BR-006: End Time Must Be Entered

**Rule:** An end time must be entered on Screen 2; a zero value is treated as not entered.

**Business Impact:**
- Pass: Validation proceeds to the end time range check.
- Fail: An error "End time must be entered." is shown. The cursor is positioned on the End Time field.

**Related Stories:** US-004, US-005

---

### BR-007: End Time Must Be Within Permitted Business Hours

**Rule:** The end time must be between 08:00 and 22:00 (inclusive).

**Detail:** The end time upper limit (22:00) is wider than the start time upper limit (21:00) to allow for sessions that run to the close of the extended operating window.

**Business Impact:**
- Pass: Validation proceeds to the end-vs-start time check.
- Fail: An error "End time must be between 0800 and 2200." is shown.

**Related Stories:** US-004, US-005

---

### BR-008: End Time Must Be At or After Start Time

**Rule:** The end time of a time-slot must be greater than or equal to the start time.

**Detail:** This prevents the creation of logically invalid time-slots.

**Business Impact:**
- Pass: Validation proceeds to the opening hour type check.
- Fail: An error "End time must be >= Start time." is shown.

**Related Stories:** US-004, US-005

---

### BR-009: Opening Hour Type Must Be Entered

**Rule:** An opening hour type must be entered on Screen 2; a blank value is not accepted.

**Detail:** The '?' character may be entered to open a type selection popup.

**Business Impact:**
- Pass: Validation proceeds to the type code check.
- Fail: An error "Open hour type must be entered." is shown. The cursor is positioned on the Opening Hour Type field.

**Related Stories:** US-004, US-005, US-011

---

### BR-010: Opening Hour Type Must Be a Recognised Code

**Rule:** The opening hour type entered must be a valid code defined in the system's opening hour type reference table (SOPTYP partition).

**Business Impact:**
- Pass: The type description is retrieved and displayed. The time-slot record is saved.
- Fail: An error "Opend hour type is not valid." is shown. (Note: the original source contains the typo "Opend" -- this is preserved verbatim in the system message.)

**Related Stories:** US-004, US-005, US-011

---

### BR-011: Each Time-Slot Is Uniquely Identified by Schedule Code + Day + Start Time

**Rule:** The combination of schedule code, day code, and start time must be unique across all time-slot records. No two records may share the same combination.

**Detail:** This uniqueness constraint is enforced at the database file level.

**Business Impact:**
- Pass: The record is created or found as expected.
- Fail: Attempting to create a duplicate combination will conflict with an existing record (the system will find the existing record and open it in edit mode instead of creating a new one).

**Related Stories:** US-004

---

### BR-012: New Record Uses a Tentative Write Pattern

**Rule:** When creating a new time-slot, a temporary (skeleton) record is written to the database as soon as Screen 1 is accepted. If the user cancels at Screen 2, this temporary record is deleted.

**Detail:** This pattern locks the new record key during the Screen 2 entry session, preventing another user from creating an identical time-slot concurrently. The skeleton record has blank end time and type until Screen 2 is accepted.

**Business Impact:**
- Pass: On Screen 2 Accept, the skeleton record is completed with the end time and type.
- Fail (cancel at Screen 2): The skeleton record is deleted; no data is persisted.
- Risk: If the job terminates abnormally between Screen 1 Accept and Screen 2 Accept, an orphan skeleton record (with blank end time and blank type) may remain in the database. No automatic cleanup process has been identified in the source code.

**Related Stories:** US-004, US-009

---

### BR-013: Delete Is Available Only for Existing Records

**Rule:** The Delete command (Cmd 24) is only visible and available on Screen 2 when viewing an existing time-slot record. It is not available during new-record creation.

**Business Impact:**
- Pass (existing record): Delete removes the record permanently. The user is returned to Screen 1.
- Not applicable (new record): The Delete option does not appear; cancellation (Cmd 01) is used instead.

**Related Stories:** US-006

---

### BR-014: Concurrent Record Access Is Managed with a Lock Handler

**Rule:** If a time-slot record is currently in use by another user, the system presents a record-lock notification and waits for the user to decide whether to retry or cancel.

**Detail:** The lock handler (DEV500) is an external utility that manages this dialog. The user can either press Return to abandon the edit or wait and retry.

**Business Impact:**
- Pass (after retry): The user gains access and can continue.
- Pass (cancel): The user is returned to Screen 1 without any change.

**Related Stories:** US-004, US-005

---

### BR-015: The '?' Entry in Code Fields Triggers a Selection Popup

**Rule:** Entering '?' in the Day Code field or the Opening Hour Type field opens an interactive selection popup showing all valid options. The user can select an entry and have it populated automatically.

**Detail:** This applies to two fields only: Day Code on Screen 1, and Opening Hour Type on Screen 2. It does not apply to the Schedule Code field (which uses a dedicated search command key instead).

**Business Impact:**
- Pass: The selected code and its description are populated automatically.
- Not selected: If the user exits the popup without selecting, the field reverts to its previous value.

**Related Stories:** US-010, US-011

---

### BR-016: Batch Report Is Submitted Asynchronously

**Rule:** Pressing Cmd 05 on Screen 1 submits the opening hours report as a background (batch) job. The user does not wait for the report to complete; they are returned to Screen 1 immediately.

**Business Impact:**
- Pass: The job is queued. The report (covering all opening hour schedules and their time-slots) will be available once the batch job completes.
- Risk: No on-screen confirmation of successful job submission is displayed.

**Related Stories:** US-008

---

## Section 5: Process Flow

The following describes the complete user journey through the Opening Hours Detail Maintenance screens.

1. The user accesses the module from the Music School Administration menu.
2. Screen 1 (green-screen title: 'Opening Hours Detail Maintenance', DDS record format: SCRN1) is displayed. The screen shows input fields for schedule code, day code, and start time.
3. The user may search for a valid schedule code using Cmd 02. A search popup is displayed showing existing schedule codes and descriptions. The user selects one and it is populated on Screen 1.
4. The user may search for an existing time-slot using Cmd 03. A search popup is displayed showing all time-slots for the entered schedule code. Selecting a record populates all three key fields and opens Screen 2 directly.
5. The user enters or confirms the schedule code, day code, and start time, then presses Cmd 07 (Accept).
6. The system validates all three fields in sequence. If any fails, an error is shown and the user must correct the entry.
7. If all Screen 1 validations pass:
   a. If the time-slot already exists, Screen 2 (DDS record format: SCRN2) opens in edit mode showing the existing end time and type.
   b. If the time-slot is new, a temporary record is created and Screen 2 opens in create mode.
8. The user enters end time and opening hour type, then presses Cmd 07 (Accept).
9. The system validates both fields. If any fails, an error is shown and the user must correct the entry.
10. If all Screen 2 validations pass, the record is saved. The user is returned to Screen 1 to work on another time-slot.
11. At any time on Screen 2, the user may press Cmd 01 (Return) to cancel. For a new record, the temporary record is removed. For an existing record, no changes are saved.
12. On Screen 2 for an existing record, the user may press Cmd 24 (Delete) to permanently remove the time-slot. The user is returned to Screen 1.
13. On Screen 1, pressing Cmd 01 exits the program.

---

## Section 6: Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Schedule code must be entered | Schedule Code field on Screen 1 | Error shown; cursor on Schedule Code; user must enter or search for a code |
| Schedule code must be recognised | Schedule Code field on Screen 1 | Error "Openign hour code is not valid." shown (verbatim including typo); user must correct |
| Day code must be entered | Day Code field on Screen 1 | Error "Day code must be entered." shown; cursor on Day Code |
| Day code must be valid (1 to 7) | Day Code field on Screen 1 | Error "Day code must between 1 to 7." shown; user must correct or use '?' popup |
| Start time must be entered | Start Time field on Screen 1 | Error "Start time must be entered." shown; cursor on Start Time |
| Start time must be 0800-2100 | Start Time field on Screen 1 | Error "Start time must be between 0800 and 2100." shown |
| End time must be entered | End Time field on Screen 2 | Error "End time must be entered." shown; cursor on End Time |
| End time must be 0800-2200 | End Time field on Screen 2 | Error "End time must be between 0800 and 2200." shown |
| End time must be >= start time | End Time vs Start Time on Screen 2 | Error "End time must be >= Start time." shown |
| Opening hour type must be entered | Opening Hour Type field on Screen 2 | Error "Open hour type must be entered." shown; cursor on Opening Hour Type |
| Opening hour type must be valid | Opening Hour Type field on Screen 2 | Error "Opend hour type is not valid." shown (verbatim including typo) |

---

## Section 7: Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | Menu-level authority only | No internal authentication check; SGM535CL does not call an authentication routine |
| Create time-slot | Menu-level authority only | No role check within the program |
| Update time-slot | Menu-level authority only | No role check within the program |
| Delete time-slot | Menu-level authority only | Cmd 24 visible only for existing records; no additional authority check |
| Submit batch report | Menu-level authority only | Submitted asynchronously via SBMPGM |

**Security Risk:** This module does not perform any internal user authentication. The assumption is that the calling menu (e.g. YMACA1) has already verified the user's identity and access level before launching this program. Any user who can directly invoke SGM535CL (e.g. via a command line) can perform all operations including delete, with no restriction.

---

## Section 8: Data Entities

| Field | Description | Rule |
|---|---|---|
| Schedule Code | A 3-character code identifying the opening hour schedule this time-slot belongs to | Must exist in the opening hour schedule registry before a time-slot can be created |
| Schedule Description | A text description of the schedule | Retrieved automatically from the schedule registry; not entered by the user |
| Day Code | A single-character code (1-7) identifying the day of the week | Must be one of the 7 valid day codes; '?' opens a selection popup |
| Day Name | The full name of the day corresponding to the day code | Retrieved from the reference table; displayed for confirmation |
| Start Time | The start time of the operating slot in HHMM 24-hour format | Must be between 0800 and 2100; must be non-zero |
| End Time | The end time of the operating slot in HHMM 24-hour format | Must be between 0800 and 2200; must be >= start time |
| Opening Hour Type | A single-character code identifying the category of operating slot | Must be one of the valid codes in the opening hour type reference table; '?' opens a selection popup |
| Hour Type Description | A description of the opening hour type | Retrieved from the reference table; displayed for confirmation |

---

## Section 9: Error Messages

| Message (verbatim from source) | When Shown |
|---|---|
| "Opening hour code must be entered." | Schedule code field is blank when Accept is pressed on Screen 1 |
| "Openign hour code is not valid." | Schedule code entered does not exist in the schedule registry (note: typo "Openign" in source) |
| "Day code must be entered." | Day code field is blank when Accept is pressed on Screen 1 |
| "Day code must between 1 to 7." | Day code entered is not in the valid day code reference table (missing "be" in message) |
| "Start time must be entered." | Start time is zero when Accept is pressed on Screen 1 |
| "Start time must be between 0800 and 2100." | Start time is outside the permitted 0800-2100 range |
| "End time must be entered." | End time is zero when Accept is pressed on Screen 2 |
| "End time must be between 0800 and 2200." | End time is outside the permitted 0800-2200 range |
| "End time must be >= Start time." | End time is earlier than start time |
| "Open hour type must be entered." | Opening hour type field is blank when Accept is pressed on Screen 2 |
| "Opend hour type is not valid." | Opening hour type entered is not in the valid type reference table (note: typo "Opend" in source) |
| "Determine who is using subject no. before pressing Cmd 05" | Shown in the record-lock dialog when another user has the record open (note: message text appears copied from another module; "subject no." is not applicable here) |

---

## Section 10: External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| Opening Hours Header file (SGMOPH) | Stores schedule codes and descriptions; validated when the user enters a schedule code | Available -- BIBASSRC/SCSRC |
| Opening Hours Detail file (SGMOPD) | Main data store for time-slot records; full create/update/delete operations | Available -- BIBASSRC/SCSRC |
| Day Code Reference Table (SZDAYC partition) | Provides valid day codes (1-7) and their descriptions; used for validation and display | Available -- BIBASSRC/MMSRC (via TBLF03/TBLF04) |
| Opening Hour Type Reference Table (SOPTYP partition) | Provides valid opening hour type codes and their descriptions; used for validation and display | Available -- BIBASSRC/MMSRC (via TBLF03/TBLF04) |
| Menu Control File (MENUCTL) | Provides screen header text (control centre name, screen footer) | Available -- BIBASSRC/CTLSRC |
| Date Utility (DATE10) | Provides the current date in day/month/year format with century | Available -- BIBASSRC/CTLSRC |
| Record Lock Handler (DEV500) | Manages concurrent record access; prevents two users editing the same time-slot simultaneously | Available -- BIBASSRC/CTLSRC |
| Batch Job Submission Utility (SBMPGM) | Submits the opening hours print report as a background job | Available -- BIBASSRC/CTLSRC |
| Reference Table Popup (TBLF03) | Interactive selection popup for day codes and hour types when '?' is entered | Available -- BIBASSRC/MMSRC |
| Reference Table Validation (TBLF04) | Validates day codes and hour type codes against the reference table | Available -- BIBASSRC/MMSRC |
| Opening Hours Print Report (SGM536) | Batch report that prints all schedule headers and their time-slot details | Available -- BIBASSRC/SCSRC |

---

## Section 11: Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Orphan skeleton records | If the job terminates abnormally (power failure, system crash) after Screen 1 Accept but before Screen 2 Accept, a skeleton record with blank end time and blank type will remain in the database. No automatic cleanup has been identified. Business should periodically check for and remove records with blank type or zero end time. | US-004, US-012 |
| No internal authentication | This program does not check the user's identity or authority level. Anyone able to run SGM535CL directly (e.g. from a command prompt) can create, update, or delete any time-slot record. Access should be restricted to the calling menu only. | US-001 |
| Typos in two error messages | Two error messages in the system contain confirmed source-code typos: "Openign hour code is not valid." (should be "Opening") and "Opend hour type is not valid." (should be "Opening"). These messages appear to users exactly as written. Correcting them requires a source code change and recompile. | US-004, US-005 |
| Duplicate label at Screen 2 row 13 | The DDS source defines two labels at row 13 on Screen 2: "End Time.........:" and "Opening Hour Type:". Only the second label is displayed (DDS render order). This is a minor display inconsistency in the source; the End Time label appears at a different row to what the DDS defines. Business should validate the actual screen appearance. | US-004 |
| Record-lock message references "subject no." | The message shown during a record-lock conflict ("Determine who is using subject no. before pressing Cmd 05") contains text that appears to have been copied from a different module. The reference to "subject no." is not relevant to opening hour time-slots. This may confuse users who encounter a lock conflict. | US-004, US-005 |
| No delete confirmation prompt | Pressing Cmd 24 on Screen 2 immediately deletes the time-slot with no confirmation prompt. There is no undo capability. | US-006 |
| Batch report submission has no feedback | When the user presses Cmd 05 to submit the print report, no confirmation message is displayed. The user has no way to know whether the job was successfully submitted from within the program. | US-008 |

---

## Section 12: Considerations for Modernisation

1. Replace the OPM RPG program model with ILE RPG free-format to improve maintainability and enable use of modern IBM i features such as structured exception handling.
2. Convert direct file I/O to embedded SQL or SQL-based service programs to simplify record retrieval, reduce indicator dependency, and improve query flexibility.
3. Implement an explicit application-level authentication call (equivalent to SGM580 in other modules) to remove reliance on menu-level security only.
4. Add a delete confirmation prompt to Cmd 24 to prevent accidental deletion of time-slot records.
5. Correct the two error message typos ("Openign" and "Opend") and the anomalous record-lock message text ("subject no.") as part of any modernisation effort.
6. Address the orphan skeleton record risk by implementing an automatic cleanup routine that runs at program start to detect and remove skeleton records created by abnormal termination.
7. The generic reference table service (TBLF03/TBLF04 against TBLFILE) is a dependency shared across many modules. Modernisation teams should plan for this shared service to be migrated consistently across all dependent programs.
8. Consider replacing the ROLLUP/ROLLDOWN navigation pattern with a proper subfile search screen (similar to SGM548) to give users a clearer view of all time-slots before selecting one to edit.
