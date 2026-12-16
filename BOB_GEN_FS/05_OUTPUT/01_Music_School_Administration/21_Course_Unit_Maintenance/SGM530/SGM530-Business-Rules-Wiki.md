# Course Unit Maintenance
## Business Rules Wiki

**Primary Program:** SGM530  
**Menu Description:** Course Unit Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## 1. Purpose and Scope

Course Unit Maintenance allows authorised school staff to manage the catalogue of course units available within the school administration system. A course unit defines a single teachable level of a course, including its class size limits, progression path, and scheduling attributes. This module governs creating, editing, copying, and removing course unit records.

---

## 2. User Interface

| Screen | Green-screen Title | DDS Record Format | Purpose |
|---|---|---|---|
| SCRN1 | Course Unit Maintenance | SCRN1 | Course unit short name entry and navigation |
| SCRN2 | Course Unit Maintenance | SCRN2 | Course unit detail editing |

**Available Actions on SCRN1:**
- Cmd01: Return to menu
- Cmd03: Search for a course unit by short name
- Cmd04: Maintain course unit extension details
- Cmd05: Print course unit listing
- Cmd07: Accept to proceed to detail screen
- Cmd08: Copy existing record as template for new entry
- Cmd09: Add a new course unit
- Roll keys: Navigate through all course units

**Available Actions on SCRN2:**
- Cmd01: Return to SCRN1 (cancels unsaved changes)
- Cmd02: Search for next course unit
- Cmd03: Search for a course code
- Cmd07: Accept (save changes)
- Cmd24: Delete this course unit (existing records only)

---

## 3. Access Control

| Item | Value |
|---|---|
| User Group Required | School user (SCH) |
| Minimum Access Level | 1 |
| Authentication Method | SGM580 school user authentication |

Only users with a valid school user profile may access this module. Access is verified before the maintenance screens are displayed.

---

## 4. Business Rules

### BR-001: Access requires a valid school user profile

**Rule:** Only users with an active school user profile may open Course Unit Maintenance.

**Business Impact:**
- Pass: The course unit maintenance screens are displayed.
- Fail: The session terminates before any screen is shown. The user is returned to the calling menu.

**Related Stories:** US-001

---

### BR-002: Each course unit must have a unique short name

**Rule:** No two course units may share the same 8-character short name.

**Detail:** The short name is the primary human-readable identifier used throughout enrolment, scheduling, and fee management screens.

**Business Impact:**
- Pass: The record is accepted.
- Fail: The error 'Course unit short name already exists' is shown and the user must supply a different name.

**Related Stories:** US-003

---

### BR-003: A description is mandatory

**Rule:** Every course unit must have a description.

**Business Impact:**
- Pass: Accepted.
- Fail: The error 'Description required' is shown.

**Related Stories:** US-003

---

### BR-004: A valid course code is required

**Rule:** The course code must correspond to an existing course in the course master.

**Business Impact:**
- Pass: The course description is auto-populated on screen.
- Fail: The error 'Course code not found' or 'Course code required' is shown.

**Related Stories:** US-003

---

### BR-005: Level number must not exceed the course maximum level

**Rule:** The level number assigned to this course unit may not exceed the maximum level defined on the parent course.

**Business Impact:**
- Pass: Accepted.
- Fail: The error 'Level number exceeds course maximum level' is shown.

**Related Stories:** US-003

---

### BR-006: Class type must be a valid code

**Rule:** The class type must be a recognised code from the class type reference table. Entering '?' opens an interactive code selection popup.

**Business Impact:**
- Pass: The class type description is auto-populated.
- Fail: The error 'Class type code invalid' is shown.

**Related Stories:** US-003

---

### BR-007: Certificate type must be a valid code

**Rule:** The certificate type must be a recognised code from the certificate type reference table. Entering '?' opens an interactive code selection popup.

**Business Impact:**
- Pass: The certificate type description is auto-populated.
- Fail: The error 'Certificate type code invalid' is shown.

**Related Stories:** US-003

---

### BR-008: Minimum class size is mandatory

**Rule:** A minimum class size greater than zero must be provided.

**Business Impact:**
- Pass: Accepted.
- Fail: The error 'Minimum class size required' is shown.

**Related Stories:** US-003

---

### BR-009: Minimum class size cannot exceed maximum class size

**Rule:** When a maximum class size is specified, the minimum must not be greater than the maximum.

**Business Impact:**
- Pass: Accepted.
- Fail: The error 'Minimum size cannot exceed maximum size' is shown.

**Related Stories:** US-003

---

### BR-010: Next course unit must be valid and non-circular

**Rule:** If a next course unit is specified, it must exist in the course unit catalogue. It may not be the same unit as itself, and it may not create a circular progression chain.

**Business Impact:**
- Pass: Accepted.
- Fail: One of these errors is shown: 'Next unit cannot be the same as this unit', 'Next course unit not found', or 'Next unit creates a circular conversion chain'.

**Related Stories:** US-003

---

### BR-011: Number of lessons per month is required and bounded

**Rule:** The number of lessons per month must be supplied, must not exceed the system maximum, and must not fall below the system minimum. Both limits are configured via system options.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Number of lessons per month required', 'exceeds system maximum', or 'below system minimum' is shown.

**Related Stories:** US-003

---

### BR-012: Age range must be complete and consistent

**Rule:** Age-from and age-to fields must both be provided or both left blank. If provided, age-from must not exceed age-to, and neither value may be negative.

**Business Impact:**
- Pass: Accepted.
- Fail: 'Age range invalid - both from and to required' or 'Age to cannot be less than age from' is shown.

**Related Stories:** US-003

---

### BR-013: A course unit with active fees cannot be deleted

**Rule:** Deletion is blocked when fee records exist for the course unit in the fee master.

**Business Impact:**
- Pass: Deletion proceeds.
- Fail: The error 'Fee records exist - cannot delete' is shown. The user must first remove the fee records via Course Unit Fee Maintenance.

**Related Stories:** US-005

---

### BR-014: A course unit with active classes cannot be deleted

**Rule:** Deletion is blocked when class master records referencing this course unit exist.

**Business Impact:**
- Pass: Deletion proceeds.
- Fail: The error 'Class records exist - cannot delete' is shown.

**Related Stories:** US-005

---

### BR-015: A course unit referenced as a next unit cannot be deleted

**Rule:** Deletion is blocked if another course unit points to this one as its next-progression unit.

**Business Impact:**
- Pass: Deletion proceeds.
- Fail: The error 'This unit is referenced as a next unit by another unit - cannot delete' is shown.

**Related Stories:** US-005

---

### BR-016: Deleting a course unit removes its additional details

**Rule:** When a course unit is deleted, its associated additional information record (age range, lesson count) is automatically removed in the same operation.

**Business Impact:**
- Pass: Both the main record and the associated detail are removed cleanly.
- Fail: N/A (deletion fails only on the guard conditions above).

**Related Stories:** US-005

---

### BR-017: All changes are logged to the audit trail

**Rule:** Every add, change, and delete operation on a course unit is recorded in the system change log. The log captures the operation type, the record identifier, and the before/after field values.

**Business Impact:**
- Pass: The audit log is updated.
- Fail: N/A (logging errors are non-blocking in source).

**Related Stories:** US-006

---

## 5. Process Flow

1. The user logs in through the school administration menu. The system verifies the school user profile.
2. The user is presented with SCRN1 and enters or searches for a course unit short name.
3. Using Cmd07 to accept, the user is taken to SCRN2 where all course unit attributes are shown.
4. The user creates a new record (Cmd09), copies an existing one (Cmd08), edits the current record, or deletes it (Cmd24).
5. On Cmd07 Accept in SCRN2, all fields are validated in sequence. Any validation failure returns the user to SCRN2 with an error message.
6. On successful save, the audit log is updated and the user is returned to SCRN1.
7. For On-Demand course types, the system automatically opens the On-Demand setup screen after a successful save.

---

## 6. Validation Summary

| Screen | Field | Condition | Error Shown |
|---|---|---|---|
| SCRN1 | Course Unit Name | Blank | Name required |
| SCRN1 | Course Unit Name | Not in catalogue | Unit not found |
| SCRN2 | Description | Blank | Description required |
| SCRN2 | Course Code | Blank or not found | Course code required / not found |
| SCRN2 | Level Number | Exceeds course max | Level exceeds course maximum |
| SCRN2 | Class Type | Blank or invalid code | Class type required / invalid |
| SCRN2 | Certificate Type | Blank or invalid code | Certificate type required / invalid |
| SCRN2 | Min Class Size | Zero | Minimum size required |
| SCRN2 | Min/Max Size | Min > Max (when Max > 0) | Minimum exceeds maximum |
| SCRN2 | Next Course Unit | Self-reference or circular | Circular or self-reference error |
| SCRN2 | Lessons per Month | Zero or out of bounds | Lessons required / out of range |
| SCRN2 | Age Range | Incomplete or inconsistent | Age range error |
| SCRN2 | Delete | Fee or class records exist | Cannot delete |
| SCRN2 | Delete | Referenced as next unit | Cannot delete |

---

## 7. Data Entities

| Business Name | Description | Key Attributes |
|---|---|---|
| Course Unit | The core record defining a single teachable unit within a course | Short name (8), unit number (auto), description, level, class type, size limits |
| Course | The parent course to which this unit belongs | Course number, course description, maximum level |
| Course Unit Additional Info | Age range and lesson count associated with a course unit | Age from, age to, lessons per month |
| Class Type Reference | Lookup table for valid class type codes | Type code, description |
| Certificate Type Reference | Lookup table for valid certificate type codes | Type code, description |
| School User | Authorised user profile controlling access | User ID, user level |
| System Options | System-level configuration including lesson limits | Option key, option value |

---

## 8. Enquiry and Search

The following search popups are available within this module:

| Cmd | Search Target | Program |
|---|---|---|
| Cmd03 (SCRN1) | Course Unit by short name | SGM551 |
| Cmd04 (SCRN1) | Course Unit Extension Maintenance | SGM637 |
| Cmd02 (SCRN2) | Next Course Unit search | SGM551 |
| Cmd03 (SCRN2) | Course Code search | SGM507 |

---

## 9. Print Function

Cmd05 on SCRN1 submits a batch print job for the course unit listing. The batch report is processed by the print program without interrupting the user session.

---

## 10. Integration Points

| System | Interaction |
|---|---|
| Course Unit Extension Maintenance | Called from Cmd04 to manage extension-specific data |
| Course Unit Fee Maintenance | Fee records are checked before deletion; must be cleared separately |
| Class Master | Class records are checked before deletion |
| On-Demand Course Unit | SGM577 is called after saving a course unit with On-Demand class type |
| Change Log | All create/update/delete operations are recorded in the audit trail |

---

## 11. Modernisation Notes

- Logic for auto-assigning the course unit number is sequential scan to highest existing value; this will not scale for concurrent access in modern environments.
- The age group decimal validation logic was added, temporarily removed, and re-added multiple times between 2019 and 2025, indicating instability in requirements.
- The duplicate-level check (same course/level/type) was permanently disabled via comments in source (noted as removed at business request in 2001).
- Six separate amendments toggling the active-class-exists check on and off (2015 to 2023) indicate this rule is frequently adjusted for period-end data-entry windows.
