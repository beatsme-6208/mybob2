# User Stories: Organization Studio Charge Enquiry

**Module:** Organization Studio Charge Enquiry
**Primary Program:** SRM529 (CL: SRM529CL)
**Menu Option S No:** 63

---

## US-SRM529-001: Browse Organisation Studio Charge Records

**As a** School user,
**I want to** view a list of Organisation Studio Charge records filtered by status and optionally by store,
**So that** I can review which charges apply to organisation studio bookings.

**Acceptance Criteria:**
- A scrollable subfile of organisation studio occupancy records is displayed.
- Each row shows charge number, description, store, effective date, end date, weekly hours, monthly hours, and amount.
- The list defaults to showing Active records only.

---

## US-SRM529-002: Filter by Status

**As a** School user,
**I want to** enter a status value (Active, Inactive, or blank for all) to filter the list,
**So that** I only see records relevant to my current task.

**Acceptance Criteria:**
- Entering 'A' shows only currently active records (end date not yet passed).
- Entering 'I' shows only expired/inactive records.
- Leaving the status blank shows all records.
- An invalid status value triggers the error "Status must be A, I or Blank."

---

## US-SRM529-003: Filter by School Store

**As a** School user,
**I want to** pass a school store number to restrict the list to that store's records,
**So that** I see only the charges relevant to my school.

**Acceptance Criteria:**
- When a store number is provided, only records for that store are shown.
- When store is zero, records for all stores are shown.

---

## US-SRM529-004: Select a Charge Record

**As a** calling program user,
**I want to** enter X next to a charge record to return it to the calling program,
**So that** the charge number can be used in a downstream process.

**Acceptance Criteria:**
- Entering X returns the selected charge number to the caller.
- No detail view (Option I) is available in this module.

---

## US-SRM529-005: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can access this module,
**So that** organisation charge data is protected.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
