# Update Budget for Enrolment Enq
## User Stories (Business View)
**Yamaha Music (Asia) -- Music School Administration System**
Version 2.0 | December 2026

---

## About This Document

This document captures the user stories for the **Update Budget for Enrolment Enq**
module (menu S624, program SCH523 / controller SCH523CL). Every story is traceable to
the staged source (`SCH523CL.CLP`, `SCH523.RPG`, `SCH523FM.DSPF`). Acceptance criteria
are written to be testable against the documented behaviour.

The module is a scheduling front-end: the interactive program only selects a budget;
the controller then schedules and submits the background update program (SCH523JQ),
which is not staged.

## Metadata

| Item | Value |
|---|---|
| Module | S624 -- Update Budget for Enrolment Enq |
| Primary Program | SCH523 |
| Controller | SCH523CL |
| Menu | S624 Update Budget for Enrolment Enq |
| Access Level | No in-module authority check; menu and IBM i object authority only |
| Source Files | SCH523CL.CLP (60L), SCH523.RPG (141L), SCH523FM.DSPF (63L) |

## Story Map Overview

| Epic | Stories |
|---|---|
| Epic 1: Entry and Scope | US-001, US-002 |
| Epic 2: Selecting A Budget | US-003, US-004, US-005, US-006 |
| Epic 3: Scheduling And Submitting The Update | US-007, US-008, US-009, US-010 |
| Epic 4: Cancelling | US-011 |

## How to Access This Module

Menu S624 "Update Budget for Enrolment Enq" runs controller SCH523CL. There is no
in-program authority check; the controller runs SCH523 directly, which shows the
selection screen with the date/time banner, the read-only company, and the budget name
and budget description fields, plus the return / budget-search / accept commands and the
roll keys.

## Epic 1: Entry and Scope

### US-001 | Enter the module and have my company filled in for me
As a **school/education administration user**, I want my company to be filled in
automatically and shown as read-only, so that I can only select budgets for my own
company and never for another company.
Acceptance criteria:
- On start, my company is looked up from the signed-in user's environment and shown in
  the company field.
- The company field is not editable; it cannot be changed on screen.
- The budget list I can page through and the budgets I can select are limited to my
  company.

### US-002 | Be gated by menu and object authority rather than an in-module check
As a **school/education administration user**, I want access to be controlled by the
menu and by object authority, so that the module behaves consistently with how I am
permitted to reach it.
Acceptance criteria:
- The module is reached only through menu S624.
- No in-program authority (SGM580/GETUSR) or cross-school (SGM527) check is executed in
  the entry controller.
- If I do not have object authority to the module's programs, the module does not run
  (handled by the operating system, not by the module).

## Epic 2: Selecting A Budget

### US-003 | Choose a budget by name and see its description
As a **school/education administration user**, I want to enter a budget name and have
its description displayed, so that I can confirm I have picked the right budget before
accepting.
Acceptance criteria:
- I can type a budget name into the budget name field.
- When the budget name is valid for my company, its description is shown beside it.
- A blank budget name produces the message "Budget name must be entered."
- A budget name that does not exist produces the message "Budget name doesn't exist."

### US-004 | Page through the budget list with the roll keys
As a **school/education administration user**, I want to page through the company's
budget list with the roll keys, so that I can browse available budgets without typing.
Acceptance criteria:
- The roll-up key moves to the next budget name in order.
- The roll-down key moves to the previous budget name in order.
- At the top, rolling up wraps to the lowest budget; at the bottom, rolling down wraps
  to the highest budget.
- After paging, the selected budget is re-validated and its description shown.

### US-005 | Search for a budget with the budget search command
As a **school/education administration user**, I want to search for a budget, so that
I can find a specific budget quickly rather than paging.
Acceptance criteria:
- The budget-search command (Cmd 03) opens the budget search for my company.
- The budget I return from the search is filled into the budget name field.
- The returned budget is then validated against the budget master as normal (blank /
  not-exist checks apply).

### US-006 | Be told when a budget is missing or does not exist
As a **school/education administration user**, I want a clear message when my budget
entry is blank or does not exist, so that I do not accept an invalid budget.
Acceptance criteria:
- A blank budget name shows "Budget name must be entered."
- A non-existent budget name shows "Budget name doesn't exist."
- In both cases I remain on the selection screen and can correct the entry.

## Epic 3: Scheduling And Submitting The Update

### US-007 | Accept a budget to schedule the update
As a **school/education administration user**, I want to accept my chosen budget with a
single command, so that the update can be scheduled.
Acceptance criteria:
- The accept command (Cmd 07) finalises the selection.
- On acceptance, my company and the chosen budget name are passed to the controller.
- Acceptance only proceeds when the budget has already been validated as valid and
  existing.

### US-008 | Run the update now or at a scheduled time
As a **school/education administration user**, I want to choose whether the update runs
immediately or at a later date and time, so that I can time the update to a quiet period.
Acceptance criteria:
- After acceptance, I am prompted for the run time (scheduling step).
- If I choose to run immediately, the job is submitted at once.
- If I choose a future date and time, the job is submitted as a scheduled job with that
  start date and time.
- If I do not confirm the scheduling step, no job is submitted and the module ends.

### US-009 | Have the update submitted to the configured job queue
As a **school/education administration user**, I want the update to be submitted to the
configured job queue rather than one I choose, so that jobs run on the system-managed
queue.
Acceptance criteria:
- The target job queue is taken from system menu option 9322 (via the menu-option
  program) and is not entered by me.
- The background update job is submitted to that job queue with my company, my budget
  name and the job queue as its parameters.

### US-010 | See a confirmation that the job was queued
As a **school/education administration user**, I want to see confirmation that the job
was placed on the job queue, so that I know the update has been scheduled.
Acceptance criteria:
- After submission (immediate or scheduled), a job-queue confirmation message
  identifying 'SCH_Budget' is displayed.
- The confirmation reflects the job queue the job was submitted to.

## Epic 4: Cancelling

### US-011 | Cancel out without submitting anything
As a **school/education administration user**, I want to leave the module at any point
without submitting the update, so that a mistaken selection cannot trigger a job.
Acceptance criteria:
- The return command (Cmd 01) on the selection screen ends the run with a cancel status.
- When cancelled, the controller ends without running the scheduling step and without
  submitting any job.
- No budget update is scheduled or run as a result of a cancel.

## Known Gaps and Business Risks

- The background update program SCH523JQ is not staged; the actual update, its success
  or failure, and the files it changes cannot be verified ("Unable to determine from
  source code."). The user sees only that the job was queued, not that it succeeded.
- Support programs not staged (roles documented from call sites only): DAT502
  (scheduling), GETCMP (company lookup), SCH526 (budget search), and the SENBGH
  budget-master file definition.
- The entry controller performs no in-module authority check (no SGM580/GETUSR/SGM527);
  the business must rely on menu and object authority, and whether that is intentional
  is "Unable to determine from source code."
- The exact wording of the job-queue confirmation message (produced by MSGJOBQ) and the
  scheduling prompt screen (DAT502) are not traceable from the staged source.

## Considerations for Modernisation

- Add an explicit authority gate (consistent with the rest of the SCH module family) or
  clearly document why this module intentionally uses menu/object authority only.
- Surface the result of the background job (success/failure) back to the user, rather
  than only confirming that the job was queued.
- Stage SCH523JQ, DAT502, GETCMP, SCH526 and the SENBGH file definition so the full
  end-to-end budget update can be verified and documented.
- Replace the numeric menu option (9322) job-queue lookup with a named configuration
  item, and consider showing the resolved job queue name on the confirmation message.
- Provide a clearer "submitted to job queue X, scheduled for date/time Y" confirmation.
