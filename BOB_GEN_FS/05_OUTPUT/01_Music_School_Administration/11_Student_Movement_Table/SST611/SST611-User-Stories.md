# Student Movement Table Maintenance
## User Stories

**Module:** Student Movement Table Maintenance
**Primary Program:** SST611CL / SST611
**CSV S No:** 11
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access and Authentication | US-001 |
| EP-02 | Record Entry and Search | US-002, US-003 |
| EP-03 | Business Rules Enforcement | US-004, US-005 |
| EP-04 | Navigation and Usability | US-006 |

---

## EP-01: Access and Authentication

### US-001: Secure Access to Movement Table Maintenance

**As a** school administrator,
**I want** the system to verify my access level before showing the maintenance screen,
**So that** only authorised users can configure movement transaction rules.

**Given** I am a registered school user with minimum access level 1,
**When** I open the Student Movement Table screen,
**Then** the system displays Screen 1 for code entry.

**Given** I do not have the required school user access,
**When** I attempt to open the Student Movement Table screen,
**Then** the system exits without showing any screen or error message.

**Screen:** (green-screen title: 'SST611-1', DDS record format: SCRN1)

---

## EP-02: Record Entry and Search

### US-002: Create a New Movement Transaction Code

**As a** school administrator,
**I want** to create a new movement transaction type with its configurable rules,
**So that** student movement processing reflects the new policy.

**Given** I am on Screen 1 and enter a code that does not exist,
**When** I press Cmd 07 (Accept),
**Then** the system reserves a placeholder record and opens Screen 2 for attribute entry.

**Given** I am on Screen 2 and have entered all required fields,
**When** I press Cmd 07 (Accept),
**Then** the system validates all fields and, if valid, saves the new movement code.

**Given** I am on Screen 2 and press Cmd 01 (Return),
**When** the record was newly created in this session,
**Then** the system removes the placeholder record and returns me to Screen 1.

**Screen:** (green-screen title: 'SST611-2', DDS record format: SCRN2)

---

### US-003: Maintain an Existing Movement Transaction Code

**As a** school administrator,
**I want** to update the attributes of an existing movement transaction code,
**So that** the movement rules remain current with operational policy.

**Given** I enter or search for an existing movement code on Screen 1,
**When** I press Cmd 07 (Accept),
**Then** Screen 2 opens showing all current attribute values including the last-updated user and date.

**Given** I modify one or more fields on Screen 2 and press Cmd 07,
**When** all validations pass,
**Then** the system saves the changes and writes an audit log entry for any backward or forward month value that changed.

**Acceptance Criteria:**
- Short name must be unique across all movement codes.
- Target class flag must be a valid reference code (selectable via '?').
- Move to other school, exit reason required, and display record flags must each be Y or N.

**Screen:** (green-screen title: 'SST611-2', DDS record format: SCRN2)

---

## EP-03: Business Rules Enforcement

### US-004: Enforce Backward Month Limits

**As a** school administrator,
**I want** the system to enforce backward dating limits when configuring a movement code,
**So that** student movements cannot be backdated beyond approved thresholds.

**Given** I am configuring a movement code that is not code 11,
**When** I enter a backward month value that exceeds the system-configured limit,
**Then** the system shows 'No. of months exceed limit.Pls get approval from account.'

**Given** I am configuring movement code 11,
**When** I enter a backward month value greater than 24,
**Then** the system shows 'No. of months backward cannot be greater than 24 months.'

**Screen:** (green-screen title: 'SST611-2', DDS record format: SCRN2)

---

### US-005: Prevent Deletion of In-Use Movement Codes

**As a** school administrator,
**I want** the system to block deletion of movement codes that are referenced in student records,
**So that** historical student movement data remains consistent.

**Given** I press Cmd 24 (Delete) on a movement code that has been used in student movement history,
**When** the system checks for usage,
**Then** the system shows 'Movement txn exist in student class rec.Not allow to delete.'

**Given** I press Cmd 24 (Delete) on a movement code with no usage in student movement history,
**When** the system confirms no usage,
**Then** the system deletes the code and returns to Screen 1.

**Screen:** (green-screen title: 'SST611-2', DDS record format: SCRN2)

---

## EP-04: Navigation and Usability

### US-006: Navigate Movement Codes Using Roll Keys

**As a** school administrator,
**I want** to page through movement transaction codes using the roll keys,
**So that** I can quickly review all configured codes without searching by code number.

**Given** I am on Screen 1 with an existing movement code displayed,
**When** I press Roll Up (page forward),
**Then** the system displays the next movement code in the table.

**Given** I am at the last code in the table and press Roll Up,
**When** the end of the file is reached,
**Then** the system wraps back to the first code.

**Given** I press Roll Down (page backward),
**When** previous codes are available,
**Then** the system displays the previous movement code.

**Screen:** (green-screen title: 'SST611-1', DDS record format: SCRN1)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (School User Authentication) | Available |
| SST612 (Movement Code Search) | Available |
| Audit Log Writer | Available (CTLSRC) |
| Reference Table (Target Class codes) | Available (MMSRC) |
| Record Lock Handler | Available (CTLSRC) |
