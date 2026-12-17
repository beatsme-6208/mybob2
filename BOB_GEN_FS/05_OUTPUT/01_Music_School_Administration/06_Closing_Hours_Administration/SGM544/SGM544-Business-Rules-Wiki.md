# Closing Hours Information Maintenance
## Business Rules Wiki

**Module:** Closing Hours Information Maintenance
**Primary Program:** SGM544CL
**Menu Area:** Music School Administration
**Version:** 1.0
**Generated:** December 2026
**Document Standard:** Business View v2 (BUSINESS_VIEW_PROMPT.md)

---

## Section 1: System Overview

This module allows authorised school staff to maintain closing hour records for a school or location. Each closing hour record defines a specific period during which a school is closed, identified by a closing hour code, a start date, and a start time. The detail record (accessed on Screen 2) captures the end date, end time, closing type, and an optional remark.

| Program | Type | Purpose |
|---|---|---|
| SGM544CL | CL Controller | Declares the closing code parameter as blank and calls SGM544 |
| SGM544 | RPG OPM Program | Two-screen maintenance: Screen 1 for code/date/time entry; Screen 2 for end date/end time/type/remark |
| SGM549 | RPG OPM Program | Closing hour code search popup (Cmd 02 on Screen 1) |
| SGM550 | RPG OPM Program | Closing hour detail search popup (Cmd 03 on Screen 1) |
| SGM545 | RPG OPM Program | Batch report program (triggered via Cmd 05 on Screen 1) |
| TBLF03 | RPG OPM Program | Reference table popup for selecting a closing type (available in BIBASSRC/MMSRC) |
| TBLF04 | RPG OPM Program | Reference table description lookup for closing type (available in BIBASSRC/MMSRC) |

---

## Section 2: How to Access

| Menu | Option | Called Program |
|---|---|---|
| Music School Administration | Closing Hour Information | SGM544CL |

No authentication program (such as SGM580) is called by this module. Access is controlled entirely by the IBM i job profile and menu security configuration.

---

## Section 3: User Stories Summary

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Enter a New Closing Hour Record | P0 | BR-001, BR-002, BR-003, BR-004, BR-005, BR-006 |
| US-002 | Update an Existing Closing Hour Record | P0 | BR-007, BR-008, BR-009, BR-010, BR-011 |
| US-003 | Delete a Closing Hour Record | P1 | BR-012, BR-013 |
| US-004 | Search for a Closing Hour Code | P1 | BR-014 |
| US-005 | Search for a Closing Hour Detail Record | P1 | BR-015 |
| US-006 | Select a Closing Type Using the Reference Popup | P0 | BR-016, BR-017 |
| US-007 | Print the Closing Hours Report | P2 | BR-018 |
| US-008 | Navigate Records Using Roll Keys | P2 | BR-019 |

---

## Section 4: Business Rules

---

### BR-001: Closing Hour Code Must Be Entered

**Rule:** The Closing Hour Code (3 characters) must not be blank when the user presses Cmd 07 (Accept) on Screen 1.

**Detail:** If the field is blank, the system displays error message 01: "Opening hour code must be entered." The screen is redisplayed with the code field highlighted.

**Note:** The error message text reads "Opening hour code" rather than "Closing hour code" -- this is a source code typo that has been present since the original release.

**Business Impact:**
- Pass: Every closing hour record is associated with a valid code.
- Fail: Without this check, records with no code cannot be reliably identified or retrieved.

**Related Stories:** US-001

---

### BR-002: Closing Hour Code Must Exist in the Closing Hour Header File

**Rule:** The entered Closing Hour Code must exist in the Closing Hour Header file (SGMCLH). If the code is not found, the system displays error message 02: "Openign hour code is not valid." The user must enter a valid code or use the search popup.

**Note:** The error message text contains a typo ("Openign" instead of "Opening") that is present in the source code.

**Business Impact:**
- Pass: Closing hour detail records are always linked to a valid header.
- Fail: If a header record is deleted externally (outside this program), subsequent maintenance attempts on its detail records will show this validation error.

**Related Stories:** US-001, US-002

---

### BR-003: Start Date Must Be Entered

**Rule:** Start Date must not be zero when the user accepts Screen 1.

**Detail:** If the Start Date is zero, error message 03 is displayed: "Start date must be entered." The start date field is highlighted.

**Related Stories:** US-001

---

### BR-004: Start Date Must Be a Valid Calendar Date

**Rule:** The entered Start Date is validated against the SGM525 date-validity check. If the date is not a valid DDMMYYYY calendar date, error message 04 is displayed: "Start date is invalid."

**Business Impact:**
- Pass: Only genuine calendar dates are accepted.
- Fail: An invalid date (such as 30/02/YYYY) would be rejected.

**Related Stories:** US-001

---

### BR-005: Start Date Must Fall Within an Acceptable Year Range

**Rule:** After passing the calendar-validity check, the Start Date is further validated by DAT506 to confirm it falls within an acceptable year range. If the year is out of range, error message is supplied by DAT506 and the start date field is highlighted.

**Related Stories:** US-001

---

### BR-006: Start Time Must Be Between 08:00 and 20:30

**Rule:** The Start Time must be non-zero and must fall between 0800 and 2030 (inclusive). If zero, error message 05 is shown. If outside range, error message 06: "Start time must be between 0800 and 2030."

**Related Stories:** US-001

---

### BR-007: End Date Must Be Entered

**Rule:** When the user accepts Screen 2, the End Date must not be zero. Error message 07: "End date must be entered."

**Related Stories:** US-001, US-002

---

### BR-008: End Date Must Be a Valid Calendar Date

**Rule:** End Date is validated by SGM525 for calendar validity. Invalid dates produce error message 08: "End date is invalid."

**Related Stories:** US-001, US-002

---

### BR-009: End Date Must Fall Within an Acceptable Year Range

**Rule:** End Date is further validated by DAT506 for year range. Out-of-range values produce an error and highlight the end date field.

**Related Stories:** US-001, US-002

---

### BR-010: End Date Must Be On or After Start Date

**Rule:** The End Date (in YYYYMMDD internal format) must be greater than or equal to the Start Date. If the end date is earlier than the start date, error message 09: "End date must be >= start date."

**Related Stories:** US-001, US-002

---

### BR-011: End Time Must Be Between 08:30 and 21:00 and Must Not Be Before Start Time

**Rule:** End Time must be non-zero and fall between 0830 and 2100. Additionally, the End Time must not be less than the Start Time. Three error conditions apply:
- Error 10: "End time must be entered." (if zero)
- Error 11: "End time must be between 0830 and 2100." (if outside range)
- Error 12: "End time must be >= Start time." (if less than start time)

**Related Stories:** US-001, US-002

---

### BR-012: Delete Is Only Permitted When Start Date Is After Today

**Rule:** The Cmd 24 (Delete) function is only visible and active on Screen 2 when the closing hour record's start date is strictly after the current system date (indicator 71 is ON). This prevents deletion of closing hour records for dates that have already passed.

**Detail:** This rule was introduced on 03/12/2015 by TAYLH. Before this change, records could be deleted regardless of date.

**Business Impact:**
- Pass: Historical closing hour records cannot be accidentally deleted.
- Fail: If a record's start date is set to a past date, deletion is permanently blocked.

**Related Stories:** US-003

---

### BR-013: Cmd 01 (Cancel) on Screen 2 Deletes Any Tentatively Created Record

**Rule:** When a new record is created by Screen 1 (tentative write), and the user then presses Cmd 01 on Screen 2 to cancel, the tentatively written record is immediately deleted. The form is reset and control returns to Screen 1.

**Detail:** A new record is written to the Closing Hours Detail file when the user first navigates from Screen 1 to Screen 2. This is a "tentative write" pattern. If the user cancels on Screen 2, the record must be cleaned up to avoid an orphaned record.

**Business Impact:**
- Pass: No incomplete or orphaned records are left in the database.
- Risk: If the job terminates abnormally between the Screen 1 write and the Screen 2 delete, an orphaned tentative record may remain.

**Related Stories:** US-003

---

### BR-014: Closing Hour Code Can Be Looked Up Using the Search Popup

**Rule:** On Screen 1, Cmd 02 opens the SGM549 Closing Hour Code search popup. The selected code is returned and loaded into the code field, and the description is retrieved from the header file.

**Related Stories:** US-004

---

### BR-015: Closing Hour Detail Record Can Be Located Using the Detail Search Popup

**Rule:** On Screen 1, Cmd 03 opens the SGM550 Closing Hour Detail search popup. The selected record (code, start date, start time) is returned to Screen 1 and navigation goes directly to the GETREC tag to load the existing record into Screen 2.

**Related Stories:** US-005

---

### BR-016: Closing Type Must Be Entered

**Rule:** The Closing Type field on Screen 2 must not be blank. Error message 14: "Closing type must be entered."

**Related Stories:** US-006

---

### BR-017: Closing Type Must Be a Valid Reference Table Code; Popup Available

**Rule:** The Closing Type is validated against the SCLTYP partition of the reference table using TBLF04. If not valid, error message 15: "Closing type is not valid."

If the user enters '?' in the Closing Type field, the TBLF03 popup is opened to allow interactive selection from the reference table. The selected code is returned and filled in automatically.

**Related Stories:** US-006

---

### BR-018: Batch Report Is Triggered via Cmd 05 on Screen 1

**Rule:** Pressing Cmd 05 on Screen 1 triggers the PRINT subroutine, which calls SBMPGM with program name 'SGM545' to submit the closing hours batch report to the job queue. The user is returned to Screen 1 after submission.

**Related Stories:** US-007

---

### BR-019: Roll Keys Navigate Forward and Backward Through All Closing Hour Detail Records

**Rule:** On Screen 1, the Roll Up key (F8) advances to the next closing hour detail record in the file. The Roll Down key (F7) moves to the previous record. At the end or beginning of the file, the keys wrap around.

**Detail:** Navigation reads the SGMCLD file sequentially by composite key (closing code + start date + start time). After navigating to a record, the start date is converted from YYYYMMDD to DDMMYYYY for display.

**Related Stories:** US-008

---

## Section 5: Process Flow

### Screen 1 -- Closing Hour Code Entry

1. The SGM544CL controller declares the closing code as blank and calls SGM544.
2. SGM544 opens MENUCTL and chains to record 1 to get the screen header (school name, screen ID).
3. DATE10 is called to get the current date with century (DDMMYYYY). DAT507 converts it to YYYYMMDD for internal comparisons.
4. Screen 1 is displayed. The user can:
   - Enter the Closing Hour Code, Start Date, and Start Time directly.
   - Press Cmd 02 to search for a code (SGM549 popup).
   - Press Cmd 03 to search for an existing detail record (SGM550 popup).
   - Press Cmd 05 to print the closing hours report.
   - Use Roll keys to navigate through all existing records.
   - Press Cmd 01 to exit.
5. When the user presses Cmd 07 (Accept), all Screen 1 fields are validated (code, start date, start time -- BRs 001-006).
6. If validation passes, the system chains to SGMCLD using the composite key. If a record lock is encountered, DEV500 is called to display a lock warning and offer retry or cancel.

### Screen 2 -- End Date / End Time / Type / Remark Entry

7. If the record is not found (new entry), a tentative record is written to SGMCLD with the code, start date, start time, and initial closing type/remark values.
8. If the record is found (existing), the existing end date, end time, closing type, and remark are loaded. The closing type description is retrieved via TBLF04. The 03/12/2015 amendment checks whether the start date is after today -- if so, Cmd 24 (Delete) becomes available.
9. Screen 2 is displayed. The user can:
   - Enter or change End Date, End Time, Closing Type (or use '?' popup), and Remark.
   - Press Cmd 01 to cancel (deletes any tentative record if new).
   - Press Cmd 24 to delete the record (only if start date is after today -- BR-012).
   - Press Cmd 07 to accept and save.
10. On Cmd 07, end date, end time, and closing type are validated (BRs 007-017).
11. If all validations pass, the record is re-chained for update and UPDATRSGMCLD writes the final values.
12. Control returns to Screen 1.

---

## Section 6: Validation Rules

| Rule | Field | Condition | Error | Indicator |
|---|---|---|---|---|
| BR-001 | Closing Hour Code | Blank | Opening hour code must be entered. | *IN21 |
| BR-002 | Closing Hour Code | Not in SGMCLH | Openign hour code is not valid. | *IN21 |
| BR-003 | Start Date | Zero | Start date must be entered. | *IN22 |
| BR-004 | Start Date | Not a valid DDMMYYYY date | Start date is invalid. | *IN22 |
| BR-005 | Start Date | Outside year range | DAT506 error message | *IN22 |
| BR-006 | Start Time | Zero or outside 0800-2030 | ERR,05 or ERR,06 | *IN23 |
| BR-007 | End Date | Zero | End date must be entered. | *IN24 |
| BR-008 | End Date | Not a valid DDMMYYYY date | End date is invalid. | *IN24 |
| BR-009 | End Date | Outside year range | DAT506 error message | *IN24 |
| BR-010 | End Date | Less than Start Date | End date must be >= start date. | *IN24 |
| BR-011 | End Time | Zero, outside 0830-2100, or less than start time | ERR,10 / ERR,11 / ERR,12 | *IN25 |
| BR-016 | Closing Type | Blank | Closing type must be entered. | *IN26 |
| BR-017 | Closing Type | Not in SCLTYP reference table | Closing type is not valid. | *IN26 |

---

## Section 7: Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Access the module | Menu access via IBM i job profile | No internal authentication (no SGM580 call) |
| Read closing hour codes | Object-level read authority to SGMCLH | Required for code validation on Screen 1 |
| Maintain closing hour details | Object-level update/delete authority to SGMCLD | Required for create, update, and delete on Screen 2 |
| Delete records | Object-level delete authority to SGMCLD | Also requires start date to be after today (BR-012) |
| Submit print job | Authority to call SBMPGM and submit jobs | Required for Cmd 05 print trigger |

---

## Section 8: Data Entities

| Entity | File | Key | Description |
|---|---|---|---|
| Closing Hour Header | SGMCLH | SCLCOD (3A) | Defines the closing hour code and description |
| Closing Hour Detail | SGMCLD | SCLCOD + SCLSDT + SCLSTI (composite) | Defines each closing period: end date, end time, type, remark |
| Screen Header Control | MENUCTL | Record 1 | Provides school name (CTLCTR) and screen footer (CTLSCR) |
| Closing Type Reference | TBLFILE (SCLTYP partition) | TBLNAM + TBLVAL | Valid closing type codes and descriptions |

---

## Section 9: Error Messages

| Number | Message Text | Condition |
|---|---|---|
| ERR,01 | Opening hour code must be entered. | Closing code is blank on Screen 1 (source text has wrong header word) |
| ERR,02 | Openign hour code is not valid. | Closing code not found in SGMCLH (source text has typo "Openign") |
| ERR,03 | Start date must be entered. | Start date is zero on Screen 1 |
| ERR,04 | Start date is invalid. | Start date fails SGM525 calendar validation |
| ERR,05 | Start time must be entered. | Start time is zero on Screen 1 |
| ERR,06 | Start time must be between 0800 and 2030. | Start time outside valid range |
| ERR,07 | End date must be entered. | End date is zero on Screen 2 |
| ERR,08 | End date is invalid. | End date fails SGM525 calendar validation |
| ERR,09 | End date must be >= start date. | End date is before start date |
| ERR,10 | End time must be entered. | End time is zero on Screen 2 |
| ERR,11 | End time must be between 0830 and 2100. | End time outside valid range |
| ERR,12 | End time must be >= Start time. | End time is before start time |
| ERR,13 | Determine who is using subject no. before pressing Cmd 05 | Record lock detected (DEV500 warning) |
| ERR,14 | Closing type must be entered. | Closing type blank on Screen 2 |
| ERR,15 | Closing type is not valid. | Closing type not in SCLTYP reference table |

**Note:** ERR,02 contains a source code typo: "Openign" (should be "Opening"). ERR,01 also incorrectly says "Opening hour code" instead of "Closing hour code". Both are preserved verbatim from the source.

---

## Section 10: External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGMCLH | Closing Hour Header file (read only for code validation) | Available -- BIBASSRC/SCSRC |
| SGMCLD | Closing Hour Detail file (read/update/delete/create) | Available -- BIBASSRC/SCSRC |
| MENUCTL | Screen header control file (school name and footer) | Available -- BIBASSRC/CTLSRC |
| SGM549 | Closing hour code search popup (Cmd 02) | Available -- BIBASSRC/SCSRC |
| SGM550 | Closing hour detail search popup (Cmd 03) | Available -- BIBASSRC/SCSRC |
| SGM545 | Batch closing hours report (called via SBMPGM) | Available -- BIBASSRC/SCSRC |
| TBLF03 | Reference table selection popup for closing type | Available -- BIBASSRC/MMSRC |
| TBLF04 | Reference table description lookup for closing type | Available -- BIBASSRC/MMSRC |
| SBMPGM | Batch job submission utility (Cmd 05 print) | Available -- BIBASSRC/CTLSRC |
| DATE10 | Current date with century utility | Not found in BIBASSRC -- HIGH migration risk |
| DAT507 | Date format conversion (DMY/YMD) | Not found in BIBASSRC -- HIGH migration risk |
| DAT506 | Year range validation | Not found in BIBASSRC -- HIGH migration risk |
| DEV500 | Record lock handler | Available -- BIBASSRC/CTLSRC |
| SGM525 | Date validity check (DDMMYYYY) | Available -- BIBASSRC/SCSRC |

---

## Section 11: Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Tentative-write orphan risk | If the job terminates abnormally after Screen 1 writes the record but before Screen 2 can delete it on cancel, an orphaned record with no end date/time will remain in SGMCLD. | US-001, US-003 |
| Source code typos in error messages | ERR,01 and ERR,02 contain "Opening" instead of "Closing" (and ERR,02 has the additional typo "Openign"). These are displayed to users. | US-001, US-002 |
| Delete blocked by past start date | A closing hour record with a start date in the past cannot be deleted through this program. If such a record needs correction, a DFU or administrative intervention is required. | US-003 |
| No internal authentication | Any user with menu access can maintain or delete closing hour records. No role-based restriction is enforced within the program. | US-001, US-002, US-003 |
| DATE10, DAT507, DAT506 missing | These date utility programs are not found in BIBASSRC. They are HIGH-risk missing dependencies for any modernisation or migration project. | US-001 |
| *IN27 indicator unused | Indicator *IN27 is defined in the DDS as a conditioning indicator for WCDDSC (Remark field highlight on Screen 2) but is never SET in the RPG source. The remark field is always displayed without highlight. | US-001, US-002 |

---

## Section 12: Considerations for Modernisation

1. Replace the tentative-write pattern with a two-phase commit approach (collect all Screen 2 data before writing any record) to eliminate orphan risk.
2. Correct the source code typos in ERR,01 and ERR,02 to show "Closing" instead of "Opening".
3. Add SGM580 authentication to enforce role-based access consistent with other maintenance modules.
4. Replace GOTO-based flow control with structured ILE RPG free-format logic.
5. Convert DATE10 / DAT507 / DAT506 calls to Db2 for i built-in date functions to remove the missing dependency risk.
6. Convert SGM525 and DAT506 date validation to Db2 SQL or %date() built-in functions.
7. Set *IN27 correctly if the remark field highlight is intended, or remove it from the DDS to reduce maintenance confusion.
8. Replace the SBMPGM batch submission pattern with a proper SBMJOB CL command for auditability and scheduling control.
