# CourseUnit Books/Material Maintenance
## Business Rules Wiki

**Primary Program:** SGM648  
**Menu Description:** CourseUnit Books/Material Maintain  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose

CourseUnit Books/Material Maintenance allows school staff to record which books and materials (identified by an inventory SKU number) are associated with a course unit and from what date.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | CourseUnit Books/Material Maintain | SCRN1 | Entry, navigation, and edit |

**Available Actions:** Cmd01=Return, Cmd02=Search book record, Cmd03=Search course unit, Cmd04=Search SKU, Cmd05=Print, Cmd07=Accept, Roll keys=Navigate.

---

## 3. Business Rules

### BR-001: Course unit must exist
Course unit code must be provided and must correspond to an existing course unit.
- Fail: 'Course unit required' or 'Course unit not found'.

### BR-002: Inventory item must be active
The SKU number must exist in the inventory system and must be an active item. Inactive inventory items cannot be assigned.
- Fail: 'SKU not found' or 'Item is not active'.

### BR-003: Start date is required and must be valid
The book start date must be provided, must be a valid calendar date, and must be a valid business date.
- Fail: 'Start date required', 'Invalid date format', or the business date error message.

### BR-004: End date is optional but validated when provided
If an end date is provided, it undergoes the same format and business date validation as the start date.

### BR-005: Delete was added in April 2016
The ability to delete book/material records was added in April 2016. Prior to that, records could not be deleted from this screen.

### BR-006: Print via batch
Cmd05 submits a batch print job for the course unit book/material listing without interrupting the session.

---

## 4. Validation Summary

| Field | Condition | Error |
|---|---|---|
| Course unit | Blank or not found | Required / not found |
| SKU number | Zero or not in inventory | Required / not found |
| SKU status | Not active | Item is not active |
| Start date | Zero | Required |
| Start date | Invalid format | Invalid date format |

---

## 5. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Course Unit Book/Material | Associates an inventory item with a course unit for a date range | Unit number, SKU, start date (YMD), end date (YMD) |
| Course Unit | Parent course unit | Unit number, short name |
| Inventory Item | Referenced material or book | SKU, description, status |

---

## 6. Integration Points

| System | Interaction |
|---|---|
| Book record search | SGM649 provides search popup |
| Inventory system | INVMST and INV002 provide item lookup and validation |
| Print | SGM650 prints course unit book listing in batch |
