# Business Rules Wiki: Studio Charges Enquiry

**Module:** Studio Charges Enquiry
**Primary Program:** SRM524 (no CL — direct call)
**Display File:** SRM524FM
**Menu Option S No:** 62

---

## 1. Module Overview

The Studio Charges Enquiry module provides a subfile view of Studio Occupancy records with associated charge amounts, studio details, class information, and payment status. It is a read-only enquiry screen. The user can toggle the display columns (Cmd keys 1–3), navigate pages, and view class details using Option I. There is no CL wrapper — the program is called directly, so no SGM580 authentication is performed.

---

## 2. Access Control

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM524-001 | No CL wrapper — no SGM580 authentication. Access is controlled at the menu level only | SRM524 source |
| BR-SRM524-002 | The user's internal user number (INUSR#) is retrieved from MENUPRF by chaining on USERID from the program data structure | SRM524 source |

---

## 3. Data Sources

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM524-003 | Studio occupancy records are read via three logical views of the Studio Occupancy file: SGMSTCL4, SGMSTCL5, and SGMSTCL6, used for different sort/filter combinations | SRM524 source |
| BR-SRM524-004 | Class details are retrieved from SGMCLS (Class Master) | SRM524 source |
| BR-SRM524-005 | Course unit names are retrieved from SGMCCU (Course Unit Master) | SRM524 source |
| BR-SRM524-006 | Studio instrument assignments are retrieved from SGMSTD (Studio Instrument Assignment) | SRM524 source |
| BR-SRM524-007 | Student payment history is retrieved from SPMPYH (Payment History Header) | SRM524 source |
| BR-SRM524-008 | Student payment details are retrieved from SPMPYD (Payment Detail) | SRM524 source |
| BR-SRM524-009 | The user's default school store is retrieved from SCHUALL1 | SRM524 source |
| BR-SRM524-010 | Store names are retrieved from TBLSTR | SRM524 source |
| BR-SRM524-011 | User profile context is retrieved from MENUPRF | SRM524 source |

---

## 4. Display and Navigation

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM524-012 | The subfile displays up to 8 rows per page (SCRNSZ = 8) | SRM524 source |
| BR-SRM524-013 | The display can be toggled between 3 view modes (columns) using Cmd keys 1, 2, and 3 (TOGGLE subroutine) | SRM524 source |
| BR-SRM524-014 | System date is retrieved via DAT508 (8-digit DDMMYYYY) and converted to both DMY and YMD via DAT507 | SRM524 source |
| BR-SRM524-015 | The monthly breakdown is computed from the system date to derive current year/month | SRM524 source |
| BR-SRM524-016 | The start date and end date fields are displayed in DMY format, converted from YMD storage format via DAT507 | SRM524 source |

---

## 5. Option I — Detail View

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM524-017 | Option I on a subfile row calls SRM510 to display full booking charge detail for the selected occupancy record | SRM524 source |
| BR-SRM524-018 | Studio student type, group/individual, booking purpose, and other criteria are decoded via TBLF04 (table description lookup) | SRM524 source |

---

## 6. Date Calculations

| Rule ID | Rule | Source |
|---|---|---|
| BR-SRM524-019 | The number of days between start and end date is computed using DAT505 or equivalent date arithmetic | SRM524 source |
| BR-SRM524-020 | Cmd 01 exits the program | SRM524 source |
