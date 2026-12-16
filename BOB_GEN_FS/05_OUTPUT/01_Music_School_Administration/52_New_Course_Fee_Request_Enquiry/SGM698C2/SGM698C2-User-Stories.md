# User Stories: New Course Fee Request Enquiry

**Module:** New Course Fee Request Enquiry
**Primary Program:** SGM698 (CL: SGM698C2 — enquiry mode)
**Menu Option S No:** 52

---

## US-SGM698E-001: Browse New Course Fee Requests

**As a** School user,
**I want to** view a list of New Course Unit Fee Request records for a course unit,
**So that** I can review the current and historical fee structures without making changes.

**Acceptance Criteria:**
- A scrollable list of fee request records is displayed showing course unit, store, peak hour indicator, effective date, fee, fee with GST, and status.
- The user can scroll through pages using Roll keys.
- No add or edit functionality is available in this mode.

---

## US-SGM698E-002: Position List by Course Unit

**As a** School user,
**I want to** enter a course unit code to position the displayed list,
**So that** I can quickly navigate to fee records for a specific course unit.

**Acceptance Criteria:**
- Entering a course unit code positions the subfile at matching or nearest records.
- The 6-digit unit number and course description are displayed for context.

---

## US-SGM698E-003: Search for a Course Unit

**As a** School user,
**I want to** press Cmd 03 to open the Course Unit search screen,
**So that** I can find the correct course unit without knowing its code.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SGM551 (Course Unit Enquiry).
- Selecting a course unit populates the code and number fields and refreshes the subfile.

---

## US-SGM698E-004: View Full Fee Request Details

**As a** School user,
**I want to** enter I next to a fee record to view its full details,
**So that** I can see all fee components, dates, and audit information.

**Acceptance Criteria:**
- Entering I on a subfile row opens the detail view.
- The detail view shows tuition, miscellaneous, facility, other fees, monthly total, total with GST, and created/updated audit information.

---

## US-SGM698E-005: Print Fee Request Listing

**As a** School user,
**I want to** press Cmd 05 to access the print parameter screen,
**So that** I can produce a printed listing filtered by store and fee start date.

**Acceptance Criteria:**
- Pressing Cmd 05 opens the print parameter screen.
- The user can enter a store number (999 = all stores) and an optional fee start date.
- Pressing Cmd 07 on the print screen submits the print request.

---

## US-SGM698E-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** fee request data is protected from unauthorised viewing.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
