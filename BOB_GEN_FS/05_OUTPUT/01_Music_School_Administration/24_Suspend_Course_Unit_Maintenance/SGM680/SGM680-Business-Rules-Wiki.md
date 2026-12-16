# Suspend Course Unit Maintenance
## Business Rules Wiki

**Primary Program:** SGM680  
**Menu Description:** Suspend Course Unit Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose and Scope

Suspend Course Unit Maintenance allows school staff to record and manage the suspension of a course unit fee at a specific school location. A suspension record captures the effective date from which the course unit fee is suspended at that school, along with the class hours type. The module supports both individual school suspension and multi-school batch suspension.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Suspend Course Unit Maintenance | SCRN1 | Entry, navigation, and edit |

**Available Actions:**
- Cmd01: Return to menu
- Cmd02: Search for a suspended course unit record
- Cmd03: Search for a course unit
- Cmd04: Search for a school
- Cmd07: Accept (validate and save)
- Cmd09: Add a new suspension record
- Cmd10: Add suspension records for multiple schools at once
- Roll keys: Navigate through suspended course unit records

---

## 3. Access Control

| Item | Value |
|---|---|
| Authentication | None (no CLP controller) |
| Access method | IBM i menu authority; MENUPRF user profile |

---

## 4. Business Rules

### BR-001: Course unit must exist

**Rule:** The course unit entered must correspond to an existing course unit in the system.

**Business Impact:**
- Pass: The course unit description is shown and the suspension record is loaded or created.
- Fail: 'Course unit not found' is shown.

**Related Stories:** US-001

---

### BR-002: School number is required and must be registered

**Rule:** A school number must be provided, and it must correspond to a registered school in the store master.

**Business Impact:**
- Pass: The school name is shown.
- Fail: 'School required' or 'School not in master' is shown.

**Related Stories:** US-001

---

### BR-003: Class hours type is required and must be a valid code

**Rule:** The class hours type must be provided and must be a recognised code from the class hours reference table. Entering '?' opens an interactive popup showing valid codes.

**Business Impact:**
- Pass: The hours type description is shown.
- Fail: 'Hours type required' or 'Invalid hours type code' is shown.

**Related Stories:** US-001

---

### BR-004: Effective date must be in valid format and within year range

**Rule:** The suspension effective date must be a valid calendar date in day/month/year format and must fall within the system's acceptable year range.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Date required', 'Invalid date format', or 'Date out of year range' is shown.

**Related Stories:** US-001

---

### BR-005: New suspension records default to active status

**Rule:** When adding a new suspension record, the system defaults the status to active. The user does not need to set the status manually on creation.

**Business Impact:**
- Pass: The record is saved with active status.
- Fail: N/A.

**Related Stories:** US-002

---

### BR-006: Status must be inactive when changing an existing record

**Rule:** When changing an existing suspension record, the status must be set to inactive ('I'). Active ('A') status can only be set on new records.

**Detail:** This rule was clarified in the July 2012 amendment.

**Business Impact:**
- Pass: Accepted.
- Fail: An error is shown if an invalid status is entered on a change operation.

**Related Stories:** US-003

---

### BR-007: Multiple schools can be suspended in one operation

**Rule:** Cmd10 opens the multi-school suspension screen, allowing the user to add suspension records for multiple schools simultaneously for the same course unit, hours type, and effective date.

**Business Impact:**
- Pass: Suspension records are created for all selected schools.
- Fail: N/A (delegated to SGM686).

**Related Stories:** US-002

---

## 5. Process Flow

1. The user opens Suspend Course Unit Maintenance from the menu.
2. The user enters or searches for a course unit, school, and hours type.
3. For a new suspension, the user presses Cmd09, confirms the effective date, and presses Cmd07 to save.
4. For a multi-school suspension, the user presses Cmd10 and selects the target schools in the popup screen.
5. For changing an existing record, the user navigates to the record via roll keys or Cmd02 search, changes the status or date, and presses Cmd07.

---

## 6. Validation Summary

| Field | Condition | Error Shown |
|---|---|---|
| Course unit | Blank or not found | Required / not found |
| School number | Zero or not in master | Required / not found |
| Hours type | Blank or invalid | Required / invalid |
| Effective date | Zero | Date required |
| Effective date | Invalid format | Invalid date format |
| Effective date | Out of year range | Date out of range |

---

## 7. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Suspended Course Unit Fee | Records the suspension of a course unit fee at a school | Unit number, school, hours type, effective date, status |
| Course Unit | The course unit being suspended | Unit number, short name, description |
| School | The school location where the suspension applies | School number, school name |
| Class Hours Type | Identifies peak or off-peak class times | Code, description |

---

## 8. Integration Points

| System | Interaction |
|---|---|
| Course Unit Fee Maintenance | SGM528 calls SGM680 when a fee is ended and a suspended record exists |
| Suspended Course Unit Enquiry | SGM681 provides read-only search of suspended records |
| Multi-school suspension | SGM686 handles bulk-add for multiple schools |
