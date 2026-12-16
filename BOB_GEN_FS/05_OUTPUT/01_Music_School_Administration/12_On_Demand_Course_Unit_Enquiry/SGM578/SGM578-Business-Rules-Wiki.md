# On Demand Course Unit Enquiry
## Business Rules Wiki

**Document Version:** 1.0
**Prepared By:** Bob (IBM i Developer AI)
**Date:** December 2026
**Module:** SGM578 -- On Demand Course Unit Enquiry
**Document Standard:** Business View v2

---

## Table of Contents

1. Overview
2. User Access and Security
3. Screen Navigation
4. Course Unit Browse Rules
5. Search and Filter Rules
6. Display Rules
7. Data Entities Used
8. Business Validation Rules
9. Error Handling
10. External Interfaces
11. Known Business Constraints
12. Modernisation Notes

---

## 1. Overview

The On Demand Course Unit Enquiry screen allows school staff to browse the full catalogue of On Demand course units configured in the system. The screen displays each course unit's short name, full description, the number of months the unit is valid, the number of lessons included, and the duration of each lesson in hours.

This screen is strictly a view-only enquiry. No data can be added, changed, or deleted from this screen.

**Screen title:** On Demand Course Unit Enquiry
**Green-screen title:** 'On Demand Course Unit Enquiry' (DDS record format: SCRN1)
**Navigation:** Accessible via the Music School Administration menu.

---

## 2. User Access and Security

### BR-001: School User Authentication Required

**Rule:** Only users registered as school users with an access level of 1 or higher may open the On Demand Course Unit Enquiry screen.

**Detail:** The system verifies the user against the school user master before displaying the screen. This check runs automatically when the menu option is selected.

**Business Impact:**
- Pass: The enquiry screen opens and the user can browse On Demand course units.
- Fail: The screen does not open and the user is returned to the previous menu. No error message is shown on the enquiry screen itself.

**Related Stories:** US-001

---

### BR-002: Read-Only Access Enforced

**Rule:** No user -- regardless of access level -- can create, modify, or delete any record from the On Demand Course Unit Enquiry screen.

**Detail:** The screen is designed exclusively for browsing. The command bar offers only Return and Search. There are no Add, Change, or Delete commands.

**Business Impact:**
- Pass: User views the information.
- Fail: N/A -- there is no way to trigger a write from this screen.

**Related Stories:** US-001

---

## 3. Screen Navigation

### BR-003: Cmd01 Returns to Previous Menu

**Rule:** Pressing Cmd01 at any time closes the On Demand Course Unit Enquiry screen and returns the user to the calling menu.

**Business Impact:**
- Pass: User is returned to the previous menu without any change to data.
- Fail: N/A.

**Related Stories:** US-002

---

### BR-004: Roll Keys Page Through the List

**Rule:** The Roll Up and Roll Down keys scroll through the list of On Demand course units one page at a time (15 rows per page).

**Detail:** The list is ordered alphabetically by course unit short name. Rolling forward moves to the next 15 course units; rolling backward moves to the previous 15. Roll Up is disabled when the last On Demand course unit has been reached.

**Business Impact:**
- Pass: Next or previous page of On Demand course units is displayed.
- Fail: N/A.

**Related Stories:** US-003

---

### BR-005: Cmd03 Opens Course Unit Search Popup

**Rule:** Pressing Cmd03 opens an interactive search popup that allows the user to search for a specific course unit by name or number.

**Detail:** When a course unit is selected from the popup, the enquiry screen repositions to show that course unit at the top of the list.

**Business Impact:**
- Pass: Enquiry screen repositions to the selected course unit.
- Fail: If the user exits the search popup without selecting a record, the enquiry screen remains unchanged.

**Related Stories:** US-004

---

## 4. Course Unit Browse Rules

### BR-006: Only On Demand Course Units Are Shown

**Rule:** The enquiry screen shows only course units that have been configured as On Demand course units. Standard (non-On Demand) course units are not shown.

**Detail:** A course unit appears in this enquiry only if it has a matching entry in the On Demand course unit configuration table that records its valid period, number of lessons, and lesson duration.

**Business Impact:**
- Pass: The list accurately reflects all configured On Demand course units.
- Fail: N/A -- course units not configured as On Demand are silently excluded.

**Related Stories:** US-003

---

### BR-007: Course Units Displayed in Alphabetical Short Name Order

**Rule:** Course units are listed in ascending alphabetical order of their short name code.

**Business Impact:**
- Pass: User can easily locate a course unit by scanning down the alphabetical list.
- Fail: N/A.

**Related Stories:** US-003

---

### BR-008: Positional Entry Navigates to Nearest Match

**Rule:** A user may type a course unit short name in the 'Course Unit Code' field and press Enter. The list immediately repositions to the nearest alphabetical match, even if the exact name is not found.

**Detail:** If the entered code matches a known course unit exactly, the screen header also shows the unit's description and number. If the code is not an exact match, the header fields are blank but the list still repositions to the nearest alphabetical position.

**Business Impact:**
- Pass: Enquiry repositions to the entered or nearest course unit.
- Fail: If the entered code is beyond all existing course units, the list may show empty (no On Demand units from that position onwards).

**Related Stories:** US-004

---

### BR-009: Blank Course Unit Code Shows All Records

**Rule:** If the 'Course Unit Code' field is left blank, the enquiry shows all On Demand course units from the beginning of the alphabetical list.

**Detail:** This behaviour was introduced on 13 September 2011 (previous versions required a non-blank entry). An empty entry is now valid and treated as 'start from the beginning.'

**Business Impact:**
- Pass: All On Demand course units are displayed from the first record.
- Fail: N/A.

**Related Stories:** US-003

---

## 5. Search and Filter Rules

### BR-010: Course Unit Search Popup Accepts Short Name

**Rule:** When the course unit search popup (accessible via Cmd03) is opened, the current 'Course Unit Code' field value is passed as the initial search term.

**Detail:** The popup allows the user to search by short name or browse all course units interactively. On selection, the short name and unit number are returned to the enquiry screen.

**Business Impact:**
- Pass: Enquiry repositions to the selected course unit with header fields populated.
- Fail: If the user cancels the popup, no change is made to the enquiry screen.

**Related Stories:** US-004

---

## 6. Display Rules

### BR-011: Valid Period Shown in Months

**Rule:** The valid period for each On Demand course unit is displayed in months (for example: '6 mths').

**Business Impact:**
- Pass: User can immediately see how long the course unit remains valid after enrolment.
- Fail: N/A.

**Related Stories:** US-003

---

### BR-012: Lesson Duration Shown in Decimal Hours

**Rule:** The duration of each lesson is displayed in decimal hours to two decimal places (for example: '1.50 hrs').

**Business Impact:**
- Pass: User can immediately see the expected time commitment per lesson.
- Fail: N/A.

**Related Stories:** US-003

---

### BR-013: School Name and Date Shown in Header

**Rule:** The screen header always shows the school name (from the system configuration) and the current system date in DD/MM/YYYY format.

**Business Impact:**
- Pass: User is always aware of which school they are logged in to.
- Fail: N/A -- this is populated automatically at screen load.

**Related Stories:** US-002

---

## 7. Data Entities Used

| Entity | Description | Access Type |
|---|---|---|
| Course Unit Master | Holds course unit short name, description, and unit number for all course units | Read |
| On Demand Course Unit Table | Holds the valid period (months), number of lessons, and lesson duration for On Demand course units | Read |
| System Configuration | Provides school name and screen identifier for the screen header | Read |

The enquiry joins the Course Unit Master with the On Demand Course Unit Table to build each row of the display. Only course units present in both tables are shown.

---

## 8. Business Validation Rules

| # | Input | Rule | Outcome |
|---|---|---|---|
| V-001 | Course Unit Code (blank) | Allowed -- shows all On Demand units from start | List displayed from first record |
| V-002 | Course Unit Code (entered) | Repositions to nearest alphabetical match | List repositioned; header shows match details if exact |
| V-003 | Roll Up at end of list | Roll Up disabled when at end of On Demand unit list | Key has no effect |

---

## 9. Error Handling

SGM578 is a read-only enquiry. The screen contains an error message field (row 22) and an error message table in the program for future use, but no error conditions are currently triggered by any user action. The error display area is reserved for potential future validation.

---

## 10. External Interfaces

| Program | Called When | Purpose |
|---|---|---|
| School User Authentication | At screen entry (before screen is shown) | Verifies user is an authorised school user |
| Course Unit Search Popup | Cmd03 | Interactive search to locate a course unit by name |
| System Date Utility (century) | At screen initialisation | Retrieves current system date including century digits |
| Date Format Conversion | At screen initialisation | Converts the system date from DMY to YMD format for internal use |

---

## 11. Known Business Constraints

| # | Constraint | Detail |
|---|---|---|
| C-001 | No export / download | There is no facility to export the On Demand course unit list to a file or spreadsheet. |
| C-002 | No printing from this screen | The screen does not have a print command. If a printed listing is required, a separate batch print program would need to be run. |
| C-003 | Standard course units not visible | Course units configured as standard (non-On Demand) are entirely excluded from this enquiry. A separate course unit enquiry would be needed to view those. |
| C-004 | No detail drill-down | The screen shows summary information only (valid period, number of lessons, duration). There is no drill-down to see individual lesson schedules or class assignments from this screen. |

---

## 12. Modernisation Notes

| # | Observation | Recommendation |
|---|---|---|
| M-001 | Program is a small, read-only enquiry (~158 lines OPM RPG). | Low-risk candidate for conversion to ILE free-format. The logic is simple and there are no writes to test for regression. |
| M-002 | The date retrieval uses two separate utility calls (DAT508 for retrieval, DAT507 for conversion). | In a modernised ILE version, these could be replaced with a single embedded SQL expression (e.g. CURRENT_DATE formatted as required) or a single consolidated date utility. |
| M-003 | The enquiry does not support column sorting or free-text search. | A modernised web or REST version could expose SGMCUE as a searchable API endpoint, allowing filtering by unit name, valid period, or lesson count. |
| M-004 | No pagination metadata is returned to the user (e.g. 'Page 1 of 3'). | A modernised UI version could add page position indicators. |

---

*End of On Demand Course Unit Enquiry Business Rules Wiki*
*Generated: December 2026*
