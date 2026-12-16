# Course Unit Subject Details Maintenance
## User Stories

**Module:** Course Unit Subject Details Maintenance
**Primary Program:** SGM589CL / SGM589
**CSV S No:** 20
**Standard:** Business View v2
**Date:** December 2026

---

## Epic Summary

| Epic | Description | Stories |
|---|---|---|
| EP-01 | Access | US-001 |
| EP-02 | Subject Assignment | US-002 |
| EP-03 | Copy Mode | US-003 |
| EP-04 | Navigation and Reporting | US-004 |

---

### US-001: Secure Access

**As a** curriculum administrator,
**I want** the system to verify my school user access before showing the subject maintenance screen,
**So that** only authorised users can configure course unit curricula.

**Screen:** (green-screen title: 'SGM589-1', DDS record format: SCRN1)

---

### US-002: Assign and Maintain Subjects for a Course Unit

**As a** curriculum administrator,
**I want** to add subjects to a course unit and assign a type to each,
**So that** the curriculum content of each unit is fully defined.

**Given** I enter a valid course unit short name and a valid subject short name and press Cmd 07,
**When** the combination does not already exist,
**Then** Screen 2 opens for me to enter the subject type.

**Given** I enter or select a subject type and press Cmd 07 on Screen 2,
**When** the type is valid,
**Then** the subject association is saved with the assigned type.

**Given** I open an existing subject association on Screen 2 and change the subject type,
**When** I press Cmd 07,
**Then** the system updates the subject type for the association.

**Given** I open an existing subject association and press Cmd 24 (Delete),
**When** I confirm,
**Then** the subject association is removed from the course unit.

**Screen:** (green-screen title: 'SGM589-2', DDS record format: SCRN2)

---

### US-003: Copy Subject Associations to a New Unit

**As a** curriculum administrator,
**I want** subject associations to be automatically replicated when a course unit is copied,
**So that** I do not need to re-enter curriculum content for similar units.

**Given** A new course unit is created by copying an existing unit,
**When** the subject screen is opened with the new unit number pre-filled,
**Then** all subject associations of the original unit are replicated to the new unit with the same types.

**Screen:** (green-screen title: 'SGM589-2', DDS record format: SCRN2)

---

### US-004: Browse and Print

**As a** curriculum administrator,
**I want** to browse all subject associations and print a report,
**So that** I can review the full curriculum content across all course units.

**Given** I am on Screen 1 with a course unit selected,
**When** I press Roll Up,
**Then** the system shows the next subject association for that unit (or the first association of the next unit).

**Given** I press Cmd 05 (Print),
**When** the job is submitted,
**Then** a batch subject listing report is generated.

**Screen:** (green-screen title: 'SGM589-1', DDS record format: SCRN1)

---

## Dependency Summary

| Program | Availability |
|---|---|
| SGM580 (Authentication) | Available |
| SGM551 (Course Unit Search) | Available |
| SGM592 (Unit Subject Search) | Available |
| SGM593 (Subject Master Search) | Available |
| SGM594CL (Print) | Available |
| DEV500 (Record Lock) | Available (CTLSRC) |
| TBLF03/TBLF04 (Subject Type Reference) | Available (MMSRC) |
