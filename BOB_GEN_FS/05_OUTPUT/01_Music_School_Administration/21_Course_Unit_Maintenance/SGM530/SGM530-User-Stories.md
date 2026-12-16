# Course Unit Maintenance
## User Stories

**Primary Program:** SGM530  
**Menu Description:** Course Unit Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## Epic Structure

| Epic | Title | Stories |
|---|---|---|
| EP-01 | Access and Authentication | US-001 |
| EP-02 | Course Unit Navigation | US-002, US-003 |
| EP-03 | Course Unit Maintenance | US-004, US-005, US-006 |
| EP-04 | Course Unit Deletion | US-007, US-008 |
| EP-05 | Reporting and Extension | US-009, US-010 |

---

## US-001: School User Login and Access

**Epic:** EP-01 Access and Authentication  
**Priority:** High  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want the system to verify my user profile before showing course unit maintenance screens, so that only authorised users can make changes to the course unit catalogue.

**Acceptance Criteria:**  
- Given I open the Course Unit Maintenance module from the administration menu  
- When the system checks my user profile  
- Then if I am a valid school user, I am shown SCRN1  
- And if I am not a valid school user, the program terminates and I am returned to the menu without seeing any course unit data  

---

## US-002: Navigate Course Units

**Epic:** EP-02 Course Unit Navigation  
**Priority:** High  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to navigate through course units using roll keys or search, so that I can quickly find the course unit I need to work on.

**Acceptance Criteria:**  
- Given I am on SCRN1 (green-screen title: 'Course Unit Maintenance', DDS record format: SCRN1)  
- When I press the Roll Up or Roll Down keys  
- Then the display advances or retreats to the next or previous course unit in short-name order  

- Given I press Cmd03  
- When I type part of the course unit name in the search popup  
- Then the matching course unit short name is returned and shown on SCRN1  

---

## US-003: Create a New Course Unit

**Epic:** EP-03 Course Unit Maintenance  
**Priority:** High  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to create a new course unit with all required attributes, so that students can be enrolled against it.

**Acceptance Criteria:**  
- Given I press Cmd09 on SCRN1 to add a new record  
- When SCRN2 is shown with blank fields  
- And I enter a short name, description, course code, level, class type, certificate type, minimum class size, number of lessons per month, and optional age range  
- And I press Cmd07 to accept  
- Then the system validates all fields in sequence  
- And if validation passes, the system assigns a new unit number automatically and saves the record  
- And the audit trail is updated with the create action  

- Given I enter a class type or certificate type code  
- When I enter '?' in the type field  
- Then an interactive popup shows all valid codes for me to select  

---

## US-004: Edit an Existing Course Unit

**Epic:** EP-03 Course Unit Maintenance  
**Priority:** High  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to edit the attributes of an existing course unit, so that changes in curriculum structure are reflected in the system.

**Acceptance Criteria:**  
- Given I enter or search for a course unit short name on SCRN1 and press Cmd07  
- When SCRN2 is shown with the existing values  
- And I modify one or more fields and press Cmd07 to accept  
- Then the system validates the changes  
- And if valid, saves the updated record and writes the change to the audit log  

- Given the course unit has active enrolments (class records exist)  
- When I attempt to change fields other than min size, max size, or next course unit  
- Then the system shows an informational warning  

---

## US-005: Copy an Existing Course Unit as a Template

**Epic:** EP-03 Course Unit Maintenance  
**Priority:** Medium  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to copy an existing course unit as a template for a new one, so that I can quickly create similar units without re-entering common attributes.

**Acceptance Criteria:**  
- Given I select a course unit on SCRN1  
- When I press Cmd08 to copy  
- Then SCRN2 is shown with all fields pre-filled from the source record except for the short name and unit number which are cleared  
- And I enter a new short name and press Cmd07 to accept  
- Then the system creates a new record with the new short name  

---

## US-006: Audit Trail for Course Unit Changes

**Epic:** EP-03 Course Unit Maintenance  
**Priority:** Medium  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want all course unit changes to be recorded in the system audit log, so that I can trace who made what change and when.

**Acceptance Criteria:**  
- Given I create, edit, or delete a course unit  
- When the save or delete operation completes  
- Then a record is added to the system change log showing the program, the record identifier, the operation type (add/change/delete), and the before/after values  

---

## US-007: Delete a Course Unit

**Epic:** EP-04 Course Unit Deletion  
**Priority:** Medium  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to delete a course unit that is no longer in use, so that the catalogue remains clean and accurate.

**Acceptance Criteria:**  
- Given I am viewing an existing course unit on SCRN2  
- When I press Cmd24 to delete  
- Then the system checks for fee records, class records, and next-unit references  
- And if none exist, the course unit and its associated additional information are deleted  
- And the audit trail is updated  
- And I am returned to SCRN1  

---

## US-008: Block Deletion When Dependencies Exist

**Epic:** EP-04 Course Unit Deletion  
**Priority:** High  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want the system to prevent me from deleting a course unit that still has fee records, class records, or is referenced by another unit as the next progression step, so that I do not accidentally break the curriculum structure.

**Acceptance Criteria:**  
- Given I attempt to delete a course unit  
- When fee records exist for that unit  
- Then the error 'Fee records exist - cannot delete' is shown  

- When class master records exist for that unit  
- Then the error 'Class records exist - cannot delete' is shown  

- When another course unit refers to this one as its next unit  
- Then the error 'This unit is referenced as a next unit by another unit - cannot delete' is shown  

---

## US-009: Print Course Unit Listing

**Epic:** EP-05 Reporting and Extension  
**Priority:** Low  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to print a listing of all course units, so that I can review or share the course catalogue offline.

**Acceptance Criteria:**  
- Given I am on SCRN1  
- When I press Cmd05  
- Then the system submits a batch print job for the course unit report  
- And I am returned to SCRN1 immediately without waiting for the print to complete  

---

## US-010: Maintain Course Unit Extension Details

**Epic:** EP-05 Reporting and Extension  
**Priority:** Medium  
**User Role:** School administrator  

**User Story:**  
As a school administrator, I want to access the course unit extension maintenance screen for a course unit, so that I can manage additional scheduling and progression attributes that are not on the main maintenance screen.

**Acceptance Criteria:**  
- Given I am viewing a course unit on SCRN1  
- When I press Cmd04  
- Then the Course Unit Extension Maintenance screen is opened for that unit  
- And I can maintain the extension record (booking codes, SKU, enrollment report flag) and return  

---

## Story Map

| Navigation | Maintenance | Deletion | Reporting |
|---|---|---|---|
| US-002 Navigate units | US-003 Create unit | US-007 Delete unit | US-009 Print listing |
| US-001 Login | US-004 Edit unit | US-008 Block on dependency | US-010 Extension |
| | US-005 Copy unit | | |
| | US-006 Audit trail | | |
