# Course Unit Conversion Master Maintenance
## User Stories

**Module:** Course Unit Conversion Master Maintenance
**Primary Program:** SGM586CL / SGM586
**CSV S No:** 19
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access | US-001 |
| EP-02 | Conversion Pair Maintenance | US-002 |
| EP-03 | Copy Mode | US-003 |
| EP-04 | Navigation and Reporting | US-004 |

---

### US-001: Secure Access

**As a** curriculum administrator,
**I want** the system to verify my access before showing the conversion screen,
**So that** only authorised users can configure course unit progression paths.

**Screen:** (green-screen title: 'SGM586-1', DDS record format: SCRN1)

---

### US-002: Create and Delete Conversion Pairs

**As a** curriculum administrator,
**I want** to define and remove course unit conversion mappings,
**So that** the student movement system can suggest the correct next unit for each course unit.

**Given** I enter a valid source unit and a valid target unit on Screen 1 and press Cmd 07,
**When** the pair does not already exist and the same-unit checks pass,
**Then** Screen 2 opens showing the resolved names; pressing Cmd 07 confirms the new pair.

**Given** I enter a target unit that is the same as the source unit,
**When** I press Cmd 07,
**Then** the system shows 'Course unit convert to must not be same as course unit.'

**Given** I press Cmd 01 (Cancel) on Screen 2 for a new pair,
**When** the reserved record exists,
**Then** the system removes the reserved record and returns to Screen 1.

**Given** I open an existing conversion pair on Screen 2 and press Cmd 24 (Delete),
**When** I confirm,
**Then** the conversion mapping is removed from the system.

**Screen:** (green-screen title: 'SGM586-2', DDS record format: SCRN2)

---

### US-003: Copy Conversion Records to a New Unit

**As a** curriculum administrator,
**I want** the system to automatically copy conversion records when a course unit is duplicated,
**So that** I do not need to manually recreate all the conversion mappings for the new unit.

**Given** A new course unit is created by copying an existing unit,
**When** the conversion screen is opened with the new unit number pre-filled,
**Then** the system automatically creates conversion records for the new unit mirroring those of the original.

**Screen:** (green-screen title: 'SGM586-2', DDS record format: SCRN2)

---

### US-004: Browse and Print

**As a** curriculum administrator,
**I want** to browse all conversion pairs and print a listing,
**So that** I can review or verify the progression paths.

**Given** I press Roll Up on Screen 1,
**When** more conversion records exist,
**Then** the next conversion pair is displayed.

**Given** I press Cmd 05 (Print),
**When** the job is submitted,
**Then** a batch conversion listing report is generated.

**Screen:** (green-screen title: 'SGM586-1', DDS record format: SCRN1)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (Authentication) | Available |
| SGM551 (Unit Search) | Available |
| SGM588 (Convert-To Search) | Not confirmed |
| SBMPGM (Batch Submission) | Available (CTLSRC) |
| DEV500 (Record Lock) | Available (CTLSRC) |
