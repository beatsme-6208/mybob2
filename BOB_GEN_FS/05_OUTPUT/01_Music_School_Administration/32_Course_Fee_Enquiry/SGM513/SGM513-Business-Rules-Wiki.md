# Business Rules Wiki: Course Fee Enquiry

**Module:** SGM513 - Course Fee Enquiry
**Menu Description:** Course Fee Enquiry
**Business Domain:** Music School Administration - Course Fees
**Document Standard:** Business View v2
**Last Updated:** December 2026 (Session 28)

---

## 1. System Overview

| Program | Type | Purpose |
|---|---|---|
| SGM513CL | CLP Controller | Authenticates school user via SGM580, calls SGM513 |
| SGM513 | RPG (OPM) | Course Unit Fee search, fee calculation, and optional detail drill-down |
| SGM513FM | DDS Display File | Screen definitions (SCRN1 control, SCRN2 subfile rows, SCRN3 command bar) |

This programme provides a scrollable fee enquiry screen showing current course unit fees by school. For each fee record, it calculates the monthly fee including GST and multiplies by the number of fee-term months to show the total period fee. Users may browse the list, search by unit code, or press X to drill into the full fee detail via SGM656. The screen is an enquiry; it does not allow editing.

---

## 2. How to Access

This programme is accessed from the School Course Administration menu as option 32 (Course Fee Enquiry), via SGM513CL which requires a valid school user authentication.

| Menu | Option | Called Program |
|---|---|---|
| School Course Administration | 32 | SGM513CL |

---

## 3. User Stories Summary

| Story ID | Title | Priority | Business Rules |
|---|---|---|---|
| US-001 | Authenticate and Open the Course Fee Enquiry | P0 | BR-001 |
| US-002 | Search by Course Unit Code | P1 | BR-002, BR-003 |
| US-003 | View Current Fees Only - Expired Fees Hidden | P0 | BR-004 |
| US-004 | Understand Fee Calculation Including GST | P1 | BR-005, BR-006 |
| US-005 | View Special Billing Override Fee Term | P1 | BR-007 |
| US-006 | Drill Into Fee Detail | P1 | BR-008 |
| US-007 | Search for a Course Unit via Lookup | P1 | BR-009 |
| US-008 | Page Through Results | P1 | BR-010 |
| US-009 | Exit | P0 | BR-011 |

---

## 4. Business Rules

### BR-001: School User Authentication Required

**Rule:** Access to this programme requires a valid school user. SGM513CL calls the authentication programme (SGM580) with user group SCH and minimum access level 1. If authentication fails, the programme exits immediately without displaying any screen.

**Business impact:** Only authorised school users can view course fee information.

---

### BR-002: Search Positioning by Course Unit Code

**Rule:** The user may type a Course Unit Short Name (Course Unit Code) in the "Start at Course Unit" field. The results list repositions to begin at the first fee record for a unit code equal to or after the entered value.

**Rule:** If the calling programme supplies a starting Course Unit Code, it is pre-filled in the search field.

---

### BR-003: Course Unit Description Auto-Populated

**Rule:** When a Course Unit Code is entered or pre-filled, the matching Course Unit Description and Unit Number are retrieved and shown in the header area of the search screen.

---

### BR-004: Expired Fee Records are Hidden

**Rule:** Fee records that have an end date earlier than today's date are automatically skipped during page loading. Only current and open-ended fee records are displayed.

**Rule:** An open-ended fee record (no end date set) is treated as always current and is always shown.

**Business impact:** Users viewing this screen always see the currently applicable fee schedule. Historical or superseded fee records are invisible.

---

### BR-005: Fee Calculation - Base Fee Components

**Rule:** The fee for each record is calculated by summing four fee components:
- Tuition fee
- Facility fee
- Miscellaneous fee
- Assessment fee

The sum of these four components is the base monthly fee before GST.

---

### BR-006: GST is Applied to the Base Monthly Fee

**Rule:** The current GST rate is retrieved at programme startup using the GST rate service (GETGST), based on the system date and the GST qualification code from the system options file.

**Rule:** GST is calculated as: Base Monthly Fee x (GST Rate / 100). The monthly fee inclusive of GST is then multiplied by the number of fee-term months to produce the Total Period Fee displayed in the results list.

**Business impact:** The Total Period Fee shown is what a student would pay for the full fee term, inclusive of applicable taxes.

---

### BR-007: Special Billing Overrides the Fee Term Month Count

**Rule:** If a special billing arrangement exists for a course unit (defined in the Special Billing file), the number of fee-term months used in the Total Period Fee calculation is taken from the Special Billing fee term record, not the standard fee term for the course.

**Rule:** This special billing check was added in June 2025. Prior to this date, all fee term months were sourced from the standard fee term table.

**Business impact:** Course units with special billing arrangements show a different total period fee than the standard fee term would produce. Enquiry users should be aware that the displayed total may not match the standard fee term for that course.

---

### BR-008: X Selection Drills into Fee Detail via SGM656

**Rule:** The user may type X in the selection field for any displayed fee row. This calls SGM656 (fee detail programme) passing the Unit Number, School Number, Hours Indicator, and Fee Start Date. After SGM656 returns, the list is refreshed.

**Rule:** Only X is a valid selection character. Any other character entered in the selection field is flagged as an error; the row is highlighted and the user is prompted to use X only.

---

### BR-009: Cmd 03 Opens Course Unit Search

**Rule:** Pressing Cmd 03 calls SGM551 (Course Unit Enquiry) in selection mode. The user may choose a unit from that screen, which then pre-fills the search field on return and reloads the fee list for the selected unit.

---

### BR-010: Paging

**Rule:** The list displays up to 15 rows per page. The Roll Up key loads the next page of current fee records.

**Rule:** When no further records exist, Roll Up has no effect.

---

### BR-011: Exit

**Rule:** Pressing Cmd 01 (Return) exits the enquiry. No data is changed.

---

## 5. Process Flow

1. SGM513CL calls SGM580 for school user authentication. If authentication fails, exit immediately.
2. SGM513 starts; the current date is retrieved and converted to internal format.
3. The GST rate is retrieved from the system options and GST rate service.
4. If a starting Course Unit Code was provided, the matching unit description is loaded for display.
5. The list is loaded: for each Course Unit in short-name order, all non-expired fee records are read. For each fee record, the base fee components are summed, GST is applied, and the total period fee is calculated using the fee term month count (or the special billing override if applicable). The school short name is looked up per row.
6. The screen is displayed with the fee list.
7. The user may enter a new Course Unit Code to reposition, press Roll Up to page, press Cmd 03 to search for a unit, or type X to drill into a fee record.
8. Cmd 01 exits.

---

## 6. Validation Rules

| Rule | Field or Condition | What Happens if it Fails |
|---|---|---|
| Selection character | Only X is valid in the selection field | Error indicator set; row is highlighted; user prompted "Please select by X only!" |
| Fee end date | End date earlier than today | Fee record is skipped - never displayed |

---

## 7. Security and Authorization

| Action | Required Access | Notes |
|---|---|---|
| Open the programme | School user, minimum access level 1 | SGM580 called with USRGRP=SCH, MINLVL=1, PRGNM='SGM513' |
| Drill into fee detail | Same session - no additional check | SGM656 called directly on X selection |

---

## 8. Data Entities

| Field | Description | Rule |
|---|---|---|
| Course Unit Code | 8-character short name of the course unit | Search/positioning key; pre-filled if passed by caller |
| Course Unit Description | Full name of the course unit | Auto-populated from Course Unit Master |
| Unit Number | Numeric unit identifier | Used internally for file keying |
| School Number | Numeric school identifier | Displayed; used to look up school short name |
| School Short Name | Abbreviated school name | Retrieved from School Master per row |
| Hours Indicator | Peak/off-peak class hours type | Displayed per row |
| Tuition Fee | Tuition component of the monthly fee | One of four summed components |
| Facility Fee | Facility component of the monthly fee | One of four summed components |
| Miscellaneous Fee | Miscellaneous component | One of four summed components |
| Assessment Fee | Assessment component | One of four summed components |
| Base Monthly Fee | Sum of all four fee components | Calculated at runtime |
| GST Amount | Tax applied to base monthly fee | Calculated using current GST rate |
| Monthly Fee with GST | Base monthly fee plus GST | Displayed in results |
| Fee Term Months | Number of months in the fee term | From fee term table, or overridden by special billing |
| Total Period Fee | Monthly fee with GST multiplied by fee term months | Displayed in results; the student's total charge per period |
| Fee Start Date | Effective start date of this fee record (YYYYMM format) | Displayed in DD/MM/YYYY format |
| Fee End Date | Expiry date of this fee record | Records with end date before today are hidden |

---

## 9. Error Messages

| Message | When Shown |
|---|---|
| "Please select by 'X' only !" | A selection character other than X was entered in the selection field |

---

## 10. External Interfaces

| Program or File | Purpose | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (BIBASSRC) |
| SGMCUF | Course Unit Fee file (source of all fee rows) | Available (BIBASSRC/SCSRC) |
| SGMCCUL1 | Course Unit logical file keyed by Short Name | Available (BIBASSRC/SCSRC) |
| SGMCCT | Course Master (get course code per unit) | Available (BIBASSRC/SCSRC) |
| SGMFTM | Fee Term Master (get months per fee term) | Available (BIBASSRC/SCSRC) |
| SGMCCY | Special Billing file (override fee term) | Available (BIBASSRC/SCSRC) - added June 2025 |
| TBLSTR | School/Store Master (get school short name) | Available (BIBASSRC/SCSRC) |
| INVDAT | Invoice Date file (get current billing date) | Available |
| OPTIONS | System Options file (get GST qualification code) | Available |
| MENUCTL | System control record (company name) | Available |
| GETGST | GST rate retrieval utility | Available (BIBASSRC/MMSRC) |
| DAT507 | Date format conversion utility | Available (BIBASSRC/CTLSRC) |
| DAT508 | Date retrieval utility | Available (BIBASSRC/CTLSRC) |
| SGM551 | Course Unit Enquiry (called on Cmd 03) | Available (BIBASSRC/SCSRC) |
| SGM656 | Fee Detail programme (called on X selection) | Available (BIBASSRC/SCSRC) |

---

## 11. Known Gaps and Business Risks

| Area | What Business Needs to Know | Affected Story |
|---|---|---|
| Special billing June 2025 change | Fee term months can now be overridden by special billing (SGMCCY). The displayed total period fee may differ from what would be expected from the standard course fee term. Users should be aware of this. | US-005 |
| Expired fees hidden by design | Fee records with an end date in the past are never shown. Users cannot view historical fee schedules through this screen. A separate historical fee report would be needed. | US-003 |
| SGM656 availability | X selection calls SGM656. If SGM656 is unavailable or has a programme error, the drill-down will fail silently or abend. | US-006 |
| GST rate dependency | The displayed total period fee depends on the GETGST utility returning the correct current GST rate. If the GST rate is not maintained in OPTIONS/INVDAT, the calculated total will be incorrect. | US-004 |

---

## 12. Considerations for Modernisation

1. Replace the multi-component fee calculation (four summed fields plus GST) with a stored computed column in the database, reducing runtime calculation complexity and improving auditability.
2. Expose the fee schedule as a REST API so that other school applications and student portals can retrieve current fees directly.
3. Add a date filter to allow users to query fees as at a historical date, restoring the visibility of expired fee records.
4. The special billing override (June 2025) increases fee calculation complexity; consider a unified fee calculation service that always produces the correct total regardless of billing type.
5. Add GST-exclusive and GST-inclusive columns side-by-side so users can clearly see the tax breakdown without mental arithmetic.

---

*Document generated from source analysis of SGM513, SGM513CL, SGM513FM (OPM RPG, IBM i). This programme is an enquiry; no data is created or modified.*
