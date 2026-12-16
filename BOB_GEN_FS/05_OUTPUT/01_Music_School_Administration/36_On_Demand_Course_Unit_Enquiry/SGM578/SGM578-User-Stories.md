# SGM578 -- On Demand Course Unit Enquiry -- User Stories

**Module:** S36 | **Primary Program:** SGM578CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Browsing On Demand Course Units

### US-001 -- Browse All On Demand Course Unit Records
**As a** school administrator or curriculum coordinator,
**I want to** see a list of course units that have on-demand event records,
**So that** I can review which units offer on-demand scheduling and what their parameters are.

**Acceptance Criteria:**
- Given I open the On Demand Course Unit Enquiry screen (green-screen title: 'On Demand Course Unit Enquiry'),
- When the screen loads,
- Then I see a paginated list of on-demand entries showing: course unit short name, description,
  valid period in months, number of lessons, and lesson duration.

---

### US-002 -- Position the List at a Specific Course Unit
**As a** school administrator,
**I want to** type a course unit short name in the "Start at" field to position the list,
**So that** I can quickly navigate to the section of the list I am interested in.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a course unit short name and press Enter,
- Then the list scrolls to begin at or near the matching course unit.

---

### US-003 -- Use the Course Unit Search Popup
**As a** school administrator,
**I want to** press Cmd 03 to open a course unit search popup,
**So that** I can find the exact unit name without having to know it in advance.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I press Cmd 03,
- Then the Course Unit Enquiry helper (SGM551) opens;
- And when I select a unit, the main list reloads starting at that unit's on-demand records.

---

### US-004 -- Scroll Through Multiple Pages of Results
**As a** school administrator,
**I want to** use the Roll Up key to advance through the list page by page,
**So that** I can see all on-demand records across all course units.

**Acceptance Criteria:**
- Given the list has more than 15 entries,
- When I press Roll Up (page down),
- Then the next 15 rows are displayed.
- And when I have reached the end of the list, pressing Roll Up has no effect.

---

## Epic 2: Opening with a Pre-Selected Course Unit

### US-005 -- View On Demand Records for a Pre-Selected Course Unit
**As a** system user reaching SGM578 from another screen with a course unit already selected,
**I want to** see the on-demand records for that course unit immediately,
**So that** I do not need to search for it again.

**Acceptance Criteria:**
- Given SGM578 is called with a course unit short name passed as a parameter,
- When the screen opens,
- Then the list is pre-positioned at that course unit's on-demand records.

---

## Epic 3: Returning to Menu

### US-006 -- Return to the Menu
**As a** school administrator,
**I want to** press Cmd 01 to exit the enquiry screen,
**So that** I can return to the calling menu.

**Acceptance Criteria:**
- Given I am on the On Demand Course Unit Enquiry screen,
- When I press Cmd 01,
- Then the screen closes and I return to the menu.
