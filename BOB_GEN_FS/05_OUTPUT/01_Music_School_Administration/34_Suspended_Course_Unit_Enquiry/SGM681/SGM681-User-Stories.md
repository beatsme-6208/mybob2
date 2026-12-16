# SGM681 -- Suspended Course Unit Enquiry -- User Stories

**Module:** S34 | **Primary Program:** SGM681CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Navigating the Suspended Fee List

### US-001 -- Browse Suspended Course Fee Records
**As a** school administrator,
**I want to** see a list of suspended course fee records for my school,
**So that** I can identify which course units currently have fees under a suspension.

**Acceptance Criteria:**
- Given I open the Suspended Course Unit Enquiry screen (green-screen title: 'Search For Suspended Course Unit'),
- When the screen loads,
- Then I see a paginated list of suspended fee records sorted by course unit short name.

---

### US-002 -- Start the List at a Specific Course Unit
**As a** school administrator,
**I want to** position the list at a specific course unit short name,
**So that** I can quickly locate suspension records for a known course unit.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a course unit short name in the "Start at" field and press Enter,
- Then the list scrolls to begin at the nearest matching course unit.

---

### US-003 -- Use the Course Unit Search Popup
**As a** school administrator,
**I want to** press Cmd 03 to open a course unit search popup,
**So that** I can find a unit by name without needing to know the exact short name.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I press Cmd 03,
- Then the Course Unit Enquiry helper opens;
- And when I select a unit, the main list reloads starting at that unit.

---

### US-004 -- Filter by School Number
**As a** school administrator with multi-school access,
**I want to** enter a school number in the School field to filter the list,
**So that** I see only suspension records for that specific school.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a valid, authorised school number and press Enter,
- Then only suspension records for that school are displayed.
- And when I enter a school number I am not authorised for,
- Then an error is shown and the list is not refreshed.

---

### US-005 -- Filter by Record Status
**As a** school administrator,
**I want to** enter a status code in the Rec Status field,
**So that** I can see only active or only inactive suspension records.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a valid status code (such as A for Active),
- Then only records with that status are shown.
- And when I enter "?" in the status field,
- Then the system cycles to the first valid status code and shows its description.

---

## Epic 2: Viewing Suspension Detail

### US-006 -- View Full Details of a Suspended Fee Record
**As a** school administrator,
**I want to** select a row with "I" to open the detail view,
**So that** I can see the full suspension information including type description, effective date,
status, and audit fields.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter "I" against a row and press Enter,
- Then the detail screen opens (green-screen title: 'Suspended Course Unit Details') showing:
  course unit name and description, school number and name, class hour type code and description,
  suspension effective date, record status and description, created-by user name and date/time,
  and last-updated-by user name and date/time.
- And when I press Cmd 01 on the detail screen,
- Then I return to the main list.

---

## Epic 3: Selecting a Record for Cross-Program Use

### US-007 -- Return a Selected Suspension Record to the Calling Program
**As a** system user reaching SGM681 from SGM682,
**I want to** select a suspension record with "X",
**So that** the record details are returned to the calling program for further use.

**Acceptance Criteria:**
- Given I am on the main list screen and the screen was called from SGM682,
- When I enter "X" against a row and press Enter,
- Then the screen closes and the course unit number, school, class type, and effective date
  are passed back to the calling program.

---

## Epic 4: Direct Detail from SGM682

### US-008 -- Open a Specific Suspension Record Directly
**As a** system user who selected "S" on the SGM682 Course Fee Enquiry By School screen,
**I want to** see the suspension detail for the selected course unit immediately,
**So that** I do not have to search for it again on the SGM681 screen.

**Acceptance Criteria:**
- Given SGM682 passes a course unit number, school, class type, and effective date to SGM681,
- When SGM681 opens,
- Then the detail screen is displayed directly for that record (the list is bypassed).
