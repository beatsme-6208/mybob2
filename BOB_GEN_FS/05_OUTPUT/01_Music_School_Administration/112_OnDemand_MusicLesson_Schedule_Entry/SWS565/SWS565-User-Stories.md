# SWS565 — OnDemand Music Lesson Schedule Entry
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff with school-level authority who maintains On Demand music lesson schedules |

---

### US-001: Create an On Demand Music Lesson Schedule Entry

**As a** School Administrator,
**I want to** create a new On Demand music lesson schedule entry,
**So that** students can book lessons for the newly scheduled time.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with school authority at minimum level 1
- The SWS565 screen allows entry of schedule details
- On confirmation, the new schedule entry is written to the database
- The entry is immediately available for lesson booking

---

### US-002: Update an Existing Schedule Entry

**As a** School Administrator,
**I want to** update the details of an existing On Demand lesson schedule entry,
**So that** changes in availability or timing are reflected in the system.

**Acceptance Criteria:**
- The user can retrieve an existing schedule entry on the SWS565 screen
- Changes are confirmed before writing
- Updated entry replaces the previous record

---

### US-003: Cancel and Exit Without Changes

**As a** School Administrator,
**I want to** exit the schedule entry screen without saving changes,
**So that** no unintended schedule modifications are made.

**Acceptance Criteria:**
- The user can cancel from the SWS565 screen
- No changes are written to the schedule
- The user is returned to the calling menu
