# Business Rules Wiki: Approve New Course Fee Request

**Module:** Approve New Course Fee Request
**Primary Program:** SGM704 (no CL — direct call)
**Menu Option S No:** 54
**Green-screen title:** `Approve New Course Fee Request` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised users to approve New Course Unit Fee Request records. It presents a subfile of pending fee requests that can be filtered by course code and optional fee start date. Users select individual records (option A) or view their details (option I), then confirm approval with Cmd 08. On confirmation, all selected fee requests are marked as approved. The module also supports a secondary entry screen (SCRN0) for entering the course code and date filter before the subfile is loaded.

---

## 2. Access Control

- SGM704 is called directly with no CL wrapper — no SGM580 authentication call is present.
- Access is controlled at the menu level.

---

## 3. Screen Layout

**Screen SCRN0 (green-screen title: `Approve New Fee Request`, DDS record format: SCRN0)**

Entry filter screen:
| Field | Description |
|---|---|
| Course Code | 8-character course code to filter the approval list |
| Fee Start Date | Optional date filter (blank = all start dates) |

Command keys:
- **Cmd 01** = Return
- **Cmd 03** = Search Course Code (opens course code search)
- **Cmd 07** = Accept (proceed to approval list)

**Screen SCRN1 (green-screen title: `Approve New Course Fee Request`, DDS record format: SCRN1)**

Approval subfile showing up to 14 fee request records per page.
Columns: selection field (A = select for approval, I = view details), Course Unit short name, description, school/name type, peak hour indicator, fee start date, fee before GST, fee with GST, Pay indicator, O/S indicator.

Command keys:
- **Cmd 01** = Return
- **Cmd 08** = Confirm Approve (approves all A-marked records; visible only when subfile has records)
- **Roll keys** = Page through list

---

## 4. Business Rules

### BR-SGM704-001: Entry Filter
Before the approval subfile is displayed, the user enters a course code (mandatory) and optional fee start date. The subfile is filtered to show only fee requests matching these criteria.

### BR-SGM704-002: Course Code Search (Cmd 03 on SCRN0)
Pressing Cmd 03 on the entry screen opens a course code search to find the correct course without knowing the code.

### BR-SGM704-003: Select for Approval (Option A)
Entering A next to a subfile row marks the fee request for approval.

### BR-SGM704-004: View Details (Option I)
Entering I next to a subfile row opens the detail view (SCRN4) showing all fee components and audit information (same layout as SGM698 SCRN4).

### BR-SGM704-005: Confirm Approve (Cmd 08)
Pressing Cmd 08 approves all A-marked fee requests. The fee request status is updated to Approved. Cmd 08 is only available when the subfile contains records (indicator 51).

### BR-SGM704-006: Pay Indicator and O/S Indicator
Each subfile row shows two additional indicators: Pay (whether the fee has been paid) and O/S (whether there is an outstanding balance). These are informational fields to assist the approver.

### BR-SGM704-007: Rows Already Processed
Subfile rows that have already been approved or processed are displayed in blue (indicator 12) and are protected from selection.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| New Course Fee Request | The fee records being reviewed and approved |
| Course Master | Filtered by the course code entered on the entry screen |
| School Store Table | Provides store name for display |
| System Options | Provides the GST rate for fee display |
| School User | Provides audit information in the detail view |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| DAT508 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 21/04/2021 | TAYLH | Created/modified SGM704 and SGM704FM |
