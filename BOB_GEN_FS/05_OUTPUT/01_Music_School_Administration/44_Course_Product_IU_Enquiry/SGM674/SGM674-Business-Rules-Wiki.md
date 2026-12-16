# Business Rules Wiki: Course Product IU Enquiry

**Module:** Course Product IU Enquiry (Course Product IU Search)
**Primary Program:** SGM674 (CL: SGM674CL)
**Menu Option S No:** 44
**Green-screen title:** `Course Product IU Search` (DDS record format: SCRN1)

---

## 1. Purpose

This module provides a read-only enquiry function for Course Product IU records. Users can search the IU list by positioning at a specific Course Unit code and optionally filtering by status. Individual IU records can be viewed in detail (option I), and when invoked from another program (such as SGM672 or SGM677), a specific IU can be selected and returned (option X). The module supports two operating modes: standalone enquiry and IU-number selection for a calling program.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Course Product IU Search`, DDS record format: SCRN1)**

Subfile control screen displaying up to 10 IU records per page.

| Field | Type | Description |
|---|---|---|
| Start at Course Unit | Input | 8-character course unit to position the list |
| Select Status | Input | Single-character status filter (blank = all) |

Subfile columns (SCRN2):
- Selection field (I = view detail; X = select and return, when applicable)
- IU Number (9-digit)
- Course Unit code (8 characters)
- IU Description (26 characters)
- Expense Code (2 characters)
- Expense Store (3-digit)
- Start Date
- End Date
- Status (1 character)

Command keys:
- **Cmd 01** = Return
- **Cmd 04** = View Status codes
- **Cmd 07** = Accept (not always visible; available in selection mode)

Selection options:
- **I** = View full IU detail
- **X** = Select this IU and return to calling program (selection mode only)

---

## 4. Business Rules

### BR-SGM674-001: Position by Course Unit
The user can enter a Course Unit code in the "Start at Course Unit" field to position the subfile at matching or nearest IU records.

### BR-SGM674-002: Status Filter
The user can enter a status code in the "Select Status" field to filter the displayed IU list. A blank status returns all IU records. The prompt character (?) next to the field indicates it is an optional input.

### BR-SGM674-003: View IU Detail (Option I)
Entering I next to an IU row launches a detail view (via SGM675 or inline detail display) showing the full IU header and associated SKU items.

### BR-SGM674-004: Select IU and Return (Option X)
When this module is called from another program (such as SGM672 for maintenance), entering X next to an IU row returns the selected IU number to the calling program and exits. The X option is visible only when the module is in selection mode.

### BR-SGM674-005: View Status Codes (Cmd 04)
Pressing Cmd 04 displays a list of valid IU status codes for reference.

### BR-SGM674-006: Enquiry Mode vs. Selection Mode
When invoked as a standalone enquiry, only I (detail view) is available. When called from a maintenance program, X (select) is also available.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The source of IU records displayed in the subfile |
| Course IU Detail | Viewed via detail option (SKU items) |
| Inventory Master | Looked up for SKU description in detail view |
| IU Status Table | Provides status code descriptions |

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
| 05/04/2012 | TAYLH | Created SGM674 and SGM674CL |
