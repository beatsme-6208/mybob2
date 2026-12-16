# CourseUnit Books/Material Maintenance
## User Stories

**Primary Program:** SGM648  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## US-001: Assign a Book or Material to a Course Unit

**User Story:**  
As a school administrator, I want to record which books and materials are required for a course unit from a given date, so that students and teachers know what materials they need.

**Acceptance Criteria:**  
- Given I open CourseUnit Books/Material Maintenance  
- When I enter a course unit code, SKU number, and start date  
- And press Cmd07 to accept  
- Then the system validates all fields and saves the record if valid  

- Given the inventory item is not active  
- Then the error 'Item is not active' is shown and I must select an active item  

---

## US-002: Navigate Book/Material Records

**User Story:**  
As a school administrator, I want to browse through existing book/material assignments using roll keys or search, so that I can find and update a specific record.

**Acceptance Criteria:**  
- Given I press Roll Up or Roll Down  
- Then the display moves to the next or previous book/material record  

- Given I press Cmd02  
- Then the book record search popup (SGM649) opens and I can select a record  

---

## US-003: Delete a Book/Material Record

**User Story:**  
As a school administrator, I want to remove a book or material assignment that is no longer current.

**Acceptance Criteria:**  
- Given I am viewing a book/material record  
- When I press Cmd24  
- Then the record is deleted  

---

## US-004: Print Book/Material Listing

**User Story:**  
As a school administrator, I want to print the book and material listing for a course unit.

**Acceptance Criteria:**  
- Given I press Cmd05  
- Then a batch print job is submitted and I am returned to the screen  

---

## Story Map

| Navigation | Maintenance | Reporting |
|---|---|---|
| US-002 Navigate | US-001 Assign | US-004 Print |
| | US-003 Delete | |
