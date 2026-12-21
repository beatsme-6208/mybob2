# Chk ECMMBR & all MKTCID Profile
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Chk ECMMBR & all MKTCID Profile**
module (menu S626, controller SGM683CL). Every story is traceable to the ONLY staged
source for this module (`SGM683CL.CLP`, 24 lines). Acceptance criteria are written to be
testable against the documented behaviour.

Staging gaps that bound these stories: the main program SGM683 (RPG) is not staged and
is not called by the staged CLP; the check program ECM996 (submitted by the CLP) is not
staged; the job-queue utility MENU16 is not staged. Where a story touches one of these,
the criterion states "Unable to determine from source code."

## Metadata

| Item | Value |
|---|---|
| Module | S626 -- Chk ECMMBR & all MKTCID Profile |
| Primary Program | SGM683 (not staged; not called by the staged CLP) |
| Controller | SGM683CL (staged, 24 lines) |
| Background check program | ECM996 (not staged) |
| Menu | S626 Chk ECMMBR & all MKTCID Profile |
| Access Level | Menu + IBM i object authority (no in-program auth in staged source) |
| Source Files | SGM683CL.CLP (24L) -- the only staged file |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Access and Control | US-001 |
| Epic 2: Starting the Background Check | US-002, US-003 |
| Epic 3: Job Submission and Confirmation | US-004, US-005 |

## How to Access This Module

Menu S626 "Chk ECMMBR & all MKTCID Profile" runs controller SGM683CL. The staged CLP
performs no in-program authorisation; access is controlled by the menu and by IBM i
object authority. The user then goes through the job-queue step provided by MENU16
(control record 8228 -- presentation "Unable to determine from source code."), the
controller submits the background check job ECM996, shows the job submission message
via MSGJOBQ, and returns to the menu.

## Epic 1: Access and Control

### US-001 | Have access to the module controlled by the menu and system authority
As a **school administration user**, I want access to the membership and marketing ID
profile check to be controlled centrally, so that only users who may run the check can
start it.
Acceptance criteria:
- The staged entry program SGM683CL contains no in-program authorisation call (no
  SGM580, no GETUSR); the menu that offers S626 and IBM i object authority on the
  program are the only access controls visible in the staged source.
- No cross-school (SGM527) check is present in the staged source.
- Whether the non-staged programs (SGM683, ECM996) perform internal authorisation is
  "Unable to determine from source code."

## Epic 2: Starting the Background Check

### US-002 | Start the check without entering any selection data
As a **school administration user**, I want to run the ECMMBR and marketing ID (MKTCID)
profile check without filling in selection fields, so that the full check can be
triggered in one step.
Acceptance criteria:
- The staged controller defines no input fields and accepts no selection parameters.
- The controller submits the check program ECM996 with no parameters, so the check
  scope is entirely fixed inside ECM996.
- The actual records and rules checked by ECM996 are "Unable to determine from source
  code." (ECM996 is not staged.)

### US-003 | Have the background job routed by the system-selected job queue
As a **school administration user** (and as the operations team), I want the background
job to be placed in the job queue resolved through system control record 8228, so that
processing load can be directed by system configuration rather than by the menu user.
Acceptance criteria:
- The controller passes control key 8228 plus five further variables (description,
  status, value, end date, and a 10-character name) to program MENU16.
- The name value returned by MENU16 is used, without modification or validation, as the
  job queue for the submitted job.
- How MENU16 determines that name value is "Unable to determine from source code."
  (MENU16 is not staged.)

## Epic 3: Job Submission and Confirmation

### US-004 | Be confirmed that the check job has been submitted
As a **school administration user**, I want to see a confirmation message right after
the job is submitted, so that I know the check has started without having to watch the
job queue.
Acceptance criteria:
- Immediately after the SBMJOB command, the controller calls MSGJOBQ with the job name
  'ECM996' and the standard job message is displayed.
- The controller then ends; the user session returns to the menu while the check
  continues in the background.
- If the submission itself fails, the staged CLP performs no explicit handling; the
  behaviour in that case is "Unable to determine from source code."

### US-005 | Track the background check by its fixed job name
As a **school administration user** (or an operator), I want the check to run under a
known, fixed job name, so that I can locate it in the job queue and inspect its job log.
Acceptance criteria:
- The job is always submitted with the fixed name ECM996 (JOB(ECM996)).
- The command executed by the job is `CALL PGM(ECM996)`.
- The job runs detached: the controller does not wait for it, and the user session ends
  before the check completes.
