# Post SCH Transactions to G/L
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026
---
## About This Document

User stories for the **Post SCH Transactions to G/L** module (SCH506CL / SCH506 /
SCH506FM, with batch companion SCH506JQ), module S523. Each story is traceable to source
logic; acceptance criteria can be tested directly against the running module.

## Metadata

| Item | Value |
|---|---|
| Module | Post SCH Transactions to G/L -- S523 |
| Primary Program | SCH506 (OPM RPG, prompt screen) |
| Controller | SCH506CL (submits the SCH_GL_INT batch job) |
| Batch Companion | SCH506JQ (calls the un-staged posting engine SCH507) |
| Menu | School to G/L interface area (calling menu option not confirmed from staged source) |
| Access Level | No auth program call in the staged entry point; enforced by the calling menu and IBM i object authority |
| Source Files | 01_SOURCE_FILE\SCH506_Post_SCH_Transactions_to_GL\ (SCH506.RPG, SCH506CL.CLP, SCH506JQ.CLP, SCH506FM.DSPF) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access | US-001 |
| Epic 2: Submit a posting run | US-002, US-003 |
| Epic 3: Wave management from the prompt | US-004, US-005 |

## How to Access This Module

From the calling school administration menu, via SCH506CL. The prompt screen
("SCH506 -- Post School Transactions to G/L") shows the Wave field ("(Blank = All)"),
the Transaction Date Range (From / To, dd/mm/yyyy), the optional Run at Date / Run at
Time, and the command key hints.

## Epic 1: Access

### US-001 | Be limited by menu and object authority

**As a** system security officer
**I want** the posting trigger to be reachable only through authorised menu paths
**So that** general ledger postings are initiated only by authorised users

Acceptance Criteria:
- SCH506CL calls the prompt screen directly with no SGM580 / GETUSR authority call; the
  staged entry point relies on the calling menu and IBM i object authority.
- The batch job (SCH_GL_INT) is submitted on a job queue obtained via GETJQ and runs
  under the submitting user's authority.

Source: SCH506CL.CLP lines 26-54; no auth CALL in SCH506.RPG.

## Epic 2: Submit a posting run

### US-002 | Set up a posting run (wave + date range)

**As a** school finance user
**I want to** choose a G/L batch wave (or all waves) and a transaction date range, then
submit the posting
**So that** the month's school transactions are posted to the general ledger

Acceptance Criteria:
- Leaving the Wave field blank means all waves; entering a wave number that does not
  exist in the school transaction wave file shows error 01 "Invalid Wave entered."
- The From and To dates must be valid calendar dates (error 02), From must not be after
  To (error 03), and both must fall in the same month and year (error 04).
- The validation cascade runs on every Enter; a plain Enter with valid fields simply
  redisplays the screen.
- With a valid selection, Cmd 07 (Accept) returns to the controller, which submits the
  batch job SCH_GL_INT immediately (when the run-at fields are both zero) and shows the
  job queue status.
- The job runs SCH506JQ, which calls SCH507 to create the G/L journal ("gljent") member
  for each selected wave; the journal content is produced by the un-staged SCH507.

Source: SCH506.RPG lines 44-92, 94-202, 312-316; SCH506CL.CLP lines 43-54;
SCH506JQ.CLP lines 18-24.

### US-003 | Schedule the posting for a future date and time

**As a** school finance user
**I want to** schedule the posting run for a future date and time
**So that** the job runs unattended, e.g. overnight after the month-end close

Acceptance Criteria:
- With a Run at Date entered, the Run at Time is mandatory (error 07 when the time is
  zero).
- The Run at Date must be a valid calendar date (error 05) and not before the current
  date (error 06).
- The Run at Time must be within 00:00:00 to 23:59:59 (error 08); if the run-at date is
  today, a past time is rejected (error 08).
- On accept, the CLP submits the job with SCDDATE/SCDTIME set to the run-at date/time
  (scheduled SBMJOB).
- Note: the run-at date is pre-filled with today and the time with zero on first
  display, so the "run now" path requires clearing the run-at date (both fields zero
  skips run-at validation and submits immediately).

Source: SCH506.RPG lines 44-51, 204-310; SCH506CL.CLP lines 43-52.

## Epic 3: Wave management from the prompt

### US-004 | Maintain transaction waves from the prompt screen

**As a** school finance user
**I want to** open the transaction wave maintenance module directly from the posting
prompt
**So that** I can fix a wave definition without leaving the posting flow

Acceptance Criteria:
- Cmd 03 (Maintain Txn Waves) opens the Maint School Transaction Code module (SCH500,
  S521) with no parameters.
- Returning from that module brings me back to the posting prompt screen.

Source: SCH506.RPG lines 65-67.

### US-005 | Search for a wave or leave without submitting

**As a** school finance user
**I want to** look up a wave number from the prompt screen, and to cancel without
submitting anything
**So that** I can find the right wave and safely abort a run I no longer want

Acceptance Criteria:
- Cmd 05 (Txn Waves Search) calls the wave search (SCH501); a found wave fills the Wave
  field; a zero return simply redisplays.
- Cmd 01 (Return) sets the cancel code 'CANCEL'; the controller ends without submitting
  any job and without further messages.

Source: SCH506.RPG lines 58-81; SCH506CL.CLP lines 30-32.

## Known Gaps and Business Risks

- SCH507 (the posting engine that creates the gljent journal members) is not staged; the
  journal file, member naming, layout and transaction selection are "Unable to
  determine from source code."
- SCH501 (wave search) and GETJQ (job queue lookup) are not staged; only their
  parameters are known.
- No auth gate and no accept confirmation in the staged source: Cmd 07 submits the
  batch job immediately.

## Considerations for Modernisation

- Add an accept confirmation summarising the waves and date range.
- Default the run-at fields to both-blank (true "run now") to avoid the error 07 trap.
- Provide a completion report or notification from the batch job to the requester.
- Document SCH507 before any migration.

---
*End of SCH506 User Stories (Business View v2.0)*
*Document standard: Business View v2 | Source session: December 2026*
