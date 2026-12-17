# User Stories: Studio Occupancy Enquiry

**Module:** Studio Occupancy Enquiry
**Primary Program:** SRM509 (CL: SRM509CL)
**Menu Option S No:** 61

---

## US-SRM509-001: Browse Studio Booking Charge Records

**As a** School user,
**I want to** view a list of Studio Booking Charge Header records with their status and instrument department,
**So that** I can find the appropriate charge record for a studio booking.

**Acceptance Criteria:**
- A scrollable subfile of charge records is displayed showing charge number, description, instrument department, booking mode, and status.
- The list defaults to showing Active records only.
- The user can page through records using Roll keys.

---

## US-SRM509-002: Filter by Status

**As a** School user,
**I want to** enter a status value (Active, Inactive, or blank for all) to filter the list,
**So that** I only see records relevant to my current task.

**Acceptance Criteria:**
- Entering 'A' shows only records with active charge details.
- Entering 'I' shows only records with no currently active charge details.
- Leaving the status blank shows all records.
- An invalid status value triggers the error "Status must be A, I or Blank."

---

## US-SRM509-003: Position Subfile by Charge Number

**As a** School user,
**I want to** enter a charge number to position the subfile at that record,
**So that** I can quickly navigate to a specific charge without paging through the entire list.

**Acceptance Criteria:**
- Entering a charge number repositions the subfile at or near that charge number.
- The charge description is shown next to the entered number for verification.

---

## US-SRM509-004: View Charge Detail

**As a** School user,
**I want to** enter I next to a charge record to view its full booking charge detail,
**So that** I can see the specific criteria, rates, and dates before selecting it.

**Acceptance Criteria:**
- Entering I on a subfile row opens SRM510 (Studio Booking Charge Detail) in enquiry mode.
- After viewing, the user is returned to the subfile.

---

## US-SRM509-005: Select a Charge Record

**As a** calling program user,
**I want to** enter X next to a charge record to return it to the calling program,
**So that** the charge number can be used in a downstream maintenance or booking process.

**Acceptance Criteria:**
- Entering X returns the selected charge number to the caller.

---

## US-SRM509-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** studio charge data is protected from unauthorised viewing.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
