# User Stories: Studio Booking Charge Detail Maintenance

**Module:** Studio Booking Charge Detail Maintenance
**Primary Program:** SRM520 (CL: SRM520CL)
**Menu Option S No:** 59

---

## US-SRM520-001: Create a Charge Detail Record

**As an** EDU user,
**I want to** enter a charge number and fill in the detail criteria (student type, booking purpose, instrument, minimum hours),
**So that** the system can apply the correct charge for studio bookings matching those criteria.

**Acceptance Criteria:**
- The charge header must exist before a detail record can be created.
- The user enters student type, group/individual, booking purpose, instrument department, model code, and minimum booking hours.
- Pressing Cmd 07 saves the new detail record.

---

## US-SRM520-002: Update an Existing Charge Detail Record

**As an** EDU user,
**I want to** retrieve an existing charge detail record and update its criteria,
**So that** the charge criteria remain accurate.

**Acceptance Criteria:**
- Entering an existing charge number loads the detail record into SCRN2.
- Modified fields are saved on Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

## US-SRM520-003: Look Up Valid Values for Coded Fields

**As a** user maintaining charge details,
**I want to** use the ? prompt on the Student Type, Group/Individual, and Booking Purpose fields to view valid codes,
**So that** I enter only valid values.

**Acceptance Criteria:**
- Entering ? on a coded field (or pressing the associated command key) displays valid values.
- Selecting a value populates the field and displays the description.

---

## US-SRM520-004: Search for Instrument Department

**As a** user maintaining charge details,
**I want to** press Cmd 04 to search for an instrument department,
**So that** I can correctly specify which instrument type the charge applies to.

**Acceptance Criteria:**
- Pressing Cmd 04 opens the instrument department lookup.
- Selecting a department populates the Instrument Dept field and displays the description.

---

## US-SRM520-005: Delete a Charge Detail Record

**As an** EDU user,
**I want to** press Cmd 24 to delete a charge detail record that is no longer applicable,
**So that** outdated criteria are removed.

**Acceptance Criteria:**
- Cmd 24 is only available when a matching detail record exists.
- Pressing Cmd 24 deletes the detail record.

---

## US-SRM520-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain charge details,
**So that** charge criteria are protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
