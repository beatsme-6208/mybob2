# Course Unit Extension Maintenance
## User Stories

**Primary Program:** SGM637  
**Menu Description:** Course Unit Extension Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## Epic Structure

| Epic | Title | Stories |
|---|---|---|
| EP-01 | Course Unit Navigation | US-001 |
| EP-02 | Extension Record Maintenance | US-002, US-003 |
| EP-03 | Integration with Course Unit Maintenance | US-004 |

---

## US-001: Navigate to a Course Unit Extension Record

**Epic:** EP-01  
**User Story:**  
As a school administrator, I want to search for and open the extension records for a specific course unit, so that I can review or update its booking and SKU assignments.

**Acceptance Criteria:**  
- Given I open Course Unit Extension Maintenance  
- When I enter a course unit short name and press Cmd07  
- Then the extension subfile is shown with all existing extension rows for that unit  

- Given I do not know the short name  
- When I press Cmd02 or Cmd03 to search  
- Then a search popup is shown and I can select the unit  

---

## US-002: Manage Extension Rows

**Epic:** EP-02  
**User Story:**  
As a school administrator, I want to add, edit, or remove extension rows for a course unit, so that the booking codes, SKU numbers, and report flags are kept up to date.

**Acceptance Criteria:**  
- Given I am on the extension subfile  
- When I add a row with a month number and booking code  
- Then the system validates both fields and shows the booking code description  

- Given I enter '?' in the booking code field or press Cmd02  
- When the booking code reference popup opens  
- Then I can select a valid code and it is filled in automatically  

- Given I enter a SKU number or press Cmd03  
- When the inventory search popup opens  
- Then I can select an item and the description is shown  

- Given a row has the same month and booking code as an existing row for the same unit  
- When I press Cmd07 to save  
- Then an error is shown and the duplicate row is highlighted  

---

## US-003: Save All Extension Records

**Epic:** EP-02  
**User Story:**  
As a school administrator, I want to save all the extension rows in one operation, so that the system holds the complete and current set of extension records for the course unit.

**Acceptance Criteria:**  
- Given all rows in the extension subfile have been validated  
- When I press Cmd07 to accept  
- Then the system removes all previous extension records for this course unit and writes the new rows from the subfile  
- And empty rows are not written  
- And I am returned to the first screen  

---

## US-004: Automatic Entry after Creating a Course Unit

**Epic:** EP-03  
**User Story:**  
As a school administrator, I want the system to open the extension maintenance screen automatically after I create a new course unit, so that I can set up the extension details without having to navigate back manually.

**Acceptance Criteria:**  
- Given I have just created a new course unit in Course Unit Maintenance  
- When the course unit is saved  
- Then Course Unit Extension Maintenance automatically opens for that new unit  
- And I can add extension rows immediately  
- And pressing Cmd01 returns me to Course Unit Maintenance  

---

## Story Map

| Navigation | Maintenance | Integration |
|---|---|---|
| US-001 Navigate to unit | US-002 Manage rows | US-004 Auto-entry from SGM530 |
| | US-003 Save records | |
