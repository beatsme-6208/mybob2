# Business Rules Wiki: Course Product IU Inactive/Void

**Module:** Course Product IU Inactive/Void
**Primary Program:** SGM677 (CL: SGM677CL)
**Menu Option S No:** 42
**Green-screen title:** `Inactive/Void Course Product IU` (DDS record format: SCRN4 / SCRN1)

---

## 1. Purpose

This module allows authorised School (SCH) users to mark an existing Course Product IU (Internal Use) record as Inactive or Void. The user locates the IU by number or via the Course IU Search screen, reviews the IU header and its associated SKU items, and confirms the status change. A confirmation step (Cmd 08) is required before the status is updated. The IU detail lines (SKU items) are displayed in a scrollable subfile for review prior to confirmation.

---

## 2. Access Control

- Authentication is performed by **SGM580**.
- Required user group: **SCH** (School users).
- Minimum access level: **1**.
- If the user is not authorised, the session ends without displaying the screen.

---

## 3. Screen Layout

**Screen SCRN4 (green-screen title: `Inactive/Void Course Product IU`, DDS record format: SCRN4)**

The entry screen where the user enters a Course IU Number to retrieve an IU for voiding.

| Field | Type | Description |
|---|---|---|
| Course IU Number | Input | 9-digit IU number to retrieve |
| IU Description | Output | Description of the retrieved IU |

Command keys:
- **Cmd 01** = Return
- **Cmd 03** = Course IU Search
- **Cmd 07** = Accept (proceed to detail view)

**Screen SCRN1 / SCRN2 (green-screen title: `Inactive/Void Course Product IU`, DDS record format: SCRN1 subfile control, SCRN2 subfile)**

Detail view showing the full IU header and a subfile of SKU items.

| Field | Description |
|---|---|
| Course IU Number | Displayed IU number and current status |
| IU Description | 40-character description |
| Course Unit | Course unit code and description |
| Expense Code | Expense code and description |
| Expense Store | Store number and name |
| Course Start/End Date | Date range for the IU |
| Special Instruction | 80-character comments |
| SKU items (subfile) | SKU number, model, UOM, description, quantity |

Command keys on detail screen:
- **Cmd 01** = Return
- **Cmd 08** = Confirm Inactive/Void
- **Roll keys** = Page through SKU subfile

---

## 4. Business Rules

### BR-SGM677-001: IU Retrieval
The user enters a Course IU Number. If the IU is found, header details and SKU items are loaded. If not found, an error message is displayed.

### BR-SGM677-002: IU Search Navigation
Pressing Cmd 03 on the entry screen launches the Course IU Search screen, allowing the user to look up and select an IU number.

### BR-SGM677-003: SKU Detail Display
All SKU items associated with the retrieved IU are loaded into a scrollable subfile. Each row shows SKU number, model number, unit of measure, description, and quantity.

### BR-SGM677-004: Confirm Inactive/Void (Cmd 08)
When the user presses Cmd 08 on the detail screen, the system marks the IU status as Inactive or Void. This action is irreversible from within this module.

### BR-SGM677-005: Status After Void
After confirmation, the IU status is updated to Inactive (or Void) in the Course IU Header file. The status description is displayed from the SIUSTS table.

### BR-SGM677-006: SKU Option
The IU header SKU Option field (A = all / O = one) is displayed but not editable in this screen. It governs whether all SKUs or only a specified SKU are affected.

---

## 5. Data Entities

| Business Entity | Role |
|---|---|
| Course IU Header | The IU record being marked as Inactive/Void |
| Course IU Detail | SKU items within the IU (displayed for review) |
| Course Unit Master | Looked up for description |
| Expense Code Table | Looked up for description |
| Store Table | Looked up for store name |
| Inventory (SKU) Master | Looked up for SKU description and model number |
| IU Status Table | Provides status descriptions |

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
| 05/04/2012 | TAYLH | Created SGM677 and SGM677CL |
