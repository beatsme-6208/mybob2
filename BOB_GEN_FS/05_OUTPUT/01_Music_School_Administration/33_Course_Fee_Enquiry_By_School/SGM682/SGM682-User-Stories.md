# SGM682 -- Course Fee Enquiry By School -- User Stories

**Module:** S33 | **Primary Program:** SGM682CL
**Document Standard:** Business View v2 | **Date:** December 2026

---

## Epic 1: Navigating and Filtering the Fee List

### US-001 -- Browse Course Fees by School
**As a** school administrator,
**I want to** view a paginated list of course fee records for my school,
**So that** I can quickly see fee amounts and status for all course units at a glance.

**Acceptance Criteria:**
- Given I open the Course Fee Enquiry By School screen,
- When the screen loads,
- Then the list defaults to my assigned school and shows all fee records in course unit short name order.

---

### US-002 -- Start the List at a Specific Course Unit
**As a** school administrator,
**I want to** type a course unit name in the "Start at" field to position the list,
**So that** I do not need to scroll through all units to find one I need.

**Acceptance Criteria:**
- Given I am on the main list screen (green-screen title: 'Search For Course Fee By School'),
- When I enter a partial or full course unit short name and press Enter,
- Then the list repositions to begin at the nearest matching course unit.

---

### US-003 -- Search for a Course Unit Using the Popup Helper
**As a** school administrator,
**I want to** press Cmd 03 to open a course unit search popup,
**So that** I can find the exact unit name without having to know it in advance.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I press Cmd 03,
- Then the Course Unit Enquiry helper opens and I can select a unit;
- And when I confirm my selection, the main list reloads starting at that unit.

---

### US-004 -- Filter the List by Fee Record Status
**As a** school administrator,
**I want to** enter a status code in the Rec Status field to narrow the list,
**So that** I can see only active fees or only inactive fees as needed.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a valid status code (for example A for Active),
- Then only fee records matching that status are shown.
- And when I enter "?" in the status field,
- Then the system cycles to the first valid status code and shows its description.

---

### US-005 -- Change the School Being Viewed
**As a** school administrator with multi-school access,
**I want to** enter a different school number,
**So that** I can compare fee schedules across schools I am authorised to access.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter a valid school number that I am authorised for and press Enter,
- Then the list refreshes to show fee records for that school.
- And when I enter a school number I am not authorised for,
- Then an error is displayed and the list is not changed.

---

## Epic 2: Viewing Fee Detail

### US-006 -- View Full Fee Band Detail for a Course Unit
**As a** school administrator,
**I want to** select a course unit row with "I" to open the detail view,
**So that** I can see the full breakdown of tuition, facility fee, dates, and audit information.

**Acceptance Criteria:**
- Given I am on the main list screen,
- When I enter "I" against a course unit row and press Enter,
- Then the detail screen opens showing: course unit name and description, school, class hour type,
  fee start date, fee end date, suspended class effective date, record status,
  created-by user and date/time, and last-updated-by user and date/time.

---

### US-007 -- See GST-Inclusive Fee on the List
**As a** school administrator,
**I want to** see the fee total with GST already computed,
**So that** I know the actual amount a student would be charged.

**Acceptance Criteria:**
- Given I am viewing the main list,
- When fee rows are displayed,
- Then each row shows the total fee (tuition + facility) and the GST-inclusive amount is computed
  from the current GST rate in the system options.

---

## Epic 3: Selecting a Record for Cross-Program Use

### US-008 -- Select a Fee Record for Use in Another Screen
**As a** system user launching SGM682 from another program,
**I want to** select a fee record with "X",
**So that** the selected course unit, school, class type, and fee start date are returned to the
calling program for further processing.

**Acceptance Criteria:**
- Given I am viewing the list and selection mode is enabled by the calling program,
- When I enter "X" against a row and press Enter,
- Then the screen closes and the selected record details are passed back to the caller.

---

## Epic 4: Viewing Suspended Course Units

### US-009 -- Drill into Suspension Details from the Fee List
**As a** school administrator,
**I want to** enter "S" against a course unit row to see its suspension record,
**So that** I can quickly check whether a course unit's fee applies to a currently suspended class.

**Acceptance Criteria:**
- Given I am on the main list screen and suspension data is available for a row,
- When I enter "S" against that row,
- Then the Suspended Course Unit Enquiry opens showing the suspension details for that unit.
