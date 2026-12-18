# Extract 6/12 Months Teaching Hours
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Extract 6/12 Months
Teaching Hours module (STC664CL/STC664) from the perspective of the people who use
it. Stories are written in plain business language so that business stakeholders,
product owners, and testers can review them without needing to understand the
underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

---

## Story Map: 6/12 Month Teaching Hours Extract

| Theme | Stories |
|---|---|
| Isolated runs | US-001 |
| Define the extract scope | US-002, US-003 |
| Choose the reporting window | US-004 |
| Control when it runs | US-005 |
| Safe cancellation | US-006 |

---

### US-001 | Isolated, Repeatable Runs

**As a** school administration user,
**I want** each extract run to keep its own selections,
**so that** my run never mixes with another user's or another run's data.

**Acceptance Criteria:**
- Every run gets its own work member in both selection work files.
- A cancelled run has its members cleared before exit.
- Note: the staged controller performs no user authentication -- flagged for
  confirmation against the live source (see the Business Rules Wiki, Known Gaps).

**Covers:** BR-001, BR-002, BR-003

---

### US-002 | Define the School and Course Base Scope

**As a** school administration user,
**I want** to limit the extract by school base and course base,
**so that** the teaching-hours totals cover exactly the population I care about.

**Acceptance Criteria:**
- School Base blank means all authorised schools; an entered school must exist and the
  user must be authorised for it ("School selected does not exist." / "You are not
  authorised to access this school.").
- Course Base blank means all; an entered base must exist ("Course Base selected does
  not exist.").
- Report Month As At is pre-filled with the current month, must be valid YYYYMM, and
  cannot be in the future.

**Covers:** BR-007, BR-008, BR-009

---

### US-003 | Multi-Select Schools and Course Bases

**As a** school administration user,
**I want** to pick many schools or course bases at once,
**so that** I can run the extract for a group in one go.

**Acceptance Criteria:**
- Cmd 03 opens the shared school multi-selection; chosen schools are written straight
  into this run's school work member and the single-entry field becomes
  write-protected showing 'Multi-selected'.
- Cmd 04 does the same for course bases.
- A single typed school/base is also stored in the work member, but only once.

**Covers:** BR-011, BR-012, BR-013, BR-014

---

### US-004 | Choose 6 or 12 Months of Teaching Hours

**As a** school administration user,
**I want** to choose whether the report covers 6 or 12 months of teaching hours,
**so that** I get the reporting window I need.

**Acceptance Criteria:**
- The Option field accepts '1' (6 Months Teaching Hours) or '2' (12 Months Teaching
  Hours) only; anything else shows "Pls enter 1 or 2 for your option."
- The chosen option is passed to the batch job along with the month as at.

**Covers:** BR-010

---

### US-005 | Run Now or Schedule the Extract

**As a** school administration user,
**I want** to run the extract immediately or schedule it for a future date and time,
**so that** heavy reporting can happen off-hours.

**Acceptance Criteria:**
- Leaving both Run at Date and Run at Time blank submits the job to run immediately.
- A scheduled run needs a valid date that is not in the past ("Run at Date cannot be
  before Current Date.") and a valid time; if the date is today, the time must be
  later than now.
- The job queue is chosen interactively (menu option 9322); a confirmation message is
  shown after submission.

**Covers:** BR-004, BR-005, BR-006, BR-015, BR-016

---

### US-006 | Cancel Without Leaving Data Behind

**As a** school administration user,
**I want** cancelling to leave no partial selections behind,
**so that** the next run starts clean.

**Acceptance Criteria:**
- Pressing the cancel key (F3) on the selection screen ends the session with a cancel
  result.
- The controller then clears both work members for this run before exiting.
- No batch job is submitted on cancel.

**Covers:** BR-003, BR-018

---

## Out of Scope for This Module

| Capability | Why |
|---|---|
| The extraction itself (how 6/12-month teaching hours are computed, report output) | Owned by batch job STC665JQ -- not found in staging |
| School multi-selection internals | Owned by SST632 (available, but a separate module) |
| Course-base multi-selection internals | Owned by SST681 -- not found in staging |

---

## Version History

| Version | Date | Change |
|---|---|---|
| 2.0 | December 2026 | Initial User Stories from local staged sources (Business View v2) |

---

*End of Extract 6/12 Months Teaching Hours -- User Stories*
*Source files confirmed from local staging folder: 01_SOURCE_FILE\STC664_Extract_6_12_Months_Teaching_Hours\*
