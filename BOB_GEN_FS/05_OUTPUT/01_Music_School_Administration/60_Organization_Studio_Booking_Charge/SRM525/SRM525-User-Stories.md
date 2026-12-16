# User Stories: Organization Studio Booking Charge

**Module:** Organization Studio Booking Charge
**Primary Program:** SRM525 (CL: SRM525CL)
**Menu Option S No:** 60

---

## US-SRM525-001: Assign a Studio Booking Charge to an Organisation

**As a** School user,
**I want to** enter a Studio Booking Charge number and save it,
**So that** the organisation is associated with the correct charge type for studio bookings.

**Acceptance Criteria:**
- Entering a valid charge number displays the charge description for verification.
- Pressing Cmd 07 saves the association.

---

## US-SRM525-002: Search for a Studio Booking Charge Record

**As a** School user,
**I want to** press Cmd 03 to open the Studio Booking Charge search,
**So that** I can find the correct charge number without having to know it.

**Acceptance Criteria:**
- Pressing Cmd 03 opens SRM529 (Studio Booking Charge Search).
- Selecting a charge record populates the Charge Number field and displays the description.

---

## US-SRM525-003: Validate Charge Number

**As a** system rule,
**I want to** ensure the entered charge number exists in the Studio Booking Charge Header file,
**So that** the organisation is not linked to a non-existent charge.

**Acceptance Criteria:**
- If the charge number does not exist, an error message is displayed.
- The record cannot be saved with an invalid charge number.

---

## US-SRM525-004: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain organisation studio booking charge records,
**So that** charge assignments are restricted to authorised staff.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
