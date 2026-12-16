# Business Rules Wiki: Approve Course Product IU

**Module:** Approve Course Product IU
**Primary Program:** SGM676 (CL: SGM676CL)
**Menu Option S No:** 45
**Green-screen title:** `Approve Course Product IU` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to approve Course Product IU records. It presents a scrollable list of IU records that can be positioned by IU Number. Users select IU records for approval (option X), optionally view details (option I), or select all displayed records (Cmd 02). Pressing Cmd 07 (Accept) finalises the approval of all selected IUs, updating their status to Approved in the Course IU Header file.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Approve Course Product IU`, DDS record format: SCRN1)**

Subfile control screen displaying up to 10 IU records per page.

| Field | Type | Description |
|---|---|---|
| Start at Course IU# | Input | 9-digit IU number to position the list |

Subfile columns (SCRN2):
- Selection field (X = approve; I = view detail)
- IU Number (9-digit)
- Course Unit code (8 characters)
- IU Description (26 characters)
- Expense Code (2 characters)
- Expense Store (3-digit)
- Start Date
- End Date
- Status (1 character)

Command keys:
- **Cmd 01** = Clear and Exit
- **Cmd 02** = Select All IU numbers
- **Cmd 07** = Accept (approve selected IUs)

Selection options:
- **X** = Select this IU for approval
- **I** = View full IU detail

---

## 4. Business Rules

### BR-SGM676-001: Position by IU Number
The user can enter a Course IU Number in the "Start at Course IU#" field to position the subfile at or near a specific IU.

### BR-SGM676-002: Select Individual IUs for Approval
Entering X next to an IU row marks it for approval processing.

### BR-SGM676-003: Select All (Cmd 02)
Pressing Cmd 02 marks all displayed IU records for approval.

### BR-SGM676-004: View IU Detail (Option I)
Entering I next to an IU row opens the Course IU Detail view (via SGM675), displaying the full IU header and SKU items.

### BR-SGM676-005: Approve Selected IUs (Cmd 07)
On Cmd 07, the system updates the status of all X-marked IU records to Approved in the Course IU Header file. The approval date, time, and user ID are stamped on each approved record.

### BR-SGM676-006: Approval Audit Trail
The approving user's ID, the approval date, and the approval time are recorded on the IU header record as part of the approval action.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU records being approved; status updated on accept |
| Course IU Detail | Viewed via detail option (SKU items) |
| Inventory Master | Looked up for SKU description in detail view |
| IU Status Table | Provides status descriptions |
| Education User Profile | Provides approver identity for audit stamping |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| DATE10 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |
| TBLF04 | Table lookup utility | Available (MMSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 09/04/2012 | TAYLH | Created SGM676 and SGM676CL |
