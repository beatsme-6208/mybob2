# Business Rules Wiki: New Course Fee Request Maintenance

**Module:** New Course Fee Request Maintenance
**Primary Program:** SGM698 (CL: SGM698CL — maintenance mode)
**Menu Option S No:** 53
**Green-screen title:** `Search New Course Unit Fee Request` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to create, search, view, and manage New Course Unit Fee Request records in full maintenance mode. It uses the same RPG program (SGM698) as the enquiry module (S52), but is launched with flag='M' (Maintenance), which enables the Add New Record command key (Cmd 09). Users can create a new fee request (via SGM697), position the list by course unit, view full details, select records for further action, and print the listing.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- The CL passes `FLG='M'` (Maintenance) to SGM698, enabling the add functionality.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Search New Course Unit Fee Request`, DDS record format: SCRN1)**

Same subfile layout as the enquiry module. In maintenance mode, the following additional options are visible:

- **Cmd 09** = Add New Record (visible only in maintenance mode)
- **X** = Select record for further action (visible in maintenance mode)

**Detail view (SCRN4, green-screen title: `View New Fee Request Details`):** Read-only display of all fee components and audit information (same as enquiry mode).

**Print parameter screen (SCRN5, green-screen title: `Print New Course Fee Request`):**
| Field | Description |
|---|---|
| Store Number | 3-digit store (999 = all stores) |
| Fee Start Date | Optional date filter (blank = all start dates) |

---

## 4. Business Rules

### BR-SGM698M-001: Maintenance Mode (Flag = M)
When invoked via SGM698CL, the program operates in maintenance mode. Cmd 09 (Add New Record) is visible and functional. The X selection option is also available for record selection.

### BR-SGM698M-002: Add New Fee Request (Cmd 09)
Pressing Cmd 09 calls SGM697 with an empty fee request number, school number, and unit number. SGM697 opens a new fee request entry screen.

### BR-SGM698M-003: Position by Course Unit
The user enters a course unit code to position the subfile. The unit number and course description are displayed.

### BR-SGM698M-004: Course Unit Search (Cmd 03)
Pressing Cmd 03 calls SGM551 to search and select a course unit. The selected unit code and number are returned to the search screen.

### BR-SGM698M-005: Fee Record Display
Each subfile row shows course unit, school/store, peak hour indicator, effective date, fee before GST, fee with GST (computed at display time from the OPTIONS table), and status.

### BR-SGM698M-006: View Full Fee Details (Option I)
Entering I next to a subfile row opens the read-only detail view (SCRN4) showing all fee components and audit information.

### BR-SGM698M-007: Select Record (Option X)
In maintenance mode, entering X next to a subfile row marks the record for a downstream action (passed to a calling program when SGM698 is invoked as a sub-call).

### BR-SGM698M-008: Print (Cmd 05)
Pressing Cmd 05 opens the print parameter screen (SCRN5) for printing fee requests filtered by store and optional start date.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| New Course Fee Request | The fee records displayed and created in this module |
| Course Unit Master | Looked up for course unit description |
| School Store Table | Provides store name for display |
| System Options | Provides the GST rate for fee calculation at display time |
| School User | Provides Created By and Updated By audit information |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SGM697 | New fee request entry / edit program (Cmd 09) | Available (SCSRC) |
| SGM551 | Course Unit Enquiry / search (Cmd 03) | Available (SCSRC) |
| DAT508 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 08/04/2021 | TAYLH | Last modified SGM698 |
| 13/04/2021 | TAYLH | Last updated SGM698FM display file |
