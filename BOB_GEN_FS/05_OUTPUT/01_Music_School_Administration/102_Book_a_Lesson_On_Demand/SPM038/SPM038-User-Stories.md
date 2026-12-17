# SPM038 — Book-a-Lesson (Courses On Demand)
## User Stories

---

### User Roles

| Role | Description |
|---|---|
| School Administrator | Staff member with school-level authority who manages On Demand lesson bookings |

---

### US-001: Book an On Demand Lesson Slot for a Student

**As a** School Administrator,
**I want to** select an available On Demand lesson slot and book it for a student,
**So that** the student has a confirmed lesson time for their enrolled On Demand course unit.

**Acceptance Criteria:**
- The user must be authenticated via SGM580 with school authority at minimum level 1
- The SPM038 screen displays available lesson slots
- The user can select a slot and confirm the booking
- On confirmation, the booking is recorded and the student's schedule is updated
- A confirmation message is displayed after successful booking

---

### US-002: Cancel the Booking Process Without Changes

**As a** School Administrator,
**I want to** exit the booking screen without committing a booking,
**So that** an accidentally opened booking session does not create any erroneous records.

**Acceptance Criteria:**
- The user can exit the SPM038 screen at any time before confirming
- No booking record is created on exit
- No changes are made to the student's schedule
- The user is returned to the calling menu
