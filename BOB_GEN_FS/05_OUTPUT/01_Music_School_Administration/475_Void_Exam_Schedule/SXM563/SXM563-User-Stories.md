# Void Exam Schedule -- User Stories
## SXM563CL / SXM563 -- Music School Administration System

> **Module:** S475 -- Void Exam Schedule
> **Source basis:** staged SXM563CL.CLP, SXM563.RPG, SXM563FM.DSPF
> **Document standard:** Business View v2 | December 2026

---

## US-001 | Secure Access to Schedule Voiding

**As a** School administration user, **I want to** be sure that only authorised staff can
open and void schedules, **so that** voids can only happen for schools the user is
authorised for. Priority: P0.

**Acceptance criteria:** SGM580 gate (type 'SCH', minimum level 1, PRGNM 'SXM563');
silent exit on failure; SGM527 per-school check inside Cmd03 and on every Enter ("You are
not authorised to access this school.").

Business Rules Covered: BR-001, BR-002, BR-003, BR-006.

---

## US-002 | Look Up an Existing Schedule by Batch Number

**As a** Exam administration user, **I want to** retrieve one examination schedule batch
by its batch number, **so that** I can review it before voiding. Priority: P0.

**Acceptance criteria:** batch number required (ERR,1); must exist in the schedule header
(ERR,2, screen cleared on Enter); centre/date/studio/exam/times/breaks/status/examiners/
audit trail resolved and displayed; missing masters leave fields blank without error.

Business Rules Covered: BR-004, BR-005, BR-011.

---

## US-003 | Search the Schedule Batch Register and View Detail

**As a** Exam administration user, **I want to** pick a batch from a search screen and
optionally open its detail view, **so that** I can confirm I have the right batch before
voiding it. Priority: P1.

**Acceptance criteria:** Cmd02 opens the schedule batch search (SXM558, not staged);
Cmd03 checks authority, verifies the batch exists, then opens SXM542 in display-only
mode (option '2', not staged).

Business Rules Covered: BR-006, BR-012, BR-013.

---

## US-004 | Guarded Void of an Uncompleted Schedule

**As a** Exam administration user, **I want to** void a schedule batch only when it is
still uncompleted and not fundamental, **so that** completed or fundamental schedules
cannot be destroyed by mistake. Priority: P0.

**Acceptance criteria:** five gates before any update: batch exists; no detail row in
status 'C' (ERR,3); SGM527 authority (ERR,5); header status 'S' (ERR,4); fundamental
flag not 'N' (ERR,6). All six messages reachable.

Business Rules Covered: BR-005, BR-006, BR-007, BR-008, BR-009.

---

## US-005 | Full Void Cascade With Audit Trail

**As a** Exam administration user, **I want to** one void action to void the batch
header, its detail rows, its applications, and its session rows, with date/time/user
stamps, **so that** the whole batch is consistently removed from planning. Priority: P0.

**Acceptance criteria:** Cmd07 sets detail rows to 'V' (skip already 'V'), application
statuses to 'A', zeroes session scheduled date/time fields (and studio/batch fields when
the session's batch matches), stamps header 'V' -- all with current date, time, and user
number; program then ends.

Business Rules Covered: BR-010.

---

## US-006 | Exit Without Voiding

**As a** Exam administration user, **I want to** leave the screen without voiding,
**so that** I can review schedules safely. Priority: P1.

**Acceptance criteria:** Cmd01 ends the program with no file changes.

Business Rules Covered: BR-014.

---

*End of SXM563 User Stories -- Business View v2.0*