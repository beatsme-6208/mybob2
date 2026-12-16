# Teacher Payroll/Royalty Dates Maintenance
## Business Rules Wiki

**Module:** Teacher Payroll/Royalty Processing Dates Maintenance
**Primary Program:** SGM599CL / SGM599
**CSV S No:** 13
**Standard:** Business View v2
**Date:** December 2026

---

## 1. Module Purpose

This screen maintains the monthly processing date records that drive teacher payroll and royalty calculations. For each calendar month, an authorised user defines the specific day of the month on which teacher payroll is processed and the day on which royalty processing occurs. These dates are referenced by the teacher adjustment system to determine processing windows.

---

## 2. User Interface Overview

**Screen 1 -- Month Entry**
(green-screen title: 'SGM599-1', DDS record format: SCRN1)
The user enters or searches for a year-month (in YYYYMM format). The screen shows the current processing dates for the selected month.

**Screen 2 -- Day Entry**
(green-screen title: 'SGM599-2', DDS record format: SCRN2)
The user enters the day-of-month for teacher payroll processing and for royalty processing. The system computes and displays the resulting full dates. Audit information (created and updated user, date, time) is shown for existing records.

**Screen 3 -- Print Prompt**
(green-screen title: 'SGM599-3', DDS record format: SCRN3)
The user can request a printed listing of all processing dates for a specified year (or all years).

---

## 3. Navigation and Access

| Action | Key / Entry |
|---|---|
| Return to main menu | Cmd 01 (from Screen 1) |
| Return to Screen 1 without saving | Cmd 01 (from Screen 2) |
| Search for a year-month | Cmd 02 |
| Open print prompt | Cmd 05 |
| Add a new month record | Cmd 09 |
| Accept and save | Cmd 07 |
| Delete a month record | Cmd 24 (conditions apply) |
| Page forward / backward | Roll Up / Roll Down |

**Access Requirement:** School user authentication is required. Minimum access level 1.

---

## 4. Business Rules

### BR-001: One Record Per Month

**Rule:** Only one payroll/royalty processing date record is allowed per calendar month.

**Detail:** If a record already exists for the entered month, the system blocks the add operation.

**Business Impact:**
- Pass: The month is unique; a new record may be created.
- Fail: 'Payroll/Royalty Processing rec exist, <ADD> not allowed !'

**Related Stories:** US-002

---

### BR-002: Only Future Months May Be Added

**Rule:** Processing date records can only be added for months that have not yet occurred.

**Detail:** The system compares the entered year-month against the current date. Past or current months cannot have new records added.

**Business Impact:**
- Pass: The month is in the future; the add proceeds.
- Fail: 'Payroll/Royalty Date not allowed for Past Date !'

**Related Stories:** US-002

---

### BR-003: Cannot Modify Months with Existing Payroll Adjustments

**Rule:** A processing date record cannot be changed or deleted if teacher payroll adjustment records already exist for that month.

**Detail:** The system checks the teacher payroll adjustment file for the given month before allowing any changes. If adjustments exist, the day fields are protected and the delete option is unavailable.

**Business Impact:**
- Pass: No adjustments exist; editing and deletion are permitted.
- Fail: The screen fields are shown as read-only; Cmd 24 is not available.

**Related Stories:** US-003, US-004

---

### BR-004: Cannot Modify Dates Already in the Past

**Rule:** A processing date record cannot be changed or deleted if the computed dates have already passed.

**Detail:** The system computes the full date from the year-month and the entered day, then compares it against today. If the teacher payroll date or the royalty date has already passed, the corresponding field is protected.

**Business Impact:**
- Pass: Both dates are in the future; editing is permitted.
- Fail: The affected day field is shown as read-only.

**Related Stories:** US-003

---

### BR-005: Day Values Must Be Valid Calendar Dates

**Rule:** The teacher payroll day and royalty processing day must result in a valid calendar date when combined with the year and month.

**Detail:** The day is combined with the year-month to form a full date in YYYYMMDD format, which is then validated for calendar correctness.

**Business Impact:**
- Pass: The day is valid; the full date is computed and displayed.
- Fail: 'Payroll/Royalty Day input is invalid, try again !'

**Related Stories:** US-003

---

### BR-006: Year-Month Must Be a Valid Calendar Month

**Rule:** The year-month entered on Screen 1 must represent a valid calendar month.

**Detail:** The system constructs a date using the first day of the entered month and validates it.

**Business Impact:**
- Pass: The year-month is valid; the existing record (if any) is retrieved.
- Fail: 'Payroll/Royalty Yr/Mth is invalid, try again !'

**Related Stories:** US-002

---

### BR-007: Print Report for a Year or All Records

**Rule:** The print function can produce a report for a specific year or for all records.

**Detail:** Leaving the year blank on Screen 3 prints all records. Entering a specific 4-digit year limits the report to that year. The year itself is validated before submitting the report.

**Business Impact:**
- Pass: 'Teacher Payroll/Royalty Processing Dates Printing Completed!'
- Fail: Year is invalid; an error is shown and the user must correct it.

**Related Stories:** US-005

---

## 5. Validation Rules

| Screen | Field | Validation | Error |
|---|---|---|---|
| Screen 1 | Year-Month | Must not be zero | 'Payroll/Royalty Yr/Mth cannot be blanK !' |
| Screen 1 | Year-Month | Must be a valid calendar month | 'Payroll/Royalty Yr/Mth is invalid, try again !' |
| Screen 1 (Add) | Year-Month | Must not already exist | 'Payroll/Royalty Processing rec exist, <ADD> not allowed !' |
| Screen 1 (Add) | Year-Month | Must be a future month | 'Payroll/Royalty Date not allowed for Past Date !' |
| Screen 2 | Teacher Payroll Day | Must result in a valid date | 'Payroll/Royalty Day input is invalid, try again !' |
| Screen 2 | Royalty Day | Must result in a valid date | 'Payroll/Royalty Day input is invalid, try again !' |
| Screen 2 | Delete | No adjustment records for month | Day fields protected; Cmd 24 not shown |
| Screen 3 | Print Year | If entered, must be a valid year | Year range error from DAT506 |

---

## 6. Process Flow (Business View)

1. The user opens the Teacher Payroll/Royalty Dates screen and authenticates as a school user.
2. On Screen 1, the user enters or searches for a year-month.
3. The system retrieves the current processing dates for that month (if the record exists).
4. To add a new month record, the user presses Cmd 09 (Add). The system checks that the month is unique and in the future.
5. Screen 2 opens. The user enters the teacher payroll day and royalty day for the month.
6. The system validates the days and, if valid, saves the record (create or update).
7. To delete a record, the user presses Cmd 24. The system checks that no adjustment records exist and that the dates are still in the future.
8. The print function (Cmd 05 from Screen 1) opens Screen 3, where the user selects a year and submits a report.

---

## 7. Data Entities (Business View)

| Entity | Business Purpose |
|---|---|
| Payroll/Royalty Processing Dates | One record per month defining the teacher payroll and royalty processing days |
| Teacher Payroll Adjustment Records | Referenced to prevent changes to months already in payroll processing |
| School User Access | Verifies the user's authorisation to access this screen |
| Screen Header Control | Provides the school name in the screen header |

---

## 8. External Interfaces

| Program / File | Purpose |
|---|---|
| SGM580 (School User Authentication) | Authenticates the user |
| SGM585 (Payroll/Royalty Date Search) | Popup for searching existing month records |
| SGM502 (Payroll/Royalty Dates Print) | Produces the printed listing |
| Date Validation Utilities | Validate day entries and year-month values |

---

## 9. Error Handling

Error messages are displayed on row 20 of each screen in red format. The user must correct the offending value and press Accept again.

Confirmation messages (print completed, record deleted) are also displayed in the error field on a successful operation.

---

## 10. Known Gaps and Open Questions

- The error messages for 'Teacher Payroll Processing Day blank' (ERR,2) and 'Royalty Processing Day blank' (ERR,3) are defined but are not explicitly triggered in the visible RPG logic. Zero-value days are caught implicitly by the date validation step.
- The search popup (SGM585) source was not fully analysed for this document.

---

## 11. Modernisation Notes

- The year-month format (YYYYMM as a 6-digit number) is a non-standard date representation. A proper date type would improve clarity and reduce conversion code.
- The lock check via STCPRHL1 (teacher payroll adjustment logical file) creates a dependency that is not visible from the display file or the error messages. If STCPRHL1 is ever restructured, this module's protection logic may silently break.

---

## 12. Glossary

| Term | Definition |
|---|---|
| Year-Month | A 6-digit number in YYYYMM format identifying a specific calendar month |
| Teacher Payroll Day | The day of the month on which teacher payroll processing is executed |
| Royalty Processing Day | The day of the month on which teacher royalty calculations are run |
| Processing Date | The full calendar date computed from the year-month and the day |
| Teacher Adjustment Records | Records in the teacher payroll system that have already been processed for a given month |
