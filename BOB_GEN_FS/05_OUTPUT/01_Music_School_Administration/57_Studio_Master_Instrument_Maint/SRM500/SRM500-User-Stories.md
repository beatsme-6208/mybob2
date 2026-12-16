# User Stories: Studio Master/Instrument Maintenance

**Module:** Studio Master/Instrument Maintenance
**Primary Program:** SRM500 (CL: SRM500CL)
**Menu Option S No:** 57

---

## US-SRM500-001: Create a New Studio Record

**As a** School user,
**I want to** enter a school number and new studio number, then fill in the studio details and save,
**So that** the new studio is registered in the system and can be associated with bookings.

**Acceptance Criteria:**
- Entering a school and studio number combination that does not exist presents blank fields on the detail screen.
- The user enters description, seating capacity, studio type, and status.
- Pressing Cmd 07 creates the new studio record.

---

## US-SRM500-002: Update an Existing Studio Record

**As a** School user,
**I want to** retrieve an existing studio by school and studio number and update its attributes,
**So that** the studio information remains accurate.

**Acceptance Criteria:**
- Entering an existing school and studio number loads the studio details on SCRN2.
- Modified fields are saved when the user presses Cmd 07.
- Last Updated By and Last Updated Date are automatically recorded.

---

## US-SRM500-003: Search for a School

**As a** School user,
**I want to** press Cmd 02 to search for a school number,
**So that** I can find the correct school without having to know its number.

**Acceptance Criteria:**
- Pressing Cmd 02 opens a school search screen.
- Selecting a school populates the school number field.

---

## US-SRM500-004: Delete a Studio Record

**As a** School user,
**I want to** press Cmd 24 on the detail screen to delete a studio record,
**So that** studios that are no longer in use can be removed from the system.

**Acceptance Criteria:**
- Pressing Cmd 24 deletes the studio record.
- Deletion is blocked if the studio has an occupancy schedule. An error is shown.

---

## US-SRM500-005: Maintain Studio Instruments

**As a** School user,
**I want to** press Cmd 04 to open the Studio Instrument assignment screen,
**So that** I can associate instruments with the studio.

**Acceptance Criteria:**
- Pressing Cmd 04 navigates to the Studio Instrument maintenance screen.
- After completing instrument assignments, the user is returned to the studio search screen.

---

## US-SRM500-006: Access Control Enforcement

**As a** system administrator,
**I want to** ensure only authorised SCH users at minimum level 1 can maintain studio records,
**So that** studio data is protected from unauthorised changes.

**Acceptance Criteria:**
- Unauthorised users are denied access and the session ends.
