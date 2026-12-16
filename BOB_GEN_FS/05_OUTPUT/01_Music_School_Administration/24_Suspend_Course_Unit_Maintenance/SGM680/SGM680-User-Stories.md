# Suspend Course Unit Maintenance
## User Stories

**Primary Program:** SGM680  
**Menu Description:** Suspend Course Unit Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## US-001: Record a New Course Unit Suspension

**User Story:**  
As a school administrator, I want to record the suspension of a course unit fee at a specific school and class hour type, so that the system reflects that the unit is no longer active at that school from a given date.

**Acceptance Criteria:**  
- Given I open Suspend Course Unit Maintenance  
- When I press Cmd09 to add a new record  
- And I enter the course unit, school, hours type, and effective date  
- And press Cmd07 to accept  
- Then the system validates all fields  
- And if valid, creates the suspension record with active status  

---

## US-002: Add Suspensions for Multiple Schools at Once

**User Story:**  
As a school administrator, I want to suspend a course unit at multiple schools in a single operation, so that I do not have to add each school record individually.

**Acceptance Criteria:**  
- Given I am on the suspension maintenance screen  
- When I press Cmd10  
- Then the multi-school suspension screen opens  
- And I can select multiple schools to suspend for the same unit, hours type, and date  
- And the suspension records are created for all selected schools  

---

## US-003: Change an Existing Suspension Record

**User Story:**  
As a school administrator, I want to update an existing suspension record (for example to change its status to inactive), so that the record reflects the current state of the suspension.

**Acceptance Criteria:**  
- Given I navigate to an existing suspension record  
- When I change the status to inactive and press Cmd07  
- Then the system validates the change  
- And if valid, the suspension record is updated  

---

## US-004: Navigate Suspension Records

**User Story:**  
As a school administrator, I want to navigate through suspension records using roll keys or search, so that I can find the record I need to review or update.

**Acceptance Criteria:**  
- Given I am on the suspension maintenance screen  
- When I press Roll Up or Roll Down  
- Then the display moves to the next or previous suspended course unit record  

- Given I press Cmd02  
- Then the suspended course unit enquiry popup opens and I can select a record  

---

## Story Map

| Navigation | Maintenance |
|---|---|
| US-004 Navigate | US-001 Add suspension |
| | US-002 Multi-school add |
| | US-003 Change record |
