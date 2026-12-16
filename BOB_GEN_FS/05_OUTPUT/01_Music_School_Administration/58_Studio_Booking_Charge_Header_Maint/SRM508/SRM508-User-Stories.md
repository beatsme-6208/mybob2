# User Stories: Studio Booking Charge Header Maintenance

**Module:** Studio Booking Charge Header Maintenance
**Primary Program:** SRM508 (CL: SRM508CL)
**Menu Option S No:** 58

---

## US-SRM508-001: Create a New Studio Booking Charge Header

**As an** AFD or EDU user,
**I want to** enter a new charge number and fill in the charge header details,
**So that** a new studio booking charge type is registered in the system.

**Acceptance Criteria:**
- Entering a charge number that does not exist presents blank fields on SCRN2.
- The user enters description, GL Interface number, and status.
- Pressing Cmd 07 saves the new charge header.

---

## US-SRM508-002: Update an Existing Charge Header

**As an** EDU user,
**I want to** retrieve an existing charge header and update its description and other attributes,
**So that** the charge definition remains accurate.

**Acceptance Criteria:**
- Entering an existing charge number loads the header on SCRN2.
- Modified fields are saved on Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

## US-SRM508-003: Search for a GL Interface Number

**As a** user maintaining a charge header,
**I want to** press Cmd 02 on SCRN2 to search for a GL Interface number,
**So that** I can correctly link the charge to the right general ledger account.

**Acceptance Criteria:**
- Pressing Cmd 02 opens the GL number search.
- Selecting a GL number populates the field and displays the GL description.

---

## US-SRM508-004: Navigate to Charge Detail Maintenance

**As an** EDU user,
**I want to** press Cmd 03 on SCRN2 to navigate to SRM520,
**So that** I can maintain the detail-level criteria (student type, booking purpose, etc.) for this charge.

**Acceptance Criteria:**
- Pressing Cmd 03 on SCRN2 opens SRM520 for the current charge number.
- After maintaining details, the user is returned to the charge header screen.

---

## US-SRM508-005: Status Cannot Be Set to Inactive With Active Details

**As a** system rule,
**I want to** prevent a charge header from being set to Inactive if it has active detail records,
**So that** active studio bookings are not broken by an inadvertent status change.

**Acceptance Criteria:**
- Attempting to set Status to Inactive when active detail records exist shows an error.
- The status change is not saved.

---

## US-SRM508-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain charge headers,
**So that** charge header data is protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
