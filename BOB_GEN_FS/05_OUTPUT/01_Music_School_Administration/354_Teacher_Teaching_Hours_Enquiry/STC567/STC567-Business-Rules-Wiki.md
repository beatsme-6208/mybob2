# Teacher Teaching Hours Enquiry

> **Module:** Teacher Teaching Hours Enquiry (STC567) | **S No:** 354 | **v2 Business View** | **December 2026**

---

## 1. System Overview

**Purpose:** Allows authorised school administration users to view the monthly teaching hours for a specific teacher, broken down by peak, non-peak, and Saturday/Sunday hours for each month in a selected range. Summary totals and an average are shown. A drill-down ('X') option opens STC568 for detailed teaching hour records for a selected month.

**Programs:**

| Program | Type | Purpose |
|---|---|---|
| STC567CL | CL Controller | Authorisation check (SGM580 / SCH / level 1), then calls STC567 |
| STC567 | RPG | Main enquiry; loads monthly hour breakdown subfile |
| STC567FM | Display File | Green-screen interface: search panel (SCRN1) + results list (SCRN2) |

---

## 2. How to Access

| Menu | Option | Called Program |
|---|---|---|
| School Administration | S No 354 | STC567CL |

---

## 3. User Stories

| Story | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | View teacher monthly teaching hours | P0 | BR-001, BR-002 |
| US-002 | Set a date range for the enquiry | P1 | BR-003, BR-004, BR-005 |
| US-003 | Drill down to detail for a specific month | P1 | BR-006 |
| US-004 | Search for a teacher by number | P1 | BR-001 |

---

## 4. Business Rules

### BR-001: Teacher number required; must exist in teacher master

**Rule:** A valid teacher number must be entered before the teaching hours list is loaded.

**Business Impact:**
- Pass: Teacher name shown; list loaded.
- Fail: "Please enter valid teacher number." shown.

---

### BR-002: Month From is required and must be a valid calendar month in YYYYMM format

**Business Impact:**
- Pass: Enquiry starts from the specified month.
- Fail: "Please enter valid month from." or "Year/Month must be in YYYYMM format."

---

### BR-003: Month To is required, valid, and cannot exceed the current month

**Business Impact:**
- Pass: Enquiry ends at the specified month.
- Fail: "Please enter valid month to." or "Month to cannot be later than system month."

---

### BR-004: Month To must be >= Month From

**Business Impact:**
- Pass: Date range is valid; list is loaded.
- Fail: "Month to must be later than or equal to month from."

---

### BR-005: 'X' selection drills down to STC568 for monthly teaching detail

**Business Impact:**
- Pass: Teaching detail for the selected month is displayed.

---

### BR-006: Licensee-hours are shown with a '*' remark in the results list

**Rule:** If the monthly record includes licensee hours (from the LA/Non-Peak Hour file), a '*' remark is shown on that row to indicate the values include licensee teaching activity.

**Business Impact:**
- Pass: Row marked with '*'; user is aware the figures include licensee hours.

---

## 5. Process Flow

1. User opens the screen (green-screen title: 'Teacher Teaching Hours Enquiry').
2. System defaults month range to current month - 5 through current month.
3. User enters teacher number and date range; validates all inputs.
4. System loads monthly rows from the Teacher Hours file, summing peak, non-peak, and Sat/Sun hours per month.
5. User can enter 'X' to drill down to STC568 for a specific month.
6. Licensee-hour subroutine (LAHR) provides LA peak and non-peak hours shown in header.
7. User presses Cmd 01 to return.

---

## 6. Validation Rules

| Rule | Field | Error |
|---|---|---|
| V-001 | Teacher Number | "Please enter valid teacher number." |
| V-002 | Month From zero | "Please enter valid month from." |
| V-003 | Month To zero | "Please enter valid month to." |
| V-004 | Month To > current | "Month to cannot be later than system month." |
| V-005 | Month format invalid | "Year/Month must be in YYYYMM format." |
| V-006 | Month To < Month From | "Month to must be later than or equal to month from." |

---

## 7. Security and Authorisation

| Action | Required Access |
|---|---|
| Access module | School domain (SCH), minimum level 1 (SGM580) |

---

## 8. Data Entities

| Field | Description |
|---|---|
| Teacher Number | Unique teacher identifier |
| Teacher Name | Retrieved from teacher master |
| Year/Month | Month in YYYY/MM format |
| Peak Teaching Hours | Hours during peak time for the month |
| Non-Peak Teaching Hours | Hours during non-peak time |
| Saturday/Sunday Hours | Hours during Sat/Sun |
| Total Teaching Hours | Sum of peak + non-peak + Sat/Sun |
| LA Peak Hours | Licensee-associated peak hours (shown in header) |
| LA Non-Peak Hours | Licensee-associated non-peak hours (shown in header) |
| Remark | '*' if the month includes licensee hours |
| Total Hours | Cumulative total across all months |
| Average Hours | Total hours divided by number of months |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| Please enter valid teacher number. | Teacher not found in teacher master |
| Please enter valid month from. | Month From is zero/blank |
| Please enter valid month to. | Month To is zero/blank |
| Year/Month must be in YYYYMM format. | Month format invalid |
| Month to cannot be later than system month. | Month To is in the future |
| Month to must be later than or equal to month from. | Month To < Month From |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| STC501 | Teacher search popup | Available (SCSRC) |
| STC568 | Teaching hour detail drill-down (Cmd X) | Available (SCSRC) |
| SST508 | Teacher name retrieval | Available (SCSRC) |
| SGM525 | Date format validation | Available (SCSRC) |
| DAT506 | Date range validation | Available (CTLSRC) |
| DATE10 | System date | Available (CTLSRC) |
| DAT507 | Date format conversion | Available (CTLSRC) |
| Teacher Hours file | Monthly teaching hour records | Confirmed (STCHRS) |
| Teacher Leave Application file | Licensee leave hour lookup | Confirmed (STCLAP) |
| Licensee Hours file | Licensee teaching hour records | Confirmed (SFLTHR L1) |
| Teacher Master | Teacher profile | Confirmed (STCMST) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know |
|---|---|
| Licensee hours remark | The '*' remark indicates LA hours are included but does not quantify them separately in the subfile rows. |
| Read-only module | No data is written or deleted. |

---

## 12. Considerations for Modernisation

1. The 88-month cap on the range (same as STC777) should be configurable.
2. Present peak/non-peak/Sat-Sun hours as a stacked bar chart.
3. The LA hours in the header could be integrated into the monthly breakdown.

---

*End of STC567-Business-Rules-Wiki.md*
