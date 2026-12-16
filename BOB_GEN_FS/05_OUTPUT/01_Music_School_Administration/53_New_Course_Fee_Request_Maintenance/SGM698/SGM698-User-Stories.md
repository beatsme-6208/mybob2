# User Stories: New Course Fee Request Maintenance

**Module:** New Course Fee Request Maintenance
**Primary Program:** SGM698 (CL: SGM698CL — maintenance mode)
**Menu Option S No:** 53

---

## US-SGM698M-001: Create a New Course Fee Request

**As a** School user,
**I want to** press Cmd 09 to open the new fee request entry screen,
**So that** I can propose a new fee structure for a course unit.

**Acceptance Criteria:**
- Pressing Cmd 09 opens SGM697 with an empty fee request.
- After saving the new record, the user is returned to the search list which shows the new entry.

---

## US-SGM698M-002: Browse and Position Fee Request List

**As a** School user,
**I want to** enter a course unit code to position the fee request list,
**So that** I can quickly navigate to records for a specific course unit.

**Acceptance Criteria:**
- Entering a course unit code positions the subfile at matching or nearest records.
- The 6-digit unit number and course description are displayed.

---

## US-SGM698M-003: Search for a Course Unit

**As a** School user,
**I want to** press Cmd 03 to open the Course Unit search screen,
**So that** I can find the correct course unit without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SGM551 (Course Unit Enquiry).
- Selecting a unit populates the code and number fields and refreshes the subfile.

---

## US-SGM698M-004: View Full Fee Request Details

**As a** School user,
**I want to** enter I next to a fee record to view its full details,
**So that** I can review all fee components and audit information before taking action.

**Acceptance Criteria:**
- Entering I opens the detail view showing all fee components and created/updated audit data.

---

## US-SGM698M-005: Select a Fee Request Record

**As a** School user,
**I want to** enter X next to a fee record to select it,
**So that** the selected record can be passed to a downstream processing step.

**Acceptance Criteria:**
- Entering X marks the record as selected.
- The selection is returned when SGM698 is called in a chained context.

---

## US-SGM698M-006: Print Fee Request Listing

**As a** School user,
**I want to** press Cmd 05 to print a fee request listing filtered by store and date,
**So that** I have a physical record of the current fee structures.

**Acceptance Criteria:**
- Pressing Cmd 05 opens the print parameter screen.
- The user can enter a store number (999 = all stores) and an optional fee start date.
- Pressing Cmd 07 submits the print request.

---

## US-SGM698M-007: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** fee request creation is restricted to authorised staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
