# Business Rules Wiki: Print New Course Fee Request List

**Module:** Print New Course Fee Request List
**Primary Program:** SGM703 (no CL — direct call)
**Menu Option S No:** 55
**Green-screen title:** `Print New Course Fee Request` (DDS record format: SCRN1)

---

## 1. Purpose

This module provides an interactive print parameter screen allowing users to generate a printed listing of New Course Unit Fee Request records. The user specifies a school store number (999 for all stores) and an optional fee start date filter. On confirmation (Cmd 07), the print job is submitted. SGM703 uses the same display file as SGM698 (SCRN5), but is a standalone program invoked directly without a CL wrapper.

---

## 2. Access Control

- SGM703 is called directly with no CL wrapper — no SGM580 authentication call is present.
- Access is controlled at the menu level.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Print New Course Fee Request`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Store Number | Input | 3-digit school store number (999 = all stores) |
| Store Name | Output | 40-character store name (displayed after store lookup) |
| Fee Start Date | Input | Optional date filter — blank = all start dates |

Guidance text on screen:
- `( 999 = All Stores )` — displayed next to the store number field
- `( Blank For All Start Date )` — displayed next to the fee start date field

Command keys:
- **Cmd 01** = Return (exit without printing)
- **Cmd 07** = Accept (submit print job)

---

## 4. Business Rules

### BR-SGM703-001: Store Number Filter
The user enters a 3-digit school store number. If 999 is entered, the report includes fee requests for all stores. Any other value restricts the report to that specific store. The store name is displayed for verification.

### BR-SGM703-002: Store Validation
If the store number is not found in the Store Table, an error message is displayed and the print cannot proceed.

### BR-SGM703-003: Fee Start Date Filter (Optional)
The user can enter a fee start date to restrict the report to records with that effective start date. If left blank, all fee requests are included regardless of start date.

### BR-SGM703-004: Accept Print (Cmd 07)
On Cmd 07, the system submits the print job. The report lists New Course Unit Fee Request records matching the specified store and date criteria, including all fee components for each record.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| New Course Fee Request | Source records for the printed report |
| School Store Table | Validates store number and provides store name |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| DATE10 | Date formatting utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 16/04/2021 | TAYLH | Created/modified SGM703 and SGM703FM |
