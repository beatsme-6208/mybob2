# Business Rules Wiki: New Course Fee Request Enquiry

**Module:** New Course Fee Request Enquiry
**Primary Program:** SGM698 (CL: SGM698C2 — enquiry mode)
**Menu Option S No:** 52
**Green-screen title:** `Search New Course Unit Fee Request` (DDS record format: SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to search and view New Course Unit Fee Request records in read-only enquiry mode. The same RPG program (SGM698) is used for both enquiry and maintenance; the flag passed by the CL determines which mode is active. In enquiry mode (flag = 'I'), the Add New Record command key is hidden and no creation is permitted. Users can position the list by course unit, filter by unit number, view full fee request details, and print the listing.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- The CL passes `FLG='I'` (Enquiry) to SGM698, disabling the add functionality.
- If the user does not qualify, the session ends.

---

## 3. Screen Layout

**Screen SCRN1 (green-screen title: `Search New Course Unit Fee Request`, DDS record format: SCRN1)**

| Field | Type | Description |
|---|---|---|
| Start at New Course Fee | Input | 8-character course unit code to position the list |
| Course Unit Number | Output | 6-digit unit number associated with the entered code |
| Course Description | Output | 35-character course description |

Subfile columns (SCRN2):
- Selection field (I = view details)
- Course Unit short name (8 characters)
- Course description (20 characters)
- School/Name type (3-digit store, 8-character store name)
- Peak Hour indicator (1 character)
- Fee Start Date
- Fee (monthly fee before GST)
- Fee + GST (total monthly fee including GST)
- Status (1 character)

Command keys:
- **Cmd 01** = Return
- **Cmd 03** = Search Course Unit (opens SGM551)
- **Cmd 05** = Print (opens print parameter screen)
- **Cmd 09** = Add New Record (hidden in enquiry mode)
- **Roll keys** = Page through records

Detail view (SCRN4, green-screen title: `View New Fee Request Details`):
Displays full fee request including: Course Unit, Course, Unit Description, Store Number, Peak Hour indicator, Fee Start/End Date, Royalty Payable Percentage, Tuition Fee, Miscellaneous Fee, Facility Fee, Other Fee, Monthly Fee, Total Fee with GST, Created By / Date / Time, Updated By / Date / Time.

---

## 4. Business Rules

### BR-SGM698E-001: Enquiry Mode (Flag = I)
When invoked via SGM698C2, the program operates in read-only enquiry mode. The Add New Record command key (Cmd 09) is not visible. No new fee request records can be created.

### BR-SGM698E-002: Position by Course Unit
The user enters an 8-character course unit code in the "Start at New Course Fee" field to position the subfile at or near matching fee request records. The 6-digit unit number and course description are displayed alongside.

### BR-SGM698E-003: Course Unit Search (Cmd 03)
Pressing Cmd 03 calls SGM551 (Course Unit Enquiry) with the current course unit code. Selecting a unit returns its code and number to the search screen and refreshes the subfile.

### BR-SGM698E-004: Fee Record Display
Each subfile row shows the course unit, school/store, peak hour indicator, effective date, fee amount (before GST), fee with GST, and status. The GST rate is retrieved from the system Options file and applied at display time — it is not persisted in the fee record.

### BR-SGM698E-005: View Full Fee Details (Option I)
Entering I next to a subfile row opens the detail view (SCRN4), showing all fee components: Tuition, Miscellaneous, Facility, Other, Monthly total, and Total with GST. Created By and Updated By audit information are also displayed.

### BR-SGM698E-006: Print (Cmd 05)
Pressing Cmd 05 opens the print parameter screen (SCRN5), where the user enters a store number (999 = all stores) and an optional fee start date filter. Pressing Cmd 07 on the print screen submits the print request.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| New Course Fee Request | The fee records displayed in the subfile |
| Course Unit Master | Looked up for course unit description |
| School Store Table | Provides store name for display |
| System Options | Provides the GST rate for fee calculation at display time |
| School User | Provides Created By and Updated By audit information |

---

## 6. Dependencies

| Program | Type | Availability |
|---|---|---|
| SGM580 | School user authentication | Available (SCSRC) |
| SGM551 | Course Unit Enquiry / search | Available (SCSRC) |
| DAT508 | Date formatting utility | Available (CTLSRC) |
| DAT507 | Date conversion utility | Available (CTLSRC) |

---

## 7. Modification History

| Date | Author | Description |
|---|---|---|
| 08/04/2021 | TAYLH | Last modified SGM698 |
| 13/04/2021 | TAYLH | Last updated SGM698FM display file |
