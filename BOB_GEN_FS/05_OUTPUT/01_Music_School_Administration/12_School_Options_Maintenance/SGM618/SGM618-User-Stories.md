# School OPTIONS Maintenance (O&M)
## User Stories

**Module:** School OPTIONS Maintenance for Operations and Management
**Primary Program:** SGM618CL / SGM618
**CSV S No:** 12
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access and Security | US-001 |
| EP-02 | Option Value Maintenance | US-002, US-003 |
| EP-03 | Navigation | US-004 |

---

## EP-01: Access and Security

### US-001: Secure Access to School Options

**As a** school administrator,
**I want** the system to verify my access level before showing the options maintenance screen,
**So that** only authorised users can change operational parameters.

**Given** I have the required school access level for this screen,
**When** I open the School OPTIONS Maintenance screen,
**Then** the system displays the list of school-specific option codes and their current values.

**Given** I do not have the required access level,
**When** I attempt to open the screen,
**Then** the system exits without showing any screen.

**Screen:** (green-screen title: 'SGM618', DDS record format: SCRN1)

---

## EP-02: Option Value Maintenance

### US-002: Update a School Option Value

**As a** school administrator,
**I want** to change the value of a school operational parameter,
**So that** the system behaves according to current operational policy.

**Given** I am viewing the options list and I modify a value in an input field,
**When** I press Cmd 07 (Accept),
**Then** the system validates the new value and, if valid, saves it and updates the operational parameter immediately.

**Given** I enter an invalid value (e.g., a non-Y/N value for a flag option, or a number outside the allowed range),
**When** I press Cmd 07,
**Then** the system displays an appropriate error message and highlights the offending field.

**Acceptance Criteria:**
- Option 8251 (Y/N flag): only 'Y' or 'N' accepted.
- Option 8258 (backward month limit): must be between 1 and 24.
- Other numeric options: saved as entered.

**Screen:** (green-screen title: 'SGM618', DDS record format: SCRN1)

---

### US-003: Audit Trail for Option Changes

**As a** school administrator,
**I want** every change I make to be logged with the before and after values,
**So that** there is a clear record of who changed what and when.

**Given** I successfully save a changed option value,
**When** the system processes the update,
**Then** an audit log entry is created showing the option code, the program name, the previous value, and the new value.

**Given** I change both the numeric value and the description of the same option,
**When** the system processes the update,
**Then** separate audit log entries are created for the value change and the description change.

**Screen:** (green-screen title: 'SGM618', DDS record format: SCRN1)

---

## EP-03: Navigation

### US-004: Return Without Saving

**As a** school administrator,
**I want** to be able to leave the screen without saving any changes,
**So that** I do not accidentally modify operational parameters.

**Given** I have modified values in the options list but have not yet pressed Cmd 07,
**When** I press Cmd 01 (Return),
**Then** the system discards all unsaved changes and returns to the main menu.

**Screen:** (green-screen title: 'SGM618', DDS record format: SCRN1)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (School User Authentication) | Available |
| Audit Log Writer | Available (CTLSRC) |
| Program Access Level Table | Available |
| System Options File | Available |
