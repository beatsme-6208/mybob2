# Course Unit Fee Maintenance
## Business Rules Wiki

**Primary Program:** SGM528  
**Menu Description:** Course Unit Fee Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose and Scope

Course Unit Fee Maintenance allows authorised school staff to view, modify, and end the fee records for each course unit by store and class hour type. It governs what fee is charged for a course unit at each school location and time-of-day category, including GST-compliant rounding rules and integration with suspension management.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Maintain Course Unit Fee | SCRN1 | Fee record navigation and entry |
| SCRN2 | Maintain Course Unit Fee | SCRN2 | Fee record detail editing |
| SCRN3 | Maintain Course Unit Fee | SCRN3 | Print filter screen |

**Available Actions on SCRN1:**
- Cmd01: Return to menu
- Cmd02: Search for a course unit fee record
- Cmd03: Search for a course unit
- Cmd04: Search for a school or store
- Cmd05: Print course unit fee listing
- Cmd07: Accept (validate and open the fee detail screen)
- Cmd08: Search for suspended unit fee records
- Roll keys: Navigate through fee records

---

## 3. Access Control

| Item | Value |
|---|---|
| User Group Required | School user (SCH) |
| Minimum Access Level | 1 |
| Authentication | SGM580 school user authentication |

---

## 4. Business Rules

### BR-001: Access requires a valid school user profile

**Rule:** Only users with an active school user profile may access Course Unit Fee Maintenance.

**Business Impact:**
- Pass: Fee maintenance screens are displayed.
- Fail: Session terminates before any screen is shown.

**Related Stories:** US-001

---

### BR-002: Course unit must exist

**Rule:** The course unit code entered must correspond to an existing course unit in the system.

**Business Impact:**
- Pass: The course unit description is shown and the fee record is loaded.
- Fail: 'Course unit not found' is shown.

**Related Stories:** US-002

---

### BR-003: Store number must be a registered school or store

**Rule:** If a store number is provided, it must exist in the store master.

**Business Impact:**
- Pass: The store name is shown.
- Fail: 'Store/school not in master' is shown.

**Related Stories:** US-002

---

### BR-004: Class hours indicator is required and must be a valid code

**Rule:** The hours indicator (which identifies peak or off-peak class time) must be supplied and must be a recognised code from the class hours reference table. Entering '?' opens an interactive popup showing valid codes.

**Business Impact:**
- Pass: The hours type description is auto-populated.
- Fail: 'Hours indicator required' or 'Hours indicator code invalid' is shown.

**Related Stories:** US-002

---

### BR-005: Fee amounts must not produce odd-cent GST totals

**Rule:** When adding a new fee record or changing the fee amount, the total fee inclusive of GST must not result in a cent value of 1, 2, 3, 4, 6, 7, 8, or 9. Only amounts that round cleanly to 0 or 5 cents are accepted.

**Detail:** This rule was introduced to ensure all fee amounts comply with rounding requirements in the market. It applies to both new records and changes to existing fee amounts.

**Business Impact:**
- Pass: Accepted.
- Fail: An error message is shown explaining that the fee produces an invalid GST total and the amount must be adjusted.

**Related Stories:** US-003

---

### BR-006: Active classes prevent ending a fee

**Rule:** A fee record cannot be given an end date if there are active normal-type classes or active student enrolments for that course unit and store. The user must first deactivate all classes and enrolments before ending the fee.

**Detail:** This rule was removed and re-added multiple times between 2015 and 2023 to accommodate year-end data-entry periods. It was most recently restored in February 2023.

**Business Impact:**
- Pass: End date is accepted.
- Fail: 'Active class exists - cannot end fee' is shown.

**Related Stories:** US-004

---

### BR-007: Ending a fee triggers suspended unit management

**Rule:** When an end date is applied to a fee, the system checks whether the course unit has any suspended fee records. If suspended records exist, the Suspended Course Unit Maintenance screen is automatically invoked to allow the user to handle termination.

**Business Impact:**
- Pass: Suspended unit maintenance is offered if applicable.
- Fail: N/A.

**Related Stories:** US-004

---

### BR-008: Fee dates use YYYYMM format

**Rule:** Fee effective dates and end dates are stored and entered in year-month format (YYYYMM), not full dates. This format was adopted in October 2010 to simplify fee period management.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Invalid date format' is shown.

**Related Stories:** US-003

---

### BR-009: Adding new fee records is not supported from this screen

**Rule:** As of April 2021, the add and copy command keys were removed. New fee records cannot be created from this screen. Changes to existing records are still supported.

**Business Impact:**
- Pass: N/A (feature removed).
- Fail: N/A.

**Related Stories:** US-002

---

## 5. Process Flow

1. The user logs in through the school administration menu. School user authentication is verified.
2. The user is shown SCRN1 and enters the course unit code, store number, and hours indicator to identify the fee record.
3. Using Cmd07, the user is taken to the fee detail screen (SCRN2) where the current fee is shown.
4. The user can change the fee amount or apply an end date.
5. On Cmd07 Accept in SCRN2, the fee amount is validated for GST rounding compliance and the active class check is applied if an end date is being set.
6. If valid, the fee record is updated. If a suspended unit exists, the suspended unit maintenance screen is offered.

---

## 6. Validation Summary

| Screen | Field | Condition | Error Shown |
|---|---|---|---|
| SCRN1 | Course unit | Blank or not found | Required / not found |
| SCRN1 | Store number | Not in store master | Store not found |
| SCRN1 | Hours indicator | Blank or invalid code | Required / invalid |
| SCRN2 | Fee amount | Odd-cent GST total | Adjust amount |
| SCRN2 | End date | Active classes exist | Cannot end - active class |
| SCRN3 | Print unit | Not found | Unit not found |
| SCRN3 | Print store | Not found | Store not found |
| SCRN3 | Active flag | Not Y/N/blank | Invalid flag |

---

## 7. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Course Unit Fee | Fee record per unit per store per hour type per effective date | Unit number, store, hour type, effective date, fee amount, end date |
| Course Unit | Parent course unit | Unit number, short name, description |
| Store | School or store location | Store number, store name |
| Class Hours Type | Peak or off-peak indicator | Code, description |
| System Options | System configuration | GST rate option key |

---

## 8. Integration Points

| System | Interaction |
|---|---|
| Course Unit search | SGM551 provides course unit lookup |
| Store search | SGM526 provides school/store lookup |
| Fee record search | SGM531 provides fee record lookup |
| Suspended unit management | SGM681/SGM680 are called when a fee is ended |
| Fee listing report | SGM552 prints the fee listing in batch |
| GST calculation | GETGST retrieves the current GST rate at startup |

---

## 9. Modernisation Notes

- The active-class-exists check was toggled on and off six times between 2015 and 2023. This indicates a recurring operational need that should be formalised as a configurable option or a date-ranged bypass mechanism rather than source code amendments.
- The Cmd09 Add function was permanently removed in 2021. If new fee record creation is required, a separate program path must be implemented.
- The YYYYMM date format for fee periods is non-standard and may require translation in any modern API or reporting layer.
