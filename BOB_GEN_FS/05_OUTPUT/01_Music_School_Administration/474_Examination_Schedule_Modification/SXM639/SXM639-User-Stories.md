# Examination Schedule Modification -- User Stories
## SXM639CL / SXM639 -- Music School Administration System

> **Module:** S474 -- Examination Schedule Modification
> **Source basis:** staged SXM639CL.CLP, SXM639.RPG, SXM639FM.DSPF
> **Document standard:** Business View v2 | December 2026

---

## US-001 | Secure Access to Schedule Review

**As a** School administration user, **I want to** be sure that only authorised staff can
open the schedule modification screen, **so that** schedule data is only exposed to
registered School Users. Priority: P0.

**Acceptance criteria:** SGM580 gate (type 'SCH', minimum level 1) in the controller;
silent exit on failure. Note: the controller keys authority on program name 'SXM541'
(source anomaly -- intent Unable to determine from source code).

Business Rules Covered: BR-001, BR-002, BR-003.

---

## US-002 | Look Up an Existing Schedule by Batch Number

**As a** Exam administration user, **I want to** retrieve one examination schedule batch
by its batch number, **so that** I can review its full content on one screen.
Priority: P0.

**Acceptance criteria:** batch number required (ERR,1); must exist in the schedule header
(ERR,2 with screen clear); must be in status 'S' or modification is refused (ERR,3);
centre/date/studio/exam/times/breaks/status/examiners/audit trail all resolved and
displayed; missing masters leave fields blank without error.

Business Rules Covered: BR-004, BR-005, BR-006, BR-007.

---

## US-003 | Search the Schedule Batch Register

**As a** Exam administration user, **I want to** pick a batch number from a search screen
instead of remembering it, **so that** I can open the right schedule quickly.
Priority: P1.

**Acceptance criteria:** Cmd02 opens the schedule batch search (SXM558, not staged); the
returned value resolves against the schedule header's batch field; screen redisplays.

Business Rules Covered: BR-009.

---

## US-004 | Review Examiner Assignments with Names

**As a** Exam administration user, **I want to** see all three examiner slots with their
type and full name on the review screen, **so that** I can verify who is staffing the
batch. Priority: P1.

**Acceptance criteria:** examiner real number and type from the Examiner Master; name
formatted via SST508 from the teacher or contract-teacher master by type (type '0' =
contract teacher here); known source defects: slot 2 contract name can overwrite slot 1,
slot 3 teacher name never displayed.

Business Rules Covered: BR-007, BR-008.

---

## US-005 | View the Audit Trail

**As a** Exam administration user, **I want to** see who created and last updated the
schedule batch, with dates and times, **so that** I can trace its history before making
changes. Priority: P2.

**Acceptance criteria:** creation user ID/name and date/time and update user ID/name and
date/time resolved from the schedule header audit fields and the Schedule User file;
dates converted to DD/MM/YYYY.

Business Rules Covered: BR-007.

---

## US-006 | Accept to View Detail / Proceed with Modification

**As a** Exam administration user, **I want to** accept the retrieved batch so the system
opens its detail view, **so that** I can proceed to actually modify it. Priority: P0.
Confidence: Low (SXM640 not staged).

**Acceptance criteria:** Cmd07 calls SXM640 with the batch number plus five output slots
(runtime, from-date, to-date, base number, exam type); retrieval re-runs and the screen
redisplays. The detail/modification behaviour itself: Unable to determine from source
code (SXM640 not staged). SXM639 itself writes nothing.

Business Rules Covered: BR-010, BR-011, BR-012.

---

*End of SXM639 User Stories -- Business View v2.0*