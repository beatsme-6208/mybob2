# Teacher Deployment Hrs Mtd (EDU)
## User Stories (Business View)

**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document describes the business capabilities delivered by the Teacher Deployment
Hrs Mtd (EDU) module (STC838CL/STC838) from the perspective of the people who use
it. Stories are written in plain business language, grouped by theme, so that
business stakeholders, product owners, and testers can review them without needing to
understand the underlying technical system.

Each story follows the standard format: As a [role] I want to [do something] so that
[I get a business outcome]. Acceptance criteria describe what must be true for the
story to be considered complete.

The screen title and source header identify this module as the Fixed Pay Teacher
Deployment Hours maintenance screen (the menu option is "Teacher Deployment Hrs Mtd
(EDU)"). It maintains the same deployment record type as the commission-teacher
module, for fixed-pay teachers.

---

## Metadata

| Field | Value |
|---|---|
| Module | Teacher Deployment Hrs Mtd (EDU) |
| Primary Program | STC838 |
| Controller | STC838CL |
| Menu | Music School Administration -- Teacher Master & Qualification |
| Menu option | S No 307 |
| Access Level | 1 (school-area authority, program ID "STC838") |
| Record maintained | Teacher Deployment Hours (record type "1"), fixed-pay variant |
| Source Files | STC838CL.CLP (35), STC838.RPG (920), STC838FM.DSPF (294) |

---

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Security | US-001, US-002 |
| Epic 2: Finding Deployment Records | US-003, US-004 |
| Epic 3: Maintaining Deployment Records | US-005, US-006, US-007 |

---

## How to Access This Module

From the Teacher Master & Qualification menu, choose "Teacher Deployment Hrs Mtd
(EDU)". Before any screen is shown, the system checks the user's school-area
authority for program "STC838" at access level 1. If the check fails, the module
ends without a message and the user returns to the menu. The module opens on a
search form for one deployment record.

---

## Epic 1: Access and Security

### US-001 | Secure Access to Fixed Pay Teacher Deployment Maintenance

**As a** system operator,
**I want** the module to verify my school-area authority before it opens,
**so that** only users cleared for this program can view or change fixed-pay
deployment data.

#### Acceptance Criteria

- The authority check (area "SCH", minimum level 1, program ID "STC838", own IBM i
  profile) runs before the first screen.
- Success opens the search form (title "STC838-1", subtitle "Fixed Pay Teacher
  Deployment Hrs- Mtd") with the system date.
- Failure ends the module silently back at the calling menu.

### US-002 | Prevent Two Users Editing the Same Record

**As a** fixed-pay teacher deployment coordinator,
**I want** the system to stop me from opening a record another user is currently
holding,
**so that** two users cannot overwrite each other's changes to the same deployment
record.

#### Acceptance Criteria

- If the looked-up record is locked by another user, a prompt appears naming the
  holding program ("STC838") and file ("STCTDH") with a warning to resolve the
  usage.
- Choosing the exit option ends the module.
- Any other answer re-checks the lock; the prompt repeats until the record is free
  or the user exits.
- While a user has the record open, the record is held with a lock; the lock
  clears when the user saves, deletes, or exits.

#### Residual risk (documented, not a defect to fix in this story)

- The prompt wording refers to "Cmd 05" and an "LA record"; it does not describe
  the actual deployment-record situation (carry-over text).

---

## Epic 2: Finding Deployment Records

### US-003 | Find a Deployment Record by Its Key Details

**As a** fixed-pay teacher deployment coordinator,
**I want** to enter a teacher, month, day, school or licensee, and start time to
open exactly one deployment record,
**so that** I can view or maintain the record I need.

#### Acceptance Criteria

- I enter the five key parts on the search form. A teacher number must be entered
  and must exist (messages 01/02); the month must be entered, valid, and in range
  (03/04 plus the shared year-range message); the day must be a valid day code
  (05); the location must exist -- a YMS school in the school master, or a
  franchise + location in the licensee file (06); the start time must be entered
  and valid (07/08).
- If the complete key matches no record, "Teacher's deployment hours record not
  found." (11) is shown.
- When found, the detail screen opens with the record data, the teacher's joined/
  quit dates, the teacher's LA peak/non-peak/total hours for the record's month,
  the day name, the peak description, the location name, and both audit lines.

#### User Interface

Search form (DDS record format: SCRN1): rows 6 (Teacher Number, name at right), 8
(Month), 10 (Day with "?" prompt), 12 (Licensee/Satellite Id), 14 (School,
location name), 16 (Start Time). Command keys: Cmd 01 Return, Cmd 02 Search
Deployment, Cmd 03 Search Teacher, Cmd 04 Search School, Cmd 05 Search Licensee,
Cmd 09 Add.

### US-004 | Find a Record Using the Shared Searches

**As a** fixed-pay teacher deployment coordinator,
**I want** to use the shared teacher, deployment, school, and licensee searches,
**so that** I can identify the record without knowing all the key values by heart.

#### Acceptance Criteria

- "Cmd 02 = Search Deployment" opens the shared deployment enquiry; the record I
  confirm there returns teacher, month, day, franchise, school, and start time,
  and goes straight to the record lookup.
- "Cmd 03 = Search Teacher" opens the shared teacher search; the confirmed teacher
  fills the teacher number and name.
- "Cmd 04 = Search School" opens the authorised-school search; the confirmed school
  fills the school field, clears the licensee fields, and shows the school name.
- "Cmd 05 = Search Licensee" opens the licensee/satellite enquiry; the confirmed
  site fills the franchise and location and shows the licensee description.
- "Cmd 09 = Add" clears the form and opens the detail screen in new-record mode
  (US-005).
- On the detail screen in new-record mode, Cmd 03/04/05 remain available to fill
  the same fields.

---

## Epic 3: Maintaining Deployment Records

### US-005 | Create a New Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want** to create a deployment record for a fixed-pay teacher (teacher, month,
day, location, start/end time, hours, peak type),
**so that** the teacher's fixed-pay deployment is captured.

#### Acceptance Criteria

- I enter the teacher (mandatory, existing -- 01/02); name, joined/quit dates, and
  LA hours display.
- I enter the month; it must be the current system month or later (03/04 plus the
  year-range message, and 16 "Month must be >= System month.").
- I enter the day (05), the location (06), start time (07/08) and end time
  (09/10); the end time must not be earlier than the start (17).
- Total hours: if I leave them blank, the system fills them with the end hour
  minus the start hour (whole hours); the final value must not be zero (15).
- I enter the peak type P (peak), N (non-peak), or S (Sat/Sun); "?" takes the
  first table value; an invalid code is rejected (14).
- An exact duplicate (same teacher, month, day, franchise, school, start time) is
  rejected (13).
- "Cmd 07 = Accept" writes the record; create and update audit are stamped with my
  user number, today's date, and the current time.
- Pressing Cmd 01 (Return) discards the entry without writing.

### US-006 | Amend a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want** to amend the day, location, start/end times, hours, and peak type of a
record for the current or a future month,
**so that** the deployment data stays accurate.

#### Acceptance Criteria

- Amendment keys are offered only when the record's month is the current system
  month or later; for earlier months the screen is display-only with only
  "Cmd 01 = Return".
- The same field validations as for a new record apply (05, 06, 07-10, 15, 14),
  plus the month check (16).
- "Cmd 07 = Accept" re-reads the record and updates day, franchise, location,
  peak code, start, end, hours, and the update audit line. The teacher, month, and
  record type are never changed.
- If the record no longer exists when Accept is pressed, nothing is updated and no
  error is shown.

### US-007 | Delete a Deployment Record

**As a** fixed-pay teacher deployment coordinator,
**I want** to delete a deployment record for the current or a future month,
**so that** incorrect entries are removed.

#### Acceptance Criteria

- "Cmd 24 = Delete" (red) is shown only for an existing record whose month is the
  current system month or later.
- Pressing Cmd 24 re-reads the record; if still present, it is deleted and
  "Teaching deployment record deleted successfully." (18) is shown; control
  returns to the search form.
- If the record has already been deleted, nothing happens and no error is shown.
- Past-month records cannot be deleted from this module.

---

## Known Gaps and Business Risks

- This module shares its record file with the commission-teacher module and has no
  pay-type field to distinguish the two; nothing stops the "wrong" module touching
  a record.
- No time-clash check: overlapping deployments of the same teacher on the same
  day/month can coexist (only exact duplicates are rejected).
- Hours auto-fill drops minutes (end hour minus start hour); any entered value is
  accepted.
- Pressing Enter on a past-month (view-only) record raises error 16 rather than a
  friendly "view only" notice.
- Amend/delete of a record that vanished in the meantime is a silent no-op.
- The six parameters passed by the controller are never pre-set, so the menu cannot
  deep-link a record.

## Considerations for Modernisation

- Introduce a pay-type attribute or separate entity for fixed-pay vs commission
  deployments.
- Add the time-clash check (or document that overlaps are intentionally allowed).
- Use a proper duration calculation for the hours auto-fill.
- Rewrite the locked-record prompt wording to match the actual screen and record.
- Show a "record no longer exists" message on amend/delete miss.
- Use the existing parameter list to allow menu deep-linking of a record.
