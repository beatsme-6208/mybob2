# Subject Master Maintenance
## User Stories

**Primary Program:** SGM596  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## US-001: School User Login

**User Story:**  
As a school administrator, I want the system to verify my profile before showing subject maintenance screens.

**Acceptance Criteria:**  
- Given I open Subject Master Maintenance and I am not a valid school user  
- Then the program terminates and I am returned to the menu  

---

## US-002: Create or Edit a Subject

**User Story:**  
As a school administrator, I want to create or edit a subject record with its short name, description, total hours, and hours per session, so that subjects are available for course unit assignment.

**Acceptance Criteria:**  
- Given I press Cmd09 on SCRN1 to add a new subject  
- When SCRN2 is shown with blank fields  
- And I enter a short name, description, total duration, and hours per session  
- And press Cmd07  
- Then the system validates all fields, assigns a subject number, and saves the record  

- Given I am editing an existing subject  
- When SCRN2 is shown  
- Then the short name field is display-only and cannot be changed  

---

## US-003: Delete a Subject

**User Story:**  
As a school administrator, I want to delete a subject that is no longer in use, so that the subject list stays clean.

**Acceptance Criteria:**  
- Given I am viewing an existing subject on SCRN2  
- When I press Cmd24  
- Then the system checks the course subject file  
- And if the subject is not referenced, it is deleted  
- And if it is referenced, the error 'Subject exist in course subject file not allow to delete.' is shown  

---

## US-004: Print Subject Listing

**User Story:**  
As a school administrator, I want to print the full subject master listing.

**Acceptance Criteria:**  
- Given I press Cmd05 on SCRN1  
- Then a batch print job is submitted and I am returned to SCRN1  

---

## Story Map

| Navigation | Maintenance | Reporting |
|---|---|---|
| US-001 Login | US-002 Create/Edit | US-004 Print |
| | US-003 Delete | |
