# Extract Teacher Info & 6 Mths Tching Avg
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Extract Teacher
Info & 6 Mths Tching Avg module (STC673CL/STC673) from the perspective of the people
who use it. Stories are written in plain business language so that business
stakeholders, product owners, and testers can review them without needing to understand
the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Story Map: Teacher Information Extract

| Theme | Stories |
|---|---|
| Secure access and run isolation | US-001 |
| Define the extract scope | US-002, US-003 |
| Control when it runs | US-004 |
| Safe cancellation | US-005 |

---

### US-001 | Secure, Isolated Runs

**As a** school administration user,
**I want** each extract run to be authenticated and isolated from other runs,
**so that** my selections never mix with another user's or another run's data.

**Acceptance Criteria:**
- Opening the module requires School User authentication at minimum access level 1.
- If authentication fails, the module exits silently with no message.
- Every run gets its own work member in both selection work files; a cancelled run has
  its members cleared before exit.

**Covers:** BR-001, BR-002, BR-003

---

### US-002 | Define the Teacher Population for the Extract

**As a** school administration user,
**I want** to limit the extract by school base, course base, report month, and teacher
joined/terminated dates,
**so that** the 6-month teaching-hours average covers exactly the teachers I care about.

**Acceptance Criteria:**
- School Base blank means all authorised schools; an entered school must exist and the
  user must be authorised for it ("School selected does not exist." / "You are not
  authorised to access this school.").
- Course Base blank means all; an entered base must exist ("Course Base selected does
  not exist.").
- Report Month As At is pre-filled with the current month, must be valid YYYYMM, and
  cannot be in the future.
- Both date filters are mandatory: "Teachers Joined After/on" and "Teachers Terminated
  Before/on", each DDMMYYYY.
- All validated values are handed to the batch job in stored (YYYYMMDD / YYYYMM) form.

**Covers:** BR-007, BR-008, BR-009, BR-010, BR-011

---

### US-003 | Multi-Select Schools and Course Bases

**As a** school administration user,
**I want** to pick many schools or course bases at once instead of typing them one by
one,
**so that** I can run the extract for a group in one go.

**Acceptance Criteria:**
- Cmd 03 opens the shared school multi-selection; chosen schools are written straight
  into this run's school work member and the single-entry field becomes
  write-protected showing 'Multi-selected'.
- Cmd 04 does the same for course bases via the base multi-selection.
- A single typed school/base is also stored in the work member, but only once
  (duplicates are skipped).

**Covers:** BR-012, BR-013, BR-014, BR-015

---

### US-004 | Run Now or Schedule the Extract

**As a** school administration user,
**I want** to run the extract immediately or schedule it for a future date and time,
**so that** heavy reporting can happen off-hours.

**Acceptance Criteria:**
- Leaving both Run at Date and Run at Time blank submits the job to run immediately.
- A scheduled run needs a valid date that is not in the past ("Run at Date cannot be
  before Current Date.") and a valid time; if the date is today, the time must be
  later than now.
- The job queue is chosen interactively (menu option 9322).
- After submission a confirmation message is shown for the submitted job.

**Covers:** BR-004, BR-005, BR-006, BR-016, BR-017

---

### US-005 | Cancel Without Leaving Data Behind

**As a** school administration user,
**I want** cancelling to leave no partial selections behind,
**so that** the next run starts clean.

**Acceptance Criteria:**
- Pressing the cancel key (F3) on the selection screen ends the session with a cancel
  result.
- The controller then clears both work members for this run before exiting.
- No batch job is submitted on cancel.

**Covers:** BR-003, BR-019

---

## Out of Scope for This Module

| Capability | Why |
|---|---|
| The extraction itself (which teachers, how the 6-month average is computed, report output) | Owned by batch job STC674JQ -- not found in staging |
| School multi-selection internals | Owned by SST632 (available, but a separate module) |
| Course-base multi-selection internals | Owned by SST681 -- not found in staging |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial User Stories from local staged sources (Business View v2) |

---

*End of Extract Teacher Info & 6 Mths Tching Avg -- User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC673_Extract_Teacher_Info_6Mths_Avg\*
