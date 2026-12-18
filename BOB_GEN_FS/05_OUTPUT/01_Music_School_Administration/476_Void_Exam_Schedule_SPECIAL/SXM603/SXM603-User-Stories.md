# Void Exam Schedule (SPECIAL)
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Void Exam Schedule (SPECIAL)** module (SXM603CL / SXM603 /
SXM603FM), module S476. Each story is traceable to source logic; acceptance criteria can be
tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Void Exam Schedule (SPECIAL) -- S476 |
| Primary Program | SXM603 (OPM RPG) |
| Controller | SXM603CL |
| Menu | Examination menu (Cmd 01 Return, Cmd 02 Srch Schedule Batch, Cmd 03 View Detail, Cmd 07 Confirm Void) |
| Access Level | SGM580 school-user check ('SCH', MINLVL 1, PRGNM SXM603) + SGM527 user/school access check at runtime |
| Source Files | 01_SOURCE_FILE\SXM603CL_Void_Exam_Schedule_SPECIAL\ (SXM603.RPG, SXM603CL.CLP, SXM603FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Void a schedule batch | US-001, US-002 |
| Epic 2: Protection and audit | US-003 |
| Epic 3: Search, view and access control | US-004, US-005 |

## How to Access This Module

From the examination menu. SXM603CL authenticates the signed-on user through SGM580 and then
opens screen SXM603FM with the Examination Schedule Batch# as the only input field.

## Epic 1: Void a schedule batch

### US-001 | Void a whole examination schedule batch

**As a** school examination administrator
**I want to** void an entire examination schedule batch with a single confirmation
**So that** the batch and all of its candidate bookings are cancelled together

Acceptance Criteria:
- With a valid batch number entered, pressing Cmd 07 (Confirm Void) voids every non-voided
  detail row of the batch (status set to 'V' with the current date, time and user number).
- After the detail rows are processed the batch header itself is set to status 'V' with the
  same audit stamp.
- The screen redisplays after the void so the updated status is visible.
- Pressing Enter without Cmd 07 changes nothing.

Source: SXM603.RPG lines 243-328.

### US-002 | Void a schedule even when candidate records are already completed

**As a** specially authorised education user
**I want to** void a schedule batch whose candidate records were already updated to completed
**So that** a wrong or obsolete batch can still be cancelled without a separate un-completion
step

Acceptance Criteria:
- A batch whose detail rows include completed ('C') candidate records can still be voided;
  the rejection message "Schedule had been updated, Void is not allowed !" is not raised
  (the check is commented out in source).
- Only an already-voided batch ('V' header status) is rejected, with error 04 "Schedule had
  been Voided, Void not allowed!".
- Applications not shared with other batches are marked absent ('A'); their exam session rows
  are cleared (session times zeroed) with audit stamps.

Source: SXM603.RPG lines 194-214 (commented rejection), 235-241, 279-310.

## Epic 2: Protection and audit

### US-003 | Be protected from breaking fundamental exams shared across batches

**As a** examination administrator voiding a fundamental exam batch
**I want** candidate applications that are also scheduled in another batch to be left intact
**So that** candidates who still have a future sitting are not wrongly marked absent

Acceptance Criteria:
- For each voided detail row, the program scans the detail records for the same application
  number; if another record shows the application still in scheduled status ('S') in a
  different batch, that application's status and session rows are not updated.
- Only applications with no other scheduled sitting are marked absent and have their session
  rows cleared.

Source: SXM603.RPG lines 257-310.

## Epic 3: Search, view and access control

### US-004 | Search, scroll and view a batch before voiding it

**As a** school examination administrator
**I want to** search for a batch, jump to the first or last batch, and view its detail before
confirming a void
**So that** I void exactly the right batch

Acceptance Criteria:
- Cmd 02 opens the schedule-batch search (SXM558) and returns the chosen batch number.
- The roll-up / roll-down keys jump the batch number to the first / last header record.
- Cmd 03 checks school access and then opens the schedule detail in display-only mode via
  SXM542 (option '2'); the detail screen itself shows centre, date, studio, examination,
  times, breaks, status, three examiner lines and the creation/update audit block.
- Examiner lines resolve type '0' against the examiner master and any other type against the
  teacher master, with names joined by SST508.

Source: SXM603.RPG lines 93-171, 334-541.

### US-005 | Be limited by school access authority

**As a** system security officer
**I want** the void function to require both the school-user authority check and the
user-plus-school access check
**So that** only authorised users can void schedules for a given school

Acceptance Criteria:
- SXM603CL ends without opening the screen unless SGM580 returns cancel code 'OK'
  ('SCH' check, MINLVL 1, PRGNM 'SXM603').
- Before View Detail (Cmd 03) and before the Void (Cmd 07 path), SGM527 is called with the
  signed-on user number and the entered school number; a result other than 'Y' raises error
  05 "You are not authorised to access this school."
- The 09 Mar 2012 amendment extends the access check to the sales team/staff file for user
  access stores.

Source: SXM603CL.CLP lines 20-23; SXM603.RPG lines 107-118, 216-233; ERR line 604.

## Known Gaps and Business Risks

- SXM542 (the Cmd 03 display-only view) is not staged; its internals are "Unable to determine
  from source code."
- The Cmd 03 header-found / header-not-found branches appear inverted relative to the message
  texts (error 02 raised when the header IS found); documented verbatim.
- Error 03 is unreachable (commented-out completed-record rejection).
- Voiding erases completed results at application and session level; the authority gate
  (SGM580 + SGM527) is the only control.

## Considerations for Modernisation

- Reinstate or delete the dead completed-record rejection and message 03.
- Fix or confirm the intended Cmd 03 branch logic.
- Replace the per-row cross-batch scan with an indexed application lookup.