# Create New Achievement Test Schedule -- User Stories
## SXM604CL / SXM604 -- Music School Administration System

> **Module:** S473 -- Create New Achievement Test Schedule
> **Source basis:** staged SXM604CL.CLP, SXM604.RPG, SXM604FM.DSPF
> **Document standard:** Business View v2 | December 2026

---

## US-001 | Secure Access to Achievement Test Schedule Creation

**As a** School administration user, **I want to** be sure that only authorised staff can
create achievement test schedules, **so that** schedules can only be created for schools
the user is authorised for. Priority: P0.

**Acceptance criteria:** SGM580 gate (type 'SCH', minimum level 1) in the controller;
silent exit on failure; SGM527 per-centre check on every Enter ("You are not authorised
to access this school.").

Business Rules Covered: BR-001, BR-002, BR-003, BR-005.

---

## US-002 | Key One Achievement Test Schedule in a Single Screen

**As a** Exam administration user, **I want to** key one achievement test schedule --
centre, test date, studio, exam code, grade, times, and examiners -- in one screen,
**so that** the test session can be created quickly. Priority: P0.

**Acceptance criteria:** centre short name resolved; date validated (SGM525 + SST510),
past dates allowed; studio validated (GMSTD, type resolved via Exam Base); exam code
must exist (no exam-type restriction); grade must exist and match the exam; times
required, valid, ordered; no break fields; Schedule Batch Status displayed but not
validated.

Business Rules Covered: BR-004, BR-006, BR-007, BR-008, BR-009, BR-010, BR-022.

---

## US-003 | Search Helpers for Centre, Studio, Exam Code, and Examiners

**As a** Exam administration user, **I want to** pick values from search screens instead
of remembering codes, **so that** I can key the schedule faster and with fewer errors.
Priority: P1.

**Acceptance criteria:** Cmd02 -> SGM526 school search; Cmd03 -> SXM533 studio search
(not staged; failure shows a mislabelled authority message); Cmd04 -> SXM505 exam code
search (not staged); Cmd05/06/08 -> SXM546 examiner search for slots 1/2/3 with type
and name resolution.

Business Rules Covered: BR-016, BR-017, BR-018, BR-019.

---

## US-004 | Assign Up to Three Examiners with Validity Protection

**As a** Exam administration user, **I want to** assign up to three examiners (first
required, others optional) and have the system verify each one, **so that** only valid,
qualified, available examiners are scheduled. Priority: P0.

**Acceptance criteria:** examiner 1 required, 2 and 3 optional; each keyed examiner must
exist; type/name resolved from teacher or contract-teacher master; invigilate grade must
cover exam and date; no duplicate examiners across the three slots; date-based
cross-school clash check only (no same-school check, no time test -- deliberate per the
program header); no quit-date check in this module.

Business Rules Covered: BR-011, BR-012, BR-013, BR-014, BR-015.

---

## US-005 | Grade and Exam Integrity Rules

**As a** Exam administration user, **I want to** be blocked from scheduling a grade that
does not belong to the keyed exam, **so that** test schedules stay consistent with the
exam structure. Priority: P0.

**Acceptance criteria:** grade must exist (ERR,31) and match the exam (ERR,32); grade
number and description resolved for the schedule.

Business Rules Covered: BR-009.

---

## US-006 | Accept With Application-List Copy and Hand-Off to the Follow-On Chain

**As a** Exam administration user, **I want to** accept the validated schedule so the
system stages the related exam applications and creates the schedule, **so that** the
achievement test becomes part of the exam timetable. Priority: P0. Confidence: Low
(SXM601CL not staged).

**Acceptance criteria:** Cmd07 first runs VALID (copies matching SXMEAPL2 application
rows to WRKEXM after the SXMECA fundamental-flag/status test), then calls SXM601CL with
the full payload; 'KA' redisplays; other returns clear the form; Cmd01 exits without
accepting. Actual save behaviour: Unable to determine from source code (SXM601CL not
staged).

Business Rules Covered: BR-020, BR-021.

---

*End of SXM604 User Stories -- Business View v2.0*