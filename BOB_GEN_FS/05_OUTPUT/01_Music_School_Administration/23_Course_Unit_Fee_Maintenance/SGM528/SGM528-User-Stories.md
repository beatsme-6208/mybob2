# Course Unit Fee Maintenance
## User Stories

**Primary Program:** SGM528  
**Menu Description:** Course Unit Fee Maintenance  
**Document Standard:** Business View v2  
**Generated:** December 2026 (Session 27)  

---

## Epic Structure

| Epic | Stories |
|---|---|
| EP-01 Access and Authentication | US-001 |
| EP-02 Fee Record Navigation | US-002 |
| EP-03 Fee Record Maintenance | US-003, US-004 |
| EP-04 Fee Listing | US-005 |

---

## US-001: School User Login and Access

**User Story:**  
As a school administrator, I want the system to verify my profile before showing fee maintenance screens, so that only authorised users can change course unit fees.

**Acceptance Criteria:**  
- Given I open Course Unit Fee Maintenance  
- When my profile is not a valid school user  
- Then the program terminates and I am returned to the menu  

---

## US-002: Navigate to a Fee Record

**User Story:**  
As a school administrator, I want to find and open a specific course unit fee record by unit, store, and hours type, so that I can review or update it.

**Acceptance Criteria:**  
- Given I am on the fee navigation screen  
- When I enter a course unit code, store number, and hours indicator and press Cmd07  
- Then the fee detail screen is shown for that combination  

- Given I do not know the exact values  
- When I press Cmd02, Cmd03, or Cmd04  
- Then the relevant search popup is shown and I can select a value  

- Given I press Roll Up or Roll Down  
- When fee records exist in the file  
- Then the display moves to the next or previous fee record  

---

## US-003: Update a Fee Amount

**User Story:**  
As a school administrator, I want to change the fee amount for a course unit fee record, so that fees are kept current and GST-compliant.

**Acceptance Criteria:**  
- Given I am on the fee detail screen  
- When I change the fee amount and press Cmd07  
- Then the system checks that the total fee including GST does not produce an odd-cent amount  
- And if the amount is valid, the fee record is updated  
- And if the amount produces odd cents, an error is shown and I must adjust the amount  

---

## US-004: End a Fee Record

**User Story:**  
As a school administrator, I want to apply an end date to a fee record when it is no longer current, so that the fee is deactivated from that date.

**Acceptance Criteria:**  
- Given I am on the fee detail screen  
- When I enter an end date and press Cmd07  
- Then the system checks for active normal classes and active student enrolments for that unit and store  
- And if active records exist, the error 'Active class exists - cannot end fee' is shown  
- And if no active records exist, the end date is saved  

- Given a suspended unit fee record exists for this unit  
- When the fee is ended  
- Then the system automatically opens the Suspended Course Unit Maintenance screen for the user to manage the suspended record  

---

## US-005: Print Course Unit Fee Listing

**User Story:**  
As a school administrator, I want to print a filtered listing of course unit fees, so that I can review fee schedules for a school or time period.

**Acceptance Criteria:**  
- Given I press Cmd05 on the fee navigation screen  
- When the print filter screen is shown  
- And I optionally enter a course unit, store, start date, and active/inactive filter  
- Then the system validates the filter values  
- And submits a batch print job for the matching fee records  
- And I am returned to the fee navigation screen  

---

## Story Map

| Navigation | Maintenance | Reporting |
|---|---|---|
| US-001 Login | US-003 Update amount | US-005 Print listing |
| US-002 Navigate | US-004 End fee | |
