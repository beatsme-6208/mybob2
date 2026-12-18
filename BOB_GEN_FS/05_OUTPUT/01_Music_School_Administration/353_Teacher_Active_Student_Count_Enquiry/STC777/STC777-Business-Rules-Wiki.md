# Teacher Active Student Count Enquiry

> **Module:** Teacher Active Student Count Enquiry (STC777)
> **Menu:** School Administration, S No 353
> **Business Area:** Teacher Administration -- Student Count Analytics
> **Document Version:** v2 (Business View)
> **Generated:** December 2026

---

## 1. System Overview

**Purpose:**
This module allows authorised school administration users to view the number of active students taught by a specific teacher over a range of months. The enquiry breaks down the student count by peak hours, non-peak hours, and Saturday/Sunday hours for each month in the selected range. A total active student count and monthly average are also displayed.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC777CL | CL Controller | Authorisation check (SGM580), then calls STC777 |
| STC777 | RPG | Main enquiry logic; loads monthly student count subfile |
| STC777FM | Display File | Green-screen interface: search panel (SCRN1) and results list (SCRN2) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 353 | STC777CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View teacher monthly active student counts | P0 | BR-001, BR-002 |
| US-002 | Set a date range for the enquiry | P1 | BR-003, BR-004, BR-005 |
| US-003 | Drill down to student detail for a month | P1 | BR-006 |
| US-004 | Search for a teacher by number | P1 | BR-001 |

---

## 4. Business Rules

### BR-001: Teacher number is required

**Rule:** A valid teacher number must be entered before the student count list can be loaded.

**Business Impact:**
- Pass: Teacher name is shown; count list is loaded.
- Fail: "Please enter valid teacher number." is shown.

**Related Stories:** US-001, US-004

---

### BR-002: Teacher must exist in the teacher master

**Rule:** The teacher number entered must correspond to an active record in the teacher master file.

**Business Impact:**
- Pass: Teacher name is retrieved and shown.
- Fail: Error message shown; list not loaded.

**Related Stories:** US-001

---

### BR-003: Month From is required and must be a valid calendar month

**Rule:** The start month (Month From) must be entered in YYYYMM format and must represent a real calendar month.

**Business Impact:**
- Pass: Enquiry range starts from the specified month.
- Fail: "Please enter valid month from." or "Year/Month must be in YYYYMM format." is shown.

**Related Stories:** US-002

---

### BR-004: Month To is required, must be valid, and cannot exceed the current system month

**Rule:** The end month (Month To) must be entered in YYYYMM format and cannot be later than the current system month.

**Business Impact:**
- Pass: Enquiry range ends at the specified month.
- Fail: "Please enter valid month to." or "Month to cannot be later than system month." is shown.

**Related Stories:** US-002

---

### BR-005: Month To must be greater than or equal to Month From

**Rule:** The end month cannot be earlier than the start month.

**Business Impact:**
- Pass: Date range is valid; student count list is loaded.
- Fail: "Month to must be later than or equal to month from." is shown.

**Related Stories:** US-002

---

### BR-006: 'X' selection drills down to the student detail for a month

**Rule:** Entering 'X' against a monthly row calls STC778 to show the individual student records for that teacher in that month.

**Business Impact:**
- Pass: Student detail screen is displayed.
- Fail: No action if the selection field is any other value.

**Related Stories:** US-003

---

## 5. Process Flow

1. The user opens the Teacher Active Student Count Enquiry screen (green-screen title: 'Teacher Active Student Count Enquiry').
2. The system defaults the month range: Month To = current system month; Month From = 5 months before the current month.
3. The user enters or confirms the teacher number and date range.
4. All inputs are validated. Any validation failure shows an error message and re-displays the screen.
5. When inputs are valid, the system loads a subfile of monthly rows, each showing peak, non-peak, and Saturday/Sunday student counts, plus a monthly total.
6. The total active student count across all months and the monthly average are shown in the header.
7. The user enters 'X' against a row to drill down to STC778 (student detail for that month).
8. The user presses Cmd 01 to return to the menu.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| V-001 | Teacher Number | "Please enter valid teacher number." |
| V-002 | Month From (blank/zero) | "Please enter valid month from." |
| V-003 | Month To (blank/zero) | "Please enter valid month to." |
| V-004 | Month To > current system month | "Month to cannot be later than system month." |
| V-005 | Month From or Month To not in YYYYMM format | "Year/Month must be in YYYYMM format." |
| V-006 | Month To earlier than Month From | "Month to must be later than or equal to month from." |

---

## 7. Security and Authorisation

| Action | Required Access | Notes |
|---|---|---|
| Access module | School domain (SCH), minimum level 1 | Enforced by SGM580 in STC777CL |
| View student counts | Same | Read-only enquiry |
| Drill-down to student detail | Same session | Calls STC778 |

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Teacher Number | Unique numeric identifier for the teacher | Must exist in teacher master |
| Teacher Name | Full name of the teacher | Retrieved via SST508 |
| Month From | Start of the enquiry range in YYYYMM format | Required; must be valid calendar month |
| Month To | End of the enquiry range in YYYYMM format | Required; must be <= current system month |
| Year/Month | A specific month displayed in the results list | Display only |
| Peak Count | Number of active students during peak hours for the month | Summed from enrolment file |
| Non-Peak Count | Number of active students during non-peak hours | Summed from enrolment file |
| Saturday/Sunday Count | Number of active students during Sat/Sun hours | Summed from enrolment file |
| Total Active Students | Sum of Peak + Non-Peak + Sat/Sun counts for the month | Computed |
| Grand Total | Sum of all monthly totals across the range | Computed |
| Average Count | Grand Total divided by number of months in range | Computed |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid teacher number. | Teacher number not found in teacher master |
| Please enter valid month from. | Month From is zero/blank |
| Please enter valid month to. | Month To is zero/blank |
| Month to must be later than or equal to month from. | Month To < Month From |
| Year/Month must be in YYYYMM format. | Month value does not represent a valid calendar month |
| Month to cannot be later than system month. | Month To is in the future |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher number search popup | Available (SCSRC) |
| STC778 | Monthly student detail drill-down (called with 'X') | Available (SCSRC) |
| SST508 | Retrieves formatted teacher name | Available (SCSRC) |
| SGM525 | Validates date format (DMY) | Available (SCSRC) |
| DAT506 | Validates date range | Available (CTLSRC) |
| DATE10 | Returns current system date with century | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| Teacher Enrolment file | Contains monthly student count records per teacher | Confirmed from source (STCENR) |
| Teacher Master file | Teacher profile records | Confirmed from source (STCMST) |
| Menu Control file | System date and centre code | Confirmed from source (MENUCTL) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Maximum range limit | The source caps the month difference at 88 months (approximately 7 years). Ranges longer than 88 months are silently adjusted. | US-002 |
| Read-only module | No data is written or deleted. Data integrity risk is low. | All |

---

## 12. Considerations for Modernisation

1. The 88-month cap should be made configurable and communicated to users when exceeded.
2. The month range selector could be replaced with a calendar date picker in a modern web interface.
3. The STC778 drill-down could be implemented as a navigation link in a web-based enquiry.
4. Peak/non-peak/Sat-Sun breakdowns could be presented as a bar chart in a dashboard view.

---

*End of STC777-Business-Rules-Wiki.md*
